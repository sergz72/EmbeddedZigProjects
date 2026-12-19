const std = @import("std");
const hal = @import("hal");
const hub75 = @import("hub75");
const init_image = @import("init_image");
const builtin = @import("builtin");

const COMMAND_MARKER: u8 = 0xFF;
const REPLACE_MARKER: u8 = 0xFE;

const State = enum(usize) {
    idle,
    command,
    brightness,
    checksum1,
    checksum2,
};

const Command = enum(u8) {
    none = 2,
    convert_image = 3,
    set_brightness = 4,
    set_initial_image = 5,
};

const no_response: []const u8 = &.{};
const error_response: []const u8 = &.{'e'};
const success_response: []const u8 = &.{'k'};

var dma_buffer: []u16 = undefined;
var image_buffer: [init_image.init_image.len+4]u8 align(4) = undefined;
var image_buffer_idx: usize = undefined;
var command_buffer: [4]u8 = undefined;
var fill_image: bool = undefined;
var command: Command = undefined;
var sender: *const fn([]const u8) void = undefined;
var state: State = undefined;
var response: []const u8 = undefined;
var convert_image: bool = undefined;
var replace: bool = undefined;
var last_image : []align(2) const u8 = undefined;
var hub75_config: hub75.Config = undefined;

fn stop() noreturn {
    hal.ledErrorOn();
    hal.stopHub75Dma();
    if (builtin.is_test) {
        @panic("Stop in test mode");
    } else {
        while (true) {
            asm volatile ("wfi");
        }
    }
}

fn hub75Convert(image: []const u8, config: *const hub75.Config) void {
    hal.ledProcessingOn();
    if (!hub75.convert(image, dma_buffer, config)) {
        stop();
    }
    hal.ledProcessingOff();
}

pub fn processChars(data: []const u8) void {
    for (data) |c| {
        processChar(c);
    }
}

fn checkChecksum() bool {
    return command_buffer[2] == ~command_buffer[0] and command_buffer[3] == ~command_buffer[1];
}

pub fn processChar(c: u8) void {
    if (replace) {
        replace = false;
    } else {
        if (c == REPLACE_MARKER) {
            replace = true;
            return;
        }
        if (c == COMMAND_MARKER) {
            state = .command;
            return;
        }
    }
    switch (state) {
        .idle => {
            if (fill_image) {
                image_buffer[image_buffer_idx] = c;
                image_buffer_idx += 1;
                if (image_buffer_idx == image_buffer.len) {
                    fill_image = false;
                    convert_image = true;
                    image_buffer_idx = 0;
                }
            }
        },
        .command => {
            if (std.enums.fromInt(Command, c)) |cmd| {
                state = .brightness;
                command_buffer[0] = c;
                command = cmd;
            } else {
                response = error_response;
            }
        },
        .brightness => {
            if (c > 100) {
                response = error_response;
                state = .idle;
            } else {
                state = .checksum1;
                command_buffer[1] = c;
            }
        },
        .checksum1 => {
            command_buffer[2] = c;
            state = .checksum2;
        },
        .checksum2 => {
            command_buffer[3] = c;
            response = if (checkChecksum()) success_response else error_response;
            state = .idle;
        },
    }
}

fn runCommand() void {
    switch (command) {
        .none => {},
        .convert_image => {
            fill_image = true;
            image_buffer_idx = 0;
        },
        .set_brightness => {
            hub75_config.brightness = command_buffer[1];
            hub75Convert(last_image, &hub75_config);
        },
        .set_initial_image => {
            hub75Convert(&init_image.init_image, &init_image.hub75_config);
            last_image = &init_image.init_image;
            hub75_config = init_image.hub75_config;
        }
    }
}

fn commandHandler() void {
    if (convert_image) {
        convert_image = false;
        const crc = std.mem.readInt(u32, image_buffer[image_buffer.len-4..], .little);
        const img = image_buffer[0..image_buffer.len-4];
        const calculated_crc = hal.crc32(img);
        if (crc != calculated_crc) {
            sender(error_response);
        } else {
            hub75_config.brightness = command_buffer[1];
            hub75Convert(img, &hub75_config);
            last_image = img;
            sender(success_response);
        }
    }
    if (response.len != 0) {
        sender(response);
        if (response.ptr == success_response.ptr) {
            runCommand();
        }
        response = no_response;
    }
}

fn init(a: std.mem.Allocator, response_sender: *const fn([]const u8) void) void {
    dma_buffer = a.alloc(u16, hub75.getArraySize(&init_image.hub75_config)) catch {
        hal.ledErrorOn();
        while (true){}
    };
    sender = response_sender;
    state = .idle;
    response = no_response;
    fill_image = false;
    convert_image = false;
    replace = false;
    hub75Convert(&init_image.init_image, &init_image.hub75_config);
    last_image = &init_image.init_image;
    hub75_config = init_image.hub75_config;
}

pub const panic = std.debug.FullPanic(myPanic);

fn myPanic(msg: []const u8, first_trace_addr: ?usize) noreturn {
    _ = msg;
    _ = first_trace_addr;
    stop();
}

pub fn mainLoop(a: std.mem.Allocator, periodic_timer_frequency: usize, response_sender: *const fn([]const u8) void) noreturn {
    init(a, response_sender);
    hal.startHub75Dma(dma_buffer);

    hal.startTimer();

    var led_counter: usize = 0;
    while (true) {
        asm volatile ("wfi");
        hal.wdtReset();
        commandHandler();
        if (hal.timer_interrupt) {
            hal.timer_interrupt = false;
            led_counter += 1;
            if (led_counter >= periodic_timer_frequency) {
                led_counter = 0;
                hal.ledTimerToggle();
            }
        }
    }
}

var response_data: []const u8 = undefined;
var response_sender_calls: usize = undefined;
fn testingResponseSender(data: []const u8) void {
    response_data = data;
    response_sender_calls += 1;
}

test "noop command" {
    const a = std.testing.allocator;
    init(a, &testingResponseSender);
    response_sender_calls = 0;
    processChars(&.{0xFF, @backingInt(Command.none), 0, ~@as(u8, 2), 0xFE, 0xFF});
    try std.testing.expectEqualSlices(u8, success_response, response);
    commandHandler();
    try std.testing.expectEqual(response_sender_calls, 1);
    try std.testing.expectEqualSlices(u8, success_response, response_data);
    a.free(dma_buffer);
}

test "invalid command crc" {
    const a = std.testing.allocator;
    init(a, &testingResponseSender);
    response_sender_calls = 0;
    processChars(&.{0xFF, @backingInt(Command.none), 30, 10, 10});
    try std.testing.expectEqualSlices(u8, error_response, response);
    commandHandler();
    try std.testing.expectEqual(response_sender_calls, 1);
    try std.testing.expectEqualSlices(u8, error_response, response_data);
    a.free(dma_buffer);
}

test "command with 0xFE" {
    const a = std.testing.allocator;
    init(a, &testingResponseSender);
    response_sender_calls = 0;
    processChars(&.{0xFF, @backingInt(Command.set_brightness), 1, ~@as(u8, @backingInt(Command.set_brightness)), 0xFE, 0xFE});
    try std.testing.expectEqualSlices(u8, success_response, response);
    commandHandler();
    try std.testing.expectEqual(response_sender_calls, 1);
    try std.testing.expectEqualSlices(u8, success_response, response_data);
    a.free(dma_buffer);
}

test "invalid command code" {
    const a = std.testing.allocator;
    init(a, &testingResponseSender);
    response_sender_calls = 0;
    processChars(&.{0xFF, 22, 30, 10, 10});
    try std.testing.expectEqualSlices(u8, error_response, response);
    commandHandler();
    try std.testing.expectEqual(response_sender_calls, 1);
    try std.testing.expectEqualSlices(u8, error_response, response_data);
    a.free(dma_buffer);
}

test "set brightness command" {
    const a = std.testing.allocator;
    init(a, &testingResponseSender);
    response_sender_calls = 0;
    processChars(&.{0xFF, @backingInt(Command.set_brightness), 0xFE, 30, ~@as(u8, @backingInt(Command.set_brightness)), ~@as(u8, 30)});
    try std.testing.expectEqualSlices(u8, success_response, response);
    commandHandler();
    try std.testing.expectEqual(1, response_sender_calls);
    try std.testing.expectEqualSlices(u8, success_response, response_data);
    try std.testing.expectEqual(30, hub75_config.brightness);
    a.free(dma_buffer);
}

test "convert command" {
    const a = std.testing.allocator;
    init(a, &testingResponseSender);
    response_sender_calls = 0;
    processChars(&.{0xFF, @backingInt(Command.convert_image), 30, ~@as(u8, @backingInt(Command.convert_image)), ~@as(u8, 30)});
    try std.testing.expectEqualSlices(u8, success_response, response);
    commandHandler();
    try std.testing.expectEqual(1, response_sender_calls);
    try std.testing.expectEqualSlices(u8, success_response, response_data);
    response_sender_calls = 0;
    for (0..init_image.init_image.len + 4) |_| {
        processChar(0);
        commandHandler();
    }
    try std.testing.expectEqual(1, response_sender_calls);
    try std.testing.expectEqualSlices(u8, success_response, response_data);
    try std.testing.expectEqual(30, hub75_config.brightness);
    a.free(dma_buffer);
}

test "set initial image command" {
    const a = std.testing.allocator;
    init(a, &testingResponseSender);
    response_sender_calls = 0;
    hub75_config.brightness = 0;
    processChars(&.{0xFF, @backingInt(Command.set_initial_image), 2, ~@as(u8, @backingInt(Command.set_initial_image)), ~@as(u8, 2)});
    try std.testing.expectEqualSlices(u8, success_response, response);
    commandHandler();
    try std.testing.expectEqual(1, response_sender_calls);
    try std.testing.expectEqualSlices(u8, success_response, response_data);
    try std.testing.expectEqual(init_image.hub75_config.brightness, hub75_config.brightness);
    a.free(dma_buffer);
}

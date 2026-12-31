const std = @import("std");
const lcd = @import("lcd");

pub const LCD_WIDTH = 240;
pub const LCD_HEIGHT = 135;

pub const VMAX = 5000; // in mV
pub const IMAX = 3300; // scale is 0.1 mA

pub const Settings = extern struct {
    vset: usize,
    iset: usize,
    vdiv_multipler: usize,
    vdiv_divider: usize
};

pub const KeyboardStatus = enum(usize) {
    none,
    k1,
    k2,
    k3,
    k4
};

var lcd_buffer: [135*240]u16 = undefined;
var dc: bool = false;
var ram_write: bool = false;
var caset: bool = false;
var raset: bool = false;
var window_left: u16 = 0;
var window_right: u16 = 0;
var window_top: u16 = 0;
var window_bottom: u16 = 0;
var current_x: u16 = undefined;
var current_y: u16 = undefined;

pub var led_r: f64 = 0;
pub var led_g: f64 = 0;
pub var keyboard_status: KeyboardStatus = .none;
pub var settings: Settings = .{ .vset = 3300, .iset = 500, .vdiv_multipler = 51, .vdiv_divider = 33 };

pub inline fn disableOutput() void {
    std.debug.print("Output disabled\n", .{});
}

pub inline fn enableOutput() void {
    std.debug.print("Output enabled\n", .{});
}

pub fn lcdWriter(data: []const u8) void {
    if (!dc) {
        if (data.len != 1) return;
        switch (data[0]) {
            lcd.ST7789_CASET => caset = true,
            lcd.ST7789_RASET => raset = true,
            lcd.ST7789_RAMWR => {
                current_x = window_left;
                current_y = window_top;
                ram_write = true;
            },
            else => {},
        }
        return;
    }
    if (caset) {
        if (data.len != 4) {
            std.debug.print("Unexpected data length for CASET: {}\n", .{data.len});
            return;
        }
        window_left = ((@as(u16, data[0]) << 8) | @as(u16, data[1])) - lcd.ST7789_XOFFSET;
        window_right = ((@as(u16, data[2]) << 8) | @as(u16, data[3])) - lcd.ST7789_XOFFSET;
        //std.debug.print("CASET set: left={}, right={}\n", .{window_left, window_right});
        caset = false;
        return;
    }
    if (raset) {
        if (data.len != 4) {
            std.debug.print("Unexpected data length for RASET: {}\n", .{data.len});
            return;
        }
        window_top = ((@as(u16, data[0]) << 8) | @as(u16, data[1])) - lcd.ST7789_YOFFSET;
        window_bottom = ((@as(u16, data[2]) << 8) | @as(u16, data[3])) - lcd.ST7789_YOFFSET;
        //std.debug.print("RASET set: top={}, bottom={}\n", .{window_top, window_bottom});
        raset = false;
        return;
    }
    if (ram_write) {
        if (data.len & 1 != 0) {
            std.debug.print("Unexpected data length for RAM write: {}\n", .{data.len});
            return;
        }
        var idx: usize = 0;
        while (idx < data.len) : (idx += 2) {
            const low = @as(u16, data[idx]);
            const high = @as(u16, data[idx + 1]);
            const color = (high << 8) | low;
            const bidx = @as(usize, current_y) * 240 + current_x;
            if (bidx >= lcd_buffer.len) {
                std.debug.print("Buffer index out of bounds: {}, y: {}, x: {}\n", .{bidx, current_y, current_x});
                return;
            }
            lcd_buffer[bidx] = color;
            if (current_x == window_right) {
                current_x = window_left;
                current_y += 1;
            } else {
                current_x += 1;
            }
        }
    }
}

pub fn lcdResetSet(state: bool) void {
    _ = state;
}

pub fn lcdDcSet(state: bool) void {
    dc = state;
}

pub fn lcdCsSet(state: bool) void {
    _ = state;
    ram_write = false;
}

pub fn rgbLedOff() void {
    led_r = 0;
    led_g = 0;
}

pub fn rgbLedSetGreen() void {
    led_g = 1;
}

pub fn rgbLedSetYellow() void {
    led_r = 1;
    led_g = 1;
}

pub fn getV() usize {
    return settings.vset;
}

pub fn getI() usize {
    return settings.iset / 2;
}

pub fn setIV() void {
    std.debug.print("Setting V: {}, I: {}\n", .{settings.vset, settings.iset});
}

pub fn saveSettings() void {
    std.debug.print("Saving settings...\n", .{});
}

pub fn getKeyboardStatus() KeyboardStatus {
    const s = keyboard_status;
    keyboard_status = .none;
    return s;
}

pub fn getLcdBufferColor(x: usize, y: usize) u16 {
    return lcd_buffer[y * 240 + x];
}

pub fn getIOpaOutValue() bool {
    return false;
}

pub fn getVOpaOutValue() bool {
    return false;
}

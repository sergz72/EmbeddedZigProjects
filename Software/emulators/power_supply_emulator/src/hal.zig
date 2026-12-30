const std = @import("std");

pub const LCD_WIDTH = 128;
pub const LCD_HEIGHT = 64;

pub const KeyboardStatus = enum(usize) {
    none,
    k1,
    k2,
    k3,
    k4
};

pub var led_r: f64 = 0;
pub var led_g: f64 = 0;
var lcd_buffer: [1024]u8 = undefined;
var lcd_buffer_idx: usize = undefined;
pub var keyboard_status: KeyboardStatus = .none;

pub inline fn disableOutput() void {
    std.debug.print("Output disabled\n", .{});
}

pub inline fn enableOutput() void {
    std.debug.print("Output enabled\n", .{});
}

pub fn lcdWrite(command: u8, data: []const u8) bool {
    if (command == 0) {
        lcd_buffer_idx = 0;
    } else {
        for (data) |b| {
            lcd_buffer[lcd_buffer_idx] = b;
            lcd_buffer_idx += 1;
        }
    }
    return true;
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
    //todo
    return 3300;
}

pub fn getI() usize {
    //todo
    return 1000;
}

pub fn setV(v: usize) void {
    _ = v;
    //todo
}

pub fn setI(i: usize) void {
    _ = i;
    //todo
}

pub fn getKeyboardStatus() KeyboardStatus {
    const s = keyboard_status;
    keyboard_status = .none;
    return s;
}

pub fn getLcdBufferBit(x: usize, y: usize) bool {
  const idx = x + (y >> 3) * LCD_WIDTH;
  const bit: u3 = @truncate(y & 7);
  return (lcd_buffer[idx] & (@as(u8,1) << bit)) != 0;
}

const std = @import("std");
const lcd = @import("lcd");
const system_timer = @import("system_timer");
const hal = @import("hal");

const lcd_init = lcd.LcdInit {
    .width = 128,
    .height = 64,
    .delayms = system_timer.delayms,
    .external_vcc = false,
    .init_off = false,
    .lcd_type = .SSD1315,
    .orientation = .portrait,
    .write = hal.lcdWrite,
    .comscan_command = lcd.SSD1315_COMSCANDEC,
    .segremap_command = lcd.SSD1315_SEGREMAPDEC
};

var lcd_inst = lcd.LcdSSD1315 {
    .init_data = &lcd_init
};

pub fn init(allocator: std.mem.Allocator) lcd.LcdError!void {
    try lcd_inst.init(allocator);
    //todo
}

pub fn processTimerEvent() lcd.LcdError!void {
    //todo
}
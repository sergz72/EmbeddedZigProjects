const std = @import("std");
const lcd = @import("lcd");
const system_timer = @import("system_timer");
const hal = @import("hal");
const display = @import("display");
const font12 = @import("font12");

const main_font = font12.courierNew12ptFontInfo;

const lcd_init = lcd.LcdInit {
    .width = 128,
    .height = 64,
    .delayms = system_timer.delayms,
    .external_vcc = false,
    .init_off = false,
    .lcd_type = .SSD1315,
    .orientation = .landscape,
    .write = hal.lcdWrite,
    .comscan_command = lcd.SSD1315_COMSCANDEC,
    .segremap_command = lcd.SSD1315_SEGREMAPDEC
};

var lcd_instance = lcd.LcdSSD1315 {
    .init_data = &lcd_init
};

var disp = display.Display {
    .draw_char = display_draw_char,
    .rect_fill = display_rect_fill,
    .width = 10
};

var event_counter: usize = undefined;

fn display_draw_char(x: u16, y: u16, c: u8, inverted: bool) void {
    lcd_instance.canvas.drawChar(x, y, c, &main_font, inverted);
}

fn display_rect_fill(x: u16, y: u16, width: u16, height: u16, color: bool) void {
    _ = x;
    _ = y;
    _ = width;
    _ = height;
    _ = color;
    //not used
}

pub fn init(allocator: std.mem.Allocator) lcd.LcdError!void {
    try lcd_instance.init(allocator);
    try disp.init(allocator, 4, 13, 16, 0);
    disp.setChar(0, 0, 'S', false);
    disp.setChar(1, 0, 'E', false);
    disp.setChar(2, 0, 'T', false);
    disp.setChar(5, 0, 'F', false);
    disp.setChar(6, 0, 'A', false);
    disp.setChar(7, 0, 'C', false);
    disp.setChar(8, 0, 'T', false);
    disp.setChar(1, 1, '.', false);
    disp.setChar(4, 1, 'V', false);
    disp.setChar(6, 1, '.', false);
    disp.setChar(3, 2, 'm', false);
    disp.setChar(4, 2, 'A', false);
    disp.setChar(8, 2, '.', false);
    disp.setChar(5, 3, 'O', false);
    event_counter = 0;
}

pub fn processTimerEvent() lcd.LcdError!void {
    if (event_counter == 4) {
        event_counter = 0;
        try lcd_instance.update();
    } else {
        event_counter += 1;
    }
}
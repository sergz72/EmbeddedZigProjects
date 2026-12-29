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
var output_enabled: bool = undefined;
var vset: usize = undefined;
var iset: usize = undefined;
var wait_key_release: bool = undefined;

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

fn showOnOff() void {
    if (output_enabled) {
        disp.setChar(6, 3, 'N', false);
        disp.setChar(7, 3, ' ', false);
    } else {
        disp.setChar(6, 3, 'F', false);
        disp.setChar(7, 3, 'F', false);
    }
}

fn showVSet() void {
    disp.setChar(3, 1, '0' + @as(u8, @truncate((vset / 10) % 10)), false);
    disp.setChar(2, 1, '0' + @as(u8, @truncate((vset / 100) % 10)), false);
    disp.setChar(0, 1, '0' + @as(u8, @truncate((vset / 1000) % 10)), false);
}

fn showISet() void {
    disp.setChar(2, 2, '0' + @as(u8, @truncate(iset % 10)), false);
    disp.setChar(1, 2, '0' + @as(u8, @truncate((iset / 10) % 10)), false);
    disp.setChar(0, 2, '0' + @as(u8, @truncate((iset / 100) % 10)), false);
}

fn showVFact() void {
    const v = hal.getV();
    if (v > 9999) {
        disp.setChar(9, 1, 'r', false);
        disp.setChar(8, 1, 'r', false);
        disp.setChar(7, 1, 'E', false);
        disp.setChar(5, 1, 'E', false);
    } else {
        disp.setChar(9, 1, '0' + @as(u8, @truncate(v % 10)), false);
        disp.setChar(8, 1, '0' + @as(u8, @truncate((v / 10) % 10)), false);
        disp.setChar(7, 1, '0' + @as(u8, @truncate((v / 100) % 10)), false);
        disp.setChar(5, 1, '0' + @as(u8, @truncate(v / 1000)), false);
    }
}

fn showIFact() void {
    const i = hal.getI();
    if (i > 9999) {
        disp.setChar(9, 2, 'r', false);
        disp.setChar(7, 2, 'r', false);
        disp.setChar(6, 2, 'E', false);
        disp.setChar(5, 2, 'E', false);
    } else {
        disp.setChar(9, 2, '0' + @as(u8, @truncate(i % 10)), false);
        disp.setChar(7, 2, '0' + @as(u8, @truncate((i / 10) % 10)), false);
        disp.setChar(6, 2, '0' + @as(u8, @truncate((i / 100) % 10)), false);
        disp.setChar(5, 2, '0' + @as(u8, @truncate(i / 1000)), false);
    }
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
    output_enabled = false;
    vset = 3300;
    iset = 50;
    showOnOff();
    showVSet();
    showISet();
    wait_key_release = false;
}

fn update() void {
    showVFact();
    showIFact();
}

fn switchOnOff() void {
    output_enabled = !output_enabled;
    if (output_enabled) {
        hal.enableOutput();
        hal.rgbLedSetGreen(); // Set RGB LED to green when output is enabled
    } else {
        hal.disableOutput();
        hal.rgbLedOff(); // Turn off RGB LED when output is disabled
    }
    showOnOff();
}

fn setupEvent() void {
    //todo: Implement voltage/current setup logic
}

fn upEvent() void {
    //todo: Implement logic for up event
}

fn downEvent() void {
    //todo: Implement logic for down event
}

fn processKeyboardEvent() bool {
    const keyboard_status = hal.getKeyboardStatus();
    if (keyboard_status == .none) {
        wait_key_release = false;
        return false;
    }
    if (wait_key_release) {
        return false;
    }
    wait_key_release = true;
    switch (keyboard_status) {
        .k4 => switchOnOff(),
        .k3 => setupEvent(),
        .k2 => downEvent(),
        .k1 => upEvent(),
        else => {},
    }
    return false;
}

pub fn processTimerEvent() lcd.LcdError!void {
    if (processKeyboardEvent() or event_counter == 4) {
        event_counter = 0;
        update();
        try lcd_instance.update();
    } else {
        event_counter += 1;
    }
}
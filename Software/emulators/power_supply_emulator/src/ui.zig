const std = @import("std");
const lcd = @import("lcd");
const system_timer = @import("system_timer");
const hal = @import("hal");
const display = @import("display");
const font12 = @import("font12");

const MAX_SELECTED_DIGIT = 6;
const SETUP_TIMEOUT = 30;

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
var overload: bool = undefined;
var prev_overload: bool = undefined;
var wait_key_release: bool = undefined;
var prev_selected_digit: usize = undefined;
var selected_digit: usize = undefined;
var setup_timeout: usize = undefined;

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
    disp.setChar(3, 1, '0' + @as(u8, @truncate((hal.settings.vset / 10) % 10)), selected_digit == 1);
    disp.setChar(2, 1, '0' + @as(u8, @truncate((hal.settings.vset / 100) % 10)), selected_digit == 2);
    disp.setChar(0, 1, '0' + @as(u8, @truncate((hal.settings.vset / 1000) % 10)), selected_digit == 3);
}

fn showISet() void {
    disp.setChar(2, 2, '0' + @as(u8, @truncate((hal.settings.iset / 10) % 10)), selected_digit == 4);
    disp.setChar(1, 2, '0' + @as(u8, @truncate((hal.settings.iset / 100) % 10)), selected_digit == 5);
    disp.setChar(0, 2, '0' + @as(u8, @truncate((hal.settings.iset / 1000) % 10)), selected_digit == 6);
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
    wait_key_release = false;
    prev_selected_digit = 1;
    selected_digit = 0;
    setup_timeout = 0;
    overload = false;
    prev_overload = false;
    showOnOff();
    showVSet();
    showISet();
}

fn update() void {
    showVFact();
    showIFact();
}

fn switchOnOff() bool {
    output_enabled = !output_enabled;
    if (output_enabled) {
        hal.enableOutput();
        hal.rgbLedSetGreen(); // Set RGB LED to green when output is enabled
    } else {
        hal.disableOutput();
        hal.rgbLedOff(); // Turn off RGB LED when output is disabled
        overload = false;
        prev_overload = false;
    }
    showOnOff();
    return true;
}

fn setupEvent() bool {
    setup_timeout = SETUP_TIMEOUT;
    if (selected_digit == 0) {
        selected_digit = prev_selected_digit;
    } else if (selected_digit == MAX_SELECTED_DIGIT) {
        selected_digit = 1;
    } else {
        selected_digit += 1;
    }
    showVSet();
    showISet();
    return true;
}

fn upEvent() bool {
    if (selected_digit == 0) return false;
    setup_timeout = SETUP_TIMEOUT;
    switch (selected_digit) {
        1 => hal.settings.vset += 10,
        2 => hal.settings.vset += 100,
        3 => hal.settings.vset += 1000,
        4 => hal.settings.iset += 10,
        5 => hal.settings.iset += 100,
        else => hal.settings.iset += 1000,
    }
    if (hal.settings.vset > hal.VMAX) hal.settings.vset = hal.VMAX;
    if (hal.settings.iset > hal.IMAX) hal.settings.iset = hal.IMAX;
    showISet();
    showVSet();
    hal.setIV();
    return true;
}

fn downEvent() bool {
    if (selected_digit == 0) return false;
    setup_timeout = SETUP_TIMEOUT;
    var v: isize = @bitCast(hal.settings.vset);
    var i: isize = @bitCast(hal.settings.iset);
    switch (selected_digit) {
        1 => v -= 10,
        2 => v -= 100,
        3 => v -= 1000,
        4 => i -= 10,
        5 => i -= 100,
        else => i -= 1000,
    }
    if (v < 0) {hal.settings.vset = 0;} else {hal.settings.vset = @bitCast(v);}
    if (i < 0) {hal.settings.iset = 0;} else {hal.settings.iset = @bitCast(i);}
    showISet();
    showVSet();
    hal.setIV();
    return true;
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
    return switch (keyboard_status) {
        .k4 => switchOnOff(),
        .k3 => setupEvent(),
        .k2 => downEvent(),
        .k1 => upEvent(),
        else => false,
    };
}

fn checkTimeouts() bool {
    if (setup_timeout > 0) {
        setup_timeout -= 1;
        if (setup_timeout == 0) {
            prev_selected_digit = selected_digit;
            selected_digit = 0;
            showVSet();
            showISet();
            hal.saveSettings();
            return true;
        }
    }
    return false;
}

pub fn checkOverload() void {
    if (output_enabled) {
        overload = hal.getIOpaOutValue();
        if (overload != prev_overload) {
            prev_overload = overload;
            if (overload) {
                hal.rgbLedSetYellow();
            } else {
                hal.rgbLedSetGreen();
            }
        }
    }
}

pub fn processTimerEvent() lcd.LcdError!void {
    checkOverload();
    if (processKeyboardEvent() or checkTimeouts() or event_counter == 4) {
        event_counter = 0;
        update();
        try lcd_instance.update();
    } else {
        event_counter += 1;
    }
}
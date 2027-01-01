const std = @import("std");
const lcd = @import("lcd");
const system_timer = @import("system_timer");
const hal = @import("hal");
const display = @import("display");
const font23 = @import("font23");
const spi_lcd = @import("spi_lcd");

const MAX_SELECTED_DIGIT = 6;
const SETUP_TIMEOUT = 30;

const main_font = font23.jbMonoBold23FontInfo;

const SET_COLOR = spi_lcd.BLUE_COLOR;
const FACT_COLOR = spi_lcd.GREEN_COLOR;
const SELECTED_COLOR = spi_lcd.YELLOW_COLOR;

var lcd_instance = lcd.LcdST7789 {
    .spi_lcd = .{
        .interface = .{
            .writer = hal.lcdWriter,
            .dc_set = hal.lcdDcSet,
            .cs_set = hal.lcdCsSet,
            .set_window = lcd.LcdST7789.setWindow
        },
        .width = 240,
        .height = 135,
        .ctx = undefined
    },
    .reset_set = hal.lcdResetSet,
    .delayms = system_timer.delayms
};

var disp = display.Display {
    .draw_char = displayDrawChar,
    .rect_fill = displayRectFill,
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

fn displayDrawChar(x: u16, y: u16, c: u8, text_color: u16, bk_color: u16) void {
    lcd_instance.spi_lcd.drawChar(@truncate(x), @truncate(y), c, &main_font, text_color, bk_color);
}

fn displayRectFill(x: u16, y: u16, width: u16, height: u16, color: u16) void {
    _ = x;
    _ = y;
    _ = width;
    _ = height;
    _ = color;
    //not used
}

fn showOnOff() void {
    if (output_enabled) {
        disp.setChar(6, 3, 'N');
        disp.setChar(7, 3, ' ');
    } else {
        disp.setChar(6, 3, 'F');
        disp.setChar(7, 3, 'F');
    }
}

fn getColor(selected: usize) u16 {
    return if (selected_digit == selected) SELECTED_COLOR else SET_COLOR;
}

fn showVSet() void {
    disp.setCharWithColor(3, 1, '0' + @as(u8, @truncate((hal.settings.vset / 10) % 10)), getColor(1));
    disp.setCharWithColor(2, 1, '0' + @as(u8, @truncate((hal.settings.vset / 100) % 10)), getColor(2));
    disp.setCharWithColor(0, 1, '0' + @as(u8, @truncate((hal.settings.vset / 1000) % 10)), getColor(3));
}

fn showISet() void {
    disp.setCharWithColor(2, 2, '0' + @as(u8, @truncate((hal.settings.iset / 10) % 10)), getColor(4));
    disp.setCharWithColor(1, 2, '0' + @as(u8, @truncate((hal.settings.iset / 100) % 10)), getColor(5));
    disp.setCharWithColor(0, 2, '0' + @as(u8, @truncate((hal.settings.iset / 1000) % 10)), getColor(6));
}

fn showVFact() void {
    const v = hal.getV();
    if (v > 9999) {
        disp.setChar(9, 1, 'r');
        disp.setChar(8, 1, 'r');
        disp.setChar(7, 1, 'E');
        disp.setChar(5, 1, 'E');
    } else {
        disp.setChar(9, 1, '0' + @as(u8, @truncate(v % 10)));
        disp.setChar(8, 1, '0' + @as(u8, @truncate((v / 10) % 10)));
        disp.setChar(7, 1, '0' + @as(u8, @truncate((v / 100) % 10)));
        disp.setChar(5, 1, '0' + @as(u8, @truncate(v / 1000)));
    }
}

fn showIFact() void {
    const i = hal.getI();
    if (i > 9999) {
        disp.setChar(9, 2, 'r');
        disp.setChar(7, 2, 'r');
        disp.setChar(6, 2, 'E');
        disp.setChar(5, 2, 'E');
    } else {
        disp.setChar(9, 2, '0' + @as(u8, @truncate(i % 10)));
        disp.setChar(7, 2, '0' + @as(u8, @truncate((i / 10) % 10)));
        disp.setChar(6, 2, '0' + @as(u8, @truncate((i / 100) % 10)));
        disp.setChar(5, 2, '0' + @as(u8, @truncate(i / 1000)));
    }
}

pub fn init(allocator: std.mem.Allocator) error{OutOfMemory}!void {
    lcd_instance.spi_lcd.ctx = &lcd_instance;
    lcd_instance.init(lcd.ST7789_MADCTL_MX | lcd.ST7789_MADCTL_MV);
    try disp.init(allocator, 4, main_font.character_width + main_font.character_spacing, main_font.character_height, 0);
    for (0..4) |row| {
        disp.initChar(0, row, SET_COLOR, spi_lcd.BLACK_COLOR);
        disp.initChar(1, row, SET_COLOR, spi_lcd.BLACK_COLOR);
        disp.initChar(2, row, SET_COLOR, spi_lcd.BLACK_COLOR);
        disp.initChar(3, row, SET_COLOR, spi_lcd.BLACK_COLOR);
        disp.initChar(4, row, spi_lcd.WHITE_COLOR, spi_lcd.BLACK_COLOR);
        disp.initChar(5, row, FACT_COLOR, spi_lcd.BLACK_COLOR);
        disp.initChar(6, row, FACT_COLOR, spi_lcd.BLACK_COLOR);
        disp.initChar(7, row, FACT_COLOR, spi_lcd.BLACK_COLOR);
        disp.initChar(8, row, FACT_COLOR, spi_lcd.BLACK_COLOR);
        disp.initChar(9, row, FACT_COLOR, spi_lcd.BLACK_COLOR);
    }
    disp.initChar(3, 2, spi_lcd.WHITE_COLOR, spi_lcd.BLACK_COLOR);

    disp.setChar(0, 0, 'S');
    disp.setChar(1, 0, 'E');
    disp.setChar(2, 0, 'T');
    disp.setChar(5, 0, 'F');
    disp.setChar(6, 0, 'A');
    disp.setChar(7, 0, 'C');
    disp.setChar(8, 0, 'T');
    disp.setChar(1, 1, '.');
    disp.setChar(4, 1, 'V');
    disp.setChar(6, 1, '.');
    disp.setChar(3, 2, 'm');
    disp.setChar(4, 2, 'A');
    disp.setChar(8, 2, '.');
    disp.setChar(5, 3, 'O');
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
    hal.setIV();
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

pub fn processTimerEvent() void {
    checkOverload();
    if (processKeyboardEvent() or checkTimeouts() or event_counter == 4) {
        event_counter = 0;
        update();
    } else {
        event_counter += 1;
    }
}

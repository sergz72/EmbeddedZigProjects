const std = @import("std");
const board = @import("nucleo");
const rcc = @import("rcc");
const system_timer = @import("system_timer");

var led_green_status: bool = undefined;
var led_red_status: bool = undefined;
var led_yellow_status: bool = undefined;

pub const panic = std.debug.no_panic;

export fn ExitRun0Mode() callconv(.c) void {
}

export fn SystemInit() callconv(.c) void {
    led_green_status = false;
    led_red_status = false;
    led_yellow_status = false;
    system_timer.delayInit(system_timer.init_div8);
    board.initLeds(false);
}

pub fn ledGreenToggle() void {
    led_green_status = !led_green_status;
    if (led_green_status) {
        board.ledGreenOn();
    } else {
        board.ledGreenOff();
    }
}

pub fn ledRedToggle() void {
    led_red_status = !led_red_status;
    if (led_red_status) {
        board.ledRedOn();
    } else {
        board.ledRedOff();
    }
}

pub fn ledYellowToggle() void {
    led_yellow_status = !led_yellow_status;
    if (led_yellow_status) {
        board.ledYellowOn();
    } else {
        board.ledYellowOff();
    }
}

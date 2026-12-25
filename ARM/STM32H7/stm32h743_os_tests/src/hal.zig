const std = @import("std");
const board = @import("board");
const rcc = @import("rcc");
const system_timer = @import("system_timer");
const shell = @import("shell");
const iwdg = @import("iwdg");
const scb = @import("scb");
const cpu = @import("cpu");
const os_timer = @import("os_timer");

var led_green_status: bool = undefined;
var led_red_status: bool = undefined;
var led_yellow_status: bool = undefined;
pub var timer_interrupt: bool = undefined;
pub var sh: *shell.Shell = undefined;

pub const panic = std.debug.no_panic;

export fn ExitRun0Mode() callconv(.c) void {
}

fn usartCallback(c: u8) void {
    sh.processChar(0, c);
}

fn initClock() void {
    rcc.hseOn(true);
    rcc.clockSwitch(.hse);
    cpu.setAll(board.HSE_FREQUENCY);
    rcc.lsiOn();
}

export fn SystemInit() callconv(.c) void {
    led_green_status = false;
    led_red_status = false;
    led_yellow_status = false;
    initClock();
    system_timer.delayInit(system_timer.init_div8);
    board.initLeds(false);
    board.initUsart(115200, &usartCallback, false);
    os_timer.init();
    if (!iwdg.iwdg1.init(10000)) {
        while (true) {}
    }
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

pub fn reboot() void {
    scb.reboot();
}

pub fn wdtReset() void {
    iwdg.iwdg1.reload();
}

pub fn getResetCause() []const u8 {
    return rcc.getResetCause();
}

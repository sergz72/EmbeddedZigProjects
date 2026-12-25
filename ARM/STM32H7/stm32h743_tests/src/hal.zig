const std = @import("std");
const board = @import("board");
const rcc = @import("rcc");
const system_timer = @import("system_timer");
const lptim = @import("lptim");
const shell = @import("shell");
const iwdg = @import("iwdg");
const scb = @import("scb");
const cpu = @import("cpu");
const nvic = @import("nvic");
const interrupts = @import("interrupts");

const TIMER_INSTANCE = lptim.lptim1;

const RTC_TIMEOUT = 100000;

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
    rcc.hsi48On();
    rcc.lsiOn();
}

fn initTimer() void {
    rcc.rcc.enr[0].hp.apb1l.lptim1 = true;
    rcc.rcc.d1ccipr.ckpersel = .hse;
    lptim.initTimer(1, .per, .div128, 62500 - 1);
    nvic.enableInterrupt(interrupts.Interrupt.LPTIM1.toU8());
    timer_interrupt = false;
}

export fn SystemInit() callconv(.c) void {
    led_green_status = false;
    led_red_status = false;
    led_yellow_status = false;
    initClock();
    system_timer.delayInit(system_timer.init_div8);
    board.initLeds(false);
    board.initUsart(115200, &usartCallback, false);
    initTimer();
    if (!iwdg.iwdg1.init(10000)) {
        while (true) {}
    }
}

pub inline fn startTimer() void {
    TIMER_INSTANCE.cr.cntstrt = true;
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

export fn LPTIM1_IRQHandler() callconv(.c) void {
    if (TIMER_INSTANCE.isr.arrm) {
        timer_interrupt = true;
        // clear interrupt flag
        TIMER_INSTANCE.icr = lptim.LptimIr{.arrm = true};
    }
}

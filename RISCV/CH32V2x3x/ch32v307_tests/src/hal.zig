const std = @import("std");
const rcc = @import("rcc");
const cpu = @import("cpu");
const system_timer = @import("system_timer");
const pfic = @import("pfic");
const interrupts = @import("interrupts");
const timer = @import("timer");
const shell = @import("shell");
const iwdg = @import("iwdg");
const flash = @import("flash");
const rng = @import("rng");
const rtc = @import("rtc");
const board = @import("board");

pub const panic = std.debug.no_panic;

const TIMER_INSTANCE = timer.gptm4;

const I2C_TIMEOUT = 10000;

pub var timer_interrupt: bool = undefined;
pub var sh: *shell.Shell = undefined;
var led_status: bool = undefined;

fn TIM4IRQHandler() callconv(.c) void {
    if (TIMER_INSTANCE.intfr.uif) {
        timer_interrupt = true;
        // clear interrupt flag
        TIMER_INSTANCE.intfr = timer.TimerIntfr{};
    }
}

export fn TIM4_IRQHandler() callconv(.naked) void {
    asm volatile(
        \\ call %[handler_fn]
        \\ mret
        :
        : [handler_fn] "i" (&TIM4IRQHandler)
    );
}

inline fn initTimer() void {
    TIMER_INSTANCE.psc = @truncate(cpu.cpu.current_frequency / 10000 - 1);
    TIMER_INSTANCE.atrlr.value16 = 10000 - 1; //1 second interval
    TIMER_INSTANCE.dmaintenr = timer.TimerDmaIntEnr{.uie = true};
    pfic.interruptEnable(interrupts.Interrupt.TIM4.toU8());
    timer_interrupt = false;
}

inline fn initClock() void {
    rcc.setSystemClockTo48MHz();
    rcc.enableLsi();
}

export fn SystemInit() callconv(.c) void {
    led_status = false;
    board.init();
    initClock();
    system_timer.delayInit();
    rcc.rcc.ahbpcenr = rcc.RccCfgrAhbpcEnr{.crcen = true};
    rcc.rcc.apb1pcenr = rcc.RccCfgrApb1pcEnr{.tim4en = true};
    board.initUsart(115200, &usartCallback);
    board.initFlashSpi(.div32);
    board.initEepromI2c(100000);
    initTimer();
    rtc.init();
    rng.init();
    //if (!iwdg.iwdg.init(10000)) {
    //    while (true) {}
    //}
}

fn usartCallback(data: u8) void {
    sh.processChar(0, data);
}

pub inline fn startTimer() void {
    TIMER_INSTANCE.ctlr1 = timer.TimerCtlr1{.cen = true, .apre = true};
}

pub fn ledToggle() void {
    led_status = !led_status;
    if (led_status) {
        board.ledBlueOn();
    } else {
        board.ledBlueOff();
    }
}

pub fn flashWrite(address: usize, data: []const u8) flash.FlashError!void {
    flash.flashUnlock();
    defer flash.flashLock();
    try flash.write(address, data);
}

pub fn flashSectorErase(address: usize) flash.FlashError!void {
    flash.flashUnlock();
    defer flash.flashLock();
    try flash.pageErase(address);
}

pub fn reboot() void {
    pfic.systemReset();
}

pub fn wdtReset() void {
    //iwdg.iwdg.reload();
}

pub fn getResetCause() []const u8 {
    return rcc.getResetCause();
}

pub fn i2cScan(channel: usize, address: u10) [2]u8 {
    if (channel != 0)
        return [2]u8{'e', 'c'};
    board.EEPROM_I2C_INSTANCE.scan(address, I2C_TIMEOUT) catch |err| {
        const e: []const u8 = @errorName(err);
        return [2]u8{e[0], e[1]};
    };
    return [2]u8{0,0};
}

pub fn spiSendReceive(channel: usize, wdata: []const u8, rdata: []u8) bool {
    _ = channel;
    board.flashCsSet(false);
    board.FLASH_SPI_INSTANCE.sendReceivePoll8(wdata, rdata);
    board.flashCsSet(true);
    return true;
}

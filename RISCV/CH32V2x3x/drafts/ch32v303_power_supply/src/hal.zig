const std = @import("std");
const rcc = @import("rcc");
const gpio = @import("gpio");
const afio = @import("afio");
const cpu = @import("cpu");
const system_timer = @import("system_timer");
const pfic = @import("pfic");
const interrupts = @import("interrupts");
const timer = @import("timer");
const shell = @import("shell");
const iwdg = @import("iwdg");
const flash = @import("flash");
const board = @import("board");
const adc = @import("adc");
const dac = @import("dac");
const opa = @import("opa");
const i2c = @import("i2c");

pub const panic = std.debug.no_panic;

const TIMER_INSTANCE = timer.gptm4;

const I2C_INSTANCE = i2c.i2c1;
const I2C_PORT = gpio.gpiob;
//--------------------------
const I2C_SCL_PIN = 6;
const I2C_SCL_PIN_MASK = 1 << I2C_SCL_PIN;
//--------------------------
const I2C_SDA_PIN = 7;
const I2C_SDA_PIN_MASK = 1 << I2C_SDA_PIN;
//--------------------------
const I2C_SPEED = 100000;
const I2C_TIMEOUT = 10000;

const ENABLE_PIN = 9;
const ENABLE_PIN_MASK = 1 << ENABLE_PIN;
const ENABLE_PORT = gpio.gpiob;

const KEY1_PIN = 15;
const KEY1_PIN_MASK = 1 << KEY1_PIN;
const KEY2_PIN = 10;
const KEY2_PIN_MASK = 1 << KEY2_PIN;
const KEY3_PIN = 9;
const KEY3_PIN_MASK = 1 << KEY3_PIN;
const KEY4_PIN = 8;
const KEY4_PIN_MASK = 1 << KEY4_PIN;
const KEY_PORT = gpio.gpioa;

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
    TIMER_INSTANCE.atrlr.value16 = 1000 - 1; //0.1 second interval
    TIMER_INSTANCE.dmaintenr = timer.TimerDmaIntEnr{.uie = true};
    pfic.interruptEnable(interrupts.Interrupt.TIM4.toU8());
    timer_interrupt = false;
}

inline fn initClock() void {
    rcc.setSystemClockTo48MHz();
    rcc.enableLsi();
}

pub fn initI2c() void {
    rcc.rcc.apb1pcenr.i2c1en = true;
    I2C_PORT.init(I2C_SCL_PIN_MASK|I2C_SDA_PIN_MASK, gpio.GpioModeOutputFastSpeed | gpio.GpioCnfAlternateOpenDrain);
    I2C_INSTANCE.initMaster(I2C_SPEED);
}

inline fn initGpio() void {
    KEY_PORT.set(KEY1_PIN_MASK|KEY2_PIN_MASK|KEY3_PIN_MASK|KEY4_PIN_MASK); // pullups
    KEY_PORT.init(KEY1_PIN_MASK|KEY2_PIN_MASK|KEY3_PIN_MASK|KEY4_PIN_MASK, gpio.GpioModeInput | gpio.GpioCnfInputPullupPulldown);
    disableOutput();
    ENABLE_PORT.init(ENABLE_PIN_MASK, gpio.GpioModeOutputSlowSpeed | gpio.GpioCnfOutputOpenDrain);
}

export fn SystemInit() callconv(.c) void {
    led_status = false;
    initClock();
    board.init();
    system_timer.delayInit();
    rcc.rcc.apb1pcenr = rcc.RccCfgrApb1pcEnr{.tim4en = true};
    initGpio();
    initTimer();
    initI2c();
    if (!iwdg.init(10000)) {
        while (true) {}
    }
}

pub inline fn startTimer() void {
    TIMER_INSTANCE.ctlr1 = timer.TimerCtlr1{.cen = true, .apre = true};
}

pub fn ledToggle() void {
    led_status = !led_status;
    if (led_status) {
        board.ledOn();
    } else {
        board.ledOff();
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
    iwdg.reload();
}

pub fn disableOutput() void {
    ENABLE_PORT.set(ENABLE_PIN_MASK);
}

pub fn enableOutput() void {
    ENABLE_PORT.clear(ENABLE_PIN_MASK);
}

pub fn lcdWrite(command: u8, data: []const u8) bool {
    _ = command;
    _ = data;
    return false;
}
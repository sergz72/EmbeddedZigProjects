const std = @import("std");
const system_timer = @import("system_timer");
const board = @import("board");
const rcc = @import("rcc");
const tim = @import("tim");
const cpu = @import("cpu");
const nvic = @import("nvic");
const interrupts = @import("interrupts");
const iwdg = @import("iwdg");
const gpio = @import("gpio");
const gpdma = @import("gpdma");

const TIMER_INSTANCE = tim.tim7;

const HUB75_PORT = gpio.gpioe;
const HUB75_R0_PIN = 0;
const HUB75_R0_PIN_MASK = 1 << HUB75_R0_PIN;
const HUB75_G0_PIN = 1;
const HUB75_G0_PIN_MASK = 1 << HUB75_G0_PIN;
const HUB75_B0_PIN = 2;
const HUB75_B0_PIN_MASK = 1 << HUB75_B0_PIN;
const HUB75_R1_PIN = 3;
const HUB75_R1_PIN_MASK = 1 << HUB75_R1_PIN;
const HUB75_G1_PIN = 4;
const HUB75_G1_PIN_MASK = 1 << HUB75_G1_PIN;
const HUB75_B1_PIN = 5;
const HUB75_B1_PIN_MASK = 1 << HUB75_B1_PIN;
const HUB75_A_PIN = 6;
const HUB75_A_PIN_MASK = 1 << HUB75_A_PIN;
const HUB75_B_PIN = 7;
const HUB75_B_PIN_MASK = 1 << HUB75_B_PIN;
const HUB75_C_PIN = 8;
const HUB75_C_PIN_MASK = 1 << HUB75_C_PIN;
const HUB75_D_PIN = 9;
const HUB75_D_PIN_MASK = 1 << HUB75_D_PIN;
const HUB75_E_PIN = 10;
const HUB75_E_PIN_MASK = 1 << HUB75_E_PIN;
const HUB75_CLK_PIN = 11;
const HUB75_CLK_PIN_MASK = 1 << HUB75_CLK_PIN;
const HUB75_LATCH_PIN = 12;
const HUB75_LATCH_PIN_MASK = 1 << HUB75_LATCH_PIN;
const HUB75_OE_PIN = 13;
const HUB75_OE_PIN_MASK = 1 << HUB75_OE_PIN;
const HUB75_GPIO_INIT: gpio.GpioInit = .{
    .mode = .output,
    .speed = .very_high
};

var led_status: bool = undefined;
pub var timer_interrupt: bool = undefined;
var lli: [8]gpdma.GpdmaLinkedListItem = undefined;

export fn TIM7_IRQHandler() callconv(.c) void {
    if (TIMER_INSTANCE.sr.u) {
        timer_interrupt = true;
        // clear interrupt flag
        TIMER_INSTANCE.sr = tim.Timr{};
    }
}

inline fn initTimer() void {
    rcc.rcc.hpenr.apb1l.tim7en = true;
    TIMER_INSTANCE.psc = @truncate(cpu.cpu.pclk1_frequency / 10000 - 1);
    TIMER_INSTANCE.arr = 10000 - 1; //1 second interval
    TIMER_INSTANCE.dier = .{.u = true};
    nvic.enableInterrupt(interrupts.Interrupt.TIM7.toU8());
    timer_interrupt = false;
}

pub inline fn startTimer() void {
    TIMER_INSTANCE.cr1 = .{.cen = true, .arpe = true};
}

fn initClock() void {
    rcc.hsi48On();
    rcc.lsiOn();
}

fn initHub75() void {
    rcc.rcc.hpenr.ahb1.gpdma1en = true;
    rcc.rcc.hpenr.ahb2.gpioeen = true;
    HUB75_PORT.setPins(HUB75_OE_PIN_MASK);
    HUB75_PORT.init(
        HUB75_R0_PIN_MASK | HUB75_G0_PIN_MASK | HUB75_B0_PIN_MASK |
            HUB75_R1_PIN_MASK | HUB75_G1_PIN_MASK | HUB75_B1_PIN_MASK |
            HUB75_A_PIN_MASK | HUB75_B_PIN_MASK | HUB75_C_PIN_MASK |
            HUB75_D_PIN_MASK | HUB75_E_PIN_MASK | HUB75_CLK_PIN_MASK |
            HUB75_LATCH_PIN_MASK | HUB75_OE_PIN_MASK,
        HUB75_GPIO_INIT);
}

export fn SystemInit() callconv(.c) void {
    led_status = false;
    board.init(false, 48000000, rcc.PllCharacteristicsH563);
    initClock();
    initTimer();
    initHub75();
    //if (!iwdg.iwdg.init(10000)) {
    //    while (true) {}
    //}
}

pub fn ledToggle() void {
    led_status = !led_status;
    if (led_status) {
        board.ledGreenOn();
    } else {
        board.ledGreenOff();
    }
}

pub fn wdtReset() void {
    //iwdg.iwdg.reload();
}

pub fn startHub75Dma(dma_buffer: []u16) void {
    _ = dma_buffer;
    //todo: linked list setup
    //gpdma.gpdma1.channels[0].startLliTransfer(&lli[0]);
}
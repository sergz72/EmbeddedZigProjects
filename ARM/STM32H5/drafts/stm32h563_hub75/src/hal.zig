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

const PERIODIC_TIMER_INSTANCE = tim.tim7;
const HUB75_TIMER_INSTANCE = tim.tim6;

const HUB75_DMA_CHANNEL = 1;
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
const HUB75_REFRESH_FREQUENCY = 50;

const hub75DmaChannelInit = gpdma.GpdmaLliTransferMemoryToPeripheralInit{
    .reqsel = .tim6_upd,
    .lli = &lli[0],
    .size = .half_word,
    .peripheral_address = @intFromPtr(&HUB75_PORT.odr)
};

var led_status: bool = undefined;
pub var timer_interrupt: bool = undefined;
var lli: [8]gpdma.GpdmaLliMemoryToPeripheral = undefined;

export fn TIM7_IRQHandler() callconv(.c) void {
    if (PERIODIC_TIMER_INSTANCE.sr.u) {
        timer_interrupt = true;
        // clear interrupt flag
        PERIODIC_TIMER_INSTANCE.sr = tim.Timr{};
    }
}

inline fn initPeriodicTimer() void {
    rcc.rcc.hpenr.apb1l.tim7en = true;
    PERIODIC_TIMER_INSTANCE.psc = @truncate(cpu.cpu.pclk1_frequency / 10000 - 1);
    PERIODIC_TIMER_INSTANCE.arr = 10000 - 1; //1 second interval
    PERIODIC_TIMER_INSTANCE.dier = tim.Timr{.u = true};
    nvic.enableInterrupt(interrupts.Interrupt.TIM7.toU8());
    timer_interrupt = false;
}

inline fn initHub75Timer(frequency: usize) void {
    rcc.rcc.hpenr.apb1l.tim6en = true;
    HUB75_TIMER_INSTANCE.psc = 0;
    HUB75_TIMER_INSTANCE.arr = cpu.cpu.pclk1_frequency / frequency - 1;
    HUB75_TIMER_INSTANCE.dier = tim.Timr{.ud = true};
}

pub inline fn startTimer() void {
    PERIODIC_TIMER_INSTANCE.cr1 = tim.TimCr1{.cen = true, .arpe = true};
}

pub inline fn startHub75Timer() void {
    HUB75_TIMER_INSTANCE.cr1 = tim.TimCr1{.cen = true, .arpe = true};
}

fn initClock() void {
    rcc.hsi48On();
    rcc.lsiOn();
}

inline fn setHub75Oe() void {
    HUB75_PORT.setPins(HUB75_OE_PIN_MASK);
}

fn initHub75() void {
    rcc.rcc.hpenr.ahb1.gpdma1en = true;
    rcc.rcc.hpenr.ahb2.gpioeen = true;
    setHub75Oe();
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
    board.init(false, 96000000, rcc.PllCharacteristicsH563);
    initClock();
    initPeriodicTimer();
    initHub75();
    //if (!iwdg.iwdg.init(10000)) {
    //    while (true) {}
    //}
}

pub inline fn ledErrorOn() void {
    board.ledRedOn();
}

pub inline fn ledProcessingOn() void {
    board.ledYellowOn();
}

pub inline fn ledProcessingOff() void {
    board.ledYellowOff();
}

pub fn ledTimerToggle() void {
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
    var len = dma_buffer.len;
    var buffer_ptr = @intFromPtr(dma_buffer.ptr);
    for (0..8) |lli_idx| {
        const llip = &lli[lli_idx];
        const l = if (len > 0x7FFF) 0x7FFF else len;
        llip.br1 = gpdma.GpdmaBr1{.bndt = @truncate(l << 1)};
        llip.sar = buffer_ptr;
        len -= l;
        if (len == 0) {
            llip.llr = gpdma.GpdmaLlr{.la = @truncate(@intFromPtr(&lli[0])), .ub1 = true, .usa = true, .ull = true};
            break;
        } else {
            llip.llr = gpdma.GpdmaLlr{.la = @truncate(@intFromPtr(&lli[lli_idx + 1])), .ub1 = true, .usa = true, .ull = true};
        }
        buffer_ptr += l * 2;
    }
    const timer_frequency = dma_buffer.len * HUB75_REFRESH_FREQUENCY;
    initHub75Timer(timer_frequency);
    gpdma.gpdma1.channels[HUB75_DMA_CHANNEL].prepareLliTransferMemoryToPeripheral(&hub75DmaChannelInit);
    startHub75Timer();
}

pub fn stopHub75Dma() void {
    gpdma.gpdma1.channels[HUB75_DMA_CHANNEL].disable();
    HUB75_TIMER_INSTANCE.cr1 = tim.TimCr1{};
    setHub75Oe();
}

export fn GPDMA1_Channel1_IRQHandler() callconv(.c) void {
    setHub75Oe();
    gpdma.gpdma1.channels[HUB75_DMA_CHANNEL].clearInterruptFlags();
    board.ledRedOn();
}

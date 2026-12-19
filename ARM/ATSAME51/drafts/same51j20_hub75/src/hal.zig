const std = @import("std");
const tc = @import("tc");
const sercom = @import("sercom");
const dmac = @import("dmac");
const mclk = @import("mclk");
const gclk = @import("gclk");
const cpu = @import("cpu");
const nvic = @import("nvic");
const interrupts = @import("interrupts");
const board = @import("board");
const wdt = @import("wdt");
const port = @import("port");
const dsu = @import("dsu");
const pac = @import("pac");

const LED_RED_PIN = 11;
const LED_RED_PIN_MASK = 1 << LED_RED_PIN;
const LED_RED_PORT = 0;
const LED_YELLOW_PIN = 10;
const LED_YELLOW_PIN_MASK = 1 << LED_YELLOW_PIN;
const LED_YELLOW_PORT = 0;

const PERIODIC_TIMER_INSTANCE = tc.tc5_16;
const HUB75_TIMER_INSTANCE = tc.tc4_16;

const HUB75_REFRESH_FREQUENCY = 50;
const HUB75_DMA_CHANNEL = 1;
const HUB75_PORT = 1;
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

pub var timer_interrupt: bool = undefined;
pub var usart_callback: *const fn (data: u8) void = undefined;
var dma_descriptors: [8]dmac.DmacDescriptor = undefined;

export fn TC5_Handler() callconv(.c) void {
    PERIODIC_TIMER_INSTANCE.intflag = .{ .mc0 = true };
    timer_interrupt = true;
}

inline fn clocksInit() void {
    //Periodic timer
    mclk.mclk.apbcmask.tc5 = true;
    //HUB75 timer
    mclk.mclk.apbcmask.tc4 = true;
    gclk.channelEnable(.tc4_tc5, 0);
}

inline fn periodicTimerInit() void {
    timer_interrupt = false;
    PERIODIC_TIMER_INSTANCE.initTimerInterrupt(@truncate(cpu.cpu.current_frequency / 10240), .div1024);
    nvic.enableInterrupt(interrupts.Interrupt.TC5.toU8());
}

inline fn hub75TimerInit(frequency: usize) void {
    HUB75_TIMER_INSTANCE.initTimerForDma(@truncate(cpu.cpu.current_frequency / frequency), .div1);
}

inline fn dsuInit() void {
    pac.pac.wrctrl = pac.PacWrctrl{.key = .clr, .perid = .dsu};
}

inline fn dmaInit() void {
    dmac.init();
}

fn hub75Init() void {
    setHub75Oe();
    port.ports[HUB75_PORT].dirset = 
        HUB75_R0_PIN_MASK | HUB75_G0_PIN_MASK | HUB75_B0_PIN_MASK |
        HUB75_R1_PIN_MASK | HUB75_G1_PIN_MASK | HUB75_B1_PIN_MASK |
        HUB75_A_PIN_MASK | HUB75_B_PIN_MASK | HUB75_C_PIN_MASK |
        HUB75_D_PIN_MASK | HUB75_E_PIN_MASK | HUB75_CLK_PIN_MASK |
        HUB75_LATCH_PIN_MASK | HUB75_OE_PIN_MASK;
}

fn ledsInit() void {
    ledErrorOff();
    ledProcessingOff();
    port.ports[LED_RED_PORT].dirset = LED_RED_PIN_MASK;
    port.ports[LED_YELLOW_PORT].dirset = LED_YELLOW_PIN_MASK;
}

fn usartCallback(data: u8) void {
    usart_callback(data);
}

export fn SystemInit() callconv(.c) void {
    board.init(100_000_000, 500000, &usartCallback, false);
    clocksInit();
    ledsInit();
    dmaInit();
    dsuInit();
    periodicTimerInit();
    hub75Init();
    wdt.init(1000);
}

pub inline fn startTimer() void {
    PERIODIC_TIMER_INSTANCE.ctrla.enable = true;
}

inline fn startHub75Timer() void {
    HUB75_TIMER_INSTANCE.ctrla.enable = true;
}

inline fn setHub75Oe() void {
    port.ports[HUB75_PORT].outset = HUB75_OE_PIN_MASK;
}

pub fn wdtReset() void {
    wdt.reset();
}

pub inline fn ledErrorOn() void {
    port.ports[LED_RED_PORT].outclr = LED_RED_PIN_MASK;
}

pub inline fn ledErrorOff() void {
    port.ports[LED_RED_PORT].outset = LED_RED_PIN_MASK;
}

pub inline fn ledProcessingOn() void {
    port.ports[LED_YELLOW_PORT].outclr = LED_YELLOW_PIN_MASK;
}

pub inline fn ledProcessingOff() void {
    port.ports[LED_YELLOW_PORT].outset = LED_YELLOW_PIN_MASK;
}

pub inline fn ledTimerToggle() void {
    board.ledToggle();
}

pub fn startHub75Dma(dma_buffer: []u16) void {
    const dma_init: dmac.DmaChannelInitMemoryToPeripheralWithLli = .{
        .channel = HUB75_DMA_CHANNEL,
        .beatsize = .hword,
        .length = dma_buffer.len,
        .srcaddr = @intFromPtr(dma_buffer.ptr),
        .dstaddr = @intFromPtr(&port.ports[HUB75_PORT].out),
        .trigsrc = .tc4_mc0,
        .descriptors = &dma_descriptors,
    };
    dmac.initMemoryToPeripheralWithLli(&dma_init, true);
    nvic.enableInterrupt(interrupts.Interrupt.DMAC_2.toU8());
    const timer_frequency = dma_buffer.len * HUB75_REFRESH_FREQUENCY;
    hub75TimerInit(timer_frequency);
    dmac.channelEnable(HUB75_DMA_CHANNEL);
    startHub75Timer();
}

pub fn stopHub75Dma() void {
    dmac.channelDisable(HUB75_DMA_CHANNEL);
    HUB75_TIMER_INSTANCE.ctrla.enable = false;
    setHub75Oe();
}

pub fn crc32(data: []const align(4) u8) u32 {
    if (data.len == 0 or data.len & 3 != 0) return 0;
    const d = std.mem.bytesAsSlice(u32, data);
    return dsu.crc32(d) catch {
        return 0;
    };
}

export fn DMAC_1_Handler() callconv(.c) void {
    setHub75Oe();
    dmac.clearInterruptFlags(HUB75_DMA_CHANNEL);
    ledErrorOn();
}

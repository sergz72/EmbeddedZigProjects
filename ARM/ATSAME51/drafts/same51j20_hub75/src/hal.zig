const tc = @import("tc");
const sercom = @import("sercom");
const dmac = @import("dmac");
const ws2812 = @import("ws2812");
const mclk = @import("mclk");
const gclk = @import("gclk");
const cpu = @import("cpu");
const nvic = @import("nvic");
const interrupts = @import("interrupts");
const board = @import("board");
const wdt = @import("wdt");
const port = @import("port");

const PERIODIC_TIMER_INSTANCE = tc.tc5_16;
const HUB75_TIMER_INSTANCE = tc.tc4_16;

const WS2812_INSTANCE = sercom.sercom1;
const WS2812_PORT = 1;
const WS2812_TX_PIN = 23;
const WS2812_TX_PIN_MASK = 1 << WS2812_TX_PIN;
const WS2812_DOPO = 2;
const WS2812_DMA_CHANNEL = 1;
const WS2812_BRIGHTNESS = 20;

const HUB75_REFRESH_FREQUENCY = 50;
const HUB75_DMA_CHANNEL = 2;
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
pub var ws2812_instance = ws2812.Ws2812Spi{.spi_send = ws2812SpiSend, .led_count = 1, .start_pause = 20, .end_pause = 20};
pub var usart_callback: *const fn (data: u8) void = undefined;
var dma_descriptors: [8]dmac.DmacDescriptor = undefined;

export fn TC5_Handler() callconv(.c) void {
    PERIODIC_TIMER_INSTANCE.intflag = .{ .mc0 = true };
    timer_interrupt = true;
}

inline fn clocksInit() void {
    //WS2812
    mclk.mclk.apbamask.sercom1 = true;
    gclk.channelEnable(.sercom1_core, 0);
    //Periodic timer
    mclk.mclk.apbcmask.tc5 = true;
    //HUB75 timer
    mclk.mclk.apbcmask.tc4 = true;
    gclk.channelEnable(.tc4_tc5, 0);
}

inline fn periodicTimerInit() void {
    timer_interrupt = false;
    PERIODIC_TIMER_INSTANCE.initTimerInterrupt(@truncate(cpu.cpu.current_frequency / 2048), .div1024);
    nvic.enableInterrupt(interrupts.Interrupt.TC5.toU8());
}

inline fn hub75TimerInit(frequency: usize) void {
    HUB75_TIMER_INSTANCE.initTimerForDma(@truncate(cpu.cpu.current_frequency / frequency), .div1);
}

inline fn ws2812Init() void {
    const parameters: sercom.SpiHostInitParameters = .{
        .baud = 2500000,
        .clock_frequency = cpu.cpu.current_frequency,
        .dipo = 0,
        .dopo = WS2812_DOPO,
        .tx_pin = WS2812_TX_PIN,
        .rx_pin = null,
        .sck_pin = null,
        .ss_pin = null,
        .pmux = .C,
        .port = WS2812_PORT,
        .cpol = false,
        .cpha = false
    };
    _ = WS2812_INSTANCE.spi.initHost(parameters);
    dmac.initMemoryToPeripheral8(WS2812_DMA_CHANNEL, @intFromPtr(&WS2812_INSTANCE.spi.data), .sercom1_tx);
    nvic.enableInterrupt(interrupts.Interrupt.DMAC_1.toU8());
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

fn usartCallback(data: u8) void {
    usart_callback(data);
}

export fn SystemInit() callconv(.c) void {
    board.init(100_000_000, 115200, &usartCallback, true);
    clocksInit();
    dmaInit();
    periodicTimerInit();
    ws2812Init();
    hub75Init();
    wdt.init(10000);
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

fn ws2812SpiSend(data: []const u8) bool {
    while (dmac.isChannelEnabled(WS2812_DMA_CHANNEL)) {
        asm volatile ("nop");
    }
    dmac.startTransferMemoryToPeripheral8(WS2812_DMA_CHANNEL, data);
    return true;
}

pub fn ws2812Set(channel: usize, colors: []ws2812.Ws2812Rgb) bool {
    _ = channel;
    return ws2812_instance.send(colors);
}

pub inline fn ledErrorOn() void {
    var colors: [1]ws2812.Ws2812Rgb = .{ .{ .r = WS2812_BRIGHTNESS, .g = 0, .b = 0 } };
    _ = ws2812Set(0, &colors);
}

pub inline fn ledProcessingOn() void {
    var colors: [1]ws2812.Ws2812Rgb = .{ .{ .r = 0, .g = WS2812_BRIGHTNESS, .b = 0 } };
    _ = ws2812Set(0, &colors);
}

pub inline fn ledProcessingOff() void {
    var colors: [1]ws2812.Ws2812Rgb = .{ .{ .r = 0, .g = 0, .b = 0 } };
    _ = ws2812Set(0, &colors);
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
        .trigsrc = .tcc4_mc0,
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

pub fn crc32(data: []const u8) u32 {
    _ = data;
    //todo
    return 0;
}

export fn DMAC_1_Handler() callconv(.c) void {
    dmac.clearInterruptFlags(WS2812_DMA_CHANNEL);
}

export fn DMAC_2_Handler() callconv(.c) void {
    setHub75Oe();
    dmac.clearInterruptFlags(HUB75_DMA_CHANNEL);
    ledErrorOn();
}

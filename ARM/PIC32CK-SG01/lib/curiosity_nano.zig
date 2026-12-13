const std = @import("std");
const sercom = @import("sercom");
const port = @import("port");
const cpu = @import("cpu");
const nvic = @import("nvic");
const interrupts = @import("interrupts");
const gclk = @import("gclk");
const pm = @import("pm");
const system_timer = @import("system_timer");
const mclk = @import("mclk");
const usart_writer = @import("usart_writer");
const osc32kctrl = @import("osc32kctrl");
const oscctrl = @import("oscctrl");
const dma_sender = @import("dma_sender");
const dma = @import("dma");
const cmcc = @import("cmcc");

//PD05
const LED_PIN = 5;
const LED_PIN_MASK = 1 << LED_PIN;
const LED_PORT = 3;

//PD02
const BUTTON_PIN = 2;
const BUTTON_PIN_MASK = 1 << BUTTON_PIN;
const BUTTON_PORT = 3;

const USART_PORT = 0;
pub const USART_INSTANCE = sercom.sercom5;
//--------------------------------
const USART_TX_PIN = 11;
const USART_TX_PIN_MASK = 1 << USART_TX_PIN;
//--------------------------------
const USART_RX_PIN = 12;
const USART_RX_PIN_MASK = 1 << USART_RX_PIN;

var usart_callback: *const fn(u8) void = undefined;
var dma_sender_instance = dma_sender.DmaSender {
    .dma_start = &usartDmaStart,
    .delayms = system_timer.delayms,
    .get_transfer_length = &dma_sender.getTransferLength,
};

pub inline fn ledOn() void {
    port.ports_sec[LED_PORT].outset = LED_PIN_MASK;
}

pub inline fn ledOff() void {
    port.ports_sec[LED_PORT].outclr = LED_PIN_MASK;
}

pub inline fn ledToggle() void {
    port.ports_sec[LED_PORT].outtgl = LED_PIN_MASK;
}

inline fn usartInit(use_dma: bool) void {
    const uinit = sercom.UsartInitParameters{
        .baud = 115200,
        .clock_frequency = cpu.cpu.current_frequency,
        .rxpo = 1,
        .txpo = 0,
        .tx_pin = USART_TX_PIN,
        .rx_pin = USART_RX_PIN,
        .port = USART_PORT,
        .pmux = 2
    };
    USART_INSTANCE.usart.init(uinit);
    if (use_dma) {
        usart_writer.usart_writer.writeCharFunc = usartWriteDma;
        usart_writer.usart_writer.writeFlushFunc = usartFlushDma;
    } else {
        usart_writer.usart_writer.writeCharFunc = usartWrite;
    }
    nvic.enableInterrupt(interrupts.Interrupt.SERCOM5_2.toU8());
}

inline fn clocksInit() void {
    osc32kctrl.enableXosc32k();
    gclk.setXosc32kForDfll48(1);
    oscctrl.setXosc32kForDfll48();
    //USART
    mclk.mclk.clkmsk_apb3.sercom5 = true;
    gclk.channelEnable(.sercom5_core, 0);
}

pub fn init(callback: *const fn(u8) void, use_dma: bool) void {
    cmcc.cacheEnable();
    usart_callback = callback;
    clocksInit();
    pm.pm.sleepcfg = .idle;
    system_timer.delayInit(system_timer.init_div1);
    port.ports_sec[LED_PORT].dirset = LED_PIN_MASK;
    usartInit(use_dma);
}

pub fn usartDmaInit(buffer_size: usize, allocator: std.mem.Allocator) error{OutOfMemory}!void {
    mclk.mclk.clkmsk_ahb.dma0 = true;
    dma.dma0.enable();
    try dma_sender_instance.init(buffer_size, allocator);
    dma.dma0.channels[0].initMemoryToPeripheral8(@intFromPtr(&USART_INSTANCE.usart.data), .sercom5_tx);
    nvic.enableInterrupt(interrupts.Interrupt.DMA0_PRI0.toU8());
}

pub fn usartWrite(c: u8) void {
    USART_INSTANCE.usart.write(c);
}

pub fn shellWriteCharDma(byte: u8) void {
    usartWriteDma(byte);
    usartFlushDma();
}

pub fn usartWriteDma(byte: u8) void {
    dma_sender_instance.sendChar(byte);
}

pub fn usartFlushDma() void {
    dma_sender_instance.start();
}

fn usartDmaStart(data: []const u8) void {
    dma.dma0.channels[0].startTransferMemoryToPeripheral8(data);
}

export fn SERCOM5_2_Handler() callconv(.c) void {
    const flags = USART_INSTANCE.usart.intflag;
    if (flags.err) {
        USART_INSTANCE.usart.intflag = .{.err = true};
    }
    if (flags.rxc) {
        usart_callback(USART_INSTANCE.usart.data);
    }
}

export fn DMA0_PRI0_Handler() callconv(.c) void {
    dma.dma0.channels[0].clearInterruptFlags();
    dma_sender_instance.dmaDone();
}

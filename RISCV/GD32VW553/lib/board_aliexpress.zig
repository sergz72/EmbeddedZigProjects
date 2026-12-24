const std = @import("std");
const gpio = @import("gpio");
const handlers = @import("handlers");
const rcu = @import("rcu");
const csrs = @import("csrs");
const eclic = @import("eclic");
const usart = @import("usart");
const cpu = @import("cpu");
const interrupts = @import("interrupts");
const usart_writer = @import("usart_writer");
const dma_sender = @import("dma_sender");
const dma = @import("dma");
const system_timer = @import("system_timer");

comptime {
    // Forces Zig to analyze and keep exported symbols/declarations
    _ = handlers; 
}

const LED_PIN = 13;
const LED_PIN_MASK = 1 << LED_PIN;
const LED_PORT = gpio.gpioc;
const LED_INIT: gpio.GpioInit = .{
    .mode = .output
};

const KEY_PIN = 0;
const KEY_PIN_MASK = 1 << KEY_PIN;
const KEY_PORT = gpio.gpioa;
const BUTTON_INIT: gpio.GpioInit = .{
    .mode = .input,
    .pud = .pulldown,
};

const BOOT0_PIN = 8;
const BOOT0_PIN_MASK = 1 << BOOT0_PIN;
const BOOT0_PORT = gpio.gpioc;

pub const USART_INSTANCE = usart.usart0;

const USART_TX_PIN = 15;
const USART_TX_PIN_MASK = 1 << USART_TX_PIN;
const USART_TX_PORT = gpio.gpiob;
const USART_TX_PIN_INIT: gpio.GpioInit = .{
    .mode = .alternate,
    .output_speed = 3,
    .alternate = 8
};

const USART_RX_PIN = 8;
const USART_RX_PIN_MASK = 1 << USART_RX_PIN;
const USART_RX_PORT = gpio.gpioa;
const USART_RX_PIN_INIT: gpio.GpioInit = .{
    .mode = .alternate,
    .pud = .pullup,
    .output_speed = 3,
    .alternate = 2
};
const USART_DMA_INIT = dma.DmaInitMemoryToPeripheral {
    .request = .usart0_tx,
    .paddr = @intFromPtr(&USART_INSTANCE.tdata),
};

var usart_callback: *const fn(u8) void = undefined;
var dma_sender_instance = dma_sender.DmaSender {
    .dma_start = &usartDmaStart,
    .delayms = system_timer.delayms,
    .get_transfer_length = &dma_sender.getTransferLength,
};

inline fn initLed() void {
    LED_PORT.init(LED_PIN_MASK, LED_INIT);
}

inline fn initButtons() void {
    KEY_PORT.init(KEY_PIN_MASK, BUTTON_INIT);
    BOOT0_PORT.init(BOOT0_PIN_MASK, BUTTON_INIT);
}

pub fn usartDmaInit(buffer_size: usize, allocator: std.mem.Allocator) error{OutOfMemory}!void {
    try dma_sender_instance.init(buffer_size, allocator);
    rcu.rcu.ahb1en.dmaen = true;
    dma.initMemoryToPeripheral(&USART_DMA_INIT);
    eclic.enableIrq(dma.getIrq(.usart0_tx));
}

pub fn initUsart(baud: usize, callback: *const fn(u8) void, use_dma: bool) void {
    usart_callback = callback;
    rcu.rcu.ahb1en.pben = true;
    rcu.rcu.ahb1en.paen = true;
    rcu.rcu.apb1en.usart0en = true;
    USART_TX_PORT.init(USART_TX_PIN_MASK, USART_TX_PIN_INIT);
    USART_RX_PORT.init(USART_RX_PIN_MASK, USART_RX_PIN_INIT);
    USART_INSTANCE.init(baud, cpu.cpu.apb1_frequency);
    eclic.enableIrq(interrupts.Interrupt.USART0);
    if (use_dma) {
        USART_INSTANCE.ctl2.dent = true;
        usart_writer.usart_writer.writeCharFunc = usartWriteDma;
        usart_writer.usart_writer.writeFlushFunc = usartFlushDma;
    } else {
        usart_writer.usart_writer.writeCharFunc = usartWrite;
    }
}

pub fn usartWrite(byte: u8) void {
    USART_INSTANCE.write(byte);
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
    dma.startTransferMemoryToPeripheral(.usart0_tx, data);
}

pub fn init() void {
    csrs.enableICache();
    eclic.init();
    csrs.disableAllCounters();
    rcu.rcu.ahb1en = rcu.RcuAhb1en{.paen = true, .pcen = true};
    initLed();
    initButtons();
}

pub inline fn ledToggle() void {
    LED_PORT.toggle(LED_PIN_MASK);
}

pub inline fn isKeyPressed() bool {
    return KEY_PORT.in() & KEY_PIN_MASK != 0;
}

pub inline fn isBoot0Pressed() bool {
    return BOOT0_PORT.in() & BOOT0_PIN_MASK != 0;
}

export fn USART0_IRQHandler() callconv(.c) void {
    if (USART_INSTANCE.stat.rbne) {
        usart_callback(USART_INSTANCE.rdata.b);
    }
}

export fn DMA_Channel7_IRQHandler() callconv(.c) void {
    dma.clearInterruptFlags(7);
    dma_sender_instance.dmaDone();
}

const gpio = @import("gpio");
const handlers = @import("handlers");
const rcu = @import("rcu");
const csrs = @import("csrs");
const eclic = @import("eclic");
const usart = @import("usart");
const cpu = @import("cpu");
const interrupts = @import("interrupts");
const usart_writer = @import("usart_writer");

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

var usart_callback: *const fn(u8) void = undefined;

inline fn initLed() void {
    LED_PORT.init(LED_PIN_MASK, LED_INIT);
}

pub fn initUsart(baud: usize, callback: *const fn(u8) void) void {
    usart_callback = callback;
    rcu.rcu.ahb1en.pben = true;
    rcu.rcu.ahb1en.paen = true;
    rcu.rcu.apb1en.usart0en = true;
    USART_TX_PORT.init(USART_TX_PIN_MASK, USART_TX_PIN_INIT);
    USART_RX_PORT.init(USART_RX_PIN_MASK, USART_RX_PIN_INIT);
    USART_INSTANCE.init(baud, cpu.cpu.current_frequency);
    eclic.enableIrq(interrupts.Interrupt.USART0);
    usart_writer.usart_writer.writeCharFunc = usartWrite;
}

pub fn usartWrite(byte: u8) void {
    USART_INSTANCE.write(byte);
}

pub fn init() void {
    csrs.enableICache();
    eclic.init();
    csrs.disableAllCounters();
    rcu.rcu.ahb1en = rcu.RcuAhb1en{.pcen = true};
    initLed();
}

pub inline fn ledToggle() void {
    LED_PORT.toggle(LED_PIN_MASK);
}

export fn USART0_IRQHandler() callconv(.c) void {
    if (USART_INSTANCE.stat.rbne) {
        usart_callback(@truncate(USART_INSTANCE.rdata));
    }
}

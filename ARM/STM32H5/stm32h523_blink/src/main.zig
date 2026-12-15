const system_timer = @import("system_timer");
const board = @import("board");
const rcc = @import("rcc");
const tim = @import("tim");
const usart = @import("usart");
const cpu = @import("cpu");
const nvic = @import("nvic");
const interrupts = @import("interrupts");
const gpio = @import("gpio");

const USART_PORT = gpio.gpiob;
pub const USART_INSTANCE = usart.usart6;
//--------------------------------
const USART_TX_PIN = 5;
const USART_TX_PIN_MASK: u16 = 1 << USART_TX_PIN;
//--------------------------------
const USART_RX_PIN = 6;
const USART_RX_PIN_MASK: u16 = 1 << USART_RX_PIN;

const TIMER_INSTANCE = tim.tim7;

var led_status: bool = undefined;

pub var timer_interrupt: bool = undefined;

export fn USART6_IRQHandler() callconv(.c) void {
    if (USART_INSTANCE.isr.ore) {
        _ = USART_INSTANCE.rdr;
        return;
    }
    while (USART_INSTANCE.isr.rxfne) {
        const c = USART_INSTANCE.rdr;
        USART_INSTANCE.tdr = c;
    }
}

export fn TIM7_IRQHandler() callconv(.c) void {
    if (TIMER_INSTANCE.sr.u) {
        timer_interrupt = true;
        // clear interrupt flag
        TIMER_INSTANCE.sr = tim.Timr{};
    }
}

pub fn initUsart(baud: u32) void {
    rcc.rcc.hpenr.ahb2.gpioben = true;
    rcc.rcc.hpenr.apb1l.usart6en = true;
    var init_data: gpio.GpioInit = .{
        .mode = .alternate,
        .speed = .very_high,
        .alternate = 6
    };
    USART_PORT.init(USART_TX_PIN_MASK, init_data); // TX
    init_data.pull = .pullup;
    USART_PORT.init(USART_RX_PIN_MASK, init_data); // RX
    USART_INSTANCE.init(baud, cpu.cpu.pclk1_frequency);
    nvic.enableInterrupt(interrupts.Interrupt.USART6.toU8());
}

inline fn initTimer() void {
    rcc.rcc.hpenr.apb1l.tim7en = true;
    TIMER_INSTANCE.psc = @truncate(cpu.cpu.pclk1_frequency / 10000 - 1);
    TIMER_INSTANCE.arr = 10000 - 1; //1 second interval
    TIMER_INSTANCE.dier = .{.u = true};
    nvic.enableInterrupt(interrupts.Interrupt.TIM7.toU8());
    timer_interrupt = false;
}

inline fn startTimer() void {
    TIMER_INSTANCE.cr1 = .{.cen = true, .arpe = true};
}

export fn SystemInit() callconv(.c) void {
    board.init(48000000);
    initUsart(115200);
    initTimer();
}

fn ledToggle() void {
    led_status = !led_status;
    if (led_status) {
        board.ledOn();
    } else {
        board.ledOff();
    }
}

export fn main() callconv(.c) noreturn {
    led_status = false;
    startTimer();
    while (true) {
        asm volatile ("wfi");
        ledToggle();
    }
}

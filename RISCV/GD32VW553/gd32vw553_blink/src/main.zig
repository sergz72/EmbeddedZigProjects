const cpu_timer = @import("cpu_timer");
const board = @import("board");
const timer = @import("timer");
const cpu = @import("cpu");
const eclic = @import("eclic");
const interrupts = @import("interrupts");
const rcu = @import("rcu");

const TIMER_INSTANCE = timer.bctm5;

var timer_interrupt: bool = undefined;

fn usart_callback(c: u8) void {
    board.USART_INSTANCE.tdata = c;
}

fn initTimer() void {
    rcu.rcu.apb1en.timer5en = true;
    TIMER_INSTANCE.psc = @truncate(cpu.cpu.current_frequency / 10000 - 1);
    TIMER_INSTANCE.car = 10000 - 1; //1 second interval
    TIMER_INSTANCE.dmainten = .{.upie = true};
    eclic.enableIrq(interrupts.Interrupt.TIMER5);
    timer_interrupt = false;
}

export fn SystemInit() callconv(.c) void {
    board.init();
    board.initUsart(115200, &usart_callback);
    cpu_timer.delayInit();
    initTimer();
}

inline fn startTimer() void {
    TIMER_INSTANCE.ctl0 = .{.cen = true, .arse = true};
}

export fn main() callconv(.c) noreturn {
    startTimer();
    while (true) {
        asm volatile("wfi");
        if (timer_interrupt) {
            timer_interrupt = false;
            board.ledToggle();
        }
    }
}

export fn TIMER5_IRQHandler() callconv(.c) void {
    if (TIMER_INSTANCE.intf.upif) {
        timer_interrupt = true;
        // clear interrupt flag
        TIMER_INSTANCE.intf = timer.TimerIntf{};
    }
}

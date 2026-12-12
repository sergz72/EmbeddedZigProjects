const std = @import("std");
const board = @import("board");
const tcc = @import("tcc");
const cpu = @import("cpu");
const gclk = @import("gclk");
const mclk = @import("mclk");
const nvic = @import("nvic");
const interrupts = @import("interrupts");

pub const panic = std.debug.no_panic;

const TIMER_INSTANCE = tcc.tcc7;

var timer_interrupt: bool = undefined;

export fn TCC7_OTHER_Handler() callconv(.c) void {
    TIMER_INSTANCE.intflag = .{ .ovf = true };
    timer_interrupt = true;
}

inline fn clocksInit() void {
    //Timer
    mclk.mclk.clkmsk_apb3.tcc7 = true;
    gclk.channelEnable(.tcc7, 0);
}

inline fn timerInit() void {
    timer_interrupt = false;
    TIMER_INSTANCE.setPer(@truncate(cpu.cpu.current_frequency / 1024));
    TIMER_INSTANCE.intenset = .{.ovf = true};
    TIMER_INSTANCE.ctrla = .{.runstdby = true, .prescsync = .presc, .prescaler = .div1024};
    nvic.enableInterrupt(interrupts.Interrupt.TCC7_OTHER.toU8());
}

fn usartCallback(data: u8) void {
    board.USART_INSTANCE.usart.data = data;
}

export fn SystemInit() callconv(.c) void {
    board.init(&usartCallback, false);
    clocksInit();
    timerInit();
}

inline fn timerStart() void {
    TIMER_INSTANCE.ctrla.enable = true;
}

export fn main() callconv(.c) noreturn {
    timerStart();
    while (true) {
        asm volatile("wfi");
        if (timer_interrupt) {
            timer_interrupt = false;
            board.ledToggle();
        }
    }
}

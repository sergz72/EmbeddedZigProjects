const lptim = @import("lptim");
const nvic = @import("nvic");
const interrupts = @import("interrupts");
const rcc = @import("rcc");

const TIMER_INSTANCE = lptim.lptim1;

var time: u64 = undefined;
const time_ptr: *volatile u64 = @volatileCast(&time);

pub fn init() void {
    rcc.rcc.enr[0].hp.apb1l.lptim1 = true;
    rcc.rcc.d1ccipr.ckpersel = .hse;
    lptim.initTimer(1, .per, .div64, 125 - 1); // 1 ms interrupt (from 8MHz HSE)
    nvic.enableInterrupt(interrupts.Interrupt.LPTIM1.toU8());
    time = 0;
}

pub inline fn start() void {
    TIMER_INSTANCE.cr.cntstrt = true;
}

pub fn getTimems() u64 {
    while (true) {
        const t1 = time_ptr.*;
        const t2 = time_ptr.*;
        if (t1 == t2) {
            return t2;
        }
    }
}

pub fn sleepmsUntil(to: u64) void {
    while (getTimems() < to) {
        asm volatile ("wfi");
    }
}

export fn LPTIM1_IRQHandler() callconv(.c) void {
    if (TIMER_INSTANCE.isr.arrm) {
        time += 1;
        // clear interrupt flag
        TIMER_INSTANCE.icr = lptim.LptimIr{.arrm = true};
    }
}

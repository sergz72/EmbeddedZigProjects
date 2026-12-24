const cpu = @import("cpu");
const eclic = @import("eclic");
const interrupts = @import("interrupts");

const CPU_TIMER_BASE = 0xD1000000;

var p_us: u64 = undefined;
var p_ms: u64 = undefined;
var p_loop_us: usize = undefined;
var timer_interrupt: bool = undefined;

pub const CpuTimerMtimectl = bitpack struct(u32) {
    timestop: bool = false,
    cmpclren: bool = false,
    clksrc: bool = false,
    reserved0: u29 = 0,
};

pub const CpuTimerMsip = bitpack struct(u32) {
    msip: bool = false,
    reserved0: u31 = 0,
};

pub const CpuTime = extern union {
    time64: u64,
    time32: [2]u32,
};

pub const CpuTimer = extern struct {
    mtime: CpuTime,
    mtimecmp: CpuTime,
    reserved0: [1016]u32,
    msftrst: u32,
    reserved1: u32,
    mtimectl: CpuTimerMtimectl,
    msip: CpuTimerMsip,
};

pub inline fn setLoadValue(value: u64) void {
    cputimer.mtimecmp.time64 = value;
}

pub fn setCompareValue(value: CpuTime) void {
    cputimer.mtimecmp.time32[1] = 0xFFFFFFFF;
    eclic.clearPendingIrq(interrupts.Interrupt.CLIC_INT_TMR);
    cputimer.mtimecmp.time32[0] = value.time32[0];
    cputimer.mtimecmp.time32[1] = value.time32[1];
}

pub inline fn start() void {
    cputimer.mtimectl.timestop = false;
}

pub inline fn stop() void {
    cputimer.mtimectl.timestop = true;
}

pub inline fn setSwIrq() void {
    cputimer.msip = CpuTimerMsip{ .msip = true };
}

pub inline fn clearSwIrq() void {
    cputimer.msip = CpuTimerMsip{ .msip = false };
}

pub inline fn softwareReset() void {
    cputimer.msftrst = 0x80000A5F;
}

pub fn getTime() u64 {
    while (true) {
        const t1 = cputimer.mtime;
        const t2 = cputimer.mtime;
        if (t1.time32[1] == t2.time32[1]) return t2.time64;
    }
}

pub fn delayInit() void {
    p_ms = cpu.cpu.current_frequency / 4000;
    p_loop_us = cpu.cpu.current_frequency / 1000000;
    p_us = p_loop_us >> 2;
}

pub fn delayus(us: u32) void {
    timer_interrupt = false;
    const us_ticks = us * p_us; 
    const time = getTime();
    const end = time + us_ticks;
    setCompareValue(CpuTime{ .time64 = end });
    eclic.enableIrq(interrupts.Interrupt.CLIC_INT_TMR);
    while (!timer_interrupt) {
        asm volatile ("wfi");
    }
}

pub fn delayms(ms: u32) void {
    delayus(ms * 1000);
}

pub fn delayLoopus(us: usize) void {
    const n = p_loop_us * us;
    for (0..n) |_| {
        asm volatile("nop");
    }
}

pub fn getTimems() u64 {
    return getTime() / p_ms;
}

pub fn sleepmsUntil(to: u64) void {
    timer_interrupt = false;
    const end = to * p_ms;
    setCompareValue(CpuTime{ .time64 = end });
    eclic.enableIrq(interrupts.Interrupt.CLIC_INT_TMR);
    while (!timer_interrupt) {
        asm volatile ("wfi");
    }
}

export fn eclic_mtip_handler() callconv(.c) void {
    timer_interrupt = true;
    eclic.clearPendingIrq(interrupts.Interrupt.CLIC_INT_TMR);
    eclic.disableIrq(interrupts.Interrupt.CLIC_INT_TMR);
}

pub const cputimer: *volatile CpuTimer = @ptrFromInt(CPU_TIMER_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x1000, @sizeOf(CpuTimer));
}

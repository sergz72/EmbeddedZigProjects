const builtin = @import("builtin");
//const interrupts = @import("interrupts.zig");
const interrupts = @import("interrupts");

const ECLIC_BASE = 0xD2000000;

pub const EclicCfg = bitpack struct(u8) {
    reserved0: u1 = 0,
    nlbits: u4 = 0,
    reserved1: u3 = 0,
};

pub const EclicInfo = bitpack struct(u32) {
    num_interrupt: u13,
    version: u8,
    clicintctlbits: u4,
    reserved0: u7,
};

pub const EclicTrigger = enum(u2) {
    level = 0,
    rising_edge = 1,
    falling_edge = 3,
};

pub const EclicIntattr = bitpack struct(u8) {
    shv: bool = false,
    trig: EclicTrigger = .level,
    reserved0: u5 = 0,
};

pub const EclicInt = extern struct {
    intip: u8,
    intie: u8,
    intattr: EclicIntattr,
    intctl: u8
};

pub const Eclic = extern struct {
    cfg: EclicCfg,
    reserved0: [3]u8,
    info: EclicInfo,
    reserved1: [3]u8,
    mth: u8,
    reserved2: [4084]u8,
    int: [116]EclicInt,
};

pub fn setPendingIrq(interrupt: interrupts.Interrupt) void {
    @setRuntimeSafety(false);
    eclic.int[@backingInt(interrupt)].intip = 1;
}

pub fn clearPendingIrq(interrupt: interrupts.Interrupt) void {
    @setRuntimeSafety(false);
    eclic.int[@backingInt(interrupt)].intip = 0;
}

pub fn enableIrq(interrupt: interrupts.Interrupt) void {
    @setRuntimeSafety(false);
    eclic.int[@backingInt(interrupt)].intie = 1;
}

pub fn disableIrq(interrupt: interrupts.Interrupt) void {
    @setRuntimeSafety(false);
    eclic.int[@backingInt(interrupt)].intie = 0;
}

pub fn setTrigIrq(interrupt: interrupts.Interrupt, trig: EclicTrigger) void {
    @setRuntimeSafety(false);
    eclic.int[@backingInt(interrupt)].intattr.trig = trig;
}

pub fn setShvIrq(interrupt: interrupts.Interrupt, shv: bool) void {
    @setRuntimeSafety(false);
    eclic.int[@backingInt(interrupt)].intattr.shv = shv;
}

pub inline fn setPriorityGroup(nlbits: u4) void {
    eclic.cfg = EclicCfg{.nlbits = nlbits};
}

pub fn setLevelAndPriority(interrupt: interrupts.Interrupt, level: u8, priority: u8) void {
    @setRuntimeSafety(false);
    const level_bits = eclic.cfg.nlbits;
    if (level_bits > 7) @trap();
    const max_level = (@as(u8, 1) << @truncate(level_bits)) - 1;
    const priority_bits = eclic.info.clicintctlbits - level_bits;
    if (priority_bits > 7) @trap();
    const pb: u3 = @truncate(priority_bits);
    const shift_bits: u3 = @truncate(8 - eclic.info.clicintctlbits);
    const max_priority = (@as(u8, 1) << pb) - 1;
    const l = if (level > max_level) max_level else level;
    const p = if (priority > max_priority) max_priority else priority;
    eclic.int[@backingInt(interrupt)].intctl = ((l << pb) | p) << shift_bits;
}

pub fn irqEnable(interrupt: interrupts.Interrupt, level: u8, priority: u8) void {
    setLevelAndPriority(interrupt, level, priority);
    enableIrq(interrupt);
}

pub inline fn setMth(mth: u8) void {
    eclic.mth = mth;
}

pub fn globalInterruptEnable() void {
    asm volatile ("csrsi mstatus, 8");
}

pub fn globalInterruptDisable() void {
    asm volatile ("csrci mstatus, 8");
}

pub fn init() void {
    setMth(0);
    setPriorityGroup(2);
    globalInterruptEnable();
}

var e: Eclic = undefined;
//pub const eclic: *volatile Eclic = &e;
pub const eclic: *volatile Eclic = @ptrFromInt(ECLIC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(4560, @sizeOf(Eclic));
}

test "setLevelAndPriority" {
    const std = @import("std");
    @memset(std.mem.asBytes(&e), 0);
    setPriorityGroup(4);
    e.info = EclicInfo{ .clicintctlbits = 6, .num_interrupt = 116, .version = 1, .reserved0 = 0 };
    const interrupt = interrupts.Interrupt.USART0;
    setLevelAndPriority(interrupt, 5, 2);
    const intctl = eclic.int[@backingInt(interrupt)].intctl;
    try std.testing.expectEqual(0b01011000, intctl);
}
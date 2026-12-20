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

pub const EclicIntattr = bitpack struct(u8) {
    shv: bool = false,
    trig: u2 = 0,
    reserved0: u5 = 0,
};

pub const EclicInt = extern struct {
    intip: u8,
    intie: u8,
    intattr: EclicIntattr,
    intctl: u8
};

pub const Eclic = extern struct {
    cliccfg: EclicCfg,
    reserved0: [3]u8,
    clicinfo: EclicInfo,
    reserved1: [3]u8,
    mth: u8,
    reserved2: [4084]u8,
    int: [116]EclicInt,
};

pub fn clearPendingIrq(interrupt: interrupts.Interrupt) void {
    @setRuntimeSafety(false);
    eclic.int[@backingInt(interrupt)].intip = 1;
}

pub fn init() void {
    //todo
}

pub const eclic: *volatile Eclic = @ptrFromInt(ECLIC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(4560, @sizeOf(Eclic));
}

const PM_BASE = 0x44006000;

pub const PmCtrla = bitpack struct(u8) {
    reserved0: u2 = 0,
    ioret: bool = false,
    reserved1: u5 = 0,
};

pub const PmSleepcfg = enum(u8) {
    idle = 2,
    standby = 4,
    hibernate = 5,
    backup = 6,
    off = 7,
};

pub const PmInt = bitpack struct(u8) {
    sleeprdy: bool = false,
    reserved0: u7 = 0,
};

pub const PmStdbycfg = bitpack struct(u8) {
    ramcfg: bool = false,
    reserved0: u1 = 1,
    lpram: bool = true,
    reserved1: u5 = 0,
};

pub const PmHibcfg = bitpack struct(u8) {
    ramcfg: bool = false,
    reserved0: u1 = 1,
    lpram: bool = true,
    reserved1: u5 = 0,
};

pub const Pm = extern struct {
    ctrla: PmCtrla,
    sleepcfg: PmSleepcfg,
    reserved0: [2]u8,
    intenclr: PmInt,
    intenset: PmInt,
    intflag: PmInt,
    reserved1: u8,
    stdbycfg: PmStdbycfg,
    hibcfg: PmHibcfg,
};

pub fn enterStandby() void {
    pm.sleepcfg = .standby;
    while (pm.sleepcfg != .standby) {
        asm volatile("nop");
    }
    asm volatile("dsb");
    asm volatile("wfi");
    pm.sleepcfg = .idle;
    while (pm.sleepcfg != .idle) {
        asm volatile("nop");
    }
}

pub const pm: *volatile Pm = @ptrFromInt(PM_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xA, @sizeOf(Pm));
}

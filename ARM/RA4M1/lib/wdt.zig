const WDT_BASE = 0x40044200;

pub const Wdtrr = bitpack struct(u8) {
    wdtrr: u8 = 255,
};

pub const WdtTops = enum(u2) {
    _00 = 0,
    _01 = 1,
    _10 = 16,
    _11 = 17,
};

pub const WdtCks = enum(u4) {
    _0001 = 1,
    _0100 = 256,
    _1111 = 4369,
    _0110 = 272,
    _0111 = 273,
    _1000 = 4096,
    others,
};

pub const WdtRpes = enum(u2) {
    _00 = 0,
    _01 = 1,
    _10 = 16,
    _11 = 17,
};

pub const WdtRpss = enum(u2) {
    _00 = 0,
    _01 = 1,
    _10 = 16,
    _11 = 17,
};

pub const Wdtcr = bitpack struct(u16) {
    tops: WdtTops = .Unknown,
    reserved: u2 = 0,
    cks: WdtCks = .Unknown,
    rpes: WdtRpes = .Unknown,
    reserved: u2 = 0,
    rpss: WdtRpss = .Unknown,
    reserved: u2 = 0,
};

pub const Wdtsr = bitpack struct(u16) {
    cntval: u14 = 0,
    undff: bool = false,
    refef: bool = false,
};

pub const Wdtrcr = bitpack struct(u8) {
    reserved0: u7 = 1,
    rstirqs: bool = true,
};

pub const Wdtcstpr = bitpack struct(u8) {
    reserved: u7 = 0,
    slcstp: bool = true,
};

pub const Wdt = extern struct {
    wdtrr: Wdtrr,
    reserved0: [1]u8,
    wdtcr: Wdtcr,
    wdtsr: Wdtsr,
    wdtrcr: Wdtrcr,
    reserved1: [1]u8,
    wdtcstpr: Wdtcstpr,
};

pub const wdt: *volatile Wdt = @ptrFromInt(WDT_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x1, @sizeOf(Wdt));
}

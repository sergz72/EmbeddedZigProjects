const TRNG_BASE = 0x4C060800;

pub const TrngCtl = bitpack struct(u32) {
    reserved0: u2 = 0,
    trngen: bool = false,
    ie: bool = false,
    reserved1: u28 = 0,
};

pub const TrngStat = bitpack struct(u32) {
    drdy: bool = false,
    cecs: bool = false,
    secs: bool = false,
    reserved0: u2 = 0,
    ceif: bool = false,
    seif: bool = false,
    reserved1: u25 = 0,
};

pub const Trng = extern struct {
    ctl: TrngCtl,
    stat: TrngStat,
    data: u32,
};

pub const trng: *volatile Trng = @ptrFromInt(TRNG_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x0C, @sizeOf(Trng));
}

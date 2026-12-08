const RNG_BASE = 0x48021800;

pub const RngCr = bitpack struct(u32) {
    reserved0: u2 = 0,
    rngen: bool = false,
    ie: bool = false,
    reserved1: u1 = 0,
    ced: bool = false,
    reserved2: u26 = 0,
};

pub const RngSr = bitpack struct(u32) {
    drdy: bool = false,
    cecs: bool = false,
    secs: bool = false,
    reserved0: u2 = 0,
    ceis: bool = false,
    seis: bool = false,
    reserved1: u25 = 0,
};

pub const Rng = extern struct {
    cr: RngCr,
    sr: RngSr,
    dr: u32,
};

pub const rng: *volatile Rng = @ptrFromInt(RNG_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xC, @sizeOf(Rng));
}

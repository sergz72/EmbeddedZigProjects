const IWDT_BASE = 0x40044400;

pub const Iwdtsr = bitpack struct(u16) {
    cntval: u14 = 0,
    undff: bool = false,
    refef: bool = false,
};

pub const Iwdt = extern struct {
    iwdtrr: u8,
    reserved0: [3]u8,
    iwdtsr: Iwdtsr,
};

pub const iwdt: *volatile Iwdt = @ptrFromInt(IWDT_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x8, @sizeOf(Iwdt));
}

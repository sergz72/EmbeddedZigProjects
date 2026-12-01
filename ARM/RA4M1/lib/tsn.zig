const TSN_BASE = 0x407EC000;

pub const Tsn = extern struct {
    reserved0: [552]u8,
    tscdrl: u8,
    tscdrh: u8,
};

pub const tsn: *volatile Tsn = @ptrFromInt(TSN_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(554, @sizeOf(Tsn));
}

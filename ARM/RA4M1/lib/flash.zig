const FCACHE_BASE = 0x4001C100;
const DFLCTL_BASE: usize = 0x407EC090;

pub const Fcachee = bitpack struct(u16) {
    fcacheen: bool = false,
    reserved: u15 = 0,
};

pub const Fcacheiv = bitpack struct(u16) {
    fcacheiv: bool = false,
    reserved: u15 = 0,
};

pub const Fcache = extern struct {
    fcachee: Fcachee,
    reserved1: u16,
    fcacheiv: Fcacheiv
};

pub const fcache: *volatile Fcache = @ptrFromInt(FCACHE_BASE);
pub const dflctl: *volatile u8 = @ptrFromInt(DFLCTL_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(6, @sizeOf(Fcache));
}

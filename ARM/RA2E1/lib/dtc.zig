const DTC_BASE = 0x40005400;

pub const Dtccr = bitpack struct(u8) {
    reserved0: u4 = 0,
    rrs: bool = false,
    reserved1: u3 = 0,
};

pub const Dtcst = bitpack struct(u8) {
    dtcst: bool = false,
    reserved0: u7 = 0,
};

pub const Dtcsts = bitpack struct(u16) {
    vecn: u8,
    reserved0: u7,
    act: bool,
};

pub const Dtc = extern struct {
    dtccr: Dtccr,
    reserved0: [3]u8,
    dtcvbr: u32,
    reserved1: u32,
    dtcst: Dtcst,
    reserved2: u8,
    dtcsts: Dtcsts,
};

pub const dtc: *volatile Dtc = @ptrFromInt(DTC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x10, @sizeOf(Dtc));
}

const CRC_BASE = 0x58024C00;

pub const CrcRevin = enum(u2) {
    none = 0,
    byte = 1,
    half_word = 2,
    word = 3
};

pub const CrcPolySize = enum(u2) {
    _32 = 0,
    _16 = 1,
    _8 = 2,
    _7 = 3
};

pub const CrcCr = bitpack struct(u32) {
    reset: bool = false,
    reserved0: u2 = 0,
    polysize: CrcPolySize = ._32,
    rev_in: CrcRevin = .none,
    rev_out: bool = false,
    reserved1: u24 = 0,
};

pub const Crc = extern struct {
    dr: u32,
    idr: u32,
    cr: CrcCr,
    reserved0: u32,
    init: u32,
    pol: u32,
};

pub const crc: *volatile Crc = @ptrFromInt(CRC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x18, @sizeOf(Crc));
}

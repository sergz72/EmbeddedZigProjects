const CRC_BASE = 0x40023000;

pub const CrcCtl = bitpack struct(u32) {
    rst: bool = false,
    reserved0: u31 = 0,
};

pub const Crc = extern struct {
    data: u32,
    fdata: u32,
    ctl: CrcCtl,
};

pub const crc: *volatile Crc = @ptrFromInt(CRC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x0C, @sizeOf(Crc));
}

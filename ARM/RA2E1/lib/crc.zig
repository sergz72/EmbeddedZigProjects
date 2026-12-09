const CRC_BASE = 0x40074000;

pub const CrcGps = enum(u3) {
    none = 0,
    crc8 = 1,
    crc16 = 2,
    crc16_ccitt = 3,
    crc32 = 4,
    crc32c = 5
};

pub const Crccr0 = bitpack struct(u8) {
    gps: CrcGps = .none,
    reserved: u3 = 0,
    lms: bool = false,
    dorclr: bool = false,
};

pub const Crccr1 = bitpack struct(u8) {
    reserved: u6 = 0,
    crcswr: bool = false,
    crcsen: bool = false,
};

pub const Crcdir = extern union {
    d32: u32,
    d8: u8
};

pub const Crcdor = extern union {
    d32: u32,
    d16: u16,
    d8: u8
};

pub const Crc = extern struct {
    crccr0: Crccr0,
    crccr1: Crccr1,
    reserved0: u16,
    crcdir: Crcdir,
    crcdor: Crcdor,
    crcsar: u16,
    reserved1: u16
};

pub const crc: *volatile Crc = @ptrFromInt(CRC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x10, @sizeOf(Crc));
}

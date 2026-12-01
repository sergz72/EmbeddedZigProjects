const SPMON_BASE = 0x40000D00;

pub const SpmonMspmpuoad = bitpack struct(u16) {
    oad: bool = false,
    reserved: u7 = 0,
    key: u8 = 0xA5,
};

pub const SpmonMspmpuctl = bitpack struct(u16) {
    enable: bool = false,
    reserved: u7 = 0,
    err: bool = false,
    reserved2: u7 = 0,
};

pub const SpmonMspmpupt = bitpack struct(u16) {
    protect: bool = false,
    reserved: u7 = 0,
    key: u8 = 0xA5,
};

pub const Spmon = extern struct {
    mspmpuoad: SpmonMspmpuoad,
    reserved0: u16,
    mspmpuctl: SpmonMspmpuctl,
    mspmpupt: SpmonMspmpupt,
    mspmpusa: u32,
    mspmpuea: u32,
    pspmpuoad: SpmonMspmpuoad,
    reserved1: u16,
    pspmpuctl: SpmonMspmpuctl,
    pspmpupt: SpmonMspmpupt,
    pspmpusa: u32,
    pspmpuea: u32,
};

pub const spmon: *volatile Spmon = @ptrFromInt(SPMON_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x20, @sizeOf(Spmon));
}

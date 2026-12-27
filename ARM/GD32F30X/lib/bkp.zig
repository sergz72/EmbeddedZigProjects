const BKP_BASE = 0x40006C00;

pub const BkpData = extern struct {
    data: u16 = 0,
    reserved: u16 = 0,
};

pub const BkpOctl = bitpack struct(u32) {
    rccv: u7 = 0,
    coen: bool = false,
    asoen: bool = false,
    rosel: bool = false,
    reserved0: u4 = 0,
    ccosel: bool = false,
    caldir: bool = false,
    reserved1: u16 = 0,
};

pub const BkpTpctl = bitpack struct(u32) {
    tpen: bool = false,
    tpal: bool = false,
    reserved0: u30 = 0,
};

pub const BkpTpcs = bitpack struct(u32) {
    ter: bool = false,
    tir: bool = false,
    tpie: bool = false,
    reserved0: u5 = 0,
    tef: bool = false,
    tif: bool = false,
    reserved1: u22 = 0,
};

pub const Bkp = extern struct {
    reserved0: u32,
    data0_9: [10]BkpData,
    octl: BkpOctl,
    tpctl: BkpTpctl,
    tpcs: BkpTpcs,
    reserved1: [2]u32,
    data10_41: [32]BkpData,
};

pub const bkp: *volatile Bkp = @ptrFromInt(BKP_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xC0, @sizeOf(Bkp));
}

const HAU_BASE = 0x4C060400;

pub const HauCtl = bitpack struct(u32) {
    reserved0: u2 = 0,
    start: bool = false,
    dmae: bool = false,
    datam: u2 = 0,
    hms: bool = false,
    algm0: bool = false,
    nwif: u4 = 0,
    dine: bool = false,
    mds: bool = false,
    reserved1: u2 = 0,
    klm: bool = false,
    reserved2: u1 = 0,
    algm1: bool = false,
    reserved3: u13 = 0,
};

pub const HauCfg = bitpack struct(u32) {
    vbl: u5 = 0,
    reserved0: u3 = 0,
    calen: bool = false,
    reserved1: u23 = 0,
};

pub const HauInten = bitpack struct(u32) {
    diie: bool = false,
    ccie: bool = false,
    reserved0: u30 = 0,
};

pub const HauStat = bitpack struct(u32) {
    dif: bool = true,
    ccf: bool = false,
    dmas: bool = false,
    busy: bool = false,
    reserved0: u28 = 0,
};

pub const Hau = extern struct {
    ctl: HauCtl,
    di: u32,
    cfg: HauCfg,
    do04: [5]u32,
    inten: HauInten,
    stat: HauStat,
    reserved0: [52]u32,
    ctxs: [54]u32,
    reserved1: [85]u32,
    do57: [3]u32,
};

pub const hau: *volatile Hau = @ptrFromInt(HAU_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x330, @sizeOf(Hau));
}

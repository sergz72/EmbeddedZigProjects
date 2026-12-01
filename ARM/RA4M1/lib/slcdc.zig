const SLCDC_BASE = 0x40082000;

pub const SlcdcLbas = enum(u2) {
    _0p5 = 0,
    _0p33 = 1,
    _0p25 = 2,
};

pub const SlcdcLdty = enum(u3) {
    static = 0,
    _2time = 1,
    _3time = 2,
    _4time = 3,
    _8time = 5
};

pub const SlcdcMdset = enum(u2) {
    external_res_div = 0,
    internal_boost = 1,
    cap_split = 2,
};

pub const SlcdcLcdm0 = bitpack struct(u8) {
    lbas: SlcdcLbas = ._0p5,
    ldty: SlcdcLdty = .static,
    lwave: bool = false,
    mdset: SlcdcMdset = .external_res_div,
};

pub const SlcdcLcdm1 = bitpack struct(u8) {
    lcdvlm: bool = false,
    reserved: u2 = 0,
    lcdsel: bool = false,
    blon: bool = false,
    vlcon: bool = false,
    scoc: bool = false,
    lcdon: bool = false,
};

pub const SlcdcLcdc = enum(u8) {
    reserved = 0,
    sub_div4 = 1,
    sub_div8 = 2,
    sub_div16 = 3,
    sub_div32 = 4,
    sub_div64 = 5,
    sub_div128 = 6,
    sub_div256 = 7,
    sub_div512 = 8,
    sub_div1024 = 9,
    main_div256 = 17,
    main_div512 = 18,
    main_div1024 = 19,
    main_div2048 = 20,
    main_div4096 = 21,
    main_div8192 = 22,
    main_div16384 = 23,
    main_div32768 = 24,
    main_div65536 = 25,
    main_div131072 = 26,
    main_div262144 = 27,
    main_div524288 = 0x2B,
};

pub const Slcdc = extern struct {
    lcdm0: SlcdcLcdm0,
    lcdm1: SlcdcLcdm1,
    lcdc0: SlcdcLcdc,
    vlcd: u8,
    reserved0: [252]u8,
    seg: [38]u8,
};

pub const slcdc: *volatile Slcdc = @ptrFromInt(SLCDC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x126, @sizeOf(Slcdc));
}

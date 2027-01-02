const OPAMP_BASE = 0x42005000;

pub const OpampCtrla = bitpack struct(u8) {
    swrst: bool = false,
    enable: bool = false,
    reserved0: u5 = 0,
    lpmux: bool = false,
};

pub const OpampStatus = bitpack struct(u8) {
    ready0: bool,
    ready1: bool,
    ready2: bool,
    reserved0: u5,
};

pub const OpampRes1mux = enum(u3) {
    oa0pos = 0,
    oa0neg = 1,
    dac_refbuf = 2,
    avss = 3,
    rg_conn = 4,
};

pub const OpampPotmux = enum(u3) {
    _14r_2r = 0,
    _12r_4r = 1,
    _8r_8r = 2,
    _6r_10r = 3,
    _4r_12r = 4,
    _3r_13r = 5,
    _2r_14r = 6,
    r_15r = 7,
};

pub const OpampMuxpos = enum(u4) {
    oa0pos = 0,
    oa0tap = 1,
    dac_refbuf = 2,
    avss = 3,
};

pub const OpampMuxneg = enum(u4) {
    oa0neg = 0,
    oa0tap = 1,
    dac_refbuf = 2,
    oa0out = 3,
};

pub const OpampCtrl = bitpack struct(u32) {
    reserved0: u1 = 0,
    enable: bool = false,
    anaout: bool = false,
    bias: u2 = 0,
    res2vcc: bool = false,
    runstdby: bool = false,
    ondemand: bool = false,
    res2out: bool = false,
    res1en: bool = false,
    res1mux: OpampRes1mux = .oa0pos,
    potmux: OpampPotmux = ._14r_2r,
    muxpos: OpampMuxpos = .oa0pos,
    muxneg: OpampMuxneg = .oa0neg,
    reserved1: u8 = 0,
};

pub const OpampRefbuflevel = enum(u2) {
    _1_1v = 0,
    _1_25v = 1,
    _1_6v = 2,
};

pub const OpampResctrl = bitpack struct(u8) {
    res2out: bool = false,
    res1en: bool = false,
    res1mux: bool = false,
    potmux: OpampPotmux = ._14r_2r,
    refbuflevel: OpampRefbuflevel = ._1_1v,
};

pub const Opamp = extern struct {
    ctrla: OpampCtrla,
    reserved0: [1]u8,
    status: OpampStatus,
    reserved1: [1]u8,
    opampctrl: [3]OpampCtrl,
    resctrl: OpampResctrl,
    reserved2: [3]u8,
};

pub const opamp: *volatile Opamp = @ptrFromInt(OPAMP_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x14, @sizeOf(Opamp));
}

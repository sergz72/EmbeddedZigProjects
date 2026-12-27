const CTC_BASE = 0x4000C800;

pub const CtcCtl0 = bitpack struct(u32) {
    ckokie: bool = false,
    ckwarnie: bool = false,
    errie: bool = false,
    erefie: bool = false,
    reserved0: u1 = 0,
    cnten: bool = false,
    autotrim: bool = false,
    swrefpul: bool = false,
    trimvalue: u6 = 32,
    reserved1: u18 = 0,
};

pub const CtcRefsel = enum(u2) {
    gpio = 0,
    lxtal = 1,
    reserved = 2
};

pub const CtcCtl1 = bitpack struct(u32) {
    rlvalue: u16 = 47999,
    cklim: u8 = 34,
    refpsc: u3 = 0,
    reserved0: u1 = 0,
    refsel: CtcRefsel = .reserved,
    reserved1: u1 = 0,
    refpol: bool = false,
};

pub const CtcStat = bitpack struct(u32) {
    ckokif: bool,
    ckwarnif: bool,
    errif: bool,
    erefif: bool,
    reserved0: u4,
    ckerr: bool,
    refmiss: bool,
    trimerr: bool,
    reserved1: u4,
    refdir: bool,
    refcap: u16,
};

pub const CtcIntc = bitpack struct(u32) {
    ckokic: bool = false,
    ckwarnic: bool = false,
    erric: bool = false,
    erefic: bool = false,
    reserved0: u28 = 0,
};

pub const Ctc = extern struct {
    ctl0: CtcCtl0,
    ctl1: CtcCtl1,
    stat: CtcStat,
    intc: CtcIntc,
};

pub const ctc: *volatile Ctc = @ptrFromInt(CTC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x10, @sizeOf(Ctc));
}

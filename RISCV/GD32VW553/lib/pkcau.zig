const PKCAU_BASE = 0x4C061000;

pub const PkcauCtl = bitpack struct(u32) {
    pkcauen: bool = false,
    start: bool = false,
    reserved0: u6 = 0,
    modsel: u6 = 0,
    reserved1: u3 = 0,
    endie: bool = false,
    reserved2: u1 = 0,
    ramerrie: bool = false,
    addrerrie: bool = false,
    reserved3: u11 = 0,
};

pub const PkcauStat = bitpack struct(u32) {
    reserved0: u16 = 0,
    busy: bool = false,
    endf: bool = false,
    reserved1: u1 = 0,
    ramerr: bool = false,
    addrerr: bool = false,
    reserved2: u11 = 0,
};

pub const PkcauStatc = bitpack struct(u32) {
    reserved0: u17 = 0,
    endfc: bool = false,
    reserved1: u1 = 0,
    ramerrc: bool = false,
    addrerrc: bool = false,
    reserved2: u11 = 0,
};

pub const Pkcau = extern struct {
    ctl: PkcauCtl,
    stat: PkcauStat,
    statc: PkcauStatc,
};

pub const pkcau: *volatile Pkcau = @ptrFromInt(PKCAU_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x0C, @sizeOf(Pkcau));
}

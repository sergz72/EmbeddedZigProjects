const SUPC_BASE = 0x44008000;

pub const SupcInt = bitpack struct(u32) {
    lvdet: bool = false,
    lvdrdy: bool = false,
    reserved0: u3 = 0,
    borvddusb: bool = false,
    reserved1: u2 = 0,
    addvregrdy0: bool = false,
    reserved2: u23 = 0,
};

pub const SupcSyncbusy = bitpack struct(u32) {
    bor: bool,
    reserved0: u31,
};

pub const SupcDcborpsel = enum(u3) {
    nodiv = 0,
    div2 = 1,
    div4 = 2,
    div8 = 3,
    div16 = 4,
    div32 = 5,
    div64 = 6,
    div128 = 7,
};

pub const SupcBorfilt = enum(u2) {
    nofilt = 0,
    _32us = 1,
    _125us = 2,
    _250us = 3,
};

pub const SupcBor = bitpack struct(u32) {
    action: bool = false,
    reserved0: u3 = 0,
    dcborpsel: SupcDcborpsel = .nodiv,
    reserved1: u1 = 0,
    borfilt: SupcBorfilt = .nofilt,
    reserved2: u22 = 0,
};

pub const SupcLvd = bitpack struct(u32) {
    reserved0: u1 = 0,
    enable: bool = false,
    dir: bool = false,
    oeven: bool = false,
    runstdby: bool = false,
    reserved1: u11 = 0,
    level: u4 = 0,
    reserved2: u12 = 0,
};

pub const SupcVregctrl = bitpack struct(u32) {
    reserved0: u2 = 0,
    offstdby: bool = false,
    reserved1: u1 = 0,
    lvstdby: bool = false,
    lvhib: bool = false,
    reserved2: u2 = 0,
    cpen: u2 = 0,
    reserved3: u6 = 0,
    avregen: bool = false,
    reserved4: u7 = 0,
    avregstdby: bool = false,
    reserved5: u7 = 0,
};

pub const SupcVrefctrl = bitpack struct(u32) {
    lpstdby: bool = true,
    lphib: bool = true,
    reserved0: u2 = 0,
    tsen: bool = false,
    reserved1: u27 = 0,
};

pub const SupcTglom = enum(u2) {
    disable = 0,
    rtctgl = 1,
    bkuptgl = 2,
};

pub const SupcBkout = bitpack struct(u32) {
    en0: bool = false,
    reserved0: u1 = 0,
    en1: bool = false,
    reserved1: u5 = 0,
    clr0: bool = false,
    reserved2: u1 = 0,
    clr1: bool = false,
    reserved3: u5 = 0,
    set0: bool = false,
    reserved4: u1 = 0,
    set1: bool = false,
    reserved5: u5 = 0,
    tglom0: SupcTglom = .disable,
    tglom1: SupcTglom = .disable,
    reserved6: u4 = 0,
};

pub const SupcBkin = bitpack struct(u32) {
    bkin: u2,
    reserved0: u30,
};

pub const Supc = extern struct {
    intenclr: SupcInt,
    intenset: SupcInt,
    intflag: SupcInt,
    status: SupcInt,
    syncbusy: SupcSyncbusy,
    bor: SupcBor,
    lvd: SupcLvd,
    vregctrl: SupcVregctrl,
    vrefctrl: SupcVrefctrl,
    reserved0: u32,
    bkout: SupcBkout,
    bkin: SupcBkin,
};

pub const supc: *volatile Supc = @ptrFromInt(SUPC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x30, @sizeOf(Supc));
}

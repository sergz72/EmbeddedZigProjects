const FCR_BASE = 0x44002000;

pub const FcrCtrla = bitpack struct(u32) {
    reserved0: u2 = 0,
    arb: bool = false,
    reserved1: u5 = 0,
    fws: u4 = 0,
    reserved2: u2 = 2,
    adrws: bool = false,
    autows: bool = true,
    rdbufws: u4 = 0,
    reserved3: u12 = 0,
};

pub const FcrInt = bitpack struct(u32) {
    serr: bool = false,
    derr: bool = false,
    reserved0: u6 = 0,
    crcdone: bool = false,
    crcerr: bool = false,
    reserved1: u6 = 0,
    fltcap: bool = false,
    reserved2: u15 = 0,
};

pub const FcrDbgctrl = bitpack struct(u32) {
    crcrun: bool = false,
    dbgecc: u2 = 0,
    reserved0: u29 = 0,
};

pub const FcrEccctrl = bitpack struct(u32) {
    reserved0: u4 = 4,
    eccctl: u2 = 0,
    eccunlck: bool = true,
    reserved1: u1 = 0,
    seccnt: u8 = 0,
    reserved2: u16 = 0,
};

pub const FcrCrcctrl = bitpack struct(u32) {
    crcrst: bool = false,
    crcen: bool = false,
    reserved0: u3 = 0,
    runstdby: bool = false,
    reserved1: u6 = 0,
    plen32: bool = false,
    autor: bool = false,
    rout: bool = false,
    rin: bool = false,
    period: u16 = 0,
};

pub const FcrCrcpause = bitpack struct(u32) {
    pause: bool = false,
    reserved0: u31 = 0,
};

pub const FcrCrcmadr = bitpack struct(u32) {
    crcmadr: u28 = 0,
    reserved0: u4 = 0,
};

pub const FcrCrcmlen = bitpack struct(u32) {
    crcmlen: u24 = 0,
    reserved0: u8 = 0,
};

pub const FcrFfltctrl = bitpack struct(u32) {
    fltrst: bool = false,
    flten: bool = false,
    reserved0: u6 = 0,
    ctlflt: u3 = 0,
    reserved1: u1 = 0,
    fltmd: u3 = 0,
    reserved2: u17 = 0,
};

pub const FcrFfltptr = bitpack struct(u32) {
    flt1ptr: u9 = 0,
    reserved0: u7 = 0,
    flt2ptr: u9 = 0,
    reserved1: u7 = 0,
};

pub const FcrFfltadr = bitpack struct(u32) {
    fltadr: u28 = 0,
    reserved0: u4 = 0,
};

pub const FcrFfltpar = bitpack struct(u32) {
    secin: u9,
    reserved0: u6,
    dedin: bool,
    secout: u9,
    reserved1: u6,
    dedout: bool,
};

pub const FcrFfltsyn = bitpack struct(u32) {
    secsyn: u9,
    reserved0: u6,
    dedsyn: bool,
    serr: bool,
    derr: bool,
    cerr: bool,
    reserved1: u5,
    ctlstat: u3,
    reserved2: u1,
    perr: u4,
};

pub const FcrCrp = bitpack struct(u32) {
    reserved0: u2 = 0,
    bc1rp: bool = false,
    reserved1: u7 = 0,
    bc2rp: bool = false,
    reserved2: u7 = 0,
    bc1rplock: bool = false,
    reserved3: u7 = 0,
    bc2rplock: bool = false,
    reserved4: u5 = 0,
};

pub const Fcr = extern struct {
    ctrla: FcrCtrla,
    reserved0: u32,
    intenclr: FcrInt,
    intenset: FcrInt,
    intflag: FcrInt,
    reserved1: u32,
    dbgctrl: FcrDbgctrl,
    eccctrl: FcrEccctrl,
    crcctrl: FcrCrcctrl,
    crcpause: FcrCrcpause,
    crcmadr: FcrCrcmadr,
    crcmlen: FcrCrcmlen,
    crciv: u32,
    crcacc: u32,
    crcpoly: u32,
    crcfxor: u32,
    crcsum: u32,
    ffltctrl: FcrFfltctrl,
    ffltptr: FcrFfltptr,
    ffltadr: FcrFfltadr,
    ffltcap: FcrFfltadr,
    ffltpar: FcrFfltpar,
    ffltsyn: FcrFfltsyn,
    crp: FcrCrp,
};

pub const fcr: *volatile Fcr = @ptrFromInt(FCR_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x60, @sizeOf(Fcr));
}

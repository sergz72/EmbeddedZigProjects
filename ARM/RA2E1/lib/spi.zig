const SPI0_BASE = 0x40072000;

pub const Spi0Spcr = bitpack struct(u8) {
    spms: bool = false,
    txmd: bool = false,
    modfen: bool = false,
    mstr: bool = false,
    speie: bool = false,
    sptie: bool = false,
    spe: bool = false,
    sprie: bool = false,
};

pub const Spi0Sslp = bitpack struct(u8) {
    ssl0p: bool = false,
    ssl1p: bool = false,
    ssl2p: bool = false,
    ssl3p: bool = false,
    reserved: u4 = 0,
};

pub const Spi0Sppcr = bitpack struct(u8) {
    splp: bool = false,
    splp2: bool = false,
    reserved: u2 = 0,
    moifv: bool = false,
    moife: bool = false,
    reserved: u2 = 0,
};

pub const Spi0Spsr = bitpack struct(u8) {
    ovrf: bool = false,
    idlnf: bool = false,
    modf: bool = false,
    perf: bool = false,
    udrf: bool = false,
    sptef: bool = true,
    reserved: bool = false,
    sprf: bool = false,
};

pub const Spi0Spdr = bitpack struct(u32) {
    spdr: u32 = 0,
};

pub const Spi0SpdrHa = bitpack struct(u16) {
    spdr_ha: u16 = 0,
};

pub const Spi0Spbr = bitpack struct(u8) {
    spr: u8 = 255,
};

pub const Spi0Spdcr = bitpack struct(u8) {
    reserved: u2 = 0,
    reserved: u2 = 0,
    sprdtd: bool = false,
    splw: bool = false,
    reserved: u2 = 0,
};

pub const Spi0Sckdl = enum(u3) {
    _000 = 0,
    _001 = 1,
    _010 = 16,
    _011 = 17,
    _100 = 256,
    _101 = 257,
    _110 = 272,
    _111 = 273,
};

pub const Spi0Spckd = bitpack struct(u8) {
    sckdl: Spi0Sckdl = ._000,
    reserved: u5 = 0,
};

pub const Spi0Slndl = enum(u3) {
    _000 = 0,
    _001 = 1,
    _010 = 16,
    _011 = 17,
    _100 = 256,
    _101 = 257,
    _110 = 272,
    _111 = 273,
};

pub const Spi0Sslnd = bitpack struct(u8) {
    slndl: Spi0Slndl = ._000,
    reserved: u5 = 0,
};

pub const Spi0Spndl = enum(u3) {
    _000 = 0,
    _001 = 1,
    _010 = 16,
    _011 = 17,
    _100 = 256,
    _101 = 257,
    _110 = 272,
    _111 = 273,
};

pub const Spi0Spnd = bitpack struct(u8) {
    spndl: Spi0Spndl = ._000,
    reserved: u5 = 0,
};

pub const Spi0Spcr2 = bitpack struct(u8) {
    sppe: bool = false,
    spoe: bool = false,
    spiie: bool = false,
    pte: bool = false,
    sckase: bool = false,
    reserved: u3 = 0,
};

pub const Spi0Brdv = enum(u2) {
    _00 = 0,
    _01 = 1,
    _10 = 16,
    _11 = 17,
};

pub const Spi0Ssla = enum(u3) {
    _000 = 0,
    _001 = 1,
    _010 = 16,
    _011 = 17,
    others,
};

pub const Spi0Spb = enum(u4) {
    _0000 = 0,
    _0001 = 1,
    _0010 = 16,
    _0011 = 17,
    _1000 = 4096,
    _1001 = 4097,
    _1010 = 4112,
    _1011 = 4113,
    _1100 = 4352,
    _1101 = 4353,
    _1110 = 4368,
    _1111 = 4369,
    others,
};

pub const Spi0Spcmd0 = bitpack struct(u16) {
    cpha: bool = true,
    cpol: bool = false,
    brdv: Spi0Brdv = .Unknown,
    ssla: Spi0Ssla = ._000,
    reserved: bool = false,
    spb: Spi0Spb = .Unknown,
    lsbf: bool = false,
    spnden: bool = false,
    slnden: bool = false,
    sckden: bool = false,
};

pub const Spi0 = extern struct {
    spcr: Spi0Spcr,
    sslp: Spi0Sslp,
    sppcr: Spi0Sppcr,
    spsr: Spi0Spsr,
    spdr: Spi0Spdr,
    reserved0: [4294967292]u8,
    ha: Spi0SpdrHa,
    reserved1: [4]u8,
    spbr: Spi0Spbr,
    spdcr: Spi0Spdcr,
    spckd: Spi0Spckd,
    sslnd: Spi0Sslnd,
    spnd: Spi0Spnd,
    spcr2: Spi0Spcr2,
    spcmd0: Spi0Spcmd0,
};

pub const spi0: *volatile Spi0 = @ptrFromInt(SPI0_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x8, @sizeOf(Spi0));
}

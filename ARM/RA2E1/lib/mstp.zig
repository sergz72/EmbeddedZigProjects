const MSTP_BASE = 0x40047000;

pub const Mstpcrb = bitpack struct(u32) {
    reserved0: u9 = 511,
    i2c0: bool = true,
    reserved1: u9 = 511,
    spi0: bool = true,
    reserved2: u2 = 3,
    sci9: bool = true,
    reserved3: u6 = 7,
    sci2: bool = true,
    sci1: bool = true,
    sci0: bool = true,
};

pub const Mstpcrc = bitpack struct(u32) {
    cac: bool = true,
    crc: bool = true,
    reserved0: u1 = 1,
    ctsu2: bool = true,
    reserved1: u9 = 511,
    doc: bool = true,
    elc: bool = true,
    reserved2: u13 = 15,
    trng: bool = true,
    reserved3: u2 = 1,
    aes: bool = true,
};

pub const Mstpcrd = bitpack struct(u32) {
    reserved0: u2 = 3,
    agt1: bool = true,
    agt0: bool = true,
    reserved1: u1 = 1,
    gpt32: bool = true,
    gpt16: bool = true,
    reserved2: u7 = 127,
    poeg: bool = true,
    reserved3: u1 = 1,
    adc120: bool = true,
    reserved4: u12 = 7,
    acmplp: bool = true,
    reserved5: u2 = 3,
};

pub const MstpLsmrwdis = bitpack struct(u16) {
    rtcrwdis: bool = false,
    wdtdis: bool = false,
    iwdtids: bool = false,
    reserved0: u4 = 0,
    wren: bool = false,
    prkey: u8 = 0,
};

pub const Mstp = extern struct {
    mstpcrb: Mstpcrb,
    mstpcrc: Mstpcrc,
    mstpcrd: Mstpcrd,
    lsmrwdis: MstpLsmrwdis,
    reserved: u16
};

pub const mstp: *volatile Mstp = @ptrFromInt(MSTP_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x10, @sizeOf(Mstp));
}

const I2C0_BASE = 0x40005400;

pub const I2cCtl0 = bitpack struct(u32) {
    i2cen: bool = false,
    smben: bool = false,
    reserved0: u1 = 0,
    smbsel: bool = false,
    arpen: bool = false,
    pecen: bool = false,
    gcen: bool = false,
    disstrc: bool = false,
    start: bool = false,
    stop: bool = false,
    acken: bool = false,
    poap: bool = false,
    pectrans: bool = false,
    salt: bool = false,
    reserved1: u1 = 0,
    sreset: bool = false,
    reserved2: u16 = 0,
};

pub const I2cCtl1 = bitpack struct(u32) {
    i2cclk: u7 = 0,
    reserved0: u1 = 0,
    errie: bool = false,
    evie: bool = false,
    bufie: bool = false,
    dmaon: bool = false,
    dmalst: bool = false,
    reserved1: u19 = 0,
};

pub const I2cSaddr0 = bitpack struct(u32) {
    address: u10 = 0,
    reserved0: u5 = 0,
    addformat: bool = false,
    reserved1: u16 = 0,
};

pub const I2cSaddr1 = bitpack struct(u32) {
    duaden: bool = false,
    address2: u7 = 0,
    reserved0: u24 = 0,
};

pub const I2cData = extern union {
    b: u8,
    h: u16,
    w: u32,
};

pub const I2cStat0 = bitpack struct(u32) {
    sbsend: bool = false,
    addsend: bool = false,
    btc: bool = false,
    add10send: bool = false,
    stpdet: bool = false,
    reserved0: u1 = 0,
    rbne: bool = false,
    tbe: bool = false,
    berr: bool = false,
    lostarb: bool = false,
    aerr: bool = false,
    ouerr: bool = false,
    pecerr: bool = false,
    reserved1: u1 = 0,
    smbto: bool = false,
    smbalt: bool = false,
    reserved2: u16 = 0,
};

pub const I2cStat1 = bitpack struct(u32) {
    master: bool,
    i2cbsy: bool,
    trs: bool,
    reserved0: u1,
    rxgc: bool,
    defsmb: bool,
    hstsmb: bool,
    dumodf: bool,
    ecv: u8,
    reserved1: u16,
};

pub const I2cCkcfg = bitpack struct(u32) {
    clkc: u12 = 0,
    reserved0: u2 = 0,
    dtcy: bool = false,
    fast: bool = false,
    reserved1: u16 = 0,
};

pub const I2cFmpcfg = bitpack struct(u32) {
    fmpen: bool = false,
    reserved0: u31 = 0,
};

pub const I2c0 = extern struct {
    ctl0: I2cCtl0,
    ctl1: I2cCtl1,
    saddr0: I2cSaddr0,
    saddr1: I2cSaddr1,
    data: I2cData,
    stat0: I2cStat0,
    stat1: I2cStat1,
    ckcfg: I2cCkcfg,
    rt: u32,
    reserved0: [27]u32,
    fmpcfg: I2cFmpcfg,
};

pub const i2c0: *volatile I2c0 = @ptrFromInt(I2C0_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x94, @sizeOf(I2c0));
}

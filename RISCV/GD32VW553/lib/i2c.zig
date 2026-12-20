const I2C0_BASE = 0x40005400;
const I2C1_BASE = 0x40005800;

pub const I2cCtl0 = bitpack struct(u32) {
    i2cen: bool = false,
    tie: bool = false,
    rbneie: bool = false,
    addmie: bool = false,
    nackie: bool = false,
    stpdetie: bool = false,
    tcie: bool = false,
    errie: bool = false,
    dnf: u4 = 0,
    anoff: bool = false,
    reserved0: u1 = 0,
    dent: bool = false,
    denr: bool = false,
    sbctl: bool = false,
    ss: bool = false,
    wuen: bool = false,
    gcen: bool = false,
    smbhaen: bool = false,
    smbdaen: bool = false,
    smbalten: bool = false,
    pecen: bool = false,
    reserved1: u8 = 0,
};

pub const I2cCtl1 = bitpack struct(u32) {
    saddress: u10 = 0,
    trdir: bool = false,
    add10en: bool = false,
    head10r: bool = false,
    start: bool = false,
    stop: bool = false,
    nacken: bool = false,
    bytenum: u8 = 0,
    reload: bool = false,
    autoend: bool = false,
    pectrans: bool = false,
    reserved0: u5 = 0,
};

pub const I2cSaddr0 = bitpack struct(u32) {
    address: u10 = 0,
    addformat: bool = false,
    reserved0: u4 = 0,
    addressen: bool = false,
    reserved1: u16 = 0,
};

pub const I2cSaddr1 = bitpack struct(u32) {
    address2: u8 = 0,
    addmsk2: u3 = 0,
    reserved1: u4 = 0,
    address2en: bool = false,
    reserved2: u16 = 0,
};

pub const I2cTiming = bitpack struct(u32) {
    scll: u8 = 0,
    sclh: u8 = 0,
    sdadely: u4 = 0,
    scldely: u4 = 0,
    reserved0: u4 = 0,
    psc: u4 = 0,
};

pub const I2cTimeout = bitpack struct(u32) {
    bustoa: u12 = 0,
    toidle: bool = false,
    reserved0: u2 = 0,
    toen: bool = false,
    bustob: u12 = 0,
    reserved1: u3 = 0,
    extoen: bool = false,
};

pub const I2cStat = bitpack struct(u32) {
    tbe: bool = true,
    ti: bool = false,
    rbne: bool = false,
    addsend: bool = false,
    nack: bool = false,
    stpdet: bool = false,
    tc: bool = false,
    tcr: bool = false,
    berr: bool = false,
    lostarb: bool = false,
    ouerr: bool = false,
    pecerr: bool = false,
    timeout: bool = false,
    smbalt: bool = false,
    reserved0: u1 = 0,
    i2cbsy: bool = false,
    tr: bool = false,
    readdr: u7 = 0,
    reserved1: u8 = 0,
};

pub const I2cStatc = bitpack struct(u32) {
    reserved0: u3 = 0,
    addsendc: bool = false,
    nackc: bool = false,
    stpdetc: bool = false,
    reserved1: u2 = 0,
    berrc: bool = false,
    lostarbc: bool = false,
    ouerrc: bool = false,
    pecerrc: bool = false,
    timeoutc: bool = false,
    smbaltc: bool = false,
    reserved2: u18 = 0,
};

pub const I2cCtl2 = bitpack struct(u32) {
    reserved0: u9 = 0,
    addm: u7 = 0,
    reserved1: u16 = 0,
};

pub const I2c = extern struct {
    ctl0: I2cCtl0,
    ctl1: I2cCtl1,
    saddr0: I2cSaddr0,
    saddr1: I2cSaddr1,
    timing: I2cTiming,
    timeout: I2cTimeout,
    stat: I2cStat,
    statc: I2cStatc,
    pec: u32,
    rdata: u32,
    tdata: u32,
    reserved0: [25]u32,
    ctl2: I2cCtl2,
};

pub const i2c0: *volatile I2c = @ptrFromInt(I2C0_BASE);
pub const i2c1: *volatile I2c = @ptrFromInt(I2C1_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x94, @sizeOf(I2c));
}

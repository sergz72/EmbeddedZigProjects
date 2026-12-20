const SPI_BASE = 0x40013000;

pub const SpiCtl0 = bitpack struct(u32) {
    ckph: bool = false,
    ckpl: bool = false,
    mstmod: bool = false,
    psc: u3 = 0,
    spien: bool = false,
    lf: bool = false,
    swnss: bool = false,
    swnssen: bool = false,
    ro: bool = false,
    ff16: bool = false,
    crcnt: bool = false,
    crcen: bool = false,
    bdoen: bool = false,
    bden: bool = false,
    reserved0: u16 = 0,
};

pub const SpiCtl1 = bitpack struct(u32) {
    dmaren: bool = false,
    dmaten: bool = false,
    nssdrv: bool = false,
    reserved0: u1 = 0,
    tmod: bool = false,
    errie: bool = false,
    rbneie: bool = false,
    tbeie: bool = false,
    reserved1: u24 = 0,
};

pub const SpiStat = bitpack struct(u32) {
    rbne: bool = false,
    tbe: bool = true,
    reserved0: u1 = 0,
    txurerr: bool = false,
    crcerr: bool = false,
    conferr: bool = false,
    rxorerr: bool = false,
    trans: bool = false,
    ferr: bool = false,
    reserved1: u23 = 0,
};

pub const Spi = extern struct {
    ctl0: SpiCtl0,
    ctl1: SpiCtl1,
    stat: SpiStat,
    data: u32,
    crcpoly: u32,
    rcrc: u32,
    tcrc: u32,
};

pub const spi: *volatile Spi = @ptrFromInt(SPI_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x1C, @sizeOf(Spi));
}

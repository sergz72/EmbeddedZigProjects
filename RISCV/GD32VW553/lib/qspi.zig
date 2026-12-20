const QSPI_BASE = 0x40025800;

pub const QspiCtl = bitpack struct(u32) {
    qspien: bool = false,
    abort: bool = false,
    dmaen: bool = false,
    tmouten: bool = false,
    ssample: u2 = 1,
    sckden: bool = false,
    reserved0: u1 = 0,
    ftl: u4 = 0,
    sckdvalue: u4 = 0,
    terrie: bool = false,
    tcie: bool = false,
    ftie: bool = false,
    rpmfie: bool = false,
    tmoutie: bool = false,
    reserved1: u1 = 0,
    rpms: bool = false,
    rpmm: bool = false,
    psc: u8 = 0,
};

pub const QspiDcfg = bitpack struct(u32) {
    ckmod: bool = false,
    reserved0: u7 = 0,
    cshc: u3 = 0,
    reserved1: u5 = 0,
    fmsz: u5 = 31,
    reserved2: u11 = 0,
};

pub const QspiStat = bitpack struct(u32) {
    terr: bool = false,
    tc: bool = false,
    ft: bool = true,
    rpmf: bool = false,
    tmout: bool = false,
    busy: bool = false,
    reserved0: u2 = 0,
    fl: u5 = 0,
    reserved1: u19 = 0,
};

pub const QspiStatc = bitpack struct(u32) {
    terrc: bool = false,
    tcc: bool = false,
    reserved0: u1 = 0,
    rpmfc: bool = false,
    tmoutc: bool = false,
    reserved1: u27 = 0,
};

pub const QspiTcfg = bitpack struct(u32) {
    instruction: u8 = 0,
    imod: u2 = 0,
    addrmod: u2 = 0,
    addrsz: u2 = 0,
    altemod: u2 = 0,
    altesz: u2 = 0,
    dumyc: u5 = 0,
    reserved0: u1 = 0,
    datamod: u2 = 0,
    fmod: u2 = 0,
    sioo: bool = false,
    reserved1: u3 = 0,
};

pub const QspiFlush = bitpack struct(u32) {
    flush: bool = false,
    reserved0: u31 = 0,
};

pub const Qspi = extern struct {
    ctl: QspiCtl,
    dcfg: QspiDcfg,
    stat: QspiStat,
    statc: QspiStatc,
    dtlen: u32,
    tcfg: QspiTcfg,
    addr: u32,
    alte: u32,
    data: u32,
    statmk: u32,
    statmatch: u32,
    interval: u32,
    tmout: u32,
    flush: QspiFlush,
};

pub const qspi: *volatile Qspi = @ptrFromInt(QSPI_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x38, @sizeOf(Qspi));
}

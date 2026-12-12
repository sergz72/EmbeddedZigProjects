const SQI_BASE = 0xFFFF000;

pub const SqiCtrla = bitpack struct(u32) {
    reserved0: u6 = 0,
    runstdby: bool = false,
    reserved1: u25 = 0,
};

pub const SqiIntf = bitpack struct(u32) {
    sqi: bool = false,
    reserved0: u31 = 0,
};

pub const SqiSyncbusy = bitpack struct(u32) {
    swrst: bool,
    reserved0: u31,
};

pub const SqiXcon1 = bitpack struct(u32) {
    typecmd: u2 = 0,
    typeaddr: u2 = 0,
    typemode: u2 = 0,
    typedummy: u2 = 0,
    typedata: u2 = 0,
    readopcode: u8 = 3,
    addrbytes: u3 = 3,
    dummybytes: u3 = 1,
    ddrcmd: bool = false,
    ddraddr: bool = false,
    ddrmode: bool = false,
    ddrdummy: bool = false,
    ddrdata: bool = false,
    sdrcmd: bool = true,
    reserved0: u2 = 0,
};

pub const SqiXcon2 = bitpack struct(u32) {
    modecode: u8 = 160,
    modebytes: u2 = 0,
    devsel: u3 = 0,
    reserved0: u19 = 0,
};

pub const SqiCfg = bitpack struct(u32) {
    mode: u3 = 1,
    cpha: bool = false,
    cpol: bool = false,
    lsbf: bool = false,
    reserved0: u3 = 0,
    wp: bool = true,
    hold: bool = true,
    bursten: bool = true,
    ahb_burst_incr4_en: bool = true,
    ahb_burst_incr8_en: bool = true,
    ahb_burst_incr16_en: bool = true,
    reserved1: u1 = 0,
    reset: bool = false,
    txbufrst: bool = false,
    rxbufrst: bool = false,
    conbufrst: bool = false,
    dataen: u2 = 0,
    reserved2: u1 = 0,
    sqien: bool = false,
    csen: u8 = 1,
};

pub const SqiCon = bitpack struct(u32) {
    txrxcount: u16 = 0,
    cmdinit: u2 = 0,
    lanemode: u2 = 0,
    devsel: u2 = 0,
    dassert: bool = false,
    ddrmode: bool = false,
    scheck: bool = false,
    reserved0: u7 = 0,
};

pub const SqiClkcon = bitpack struct(u32) {
    en: bool = true,
    stable: bool = false,
    reserved0: u6 = 0,
    clkdiv: u11 = 0,
    reserved1: u13 = 0,
};

pub const SqiCmdIntThr = bitpack struct(u32) {
    rxthr: u8 = 1,
    txthr: u8 = 1,
    reserved0: u16 = 0,
};

pub const SqiInt = bitpack struct(u32) {
    txempty: bool = true,
    txfull: bool = false,
    txthr: bool = true,
    rxempty: bool = true,
    rxfull: bool = false,
    rxthr: bool = true,
    confull: bool = false,
    conempty: bool = true,
    conthr: bool = false,
    bddone: bool = false,
    pktcomp: bool = false,
    dmae: bool = false,
    reserved0: u20 = 0,
};

pub const SqiStat1 = bitpack struct(u32) {
    rxbufcnt: u16,
    txbuffree: u16,
};

pub const SqiStat2 = bitpack struct(u32) {
    txov: bool,
    rxun: bool,
    reserved0: u1,
    sqid0: bool,
    sqid1: bool,
    sqid2: bool,
    sqid3: bool,
    conavail: u3,
    reserved1: u6,
    cmdstat: u2,
    reserved2: u14,
};

pub const SqiBdcon = bitpack struct(u32) {
    dmaen: bool = false,
    pollen: bool = false,
    start: bool = false,
    reserved0: u29 = 0,
};

pub const SqiBdstat = bitpack struct(u32) {
    bdcon: u16,
    dmaactv: bool,
    dmastart: bool,
    bdstate: u4,
    reserved0: u10,
};

pub const SqiBdpollcon = bitpack struct(u32) {
    pollcon: u16 = 0,
    reserved0: u16 = 0,
};

pub const SqiBdtxdstat = bitpack struct(u32) {
    txcurbuflen: u16 = 0,
    txbufcnt: u8 = 0,
    reserved0: u8 = 0,
};

pub const SqiBdrxdstat = bitpack struct(u32) {
    rxcurbuflen: u16,
    rxbufcnt: u1 = 0,
    reserved0: u15,
};

pub const SqiThr = bitpack struct(u32) {
    thres: u3 = 0,
    reserved0: u29 = 0,
};

pub const SqiTapcon = bitpack struct(u32) {
    clkoutdly: u4 = 1,
    dataoutdly: u4 = 2,
    sdrclkindly: u6 = 0,
    reserved0: u2 = 1,
    ddrdatindly: u4 = 1,
    sdrdatindly: u4 = 1,
    ddrclkindly: u6 = 0,
    reserved1: u2 = 0,
};

pub const SqiMemstat = bitpack struct(u32) {
    statcmd: u16 = 5,
    statbytes: u2 = 1,
    typestat: u2 = 0,
    statpos: bool = false,
    reserved0: u11 = 0,
};

pub const SqiXcon3 = bitpack struct(u32) {
    init1cmd1: u8 = 0,
    init1cmd2: u8 = 0,
    init1cmd3: u8 = 0,
    init1type: u2 = 0,
    init1count: u2 = 0,
    init1scheck: bool = false,
    reserved0: u3 = 0,
};

pub const SqiXcon4 = bitpack struct(u32) {
    init2cmd1: u8 = 0,
    init2cmd2: u8 = 0,
    init2cmd3: u8 = 0,
    init2type: u2 = 0,
    init2count: u2 = 0,
    init2scheck: bool = false,
    reserved0: u3 = 0,
};

pub const Sqi = extern struct {
    ctrla: SqiCtrla,
    reserved0: [3]u32,
    intenclr: SqiIntf,
    intenset: SqiIntf,
    intflag: SqiIntf,
    reserved1: u32,
    syncbusy: SqiSyncbusy,
    reserved2: [55]u32,
    xcon1: SqiXcon1,
    xcon2: SqiXcon2,
    cfg: SqiCfg,
    con: SqiCon,
    clkcon: SqiClkcon,
    cmdthr: SqiCmdIntThr,
    intthr: SqiCmdIntThr,
    inten: SqiInt,
    intstat: SqiInt,
    txdata: u32,
    rxdata: u32,
    stat1: SqiStat1,
    stat2: SqiStat2,
    bdcon: SqiBdcon,
    bdcuradd: u32,
    reserved3: u32,
    bdbaseadd: u32,
    bdstat: SqiBdstat,
    bdpollcon: SqiBdpollcon,
    bdtxdstat: SqiBdtxdstat,
    bdrxdstat: SqiBdrxdstat,
    thr: SqiThr,
    intsigen: SqiInt,
    tapcon: SqiTapcon,
    memstat: SqiMemstat,
    xcon3: SqiXcon3,
    xcon4: SqiXcon4,
};

pub const sqi: *volatile Sqi = @ptrFromInt(SQI_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x16C, @sizeOf(Sqi));
}

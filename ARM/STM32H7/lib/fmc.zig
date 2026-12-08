const builtin = @import("builtin");
const sdram = if (builtin.is_test) @import("sdram.zig") else @import("sdram");

const FMC_BASE = 0x52004000;

pub const FMC_BANK1: usize = 0x60000000;
pub const FMC_BANK2: usize = 0x64000000;
pub const FMC_BANK3: usize = 0x68000000;
pub const FMC_BANK4: usize = 0x6C000000;
pub const FMC_NAND:  usize = 0x80000000;
pub const SDRAM_BANK1: usize = 0xC0000000;
pub const SDRAM_BANK2: usize = 0xD0000000;

pub const FmcBmap = enum(u2) {
    default = 0,
    nor_psram = 1,
    sdram_bank2 = 2
};

pub const FmcCpsize = enum(u3) {
    no_burst_split = 0,
    _128bytes = 1,
    _256bytes = 2,
    _1024bytes = 4
};

pub const FmcBcr = bitpack struct(u32) {
    mbken: bool = true,
    muxen: bool = true,
    mtyp: u2 = 2,
    mwid: u2 = 1,
    faccen: bool = true,
    reserved0: u1 = 0,
    bursten: bool = false,
    waitpol: bool = false,
    reserved1: u1 = 0,
    waitcfg: bool = false,
    wren: bool = true,
    waiten: bool = true,
    extmod: bool = false,
    asyncwait: bool = false,
    cpsize: FmcCpsize = .no_burst_split,
    cburstrw: bool = false,
    cclken: bool = false,
    wfdis: bool = false,
    reserved2: u2 = 0,
    bmap: FmcBmap = .default,
    reserved3: u5 = 0,
    fmcen: bool = false,
};

pub const FmcAccmod = enum(u2) {
    A = 0,
    B = 1,
    C = 2,
    D = 3
};

pub const FmcBtr = bitpack struct(u32) {
    addset: u4 = 15,
    addhld: u4 = 15,
    datast: u8 = 255,
    busturn: u4 = 15,
    clkdiv: u4 = 15,
    datlat: u4 = 15,
    accmod: FmcAccmod = .A,
    reserved0: u2 = 0,
};

pub const FmcEccps = enum(u3) {
    _256bytes = 0,
    _512bytes = 1,
    _1024bytes = 2,
    _2048bytes = 3,
    _4096bytes = 4,
    _8192bytes = 5
};

pub const FmcPwid = enum(u2) {
    _8bits = 0,
    _16bits = 1
};

pub const FmcPcr = bitpack struct(u32) {
    reserved0: u1 = 0,
    pwaiten: bool = false,
    pbken: bool = false,
    reserved1: u1 = 0,
    pwid: FmcPwid = ._16bits,
    eccen: bool = false,
    reserved2: u2 = 0,
    tclr: u4 = 0,
    tar: u4 = 0,
    eccps: FmcEccps = ._256bytes,
    reserved3: u12 = 0,
};

pub const FmcSr = bitpack struct(u32) {
    irs: bool = false,
    ils: bool = false,
    ifs: bool = false,
    iren: bool = false,
    ilen: bool = false,
    ifen: bool = false,
    fempt: bool = true,
    reserved0: u25 = 0,
};

pub const FmcPmem = bitpack struct(u32) {
    memset: u8 = 252,
    memwait: u8 = 252,
    memhold: u8 = 252,
    memhiz: u8 = 252,
};

pub const FmcPatt = bitpack struct(u32) {
    attset: u8 = 252,
    attwait: u8 = 252,
    atthold: u8 = 252,
    atthiz: u8 = 252,
};

pub const FmcBwtrr = bitpack struct(u32) {
    addset: u4 = 15,
    addhld: u4 = 15,
    datast: u8 = 255,
    busturn: u4 = 15,
    reserved0: u8 = 0,
    accmod: FmcAccmod = .A,
    reserved1: u2 = 0,
};

pub const FmcSdclk = enum(u2) {
    disabled = 0,
    two_hclk_periods = 2,
    three_hclk_periods = 3
};

pub const FmcSdcr = bitpack struct(u32) {
    nc: sdram.SdramNc = ._8,
    nr: sdram.SdramNr = ._11,
    mwid: sdram.SdramMw = ._16,
    nb: bool = true,
    cas: sdram.SdramCasLatency = ._1,
    wp: bool = true,
    sdclk: FmcSdclk = .disabled,
    rburst: bool = false,
    rpipe: sdram.SdramPipe = ._0,
    reserved0: u17 = 0,
};

pub const FmcSdtr = bitpack struct(u32) {
    tmrd: sdram.SdramDelay = ._16,
    txsr: sdram.SdramDelay = ._16,
    tras: sdram.SdramDelay = ._16,
    trc: sdram.SdramDelay = ._16,
    twr: sdram.SdramDelay = ._16,
    trp: sdram.SdramDelay = ._16,
    trcd: sdram.SdramDelay = ._16,
    reserved0: u4 = 0,
};

pub const FmcSdcmrMode = enum(u3) {
    normal_mode = 0,
    clock_configuration_enable = 1,
    all_bank_precharge = 2,
    auto_refresh = 3,
    load_mode_register = 4,
    self_refresh = 5,
    power_down = 6
};

pub const FmcSdcmr = bitpack struct(u32) {
    mode: FmcSdcmrMode = .normal_mode,
    ctb2: bool = false,
    ctb1: bool = false,
    nrfs: sdram.SdramDelay = ._1,
    mrd: u14 = 0,
    reserved0: u9 = 0,
};

pub const FmcSdrtr = bitpack struct(u32) {
    cre: bool = false,
    count: u13 = 0,
    reie: bool = false,
    reserved0: u17 = 0,
};

pub const FsmcSdsrMode = enum(u2) {
    normal = 0,
    self_refresh = 1,
    power_down = 2,
    _
};

pub const FmcSdsr = bitpack struct(u32) {
    re: bool,
    modes1: FsmcSdsrMode,
    modes2: FsmcSdsrMode,
    reserved0: u27,
};

pub const FmcBtcr = extern struct {
    bcr: FmcBcr,
    btr: FmcBtr
};

pub const FmcBwtr = extern struct {
    bwtr: FmcBwtrr,
    reserved: u32
};

pub const SDRAMBank = enum(u1) {
    bank1 = 0,
    bank2 = 1
};

pub const FmcSdramInit = struct {
    bank: SDRAMBank,
    sdclk: FmcSdclk,
};

pub const Fmc = extern struct {
    btcr: [4]FmcBtcr,
    reserved0: [24]u32,
    pcr: FmcPcr,
    sr: FmcSr,
    pmem: FmcPmem,
    patt: FmcPatt,
    reserved1: u32,
    eccr: u32,
    reserved2: [27]u32,
    bwtr: [4]FmcBwtr,
    reserved6: [7]u32,
    sdcr: [2]FmcSdcr,
    sdtr: [2]FmcSdtr,
    sdcmr: FmcSdcmr,
    sdrtr: FmcSdrtr,
    sdsr: FmcSdsr,

    pub fn initSdram(self: *volatile Fmc, init: FmcSdramInit, settings: sdram.Sdram) void {
        const bank: usize = @intFromEnum(init.bank);
        const sdcr: FmcSdcr = .{
            .nc = settings.nc,
            .nr = settings.nr,
            .mwid = settings.mw,
            .nb = settings.four_banks,
            .cas = settings.cas_latency,
            .wp = false,
            .sdclk = .disabled,
            .rburst = settings.burst_read,
            .rpipe = settings.read_pipe,
        };
        const sdtr: FmcSdtr = .{
            .tmrd = settings.load_mode_register_to_active,
            .txsr = settings.exit_self_refresh_delay,
            .tras = settings.self_refresh_time,
            .trc = settings.row_cycle_delay,
            .twr = settings.recovery_delay,
            .trp = settings.row_precharge_delay,
            .trcd = settings.row_to_column_delay
        };
        if (init.bank == .bank2) {
            self.sdcr[0] = sdcr;
            self.sdtr[0] = sdtr;
        }
        self.sdcr[bank] = sdcr;
        self.sdtr[bank] = sdtr;
        self.sdramInitSequence();
    }

    fn sdramInitSequence(self: *volatile Fmc) void {
        _ = self;
        //todo
    }
};

pub const fmc: *volatile Fmc = @ptrFromInt(FMC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x15C, @sizeOf(Fmc));
}

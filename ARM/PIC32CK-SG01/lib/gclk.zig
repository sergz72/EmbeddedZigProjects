const GCLK_BASE = 0x44010000;

pub const GclkCtrla = bitpack struct(u8) {
    swrst: bool = false,
    reserved0: u7 = 0,
};

pub const GclkSyncbusy = bitpack struct(u32) {
    swrst: bool,
    reserved0: u1,
    genctrl: u12,
    reserved1: u18,
};

pub const GclkSrc = enum(u4) {
    xosc = 0,
    gclkin = 1,
    gclkgen1 = 2,
    osculp32k = 3,
    xosc32k = 4,
    dfll = 5,
    pll0_0 = 6,
    pll0_1 = 7,
    pll0_2 = 8,
    pll0_3 = 9,
    pll0_4 = 10,
    pll0_5 = 11,
};

pub const GclkGenCtrl = bitpack struct(u32) {
    src: GclkSrc = .xosc,
    reserved0: u4 = 0,
    genen: bool = false,
    idc: bool = false,
    oov: bool = false,
    oe: bool = false,
    divsel: bool = false,
    runstdby: bool = false,
    reserved1: u2 = 0,
    div: u16 = 0,
};

pub const GclkPchCtrl = bitpack struct(u32) {
    gen: u4 = 0,
    reserved0: u2 = 0,
    chen: bool = false,
    wrtlock: bool = false,
    reserved1: u24 = 0,
};

pub const Gclk = extern struct {
    ctrla: GclkCtrla,
    reserved0: [3]u8,
    syncbusy: GclkSyncbusy,
    reserved1: [6]u32,
    genctrl: [12]GclkGenCtrl,
    reserved2: [12]u32,
    pchctrl: [48]GclkPchCtrl,
};

pub const GclkChannel = enum(usize) {
    dfll48 = 0,
    pll = 1,
    feqm_msr0 = 2,
    feqm_msr1 = 3,
    feqm_ref = 4,
    eic = 5,
    evsys_ch0 = 6,
    evsys_ch1 = 7,
    evsys_ch2 = 8,
    evsys_ch3 = 9,
    evsys_ch4 = 10,
    evsys_ch5 = 11,
    evsys_ch6 = 12,
    evsys_ch7 = 13,
    evsys_ch8 = 14,
    evsys_ch9 = 15,
    evsys_ch10 = 16,
    evsys_ch11 = 17,
    sercom_sdmmc_slow = 18,
    sercom0_core = 19,
    sercom1_core = 20,
    sercom2_core = 21,
    sercom3_core = 22,
    tcc0_tcc1 = 23,
    tcc2_tcc3 = 24,
    sercom4_core = 25,
    sercom5_core = 26,
    sercom6_core = 27,
    sercom7_core = 28,
    tcc4 = 29,
    tcc5 = 30,
    tcc6 = 31,
    tcc7 = 32,
    adc = 33,
    ac = 34,
    ptc = 35,
    spi_ixs = 36,
    ccl = 37,
    pdec = 38,
    can0 = 39,
    can1 = 40,
    eth_tx = 41,
    eth_tsu = 42,
    sqi = 43,
    sdmmc0 = 44,
    sdmmc1 = 45,
    usb = 46,
    trace = 47,
};

pub fn channelEnable(channel: GclkChannel, gen: u4) void {
    gclk.pchctrl[@backingInt(channel)] = GclkPchCtrl{
        .gen = gen,
        .chen = true,
    };
}

pub fn setXosc32kForDfll48(gen: u4) void {
    gclk.genctrl[gen] = GclkGenCtrl{
        .src = .xosc32k,
        .genen = true,
    };
    channelEnable(.dfll48, gen);
}

pub const gclk: *volatile Gclk = @ptrFromInt(GCLK_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x140, @sizeOf(Gclk));
}

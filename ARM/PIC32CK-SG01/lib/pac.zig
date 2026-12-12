const PAC_BASE = 0x4401C000;

pub const PacKey = enum(u8) {
    off = 0,
    clr = 1,
    set = 2,
    setlck = 3,
};

pub const PacPerid = enum(u16) {
    dsu = 0,
    fcr = 1,
    fcw = 2,
    pm = 3,
    supc = 4,
    rstc = 5,
    oscctrl = 6,
    osc32kctrl = 7,
    gclk = 8,
    mclk = 9,
    freqm = 10,
    wdt = 11,
    rtc = 12,
    eic = 13,
    pac = 14,
    tram = 15,
    mbistintf = 18,
    tdm = 19,
    flexram = 20,
    port = 32,
    dma0 = 33,
    dma1 = 34,
    hmatrix = 35,
    cmcc = 36,
    prm = 37,
    idau = 38,
    evsys = 39,
    sercom0 = 40,
    sercom1 = 41,
    sercom2 = 42,
    sercom3 = 43,
    tcc0 = 44,
    tcc1 = 45,
    tcc2 = 46,
    tcc3 = 47,
    sercom4 = 64,
    sercom5 = 65,
    sercom6 = 66,
    sercom7 = 67,
    tcc4 = 68,
    tcc5 = 69,
    tcc6 = 70,
    tcc7 = 71,
    adc = 72,
    ac = 73,
    ptc = 74,
    spi_ixs = 75,
    pcc = 76,
    ccl = 77,
    pdec = 78,
    can0 = 79,
    can1 = 80,
    eth = 81,
    trng = 82,
    sdmmc0 = 83,
    sdmmc1 = 84,
    usb = 85,
    ebi = 86,
    sqi = 96,
    usbhs = 97,
    hsm = 98,
};

pub const PacWrctrl = bitpack struct(u32) {
    perid: PacPerid = .dsu,
    key: PacKey = .off,
    reserved0: u8 = 0,
};

pub const PacEvInt = bitpack struct(u8) {
    err: bool = false,
    reserved0: u7 = 0,
};

pub const Pac = extern struct {
    wrctrl: PacWrctrl,
    evctrl: PacEvInt,
    reserved0: [3]u8,
    intenclr: PacEvInt,
    intenset: PacEvInt,
    reserved1: [6]u8,
    intflagahb: u32,
    intflaga: u32,
    intflagb: u32,
    intflagc: u32,
    intflagd: u32,
    reserved2: [4]u32,
    statusa: u32,
    statusb: u32,
    statusc: u32,
    statusd: u32,
    reserved3: [4]u32,
    nonseca: u32,
    nonsecb: u32,
    nonsecc: u32,
    nonsecd: u32,
    reserved4: [4]u32,
    seclocka: u32,
    seclockb: u32,
    seclockc: u32,
    seclockd: u32,
};

pub const pac: *volatile Pac = @ptrFromInt(PAC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x84, @sizeOf(Pac));
}

const MCLK_BASE = 0x44012000;

pub const MclkInt = bitpack struct(u32) {
    ckrdy: bool = false,
    reserved0: u31 = 0,
};

pub const MclkClkmskAhb = bitpack struct(u32) {
    reserved: u3,
    dsu: bool = true,
    fcr: bool,
    fcw: bool,
    pac: bool,
    reserved2: u1,
    dma0: bool = true,
    dma1: bool = true,
    reserved3: u2,
    prm: bool = true,
    can0: bool = true,
    can1: bool = true,
    eth: bool = true,
    sqi: bool = false,
    sdmmc0: bool = false,
    sdmmc1: bool = true,
    usbfs: bool = false,
    usbhs: bool = false,
    ebi: bool = false,
    hsm: bool = false,
    reserved4: u9
};

pub const MclkClkmskApb1 = bitpack struct(u32) {
    dsu: bool = true,
    fcr: bool = true,
    fcw: bool = true,
    reserved: u2,
    rstc: bool = true,
    oscctrl: bool = true,
    osc32kctrl: bool = true,
    reserved2: u2,
    freqm: bool = true,
    wdt: bool = true,
    rtc: bool = true,
    eic: bool = true,
    pac: bool = false,
    tram: bool = false,
    reserved3: u2,
    mbistintf: bool = false,
    tdm: bool = true,
    reserved4: u12,
};

pub const MclkClkmskApb2 = bitpack struct(u32) {
    port: bool = true,
    dma0: bool = true,
    dma1: bool = true,
    reserved: u1,
    prm: bool = true,
    idau: bool = true,
    evsys: bool = true,
    sercom0: bool = true,
    sercom1: bool = true,
    sercom2: bool = true,
    sercom3: bool = true,
    tcc0: bool = true,
    tcc1: bool = true,
    tcc2: bool = true,
    tcc3: bool = true,
    reserved2: u17
};

pub const MclkClkmskApb3 = bitpack struct(u32) {
    sercom4: bool = true,
    sercom5: bool = true,
    sercom6: bool = true,
    sercom7: bool = true,
    tcc4: bool = true,
    tcc5: bool = true,
    tcc6: bool = true,
    tcc7: bool = true,
    adc: bool = true,
    ac: bool = true,
    ptc: bool = true,
    i2s: bool = true,
    pcc: bool = true,
    ccl: bool = true,
    pdec: bool = true,
    eth: bool = true,
    trng: bool = true,
    usb: bool = true,
    ebi: bool = true,
    bsdap: bool = true,
    reserved: u12
};

pub const MclkClkdiv = enum(u8) {
    div1 = 1,
    div2 = 2,
    div4 = 4,
    div8 = 8,
    div16 = 16,
    div32 = 32,
    div64 = 64,
    div128 = 128,
};

pub const MclkOdoff = bitpack struct(u32) {
    odmsk: bool = false,
    reserved0: u31 = 0,
};

pub const Mclk = extern struct {
    intenclr: MclkInt,
    intenset: MclkInt,
    intflag: MclkInt,
    clkdiv: MclkClkdiv,
    reserved0: [11]u32,
    clkmsk_ahb: MclkClkmskAhb,
    clkmsk_apb1: MclkClkmskApb1,
    clkmsk_apb2: MclkClkmskApb2,
    clkmsk_apb3: MclkClkmskApb3,
    reserved1: [5]u32,
    odoff: MclkOdoff
};

pub const mclk: *volatile Mclk = @ptrFromInt(MCLK_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x64, @sizeOf(Mclk));
}

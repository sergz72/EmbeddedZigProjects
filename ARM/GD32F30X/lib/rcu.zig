const RCU_BASE: usize = 0x40021000;

pub const RcuCtl = bitpack struct(u32) {
    irc8men: bool = true,
    irc8mstb: bool = true,
    reserved: u1 = 0,
    irc8madj: u5 = 0x10,
    irc8mcalib: u8,
    hxtalen: bool = false,
    hxtalstb: bool = false,
    hxtalbps: bool = false,
    ckmen: bool = false,
    reserved2: u4 = 0,
    pllen: bool = false,
    pllstb: bool = false,
    reserved3: u6 = 0
};

pub const RcuCfg0Sw = enum(u2) {
    irc8m = 0,
    hxtal = 1,
    pll = 2
};

pub const RcuCfgAhbPsc = enum(u4) {
    off = 0,
    div2 = 8,
    div4 = 9,
    div8 = 10,
    div16 = 11,
    div64 = 12,
    div128 = 13,
    div256 = 14,
    div512 = 15
};

pub const RcuCfgApbPsc = enum(u3) {
    off = 0,
    div2 = 4,
    div4 = 5,
    div8 = 6,
    div16 = 7
};

pub const RcuCfgCkout = enum(u3) {
    off = 0,
    sysclk = 4,
    irc8m = 5,
    hxtal = 6,
    plldiv2 = 7
};

pub const RcuAdcPsc = enum(u5) {
    div2 = 0,
    div4 = 1,
    div6 = 2,
    div8 = 3,
    div12 = 5,
    div16 = 7,
    div5 = 8,
    div10 = 10,
    div20 = 11,
};

pub const RcuUsbdPsc = enum(u3) {
    _1p5 = 0,
    _1 = 1,
    _2p5 = 2,
    _2 = 3,
    _3 = 4,
    _3p5 = 5,
    _4 = 6,
};

pub const RcuCfg0 = bitpack struct(u32) {
    scs: RcuCfg0Sw = .irc8m,
    scss: RcuCfg0Sw = .irc8m,
    ahbpsc: RcuCfgAhbPsc = .off,
    apb1psc: RcuCfgApbPsc = .off,
    apb2psc: RcuCfgApbPsc = .off,
    adcpsc: u2 = 0,
    pllsel: bool  = false,
    predv0: bool = false,
    pllmf: u4 = 0,
    usbdpsc: u2 = 0,
    ckout0sel: RcuCfgCkout = .off,
    pllmf4: u1 = 0,
    adcpsc2: u1 = 0,
    reserved: u1 = 0,
    pllmf5: u1 = 0,
    usbdpsc2: u1 = 0
};

pub const RcuCfg1 = bitpack struct(u32) {
    reserved: u29 = 0,
    adcpsc3: u1 = 0,
    pllpresel: bool = false,
    reserved2: u1 = 0
};

pub const RcuAhben = bitpack struct(u32) {
    dma0en: bool = false,
    dma1en: bool = false,
    sramspen: bool = true,
    reserved: u1 = 0,
    fmcspen: bool = true,
    reserved2: u1 = 0,
    crcen: bool = false,
    reserved3: u1 = 0,
    exmcen: bool = false,
    reserved4: u1 = 0,
    sdioen: bool = false,
    reserved5: u21 = 0
};

pub const RcuApb2 = bitpack struct(u32) {
    af: bool = false,
    reserved: u1 = 0,
    pa: bool = false,
    pb: bool = false,
    pc: bool = false,
    pd: bool = false,
    pe: bool = false,
    pf: bool = false,
    pg: bool = false,
    adc0: bool = false,
    adc1: bool = false,
    timer0: bool = false,
    spi0: bool = false,
    timer7: bool = false,
    usart0: bool = false,
    adc2: bool = false,
    reserved4: u3 = 0,
    timer8: bool = false,
    timer9: bool = false,
    timer10: bool = false,
    reserved6: u10 = 0
};

pub const RcuApb1 = bitpack struct(u32) {
    timer1: bool = false,
    timer2: bool = false,
    timer3: bool = false,
    timer4: bool = false,
    timer5: bool = false,
    timer6: bool = false,
    timer11: bool = false,
    timer12: bool = false,
    timer13: bool = false,
    reserved: u2 = 0,
    wwdgt: bool = false,
    reserved2: u2 = 0,
    spi1: bool = false,
    spi2: bool = false,
    reserved3: u1 = 0,
    usart1: bool = false,
    usart2: bool = false,
    usart3: bool = false,
    usart4: bool = false,
    i2c0: bool = false,
    i2c1: bool = false,
    usbd: bool = false,
    reserved4: u1 = 0,
    can0: bool = false,
    can1: bool = false,
    bkpi: bool = false,
    pmu: bool = false,
    dac: bool = false,
    reserved6: u2 = 0
};

pub const RcuBdctlRtcsrc = enum(u2) {
    off = 0,
    lxtal = 1,
    irc40k = 2,
    xtal_div128 = 3
};

pub const RcuLxtalDri = enum(u2) {
    low = 0,
    medium_low = 1,
    medium_high = 2,
    high = 3
};

pub const RcuBdctl = bitpack struct(u32) {
    lxtalen: bool = false,
    lxtalstb: bool = false,
    lxtalbps: bool = false,
    lxtaldri: RcuLxtalDri = .high,
    reserved: u3 = 0,
    rtcsrc: RcuBdctlRtcsrc = .off,
    reserved2: u5 = 0,
    rtcen: bool = false,
    bkpst: bool = false,
    reserved3: u15 = 0,
};

pub const RcuAddCtl = bitpack struct(u32) {
    ck48msel: bool = false,
    reserved: u15 = 0,
    irc48men: bool = false,
    irc48mstb: bool = false,
    reserved2: u6 = 0,
    irc48mcalib: u8 = 128
};

pub const RcuInt = bitpack struct(u32) {
    irc40kstbif: bool = false,
    lxtalstbif: bool = false,
    irc8mstbif: bool = false,
    hxtalstbif: bool = false,
    pllstbif: bool = false,
    pll1stbif: bool = false,
    pll2stbif: bool = false,
    ckmif: bool = false,
    irc40kstbie: bool = false,
    lxtalstbie: bool = false,
    irc8mstbie: bool = false,
    hxtalstbie: bool = false,
    pllstbie: bool = false,
    pll1stbie: bool = false,
    pll2stbie: bool = false,
    reserved0: u1 = 0,
    irc40kstbic: bool = false,
    lxtalstbic: bool = false,
    irc8mstbic: bool = false,
    hxtalstbic: bool = false,
    pllstbic: bool = false,
    pll1stbic: bool = false,
    pll2stbic: bool = false,
    ckmic: bool = false,
    reserved1: u8 = 0,
};

pub const RcuRstsck = bitpack struct(u32) {
    irc40ken: bool = false,
    irc40kstb: bool = false,
    reserved0: u22 = 0,
    rstfc: bool = false,
    reserved1: u1 = 0,
    eprstf: bool = true,
    porrstf: bool = true,
    swrstf: bool = false,
    fwdgtrstf: bool = false,
    wwdgtrstf: bool = false,
    lprstf: bool = false,
};

pub const RcuAhbrst = bitpack struct(u32) {
    reserved0: u12 = 0,
    usbfsrst: bool = false,
    reserved1: u1 = 0,
    enetrst: bool = false,
    reserved2: u17 = 0,
};

pub const RcuDsv = bitpack struct(u32) {
    dslpvs: u3 = 0,
    reserved0: u29 = 0,
};

pub const RcuAddint = bitpack struct(u32) {
    reserved0: u6 = 0,
    irc48mstbif: bool = false,
    reserved1: u7 = 0,
    irc48mstbie: bool = false,
    reserved2: u7 = 0,
    irc48mstbic: bool = false,
    reserved3: u9 = 0,
};

pub const RcuAddapb1 = bitpack struct(u32) {
    reserved0: u27 = 0,
    ctc: bool = false,
    reserved1: u4 = 0,
};

pub const Rcu = extern struct {
    ctl: RcuCtl,
    cfg0: RcuCfg0,
    int: RcuInt,
    apb2rst: RcuApb2,
    apb1rst: RcuApb1,
    ahben: RcuAhben,
    apb2en: RcuApb2,
    apb1en: RcuApb1,
    bdctl: RcuBdctl,
    rstsck: RcuRstsck,
    ahbrst: RcuAhbrst,
    cfg1: RcuCfg1,
    reserved2: u32,
    dsv: RcuDsv,
    reserved3: [34]u32,
    addctl: RcuAddCtl,
    reserved4: [2]u32,
    addint: RcuAddint,
    reserved5: [4]u32,
    addapb1rst: RcuAddapb1,
    addapb1en: RcuAddapb1
};

pub const rcu: *volatile Rcu = @ptrFromInt(RCU_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xE8, @sizeOf(Rcu));
}

const OSCCTRL_BASE = 0x4400C000;

pub const OscctrlEvctrl = bitpack struct(u32) {
    cfdeo: bool = false,
    reserved0: u31 = 0,
};

pub const OscctrlInt = bitpack struct(u32) {
    xoscrdy: bool = false,
    xoscfail: bool = false,
    clkfail: bool = false,
    reserved0: u5 = 0,
    dfllrdy: bool = false,
    dflllock: bool = false,
    dfllovf: bool = false,
    dfllunf: bool = false,
    dfllrcs: bool = false,
    dfllfail: bool = false,
    reserved1: u10 = 0,
    pll0lockr: bool = false,
    reserved2: u7 = 0,
};

pub const OscctrlStatus = bitpack struct(u32) {
    xoscrdy: bool,
    xoscfail: bool,
    clkfail: bool,
    xosccksw: bool,
    reserved0: u4,
    dfllrdy: bool,
    dflllock: bool,
    dfllovf: bool,
    dfllunf: bool,
    dfllrcs: bool,
    dfllfail: bool,
    reserved1: u18,
};

pub const OscctrlStartup = enum(u4) {
    _1cycles = 0,
    _2cycles = 1,
    _4cycles = 2,
    _8cycles = 3,
    _16cycles = 4,
    _32cycles = 5,
    _64cycles = 6,
    _128cycles = 7,
    _256cycles = 8,
    _512cycles = 9,
    _1024cycles = 10,
    _2048cycles = 11,
    _4096cycles = 12,
    _8192cycles = 13,
    _16384cycles = 14,
    _32768cycles = 15,
};

pub const OscctrlCfdpresc = enum(u4) {
    div1 = 0,
    div2 = 1,
    div4 = 2,
    div8 = 3,
    div16 = 4,
    div32 = 5,
    div64 = 6,
    div128 = 7,
};

pub const OscctrlUsbhsdiv = enum(u2) {
    disable = 0,
    div1 = 1,
    div2 = 2,
    div3 = 3,
};

pub const OscctrlXoscctrla = bitpack struct(u32) {
    reserved0: u1 = 0,
    enable: bool = false,
    agc: bool = false,
    xtalen: bool = false,
    cfden: bool = false,
    swben: bool = false,
    reserved1: u1 = 0,
    ondemand: bool = false,
    startup: OscctrlStartup = ._8192cycles,
    reserved2: u4 = 0,
    cfdpresc: OscctrlCfdpresc = .div1,
    reserved3: u4 = 0,
    usbhsdiv: OscctrlUsbhsdiv = .disable,
    reserved4: u5 = 0,
    wrtlock: bool = false,
};

pub const OscctrlXoscctrlb = bitpack struct(u32) {
    usrcfg: u8 = 0,
    reserved0: u23 = 0,
    wrtlock: bool = false,
};

pub const OscctrlDfllctrla = bitpack struct(u32) {
    reserved0: u1 = 1,
    enable: bool = true,
    wrtlock: bool = false,
    lowfreq: bool = false,
    reserved1: u3 = 1,
    ondemand: bool = true,
    reserved2: u24 = 0,
};

pub const OscctrlDfllctrlb = bitpack struct(u32) {
    loopen: bool = false,
    stable: bool = false,
    llaw: bool = false,
    usbcrm: bool = false,
    ccdis: bool = false,
    qldis: bool = false,
    reserved0: u1 = 0,
    waitlock: bool = false,
    reserved1: u24 = 0,
};

pub const OscctrlDflltune = bitpack struct(u32) {
    tune: u7 = 0,
    reserved0: u25 = 0,
};

pub const OscctrlDflldiff = bitpack struct(u32) {
    diff: u16,
    reserved0: u16,
};

pub const OscctrlDfllmul = bitpack struct(u32) {
    mul: u16 = 0,
    step: u7 = 0,
    reserved0: u9 = 0,
};

pub const OscctrlRefsel = enum(u3) {
    gclk = 0,
    xosc = 1,
    dfll48m = 2,
};

pub const OscctrlBwsel = enum(u3) {
    reserved = 0,
    _4to10MHz = 1,
    _10to20MHz = 2,
    _20to30MHz = 3,
    _30to60MHz = 4,
};

pub const OscctrlPll0ctrl = bitpack struct(u32) {
    reserved0: u1 = 0,
    enable: bool = false,
    wrtlock: bool = false,
    reserved1: u4 = 0,
    ondemand: bool = false,
    refsel: OscctrlRefsel = .gclk,
    bwsel: OscctrlBwsel = .reserved,
    reserved2: u18 = 0,
};

pub const OscctrlPll0fbdiv = bitpack struct(u32) {
    fbdiv: u10 = 0,
    reserved0: u22 = 0,
};

pub const OscctrlPll0refdiv = bitpack struct(u32) {
    refdiv: u6 = 0,
    reserved0: u26 = 0,
};

pub const OscctrlPll0postdiva = bitpack struct(u32) {
    postdiv0: u6 = 32,
    reserved0: u1 = 0,
    outen0: bool = false,
    postdiv1: u6 = 32,
    reserved1: u1 = 0,
    outen1: bool = false,
    postdiv2: u6 = 32,
    reserved2: u1 = 0,
    outen2: bool = false,
    postdiv3: u6 = 32,
    reserved3: u1 = 0,
    outen3: bool = false,
};

pub const OscctrlPll0postdivb = bitpack struct(u32) {
    postdiv4: u6 = 32,
    reserved0: u1 = 0,
    outen4: bool = false,
    postdiv5: u6 = 32,
    reserved1: u1 = 0,
    outen5: bool = false,
    reserved2: u16 = 0,
};

pub const OscctrlFracdiv0 = bitpack struct(u32) {
    reserved0: u7 = 0,
    remdiv: u9 = 0,
    intdiv: u15 = 32,
    reserved1: u1 = 0,
};

pub const OscctrlSyncbusy = bitpack struct(u32) {
    reserved0: u1,
    dfllenable: bool,
    dfllctrlb: bool,
    dflltune: bool,
    dflldiff: bool,
    dfllmul: bool,
    fracdiv0: bool,
    fracdiv1: bool,
    reserved1: u24,
};

pub const Oscctrl = extern struct {
    evctrl: OscctrlEvctrl,
    intenclr: OscctrlInt,
    intenset: OscctrlInt,
    intflag: OscctrlInt,
    status: OscctrlStatus,
    xoscctrla: OscctrlXoscctrla,
    xoscctrlb: OscctrlXoscctrlb,
    reserved0: [4]u32,
    dfllctrla: OscctrlDfllctrla,
    dfllctrlb: OscctrlDfllctrlb,
    dflltune: OscctrlDflltune,
    dflldiff: OscctrlDflldiff,
    dfllmul: OscctrlDfllmul,
    pll0ctrl: OscctrlPll0ctrl,
    pll0fbdiv: OscctrlPll0fbdiv,
    pll0refdiv: OscctrlPll0refdiv,
    pll0postdiva: OscctrlPll0postdiva,
    pll0postdivb: OscctrlPll0postdivb,
    reserved1: [6]u32,
    fracdiv0: OscctrlFracdiv0,
    reserved2: [2]u32,
    syncbusy: OscctrlSyncbusy,
};

pub fn setXosc32kForDfll48() void {
    oscctrl.dfllmul = OscctrlDfllmul{
        .mul = 1465,
        .fstep = 1,
        .cstep = 1,
    };
    while (oscctrl.dfllsync.dfllmul) {
        asm volatile ("nop");
    }
    oscctrl.dfllctrlb = OscctrlDfllctrlb{.mode = true};
    while (true) {
        const status = oscctrl.status;
        if (status.dfllrdy and status.dflllckc and status.dflllckf) {
            break;
        }
    }
}

pub const oscctrl: *volatile Oscctrl = @ptrFromInt(OSCCTRL_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x7C, @sizeOf(Oscctrl));
}

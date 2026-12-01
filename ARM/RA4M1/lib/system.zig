const SYSTEM_BASE = 0x4001E000;

pub const SystemSbycr = bitpack struct(u16) {
    reserved: u14 = 0,
    reserved2: u1 = 1,
    ssby: bool = false,
};

pub const SystemMstpcra = bitpack struct(u32) {
    sram0: bool = false,
    reserved: u5 = 0x1F,
    eccsram: bool = false,
    reserved2: u15 = 0x7FFF,
    dmac_dtc: bool = false,
    reserved3: u9 = 0x1FF
};

pub const SystemSckDiv = enum(u3) {
    div1 = 0,
    div2 = 1,
    div4 = 2,
    div8 = 3,
    div16 = 4,
    div32 = 5,
    div64 = 6
};

pub const SystemSckDivcr = bitpack struct(u32) {
    pckd: SystemSckDiv = .div16,
    reserved: u1 = 0,
    pckc: SystemSckDiv = .div16,
    reserved2: u1 = 0,
    pckb: SystemSckDiv = .div16,
    reserved3: u1 = 0,
    pcka: SystemSckDiv = .div16,
    reserved4: u9 = 0,
    ick: SystemSckDiv = .div16,
    reserved5: u1 = 0,
    fck: SystemSckDiv = .div16,
    reserved6: u1 = 0
};

pub const SystemSckscr = enum(u8) {
    hoco = 0,
    moco = 1,
    loco = 2,
    mosc = 3,
    sosc = 4,
    pll = 5
};

pub const SystemPllcr = bitpack struct(u8) {
    pllstp: bool = true,
    reserved: u7 = 0,
};

pub const SystemPllDiv = enum(u2) {
    reserved = 0,
    div2 = 1,
    div4 = 2
};

pub const SystemPllCcr2 = bitpack struct(u8) {
    pllmul: u5 = 7,
    reserved: u1 = 0,
    plldiv: SystemPllDiv = .reserved
};

pub const SystemMemwait = bitpack struct(u8) {
    memwait: bool = false,
    reserved: u7 = 0,
};

pub const SystemClockStop = bitpack struct(u8) {
    stop: bool = true,
    reserved: u7 = 0
};

pub const SystemOscsf = bitpack struct(u8) {
    hocosf: bool,
    reserved: u2,
    moscsf: bool,
    reserved2: u1,
    pllsf: bool,
    reserved3: u2,
};

pub const SystemCkosel = enum(u3) {
    hoco = 0,
    moco = 1,
    loco = 2,
    mosc = 3,
    sosc = 4,
};

pub const SystemCkodiv = enum(u3) {
    div1 = 0,
    div2 = 1,
    div4 = 2,
    div8 = 3,
    div16 = 4,
    div32 = 5,
    div64 = 6,
    div128 = 7
};

pub const SystemCkocr = bitpack struct(u8) {
    ckosel: SystemCkosel = .hoco,
    reserved: u1 = 0,
    ckodiv: SystemCkodiv = .div1,
    ckoen: bool = false,
};

pub const SystemTrck = enum(u4) {
    div1 = 0,
    div2 = 1,
    div4 = 2,
};

pub const SystemTrckcr = bitpack struct(u8) {
    trck: SystemTrck = .div2,
    reserved: u3 = 0,
    trcken: bool = false,
};

pub const SystemOstdcr = bitpack struct(u8) {
    ostdie: bool = false,
    reserved: u6 = 0,
    ostde: bool = false,
};

pub const SystemOstdsr = bitpack struct(u8) {
    ostdf: bool = false,
    reserved: u7 = 0,
};

pub const SystemLcdscksel = enum(u3) {
    loco = 0,
    socs = 1,
    mosc = 2,
    hoco = 4
};

pub const SystemSlcdsckcr = bitpack struct(u8) {
    lcdscksel: SystemLcdscksel = .loco,
    reserved: u4 = 0,
    lcdscken: bool = false,
};

pub const SystemSnzcr = bitpack struct(u8) {
    rxdreqen: bool = false,
    snzdtcen: bool = false,
    reserved: u5 = 0,
    snze: bool = false,
};

pub const SystemSnzedcr = bitpack struct(u8) {
    agtunfed: bool = false,
    dtczred: bool = false,
    dtcnzred: bool = false,
    ad0mated: bool = false,
    ad0umted: bool = false,
    reserved: u2 = 0,
    sci0umted: bool = false,
};

pub const SystemSnzreqcr = bitpack struct(u32) {
    snzreqen0: bool = false,
    snzreqen1: bool = false,
    snzreqen2: bool = false,
    snzreqen3: bool = false,
    snzreqen4: bool = false,
    snzreqen5: bool = false,
    snzreqen6: bool = false,
    snzreqen7: bool = false,
    snzreqen8: bool = false,
    snzreqen9: bool = false,
    snzreqen10: bool = false,
    snzreqen11: bool = false,
    snzreqen12: bool = false,
    reserved: u1 = 0,
    snzreqen14: bool = false,
    snzreqen15: bool = false,
    reserved2: u1 = 0,
    snzreqen17: bool = false,
    reserved3: u5 = 0,
    snzreqen23: bool = false,
    snzreqen24: bool = false,
    snzreqen25: bool = false,
    reserved4: u2 = 0,
    snzreqen28: bool = false,
    snzreqen29: bool = false,
    snzreqen30: bool = false,
    reserved5: u1 = 0,
};

pub const SystemFlstop = bitpack struct(u8) {
    flstop: bool = false,
    reserved: u3 = 0,
    flstpf: bool = false,
    reserved2: u3 = 0,
};

pub const SystemOpcm = enum(u2) {
    high_speed = 0,
    mod_speed = 1,
    low_voltage = 2,
    low_speed = 3,
};

pub const SystemOpccr = bitpack struct(u8) {
    opcm: SystemOpcm = .high_speed,
    reserved: u2 = 0,
    opcmtsf: bool = false,
    reserved2: u3 = 0,
};

pub const SystemMsts = enum(u4) {
    _2cycles = 0,
    _1024cycles = 1,
    _2048cycles = 2,
    _4096cycles = 3,
    _8192cycles = 4,
    _16384cycles = 5,
    _32768cycles = 6,
    _65536cycles = 7,
    _131072cycles = 8,
    _262144cycles = 9,
};

pub const SystemMoscwtcr = bitpack struct(u8) {
    msts: SystemMsts = ._16384cycles,
    reserved: u4 = 0,
};

pub const SystemHsts = enum(u3) {
    _245cycles = 5,
    _541cycles = 6,
};

pub const SystemHocowtcr = bitpack struct(u8) {
    hsts: SystemHsts = ._245cycles,
    reserved: u5 = 0,
};

pub const SystemSopccr = bitpack struct(u8) {
    sopcm: bool = false,
    reserved: u3 = 0,
    sopcmtsf: bool = false,
    reserved2: u3 = 0,
};

pub const SystemRstsr1 = bitpack struct(u16) {
    iwdtrf: bool = false,
    wdtrf: bool = false,
    swrf: bool = false,
    reserved: u5 = 0,
    rperf: bool = false,
    reerf: bool = false,
    bussrf: bool = false,
    busmrf: bool = false,
    sperf: bool = false,
    reserved2: u3 = 0,
};

pub const SystemBkracr = bitpack struct(u8) {
    bkracs: u3 = 6,
    reserved: u5 = 0,
};

pub const SystemUsbckcr = bitpack struct(u8) {
    usbclksel: bool = false,
    reserved: u7 = 0,
};

pub const SystemIdtsel = enum(u2) {
    rise = 0,
    fall = 1,
    both = 2,
};

pub const SystemLvdCr1 = bitpack struct(u8) {
    idtsel: SystemIdtsel = .rise,
    irqsel: bool = false,
    reserved: u5 = 0,
};

pub const SystemLvdSr = bitpack struct(u8) {
    det: bool = false,
    mon: bool = true,
    reserved: u6 = 0,
};

pub const SystemPrcr = bitpack struct(u16) {
    prc0: bool = false,
    prc1: bool = false,
    reserved: bool = false,
    prc3: bool = false,
    reserved2: u4 = 0,
    prkey: u8 = 0xA5,
};

pub const SystemSyocdcr = bitpack struct(u8) {
    reserved: u7 = 0,
    dbgen: bool = false,
};

pub const SystemRstsr0 = bitpack struct(u8) {
    porf: bool = false,
    lvd0rf: bool = false,
    lvd1rf: bool = false,
    lvd2rf: bool = false,
    reserved: u4 = 0,
};

pub const SystemRstsr2 = bitpack struct(u8) {
    cwsf: bool = false,
    reserved: u7 = 0,
};

pub const SystemMomcr = bitpack struct(u8) {
    reserved: u3 = 0,
    modrv1: bool = false,
    reserved2: u2 = 0,
    mosel: bool = false,
    reserved3: u1 = 0,
};

pub const SystemLvcmpcr = bitpack struct(u8) {
    reserved: u5 = 0,
    lvd1e: bool = false,
    lvd2e: bool = false,
    reserved2: u1 = 0,
};

pub const SystemLvd1lvl = enum(u5) {
    _4p29v = 0,
    _4p14v = 1,
    _4p02v = 2,
    _3p84v = 3,
    _3p10v = 4,
    _3p00v = 5,
    _2p90v = 6,
    _2p79v = 7,
    _2p68v = 8,
    _2p58v = 9,
    _2p48v = 10,
    _2p20v = 11,
    _1p96v = 12,
    _1p86v = 13,
    _1p75v = 14,
    _1p65v = 15,
};

pub const SystemLvd2lvl = enum(u3) {
    _4p29v = 0,
    _4p14v = 1,
    _4p02v = 2,
    _3p84v = 3,
};

pub const SystemLvdlvlr = bitpack struct(u8) {
    lvd1lvl: SystemLvd1lvl = ._2p79v,
    lvd2lvl: SystemLvd2lvl = ._4p29v,
};

pub const SystemLvdCr0 = bitpack struct(u8) {
    rie: bool = false,
    reserved: u1 = 0,
    cmpe: bool = false,
    reserved2: u3 = 0,
    ri: bool = false,
    rn: bool = true,
};

pub const SystemVbtcr1 = bitpack struct(u8) {
    bpwswstp: bool = false,
    reserved: u7 = 0,
};

pub const SystemSosccr = bitpack struct(u8) {
    sostp: bool = true,
    reserved: u7 = 0,
};

pub const SystemSodrv = enum(u2) {
    normal_mode = 0,
    low_power_mode1 = 1,
    low_power_mode2 = 2,
    low_power_mode3 = 3,
};

pub const SystemSomcr = bitpack struct(u8) {
    sodrv: SystemSodrv = .normal_mode,
    reserved: u6 = 0,
};

pub const SystemLococr = bitpack struct(u8) {
    lcstp: bool = false,
    reserved: u7 = 0,
};

pub const SystemVbtlvdlvl = enum(u2) {
    reserved = 0,
    _2p3v = 2,
    _2p1v = 3,
};

pub const SystemVbtcr2 = bitpack struct(u8) {
    reserved: u4 = 0,
    vbtlvden: bool = false,
    reserved2: u1 = 0,
    vbtlvdlvl: SystemVbtlvdlvl = .reserved,
};

pub const SystemVbtsr = bitpack struct(u8) {
    vbtrdf: bool = true,
    vbtbldf: bool = false,
    reserved: u2 = 0,
    vbtrvld: bool = false,
    reserved2: u3 = 0,
};

pub const SystemVbtcmpcr = bitpack struct(u8) {
    vbtcmpe: bool = false,
    reserved: u7 = 0,
};

pub const SystemVbtlvdicr = bitpack struct(u8) {
    vbtlvdie: bool = false,
    vbtlvdisel: bool = false,
    reserved: u6 = 0,
};

pub const SystemVbtwctlr = bitpack struct(u8) {
    vwen: bool = false,
    reserved: u7 = 0,
};

pub const SystemVbtwch0otsr = bitpack struct(u8) {
    reserved: u1 = 0,
    ch0vch1te: bool = false,
    ch0vch2te: bool = false,
    ch0vrtcte: bool = false,
    ch0vrtcate: bool = false,
    reserved2: u3 = 0,
};

pub const SystemVbtwch1otsr = bitpack struct(u8) {
    ch1vch0te: bool = false,
    reserved: u1 = 0,
    ch1vch2te: bool = false,
    ch1vrtcte: bool = false,
    ch1vrtcate: bool = false,
    reserved2: u3 = 0,
};

pub const SystemVbtwch2otsr = bitpack struct(u8) {
    ch2vch0te: bool = false,
    ch2vch1te: bool = false,
    reserved: u1 = 0,
    ch2vrtcte: bool = false,
    ch2vrtcate: bool = false,
    reserved2: u3 = 0,
};

pub const SystemVbtictlr = bitpack struct(u8) {
    vch0inen: bool = false,
    vch1inen: bool = false,
    vch2inen: bool = false,
    reserved: u5 = 0,
};

pub const SystemVbtoctlr = bitpack struct(u8) {
    vch0oen: bool = false,
    vch1oen: bool = false,
    vch2oen: bool = false,
    vout0lsel: bool = false,
    vout1lsel: bool = false,
    vout2lsel: bool = false,
    reserved: u2 = 0,
};

pub const SystemVbtwter = bitpack struct(u8) {
    vch0e: bool = false,
    vch1e: bool = false,
    vch2e: bool = false,
    vrtcie: bool = false,
    vrtcae: bool = false,
    reserved: u3 = 0,
};

pub const SystemVbtwegr = bitpack struct(u8) {
    vch0eg: bool = false,
    vch1eg: bool = false,
    vch2eg: bool = false,
    reserved: u5 = 0,
};

pub const SystemVbtwfr = bitpack struct(u8) {
    vch0f: bool = false,
    vch1f: bool = false,
    vch2f: bool = false,
    vrtcif: bool = false,
    vrtcaf: bool = false,
    reserved: u3 = 0,
};

pub const System = extern struct {
    reserved0: [3]u32,
    sbycr: SystemSbycr,
    reserved1: [7]u16,
    mstpcra: SystemMstpcra,
    sckdivcr: SystemSckDivcr,
    reserved2: u16,
    sckscr: SystemSckscr,
    reserved3: [3]u8,
    pllcr: SystemPllcr,
    pllccr2: SystemPllCcr2,
    reserved4: [5]u8,
    memwait: SystemMemwait,
    mosccr: SystemClockStop,
    reserved5: [3]u8,
    hococr: SystemClockStop,
    reserved6: [1]u8,
    mococr: SystemClockStop,
    reserved7: [3]u8,
    oscsf: SystemOscsf,
    reserved8: u8,
    ckocr: SystemCkocr,
    trckcr: SystemTrckcr,
    ostdcr: SystemOstdcr,
    ostdsr: SystemOstdsr,
    reserved9: [14]u8,
    slcdsckcr: SystemSlcdsckcr,
    reserved10: [16]u8,
    mocoutcr: u8,
    hocoutcr: u8,
    reserved11: [47]u8,
    snzcr: SystemSnzcr,
    reserved12: [1]u8,
    snzedcr: SystemSnzedcr,
    reserved13: [3]u8,
    snzreqcr: SystemSnzreqcr,
    reserved14: [2]u8,
    flstop: SystemFlstop,
    reserved15: [1]u8,
    opccr: SystemOpccr,
    reserved16: [1]u8,
    moscwtcr: SystemMoscwtcr,
    reserved17: [2]u8,
    hocowtcr: SystemHocowtcr,
    reserved18: [4]u8,
    sopccr: SystemSopccr,
    reserved19: [21]u8,
    rstsr1: SystemRstsr1,
    reserved20: [4]u8,
    bkracr: SystemBkracr,
    reserved21: [9]u8,
    usbckcr: SystemUsbckcr,
    reserved22: [15]u8,
    lvd1cr1: SystemLvdCr1,
    lvd1sr: SystemLvdSr,
    lvd2cr1: SystemLvdCr1,
    lvd2sr: SystemLvdSr,
    reserved23: [794]u8,
    prcr: SystemPrcr,
    reserved24: [14]u8,
    syocdcr: SystemSyocdcr,
    reserved25: u8,
    rstsr0: SystemRstsr0,
    rstsr2: SystemRstsr2,
    reserved26: u8,
    momcr: SystemMomcr,
    reserved27: [3]u8,
    lvcmpcr: SystemLvcmpcr,
    lvdlvlr: SystemLvdlvlr,
    reserved28: u8,
    lvd1cr0: SystemLvdCr0,
    lvd2cr0: SystemLvdCr0,
    reserved29: [3]u8,
    vbtcr1: SystemVbtcr1,
    reserved30: [96]u8,
    sosccr: SystemSosccr,
    somcr: SystemSomcr,
    reserved31: [14]u8,
    lococr: SystemLococr,
    reserved32: [1]u8,
    locoutcr: u8,
    reserved33: [29]u8,
    vbtcr2: SystemVbtcr2,
    vbtsr: SystemVbtsr,
    vbtcmpcr: SystemVbtcmpcr,
    reserved34: u8,
    vbtlvdicr: SystemVbtlvdicr,
    reserved35: u8,
    vbtwctlr: SystemVbtwctlr,
    reserved36: u8,
    vbtwch0otsr: SystemVbtwch0otsr,
    vbtwch1otsr: SystemVbtwch1otsr,
    vbtwch2otsr: SystemVbtwch2otsr,
    vbtictlr: SystemVbtictlr,
    vbtoctlr: SystemVbtoctlr,
    vbtwter: SystemVbtwter,
    vbtwegr: SystemVbtwegr,
    vbtwfr: SystemVbtwfr,
    reserved37: [64]u8,
    vbtbkr: [512]u8,
};

pub const system: *volatile System = @ptrFromInt(SYSTEM_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x700, @sizeOf(System));
}

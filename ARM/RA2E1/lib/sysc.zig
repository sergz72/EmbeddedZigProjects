const SYSC_BASE = 0x4001E000;

pub const SyscSbycr = bitpack struct(u16) {
    reserved0: u15 = 0,
    ssby: bool = false,
};

pub const SyscMstpcra = bitpack struct(u32) {
    reserved0: u22 = 1022,
    dtc: bool = false,
    reserved1: u9 = 511,
};

pub const SyscSckDiv = enum(u3) {
    div1 = 0,
    div2 = 1,
    div4 = 2,
    div8 = 3,
    div16 = 4,
    div32 = 5,
    div64 = 6
};

pub const SyscSckdivcr = bitpack struct(u32) {
    pckd: SyscSckDiv = .div16,
    reserved0: u5 = 0,
    pckb: SyscSckDiv = .div16,
    reserved1: u13 = 0,
    ick: SyscSckDiv = .div16,
    reserved2: u5 = 0,
};

pub const SyscSckscr = enum(u8) {
    hoco = 0,
    moco = 1,
    loco = 2,
    mosc = 3,
    sosc = 4,
};

pub const SyscMemwait = bitpack struct(u8) {
    memwait: bool = false,
    reserved0: u7 = 0,
};

pub const SyscClockStop = bitpack struct(u8) {
    stop: bool = true,
    reserved: u7 = 0
};

pub const SyscOscsf = bitpack struct(u8) {
    hocosf: bool,
    reserved0: u2,
    moscsf: bool,
    reserved1: u4,
};

pub const SyscCkosel = enum(u3) {
    hoco = 0,
    moco = 1,
    loco = 2,
    mosc = 3,
    sosc = 4,
};

pub const SyscCkodiv = enum(u3) {
    div1 = 0,
    div2 = 1,
    div4 = 2,
    div8 = 3,
    div16 = 4,
    div32 = 5,
    div64 = 6,
    div128 = 7
};

pub const SyscCkocr = bitpack struct(u8) {
    ckosel: SyscCkosel = .hoco,
    reserved: u1 = 0,
    ckodiv: SyscCkodiv = .div1,
    ckoen: bool = false,
};

pub const SyscOstdcr = bitpack struct(u8) {
    ostdie: bool = false,
    reserved0: u6 = 0,
    ostde: bool = false,
};

pub const SyscOstdsr = bitpack struct(u8) {
    ostdf: bool = false,
    reserved0: u7 = 0,
};

pub const SyscLpopt = bitpack struct(u8) {
    mpudis: bool = false,
    dclkdis: u2 = 0,
    bpfclkdis: bool = false,
    reserved0: u3 = 0,
    lpopten: bool = false,
};

pub const SyscSnzcr = bitpack struct(u8) {
    rxdreqen: bool = false,
    snzdtcen: bool = false,
    reserved0: u5 = 0,
    snze: bool = false,
};

pub const SyscSnzedcr0 = bitpack struct(u8) {
    agtunfed: bool = false,
    dtczred: bool = false,
    dtcnzred: bool = false,
    ad0mated: bool = false,
    ad0umted: bool = false,
    reserved0: u2 = 0,
    sci0umted: bool = false,
};

pub const SyscSnzreqcr0 = bitpack struct(u32) {
    snzreqen0: bool = false,
    snzreqen1: bool = false,
    snzreqen2: bool = false,
    snzreqen3: bool = false,
    snzreqen4: bool = false,
    snzreqen5: bool = false,
    snzreqen6: bool = false,
    snzreqen7: bool = false,
    reserved0: u9 = 0,
    snzreqen17: bool = false,
    reserved1: u5 = 0,
    snzreqen23: bool = false,
    snzreqen24: bool = false,
    snzreqen25: bool = false,
    reserved2: u2 = 0,
    snzreqen28: bool = false,
    snzreqen29: bool = false,
    snzreqen30: bool = false,
    reserved3: u1 = 0,
};

pub const SyscPsmc = enum(u2) {
    all_sram = 0,
    _8kb_sram = 1,
};

pub const SyscPsmcr = bitpack struct(u8) {
    psmc: SyscPsmc = .all_sram,
    reserved0: u6 = 0,
};

pub const SyscOpcm = enum(u2) {
    high_seed = 0,
    mid_speed = 1,
    low_speed = 3,
};

pub const SyscOpccr = bitpack struct(u8) {
    opcm: SyscOpcm = .mid_speed,
    reserved0: u2 = 0,
    opcmtsf: bool = false,
    reserved1: u3 = 0,
};

pub const SyscMsts = enum(u4) {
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

pub const SyscMoscwtcr = bitpack struct(u8) {
    msts: SyscMsts = ._16384cycles,
    reserved: u4 = 0,
};

pub const SyscHocowtcr = bitpack struct(u8) {
    hsts: u3 = 5,
    reserved0: u5 = 0,
};

pub const SyscSopccr = bitpack struct(u8) {
    sopcm: bool = false,
    reserved0: u3 = 0,
    sopcmtsf: bool = false,
    reserved1: u3 = 0,
};

pub const SyscRstsr1 = bitpack struct(u16) {
    iwdtrf: bool = false,
    wdtrf: bool = false,
    swrf: bool = false,
    reserved0: u5 = 0,
    rperf: bool = false,
    reserved1: u1 = 0,
    bussrf: bool = false,
    busmrf: bool = false,
    sperf: bool = false,
    reserved2: u3 = 0,
};

pub const SyscIdtsel = enum(u2) {
    rise = 0,
    fall = 1,
    both = 2,
};

pub const SyscLvdcr1 = bitpack struct(u8) {
    idtsel: SyscIdtsel = .fall,
    irqsel: bool = false,
    reserved0: u5 = 0,
};

pub const SyscLvdsr = bitpack struct(u8) {
    det: bool = false,
    mon: bool = true,
    reserved0: u6 = 0,
};

pub const SyscPrcr = bitpack struct(u16) {
    prc0: bool = false,
    prc1: bool = false,
    reserved0: u1 = 0,
    prc3: bool = false,
    reserved1: u4 = 0,
    prkey: u8 = 0,
};

pub const SyscSyocdcr = bitpack struct(u8) {
    reserved0: u7 = 0,
    dbgen: bool = false,
};

pub const SyscRstsr0 = bitpack struct(u8) {
    porf: bool = false,
    lvd0rf: bool = false,
    lvd1rf: bool = false,
    lvd2rf: bool = false,
    reserved0: u4 = 0,
};

pub const SyscRstsr2 = bitpack struct(u8) {
    cwsf: bool = false,
    reserved0: u7 = 0,
};

pub const SyscMomcr = bitpack struct(u8) {
    reserved0: u3 = 0,
    modrv1: bool = false,
    reserved1: u2 = 0,
    mosel: bool = false,
    reserved2: u1 = 0,
};

pub const SyscLvcmpcr = bitpack struct(u8) {
    reserved0: u5 = 0,
    lvd1e: bool = false,
    lvd2e: bool = false,
    reserved1: u1 = 0,
};

pub const SyscLvdlvlr = bitpack struct(u8) {
    lvd1lvl: u5 = 7,
    lvd2lvl: u3 = 0,
};

pub const SyscLvdcr0 = bitpack struct(u8) {
    rie: bool = false,
    reserved0: u1 = 0,
    cmpe: bool = false,
    reserved1: u3,
    ri: bool = false,
    rn: bool = true,
};

pub const SyscSodrv = enum(u2) {
    normal_mode = 0,
    low_power_mode1 = 1,
    low_power_mode2 = 2,
    low_power_mode3 = 3,
};

pub const SyscSomcr = bitpack struct(u8) {
    sodrv: SyscSodrv = .normal_mode,
    reserved: u6 = 0,
};

pub const SyscSoscmrg = enum(u2) {
    normal_current = 0,
    lower_margin_check = 1,
    upper_margin_check = 2,
};

pub const SyscSomrg = bitpack struct(u8) {
    soscmrg: SyscSoscmrg = .normal_current,
    reserved0: u6 = 0,
};

pub const SyscLococr = bitpack struct(u8) {
    lcstp: bool = false,
    reserved0: u7 = 0,
};

pub const Sysc = extern struct {
    reserved0: [12]u8,
    sbycr: SyscSbycr,
    reserved1: [14]u8,
    mstpcra: SyscMstpcra,
    sckdivcr: SyscSckdivcr,
    reserved2: [2]u8,
    sckscr: SyscSckscr,
    reserved3: [10]u8,
    memwait: SyscMemwait,
    mosccr: SyscClockStop,
    reserved4: [3]u8,
    hococr: SyscClockStop,
    reserved5: u8,
    mococr: SyscClockStop,
    reserved6: [3]u8,
    oscsf: SyscOscsf,
    reserved7: u8,
    ckocr: SyscCkocr,
    reserved8: u8,
    ostdcr: SyscOstdcr,
    ostdsr: SyscOstdsr,
    reserved9: [10]u8,
    lpopt: SyscLpopt,
    reserved10: [20]u8,
    mocoutcr: u8,
    hocoutcr: u8,
    reserved11: [47]u8,
    snzcr: SyscSnzcr,
    reserved12: u8,
    snzedcr0: SyscSnzedcr0,
    reserved13: [3]u8,
    snzreqcr0: SyscSnzreqcr0,
    reserved14: [3]u8,
    psmcr: SyscPsmcr,
    opccr: SyscOpccr,
    reserved15: u8,
    moscwtcr: SyscMoscwtcr,
    reserved16: [2]u8,
    hocowtcr: SyscHocowtcr,
    reserved17: [4]u8,
    sopccr: SyscSopccr,
    reserved18: [21]u8,
    rstsr1: SyscRstsr1,
    reserved19: [30]u8,
    lvd1cr1: SyscLvdcr1,
    lvd1sr: SyscLvdsr,
    lvd2cr1: SyscLvdcr1,
    lvd2sr: SyscLvdsr,
    reserved20: [794]u8,
    prcr: SyscPrcr,
    reserved21: [14]u8,
    syocdcr: SyscSyocdcr,
    reserved22: u8,
    rstsr0: SyscRstsr0,
    rstsr2: SyscRstsr2,
    reserved23: u8,
    momcr: SyscMomcr,
    reserved24: [3]u8,
    lvcmpcr: SyscLvcmpcr,
    lvdlvlr: SyscLvdlvlr,
    reserved25: u8,
    lvd1cr0: SyscLvdcr0,
    lvd2cr0: SyscLvdcr0,
    reserved26: [100]u8,
    sosccr: SyscClockStop,
    somcr: SyscSomcr,
    somrg: SyscSomrg,
    reserved27: [13]u8,
    lococr: SyscLococr,
    reserved28: u8,
    locoutcr: u8,
    reserved29: u8,
};

pub const sysc: *volatile Sysc = @ptrFromInt(SYSC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x494, @sizeOf(Sysc));
}

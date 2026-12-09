const IIC0_BASE = 0x40053000;

pub const IicIccr1 = bitpack struct(u8) {
    sdai: bool = true,
    scli: bool = true,
    sdao: bool = true,
    sclo: bool = true,
    sowp: bool = true,
    clo: bool = false,
    iicrst: bool = false,
    ice: bool = false,
};

pub const IicIccr2 = bitpack struct(u8) {
    reserved: u1 = 0,
    st: bool = false,
    rs: bool = false,
    sp: bool = false,
    reserved2: u1 = 0,
    trs: bool = false,
    mst: bool = false,
    bbsy: bool = false,
};

pub const IicBc = enum(u3) {
    _9bits = 0,
    _2bits = 1,
    _3bits = 2,
    _4bits = 3,
    _5bits = 4,
    _6bits = 5,
    _7bits = 6,
    _8bits = 7,
};

pub const IicCks = enum(u3) {
    div1 = 0,
    div2 = 1,
    div4 = 2,
    div8 = 3,
    div16 = 4,
    div32 = 5,
    div64 = 6,
    div128 = 7,
};

pub const IicIcmr1 = bitpack struct(u8) {
    bc: IicBc = ._9bits,
    bcwp: bool = true,
    cks: IicCks = .div1,
    mtwp: bool = false,
};

pub const IicIcmr2 = bitpack struct(u8) {
    tmos: bool = false,
    tmol: bool = true,
    tmoh: bool = true,
    reserved: bool = false,
    sddl: u3 = 0,
    dlcs: bool = false,
};

pub const IicIcmr3 = bitpack struct(u8) {
    nf: u2 = 0,
    ackbr: bool = false,
    ackbt: bool = false,
    ackwp: bool = false,
    rdrfs: bool = false,
    wait: bool = false,
    smbs: bool = false,
};

pub const IicIcfer = bitpack struct(u8) {
    tmoe: bool = false,
    male: bool = true,
    nale: bool = false,
    sale: bool = false,
    nacke: bool = true,
    nfe: bool = true,
    scle: bool = true,
    reserved: bool = false,
};

pub const IicIcser = bitpack struct(u8) {
    sar0e: bool = true,
    sar1e: bool = false,
    sar2e: bool = false,
    gcae: bool = true,
    reserved: u1 = 0,
    dide: bool = false,
    reserved2: u1 = 0,
    hoae: bool = false,
};

pub const IicIcier = bitpack struct(u8) {
    tmoie: bool = false,
    alie: bool = false,
    stie: bool = false,
    spie: bool = false,
    nakie: bool = false,
    rie: bool = false,
    teie: bool = false,
    tie: bool = false,
};

pub const IicIcsr1 = bitpack struct(u8) {
    aas0: bool = false,
    aas1: bool = false,
    aas2: bool = false,
    gca: bool = false,
    reserved: u1 = 0,
    did: bool = false,
    reserved2: u1 = 0,
    hoa: bool = false,
};

pub const IicIcsr2 = bitpack struct(u8) {
    tmof: bool = false,
    al: bool = false,
    start: bool = false,
    stop: bool = false,
    nackf: bool = false,
    rdrf: bool = false,
    tend: bool = false,
    tdre: bool = false,
};

pub const IicSaru = bitpack struct(u8) {
    fs: bool = false,
    sva8: bool = false,
    sva9: bool = false,
    reserved: u5 = 0,
};

pub const IicIcwur = bitpack struct(u8) {
    wuafa: bool = false,
    reserved: u3 = 0,
    wuack: bool = true,
    wuf: bool = false,
    wuie: bool = false,
    wue: bool = false,
};

pub const IicIcwur2 = bitpack struct(u8) {
    wusen: bool = true,
    wuasyf: bool = false,
    wusyf: bool = true,
    reserved: u5 = 31,
};

pub const IicSar = extern struct {
    sarl: u8,
    saru: IicSaru,
};

pub const Iic = extern struct {
    iccr1: IicIccr1,
    iccr2: IicIccr2,
    icmr1: IicIcmr1,
    icmr2: IicIcmr2,
    icmr3: IicIcmr3,
    icfer: IicIcfer,
    icser: IicIcser,
    icier: IicIcier,
    icsr1: IicIcsr1,
    icsr2: IicIcsr2,
    sar: [3]IicSar,
    icbrl: u8,
    icbrh: u8,
    icdrt: u8,
    icdrr: u8,
    reserved1: [2]u8,
    icwur: IicIcwur,
    icwur2: IicIcwur2,
    reserved2: [0x100 - 0x18]u8
};

pub const iic: *volatile [1]Iic = @ptrFromInt(IIC0_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x100, @sizeOf(Iic));
}

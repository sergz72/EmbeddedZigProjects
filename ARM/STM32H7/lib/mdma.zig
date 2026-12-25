const MDMA_BASE = 0x52000000;

pub const MdmaIsr = bitpack struct(u32) {
    teif: bool,
    ctcif: bool,
    brtif: bool,
    btif: bool,
    tcif: bool,
    reserved0: u11,
    crqa: bool,
    reserved1: u15,
};

pub const MdmaIfcr = bitpack struct(u32) {
    cteif: bool = false,
    cctcif: bool = false,
    cbrtif: bool = false,
    cbtif: bool = false,
    cltcif: bool = false,
    reserved0: u27 = 0,
};

pub const MdmaEsr = bitpack struct(u32) {
    tea: u7,
    ted: bool,
    teld: bool,
    temd: bool,
    ase: bool,
    bse: bool,
    reserved0: u20,
};

pub const MdmaPrio = enum(u2) {
    low = 0,
    mid = 1,
    high = 2,
    very_high = 3
};

pub const MdmaCr = bitpack struct(u32) {
    en: bool = false,
    teie: bool = false,
    ctcie: bool = false,
    brtie: bool = false,
    btie: bool = false,
    tcie: bool = false,
    pl: MdmaPrio = .low,
    reserved0: u4 = 0,
    bex: bool = false,
    hex: bool = false,
    wex: bool = false,
    reserved1: u1 = 0,
    swrq: bool = false,
    reserved2: u15 = 0,
};

pub const MdmaTrgm = enum(u2) {
    buffer = 0,
    block = 1,
    repeated_block = 2,
    channel = 3,
};

pub const MdmaPam = enum(u2) {
    right_aligned_padded_with0 = 0,
    right_alligned_sign_extended = 1,
    left_aligned_padded_with0 = 2,
};

pub const MdmaSize = enum(u2) {
    byte = 0,
    half_word = 1,
    word = 2,
    double_word = 3,
};

pub const MdmaInc = enum(u2) {
    fixed = 0,
    increment = 1,
    decrement = 2,
};

pub const MdmaBurst = enum(u3) {
    single = 0,
    _2 = 1,
    _4 = 2,
    _8 = 3,
    _16 = 4,
    _32 = 5,
    _64 = 6,
    _128 = 7,
};

pub const MdmaTcr = bitpack struct(u32) {
    sinc: MdmaInc = .fixed,
    dinc: MdmaInc = .fixed,
    ssize: MdmaSize = .byte,
    dsize: MdmaSize = .byte,
    sincos: MdmaSize = .byte,
    dincos: MdmaSize = .byte,
    sburst: MdmaBurst = .single,
    dburst: MdmaBurst = .single,
    tlen: u7 = 0,
    pke: bool = false,
    pam: MdmaPam = .right_aligned_padded_with0,
    trgm: MdmaTrgm = .buffer,
    swrm: bool = false,
    bwm: bool = false,
};

pub const MdmaBndtr = bitpack struct(u32) {
    bndt: u17 = 0,
    reserved0: u1 = 0,
    brsum: bool = false,
    brdum: bool = false,
    brc: u12 = 0,
};

pub const MdmaBrur = bitpack struct(u32) {
    suv: u16 = 0,
    duv: u16 = 0,
};

pub const MdmaTbr = bitpack struct(u32) {
    tsel: u6 = 0,
    reserved0: u10 = 0,
    sbus: bool = false,
    dbus: bool = false,
    reserved1: u14 = 0,
};

pub const MdmaChannel = extern struct {
    cisr: MdmaIsr,
    cifcr: MdmaIfcr,
    cesr: MdmaEsr,
    ccr: MdmaCr,
    ctcr: MdmaTcr,
    cbndtr: MdmaBndtr,
    csar: u32,
    cdar: u32,
    cbrur: MdmaBrur,
    clar: u32,
    ctbr: MdmaTbr,
    reserved1: u32,
    cmar: u32,
    cmdr: u32,
    reserved2: [2]u32,
};

pub const Mdma = extern struct {
    gisr0: u32,
    reserved0: [15]u32,
    ch: [16]MdmaChannel
};

pub const mdma: *volatile Mdma = @ptrFromInt(MDMA_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x440, @sizeOf(Mdma));
}

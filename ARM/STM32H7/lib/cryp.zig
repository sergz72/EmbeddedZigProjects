const CRYP_BASE = 0x48021000;

pub const CrypKeysize = enum(u2) {
    _128 = 0,
    _192 = 1,
    _256 = 2,
};

pub const CrypCphase = enum(u2) {
    init = 0,
    header = 1,
    payload = 2,
    final = 3
};

pub const CryptDatatype = enum(u2) {
    _32bit = 0,
    _16bit = 1,
    _8bit = 2,
    _1bit = 3
};

pub const CrypAlgomode = enum(u4) {
    tdes_ecb = 0,
    tdes_cbc = 1,
    des_ecb = 2,
    des_cbc = 3,
    aes_ecb = 4,
    aes_cbc = 5,
    aes_ctr = 6,
    aes_key_preparation = 7,
    aes_gcm = 8,
    aes_ccm = 9
};

pub const CrypCr = bitpack struct(u32) {
    reserved0: u2 = 0,
    algodir: bool = false,
    algomode: u3 = 0,
    datatype: CryptDatatype = ._32bit,
    keysize: CrypKeysize = ._128,
    reserved1: u4 = 0,
    fflush: bool = false,
    crypen: bool = false,
    gcm_ccmph: CrypCphase = .init,
    reserved2: u1 = 0,
    algomode3: u1 = 0,
    reserved3: u12 = 0,
};

pub const CrypSr = bitpack struct(u32) {
    ifem: bool,
    ifnf: bool,
    ofne: bool,
    offu: bool,
    busy: bool,
    reserved0: u27,
};

pub const CrypDmacr = bitpack struct(u32) {
    dien: bool = false,
    doen: bool = false,
    reserved0: u30 = 0,
};

pub const CrypImscr = bitpack struct(u32) {
    inim: bool = false,
    outim: bool = false,
    reserved0: u30 = 0,
};

pub const CrypRisr = bitpack struct(u32) {
    inris: bool,
    outris: bool,
    reserved0: u30,
};

pub const CrypMisr = bitpack struct(u32) {
    inmis: bool,
    outmis: bool,
    reserved0: u30,
};

pub const Cryp = extern struct {
    cr: CrypCr,
    sr: CrypSr,
    din: u32,
    dout: u32,
    dmacr: CrypDmacr,
    imscr: CrypImscr,
    risr: CrypRisr,
    misr: CrypMisr,
    kr: [8]u32,
    ivr: [4]u32,
    csgcmccmr: [8]u32,
    csgcmr: [8]u32,
};

pub const cryp: *volatile Cryp = @ptrFromInt(CRYP_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x90, @sizeOf(Cryp));
}

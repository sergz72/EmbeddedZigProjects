const DMA0_BASE = 0x44802000;
const DMA1_BASE = 0x44804000;

pub const ChCtrla = bitpack struct(u32) {
    enable: bool = false,
    reserved0: u7 = 0,
    llen: bool = false,
    reserved1: u7 = 0,
    swfrc: bool = false,
    reserved2: u7 = 0,
    runstdby: bool = false,
    reserved3: u7 = 0,
};

pub const ChAs = enum(u3) {
    byte_addr_incr = 0,
    half_word_addr_incr = 1,
    auto_addr_incr = 2,
    fixed_byte_addr_incr = 3,
    fixed_half_word_addr_incr = 4,
    fixed_word_addr_incr = 5,
};

pub const ChBytord = enum(u2) {
    bytord_none = 0,
    bytord_word_swizzle = 1,
    bytord_half_word_swizzle = 2,
    bytord_byte_swizzle = 3,
};

pub const ChCtrlb = bitpack struct(u32) {
    was: ChAs = .byte_addr_incr,
    reserved0: u1 = 0,
    ras: ChAs = .byte_addr_incr,
    reserved1: u1 = 0,
    pri: u2 = 0,
    reserved2: u3 = 0,
    wboen: bool = false,
    bytord: ChBytord = .bytord_none,
    trig: u8 = 0,
    pignen: bool = false,
    patlen: bool = false,
    paten: bool = false,
    reserved3: u2 = 0,
    casten: bool = false,
    reserved4: u1 = 0,
    crcen: bool = false,
};

pub const ChEvauxact = enum(u2) {
    abort_blk_xfer = 0,
    incr_chn_pri = 1,
    cond_trig = 2,
    abort_link_list = 3,
};

pub const ChEvomode = enum(u2) {
    strb_on_blck_xfer = 0,
    strb_on_cell_xfer = 1,
    strb_start_evt_trg_to_cell_xfer_read = 2,
    strb_start_evt_trg_to_cell_xfer_write = 3,
};

pub const ChEvctrl = bitpack struct(u32) {
    evauxact: ChEvauxact = .abort_blk_xfer,
    evomode: ChEvomode = .strb_on_blck_xfer,
    reserved0: u1 = 0,
    evauxie: bool = false,
    evstrie: bool = false,
    evoe: bool = false,
    reserved1: u24 = 0,
};

pub const ChInten = bitpack struct(u32) {
    sd: bool = false,
    ta: bool = false,
    cc: bool = false,
    bc: bool = false,
    bh: bool = false,
    ll: bool = false,
    reserved0: u26 = 0,
};

pub const ChIntf = bitpack struct(u32) {
    sd: bool = false,
    ta: bool = false,
    cc: bool = false,
    bc: bool = false,
    bh: bool = false,
    ll: bool = false,
    reserved0: u11 = 0,
    wre: bool = false,
    rde: bool = false,
    reserved1: u13 = 0,
};

pub const ChStrd = bitpack struct(u32) {
    strd: u16 = 0,
    reserved0: u16 = 0,
};

pub const ChXsiz = bitpack struct(u32) {
    csz: u10 = 0,
    reserved0: u6 = 0,
    blksz: u16 = 0,
};

pub const ChPdat = bitpack struct(u32) {
    pdat: u16 = 0,
    reserved0: u8 = 0,
    pign: u8 = 0,
};

pub const ChCrcmd = enum(u3) {
    crc_16 = 0,
    crc_16_ccitt = 1,
    _16_bit_crcpolya = 2,
    _16_bit_crcpolyb = 3,
    crc_32 = 4,
    _32_bit_crcpolya = 5,
    _32_bit_crcpolyb = 6,
    ip_hdr_checksum = 7,
};

pub const ChCtrlcrc = bitpack struct(u32) {
    crcmd: ChCrcmd = .crc_16,
    crcapp: bool = false,
    reserved0: u1 = 0,
    crcxor: bool = false,
    crcrout: bool = false,
    crcrin: bool = false,
    reserved1: u24 = 0,
};

pub const ChLlcfgstat = bitpack struct(u32) {
    ctrlb: bool,
    evctrl: bool,
    ssa: bool,
    dsa: bool,
    sstrd: bool,
    dstrd: bool,
    xsiz: bool,
    pdat: bool,
    ctrlcrc: bool,
    crcdat: bool,
    reserved0: u22,
};

pub const ChStatbc = bitpack struct(u32) {
    bbtc: u17,
    reserved0: u15,
};

pub const ChStatcc = bitpack struct(u32) {
    cbtc: u11,
    reserved0: u21,
};

pub const ChStat = bitpack struct(u32) {
    blkbusy: bool,
    cellbusy: bool,
    dread: bool,
    reserved0: u29,
};

pub const Channel = extern struct {
    ctrla: ChCtrla,
    ctrlb: ChCtrlb,
    evctrl: ChEvctrl,
    intenclr: ChInten,
    intenset: ChInten,
    intf: ChIntf,
    ssa: u32,
    dsa: u32,
    sstrd: ChStrd,
    dstrd: ChStrd,
    xsiz: ChXsiz,
    pdat: ChPdat,
    ctrlcrc: ChCtrlcrc,
    crcdat: u32,
    nxt: u32,
    llcfgstat: ChLlcfgstat,
    statbc: ChStatbc,
    statcc: ChStatcc,
    stat: ChStat,
    reserved: u32
};

pub const DmaCtrla = bitpack struct(u32) {
    reserved0: u1 = 0,
    enable: bool = false,
    reserved1: u30 = 0,
};

pub const DmaCtrlb = bitpack struct(u32) {
    qos1: u2 = 0,
    reserved0: u6 = 0,
    qos2: u2 = 0,
    reserved1: u6 = 0,
    qos3: u2 = 0,
    reserved2: u14 = 0,
};

pub const DmaDbgctrl = bitpack struct(u32) {
    dbgrun: bool = false,
    reserved0: u31 = 0,
};

pub const Dma = extern struct {
    ctrla: DmaCtrla,
    ctrlb: DmaCtrlb,
    dbgctrl: DmaDbgctrl,
    crcpolya: u32,
    crcpolyb: u32,
    reserved0: u32,
    intstat3: u32,
    intstat2: u32,
    intstat1: u32,
    reserved: [11]u32,
    channels: [12]Channel,
};

pub const dma0: *volatile Dma = @ptrFromInt(DMA0_BASE);
pub const dma1: *volatile Dma = @ptrFromInt(DMA1_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x410, @sizeOf(Dma));
}

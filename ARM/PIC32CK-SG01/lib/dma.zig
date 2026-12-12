const DMA0_BASE = 0x44802000;
const DMA1_BASE = 0x44804000;

pub const DmaChCtrla = bitpack struct(u32) {
    enable: bool = false,
    reserved0: u7 = 0,
    llen: bool = false,
    reserved1: u7 = 0,
    swfrc: bool = false,
    reserved2: u7 = 0,
    runstdby: bool = false,
    reserved3: u7 = 0,
};

pub const DmaChAs = enum(u3) {
    byte_addr_incr = 0,
    half_word_addr_incr = 1,
    auto_addr_incr = 2,
    fixed_byte_addr_incr = 3,
    fixed_half_word_addr_incr = 4,
    fixed_word_addr_incr = 5,
};

pub const DmaChBytord = enum(u2) {
    bytord_none = 0,
    bytord_word_swizzle = 1,
    bytord_half_word_swizzle = 2,
    bytord_byte_swizzle = 3,
};

pub const DmaTrig = enum(u8) {
    disable = 0,
    dsu_dcc0 = 2,
    dsu_dcc1 = 3,
    rtc_timestamp = 4,
    sercom0_rx = 5,
    sercom0_tx = 6,
    sercom1_rx = 7,
    sercom1_tx = 8,
    sercom2_rx = 9,
    sercom2_tx = 10,
    sercom3_rx = 11,
    sercom3_tx = 12,
    tcc0_ovf = 13,
    tcc0_mc0 = 14,
    tcc0_mc1 = 15,
    tcc0_mc2 = 16,
    tcc0_mc3 = 17,
    tcc0_mc4 = 18,
    tcc0_mc5 = 19,
    tcc1_ovf = 20,
    tcc1_mc0 = 21,
    tcc1_mc1 = 22,
    tcc1_mc2 = 23,
    tcc1_mc3 = 24,
    tcc1_mc4 = 25,
    tcc1_mc5 = 26,
    tcc2_ovf = 27,
    tcc2_mc0 = 28,
    tcc2_mc1 = 29,
    tcc2_mc2 = 30,
    tcc2_mc3 = 31,
    tcc2_mc4 = 32,
    tcc2_mc5 = 33,
    tcc3_ovf = 34,
    tcc3_mc0 = 35,
    tcc3_mc1 = 36,
    tcc3_mc2 = 37,
    tcc3_mc3 = 38,
    tcc3_mc4 = 39,
    tcc3_mc5 = 40,
    sercom4_rx = 41,
    sercom4_tx = 42,
    sercom5_rx = 43,
    sercom5_tx = 44,
    sercom6_rx = 45,
    sercom6_tx = 46,
    sercom7_rx = 47,
    sercom7_tx = 48,
    tcc4_ovf = 49,
    tcc4_mc0 = 50,
    tcc4_mc1 = 51,
    tcc5_ovf = 52,
    tcc5_mc0 = 53,
    tcc5_mc1 = 54,
    tcc6_ovf = 55,
    tcc6_mc0 = 56,
    tcc6_mc1 = 57,
    tcc7_ovf = 58,
    tcc7_mc0 = 59,
    tcc7_mc1 = 60,
    adc = 61,
    ptc_seq = 62,
    ptc_wcomp = 63,
    ptc_eoc = 64,
    spi_ixs0_rx = 65,
    spi_ixs0_tx = 66,
    pcc = 67,
    can0 = 68,
    can1 = 69
};

pub const DmaChCtrlb = bitpack struct(u32) {
    was: DmaChAs = .byte_addr_incr,
    reserved0: u1 = 0,
    ras: DmaChAs = .byte_addr_incr,
    reserved1: u1 = 0,
    pri: u2 = 0,
    reserved2: u3 = 0,
    wboen: bool = false,
    bytord: DmaChBytord = .bytord_none,
    trig: DmaTrig = .disable,
    pignen: bool = false,
    patlen: bool = false,
    paten: bool = false,
    reserved3: u2 = 0,
    casten: bool = false,
    reserved4: u1 = 0,
    crcen: bool = false,
};

pub const DmaChEvauxact = enum(u2) {
    abort_blk_xfer = 0,
    incr_chn_pri = 1,
    cond_trig = 2,
    abort_link_list = 3,
};

pub const DmaChEvomode = enum(u2) {
    strb_on_blck_xfer = 0,
    strb_on_cell_xfer = 1,
    strb_start_evt_trg_to_cell_xfer_read = 2,
    strb_start_evt_trg_to_cell_xfer_write = 3,
};

pub const DmaChEvctrl = bitpack struct(u32) {
    evauxact: DmaChEvauxact = .abort_blk_xfer,
    evomode: DmaChEvomode = .strb_on_blck_xfer,
    reserved0: u1 = 0,
    evauxie: bool = false,
    evstrie: bool = false,
    evoe: bool = false,
    reserved1: u24 = 0,
};

pub const DmaChInten = bitpack struct(u32) {
    sd: bool = false,
    ta: bool = false,
    cc: bool = false,
    bc: bool = false,
    bh: bool = false,
    ll: bool = false,
    reserved0: u26 = 0,
};

pub const DmaChIntf = bitpack struct(u32) {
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

pub const DmaChStrd = bitpack struct(u32) {
    strd: u16 = 0,
    reserved0: u16 = 0,
};

pub const DmaChXsiz = bitpack struct(u32) {
    csz: u10 = 0,
    reserved0: u6 = 0,
    blksz: u16 = 0,
};

pub const DmaChPdat = bitpack struct(u32) {
    pdat: u16 = 0,
    reserved0: u8 = 0,
    pign: u8 = 0,
};

pub const DmaChCrcmd = enum(u3) {
    crc_16 = 0,
    crc_16_ccitt = 1,
    _16_bit_crcpolya = 2,
    _16_bit_crcpolyb = 3,
    crc_32 = 4,
    _32_bit_crcpolya = 5,
    _32_bit_crcpolyb = 6,
    ip_hdr_checksum = 7,
};

pub const DmaChCtrlcrc = bitpack struct(u32) {
    crcmd: DmaChCrcmd = .crc_16,
    crcapp: bool = false,
    reserved0: u1 = 0,
    crcxor: bool = false,
    crcrout: bool = false,
    crcrin: bool = false,
    reserved1: u24 = 0,
};

pub const DmaChLlcfgstat = bitpack struct(u32) {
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

pub const DmaChStatbc = bitpack struct(u32) {
    bbtc: u17,
    reserved0: u15,
};

pub const DmaChStatcc = bitpack struct(u32) {
    cbtc: u11,
    reserved0: u21,
};

pub const DmaChStat = bitpack struct(u32) {
    blkbusy: bool,
    cellbusy: bool,
    dread: bool,
    reserved0: u29,
};

pub const DmaChannel = extern struct {
    ctrla: DmaChCtrla,
    ctrlb: DmaChCtrlb,
    evctrl: DmaChEvctrl,
    intenclr: DmaChInten,
    intenset: DmaChInten,
    intf: DmaChIntf,
    ssa: u32,
    dsa: u32,
    sstrd: DmaChStrd,
    dstrd: DmaChStrd,
    xsiz: DmaChXsiz,
    pdat: DmaChPdat,
    ctrlcrc: DmaChCtrlcrc,
    crcdat: u32,
    nxt: u32,
    llcfgstat: DmaChLlcfgstat,
    statbc: DmaChStatbc,
    statcc: DmaChStatcc,
    stat: DmaChStat,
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
    channels: [12]DmaChannel,

    pub fn init(self: *volatile Dma) void {
        self.ctrla = DmaCtrla{};
        while (self.ctrla.enable) {
            asm volatile ("nop");
        }
        self.ctrla = DmaCtrla{.enable = true};
        while (self.ctrla.enable) {
            asm volatile ("nop");
        }
    }

    pub fn initMemoryToPeripheral8(self: *volatile Dma, channel: u4, peripheral_address: u32, src: DmaTrig) void {
        _ = self;
        _ = channel;
        _ = peripheral_address;
        _ = src;
    }

    pub fn clearInterruptFlags(self: *volatile Dma, channel: u4) void {
        _ = self;
        _ = channel;
    }

    pub fn startTransferMemoryToPeripheral8(self: *volatile Dma, channel: u4, data: []const u8) void {
        _ = self;
        _ = channel;
        _ = data;
    }
};

pub const dma0: *volatile Dma = @ptrFromInt(DMA0_BASE);
pub const dma1: *volatile Dma = @ptrFromInt(DMA1_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x410, @sizeOf(Dma));
}

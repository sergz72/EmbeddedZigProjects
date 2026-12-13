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
    fixed_byte_addr = 3,
    fixed_half_word_addr = 4,
    fixed_word_addr = 5,
};

pub const DmaChBytord = enum(u2) {
    none = 0,
    word_swizzle = 1,
    half_word_swizzle = 2,
    byte_swizzle = 3,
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
    bytord: DmaChBytord = .none,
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
    crc16 = 0,
    crc16_ccitt = 1,
    crc16_crcpolya = 2,
    crc16_crcpolyb = 3,
    crc32 = 4,
    crc32_crcpolya = 5,
    crc32_crcpolyb = 6,
    ip_hdr_checksum = 7,
};

pub const DmaChCtrlcrc = bitpack struct(u32) {
    crcmd: DmaChCrcmd = .crc16,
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

pub const DmaChannelInit = struct {
    crcen: bool = false,
    casten: bool = false,
    trig: DmaTrig,
    bytord: DmaChBytord = .none,
    pri: u2 = 0,
    ras: DmaChAs,
    was: DmaChAs,
    length: u16,
    csz: u10 = 1,
    srcaddr: usize,
    dstaddr: usize,
};

pub const DmaError = error {
    TransferAborted,
    ReadError,
    WriteError,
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
    reserved: u32,

    pub fn setup(self: *volatile DmaChannel, init_data: *const DmaChannelInit) void {
        self.ctrlb = DmaChCtrlb{
            .crcen = init_data.crcen,
            .casten = init_data.casten,
            .trig = init_data.trig,
            .bytord = init_data.bytord,
            .pri = init_data.pri,
            .ras = init_data.ras,
            .was = init_data.was,
        };
        self.ssa = init_data.srcaddr;
        self.dsa = init_data.dstaddr;
        self.xsiz = DmaChXsiz{
            .blksz = init_data.length,
            .csz = init_data.csz,
        };
        self.clearInterruptFlags();
        self.intenset = DmaChInten{
            .ta = true,
            .bc = true,
        };
    }

    pub fn enable(self: *volatile DmaChannel) void {
        self.ctrla.enable = true;
    }

    pub fn swStart(self: *volatile DmaChannel) void {
        self.ctrla.swfrc = true;
    }

    pub fn waitTransferComplete(self: *volatile DmaChannel) DmaError!void {
        while (true) {
            const intf = self.intf;
            if (intf.ta) return DmaError.TransferAborted;
            if (intf.rde) return DmaError.ReadError;
            if (intf.wre) return DmaError.WriteError;
            if (intf.bc) break;
        }
    }

    fn crcInit(self: *volatile DmaChannel, cmd: DmaChCrcmd) void {
        self.ctrlcrc = DmaChCtrlcrc{
            .crcmd = cmd
        };
        self.crcdat = 0xFFFFFFFF;
    }

    pub fn clearInterruptFlags(self: *volatile DmaChannel) void {
        self.intf = DmaChIntf{
            .bc = true,
            .bh = true,
            .cc = true,
            .ll = true,
            .rde = true,
            .sd = true,
            .ta = true,
            .wre = true,
        };
    }

    pub fn crc32(self: *volatile DmaChannel, data: []const u8) DmaError!u32 {
        self.crcInit(.crc32);
        var dummy: u8 = undefined;
        const init_data = DmaChannelInit{
            .crcen = true,
            .casten = true,
            .trig = .disable,
            .ras = .byte_addr_incr,
            .was = .fixed_byte_addr,
            .srcaddr = @intFromPtr(data.ptr),
            .dstaddr = @intFromPtr(&dummy),
            .length = @truncate(data.len),
        };
        self.setup(&init_data);
        self.enable();
        self.swStart();
        try self.waitTransferComplete();
        return self.crcdat;
    }

    pub fn initMemoryToPeripheral8(self: *volatile DmaChannel, peripheral_address: u32, trig: DmaTrig) void {
        const init_data = DmaChannelInit{
            .trig = trig,
            .ras = .byte_addr_incr,
            .was = .fixed_byte_addr,
            .srcaddr = 0,
            .dstaddr = peripheral_address,
            .length = 0
        };
        self.setup(&init_data);
    }

    pub fn startTransferMemoryToPeripheral8(self: *volatile DmaChannel, data: []const u8) void {
        self.ssa = @intFromPtr(data.ptr);
        self.xsiz = DmaChXsiz{ .blksz = @truncate(data.len), .csz = 1 };
        self.enable();
    }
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

    pub fn enable(self: *volatile Dma) void {
        self.ctrla = DmaCtrla{.enable = true};
    }
};

pub const dma0: *volatile Dma = @ptrFromInt(DMA0_BASE);
pub const dma1: *volatile Dma = @ptrFromInt(DMA1_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x410, @sizeOf(Dma));
}

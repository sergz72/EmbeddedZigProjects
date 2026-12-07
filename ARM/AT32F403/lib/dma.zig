pub const DMA1_BASE = 0x40020000;
pub const DMA2_BASE = 0x40020400;

pub const DmaSt = bitpack struct(u32) {
    gf1: bool = false,
    fdtf1: bool = false,
    hdtf1: bool = false,
    dterrf1: bool = false,
    gf2: bool = false,
    fdtf2: bool = false,
    hdtf2: bool = false,
    dterrf2: bool = false,
    gf3: bool = false,
    fdtf3: bool = false,
    hdtf3: bool = false,
    dterrf3: bool = false,
    gf4: bool = false,
    fdtf4: bool = false,
    hdtf4: bool = false,
    dterrf4: bool = false,
    gf5: bool = false,
    fdtf5: bool = false,
    hdtf5: bool = false,
    dterrf5: bool = false,
    gf6: bool = false,
    fdtf6: bool = false,
    hdtf6: bool = false,
    dterrf6: bool = false,
    gf7: bool = false,
    fdtf7: bool = false,
    hdtf7: bool = false,
    dterrf7: bool = false,
    reserved1: u4 = 0
};

pub const DmaWidth = enum(u2) {
    _8 = 0,
    _16 = 1,
    _32 = 2,
};

pub const DmaPl = enum(u2) {
    low = 0,
    medium = 1,
    high = 2,
    very_high = 3
};

pub const DmaChannelCtrl = bitpack struct(u32) {
    chen: bool = false,
    fdtien: bool = false,
    hdtien: bool = false,
    dterrien: bool = false,
    dtd: bool = false,
    lm: bool = false,
    pincm: bool = false,
    mincm: bool = false,
    pwidth: DmaWidth = ._8,
    mwidth: DmaWidth = ._8,
    chpl: DmaPl = .low,
    m2m: bool = false,
    reserved1: u17 = 0
};

pub const DmaChannel = extern struct {
    ctrl: DmaChannelCtrl,
    dtcnt: u32,
    paddr: u32,
    maddr: u32,
    reserved: u32
};

pub const DmaReqsel = enum(u8) {
    none = 0,
    adc1 =  1,
    adc3 =  3,
    dac1 =  5,
    dac2 =  6,
    spi1_rx =  9,
    spi1_tx =  10,
    spi2_rx =  11,
    spi2_tx = 12,
    spi3_rx =  13,
    spi3_tx =  14,
    spi4_rx =  15,
    spi4_tx = 16,
    i2s2ext_rx =  17,
    i2s2ext_tx =  18,
    i2s3ext_rx =  19,
    i2s3ext_tx = 20,
    usart1_rx =  25,
    usart1_tx =  26,
    usart2_rx =  27,
    usart2_tx = 28,
    usart3_rx =  29,
    usart3_tx =  30,
    uart4_rx =  31,
    uart4_tx = 32,
    uart5_rx =  33,
    uart5_tx =  34,
    usart6_rx =  35,
    usart6_tx = 36,
    uart7_rx =  37,
    uart7_tx =  38,
    uart8_rx =  39,
    uart8_tx = 40,
    i2c1_rx =  41,
    i2c1_tx =  42,
    i2c2_rx =  43,
    i2c2_tx = 44,
    i2c3_rx =  45,
    i2c3_tx =  46,
    sdio1 =  49,
    sdio2 =  50,
    tmr1_trig =  53,
    tmr1_hall =  54,
    tmr1_up =  55,
    tmr1_ch1 = 56,
    tmr1_ch2 =  57,
    tmr1_ch3 =  58,
    tmr1_ch4 =  59,
    tmr2_trig =  61,
    tmr2_up =  63,
    tmr2_ch1 = 64,
    tmr2_ch2 =  65,
    tmr2_ch3 =  66,
    tmr2_ch4 =  67,
    tmr3_trig =  69,
    tmr3_up =  71,
    tmr3_ch1 = 72,
    tmr3_ch2 =  73,
    tmr3_ch3 =  74,
    tmr3_ch4 =  75,
    tmr4_trig =  77,
    tmr4_up =  79,
    tmr4_ch1 = 80,
    tmr4_ch2 =  81,
    tmr4_ch3 =  82,
    tmr4_ch4 =  83,
    tmr5_trig =  85,
    tmr5_up =  87,
    tmr5_ch1 = 88,
    tmr5_ch2 =  89,
    tmr5_ch3 =  90,
    tmr5_ch4 =  91,
    tmr6_up =  95,
    tmr7_up =  103,
    tmr8_trig =  109,
    tmr8_hall =  110,
    tmr8_up =  111,
    tmr8_ch1 = 112,
    tmr8_ch2 =  113,
    tmr8_ch3 =  114,
    tmr8_ch4 =  115,
};

pub const DmaSrcSel0 = bitpack struct(u32) {
    sel1: DmaReqsel = .none,
    sel2: DmaReqsel = .none,
    sel3: DmaReqsel = .none,
    sel4: DmaReqsel = .none,
};

pub const DmaSrcSel1 = bitpack struct(u32) {
    sel5: DmaReqsel = .none,
    sel6: DmaReqsel = .none,
    sel7: DmaReqsel = .none,
    dma_flex_en: bool = false,
    reserved1: u7 = 0
};

pub const DmaChannelNo = enum(usize) {
    _1 = 0,
    _2 = 1,
    _3 = 2,
    _4 = 3,
    _5 = 4,
    _6 = 5,
    _7 = 6
};

pub const Dma = extern struct {
    sts: DmaSt,
    clr: DmaSt,
    ch: [7]DmaChannel,
    reserved1: [3]u32,
    src_sel0: DmaSrcSel0,
    src_sel1: DmaSrcSel1,

    pub fn init(self: *volatile Dma) void {
        self.src_sel1 = DmaSrcSel1{.dma_flex_en = true};
    }

    pub fn initMemoryToPeripheral8(self: *volatile Dma, channel_no: DmaChannelNo, peripheral_address: u32, reqsel: DmaReqsel) void {
        const ch = &self.ch[@backingInt(channel_no)];
        ch.ctrl = DmaChannelCtrl{.dterrien = true, .fdtien = true, .mincm = true, .dtd = true};
        ch.paddr = peripheral_address;
        switch (channel_no) {
            ._1 => self.src_sel0.sel1 = reqsel,
            ._2 => self.src_sel0.sel2 = reqsel,
            ._3 => self.src_sel0.sel3 = reqsel,
            ._4 => self.src_sel0.sel4 = reqsel,
            ._5 => self.src_sel1.sel5 = reqsel,
            ._6 => self.src_sel1.sel6 = reqsel,
            ._7 => self.src_sel1.sel7 = reqsel,
        }
    }

    pub fn startTransferMemoryToPeripheral8(self: *volatile Dma, channel_no: DmaChannelNo, data: []const u8) void {
        const ch = &self.ch[@backingInt(channel_no)];
        self.clearInterruptFlags(channel_no);
        ch.maddr = @intFromPtr(data.ptr);
        ch.dtcnt = data.len;
        ch.ctrl.chen = true;
    }

    pub fn clearInterruptFlags(self: *volatile Dma, channel_no: DmaChannelNo) void {
        switch (channel_no) {
            ._1 => self.clearInterruptFlags1(),
            ._2 => self.clearInterruptFlags2(),
            ._3 => self.clearInterruptFlags3(),
            ._4 => self.clearInterruptFlags4(),
            ._5 => self.clearInterruptFlags5(),
            ._6 => self.clearInterruptFlags6(),
            ._7 => self.clearInterruptFlags7(),
        }
    }

    pub fn clearInterruptFlags1(self: *volatile Dma) void {
        self.clr = DmaSt{.gf1 = true, .fdtf1 = true, .hdtf1 = true, .dterrf1 = true};
    }

    pub fn clearInterruptFlags2(self: *volatile Dma) void {
        self.clr = DmaSt{.gf2 = true, .fdtf2 = true, .hdtf2 = true, .dterrf2 = true};
    }

    pub fn clearInterruptFlags3(self: *volatile Dma) void {
        self.clr = DmaSt{.gf3 = true, .fdtf3 = true, .hdtf3 = true, .dterrf3 = true};
    }

    pub fn clearInterruptFlags4(self: *volatile Dma) void {
        self.clr = DmaSt{.gf4 = true, .fdtf4 = true, .hdtf4 = true, .dterrf4 = true};
    }

    pub fn clearInterruptFlags5(self: *volatile Dma) void {
        self.clr = DmaSt{.gf5 = true, .fdtf5 = true, .hdtf5 = true, .dterrf5 = true};
    }

    pub fn clearInterruptFlags6(self: *volatile Dma) void {
        self.clr = DmaSt{.gf6 = true, .fdtf6 = true, .hdtf6 = true, .dterrf6 = true};
    }

    pub fn clearInterruptFlags7(self: *volatile Dma) void {
        self.clr = DmaSt{.gf7 = true, .fdtf7 = true, .hdtf7 = true, .dterrf7 = true};
    }
};

pub const dma1: *volatile Dma = @ptrFromInt(DMA1_BASE);
pub const dma2: *volatile Dma = @ptrFromInt(DMA2_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xA8, @sizeOf(Dma));
}

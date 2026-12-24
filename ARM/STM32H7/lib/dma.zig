const DMA1_BASE = 0x40020000;
const DMA2_BASE = 0x40020400;

pub const Dmaf = bitpack struct(u6) {
    feif: bool = false,
    reserved0: u1 = 0,
    dmeif: bool = false,
    teif: bool = false,
    htif: bool = false,
    tcif: bool = false,
};

pub const DmaLir = bitpack struct(u32) {
    ch0: Dmaf = Dmaf{},
    ch1: Dmaf = Dmaf{},
    reserved1: u4 = 0,
    ch2: Dmaf = Dmaf{},
    ch3: Dmaf = Dmaf{},
    reserved2: u4 = 0,
};

pub const DmaHir = bitpack struct(u32) {
    ch4: Dmaf = Dmaf{},
    ch5: Dmaf = Dmaf{},
    reserved1: u4 = 0,
    ch6: Dmaf = Dmaf{},
    ch7: Dmaf = Dmaf{},
    reserved2: u4 = 0,
};

pub const DmaBurst = enum(u2) {
    single = 0,
    incr4 = 1,
    incr8 = 2,
    incr16 = 3,
};

pub const DmaPrio = enum(u2) {
    low = 0,
    mid = 1,
    high = 2,
    very_high = 3
};

pub const DmaSize = enum(u2) {
    byte = 0,
    half_word = 1,
    word = 2
};

pub const DmaDir = enum(u2) {
    peripheral_to_memory = 0,
    memory_to_peripheral = 1,
    memory_to_memory = 2,
};

pub const DmaCr = bitpack struct(u32) {
    en: bool = false,
    dmeie: bool = false,
    teie: bool = false,
    htie: bool = false,
    tcie: bool = false,
    pfctrl: bool = false,
    dir: DmaDir = .peripheral_to_memory,
    circ: bool = false,
    pinc: bool = false,
    minc: bool = false,
    psize: DmaSize = .byte,
    msize: DmaSize = .byte,
    pincos: bool = false,
    pl: DmaPrio = .low,
    dbm: bool = false,
    ct: bool = false,
    trbuff: bool = false,
    pburst: DmaBurst = .single,
    mburst: DmaBurst = .single,
    reserved1: u7 = 0,
};

pub const DmaFcr = bitpack struct(u32) {
    fth: u2 = 1,
    dmdis: bool = false,
    fs: u3 = 4,
    reserved0: u1 = 0,
    feie: bool = false,
    reserved1: u24 = 0,
};

pub const DmaChannel = extern struct {
    ccr: DmaCr,
    cndtr: u32,
    cpar: u32,
    cm0ar: u32,
    cm1ar: u32,
    cfcr: DmaFcr,
};

pub const Dma = extern struct {
    lisr: DmaLir,
    hisr: DmaHir,
    lifcr: DmaLir,
    hifcr: DmaHir,
    ch: [8]DmaChannel,
};

pub const dma1: *volatile Dma = @ptrFromInt(DMA1_BASE);
pub const dma2: *volatile Dma = @ptrFromInt(DMA2_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xD0, @sizeOf(Dma));
}

const DMA1_BASE = 0x40020000;
const DMA2_BASE = 0x40020400;

pub const DmaLisr = bitpack struct(u32) {
    feif0: bool,
    reserved0: u1,
    dmeif0: bool,
    teif0: bool,
    htif0: bool,
    tcif0: bool,
    feif1: bool,
    reserved1: u1,
    dmeif1: bool,
    teif1: bool,
    htif1: bool,
    tcif1: bool,
    reserved2: u4,
    feif2: bool,
    reserved3: u1,
    dmeif2: bool,
    teif2: bool,
    htif2: bool,
    tcif2: bool,
    feif3: bool,
    reserved4: u1,
    dmeif3: bool,
    teif3: bool,
    htif3: bool,
    tcif3: bool,
    reserved5: u4,
};

pub const DmaHisr = bitpack struct(u32) {
    feif4: bool,
    reserved0: u1,
    dmeif4: bool,
    teif4: bool,
    htif4: bool,
    tcif4: bool,
    feif5: bool,
    reserved1: u1,
    dmeif5: bool,
    teif5: bool,
    htif5: bool,
    tcif5: bool,
    reserved2: u4,
    feif6: bool,
    reserved3: u1,
    dmeif6: bool,
    teif6: bool,
    htif6: bool,
    tcif6: bool,
    feif7: bool,
    reserved4: u1,
    dmeif7: bool,
    teif7: bool,
    htif7: bool,
    tcif7: bool,
    reserved5: u4,
};

pub const DmaLifcr = bitpack struct(u32) {
    cfeif0: bool = false,
    reserved0: u1 = 0,
    cdmeif0: bool = false,
    cteif0: bool = false,
    chtif0: bool = false,
    ctcif0: bool = false,
    cfeif1: bool = false,
    reserved1: u1 = 0,
    cdmeif1: bool = false,
    cteif1: bool = false,
    chtif1: bool = false,
    ctcif1: bool = false,
    reserved2: u4 = 0,
    cfeif2: bool = false,
    reserved3: u1 = 0,
    cdmeif2: bool = false,
    cteif2: bool = false,
    chtif2: bool = false,
    ctcif2: bool = false,
    cfeif3: bool = false,
    reserved4: u1 = 0,
    cdmeif3: bool = false,
    cteif3: bool = false,
    chtif3: bool = false,
    ctcif3: bool = false,
    reserved5: u4 = 0,
};

pub const DmaHifcr = bitpack struct(u32) {
    cfeif4: bool = false,
    reserved0: u1 = 0,
    cdmeif4: bool = false,
    cteif4: bool = false,
    chtif4: bool = false,
    ctcif4: bool = false,
    cfeif5: bool = false,
    reserved1: u1 = 0,
    cdmeif5: bool = false,
    cteif5: bool = false,
    chtif5: bool = false,
    ctcif5: bool = false,
    reserved2: u4 = 0,
    cfeif6: bool = false,
    reserved3: u1 = 0,
    cdmeif6: bool = false,
    cteif6: bool = false,
    chtif6: bool = false,
    ctcif6: bool = false,
    cfeif7: bool = false,
    reserved4: u1 = 0,
    cdmeif7: bool = false,
    cteif7: bool = false,
    chtif7: bool = false,
    ctcif7: bool = false,
    reserved5: u4 = 0,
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
    lisr: DmaLisr,
    hisr: DmaHisr,
    lifcr: DmaLifcr,
    hifcr: DmaHifcr,
    ch: [8]DmaChannel,
};

pub const dma1: *volatile Dma = @ptrFromInt(DMA1_BASE);
pub const dma2: *volatile Dma = @ptrFromInt(DMA2_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xD0, @sizeOf(Dma));
}

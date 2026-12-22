const DMA_BASE = 0x40026000;

pub const Dmaf = bitpack struct(u6) {
    fee: bool = false,
    reserved0: u1 = 0,
    sde: bool = false,
    tae: bool = false,
    htf: bool = false,
    ftf: bool = false,
};

pub const DmaInt0 = bitpack struct(u32) {
    ch0: Dmaf,
    ch1: Dmaf,
    reserved0: u4 = 0,
    ch2: Dmaf,
    ch3: Dmaf,
    reserved1: u4 = 0,
};

pub const DmaInt1 = bitpack struct(u32) {
    ch4: Dmaf,
    ch5: Dmaf,
    reserved0: u4 = 0,
    ch6: Dmaf,
    ch7: Dmaf,
    reserved1: u4 = 0,
};

pub const DmaBurst = bitpack struct(u2) {
    single: bool = false,
    incr4: bool = false,
    incr8: bool = false,
    incr16: bool = false,
};

pub const DmaSize = enum(u2) {
    _8 = 0,
    _16 = 1,
    _32 = 2
};

pub const DmaTm = enum(u2) {
    peripheral_to_memory = 0,
    memory_to_peripheral = 1,
    memory_to_memory = 2
};

pub const DmaChCtl = bitpack struct(u32) {
    chen: bool = false,
    sdeie: bool = false,
    taeie: bool = false,
    htfie: bool = false,
    ftfie: bool = false,
    tfcs: bool = false,
    tm: DmaTm = .peripheral_to_memory,
    cmen: bool = false,
    pnaga: bool = false,
    mnaga: bool = false,
    pwidth: DmaSize = ._8,
    mwidth: DmaSize = ._8,
    paif: bool = false,
    prio: u2 = 0,
    sbmen: bool = false,
    mbs: bool = false,
    reserved0: u1 = 0,
    pburst: DmaBurst = .single,
    mburst: DmaBurst = .single,
    perien: u3 = 0,
    reserved1: u4 = 0,
};

pub const DmaFcnt = enum(u3) {
    not_empty = 0,
    more_than_1_word = 1,
    more_than_2_words = 2,
    more_than_3_words = 3,
    empty = 4,
    full = 5,
};

pub const DmaFccv = enum(u2) {
    one_word = 0,
    two_words = 1,
    three_words = 2,
    four_words = 3,
};

pub const DmaChFctl = bitpack struct(u32) {
    fccv: DmaFccv = .one_word,
    mdmen: bool = false,
    fcnt: DmaFcnt = .not_empty,
    reserved0: u1 = 0,
    feeie: bool = false,
    reserved1: u24 = 0,
};

pub const DmaChannel = extern struct {
    ctl: DmaChCtl,
    cnt: u32,
    paddr: u32,
    m0addr: u32,
    m1addr: u32,
    fctl: DmaChFctl,
};

pub const Dma = extern struct {
    intf0: DmaInt0,
    intf1: DmaInt1,
    intc0: DmaInt0,
    intc1: DmaInt1,
    ch: [8]DmaChannel,
};

pub const dma: *volatile Dma = @ptrFromInt(DMA_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xD0, @sizeOf(Dma));
}

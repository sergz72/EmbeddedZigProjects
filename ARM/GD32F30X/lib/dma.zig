const DMA0_BASE = 0x40020000;
const DMA1_BASE = 0x40020400;

pub const Dmaf = bitpack struct(u4) {
    gif: bool = false,
    ftfif: bool = false,
    htfif: bool = false,
    errif: bool = false,
};

pub const DmaInt = bitpack struct(u32) {
    ch0: Dmaf = Dmaf{},
    ch1: Dmaf = Dmaf{},
    ch2: Dmaf = Dmaf{},
    ch3: Dmaf = Dmaf{},
    ch4: Dmaf = Dmaf{},
    ch5: Dmaf = Dmaf{},
    ch6: Dmaf = Dmaf{},
    reserved0: u4,
};

pub const DmaWidth = enum(u2) {
    _8 = 0,
    _16 = 1,
    _32 = 2,
};

pub const DmaChctl = bitpack struct(u32) {
    chen: bool = false,
    ftfie: bool = false,
    htfie: bool = false,
    errie: bool = false,
    dir: bool = false,
    cmen: bool = false,
    pnaga: bool = false,
    mnaga: bool = false,
    pwidth: DmaWidth = ._8,
    mwidth: DmaWidth = ._8,
    prio: u2 = 0,
    m2m: bool = false,
    reserved0: u17 = 0,
};

pub const DmaChannel = extern struct {
    ctl: DmaChctl,
    cnt: u32,
    paddr: u32,
    maddr: u32,
    reserved: u32
};

pub const Dma = extern struct {
    intf: DmaInt,
    intc: DmaInt,
    channels: [7]DmaChannel,
};

pub const dma0: *volatile Dma = @ptrFromInt(DMA0_BASE);
pub const dma1: *volatile Dma = @ptrFromInt(DMA1_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x94, @sizeOf(Dma));
}

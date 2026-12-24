const BDMA_BASE = 0x58025400;

pub const Bdmaf = bitpack struct(u4) {
    gif: bool = false,
    tcif: bool = false,
    htif: bool = false,
    teif: bool = false,
};

pub const BdmaIr = bitpack struct(u32) {
    ch1: Bdmaf = Bdmaf{},
    ch2: Bdmaf = Bdmaf{},
    ch3: Bdmaf = Bdmaf{},
    ch4: Bdmaf = Bdmaf{},
    ch5: Bdmaf = Bdmaf{},
    ch6: Bdmaf = Bdmaf{},
    ch7: Bdmaf = Bdmaf{},
    ch8: Bdmaf = Bdmaf{},
};

pub const BdmaPrio = enum(u2) {
    low = 0,
    mid = 1,
    high = 2,
    very_high = 3
};

pub const BdmaSize = enum(u2) {
    byte = 0,
    half_word = 1,
    word = 2
};

pub const BdmaCcr = bitpack struct(u32) {
    en: bool = false,
    tcie: bool = false,
    htie: bool = false,
    teie: bool = false,
    dir: bool = false,
    circ: bool = false,
    pinc: bool = false,
    minc: bool = false,
    psize: BdmaSize = .byte,
    msize: BdmaSize = .byte,
    pl: BdmaPrio = .low,
    mem2mem: bool = false,
    reserved0: u17 = 0,
};

pub const BdmaChannel = extern struct {
    ccr: BdmaCcr,
    cndtr: u32,
    cpar: u32,
    cm0ar: u32,
    cm1ar: u32,
};

pub const Bdma = extern struct {
    isr: BdmaIr,
    ifcr: BdmaIr,
    ch: [8]BdmaChannel
};

pub const bdma: *volatile Bdma = @ptrFromInt(BDMA_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xA8, @sizeOf(Bdma));
}

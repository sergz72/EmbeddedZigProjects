const BDMA_BASE = 0x58025400;

pub const BdmaIsr = bitpack struct(u32) {
    gif1: bool,
    tcif1: bool,
    htif1: bool,
    teif1: bool,
    gif2: bool,
    tcif2: bool,
    htif2: bool,
    teif2: bool,
    gif3: bool,
    tcif3: bool,
    htif3: bool,
    teif3: bool,
    gif4: bool,
    tcif4: bool,
    htif4: bool,
    teif4: bool,
    gif5: bool,
    tcif5: bool,
    htif5: bool,
    teif5: bool,
    gif6: bool,
    tcif6: bool,
    htif6: bool,
    teif6: bool,
    gif7: bool,
    tcif7: bool,
    htif7: bool,
    teif7: bool,
    gif8: bool,
    tcif8: bool,
    htif8: bool,
    teif8: bool,
};

pub const BdmaIfcr = bitpack struct(u32) {
    cgif1: bool = false,
    ctcif1: bool = false,
    chtif1: bool = false,
    cteif1: bool = false,
    cgif2: bool = false,
    ctcif2: bool = false,
    chtif2: bool = false,
    cteif2: bool = false,
    cgif3: bool = false,
    ctcif3: bool = false,
    chtif3: bool = false,
    cteif3: bool = false,
    cgif4: bool = false,
    ctcif4: bool = false,
    chtif4: bool = false,
    cteif4: bool = false,
    cgif5: bool = false,
    ctcif5: bool = false,
    chtif5: bool = false,
    cteif5: bool = false,
    cgif6: bool = false,
    ctcif6: bool = false,
    chtif6: bool = false,
    cteif6: bool = false,
    cgif7: bool = false,
    ctcif7: bool = false,
    chtif7: bool = false,
    cteif7: bool = false,
    cgif8: bool = false,
    ctcif8: bool = false,
    chtif8: bool = false,
    cteif8: bool = false,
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
    isr: BdmaIsr,
    ifcr: BdmaIfcr,
    ch: [8]BdmaChannel
};

pub const bdma: *volatile Bdma = @ptrFromInt(BDMA_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xA8, @sizeOf(Bdma));
}

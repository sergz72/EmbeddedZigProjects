const HSEM_BASE = 0x58026400;

pub const HsemR = bitpack struct(u32) {
    procid: u8 = 0,
    coreid: u4 = 0,
    reserved0: u19 = 0,
    lock: bool = false,
};

pub const HsemCr = bitpack struct(u32) {
    reserved0: u8 = 0,
    coreid: u4 = 0,
    reserved1: u4 = 0,
    key: u16 = 0,
};

pub const HsemKeyr = bitpack struct(u32) {
    reserved0: u16 = 0,
    key: u16 = 0,
};

pub const Hsem = extern struct {
    r: [32]HsemR,
    rlr: [32]HsemR,
    c1ier: u32,
    c1icr: u32,
    c1isr: u32,
    c1misr: u32,
    c2ier: u32,
    c2icr: u32,
    c2isr: u32,
    c2misr: u32,
    reserved0: [8]u32,
    cr: HsemCr,
    keyr: HsemKeyr,
};

pub const hsem: *volatile Hsem = @ptrFromInt(HSEM_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x148, @sizeOf(Hsem));
}

const PAC_BASE = 0x4401C000;

pub const PacKey = enum(u8) {
    off = 0,
    clr = 1,
    set = 2,
    setlck = 3,
};

pub const PacWrctrl = bitpack struct(u32) {
    perid: u16 = 0,
    key: PacKey = .off,
    reserved0: u8 = 0,
};

pub const PacEvInt = bitpack struct(u8) {
    err: bool = false,
    reserved0: u7 = 0,
};

pub const Pac = extern struct {
    wrctrl: PacWrctrl,
    evctrl: PacEvInt,
    reserved0: [3]u8,
    intenclr: PacEvInt,
    intenset: PacEvInt,
    reserved1: [6]u8,
    intflagahb: u32,
    intflaga: u32,
    intflagb: u32,
    intflagc: u32,
    intflagd: u32,
    reserved2: [4]u32,
    statusa: u32,
    statusb: u32,
    statusc: u32,
    statusd: u32,
    reserved3: [4]u32,
    nonseca: u32,
    nonsecb: u32,
    nonsecc: u32,
    nonsecd: u32,
    reserved4: [4]u32,
    seclocka: u32,
    seclockb: u32,
    seclockc: u32,
    seclockd: u32,
};

pub const pac: *volatile Pac = @ptrFromInt(PAC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x84, @sizeOf(Pac));
}

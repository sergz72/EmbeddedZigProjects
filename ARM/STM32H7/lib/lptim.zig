const LPTIM1_BASE = 0x40002400;
const LPTIM2_BASE = 0x58002400;
const LPTIM3_BASE = 0x58002800;
const LPTIM4_BASE = 0x58002C00;
const LPTIM5_BASE = 0x58003000;

pub const LptimIr = bitpack struct(u32) {
    cmpm: bool = false,
    arrm: bool = false,
    exttrig: bool = false,
    cmpok: bool = false,
    arrok: bool = false,
    up: bool = false,
    down: bool = false,
    reserved0: u25 = 0,
};

pub const LptimCfgr = bitpack struct(u32) {
    cksel: bool = false,
    ckpol: u2 = 0,
    ckflt: u2 = 0,
    reserved0: u1 = 0,
    trgflt: u2 = 0,
    reserved1: u1 = 0,
    presc: u3 = 0,
    reserved2: u1 = 0,
    trigsel: u3 = 0,
    reserved3: u1 = 0,
    trigen: u2 = 0,
    timout: bool = false,
    wave: bool = false,
    wavpol: bool = false,
    preload: bool = false,
    countmode: bool = false,
    enc: bool = false,
    reserved4: u7 = 0,
};

pub const LptimCr = bitpack struct(u32) {
    enable: bool = false,
    sngstrt: bool = false,
    cntstrt: bool = false,
    countrst: bool = false,
    rstare: bool = false,
    reserved0: u27 = 0,
};

pub const LptimCfgr2 = bitpack struct(u32) {
    in1sel: u2 = 0,
    reserved0: u2 = 0,
    in2sel: u2 = 0,
    reserved1: u26 = 0,
};

pub const Lptim = extern struct {
    isr: LptimIr,
    icr: LptimIr,
    ier: LptimIr,
    cfgr: LptimCfgr,
    cr: LptimCr,
    cmp: u32,
    arr: u32,
    cnt: u32,
    reserved0: u32,
    cfgr2: LptimCfgr2,
};

pub const lptim1: *volatile Lptim = @ptrFromInt(LPTIM1_BASE);
pub const lptim2: *volatile Lptim = @ptrFromInt(LPTIM2_BASE);
pub const lptim3: *volatile Lptim = @ptrFromInt(LPTIM3_BASE);
pub const lptim4: *volatile Lptim = @ptrFromInt(LPTIM4_BASE);
pub const lptim5: *volatile Lptim = @ptrFromInt(LPTIM5_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x28, @sizeOf(Lptim));
}

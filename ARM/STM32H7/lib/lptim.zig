const rcc = @import("rcc");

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

pub const LptimCkpol = enum(u2) {
    rising_edge = 0,
    falling_edge = 1,
    both_edges = 2
};

pub const LptimCkflt = enum(u2) {
    any_level_change = 0,
    two_clock_periods_stable = 1,
    four_clock_periods_stable = 2,
    eight_clock_periods_stable = 3
};

pub const LptimPresc = enum(u3) {
    div1 = 0,
    div2 = 1,
    div4 = 2,
    div8 = 3,
    div16 = 4,
    div32 = 5,
    div64 = 6,
    div128 = 7
};

pub const LptimTrigen = enum(u2) {
    software = 0,
    rising_edge = 1,
    falling_edge = 2,
    both_edges = 3
};

pub const LptimCfgr = bitpack struct(u32) {
    cksel: bool = false,
    ckpol: LptimCkpol = .rising_edge,
    ckflt: LptimCkflt = .any_level_change,
    reserved0: u1 = 0,
    trgflt: LptimCkflt = .any_level_change,
    reserved1: u1 = 0,
    presc: LptimPresc = .div1,
    reserved2: u1 = 0,
    trigsel: u3 = 0,
    reserved3: u1 = 0,
    trigen: LptimTrigen = .software,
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

fn getInstance(timer_no: u3) *volatile Lptim {
    return switch (timer_no) {
        1 => lptim1,
        2 => lptim2,
        3 => lptim3,
        4 => lptim4,
        else => lptim5,
    };
}

pub fn initTimer(timer_no: u3, clock: rcc.RccLptimsel, prescaler: LptimPresc, period: u16) void {
    const instance = getInstance(timer_no);
    switch (timer_no) {
        1 => rcc.rcc.d2ccip2r.lptim1sel = clock,
        2 => rcc.rcc.d3ccipr.lptim2sel = clock,
        else => rcc.rcc.d3ccipr.lptim345sel = clock,
    }
    instance.cr = LptimCr{.enable = true};
    instance.cfgr = LptimCfgr{.presc = prescaler};
    instance.arr = period;
    instance.ier = LptimIr{ .arrm = true };
}

pub const lptim1: *volatile Lptim = @ptrFromInt(LPTIM1_BASE);
pub const lptim2: *volatile Lptim = @ptrFromInt(LPTIM2_BASE);
pub const lptim3: *volatile Lptim = @ptrFromInt(LPTIM3_BASE);
pub const lptim4: *volatile Lptim = @ptrFromInt(LPTIM4_BASE);
pub const lptim5: *volatile Lptim = @ptrFromInt(LPTIM5_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x28, @sizeOf(Lptim));
}

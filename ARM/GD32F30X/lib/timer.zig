const TIMER0_BASE = 0x40012C00;
const TIMER1_BASE = 0x40000000;
const TIMER2_BASE = 0x40000400;
const TIMER3_BASE = 0x40000800;
const TIMER4_BASE = 0x40000C00;
const TIMER5_BASE = 0x40001000;
const TIMER6_BASE = 0x40001400;
const TIMER7_BASE = 0x40013400;
const TIMER8_BASE = 0x40014C00;
const TIMER9_BASE = 0x40015000;
const TIMER10_BASE = 0x40015400;
const TIMER11_BASE = 0x40001800;
const TIMER12_BASE = 0x40001C00;
const TIMER13_BASE = 0x40002000;

pub const TimerCtl0 = bitpack struct(u32) {
    cen: bool = false,
    updis: bool = false,
    ups: bool = false,
    spm: bool = false,
    dir: bool = false,
    cam: u2 = 0,
    arse: bool = false,
    ckdiv: u2 = 0,
    reserved0: u22 = 0,
};

pub const TimerCtl1 = bitpack struct(u32) {
    ccse: bool = false,
    reserved0: u1 = 0,
    ccuc: bool = false,
    dmas: bool = false,
    mmc: u3 = 0,
    ti0s: bool = false,
    iso0: bool = false,
    iso0n: bool = false,
    iso1: bool = false,
    iso1n: bool = false,
    iso2: bool = false,
    iso2n: bool = false,
    iso3: bool = false,
    reserved1: u17 = 0,
};

pub const TimerSmcfg = bitpack struct(u32) {
    smc: u3 = 0,
    reserved0: u1 = 0,
    trgs: u3 = 0,
    msm: bool = false,
    etfc: u4 = 0,
    etpsc: u2 = 0,
    smc1: bool = false,
    etp: bool = false,
    reserved1: u16 = 0,
};

pub const TimerDmainten = bitpack struct(u32) {
    upie: bool = false,
    ch0ie: bool = false,
    ch1ie: bool = false,
    ch2ie: bool = false,
    ch3ie: bool = false,
    cmtie: bool = false,
    trgie: bool = false,
    brkie: bool = false,
    upden: bool = false,
    ch0den: bool = false,
    ch1den: bool = false,
    ch2den: bool = false,
    ch3den: bool = false,
    cmtden: bool = false,
    trgden: bool = false,
    reserved0: u17 = 0,
};

pub const TimerIntf = bitpack struct(u32) {
    upif: bool = false,
    ch0if: bool = false,
    ch1if: bool = false,
    ch2if: bool = false,
    ch3if: bool = false,
    cmtif: bool = false,
    trgif: bool = false,
    brkif: bool = false,
    reserved0: u1 = 0,
    ch0of: bool = false,
    ch1of: bool = false,
    ch2of: bool = false,
    ch3of: bool = false,
    reserved1: u19 = 0,
};

pub const TimerSwevg = bitpack struct(u32) {
    upg: bool = false,
    ch0g: bool = false,
    ch1g: bool = false,
    ch2g: bool = false,
    ch3g: bool = false,
    cmtg: bool = false,
    trgg: bool = false,
    brkg: bool = false,
    reserved0: u24 = 0,
};

pub const TimerChCtl0Compare = bitpack struct(u32) {
    ch0ms: u2 = 0,
    ch0comfen: bool = false,
    ch0comsen: bool = false,
    ch0comctl: u3 = 0,
    ch0comcen: bool = false,
    ch1ms: u2 = 0,
    ch1comfen: bool = false,
    ch1comsen: bool = false,
    ch1comctl: u3 = 0,
    ch1comcen: bool = false,
    reserved0: u16 = 0,
};

pub const TimerChCtl0Capture = bitpack struct(u32) {
    ch0ms: u2 = 0,
    ch0cappsc: u2 = 0,
    ch0capflt: u4 = 0,
    ch1ms: u2 = 0,
    ch1cappsc: u2 = 0,
    ch1capflt: u4 = 0,
    reserved0: u16 = 0,
};

pub const TimerChCtl1Compare = bitpack struct(u32) {
    ch2ms: u2 = 0,
    ch2comfen: bool = false,
    ch2comsen: bool = false,
    ch2comctl: u3 = 0,
    ch2comcen: bool = false,
    ch3ms: u2 = 0,
    ch3comfen: bool = false,
    ch3comsen: bool = false,
    ch3comctl: u3 = 0,
    ch3comcen: bool = false,
    reserved0: u16 = 0,
};

pub const TimerChCtl1Capture = bitpack struct(u32) {
    ch2ms: u2 = 0,
    ch2cappsc: u2 = 0,
    ch2capflt: u4 = 0,
    ch3ms: u2 = 0,
    ch3cappsc: u2 = 0,
    ch3capflt: u4 = 0,
    reserved0: u16 = 0,
};

pub const TimerChctl2 = bitpack struct(u32) {
    ch0en: bool = false,
    ch0p: bool = false,
    ch0nen: bool = false,
    ch0np: bool = false,
    ch1en: bool = false,
    ch1p: bool = false,
    ch1nen: bool = false,
    ch1np: bool = false,
    ch2en: bool = false,
    ch2p: bool = false,
    ch2nen: bool = false,
    ch2np: bool = false,
    ch3en: bool = false,
    ch3p: bool = false,
    reserved0: u18 = 0,
};

pub const TimerCchp = bitpack struct(u32) {
    dtcfg: u8 = 0,
    prot: u2 = 0,
    ios: bool = false,
    ros: bool = false,
    brken: bool = false,
    brkp: bool = false,
    oaen: bool = false,
    poen: bool = false,
    reserved0: u16 = 0,
};

pub const TimerDmacfg = bitpack struct(u32) {
    dmata: u5 = 0,
    reserved0: u3 = 0,
    dmatc: u5 = 0,
    reserved1: u19 = 0,
};

pub const TimerDmatb = bitpack struct(u32) {
    dmatb: u16 = 0,
    reserved0: u16 = 0,
};

pub const TimerCfg = bitpack struct(u32) {
    outsel: bool = false,
    chvsel: bool = false,
    reserved0: u30 = 0,
};

pub const TimerChCtl0 = extern union {
    capture: TimerChCtl0Capture,
    compare: TimerChCtl0Compare
};

pub const TimerChCtl1 = extern union {
    capture: TimerChCtl1Capture,
    compare: TimerChCtl1Compare
};

pub const Timer = extern struct {
    ctl0: TimerCtl0,
    ctl1: TimerCtl1,
    smcfg: TimerSmcfg,
    dmainten: TimerDmainten,
    intf: TimerIntf,
    swevg: TimerSwevg,
    chctl0: TimerChCtl0,
    chctl1: TimerChCtl1,
    chctl2: TimerChctl2,
    cnt: u32,
    psc: u32,
    car: u32,
    crep: u32,
    cv: [4]u32,
    cchp: TimerCchp,
    dmacfg: TimerDmacfg,
    dmatb: TimerDmatb,
    reserved2: [43]u32,
    cfg: TimerCfg,
};

pub const timer0: *volatile Timer = @ptrFromInt(TIMER0_BASE);
pub const timer1: *volatile Timer = @ptrFromInt(TIMER1_BASE);
pub const timer2: *volatile Timer = @ptrFromInt(TIMER2_BASE);
pub const timer3: *volatile Timer = @ptrFromInt(TIMER3_BASE);
pub const timer4: *volatile Timer = @ptrFromInt(TIMER4_BASE);
pub const timer5: *volatile Timer = @ptrFromInt(TIMER5_BASE);
pub const timer6: *volatile Timer = @ptrFromInt(TIMER6_BASE);
pub const timer7: *volatile Timer = @ptrFromInt(TIMER7_BASE);
pub const timer8: *volatile Timer = @ptrFromInt(TIMER8_BASE);
pub const timer9: *volatile Timer = @ptrFromInt(TIMER9_BASE);
pub const timer10: *volatile Timer = @ptrFromInt(TIMER10_BASE);
pub const timer11: *volatile Timer = @ptrFromInt(TIMER11_BASE);
pub const timer12: *volatile Timer = @ptrFromInt(TIMER12_BASE);
pub const timer13: *volatile Timer = @ptrFromInt(TIMER13_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x100, @sizeOf(Timer));
}

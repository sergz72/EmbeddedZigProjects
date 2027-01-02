const AC_BASE = 0x40003400;

pub const AcCtrla = bitpack struct(u8) {
    swrst: bool = false,
    enable: bool = false,
    reserved0: u6 = 0,
};

pub const AcCtrlb = bitpack struct(u8) {
    start0: bool = false,
    start1: bool = false,
    start2: bool = false,
    start3: bool = false,
    reserved0: u4 = 0,
};

pub const AcEvctrl = bitpack struct(u16) {
    compeo0: bool = false,
    compeo1: bool = false,
    compeo2: bool = false,
    compeo3: bool = false,
    wineo0: bool = false,
    wineo1: bool = false,
    reserved0: u2 = 0,
    compei0: bool = false,
    compei1: bool = false,
    compei2: bool = false,
    compei3: bool = false,
    invei0: bool = false,
    invei1: bool = false,
    invei2: bool = false,
    invei3: bool = false,
};

pub const AcInt = bitpack struct(u8) {
    comp0: bool = false,
    comp1: bool = false,
    comp2: bool = false,
    comp3: bool = false,
    win0: bool = false,
    win1: bool = false,
    reserved0: u2 = 0,
};

pub const AcWstate = enum(u2) {
    above = 0,
    inside = 1,
    below = 2,
};

pub const AcStatusa = bitpack struct(u8) {
    state0: bool,
    state1: bool,
    state2: bool,
    state3: bool,
    wstate0: AcWstate = .above,
    wstate1: AcWstate = .above,
};

pub const AcStatusb = bitpack struct(u8) {
    ready0: bool,
    ready1: bool,
    ready2: bool,
    ready3: bool,
    reserved0: u4,
};

pub const AcDbgctrl = bitpack struct(u8) {
    dbgrun: bool = false,
    reserved0: u7 = 0,
};

pub const AcWintsel = enum(u2) {
    above = 0,
    inside = 1,
    below = 2,
    outside = 3,
};

pub const AcWinctrl = bitpack struct(u8) {
    wen0: bool = false,
    wintsel0: AcWintsel = .above,
    reserved0: u1 = 0,
    wen1: bool = false,
    wintsel1: AcWintsel = .above,
    reserved1: u1 = 0,
};

pub const AcIntsel = enum(u2) {
    toggle = 0,
    rising = 1,
    falling = 2,
    eoc = 3,
};

pub const AcMuxneg = enum(u3) {
    ain0 = 0,
    ain1 = 1,
    ain2 = 2,
    ain3 = 3,
    avss = 4,
    vscale = 5,
    bandgap = 6,
    dac = 7,
};

pub const AcMuxpos = enum(u3) {
    ain0 = 0,
    ain1 = 1,
    ain2 = 2,
    ain3 = 3,
    vscale = 4,
};

pub const AcSpeed = enum(u2) {
    low = 0,
    medlow = 1,
    medhigh = 2,
    high = 3,
};

pub const AcHyst = enum(u2) {
    hyst50 = 0,
    hyst70 = 1,
    hyst90 = 2,
    hyst110 = 3,
};

pub const AcFlen = enum(u3) {
    off = 0,
    maj3 = 1,
    maj5 = 2,
};

pub const AcOut = enum(u2) {
    off = 0,
    async = 1,
    sync = 2,
};

pub const AcCompctrl = bitpack struct(u32) {
    reserved0: u1 = 0,
    enable: bool = false,
    single: bool = false,
    intsel: AcIntsel = .toggle,
    reserved1: u1 = 0,
    runstdby: bool = false,
    reserved2: u1 = 0,
    muxneg: AcMuxneg = .ain0,
    reserved3: u1 = 0,
    muxpos: AcMuxpos = .ain0,
    swap: bool = false,
    speed: AcSpeed = .low,
    reserved4: u1 = 0,
    hysten: bool = false,
    hyst: AcHyst = .hyst50,
    reserved5: u2 = 0,
    flen: AcFlen = .off,
    reserved6: u1 = 0,
    out: AcOut = .off,
    reserved7: u2 = 0,
};

pub const AcSyncbusy = bitpack struct(u32) {
    swrst: bool,
    enable: bool,
    winctrl: bool,
    compctrl0: bool,
    compctrl1: bool,
    compctrl2: bool,
    compctrl3: bool,
    reserved0: u25,
};

pub const Ac = extern struct {
    ctrla: AcCtrla,
    ctrlb: AcCtrlb,
    evctrl: AcEvctrl,
    intenclr: AcInt,
    intenset: AcInt,
    intflag: AcInt,
    statusa: AcStatusa,
    statusb: AcStatusb,
    dbgctrl: AcDbgctrl,
    winctrl: AcWinctrl,
    reserved0: u8,
    scaler: [4]u8,
    compctrl: [4]AcCompctrl,
    syncbusy: AcSyncbusy,
};

pub const ac: *volatile Ac = @ptrFromInt(AC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x24, @sizeOf(Ac));

}

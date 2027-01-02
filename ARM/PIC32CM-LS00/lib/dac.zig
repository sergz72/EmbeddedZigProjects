const DAC_BASE = 0x42003C00;

pub const DacCtrla = bitpack struct(u8) {
    swrst: bool = false,
    enable: bool = false,
    reserved0: u6 = 0,
};

pub const DacRefsel = enum(u2) {
    vrefau = 0,
    avdd = 1,
    vrefab = 2,
    intref = 3,
};

pub const DacCtrlb = bitpack struct(u8) {
    diff: bool = false,
    refsel: DacRefsel = .avdd,
    reserved0: u5 = 0,
};

pub const DacEvctrl = bitpack struct(u8) {
    startei0: bool = false,
    startei1: bool = false,
    emptyeo0: bool = false,
    emptyeo1: bool = false,
    invei0: bool = false,
    invei1: bool = false,
    reserved0: u2 = 0,
};

pub const DacInt = bitpack struct(u8) {
    underrun0: bool = false,
    underrun1: bool = false,
    empty0: bool = false,
    empty1: bool = false,
    reserved0: u4 = 0,
};

pub const DacStatus = bitpack struct(u8) {
    ready0: bool,
    ready1: bool,
    eoc0: bool,
    eoc1: bool,
    reserved0: u4,
};

pub const DacSyncbusy = bitpack struct(u32) {
    swrst: bool,
    enable: bool,
    data0: bool,
    data1: bool,
    databuf0: bool,
    databuf1: bool,
    reserved0: u26,
};

pub const DacCctrl = enum(u2) {
    cc100k = 0,
    cc1m = 1,
    cc12m = 2,
};

pub const Dacctrl = bitpack struct(u16) {
    leftadj: bool = false,
    enable: bool = false,
    cctrl: DacCctrl = .cc100k,
    reserved0: u2 = 0,
    runstdby: bool = false,
    dither: bool = false,
    refresh: u4 = 0,
    reserved1: u4 = 0,
};

pub const Dbgctrl = bitpack struct(u8) {
    dbgrun: bool = false,
    reserved0: u7 = 0,
};

pub const Dac = extern struct {
    ctrla: DacCtrla,
    ctrlb: DacCtrlb,
    evctrl: DacEvctrl,
    reserved0: u8,
    intenclr: DacInt,
    intenset: DacInt,
    intflag: DacInt,
    status: DacStatus,
    syncbusy: DacSyncbusy,
    dacctrl: [2]Dacctrl,
    data: [2]u16,
    databuf: [2]u16,
    dbgctrl: Dbgctrl,
    reserved1: [3]u8,
};

pub const dac: *volatile Dac = @ptrFromInt(DAC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x1C, @sizeOf(Dac));
}

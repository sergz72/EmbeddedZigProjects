const CCL_BASE = 0x42004800;

pub const CclCtrl = bitpack struct(u8) {
    swrst: bool = false,
    enable: bool = false,
    reserved0: u4 = 0,
    runstdby: bool = false,
    reserved1: u1 = 0,
};

pub const CclSeqsel = enum(u8) {
    disable = 0,
    dff = 1,
    jk = 2,
    latch = 3,
    rs = 4,
};

pub const CclFiltsel = enum(u2) {
    disable = 0,
    synch = 1,
    filter = 2,
};

pub const CclInsel = enum(u4) {
    mask = 0,
    feedback = 1,
    link = 2,
    event = 3,
    io = 4,
    ac = 5,
    tc = 6,
    alttc = 7,
    tcc = 8,
    sercom = 9,
    asyncevent = 11,
};

pub const CclLutctrl = bitpack struct(u32) {
    reserved0: u1 = 0,
    enable: bool = false,
    reserved1: u2 = 0,
    filtsel: CclFiltsel = .disable,
    reserved2: u1 = 0,
    edgesel: bool = false,
    insel0: CclInsel = .mask,
    insel1: CclInsel = .mask,
    insel2: CclInsel = .mask,
    invei: bool = false,
    lutei: bool = false,
    luteo: bool = false,
    reserved3: u1 = 0,
    truth: u8 = 0,
};

pub const Ccl = extern struct {
    ctrl: CclCtrl,
    reserved0: [3]u8,
    seqctrl: [2]CclSeqsel,
    reserved1: [2]u8,
    lutctrl: [4]CclLutctrl,
};

pub const ccl: *volatile Ccl = @ptrFromInt(CCL_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x18, @sizeOf(Ccl));
}

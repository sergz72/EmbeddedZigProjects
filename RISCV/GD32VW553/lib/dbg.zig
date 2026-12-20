const DBG_BASE = 0xE0044000;

pub const DbgCtl0 = bitpack struct(u32) {
    slp_hold: bool = false,
    dslp_hold: bool = false,
    stb_hold: bool = false,
    reserved0: u29 = 0,
};

pub const DbgCtl1 = bitpack struct(u32) {
    timer1_hold: bool = false,
    timer2_hold: bool = false,
    reserved0: u2 = 0,
    timer5_hold: bool = false,
    reserved1: u5 = 0,
    rtc_hold: bool = false,
    wwdgt_hold: bool = false,
    fwdgt_hold: bool = false,
    reserved2: u8 = 0,
    i2c0_hold: bool = false,
    i2c1_hold: bool = false,
    reserved3: u9 = 0,
};

pub const DbgCtl2 = bitpack struct(u32) {
    timer0_hold: bool = false,
    reserved0: u22 = 0,
    timer15_hold: bool = false,
    timer16_hold: bool = false,
    reserved1: u7 = 0,
};

pub const Dbg = extern struct {
    id: u32,
    ctl0: DbgCtl0,
    ctl1: DbgCtl1,
    ctl2: DbgCtl2,
};

pub const dbg: *volatile Dbg = @ptrFromInt(DBG_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x10, @sizeOf(Dbg));
}

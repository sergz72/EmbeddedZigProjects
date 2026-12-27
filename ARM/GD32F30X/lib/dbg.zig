const DBG_BASE = 0xE0042000;

pub const DbgCtl0 = bitpack struct(u32) {
    slp_hold: bool = false,
    dslp_hold: bool = false,
    stb_hold: bool = false,
    reserved0: u2 = 0,
    trace_ioen: bool = false,
    trace_mode: u2 = 0,
    wwdgt_hold: bool = false,
    fwdgt_hold: bool = false,
    timer0_hold: bool = false,
    timer1_hold: bool = false,
    timer2_hold: bool = false,
    timer3_hold: bool = false,
    can0_hold: bool = false,
    i2c0_hold: bool = false,
    i2c1_hold: bool = false,
    timer4_hold: bool = false,
    timer5_hold: bool = false,
    timer6_hold: bool = false,
    timer7_hold: bool = false,
    can1_hold: bool = false,
    reserved1: u3 = 0,
    timer11_hold: bool = false,
    timer12_hold: bool = false,
    timer13_hold: bool = false,
    timer8_hold: bool = false,
    timer9_hold: bool = false,
    timer10_hold: bool = false,
    reserved2: u1 = 0,
};

pub const Dbg = extern struct {
    id: u32,
    ctl0: DbgCtl0,
};

pub const dbg: *volatile Dbg = @ptrFromInt(DBG_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x8, @sizeOf(Dbg));
}

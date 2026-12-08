const DBGMCU_BASE = 0x5C001000;

pub const DbgmcuIdc = bitpack struct(u32) {
    dev_id: u12,
    reserved0: u4,
    rev_id: u16,
};

pub const DbgmcuCr = bitpack struct(u32) {
    dbgslpd1: bool = false,
    dbgstpd1: bool = false,
    dbgstbd1: bool = false,
    dbgslpd2: bool = false,
    dbgstpd2: bool = false,
    dbgstbd2: bool = false,
    reserved0: u1 = 0,
    dbgstpd3: bool = false,
    dbgstbd3: bool = false,
    reserved1: u11 = 0,
    traceclken: bool = false,
    d1dbgcken: bool = false,
    d3dbgcken: bool = false,
    reserved2: u5 = 0,
    trgoen: bool = false,
    reserved3: u3 = 0,
};

pub const DbgmcuApb3fz = bitpack struct(u32) {
    reserved0: u6 = 0,
    wwdg1: bool = false,
    reserved1: u25 = 0,
};

pub const DbgmcuApb1lfz = bitpack struct(u32) {
    dbg_tim2: bool = false,
    dbg_tim3: bool = false,
    dbg_tim4: bool = false,
    dbg_tim5: bool = false,
    dbg_tim6: bool = false,
    dbg_tim7: bool = false,
    dbg_tim12: bool = false,
    dbg_tim13: bool = false,
    dbg_tim14: bool = false,
    dbg_lptim1: bool = false,
    reserved0: u1 = 0,
    dbg_wwdg2: bool = false,
    reserved1: u9 = 0,
    dbg_i2c1: bool = false,
    dbg_i2c2: bool = false,
    dbg_i2c3: bool = false,
    reserved2: u8 = 0,
};

pub const DbgmcuApb2fz = bitpack struct(u32) {
    dbg_tim1: bool = false,
    dbg_tim8: bool = false,
    reserved0: u14 = 0,
    dbg_tim15: bool = false,
    dbg_tim16: bool = false,
    dbg_tim17: bool = false,
    reserved1: u10 = 0,
    dbg_hrtim: bool = false,
    reserved2: u2 = 0,
};

pub const DbgmcuApb4fz = bitpack struct(u32) {
    reserved0: u7 = 0,
    dbg_i2c4: bool = false,
    reserved1: u1 = 0,
    dbg_lptim2: bool = false,
    dbg_lptim3: bool = false,
    dbg_lptim4: bool = false,
    dbg_lptim5: bool = false,
    reserved2: u3 = 0,
    dbg_rtc: bool = false,
    reserved3: u1 = 0,
    dbg_wdglsd1: bool = false,
    dbg_wdglsd2: bool = false,
    reserved4: u12 = 0,
};

pub const Dbgmcu = extern struct {
    idc: DbgmcuIdc,
    cr: DbgmcuCr,
    reserved0: [11]u32,
    apb3fz: [2]DbgmcuApb3fz,
    apb1lfz: [2]DbgmcuApb1lfz,
    reserved1: [2]u32,
    apb2fz: [2]DbgmcuApb2fz,
    apb4fz: [2]DbgmcuApb4fz,
};

pub const dbgmcu: *volatile Dbgmcu = @ptrFromInt(DBGMCU_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x5C, @sizeOf(Dbgmcu));
}

const GPIO_BASE = 0x60004000;

pub const GpioPinSyncBypass = enum(u2) {
    no_sync = 0,
    falling_edge = 1,
    rising_edge = 2,
};

pub const GpioPinIntType = enum(u3) {
    disabled = 0,
    rising_edge = 1,
    falling_edge = 2,
    any_edge = 3,
    low_level = 4,
    high_level = 5,
};

pub const GpioPin = bitpack struct(u32) {
    sync2_bypass: GpioPinSyncBypass = .no_sync,
    pad_driver: bool = false,
    sync1_bypass: GpioPinSyncBypass = .no_sync,
    reserved0: u2 = 0,
    int_type: GpioPinIntType = .disabled,
    wakeup_enable: bool = false,
    config: u2 = 0,
    cpu_int_ena: bool = false,
    cpu_nmi_ena: bool = false,
    reserved1: u17 = 0,
};

pub const GpioFuncInSelCfg = bitpack struct(u32) {
    in_sel: u5 = 0,
    in_inv_sel: bool = false,
    sel: bool = false,
    reserved0: u25 = 0,
};

pub const GpioFuncOutSelCfg = bitpack struct(u32) {
    out_sel: u8 = 128,
    inv_sel: bool = false,
    oen_sel: bool = false,
    oen_inv_sel: bool = false,
    reserved0: u21 = 0,
};

pub const GpioClockGate = bitpack struct(u32) {
    clk_en: bool = true,
    reserved0: u31 = 0,
};

pub const GpioRegDate = bitpack struct(u32) {
    reg_date: u28 = 33579312,
    reserved0: u4 = 0,
};

pub const Gpio = extern struct {
    bt_select: u32,
    out: u32,
    out_w1ts: u32,
    out_w1tc: u32,
    reserved0: [4]u32,
    enable: u32,
    enable_w1ts: u32,
    enable_w1tc: u32,
    reserved1: [3]u32,
    strap: u32,
    in: u32,
    reserved2: u32,
    status: u32,
    status_w1ts: u32,
    status_w1tc: u32,
    reserved3: [3]u32,
    //5C
    pcpu_int: u32,
    reserved4: [5]u32,
    //74
    pins: [22]GpioPin,
    reserved5: [32]u32,
    //14C
    status_next: u32,
    reserved6: u32,
    //154
    func_in: [128]GpioFuncInSelCfg,
    reserved7: [128]u32,
    //554
    func_out: [22]GpioFuncOutSelCfg,
    reserved8: [32]u32,
    //62C
    gate: GpioClockGate,
    reserved9: [51]u32,
    //6FC
    date: GpioRegDate,
};

pub const gpio: *volatile Gpio = @ptrFromInt(GPIO_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x700, @sizeOf(Gpio));
}

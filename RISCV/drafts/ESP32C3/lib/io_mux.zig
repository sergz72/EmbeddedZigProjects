const IO_MUX_BASE = 0x60009000;

pub const IoMuxPinCtrl = bitpack struct(u32) {
    clk_out1: u4 = 15,
    clk_out2: u4 = 15,
    clk_out3: u4 = 7,
    reserved0: u20 = 0,
};

pub const IoMuxGpio = bitpack struct(u32) {
    mcu_oe: bool = false,
    slp_sel: bool = false,
    mcu_wpd: bool = false,
    mcu_wpu: bool = false,
    mcu_ie: bool = false,
    mcu_drv: u2 = 0,
    fun_wpd: bool = false,
    fun_wpu: bool = true,
    fun_ie: bool = true,
    fun_drv: u2 = 2,
    mcu_sel: u3 = 0,
    filter_en: bool = false,
    reserved1: u16 = 0,
};

pub const IoMuxDate = bitpack struct(u32) {
    reg_date: u28 = 33579088,
    reserved0: u4 = 0,
};

pub const IoMux = extern struct {
    ctrl: IoMuxPinCtrl,
    gpio: [22]IoMuxGpio,
    reserved0: [40]u32,
    date: IoMuxDate,
};

pub const iomux: *volatile IoMux = @ptrFromInt(IO_MUX_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x100, @sizeOf(IoMux));
}

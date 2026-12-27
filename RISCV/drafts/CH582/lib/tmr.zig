const TMR0_BASE = 0x40002000;
const TMR1_BASE = 0x40002400;
const TMR2_BASE = 0x40002800;
const TMR3_BASE = 0x40002C00;

pub const TmrCtrlMod = bitpack struct(u8) {
    mode_in: bool = false,
    all_clear: bool = true,
    count_en: bool = false,
    out_en: bool = false,
    out_polar_cap_count: bool = false,
    reserved0: u1 = 0,
    pwm_repeat_cap_edge: u2 = 0,
};

pub const TmrCtrlDma = bitpack struct(u8) {
    dma_enable: bool = false,
    reserved0: u1 = 0,
    dma_loop: bool = false,
    reserved1: u5 = 0,
};

pub const TmrInt = bitpack struct(u8) {
    cyc_end: bool = false,
    data_act: bool = false,
    fifo_hf: bool = false,
    dma_end: bool = false,
    fifo_ov: bool = false,
    reserved0: u3 = 0,
};

pub const Tmr = extern struct {
    ctrl_mod: TmrCtrlMod,
    ctrl_dma: TmrCtrlDma,
    inter_en: TmrInt,
    reserved0: [3]u8,
    int_flag: TmrInt,
    fifo_count: u8,
    count: u32,
    cnt_end: u32,
    fifo: u32,
    dma_now: u16,
    reserved1: [2]u8,
    dma_beg: u16,
    reserved2: [2]u8,
    dma_end: u16,
};

pub const tmr0: *volatile Tmr = @ptrFromInt(TMR0_BASE);
pub const tmr1: *volatile Tmr = @ptrFromInt(TMR1_BASE);
pub const tmr2: *volatile Tmr = @ptrFromInt(TMR2_BASE);
pub const tmr3: *volatile Tmr = @ptrFromInt(TMR3_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x20, @sizeOf(Tmr));
}

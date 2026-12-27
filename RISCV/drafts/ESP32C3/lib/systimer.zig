const SYSTIMER_BASE = 0x60023000;

pub const SystimerConf = bitpack struct(u32) {
    systimer_clk_fo: bool = false,
    reserved0: u21 = 280,
    target2_work_en: bool = false,
    target1_work_en: bool = false,
    target0_work_en: bool = false,
    timer_unit1_core1_stall_en: bool = true,
    timer_unit1_core0_stall_en: bool = true,
    timer_unit0_core1_stall_en: bool = false,
    timer_unit0_core0_stall_en: bool = false,
    timer_unit1_work_en: bool = false,
    timer_unit0_work_en: bool = true,
    clk_en: bool = false,
};

pub const SystimerUnitOp = bitpack struct(u32) {
    reserved0: u29 = 0,
    timer_unit_value_valid: bool = false,
    timer_unit_update: bool = false,
    reserved1: u1 = 0,
};

pub const SystimerTargetConf = bitpack struct(u32) {
    target_period: u26 = 0,
    reserved0: u4 = 0,
    target_period_mode: bool = false,
    target_timer_unit_sel: bool = false,
};

pub const SystimerLoad = bitpack struct(u32) {
    load: bool = false,
    reserved0: u31 = 0,
};

pub const SystimerInt = bitpack struct(u32) {
    target0_int: bool = false,
    target1_int: bool = false,
    target2_int: bool = false,
    reserved0: u29 = 0,
};

pub const SystimerUnitLoad = extern struct {
    hi: SystimerLoad,
    lo: SystimerLoad,
};

pub const SystimerValue = extern struct {
    hi: u32,
    lo: u32,
};

pub const Systimer = extern struct {
    conf: SystimerConf,
    op: [2]SystimerUnitOp,
    load: [2]SystimerValue,
    target: [3]SystimerValue,
    target_conf: [3]SystimerTargetConf,
    value: [2]SystimerValue,
    comp_load: [3]SystimerLoad,
    unit_load: [2]SystimerLoad,
    ena: SystimerInt,
    raw: SystimerInt,
    clr: SystimerInt,
    st: SystimerInt,
    reserved0: [34]u32,
    date: u32,
};

pub fn delayms(ms: usize) void {
    _ = ms;
    //todo
}

pub const systimer: *volatile Systimer = @ptrFromInt(SYSTIMER_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x100, @sizeOf(Systimer));
}

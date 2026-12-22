const SYSCFG_BASE = 0x40013800;

pub const SyscfgBootMode = enum(u2) {
    main_flash = 0,
    system_memory = 1,
    main_flash2 = 2,
    sram = 3,
};

pub const SyscfgCfg0 = bitpack struct(u32) {
    boot_mode: SyscfgBootMode,
    reserved0: u30,
};

pub const SyscfgExtiss0 = bitpack struct(u32) {
    exti0_ss: u4 = 0,
    exti1_ss: u4 = 0,
    exti2_ss: u4 = 0,
    exti3_ss: u4 = 0,
    reserved0: u16 = 0,
};

pub const SyscfgExtiss1 = bitpack struct(u32) {
    exti4_ss: u4 = 0,
    exti5_ss: u4 = 0,
    exti6_ss: u4 = 0,
    exti7_ss: u4 = 0,
    reserved0: u16 = 0,
};

pub const SyscfgExtiss2 = bitpack struct(u32) {
    exti8_ss: u4 = 0,
    exti9_ss: u4 = 0,
    exti10_ss: u4 = 0,
    exti11_ss: u4 = 0,
    reserved0: u16 = 0,
};

pub const SyscfgExtiss3 = bitpack struct(u32) {
    exti12_ss: u4 = 0,
    exti13_ss: u4 = 0,
    exti14_ss: u4 = 0,
    exti15_ss: u4 = 0,
    reserved0: u16 = 0,
};

pub const SyscfgCpsctl = bitpack struct(u32) {
    cps_en: bool = false,
    reserved0: u7 = 0,
    cps_rdy: bool = false,
    reserved1: u23 = 0,
};

pub const SyscfgCfg1 = bitpack struct(u32) {
    reserved0: u2 = 0,
    lvd_lock: bool = false,
    reserved1: u29 = 0,
};

pub const SyscfgScfg = bitpack struct(u32) {
    sownsel: bool = true,
    reserved0: u31 = 0,
};

pub const SyscfgTimercfg = bitpack struct(u32) {
    tscfg0: u4 = 0,
    tscfg1: u4 = 0,
    tscfg2: u4 = 0,
    tscfg3: u4 = 0,
    tscfg4: u4 = 0,
    tscfg5: u4 = 0,
    tscfg6: u4 = 0,
    tscfg7: u4 = 0,
};

pub const Syscfg = extern struct {
    cfg0: SyscfgCfg0,
    reserved0: u32,
    extiss0: SyscfgExtiss0,
    extiss1: SyscfgExtiss1,
    extiss2: SyscfgExtiss2,
    extiss3: SyscfgExtiss3,
    reserved1: [2]u32,
    cpsctl: SyscfgCpsctl,
    reserved2: [12]u32,
    cfg1: SyscfgCfg1,
    reserved3: [4]u32,
    scfg: SyscfgScfg,
    reserved4: [37]u32,
    timer0cfg: SyscfgTimercfg,
    timer1cfg: SyscfgTimercfg,
    timer2cfg: SyscfgTimercfg,
};

pub const syscfg: *volatile Syscfg = @ptrFromInt(SYSCFG_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x10C, @sizeOf(Syscfg));
}

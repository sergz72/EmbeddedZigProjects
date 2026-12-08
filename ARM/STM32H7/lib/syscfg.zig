const SYSCFG_BASE = 0x58000400;

pub const SyscfgEpis = enum(u3) {
    mii = 0,
    rmii = 4
};

pub const SyscfgPmcr = bitpack struct(u32) {
    i2c1fmp: bool = false,
    i2c2fmp: bool = false,
    i2c3fmp: bool = false,
    i2c4fmp: bool = false,
    pb6fmp: bool = false,
    pb7fmp: bool = false,
    pb8fmp: bool = false,
    pb9fmp: bool = false,
    booste: bool = false,
    boostvddsel: bool = false,
    reserved0: u11 = 0,
    epis: SyscfgEpis = .mii,
    pa0so: bool = false,
    pa1so: bool = false,
    pc2so: bool = false,
    pc3so: bool = false,
    reserved1: u4 = 0,
};

pub const SyscfgPort = enum(u4) {
    A = 0,
    B = 1,
    C = 2,
    D = 3,
    E = 4,
    F = 5,
    G = 6,
    H = 7,
    I = 8,
    J = 9,
    K = 10,
};

pub const SyscfgExticr1 = bitpack struct(u32) {
    exti0: SyscfgPort = .A,
    exti1: SyscfgPort = .A,
    exti2: SyscfgPort = .A,
    exti3: SyscfgPort = .A,
    reserved0: u16 = 0,
};

pub const SyscfgExticr2 = bitpack struct(u32) {
    exti4: SyscfgPort = .A,
    exti5: SyscfgPort = .A,
    exti6: SyscfgPort = .A,
    exti7: SyscfgPort = .A,
    reserved0: u16 = 0,
};

pub const SyscfgExticr3 = bitpack struct(u32) {
    exti8: SyscfgPort = .A,
    exti9: SyscfgPort = .A,
    exti10: SyscfgPort = .A,
    exti11: SyscfgPort = .A,
    reserved0: u16 = 0,
};

pub const SyscfgExticr4 = bitpack struct(u32) {
    exti12: SyscfgPort = .A,
    exti13: SyscfgPort = .A,
    exti14: SyscfgPort = .A,
    exti15: SyscfgPort = .A,
    reserved0: u16 = 0,
};

pub const SyscfgCfgr = bitpack struct(u32) {
    cm4l: bool = false,
    reserved0: u1 = 0,
    pvdl: bool = false,
    flashl: bool = false,
    reserved1: u2 = 0,
    cm7l: bool = false,
    bkraml: bool = false,
    reserved2: u1 = 0,
    sram4l: bool = false,
    sram3l: bool = false,
    sram2l: bool = false,
    sram1l: bool = false,
    dtcml: bool = false,
    itcml: bool = false,
    axisraml: bool = false,
    reserved3: u16 = 0,
};

pub const SyscfgCccsr = bitpack struct(u32) {
    en: bool = false,
    cs: bool = false,
    reserved0: u6 = 0,
    ready: bool = false,
    reserved1: u7 = 0,
    hslv: bool = false,
    reserved2: u15 = 0,
};

pub const SyscfgCcvr = bitpack struct(u32) {
    ncv: u4,
    pcv: u4,
    reserved0: u24,
};

pub const SyscfgCccr = bitpack struct(u32) {
    ncc: u4 = 0,
    pcc: u4 = 0,
    reserved0: u24 = 0,
};

pub const SyscfgPwrcr = bitpack struct(u32) {
    oden: bool = false,
    reserved0: u31 = 0,
};

pub const SyscfgPkgr = bitpack struct(u32) {
    pkg: u4,
    reserved0: u28,
};

pub const SyscfgUr0 = bitpack struct(u32) {
    bks: bool,
    reserved0: u15,
    rdp: u8,
    reserved1: u8,
};

pub const SyscfgUr1 = bitpack struct(u32) {
    bcm4: bool = false,
    reserved0: u15 = 0,
    bcm7: bool = false,
    reserved1: u15 = 0,
};

pub const SyscfgUr2 = bitpack struct(u32) {
    borh: u2 = 0,
    reserved0: u14 = 0,
    bcm7_add0: u16 = 0,
};

pub const SyscfgUr3 = bitpack struct(u32) {
    bcm4_add1: u16 = 0,
    bcm7_add1: u16 = 0,
};

pub const SyscfgUr4 = bitpack struct(u32) {
    bcm4_add1: u16 = 0,
    mepad_1: bool = false,
    reserved0: u15 = 0,
};

pub const SyscfgUr5 = bitpack struct(u32) {
    mesad_1: bool,
    reserved0: u15,
    wrps_1: u8,
    reserved1: u8,
};

pub const SyscfgUr6 = bitpack struct(u32) {
    pa_beg_1: u12,
    reserved0: u4,
    pa_end_1: u12,
    reserved1: u4,
};

pub const SyscfgUr7 = bitpack struct(u32) {
    sa_beg_1: u12,
    reserved0: u4,
    sa_end_1: u12,
    reserved1: u4,
};

pub const SyscfgUr8 = bitpack struct(u32) {
    mepad_2: bool,
    reserved0: u15,
    mesad_2: bool,
    reserved1: u15,
};

pub const SyscfgUr9 = bitpack struct(u32) {
    wrps_2: u8,
    reserved0: u8,
    pa_beg_2: u12,
    reserved1: u4,
};

pub const SyscfgUr10 = bitpack struct(u32) {
    pa_end_2: u12,
    reserved0: u4,
    sa_beg_2: u12,
    reserved1: u4,
};

pub const SyscfgUr11 = bitpack struct(u32) {
    sa_end_2: u12,
    reserved0: u4,
    iwdg1m: bool,
    reserved1: u15,
};

pub const SyscfgUr12 = bitpack struct(u32) {
    iwdg2m: bool,
    reserved0: u15,
    secure: bool,
    reserved1: u15,
};

pub const SyscfgUr13 = bitpack struct(u32) {
    sdrs: u2,
    reserved0: u14,
    d1sbrst: bool,
    reserved1: u15,
};

pub const SyscfgUr14 = bitpack struct(u32) {
    d1stprst: bool = false,
    reserved0: u15 = 0,
    d2sbrst: bool = false,
    reserved1: u15 = 0,
};

pub const SyscfgUr15 = bitpack struct(u32) {
    d2stprst: bool = false,
    reserved0: u15 = 0,
    fziwdgstb: bool = false,
    reserved1: u15 = 0,
};

pub const SyscfgUr16 = bitpack struct(u32) {
    fziwdgstp: bool,
    reserved0: u15,
    pkp: bool,
    reserved1: u15,
};

pub const SyscfgUr17 = bitpack struct(u32) {
    io_hslv: bool,
    reserved0: u31,
};

pub const Syscfg = extern struct {
    reserved0: u32,
    pmcr: SyscfgPmcr,
    exticr1: SyscfgExticr1,
    exticr2: SyscfgExticr2,
    exticr3: SyscfgExticr3,
    exticr4: SyscfgExticr4,
    cfgr: SyscfgCfgr,
    reserved1: u32,
    cccsr: SyscfgCccsr,
    ccvr: SyscfgCcvr,
    cccr: SyscfgCccr,
    pwrcr: SyscfgPwrcr,
    reserved2: [61]u32,
    pkgr: SyscfgPkgr,
    reserved3: [118]u32,
    ur0: SyscfgUr0,
    ur1: SyscfgUr1,
    ur2: SyscfgUr2,
    ur3: SyscfgUr3,
    ur4: SyscfgUr4,
    ur5: SyscfgUr5,
    ur6: SyscfgUr6,
    ur7: SyscfgUr7,
    ur8: SyscfgUr8,
    ur9: SyscfgUr9,
    ur10: SyscfgUr10,
    ur11: SyscfgUr11,
    ur12: SyscfgUr12,
    ur13: SyscfgUr13,
    ur14: SyscfgUr14,
    ur15: SyscfgUr15,
    ur16: SyscfgUr16,
    ur17: SyscfgUr17,
};

pub const syscfg: *volatile Syscfg = @ptrFromInt(SYSCFG_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x348, @sizeOf(Syscfg));
}

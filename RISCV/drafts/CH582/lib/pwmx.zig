const PWMX_BASE = 0x40005000;

pub const PwmxConfig = bitpack struct(u8) {
    cycle_sel: bool = false,
    stag_st: bool = false,
    cyc_mod: u2 = 0,
    pwm4_5_stag_en: bool,
    pwm6_7_stag_en: bool,
    pwm8_9_stag_en: bool,
    pwm10_11_stag_en: bool,
};

pub const PwmxIntCtrl = bitpack struct(u8) {
    ie_cyc: bool = false,
    cyc_pre: bool = false,
    reserved0: u5 = 0,
    if_cyc: bool = false,
};

pub const Pwmx = extern struct {
    out_en: u8,
    polar: u8,
    config: PwmxConfig,
    clock_div: u8,
    data: [8]u8,
    int_ctrl: PwmxIntCtrl,
};

pub const pwmx: *volatile Pwmx = @ptrFromInt(PWMX_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x0D, @sizeOf(Pwmx));
}

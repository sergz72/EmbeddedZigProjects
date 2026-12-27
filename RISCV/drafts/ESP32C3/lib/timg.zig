const TIMG0_BASE = 0x6001F000;
const TIMG1_BASE = 0x60020000;

pub const TimgT0config = bitpack struct(u32) {
    reserved0: u9 = 16,
    use_xtal: bool = false,
    alarm_en: bool = false,
    reserved1: u1 = 0,
    divcnt_rst: bool = false,
    divider: u16 = 1,
    autoreload: bool = true,
    increase: bool = true,
    en: bool = false,
};

pub const TimgT0update = bitpack struct(u32) {
    reserved0: u31 = 0,
    update: bool = false,
};

pub const TimgWdtconfig0 = bitpack struct(u32) {
    reserved0: u12 = 76,
    wdt_appcpu_reset_en: bool = false,
    wdt_procpu_reset_en: bool = false,
    wdt_flashboot_mod_en: bool = true,
    wdt_sys_reset_length: u3 = 1,
    wdt_cpu_reset_length: u3 = 1,
    wdt_use_xtal: bool = false,
    wdt_conf_update_en: bool = false,
    wdt_stg3: u2 = 0,
    wdt_stg2: u2 = 0,
    wdt_stg1: u2 = 0,
    wdt_stg0: u2 = 0,
    wdt_en: bool = false,
};

pub const TimgWdtconfig1 = bitpack struct(u32) {
    wdt_divcnt_rst: bool = false,
    reserved0: u15 = 1,
    wdt_clk_prescale: u16 = 1,
};

pub const TimgRtccalicfg = bitpack struct(u32) {
    reserved0: u12 = 19,
    rtc_cali_start_cycling: bool = true,
    rtc_cali_clk_sel: u2 = 1,
    rtc_cali_rdy: bool = false,
    rtc_cali_max: u15 = 1,
    rtc_cali_start: bool = false,
};

pub const TimgRtccalicfg1 = bitpack struct(u32) {
    rtc_cali_cycling_data_vld: bool = false,
    reserved0: u6 = 0,
    rtc_cali_value: u25 = 0,
};

pub const TimgIntEnaTimers = bitpack struct(u32) {
    t0_int_ena: bool = false,
    wdt_int_ena: bool = false,
    reserved0: u30 = 0,
};

pub const TimgIntRawTimers = bitpack struct(u32) {
    t0_int_raw: bool = false,
    wdt_int_raw: bool = false,
    reserved0: u30 = 0,
};

pub const TimgIntStTimers = bitpack struct(u32) {
    t0_int_st: bool = false,
    wdt_int_st: bool = false,
    reserved0: u30 = 0,
};

pub const TimgIntClrTimers = bitpack struct(u32) {
    t0_int_clr: bool = false,
    wdt_int_clr: bool = false,
    reserved0: u30 = 0,
};

pub const TimgRtccalicfg2 = bitpack struct(u32) {
    rtc_cali_timeout: bool = false,
    reserved0: u2 = 3,
    rtc_cali_timeout_rst_cnt: u4 = 3,
    rtc_cali_timeout_thres: u25 = 33554431,
};

pub const TimgNtimgDate = bitpack struct(u32) {
    ntimgs_date: u28 = 33579409,
    reserved0: u4 = 0,
};

pub const TimgRegclk = bitpack struct(u32) {
    reserved0: u29 = 3,
    wdt_clk_is_active: bool = true,
    timer_clk_is_active: bool = true,
    clk_en: bool = false,
};

pub const Timg = extern struct {
    t0config: TimgT0config,
    t0lo: u32,
    t0hi: u32,
    t0update: TimgT0update,
    t0alarmlo: u32,
    t0alarmhi: u32,
    t0loadlo: u32,
    t0loadhi: u32,
    t0load: u32,
    reserved0: [9]u32,
    wdtconfig0: TimgWdtconfig0,
    wdtconfig1: TimgWdtconfig1,
    wdtconfig2: u32,
    wdtconfig3: u32,
    wdtconfig4: u32,
    wdtconfig5: u32,
    wdtfeed: u32,
    wdtwprotect: u32,
    rtccalicfg: TimgRtccalicfg,
    rtccalicfg1: TimgRtccalicfg1,
    ena: TimgIntEnaTimers,
    raw: TimgIntRawTimers,
    st: TimgIntStTimers,
    clr: TimgIntClrTimers,
    rtccalicfg2: TimgRtccalicfg2,
    reserved1: [29]u32,
    date: TimgNtimgDate,
    regclk: TimgRegclk,
};

pub const timg0: *volatile Timg = @ptrFromInt(TIMG0_BASE);
pub const timg1: *volatile Timg = @ptrFromInt(TIMG1_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x100, @sizeOf(Timg));
}

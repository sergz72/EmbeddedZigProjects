const SYS_BASE = 0x40001000;

pub const SysClkSysCfg = bitpack struct(u16) {
    pll_div: u5 = 5,
    reserved0: u1 = 0,
    sys_mod: u2 = 0,
    reserved1: u8 = 0,
};

pub const SysHfckPwrCtrl = bitpack struct(u8) {
    reserved0: u2 = 0,
    xt32m_pon: bool = true,
    xt32m_keep: bool = false,
    pll_pon: bool = true,
    reserved1: u3 = 0,
};

pub const SysSlpClkOff0 = bitpack struct(u8) {
    tmr0: bool = false,
    tmr1: bool = false,
    tmr2: bool = false,
    tmr3: bool = false,
    uart0: bool = false,
    uart1: bool = false,
    uart2: bool = false,
    uart3: bool = false,
};

pub const SysSlpClkOff1 = bitpack struct(u8) {
    spi0: bool = false,
    spi1: bool = false,
    pwmx: bool = false,
    i2c: bool = false,
    usb: bool = false,
    reserved0: u2 = 0,
    ble: bool = false,
};

pub const SysSlpWakeCtrl = bitpack struct(u8) {
    usb_wake: bool = false,
    usb2_wake: bool = false,
    reserved0: u1 = 0,
    rtc_wake: bool = false,
    gpio_wake: bool = false,
    bat_wake: bool = true,
    wake_ev_mode: bool = false,
    reserved1: u1 = 0,
};

pub const SysSlpPowerCtrl = bitpack struct(u8) {
    wake_dly_mod: u2 = 0,
    reserved0: u2 = 0,
    clk_ramx: bool = false,
    clk_ram2k: bool = false,
    ram_ret_lv: bool = false,
    reserved1: u1 = 0,
};

pub const SysPinAlternate = bitpack struct(u16) {
    tmr0: bool = false,
    tmr1: bool = false,
    tmr2: bool = false,
    tmr3: bool = false,
    uart0: bool = false,
    uart1: bool = false,
    uart2: bool = false,
    uart3: bool = false,
    spi0: bool = false,
    reserved0: u1 = 0,
    pwmx: bool = false,
    i2c: bool = false,
    modem: bool = false,
    intx: bool = false,
    u0_inv: bool = false,
    rf_ant_sw_en: bool = false,
};

pub const SysPinAnalogIe = bitpack struct(u16) {
    adc8_9_ie: bool = false,
    adc6_7_ie: bool = false,
    adc10_ie: bool = false,
    adc11_ie: bool = false,
    usb2_dp_pu: bool = false,
    usb2_ie: bool = false,
    usb_dp_pu: bool = false,
    usb_ie: bool = false,
    reserved0: u1 = 0,
    adc0_ie: bool = false,
    adc1_ie: bool = false,
    adc12_ie: bool = false,
    adc13_ie: bool = false,
    xt32k_ie: bool = false,
    adc2_3_ie: bool = false,
    adc4_5_ie: bool = false,
};

pub const SysPowerPlan = bitpack struct(u16) {
    xrom: bool = true,
    ram2k: bool = true,
    core: bool = true,
    extend: bool = true,
    ram30k: bool = true,
    reserved0: u2 = 2,
    sys_en: bool = true,
    reserved1: u1 = 1,
    dcdc_en: bool = false,
    dcdc_pre: bool = false,
    must_0010: u4 = 2,
    plan_en: bool = false,
};

pub const SysAuxPowerAdj = bitpack struct(u8) {
    ulpldo_adj: u3 = 0,
    reserved0: u4 = 0,
    dcdc_charge: bool = false,
};

pub const SysBatDetCtrl = bitpack struct(u8) {
    bat_det_en_bat_low_vthx: bool = false,
    bat_mon_en: bool = false,
    bat_lower_ie: bool = false,
    bat_low_ie: bool = false,
    reserved0: u4 = 0,
};

pub const SysBatDetCfg = bitpack struct(u8) {
    bat_low_vth: u2 = 1,
    reserved0: u6 = 0,
};

pub const SysBatStatus = bitpack struct(u8) {
    bat_stat_lower: bool,
    bat_stat_low: bool,
    reserved0: u6,
};

pub const SysInt32kTune = bitpack struct(u16) {
    int32k_tune: u13 = 4113,
    reserved0: u3 = 0,
};

pub const SysXt32kTune = bitpack struct(u8) {
    xt32k_i_tune: u2 = 3,
    reserved0: u2 = 0,
    xt32k_c_load: u4 = 12,
};

pub const SysCk32kConfig = bitpack struct(u8) {
    xt32k_pon: bool,
    int32k_pon: bool,
    osc32k_xt: bool,
    osc32k_filt: bool,
    reserved0: u3 = 2,
    pin32k: bool = false,
};

pub const SysRtcFlagCtrl = bitpack struct(u8) {
    reserved0: u4 = 0,
    tmr_clr: bool = true,
    trig_clr: bool = true,
    tmr_flag: bool = false,
    trig_flag: bool = false,
};

pub const SysRtcModeCtrl = bitpack struct(u8) {
    tmr_mode: u3 = 2,
    ignore_b0: bool = false,
    tmr_en: bool = false,
    trig_en: bool = false,
    load_lo: bool = false,
    load_hi: bool = false,
};

pub const SysSafeAccessSigFields = bitpack struct(u8) {
    acc_mode: u2 = 0,
    reserved0: u1 = 0,
    acc_act: bool = false,
    acc_timer: u3 = 0,
    reserved1: u1 = 0,
};

pub const SysSafeAccessSig = extern union {
    sig: u8,
    fields: SysSafeAccessSigFields,
};

pub const SysResetStatusGlobRomCfg = bitpack struct(u8) {
    reset_flag: u3 = 1,
    reserved0: u1 = 0,
    rom_code_ofs: bool = false,
    rom_ctrl_en: bool = false,
    rom_data_we: bool = false,
    rom_code_we: bool = false,
};

pub const SysGlobCfgInfo = bitpack struct(u8) {
    cfg_rom_read: bool,
    reserved0: u1,
    cfg_reset_en: bool,
    cfg_boot_en: bool,
    cfg_debug_en: bool,
    boot_loader: bool,
    reserved1: u2,
};

pub const SysRstWdogCtrl = bitpack struct(u8) {
    software_reset: bool = false,
    wdog_rst_en: bool = false,
    wdog_int_en: bool = false,
    reserved0: u1 = 0,
    wdog_int_flag: bool = false,
    reserved1: u3 = 0,
};

pub const SysPllConfig = bitpack struct(u8) {
    pll_cfg_dat: u7 = 74,
    flash_io_mod: bool = false,
};

pub const SysXt32mTune = bitpack struct(u8) {
    xt32m_i_bias: u2 = 2,
    reserved0: u2 = 0,
    xt32m_c_load: u3 = 3,
    reserved1: u1 = 0,
};

pub const SysOscCalCnt = bitpack struct(u16) {
    osc_cal_cnt: u14,
    osc_cal_ov_clr: bool,
    osc_cal_if: bool,
};

pub const SysOscCalCtrl = bitpack struct(u8) {
    osc_cnt_total: u3 = 1,
    osc_cnt_halt: bool = true,
    osc_cal_ie: bool = false,
    osc_cnt_en: bool = false,
    osc_cnt_end: bool = false,
    reserved0: u1 = 0,
};

pub const SysTkeyCount = bitpack struct(u8) {
    tkey_charg_cnt: u5 = 0,
    tkey_disch_cnt: u3 = 0,
};

pub const SysTkeyConvert = bitpack struct(u8) {
    tkey_start: bool = false,
    reserved0: u7 = 0,
};

pub const SysTkeyCfg = bitpack struct(u8) {
    tkey_pwr_on: bool = false,
    tkey_current: bool = false,
    tkey_drv_en: bool = false,
    tkey_pga_adj: bool = false,
    reserved0: u4 = 0,
};

pub const SysAdcChannel = bitpack struct(u8) {
    adc_ch_inx: u4 = 15,
    reserved0: u4 = 0,
};

pub const SysAdcCfg = bitpack struct(u8) {
    power_on: bool = false,
    buf_en: bool = false,
    diff_en: bool = false,
    ofs_test: bool = false,
    pga_gain: u2 = 2,
    clk_div: u2 = 2,
};

pub const SysAdcConvert = bitpack struct(u8) {
    start: bool = false,
    reserved0: u6 = 0,
    eoc_x: bool = false,
};

pub const SysTemSensor = bitpack struct(u8) {
    reserved0: u7 = 0,
    tem_sen_pwr_on: bool = false,
};

pub const SysAdcIntFlag = bitpack struct(u8) {
    reserved0: u7,
    if_eoc: bool,
};

pub const SysAdcCtrlDma = bitpack struct(u8) {
    dma_enable: bool = false,
    reserved0: u1 = 0,
    dma_loop: bool = false,
    ie_dma_end: bool = false,
    ie_eoc: bool = false,
    reserved1: u1 = 0,
    cont_en: bool = false,
    auto_en: bool = false,
};

pub const SysAdcDmaIf = bitpack struct(u8) {
    reserved0: u3 = 0,
    if_dma_end: bool = false,
    if_end_adc: bool = false,
    reserved1: u3 = 0,
};

pub const SysPa = bitpack struct(u32) {
    pa0: u8 = 0,
    pa1: u8 = 0,
    reserved0: u16 = 0,
};

pub const SysPb = bitpack struct(u32) {
    pb0: u8 = 0,
    pb1: u8 = 0,
    pb2: u8 = 0,
    reserved0: u8 = 0,
};

pub const Sys = extern struct {
    reserved0: [2]u32,
    clk_sys_cfg: SysClkSysCfg,
    hfck_pwr_ctrl: SysHfckPwrCtrl,
    reserved1: u8,
    slp_clkoff0: SysSlpClkOff0,
    slp_clkoff1: SysSlpClkOff1,
    slp_wake_ctrl: SysSlpWakeCtrl,
    slp_power_ctrl: SysSlpPowerCtrl,
    reserved2: [8]u8,
    pin_alternate: SysPinAlternate,
    pin_analog_ie: SysPinAnalogIe,
    reserved3: [4]u8,
    power_plan: SysPowerPlan,
    aux_power_adj: SysAuxPowerAdj,
    reserved4: u8,
    bat_det_ctrl: SysBatDetCtrl,
    bat_det_cfg: SysBatDetCfg,
    bat_status: SysBatStatus,
    reserved5: [5]u8,
    int32k_tune: SysInt32kTune,
    xt32k_tune: SysXt32kTune,
    ck32k_config: SysCk32kConfig,
    rtc_flag_ctrl: SysRtcFlagCtrl,
    rtc_mode_ctrl: SysRtcModeCtrl,
    reserved6: [2]u8,
    rtc_trig: u32,
    rtc_cnt_32k: u16,
    rtc_cnt_2s: u16,
    rtc_cnt_day: u32,
    safe_access_sig: SysSafeAccessSig,
    chip_id: u8,
    safe_access_id: u8,
    wdog_count: u8,
    reset_status: SysResetStatusGlobRomCfg,
    glob_cfg_info: SysGlobCfgInfo,
    rst_wdog_ctrl: SysRstWdogCtrl,
    glob_reset_keep: u8,
    reserved7: [3]u8,
    pll_config: SysPllConfig,
    reserved8: [2]u8,
    xt32m_tune: SysXt32mTune,
    reserved9: u8,
    osc_cal_cnt: SysOscCalCnt,
    osc_cal_ov_cnt: u8,
    osc_cal_ctrl: SysOscCalCtrl,
    tkey_count: SysTkeyCount,
    reserved10: u8,
    tkey_convert: SysTkeyConvert,
    tkey_cfg: SysTkeyCfg,
    adc_channel: SysAdcChannel,
    adc_cfg: SysAdcCfg,
    adc_convert: SysAdcConvert,
    tem_sensor: SysTemSensor,
    adc_data: u16,
    adc_int_flag: SysAdcIntFlag,
    reserved11: u8,
    adc_dma_ctrl: u8,
    adc_ctrl_dma: SysAdcCtrlDma,
    adc_dma_if: SysAdcDmaIf,
    adc_auto_cycle: u8,
    adc_dma_now: u32,
    adc_dma_beg: u32,
    adc_dma_end: u32,
    reserved14: [8]u32,
    pa_int_en: u16,
    pb_int_en: u16,
    pa_int_mode: u16,
    pb_int_mode: u16,
    reserved15: u32,
    pa_int_if: u16,
    pb_int_if: u16,
    pa_dir: SysPa,
    pa_pin: SysPa,
    pa_out: SysPa,
    pa_clr: SysPa,
    pa_pu: SysPa,
    pa_pd_drv: SysPa,
    reserved16: [2]u32,
    pb_dir: SysPb,
    pb_pin: SysPb,
    pb_out: SysPb,
    pb_clr: SysPb,
    pb_pu: SysPb,
    pb_pd_drv: SysPb,
};

pub const sys: *volatile Sys = @ptrFromInt(SYS_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xD8, @sizeOf(Sys));
}

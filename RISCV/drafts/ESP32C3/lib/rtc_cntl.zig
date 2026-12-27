const RTC_CNTL_BASE = 0x60008000;

pub const RtcCntlOptions0 = bitpack struct(u32) {
    sw_stall_appcpu_c0: u2 = 0,
    sw_stall_procpu_c0: u2 = 0,
    sw_appcpu_rst: bool = false,
    sw_procpu_rst: bool = false,
    bb_i2c_force_pd: bool = false,
    bb_i2c_force_pu: bool = false,
    bbpll_i2c_force_pd: bool = false,
    bbpll_i2c_force_pu: bool = false,
    bbpll_force_pd: bool = false,
    bbpll_force_pu: bool = false,
    xtl_force_pd: bool = false,
    xtl_force_pu: bool = true,
    xtl_en_wait: u4 = 2,
    reserved0: u2 = 0,
    xtl_ext_ctr_sel: u3 = 0,
    xtl_force_iso: bool = false,
    pll_force_iso: bool = false,
    analog_force_iso: bool = false,
    xtl_force_noiso: bool = true,
    pll_force_noiso: bool = true,
    analog_force_noiso: bool = true,
    dg_wrap_force_rst: bool = false,
    dg_wrap_force_norst: bool = false,
    sw_sys_rst: bool = false,
};

pub const RtcCntlSlpTimer1 = bitpack struct(u32) {
    slp_val_hi: u16 = 0,
    main_timer_alarm_en: bool = false,
    reserved0: u15 = 0,
};

pub const RtcCntlTimeUpdate = bitpack struct(u32) {
    reserved0: u27 = 0,
    timer_sys_stall: bool = false,
    timer_xtl_off: bool = false,
    timer_sys_rst: bool = false,
    reserved1: u1 = 0,
    time_update: bool = false,
};

pub const RtcCntlState0 = bitpack struct(u32) {
    sw_cpu_int: bool = false,
    slp_reject_cause_clr: bool = false,
    reserved0: u20 = 0,
    apb2rtc_bridge_sel: bool = false,
    reserved1: u5 = 0,
    sdio_active_ind: bool = false,
    slp_wakeup: bool = false,
    slp_reject: bool = false,
    sleep_en: bool = false,
};

pub const RtcCntlTimer1 = bitpack struct(u32) {
    cpu_stall_en: bool = true,
    cpu_stall_wait: u5 = 1,
    ck8m_wait: u8 = 16,
    xtl_buf_wait: u10 = 80,
    pll_buf_wait: u8 = 40,
};

pub const RtcCntlTimer2 = bitpack struct(u32) {
    reserved0: u24 = 1,
    min_time_ck8m_off: u8 = 1,
};

pub const RtcCntlTimer3 = bitpack struct(u32) {
    wifi_wait_timer: u9 = 8,
    wifi_powerup_timer: u7 = 5,
    bt_wait_timer: u9 = 8,
    bt_powerup_timer: u7 = 5,
};

pub const RtcCntlTimer4 = bitpack struct(u32) {
    cpu_top_wait_timer: u9 = 8,
    cpu_top_powerup_timer: u7 = 5,
    dg_wrap_wait_timer: u9 = 32,
    dg_wrap_powerup_timer: u7 = 8,
};

pub const RtcCntlTimer5 = bitpack struct(u32) {
    reserved0: u8 = 128,
    min_slp_val: u8 = 128,
    reserved1: u16 = 0,
};

pub const RtcCntlTimer6 = bitpack struct(u32) {
    reserved0: u16 = 2568,
    dg_peri_wait_timer: u9 = 8,
    dg_peri_powerup_timer: u7 = 5,
};

pub const RtcCntlAnaConf = bitpack struct(u32) {
    reserved0: u18 = 49,
    reset_por_force_pd: bool = true,
    reset_por_force_pu: bool = false,
    glitch_rst_en: bool = false,
    reserved1: u1 = 1,
    sar_i2c_pu: bool = true,
    plla_force_pd: bool = true,
    plla_force_pu: bool = false,
    bbpll_cal_slp_start: bool = false,
    pvtmon_pu: bool = false,
    txrf_i2c_pu: bool = false,
    rfrx_pbus_pu: bool = false,
    reserved2: u1 = 0,
    ckgen_i2c_pu: bool = false,
    pll_i2c_pu: bool = false,
};

pub const RtcCntlResetState = bitpack struct(u32) {
    reset_cause_procpu: u6 = 0,
    reset_cause_appcpu: u6 = 0,
    stat_vector_sel_appcpu: bool = true,
    stat_vector_sel_procpu: bool = true,
    all_reset_flag_procpu: bool = false,
    all_reset_flag_appcpu: bool = false,
    all_reset_flag_clr_procpu: bool = false,
    all_reset_flag_clr_appcpu: bool = false,
    ocd_halt_on_reset_appcpu: bool = false,
    ocd_halt_on_reset_procpu: bool = false,
    jtag_reset_flag_procpu: bool = false,
    jtag_reset_flag_appcpu: bool = false,
    jtag_reset_flag_clr_procpu: bool = false,
    jtag_reset_flag_clr_appcpu: bool = false,
    dreset_mask_appcpu: bool = false,
    dreset_mask_procpu: bool = false,
    reserved0: u6 = 0,
};

pub const RtcCntlWakeupState = bitpack struct(u32) {
    reserved0: u15 = 12,
    wakeup_ena: u17 = 12,
};

pub const RtcCntlIntEnaRtc = bitpack struct(u32) {
    slp_wakeup_int_ena: bool = false,
    slp_reject_int_ena: bool = false,
    reserved0: u1 = 0,
    wdt_int_ena: bool = false,
    reserved1: u5 = 0,
    brown_out_int_ena: bool = false,
    main_timer_int_ena: bool = false,
    reserved2: u4 = 0,
    swd_int_ena: bool = false,
    xtal32k_dead_int_ena: bool = false,
    reserved3: u2 = 0,
    glitch_det_int_ena: bool = false,
    bbpll_cal_int_ena: bool = false,
    reserved4: u11 = 0,
};

pub const RtcCntlIntRawRtc = bitpack struct(u32) {
    slp_wakeup_int_raw: bool = false,
    slp_reject_int_raw: bool = false,
    reserved0: u1 = 0,
    wdt_int_raw: bool = false,
    reserved1: u5 = 0,
    brown_out_int_raw: bool = false,
    main_timer_int_raw: bool = false,
    reserved2: u4 = 0,
    swd_int_raw: bool = false,
    xtal32k_dead_int_raw: bool = false,
    reserved3: u2 = 0,
    glitch_det_int_raw: bool = false,
    bbpll_cal_int_raw: bool = false,
    reserved4: u11 = 0,
};

pub const RtcCntlIntStRtc = bitpack struct(u32) {
    slp_wakeup_int_st: bool = false,
    slp_reject_int_st: bool = false,
    reserved0: u1 = 0,
    wdt_int_st: bool = false,
    reserved1: u5 = 0,
    brown_out_int_st: bool = false,
    main_timer_int_st: bool = false,
    reserved2: u4 = 0,
    swd_int_st: bool = false,
    xtal32k_dead_int_st: bool = false,
    reserved3: u2 = 0,
    glitch_det_int_st: bool = false,
    bbpll_cal_int_st: bool = false,
    reserved4: u11 = 0,
};

pub const RtcCntlIntClrRtc = bitpack struct(u32) {
    slp_wakeup_int_clr: bool = false,
    slp_reject_int_clr: bool = false,
    reserved0: u1 = 0,
    wdt_int_clr: bool = false,
    reserved1: u5 = 0,
    brown_out_int_clr: bool = false,
    main_timer_int_clr: bool = false,
    reserved2: u4 = 0,
    swd_int_clr: bool = false,
    xtal32k_dead_int_clr: bool = false,
    reserved3: u2 = 0,
    glitch_det_int_clr: bool = false,
    bbpll_cal_int_clr: bool = false,
    reserved4: u11 = 0,
};

pub const RtcCntlExtXtlConf = bitpack struct(u32) {
    xtal32k_wdt_en: bool = false,
    xtal32k_wdt_clk_fo: bool = false,
    xtal32k_wdt_reset: bool = false,
    xtal32k_ext_clk_fo: bool = false,
    xtal32k_auto_backup: bool = false,
    xtal32k_auto_restart: bool = false,
    xtal32k_auto_return: bool = false,
    xtal32k_xpd_force: bool = true,
    enckinit_xtal_32k: bool = false,
    dbuf_xtal_32k: bool = false,
    dgm_xtal_32k: u3 = 3,
    dres_xtal_32k: u3 = 3,
    xpd_xtal_32k: bool = false,
    dac_xtal_32k: u3 = 3,
    wdt_state: u3 = 0,
    xtal32k_gpio_sel: bool = false,
    reserved0: u6 = 0,
    xtl_ext_ctr_lv: bool = false,
    xtl_ext_ctr_en: bool = false,
};

pub const RtcCntlExtWakeupConf = bitpack struct(u32) {
    reserved0: u31 = 0,
    gpio_wakeup_filter: bool = false,
};

pub const RtcCntlSlpRejectConf = bitpack struct(u32) {
    reserved0: u12 = 0,
    sleep_reject_ena: u18 = 0,
    light_slp_reject_en: bool = false,
    deep_slp_reject_en: bool = false,
};

pub const RtcCntlCpuPeriodConf = bitpack struct(u32) {
    reserved0: u29 = 0,
    cpusel_conf: bool = false,
    cpuperiod_sel: u2 = 0,
};

pub const RtcCntlClkConf = bitpack struct(u32) {
    reserved0: u1 = 0,
    efuse_clk_force_gating: bool = false,
    efuse_clk_force_nogating: bool = false,
    ck8m_div_sel_vld: bool = true,
    ck8m_div: u2 = 1,
    enb_ck8m: bool = false,
    enb_ck8m_div: bool = false,
    dig_xtal32k_en: bool = false,
    dig_clk8m_d256_en: bool = true,
    dig_clk8m_en: bool = false,
    reserved1: u1 = 1,
    ck8m_div_sel: u3 = 3,
    xtal_force_nogating: bool = false,
    ck8m_force_nogating: bool = false,
    ck8m_dfreq: u8 = 172,
    ck8m_force_pd: bool = false,
    ck8m_force_pu: bool = false,
    xtal_global_force_gating: bool = false,
    xtal_global_force_nogating: bool = true,
    fast_clk_rtc_sel: bool = false,
    ana_clk_rtc_sel: u2 = 0,
};

pub const RtcCntlSlowClkConf = bitpack struct(u32) {
    reserved0: u22 = 1,
    ana_clk_div_vld: bool = true,
    ana_clk_div: u8 = 0,
    slow_clk_next_edge: bool = false,
};

pub const RtcCntlSdioConf = bitpack struct(u32) {
    sdio_timer_target: u8 = 10,
    reserved0: u1 = 1,
    sdio_dthdrv: u2 = 3,
    sdio_dcap: u2 = 3,
    sdio_initi: u2 = 1,
    sdio_en_initi: bool = true,
    sdio_dcurlim: u3 = 0,
    sdio_modecurlim: bool = false,
    sdio_encurlim: bool = true,
    sdio_reg_pd_en: bool = true,
    sdio_force: bool = false,
    sdio_tieh: bool = true,
    _1p8_ready: bool = false,
    drefl_sdio: u2 = 1,
    drefm_sdio: u2 = 1,
    drefh_sdio: u2 = 0,
    xpd_sdio: bool = false,
};

pub const RtcCntlBiasConf = bitpack struct(u32) {
    dg_vdd_drv_b_slp: u8 = 0,
    dg_vdd_drv_b_slp_en: bool = false,
    reserved0: u1 = 0,
    bias_buf_idle: bool = false,
    bias_buf_wake: bool = true,
    bias_buf_deep_slp: bool = false,
    bias_buf_monitor: bool = false,
    pd_cur_deep_slp: bool = false,
    pd_cur_monitor: bool = false,
    bias_sleep_deep_slp: bool = true,
    bias_sleep_monitor: bool = false,
    dbg_atten_deep_slp: u4 = 0,
    dbg_atten_monitor: u4 = 0,
    reserved1: u6 = 0,
};

pub const RtcCntlRtcCntl = bitpack struct(u32) {
    reserved0: u7 = 0,
    dig_reg_cal_en: bool = false,
    reserved1: u6 = 0,
    sck_dcap: u8 = 0,
    reserved2: u6 = 10,
    dboost_force_pd: bool = false,
    dboost_force_pu: bool = true,
    regulator_force_pd: bool = false,
    regulator_force_pu: bool = true,
};

pub const RtcCntlPwc = bitpack struct(u32) {
    reserved0: u21 = 0,
    pad_force_hold: bool = false,
    reserved1: u10 = 0,
};

pub const RtcCntlDigPwc = bitpack struct(u32) {
    vdd_spi_pwr_drv: u2 = 0,
    vdd_spi_pwr_force: bool = false,
    lslp_mem_force_pd: bool = false,
    lslp_mem_force_pu: bool = true,
    reserved0: u6 = 42,
    bt_force_pd: bool = false,
    bt_force_pu: bool = true,
    dg_peri_force_pd: bool = false,
    dg_peri_force_pu: bool = true,
    fastmem_force_lpd: bool = false,
    fastmem_force_lpu: bool = true,
    wifi_force_pd: bool = false,
    wifi_force_pu: bool = true,
    dg_wrap_force_pd: bool = false,
    dg_wrap_force_pu: bool = true,
    cpu_top_force_pd: bool = false,
    cpu_top_force_pu: bool = true,
    reserved1: u4 = 0,
    bt_pd_en: bool = false,
    dg_peri_pd_en: bool = false,
    cpu_top_pd_en: bool = false,
    wifi_pd_en: bool = false,
    dg_wrap_pd_en: bool = false,
};

pub const RtcCntlDigIso = bitpack struct(u32) {
    reserved0: u7 = 33,
    force_off: bool = true,
    force_on: bool = false,
    dg_pad_autohold: bool = false,
    clr_dg_pad_autohold: bool = false,
    dg_pad_autohold_en: bool = false,
    dg_pad_force_noiso: bool = true,
    dg_pad_force_iso: bool = false,
    dg_pad_force_unhold: bool = true,
    dg_pad_force_hold: bool = false,
    reserved1: u6 = 42,
    bt_force_iso: bool = false,
    bt_force_noiso: bool = true,
    dg_peri_force_iso: bool = false,
    dg_peri_force_noiso: bool = true,
    cpu_top_force_iso: bool = false,
    cpu_top_force_noiso: bool = true,
    wifi_force_iso: bool = false,
    wifi_force_noiso: bool = true,
    dg_wrap_force_iso: bool = false,
    dg_wrap_force_noiso: bool = true,
};

pub const RtcCntlWdtconfig0 = bitpack struct(u32) {
    wdt_chip_reset_width: u8 = 20,
    wdt_chip_reset_en: bool = false,
    wdt_pause_in_slp: bool = true,
    wdt_appcpu_reset_en: bool = false,
    wdt_procpu_reset_en: bool = false,
    wdt_flashboot_mod_en: bool = true,
    wdt_sys_reset_length: u3 = 1,
    wdt_cpu_reset_length: u3 = 1,
    wdt_stg3: u3 = 0,
    wdt_stg2: u3 = 0,
    wdt_stg1: u3 = 0,
    wdt_stg0: u3 = 0,
    wdt_en: bool = false,
};

pub const RtcCntlWdtfeed = bitpack struct(u32) {
    reserved0: u31 = 0,
    wdt_feed: bool = false,
};

pub const RtcCntlSwdConf = bitpack struct(u32) {
    swd_reset_flag: bool = false,
    swd_feed_int: bool = false,
    reserved0: u15 = 600,
    swd_bypass_rst: bool = false,
    swd_signal_width: u10 = 300,
    swd_rst_flag_clr: bool = false,
    swd_feed: bool = false,
    swd_disable: bool = false,
    swd_auto_feed_en: bool = false,
};

pub const RtcCntlSwCpuStall = bitpack struct(u32) {
    reserved0: u20 = 0,
    sw_stall_appcpu_c1: u6 = 0,
    sw_stall_procpu_c1: u6 = 0,
};

pub const RtcCntlLowPowerSt = bitpack struct(u32) {
    xpd_rom0: bool = false,
    reserved0: u1 = 0,
    xpd_dig_dcdc: bool = false,
    peri_iso: bool = false,
    xpd_rtc_peri: bool = false,
    wifi_iso: bool = false,
    xpd_wifi: bool = false,
    dig_iso: bool = false,
    xpd_dig: bool = false,
    touch_state_start: bool = false,
    touch_state_switch: bool = false,
    touch_state_slp: bool = false,
    touch_state_done: bool = false,
    cocpu_state_start: bool = false,
    cocpu_state_switch: bool = false,
    cocpu_state_slp: bool = false,
    cocpu_state_done: bool = false,
    main_state_xtal_iso: bool = false,
    main_state_pll_on: bool = false,
    rdy_for_wakeup: bool = false,
    main_state_wait_end: bool = false,
    in_wakeup_state: bool = false,
    in_low_power_state: bool = false,
    main_state_in_wait_8m: bool = false,
    main_state_in_wait_pll: bool = false,
    main_state_in_wait_xtl: bool = false,
    main_state_in_slp: bool = false,
    main_state_in_idle: bool = false,
    main_state: u4 = 0,
};

pub const RtcCntlPadHold = bitpack struct(u32) {
    gpio_pin0_hold: bool = false,
    gpio_pin1_hold: bool = false,
    gpio_pin2_hold: bool = false,
    gpio_pin3_hold: bool = false,
    gpio_pin4_hold: bool = false,
    gpio_pin5_hold: bool = false,
    reserved0: u26 = 0,
};

pub const RtcCntlBrownOut = bitpack struct(u32) {
    reserved0: u4 = 1,
    brown_out_int_wait: u10 = 1,
    brown_out_close_flash_ena: bool = false,
    brown_out_pd_rf_ena: bool = false,
    brown_out_rst_wait: u10 = 1023,
    brown_out_rst_ena: bool = false,
    brown_out_rst_sel: bool = false,
    brown_out_ana_rst_en: bool = false,
    brown_out_cnt_clr: bool = false,
    brown_out_ena: bool = true,
    det: bool = false,
};

pub const RtcCntlXtal32kConf = bitpack struct(u32) {
    xtal32k_return_wait: u4 = 0,
    xtal32k_restart_wait: u16 = 0,
    xtal32k_wdt_timeout: u8 = 255,
    xtal32k_stable_thres: u4 = 0,
};

pub const RtcCntlUsbConf = bitpack struct(u32) {
    reserved0: u18 = 0,
    io_mux_reset_disable: bool = false,
    reserved1: u13 = 0,
};

pub const RtcCntlSlpRejectCause = bitpack struct(u32) {
    reject_cause: u18 = 0,
    reserved0: u14 = 0,
};

pub const RtcCntlOption1 = bitpack struct(u32) {
    force_download_boot: bool = false,
    reserved0: u31 = 0,
};

pub const RtcCntlSlpWakeupCause = bitpack struct(u32) {
    wakeup_cause: u17 = 0,
    reserved0: u15 = 0,
};

pub const RtcCntlUlpCpTimer1 = bitpack struct(u32) {
    reserved0: u8 = 200,
    ulp_cp_timer_slp_cycle: u24 = 200,
};

pub const RtcCntlIntEnaRtcW1ts = bitpack struct(u32) {
    slp_wakeup_int_ena_w1ts: bool = false,
    slp_reject_int_ena_w1ts: bool = false,
    reserved0: u1 = 0,
    wdt_int_ena_w1ts: bool = false,
    reserved1: u5 = 0,
    brown_out_int_ena_w1ts: bool = false,
    main_timer_int_ena_w1ts: bool = false,
    reserved2: u4 = 0,
    swd_int_ena_w1ts: bool = false,
    xtal32k_dead_int_ena_w1ts: bool = false,
    reserved3: u2 = 0,
    glitch_det_int_ena_w1ts: bool = false,
    bbpll_cal_int_ena_w1ts: bool = false,
    reserved4: u11 = 0,
};

pub const RtcCntlIntEnaRtcW1tc = bitpack struct(u32) {
    slp_wakeup_int_ena_w1tc: bool = false,
    slp_reject_int_ena_w1tc: bool = false,
    reserved0: u1 = 0,
    wdt_int_ena_w1tc: bool = false,
    reserved1: u5 = 0,
    brown_out_int_ena_w1tc: bool = false,
    main_timer_int_ena_w1tc: bool = false,
    reserved2: u4 = 0,
    swd_int_ena_w1tc: bool = false,
    xtal32k_dead_int_ena_w1tc: bool = false,
    reserved3: u2 = 0,
    glitch_det_int_ena_w1tc: bool = false,
    bbpll_cal_int_ena_w1tc: bool = false,
    reserved4: u11 = 0,
};

pub const RtcCntlRetentionCtrl = bitpack struct(u32) {
    reserved0: u18 = 10292,
    retention_clk_sel: bool = false,
    retention_done_wait: u3 = 2,
    retention_clkoff_wait: u4 = 3,
    retention_en: bool = false,
    retention_wait: u5 = 20,
};

pub const RtcCntlFibSel = bitpack struct(u32) {
    fib_sel: u3 = 7,
    reserved0: u29 = 0,
};

pub const RtcCntlGpioWakeup = bitpack struct(u32) {
    gpio_wakeup_status: u6 = 0,
    gpio_wakeup_status_clr: bool = false,
    gpio_pin_clk_gate: bool = false,
    gpio_pin5_int_type: u3 = 0,
    gpio_pin4_int_type: u3 = 0,
    gpio_pin3_int_type: u3 = 0,
    gpio_pin2_int_type: u3 = 0,
    gpio_pin1_int_type: u3 = 0,
    gpio_pin0_int_type: u3 = 0,
    gpio_pin5_wakeup_enable: bool = false,
    gpio_pin4_wakeup_enable: bool = false,
    gpio_pin3_wakeup_enable: bool = false,
    gpio_pin2_wakeup_enable: bool = false,
    gpio_pin1_wakeup_enable: bool = false,
    gpio_pin0_wakeup_enable: bool = false,
};

pub const RtcCntlDbgSel = bitpack struct(u32) {
    reserved0: u1 = 0,
    debug_12m_no_gating: bool = false,
    debug_bit_sel: u5 = 0,
    debug_sel0: u5 = 0,
    debug_sel1: u5 = 0,
    debug_sel2: u5 = 0,
    debug_sel3: u5 = 0,
    debug_sel4: u5 = 0,
};

pub const RtcCntlDbgMap = bitpack struct(u32) {
    reserved0: u2 = 0,
    gpio_pin5_mux_sel: bool = false,
    gpio_pin4_mux_sel: bool = false,
    gpio_pin3_mux_sel: bool = false,
    gpio_pin2_mux_sel: bool = false,
    gpio_pin1_mux_sel: bool = false,
    gpio_pin0_mux_sel: bool = false,
    gpio_pin5_fun_sel: u4 = 0,
    gpio_pin4_fun_sel: u4 = 0,
    gpio_pin3_fun_sel: u4 = 0,
    gpio_pin2_fun_sel: u4 = 0,
    gpio_pin1_fun_sel: u4 = 0,
    gpio_pin0_fun_sel: u4 = 0,
};

pub const RtcCntlSensorCtrl = bitpack struct(u32) {
    reserved0: u27 = 0,
    sar2_pwdet_cct: u3 = 0,
    force_xpd_sar: u2 = 0,
};

pub const RtcCntl = extern struct {
    options0: RtcCntlOptions0,
    slp_timer0: u32,
    slp_timer1: RtcCntlSlpTimer1,
    time_update: RtcCntlTimeUpdate,
    time_low0: u32,
    time_high0: u32,
    state0: RtcCntlState0,
    timer1: RtcCntlTimer1,
    timer2: RtcCntlTimer2,
    timer3: RtcCntlTimer3,
    timer4: RtcCntlTimer4,
    timer5: RtcCntlTimer5,
    timer6: RtcCntlTimer6,
    ana_conf: RtcCntlAnaConf,
    reset_state: RtcCntlResetState,
    wakeup_state: RtcCntlWakeupState,
    int_ena: RtcCntlIntEnaRtc,
    int_raw: RtcCntlIntRawRtc,
    int_st: RtcCntlIntStRtc,
    int_clr: RtcCntlIntClrRtc,
    store0_3: [4]u32,
    xtl: RtcCntlExtXtlConf,
    ext_wakeup_conf: RtcCntlExtWakeupConf,
    slp_reject_conf: RtcCntlSlpRejectConf,
    cpu_period_conf: RtcCntlCpuPeriodConf,
    clk_conf: RtcCntlClkConf,
    slow_clk_conf: RtcCntlSlowClkConf,
    sdio_conf: RtcCntlSdioConf,
    bias_conf: RtcCntlBiasConf,
    rtc_cntl: RtcCntlRtcCntl,
    pwc: RtcCntlPwc,
    dig_pwc: RtcCntlDigPwc,
    dig_iso: RtcCntlDigIso,
    wdtconfig0: RtcCntlWdtconfig0,
    wdtconfig1: u32,
    wdtconfig2: u32,
    wdtconfig3: u32,
    wdtconfig4: u32,
    wdtfeed: RtcCntlWdtfeed,
    wdtwprotect: u32,
    swd_conf: RtcCntlSwdConf,
    swd_wprotect: u32,
    sw_cpu_stall: RtcCntlSwCpuStall,
    store4_7: [4]u32,
    low_power_st: RtcCntlLowPowerSt,
    diag0: u32,
    pad_hold: RtcCntlPadHold,
    dig_pad_hold: u32,
    brown_out: RtcCntlBrownOut,
    time_low1: u32,
    time_high1: u32,
    xtal32k_clk_factor: u32,
    xtal32k_conf: RtcCntlXtal32kConf,
    usb_conf: RtcCntlUsbConf,
    slp_reject_cause: RtcCntlSlpRejectCause,
    option1: RtcCntlOption1,
    slp_wakeup_cause: RtcCntlSlpWakeupCause,
    cp: RtcCntlUlpCpTimer1,
    int_ena_w1ts: RtcCntlIntEnaRtcW1ts,
    int_ena_w1tc: RtcCntlIntEnaRtcW1tc,
    retention_ctrl: RtcCntlRetentionCtrl,
    fib_sel: RtcCntlFibSel,
    gpio_wakeup: RtcCntlGpioWakeup,
    dbg_sel: RtcCntlDbgSel,
    dbg_map: RtcCntlDbgMap,
    sensor_ctrl: RtcCntlSensorCtrl,
};

pub const rtccntl: *volatile RtcCntl = @ptrFromInt(RTC_CNTL_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x120, @sizeOf(RtcCntl));
}

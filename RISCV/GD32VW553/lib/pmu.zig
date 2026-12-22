const PMU_BASE = 0x40007000;

pub const PmuLden = enum(u2) {
    disable = 0,
    enable = 3,
};

pub const PmuLvdt = enum(u3) {
    _2v1 = 0,
    _2v3 = 1,
    _2v4 = 2,
    _2v6 = 3,
    _2v7 = 4,
    _2v9 = 5,
    _3v0 = 6,
    _3v1 = 7,
};

pub const PmuCtl0 = bitpack struct(u32) {
    ldolp: bool = false,
    stbmod: bool = false,
    wurst: bool = false,
    stbrst: bool = false,
    lvden: bool = false,
    lvdt: PmuLvdt = ._2v1,
    bkpwen: bool = false,
    reserved0: u1 = 0,
    ldlp: bool = false,
    ldnp: bool = false,
    reserved1: u6 = 0,
    lden: PmuLden = .disable,
    reserved2: u12 = 0,
};

pub const PmuCs0 = bitpack struct(u32) {
    wuf: bool = false,
    stbf: bool = false,
    lvdf: bool = false,
    reserved0: u5 = 0,
    wupen0: bool = false,
    wupen1: bool = false,
    wupen2: bool = false,
    wupen3: bool = false,
    reserved1: u2 = 0,
    ldovsrf: bool = false,
    reserved2: u3 = 0,
    ldrf: u2 = 0,
    reserved3: u12 = 0,
};

pub const PmuCtl1 = bitpack struct(u32) {
    reserved0: u1 = 0,
    wpen: bool = true,
    wpsleep: bool = false,
    wpwake: bool = false,
    reserved1: u1 = 0,
    sram1psleep: bool = false,
    sram1pwake: bool = false,
    reserved2: u2 = 0,
    sram2psleep: bool = false,
    sram2pwake: bool = false,
    reserved3: u2 = 0,
    sram3psleep: bool = false,
    sram3pwake: bool = false,
    reserved4: u1 = 0,
    retdis: bool = false,
    wifi_lpds_on: bool = false,
    wifi_sram_ret: bool = true,
    sram0psleep: bool = false,
    sram0pwake: bool = false,
    ble_sram_ret: bool = false,
    reserved5: u1 = 0,
    blepsleep: bool = false,
    blepwake: bool = false,
    ble_wakeup_req: bool = false,
    reserved6: u6 = 0,
};

pub const PmuCs1 = bitpack struct(u32) {
    reserved0: u2,
    wps_sleep: bool,
    wps_active: bool,
    ble_power_state: bool,
    sram1ps_sleep: bool,
    sram1ps_active: bool,
    sram0ps_sleep: bool,
    sram0ps_active: bool,
    sram2ps_sleep: bool,
    sram2ps_active: bool,
    reserved1: u2,
    sram3ps_sleep: bool,
    sram3ps_active: bool,
    reserved2: u1,
    bleps_sleep: bool,
    bleps_active: bool,
    reserved3: u14,
};

pub const PmuPar0 = bitpack struct(u32) {
    reserved0: u8 = 32,
    twk_wl: u8 = 32,
    tsw_irccnt: u5 = 10,
    reserved1: u10 = 0,
    twken: bool = false,
};

pub const PmuPar1 = bitpack struct(u32) {
    twk_sram1: u8 = 32,
    twk_sram2: u8 = 32,
    twk_sram3: u8 = 32,
    reserved0: u5 = 0,
    twksram1en: bool = false,
    twksram2en: bool = false,
    twksram3en: bool = false,
};

pub const PmuPar2 = bitpack struct(u32) {
    twk_sram0: u8 = 32,
    twk_ble: u8 = 32,
    reserved0: u14 = 0,
    twksram0en: bool = false,
    twkbleen: bool = false,
};

pub const PmuRfctl = bitpack struct(u32) {
    rfswen: bool = false,
    rffs: bool = false,
    rffc: bool = false,
    mcu_pllup: bool = false,
    mcu_plldown: bool = false,
    reserved0: u11 = 0,
    rf_state: u4 = 0,
    mcu_state: u3 = 0,
    reserved1: u9 = 0,
};

pub const PmuRfpar = bitpack struct(u32) {
    tim1_par: u7 = 100,
    reserved0: u1 = 0,
    tim2_par: u4 = 1,
    reserved1: u4 = 0,
    tim3_par: u2 = 2,
    tim4_par: u2 = 2,
    tim5_par: u2 = 2,
    reserved2: u2 = 0,
    tim89_par: u4 = 7,
    tim7_par: u3 = 4,
    reserved3: u1 = 0,
};

pub const PmuIntf = bitpack struct(u32) {
    ble_ps_fallf: bool = false,
    ble_ps_risef: bool = false,
    reserved0: u30 = 0,
};

pub const PmuInten = bitpack struct(u32) {
    ble_ps_fall_en: bool = false,
    ble_ps_rise_en: bool = false,
    reserved0: u30 = 0,
};

pub const PmuIntc = bitpack struct(u32) {
    ble_ps_fallfc: bool = false,
    ble_ps_risefc: bool = false,
    reserved0: u30 = 0,
};

pub const Pmu = extern struct {
    ctl0: PmuCtl0,
    cs0: PmuCs0,
    ctl1: PmuCtl1,
    cs1: PmuCs1,
    par0: PmuPar0,
    par1: PmuPar1,
    par2: PmuPar2,
    reserved0: u32,
    rfctl: PmuRfctl,
    rfpar: PmuRfpar,
    reserved1: u32,
    intf: PmuIntf,
    inten: PmuInten,
    intc: PmuIntc,
};

pub fn unlockBackupDomain() void {
    pmu.ctl0.bkpwen = true;
}

pub fn lockBackupDomain() void {
    pmu.ctl0.bkpwen = false;
}

pub const pmu: *volatile Pmu = @ptrFromInt(PMU_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x38, @sizeOf(Pmu));
}

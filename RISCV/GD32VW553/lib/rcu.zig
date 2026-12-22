const cpu = @import("cpu");

const RCU_BASE = 0x40023800;

const PLLDIG_VCO_FREQUENCY = 960000000;
const PLLDIG_INPUT_CLOCK_MIN_FREQUENCY = 19200000;
const PLLDIG_INPUT_CLOCK_MAX_FREQUENCY = 52000000;
const PLL_OUT_FREQUENCY = 480000000;

pub const RcuCtl = bitpack struct(u32) {
    irc16men: bool = true,
    irc16mstb: bool = true,
    irc16mrfon: bool = false,
    irc16madj: u5 = 16,
    irc16mcalib: u8,
    hxtalen: bool = false,
    hxtalstb: bool = false,
    hxtalbps: bool = false,
    reserved0: u1 = 0,
    plldigpu: bool = false,
    plldigen: bool = false,
    rfckmen: bool = true,
    plldigstb: bool = false,
    reserved1: u4 = 0,
    hxtalpu: bool = false,
    reserved2: u2 = 0,
    hxtalready: bool = false,
};

pub const RcuPll = bitpack struct(u32) {
    reserved0: u15 = 0,
    plldigsel: bool = false,
    reserved1: u16 = 0,
};

pub const RcuCfg0Scs = enum(u2) {
    irc16m = 0,
    hxtal = 1,
    plldig = 2,
    no_clock = 3
};

pub const RcuCfg0AhbPsc = enum(u4) {
    off = 0,
    div2 = 8,
    div4 = 9,
    div8 = 10,
    div16 = 11,
    div64 = 12,
    div128 = 13,
    div256 = 14,
    div512 = 15
};

pub const RcuCfg0ApbPsc = enum(u3) {
    off = 0,
    div2 = 4,
    div4 = 5,
    div8 = 6,
    div16 = 7
};

pub const RcuCfg0Ckout0 = enum(u3) {
    irc16m = 0,
    lxtal = 1,
    hxtal = 2,
    plldig = 3,
    irc32k = 4,
    sysclk = 5
};

pub const RcuCfg0Ckout1 = enum(u2) {
    sysclk = 0,
    irc16m = 1,
    hxtal = 2,
    plldig = 3
};

pub const RcuCfg0CkoutDiv = enum(u3) {
    off = 0,
    div2 = 4,
    div3 = 5,
    div4 = 6,
    div5 = 7
};

pub const RcuCfg0 = bitpack struct(u32) {
    scs: RcuCfg0Scs = .irc16m,
    scss: RcuCfg0Scs = .irc16m,
    ahbpsc: RcuCfg0AhbPsc = .off,
    reserved0: u2 = 0,
    apb1psc: RcuCfg0ApbPsc = .off,
    apb2psc: RcuCfg0ApbPsc = .off,
    rtcdiv: u5 = 0,
    ckout0sel: RcuCfg0Ckout0 = .irc16m,
    ckout0div: RcuCfg0CkoutDiv = .off,
    ckout1div: RcuCfg0CkoutDiv = .off,
    ckout1sel: RcuCfg0Ckout1 = .sysclk,
};

pub const RcuInt = bitpack struct(u32) {
    irc32kstbif: bool = false,
    lxtalstbif: bool = false,
    irc16mstbif: bool = false,
    hxtalstbif: bool = false,
    reserved0: u2 = 0,
    plldigstbif: bool = false,
    ckmif: bool = false,
    irc32kstbie: bool = false,
    lxtalstbie: bool = false,
    irc16mstbie: bool = false,
    hxtalstbie: bool = false,
    reserved1: u2 = 0,
    plldigstbie: bool = false,
    reserved2: u1 = 0,
    irc32kstbic: bool = false,
    lxtalstbic: bool = false,
    irc16mstbic: bool = false,
    hxtalstbic: bool = false,
    reserved3: u2 = 0,
    plldigstbic: bool = false,
    ckmic: bool = false,
    reserved4: u8 = 0,
};

pub const RcuAhb1rst = bitpack struct(u32) {
    parst: bool = false,
    pbrst: bool = false,
    pcrst: bool = false,
    reserved0: u9 = 0,
    crcrst: bool = false,
    wifirst: bool = false,
    reserved1: u7 = 0,
    dmarst: bool = false,
    reserved2: u9 = 0,
    blerst: bool = false,
};

pub const RcuAhb2rst = bitpack struct(u32) {
    reserved0: u3 = 0,
    pkcaurst: bool = false,
    caurst: bool = false,
    haurst: bool = false,
    trngrst: bool = false,
    reserved1: u25 = 0,
};

pub const RcuAhb3rst = bitpack struct(u32) {
    reserved0: u1 = 0,
    qspirst: bool = false,
    reserved1: u30 = 0,
};

pub const RcuApb1rst = bitpack struct(u32) {
    timer1rst: bool = false,
    timer2rst: bool = false,
    reserved0: u2 = 0,
    timer5rst: bool = false,
    reserved1: u6 = 0,
    wwdgtrst: bool = false,
    reserved2: u3 = 0,
    rfirst: bool = false,
    reserved3: u1 = 0,
    uart1rst: bool = false,
    usart0rst: bool = false,
    reserved4: u2 = 0,
    i2c0rst: bool = false,
    i2c1rst: bool = false,
    reserved5: u5 = 0,
    pmurst: bool = false,
    reserved6: u3 = 0,
};

pub const RcuApb2rst = bitpack struct(u32) {
    timer0rst: bool = false,
    reserved0: u3 = 0,
    uart2rst: bool = false,
    reserved1: u3 = 0,
    adcrst: bool = false,
    reserved2: u3 = 0,
    spirst: bool = false,
    reserved3: u1 = 0,
    syscfgrst: bool = false,
    reserved4: u2 = 0,
    timer15rst: bool = false,
    timer16rst: bool = false,
    reserved5: u12 = 0,
    rfrst: bool = false,
};

pub const RcuAhb1en = bitpack struct(u32) {
    paen: bool = false,
    pben: bool = false,
    pcen: bool = false,
    reserved0: u9 = 0,
    crcen: bool = false,
    wifien: bool = false,
    wifirunen: bool = false,
    reserved1: u1 = 0,
    sram0en: bool = true,
    sram1en: bool = true,
    sram2en: bool = true,
    sram3en: bool = true,
    reserved2: u1 = 0,
    dmaen: bool = false,
    reserved3: u9 = 0,
    bleen: bool = false,
};

pub const RcuAhb2en = bitpack struct(u32) {
    reserved0: u3 = 0,
    pkcauen: bool = false,
    cauen: bool = false,
    hauen: bool = false,
    trngen: bool = false,
    reserved1: u25 = 0,
};

pub const RcuAhb3en = bitpack struct(u32) {
    reserved0: u1 = 0,
    qspien: bool = false,
    reserved1: u30 = 0,
};

pub const RcuApb1en = bitpack struct(u32) {
    timer1en: bool = false,
    timer2en: bool = false,
    reserved0: u2 = 0,
    timer5en: bool = false,
    reserved1: u6 = 0,
    wwdgten: bool = false,
    reserved2: u3 = 0,
    rfien: bool = false,
    reserved3: u1 = 0,
    uart1en: bool = false,
    usart0en: bool = false,
    reserved4: u2 = 0,
    i2c0en: bool = false,
    i2c1en: bool = false,
    reserved5: u5 = 0,
    pmuen: bool = false,
    reserved6: u3 = 0,
};

pub const RcuApb2en = bitpack struct(u32) {
    timer0en: bool = false,
    reserved0: u3 = 0,
    uart2en: bool = false,
    reserved1: u3 = 0,
    adcen: bool = false,
    reserved2: u3 = 0,
    spien: bool = false,
    reserved3: u1 = 0,
    syscfgen: bool = false,
    reserved4: u2 = 0,
    timer15en: bool = false,
    timer16en: bool = false,
    reserved5: u12 = 0,
    rfen: bool = false,
};

pub const RcuAhb1spen = bitpack struct(u32) {
    reserved0: u15 = 0,
    fmcspen: bool = true,
    reserved1: u16 = 0,
};

pub const RcuBdctlRtcSrc = enum(u2) {
    no_clock = 0,
    lxtal = 1,
    irc32k = 2,
    hxtal_rtcdiv = 3
};

pub const RcuBdctl = bitpack struct(u32) {
    lxtalen: bool = false,
    lxtalstb: bool = false,
    lxtalbps: bool = false,
    lxtaldri: u2 = 3,
    reserved0: u3 = 0,
    rtcsrc: RcuBdctlRtcSrc = .no_clock,
    reserved1: u5 = 0,
    rtcen: bool = false,
    bkprst: bool = false,
    reserved2: u15 = 0,
};

pub const RcuRstsck = bitpack struct(u32) {
    irc32ken: bool = false,
    irc32kstb: bool = false,
    reserved0: u22 = 0,
    rstfc: bool = false,
    reserved1: u1 = 0,
    eprstf: bool = true,
    porrstf: bool = true,
    swrstf: bool = false,
    fwdgtrstf: bool = false,
    wwdgtrstf: bool = false,
    lprstf: bool = false,
};

pub const RcuPlldigOsel = enum(u2) {
    _192MHz = 0,
    _240MHz = 1,
    _320MHz = 2,
    _480MHz = 3,
};

pub const RcuPlldigcfg0 = bitpack struct(u32) {
    reserved0: u24 = 0,
    plldigosel: RcuPlldigOsel = ._480MHz,
    plldigdiv_sys: u6 = 2,
};

pub const RccCfg1I2c0Sel = enum(u2) {
    ck_apb1 = 0,
    ck_sys = 1,
    ck_irc16m = 2,
};

pub const RccCfg1Usart0Sel = enum(u2) {
    ck_apb1 = 0,
    ck_sys = 1,
    ck_lxtal = 2,
    ck_irc16m = 3,
};

pub const RcuCfg1 = bitpack struct(u32) {
    irc16mdiv: u9 = 0,
    bgvbit: u3 = 3,
    reserved0: u2 = 0,
    rfpllcalen: bool = false,
    rfplllock: bool = false,
    rfpllpu: bool = false,
    ldoanapu: bool = false,
    ldoclkpu: bool = false,
    bgpu: bool = false,
    ldo_clk_lqb: bool = true,
    ldo_ana_lqb: bool = true,
    reserved1: u2 = 0,
    timersel: bool = false,
    reserved2: u1 = 0,
    i2c0sel: RccCfg1I2c0Sel = .ck_apb1,
    reserved3: u2 = 0,
    usart0sel: RccCfg1Usart0Sel = .ck_apb1,
};

pub const RcuAddctl = bitpack struct(u32) {
    reserved0: u1 = 0,
    trngckdiv: u5 = 0,
    reserved1: u26 = 0,
};

pub const RcuPlldigcfg1 = bitpack struct(u32) {
    plldigfrac: u21 = 0,
    plldigint: u10 = 60,
    reserved0: u1 = 0,
};

pub const RcuDsv = bitpack struct(u32) {
    dslpvs: u2 = 0,
    reserved0: u30 = 0,
};

pub const Rcu = extern struct {
    ctl: RcuCtl,
    pll: RcuPll,
    cfg0: RcuCfg0,
    int: RcuInt,
    ahb1rst: RcuAhb1rst,
    ahb2rst: RcuAhb2rst,
    ahb3rst: RcuAhb3rst,
    reserved0: u32,
    apb1rst: RcuApb1rst,
    apb2rst: RcuApb2rst,
    reserved1: [2]u32,
    ahb1en: RcuAhb1en,
    ahb2en: RcuAhb2en,
    ahb3en: RcuAhb3en,
    reserved2: u32,
    apb1en: RcuApb1en,
    apb2en: RcuApb2en,
    reserved3: [2]u32,
    ahb1spen: RcuAhb1spen,
    reserved4: [7]u32,
    bdctl: RcuBdctl,
    rstsck: RcuRstsck,
    reserved5: [3]u32,
    plldigcfg0: RcuPlldigcfg0,
    reserved6: u32,
    cfg1: RcuCfg1,
    addctl: RcuAddctl,
    plldigcfg1: RcuPlldigcfg1,
    reserved7: [26]u32,
    vkey: u32,
    reserved8: [12]u32,
    dsv: RcuDsv,
};

pub fn enableIrc32k() void {
    rcu.rstsck.irc32ken = true;
    while (!rcu.rstsck.irc32kstb) {
        asm volatile("nop");
    }
}

pub fn enableLxtal(dri: u2) void {
    rcu.bdctl.lxtaldri = dri;
    rcu.bdctl.lxtalen = true;
    while (!rcu.bdctl.lxtalstb) {
        asm volatile("nop");
    }
}

pub fn enableHxtal() void {
    rcu.ctl.hxtalpu = true; //HXTAL power up
    for (0..10000) |_| {
        asm volatile("nop");
    }
    rcu.ctl.hxtalready = true;
    rcu.ctl.hxtalen = true;
    while (!rcu.ctl.hxtalstb) {
        asm volatile("nop");
    }
}

pub fn enablePlldig() void {
    rcu.cfg1.bgpu = true;
    rcu.ctl.plldigpu = true; //PLL power up
    rcu.ctl.plldigen = true;
    while (!rcu.ctl.plldigstb) {
        asm volatile("nop");
    }
}

pub fn pllInit(source_hxtal: bool, input_frequency: usize, cpu_frequency: usize) bool {
    if (input_frequency < PLLDIG_INPUT_CLOCK_MIN_FREQUENCY or input_frequency > PLLDIG_INPUT_CLOCK_MAX_FREQUENCY or
        cpu_frequency == 0 or PLLDIG_VCO_FREQUENCY % input_frequency != 0 or PLL_OUT_FREQUENCY % cpu_frequency != 0) return false;
    rcu.pll = RcuPll{.plldigsel = source_hxtal};
    const plln = PLLDIG_VCO_FREQUENCY / input_frequency;
    if (plln < 8) return false;
    const plldiv_sys = PLL_OUT_FREQUENCY / cpu_frequency - 1;
    if (plldiv_sys > 63) return false;
    rcu.plldigcfg1 = RcuPlldigcfg1{.plldigint = @truncate(plln)};
    rcu.plldigcfg0 = RcuPlldigcfg0{.plldigdiv_sys = @truncate(plldiv_sys)};
    rcu.addctl = RcuAddctl{.trngckdiv = 5}; // 80 MHz TRNG clock
    cpu.cpu.current_frequency = cpu_frequency;
    cpu.cpu.apb2_frequency = cpu_frequency;
    if (cpu_frequency > 80000000) {
        rcu.cfg0.apb1psc = .div2;
        cpu.cpu.apb1_frequency = cpu_frequency / 2;
    } else {
        cpu.cpu.apb1_frequency = cpu_frequency;
    }
    enablePlldig();
    clockSwitch(.plldig);
    return true;
}

pub fn clockSwitch(sw: RcuCfg0Scs) void {
    rcu.cfg0.scs = sw;
    while (rcu.cfg0.scss != sw) {
        asm volatile ("nop");
    }
}

pub fn getResetCause() []const u8 {
    const rstsck = rcu.rstsck;
    rcu.rstsck.rstfc = true; // Clear reset flags after reading
    if (rstsck.eprstf) return "External pin Reset";
    if (rstsck.porrstf) return "POR Reset";
    if (rstsck.swrstf) return "Software Reset";
    if (rstsck.fwdgtrstf) return "FWDT Reset";
    if (rstsck.wwdgtrstf) return "WWDG Reset";
    if (rstsck.lprstf) return "Low Power Reset";
    return "Unknown Reset Cause";
}

pub fn backupDomainReset() void {
    rcu.bdctl.bkprst = true;
    rcu.bdctl.bkprst = false;
}

pub const rcu: *volatile Rcu = @ptrFromInt(RCU_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x138, @sizeOf(Rcu));
}

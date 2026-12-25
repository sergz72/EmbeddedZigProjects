const pwr = @import("pwr");
const flash = @import("flash");

const RCC_BASE: usize = 0x58024400;

const PLL_MEDIUM_MIN_FREQUENCY = 150000000;
const PLL_MEDIUM_MAX_FREQUENCY = 420000000;

pub const PllCharacteristics = struct {
    wide_min_frequency: usize,
    wide_max_frequency: usize
};

pub const PllCharacteristicsH743 = PllCharacteristics{
    .wide_min_frequency = 192000000,
    .wide_max_frequency = 836000000
};

pub const PllCharacteristicsH755 = PllCharacteristics{
    .wide_min_frequency = 192000000,
    .wide_max_frequency = 960000000
};

pub const RccHsiDiv = enum(u2) {
    div1 = 0,
    div2 = 1,
    div4 = 2,
    div8 = 3
};

pub const RccCr = bitpack struct(u32) {
    hsion: bool = true,
    hsikeron: bool = false,
    hsirdy: bool = false,
    hsidiv: RccHsiDiv = .div1,
    hsidivf: bool = false,
    reserved: u1 = 0,
    csion: bool = true,
    csirdy: bool = false,
    csikeron: bool = false,
    reserved2: u2 = 0,
    hsi48on: bool = true,
    hsi48rdy: bool = false,
    d1ckrdy: bool = false,
    d2ckrdy: bool = false,
    hseon: bool = false,
    hserdy: bool = false,
    hsebyp: bool = false,
    hsecsson: bool = false,
    reserved3: u4 = 0,
    pll1on: bool = false,
    pll1rdy: bool = false,
    pll2on: bool = false,
    pll2rdy: bool = false,
    pll3on: bool = false,
    pll3rdy: bool = false,
    reserved4: u2 = 0
};

pub const RccHsiCfgr = bitpack struct(u32) {
    cal: u12,
    reserved: u12 = 0,
    trim: u7 = 0x40,
    reserved2: u1 = 0
};

pub const RccCsiCfgr = bitpack struct(u32) {
    cal: u12,
    reserved: u12 = 0,
    trim: u6 = 0x20,
    reserved2: u2 = 0
};

pub const RccCfgrSw = enum(u3) {
    hsi = 0,
    csi = 1,
    hse = 2,
    pll1 = 3
};

pub const RccCfgrMco = enum(u4) {
    off = 0,
    sysclk = 4,
    hsi = 5,
    hse = 6,
    plldiv2 = 7,
    pll2 = 8,
    pll3div2 = 9,
    xt1 = 10,
    pll3 = 11
};

pub const RccCfgrMco1sel = enum(u3) {
    hsi = 0,
    csi = 1,
    hse = 2,
    pll1 = 3,
    hsi48 = 4
};

pub const RccCfgrMco2sel = enum(u3) {
    sysck = 0,
    pll2 = 1,
    hse = 2,
    pll1 = 3,
    csi = 4,
    lsi = 5
};

pub const RccCfgr = bitpack struct(u32) {
    sw: RccCfgrSw = RccCfgrSw.hsi,
    sws: RccCfgrSw = RccCfgrSw.hsi,
    stopwuck: bool = false,
    stopkerwuck: bool = false,
    rtcpre: u6 = 0,
    hrtimsel: bool = false,
    tmpre: bool = false,
    reserved: u2 = 0,
    mco1pre: u4 = 0,
    mco1sel: RccCfgrMco1sel = .hsi,
    mco2pre: u4 = 0,
    mco2sel: RccCfgrMco2sel = .sysck
};

pub const RccD1CfgrPre = enum(u4) {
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

pub const RccCfgrPpre = enum(u3) {
    off = 0,
    div2 = 4,
    div4 = 5,
    div8 = 6,
    div16 = 7
};

pub const RccD1Cfgr = bitpack struct(u32) {
    hpre: RccD1CfgrPre = .off,
    d1ppre: RccCfgrPpre = .off,
    reserved: u1 = 0,
    d1cppre: RccD1CfgrPre = .off,
    reserved2: u20 = 0
};

pub const RccD2Cfgr = bitpack struct(u32) {
    reserved: u4 = 0,
    d2ppre1: RccCfgrPpre = .off,
    reserved2: u1 = 0,
    d2ppre2: RccCfgrPpre = .off,
    reserved3: u21 = 0
};

pub const RccD3Cfgr = bitpack struct(u32) {
    reserved: u4 = 0,
    d3ppre: RccCfgrPpre = .off,
    reserved3: u25 = 0
};

pub const RccPllSrc = enum(u2) {
    hsi = 0,
    csi = 1,
    hse = 2,
    off = 3
};

pub const RccPllCkSelr = bitpack struct(u32) {
    pllsrc: RccPllSrc = .hsi,
    reserved: u2 = 0,
    divm: u6 = 0x20,
    reserved2: u2 = 0,
    divm2: u6 = 0x20,
    reserved3: u2 = 0,
    divm3: u6 = 0x20,
    reserved4: u6 = 0
};

pub const RccPllRge = enum(u2) {
    _1to2 = 0,
    _2to4 = 1,
    _4to8 = 2,
    _8to16 = 3
};

pub const RccPllCfg = bitpack struct(u4) {
    fracen: bool = false,
    vcosel: bool = false,
    rge: RccPllRge = ._1to2
};

pub const RccPllOutCfg = bitpack struct(u3) {
    divpen: bool = true,
    divqen: bool = true,
    divren: bool = true
};

pub const RccPllCfgr = bitpack struct(u32) {
    pll1: RccPllCfg = .{},
    pll2: RccPllCfg = .{},
    pll3: RccPllCfg = .{},
    reserved: u4 = 0,
    pll1out: RccPllOutCfg = .{},
    pll2out: RccPllOutCfg = .{},
    pll3out: RccPllOutCfg = .{},
    reserved2: u7 = 0
};

pub const RccPllDivr = bitpack struct(u32) {
    divn: u9 = 0x80,
    divp: u7 = 1,
    divq: u7 = 1,
    reserved: u1 = 0,
    divr: u7 = 1,
    reserved2: u1 = 0
};

pub const RccPllFracr = bitpack struct(u32) {
    reserved: u3 = 0,
    fracn: u13 = 0,
    reserved2: u16 = 0
};

pub const RccPllDiv = extern struct {
    divr: RccPllDivr,
    fracr: RccPllFracr
};

pub const RccCkpersel = enum(u2) {
    hsi_ker = 0,
    csi_ker = 1,
    hse = 2,
    off = 3
};

pub const RccCksel = enum(u2) {
    rcc_hclk3 = 0,
    pll1_q = 1,
    pll2_r = 2,
    per = 3
};

pub const RccD1Ccipr = bitpack struct(u32) {
    fmcsel: RccCksel = .rcc_hclk3,
    reserved: u2 = 0,
    qspisel: RccCksel = .rcc_hclk3,
    reserved2: u2 = 0,
    dsisel: bool = false,
    reserved3: u7 = 0,
    sdmmcsel: bool = false,
    reserved4: u11 = 0,
    ckpersel: RccCkpersel = .hsi_ker,
    reserved5: u2 = 0
};

pub const RccFdcansel = enum(u2) {
    hse = 0,
    pll1_q = 1,
    pll2_q = 2,
};

pub const RccSpdifsel = enum(u2) {
    pll1_q = 0,
    pll2_r = 1,
    pll3_r = 2,
    hsi_ker = 3
};

pub const RccSpi45sel = enum(u3) {
    apb_clock = 0,
    pll2_q = 1,
    pll3_q = 2,
    hsi_ker = 3,
    csi_ker = 4,
    hse = 5
};

pub const RccSpi123sel = enum(u3) {
    pll1_q = 0,
    pll2_p = 1,
    pll3_p = 2,
    i2s_ckin = 3,
    per = 4,
};

pub const RccD2Ccip1r = bitpack struct(u32) {
    sai1sel: RccSpi123sel = .pll1_q,
    reserved0: u3 = 0,
    sai23sel: RccSpi123sel = .pll1_q,
    reserved1: u3 = 0,
    spi123sel: RccSpi123sel = .pll1_q,
    reserved2: u1 = 0,
    spi45sel: RccSpi45sel = .apb_clock,
    reserved3: u1 = 0,
    spdifsel: RccSpdifsel = .pll1_q,
    reserved4: u2 = 0,
    dfsdm1sel: bool = false,
    reserved5: u3 = 0,
    fdcansel: RccFdcansel = .hse,
    reserved6: u1 = 0,
    swpsel: bool = false,
};

pub const RccLptim1sel = enum(u3) {
    pclk1 = 0,
    pll2_p = 1,
    pll3_r = 2,
    lse = 3,
    lsi = 4,
    per = 5
};

pub const RccCecsel = enum(u2) {
    lse = 0,
    lsi = 1,
    csi_ker = 2,
    off = 3
};

pub const RccUsbsel = enum(u2) {
    off = 0,
    pll1_q = 1,
    pll3_q = 2,
    hsi48 = 3,
};

pub const RccI2csel = enum(u2) {
    pclk1 = 0,
    pll3_r = 1,
    hsi_ker = 2,
    csi_ker = 3
};

pub const RccRngsel = enum(u2) {
    hsi8 = 0,
    pll1_q = 1,
    lse = 2,
    lsi = 3
};

pub const RccUsart2sel = enum(u3) {
    pclk2 = 0,
    pll2_q = 1,
    pll3_q = 2,
    hsi_ker = 3,
    csi_ker = 4,
    lse = 5
};

pub const RccUsart1sel = enum(u3) {
    pclk1 = 0,
    pll2_q = 1,
    pll3_q = 2,
    hsi_ker = 3,
    csi_ker = 4,
    lse = 5
};

pub const RccD2Ccip2r = bitpack struct(u32) {
    usart234578sel: RccUsart1sel = .pclk1,
    usart16sel: RccUsart2sel = .pclk2,
    reserved0: u2 = 0,
    rngsel: RccRngsel = .hsi8,
    reserved1: u2 = 0,
    i2c123sel: RccI2csel = .pclk1,
    reserved2: u6 = 0,
    usbsel: RccUsbsel = .off,
    cecsel: RccCecsel = .lse,
    reserved3: u4 = 0,
    lptim1sel: RccLptim1sel = .pclk1,
    reserved4: u1 = 0,
};

pub const RccSpi6sel = enum(u3) {
    pclk4 = 0,
    pll2_q = 1,
    pll3_q = 2,
    hsi_ker = 3,
    csi_ker = 4,
    hse = 5
};

pub const RccAdcsel = enum(u2) {
    pll2_p = 0,
    pll3_r = 1,
    per = 2,
    off = 3
};

pub const RccLptimsel = enum(u3) {
    pclk4 = 0,
    pll2_p = 1,
    pll3_r = 2,
    lse = 3,
    lsi = 4,
    per = 5
};

pub const RccI2c4sel = enum(u2) {
    pclk4 = 0,
    pll3_r = 1,
    hsi = 2,
    csi = 3,
};

pub const RccLpuartsel = enum(u3) {
    pclk_d3 = 0,
    pll2_q = 1,
    pll3_q = 2,
    hsi_ker = 3,
    csi_ker = 4,
    lse = 5
};

pub const RccD3Ccipr = bitpack struct(u32) {
    lpuart1sel: RccLpuartsel = .pclk_d3,
    reserved0: u5 = 0,
    i2c4sel: RccI2c4sel = .pclk4,
    lptim2sel: RccLptimsel = .pclk4,
    lptim345sel: RccLptimsel = .pclk4,
    adcsel: RccAdcsel = .pll2_p,
    reserved1: u3 = 0,
    sai4asel: RccSpi123sel = .pll1_q,
    sai4bsel: RccSpi123sel = .pll1_q,
    reserved2: u1 = 0,
    spi6sel: RccSpi6sel = .pclk4,
    reserved3: u1 = 0,
};

pub const RccAhb3 = bitpack struct(u32) {
    mdma: bool = false,
    reserved: u3 = 0,
    dma2: bool = false,
    jpgdec: bool = false,
    reserved2: u2 = 0,
    flitf: bool = false,
    reserved3: u3 = 0,
    fcm: bool = false,
    reserved4: u1 = 0,
    qspi: bool = false,
    reserved5: u1 = 0,
    sdmmc1: bool = false,
    reserved6: u11 = 0,
    dtcm1: bool = false,
    dtcm2: bool = false,
    itcm: bool = false,
    axisram: bool = false
};

pub const RccAhb1 = bitpack struct(u32) {
    dma1: bool = false,
    dma2: bool = false,
    reserved: u3 = 0,
    adc12: bool = false,
    reserved2: u8 = 0,
    art: bool = false,
    eth1mac: bool = false,
    eth1tx: bool = false,
    eth1rx: bool = false,
    reserved3: u7 = 0,
    usb1otghs: bool = false,
    usb1otghsulpi: bool = false,
    usb2otghs: bool = false,
    usb2otghsulpi: bool = false,
    reserved4: u3 = 0
};

pub const RccAhb2 = bitpack struct(u32) {
    dcim: bool = false,
    reserved: u3 = 0,
    crypt: bool = false,
    hash: bool = false,
    rng: bool = false,
    reserved2: u2 = 0,
    sdmmc2: bool = false,
    reserved3: u19 = 0,
    sram1: bool = false,
    sram2: bool = false,
    sram3: bool = false
};

pub const RccAhb4 = bitpack struct(u32) {
    gpioa: bool = false,
    gpiob: bool = false,
    gpioc: bool = false,
    gpiod: bool = false,
    gpioe: bool = false,
    gpiof: bool = false,
    gpiog: bool = false,
    gpioh: bool = false,
    gpioi: bool = false,
    gpioj: bool = false,
    gpiok: bool = false,
    reserved: u8 = 0,
    crc: bool = false,
    reserved2: u1 = 0,
    bdma: bool = false,
    reserved3: u2 = 0,
    adc3: bool = false,
    hsem: bool = false,
    reserved4: u2 = 0,
    bkpram: bool = false,
    reserved5: u3 = 0
};

pub const RccApb3 = bitpack struct(u32) {
    reserved0: u3 = 0,
    ltdc: bool = false,
    reserved1: u28 = 0,
};

pub const RccApb1l = bitpack struct(u32) {
    tim2: bool = false,
    tim3: bool = false,
    tim4: bool = false,
    tim5: bool = false,
    tim6: bool = false,
    tim7: bool = false,
    tim12: bool = false,
    tim13: bool = false,
    tim14: bool = false,
    lptim1: bool = false,
    reserved0: u4 = 0,
    spi2: bool = false,
    spi3: bool = false,
    spdifrx: bool = false,
    usart2: bool = false,
    usart3: bool = false,
    uart4: bool = false,
    uart5: bool = false,
    i2c1: bool = false,
    i2c2: bool = false,
    i2c3: bool = false,
    reserved1: u3 = 0,
    hdmicec: bool = false,
    reserved2: u1 = 0,
    dac12: bool = false,
    usart7: bool = false,
    usart8: bool = false,
};

pub const RccApb1h = bitpack struct(u32) {
    reserved0: u1 = 0,
    crs: bool = false,
    swp: bool = false,
    reserved1: u1 = 0,
    opamp: bool = false,
    mdios: bool = false,
    reserved2: u2 = 0,
    fdcan: bool = false,
    reserved3: u23 = 0,
};

pub const RccApb2 = bitpack struct(u32) {
    tim1: bool = false,
    tim8: bool = false,
    reserved0: u2 = 0,
    usart1: bool = false,
    usart6: bool = false,
    reserved1: u6 = 0,
    spi1: bool = false,
    spi4: bool = false,
    reserved2: u2 = 0,
    tim15: bool = false,
    tim16: bool = false,
    tim17: bool = false,
    reserved3: u1 = 0,
    spi5: bool = false,
    reserved4: u1 = 0,
    sai1: bool = false,
    sai2: bool = false,
    sai3: bool = false,
    reserved5: u3 = 0,
    dfsdm1: bool = false,
    hrtim: bool = false,
    reserved6: u2 = 0,
};

pub const RccApb4 = bitpack struct(u32) {
    reserved0: u1 = 0,
    syscfg: bool = false,
    reserved1: u1 = 0,
    lpuart1: bool = false,
    reserved2: u1 = 0,
    spi6: bool = false,
    reserved3: u1 = 0,
    i2c4: bool = false,
    reserved4: u1 = 0,
    lptim2: bool = false,
    lptim3: bool = false,
    lptim4: bool = false,
    lptim5: bool = false,
    reserved5: u1 = 0,
    comp12: bool = false,
    vref: bool = false,
    reserved6: u5 = 0,
    sai4: bool = false,
    reserved7: u10 = 0,
};

pub const RccBus = extern struct {
    ahb3: RccAhb3,
    ahb1: RccAhb1,
    ahb2: RccAhb2,
    ahb4: RccAhb4,
    apb3: RccApb3,
    apb1l: RccApb1l,
    apb1h: RccApb1h,
    apb2: RccApb2,
    apb4: RccApb4
};

pub const RccRsr = bitpack struct(u32) {
    reserved0: u16 = 0,
    rmvf: bool = false,
    cpurstf: bool = false,
    reserved1: u1 = 0,
    d1rstf: bool = false,
    d2rstf: bool = false,
    borrstf: bool = false,
    pinrstf: bool = false,
    porrstf: bool = false,
    sftrstf: bool = false,
    reserved2: u1 = 0,
    iwdg1rstf: bool = false,
    reserved3: u1 = 0,
    wwdg1rstf: bool = false,
    reserved4: u1 = 0,
    lpwrrstf: bool = false,
    reserved5: u1 = 0,
};

pub const RccEnr = extern struct {
    rsr: RccRsr,
    hp: RccBus,
    reserved: u32,
    lp: RccBus,
    reserved2: [4]u32
};

pub const RccCir = bitpack struct(u32) {
    lsirdy: bool = false,
    lserdy: bool = false,
    hsirdy: bool = false,
    hserdy: bool = false,
    csirdy: bool = false,
    rc48rdy: bool = false,
    pll1rdy: bool = false,
    pll2rdy: bool = false,
    pll3rdy: bool = false,
    lsecss: bool = false,
    hsecss: bool = false,
    reserved0: u21 = 0,
};

pub const RccLseDrv = enum(u2) {
    low = 0,
    medium_low = 1,
    medium_high = 2,
    high = 3
};

pub const RccRtcSrc = enum(u2) {
    off = 0,
    lse = 1,
    lsi = 2,
    hse = 3
};

pub const RccBdcr = bitpack struct(u32) {
    lseon: bool = false,
    lserdy: bool = false,
    lsebyp: bool = false,
    lsedrv: RccLseDrv = .low,
    lsecsson: bool = false,
    lsecssd: bool = false,
    reserved0: u1 = 0,
    rtcsrc: RccRtcSrc = .off,
    reserved1: u5 = 0,
    rtcen: bool = false,
    vswrst: bool = false,
    reserved2: u15 = 0,
};

pub const RccCsr = bitpack struct(u32) {
    lsion: bool = false,
    lsirdy: bool = false,
    reserved0: u30 = 0,
};

pub const RccGcr = bitpack struct(u32) {
    ww1rsc: bool = false,
    reserved0: u31 = 0,
};

pub const RccD3Amr = bitpack struct(u32) {
    bdmaamen: bool = false,
    reserved0: u2 = 0,
    lpuart1amen: bool = false,
    reserved1: u1 = 0,
    spi6amen: bool = false,
    reserved2: u1 = 0,
    i2c4amen: bool = false,
    reserved3: u1 = 0,
    lptim2amen: bool = false,
    lptim3amen: bool = false,
    lptim4amen: bool = false,
    lptim5amen: bool = false,
    reserved4: u1 = 0,
    comp12amen: bool = false,
    vrefamen: bool = false,
    rtcamen: bool = false,
    reserved5: u2 = 0,
    crcamen: bool = false,
    reserved6: u1 = 0,
    sai4amen: bool = false,
    reserved7: u2 = 0,
    adc3amen: bool = false,
    reserved8: u3 = 0,
    bkpsramamen: bool = false,
    sram4amen: bool = false,
    reserved9: u2 = 0,
};

pub const PllInit = struct {
    hse_frequency: usize = 8000000,
    pllm: u6 = 1,
    pllp_frequency: usize = 0,
    pllq_frequency: usize = 0,
    pllr_frequency: usize = 0,
    pll_characteristics: PllCharacteristics = PllCharacteristicsH743
};

pub const RccInit = struct {
    pll1_init: PllInit = .{
        .pllp_frequency = 48000000,
        .pllq_frequency = 48000000
    },
    hsebypass: bool = false,
    hpre: RccD1CfgrPre = .off,
    cpre: RccD1CfgrPre = .off,
    ppre1: RccCfgrPpre = .off,
    ppre2: RccCfgrPpre = .off,
    ppre3: RccCfgrPpre = .off,
    ppre4: RccCfgrPpre = .off
};

pub const RccError = error{
    InvalidConfig,
    InvalidPllm,
    PllFrequencyError
};

pub const RccPll = enum(usize) {
    pll1 = 0,
    pll2 = 1,
    pll3 = 2
};

pub const Rcc = extern struct {
    cr: RccCr,
    hsicfgr: RccHsiCfgr,
    crrcr: u32,
    csicfgr: RccCsiCfgr,
    cfgr: RccCfgr,
    reserved: u32,
    d1cfgr: RccD1Cfgr,
    d2cfgr: RccD2Cfgr,
    d3cfgr: RccD3Cfgr,
    reserved2: u32,
    pllckselr: RccPllCkSelr,
    pllcfgr: RccPllCfgr,
    plldiv: [3]RccPllDiv,
    reserved3: u32,
    d1ccipr: RccD1Ccipr,
    d2ccip1r: RccD2Ccip1r,
    d2ccip2r: RccD2Ccip2r,
    d3ccipr: RccD3Ccipr,
    reserved4: u32,
    cier: RccCir,
    cifr: RccCir,
    cicr: RccCir,
    reserved5: u32,
    bdcr: RccBdcr,
    csr: RccCsr,
    reserved6: u32,
    rstr: RccBus,
    gcr: RccGcr,
    reserved7: u32,
    d3amr: RccD3Amr,
    reserved8: [9]u32,
    enr: [3]RccEnr
};

pub fn lsiOn() void {
    rcc.csr.lsion = true;
    while (!rcc.csr.lsirdy) {
        asm volatile("nop");
    }
}

pub fn lseOn(drv: RccLseDrv) void {
    rcc.bdcr.lsedrv = drv;
    rcc.bdcr.lseon = true;
    while (!rcc.bdcr.lserdy) {
        asm volatile("nop");
    }
}

pub fn hsi48On() void {
    rcc.cr.hsi48on = true;
    while (!rcc.cr.hsi48rdy) {
        asm volatile ("nop");
    }
}

pub fn hseOn(hsebyp: bool) void {
    rcc.cr.hsebyp = hsebyp;
    rcc.cr.hseon = true;
    while (!rcc.cr.hserdy) {
        asm volatile ("nop");
    }
}

pub fn pllOn(pll: RccPll) void {
    switch (pll) {
        .pll1 => {
            rcc.cr.pll1on = true;
            while (!rcc.cr.pll1rdy) {
                asm volatile ("nop");
            }
        },
        .pll2 => {
            rcc.cr.pll2on = true;
            while (!rcc.cr.pll2rdy) {
                asm volatile ("nop");
            }
        },
        .pll3 => {
            rcc.cr.pll3on = true;
            while (!rcc.cr.pll3rdy) {
                asm volatile ("nop");
            }
        }
    }
}

pub fn clockSwitch(sw: RccCfgrSw) void {
    rcc.cfgr1.sw = sw;
    while (rcc.cfgr1.sws != sw) {
        asm volatile ("nop");
    }
}

pub fn pllInit(pll: RccPll, config: *const PllInit) RccError!void {
    if (config.hse_frequency == 0 or config.pllm == 0 or
        (config.pllp_frequency == 0 and config.pllq_frequency == 0 and config.pllr_frequency == 0))
        return RccError.InvalidConfig;

    const refclk = config.hse_frequency / config.pllm;
    if (refclk < 1000000 or refclk > 16000000)
        return RccError.InvalidPllm;

    const medium_vco_frequency_range = refclk < 2000000;

    var pll_min_frequency: usize = undefined;
    var pll_max_frequency: usize = undefined;
    if (medium_vco_frequency_range) {
        pll_min_frequency = PLL_MEDIUM_MIN_FREQUENCY;
        pll_max_frequency = PLL_MEDIUM_MAX_FREQUENCY;
    }
    else {
        pll_min_frequency = config.pll_characteristics.wide_min_frequency;
        pll_max_frequency = config.pll_characteristics.wide_max_frequency;
    }

    var plln = pll_min_frequency / refclk + 1;
    var pll_frequency = refclk * plln;
    var pllp: usize = 1;
    var pllq: usize = 1;
    var pllr: usize = 1;
    while (pll_frequency <= pll_max_frequency) {
        if ((config.pllp_frequency == 0 or pll_frequency % config.pllp_frequency == 0) and
            (config.pllq_frequency == 0 or pll_frequency % config.pllq_frequency == 0) and
            (config.pllr_frequency == 0 or pll_frequency % config.pllr_frequency == 0)) {
            if (config.pllq_frequency != 0)
                pllq = pll_frequency / config.pllq_frequency;
            if (config.pllr_frequency != 0)
                pllr = pll_frequency / config.pllr_frequency;
            if (config.pllp_frequency != 0) {
                pllp = pll_frequency / config.pllp_frequency;
                if (pllp != 0 and pllp & 1 == 0)
                    break;
            } else {
                break;
            }
        }
        pll_frequency += refclk;
        plln += 1;
    }
    if (pll_frequency > pll_max_frequency)
        return RccError.PllFrequencyError;

    var pll_clock_range: RccPllRge = undefined;
    if (refclk < 2000000) {
        pll_clock_range = ._1to2;
    } else if (refclk < 4000000) {
        pll_clock_range = ._2to4;
    } else if (refclk < 8000000) {
        pll_clock_range = ._4to8;
    } else {
        pll_clock_range = ._8to16;
    }

    const pllno = @backingInt(pll);
    rcc.pllcfgr[pllno] = RccPllCfgr{
        .src = .hse,
        .pen = config.pllp_frequency != 0,
        .qen = config.pllq_frequency != 0,
        .ren = config.pllr_frequency != 0,
        .vcosel = medium_vco_frequency_range,
        .rge = pll_clock_range,
        .m = config.pllm
    };

    rcc.plldiv[pllno].divr = RccPllDivr{
        .divn = @truncate(plln - 1),
        .divp = @truncate(pllp - 1),
        .divq = @truncate(pllq - 1),
        .divr = @truncate(pllr - 1)
    };

    pllOn(pll);
}

pub fn init(config: *const RccInit) RccError!void {
    if (config.pll1_init.hse_frequency == 0 or config.pll1_init.pllm == 0 or config.pll1_init.pllp_frequency == 0)
        return RccError.InvalidConfig;

    hseOn(config.hsebypass);

    const cpu_frequency = config.pll1_init.pllp_frequency / config.cpre.toInt();
    const axi_frequency = cpu_frequency / config.hpre.toInt();

    var flash_latency: u4 = 0;
    if (cpu_frequency > 200000000)
    {
        if (cpu_frequency <= 300000000) {
            pwr.setVos(.scale2);
            flash_latency = calculateFlashLatencyVos2(axi_frequency);
        } else {
            pwr.setVos(.scale1);
            flash_latency = calculateFlashLatencyVos1(axi_frequency);
        }
    }
    else {
        pwr.setVos(.scale3);
        flash_latency = calculateFlashLatencyVos3(axi_frequency);
    }

    rcc.d1cfgr = RccD1Cfgr{
        .hpre = config.hpre,
        .d1ppre = config.ppre3,
        .d1cpre = config.cpre,
    };

    rcc.d2cfgr = RccD2Cfgr{
        .d2ppre1 = config.ppre1,
        .d2ppre2 = config.ppre2,
    };

    rcc.d3cfgr = RccD3Cfgr{
        .d3ppre = config.ppre4,
    };

    try pllInit(.pll1, &config.pll1_init);

    const wrhighfreq: u2 = calculateWrhighfreq(flash_latency, axi_frequency);
    flash.flash.acr = flash.FlashAcr{
        .wrhighfreq = wrhighfreq,
        .latency = flash_latency
    };

    clockSwitch(.pll1);
}

pub fn getResetCause() []const u8 {
    const rsr = rcc.enr[0].rsr;
    rcc.enr[0].rsr.rmvf = true; // Clear reset flags after reading
    if (rsr.d1rstf) return "D1 domain on Reset";
    if (rsr.d2rstf) return "D2 domain on Reset";
    if (rsr.borrstf) return "BOR Reset";
    if (rsr.porrstf) return "Power on Reset";
    if (rsr.sftrstf) return "Software Reset";
    if (rsr.iwdg1rstf) return "IWDG1 Reset";
    if (rsr.wwdg1rstf) return "WWDG1 Reset";
    if (rsr.lpwrrstf) return "Low Power Reset";
    if (rsr.pinrstf) return "PIN Reset";
    return "Unknown Reset Cause";
}

//pub fn enableUsbClock(source: RccUsbsel) void {
//    rcc.ccipr4.usbsel = source;
//    rcc.hpenr.apb2.usbfsen = true;
//}

pub fn backupDomainReset() void {
    rcc.bdcr.vswrst = true;
    rcc.bdcr.vswrst = false;
}

fn calculateWrhighfreq(flash_latency: u4, faxi: usize) u2 {
    switch (flash_latency) {
        0 => return 0,
        1 => return 1,
        2 => return if (faxi > 185000000) 2 else 1,
        else => return 2,
    }
}

fn calculateFlashLatencyVos3(faxi: usize) u4 {
  return @truncate((faxi - 1) / 45000000);
}

fn calculateFlashLatencyVos2(hclk: usize) u4 {
  return @truncate((hclk - 1) / 55000000);
}

fn calculateFlashLatencyVos1(hclk: usize) u4 {
  return @truncate((hclk - 1) / 70000000);
}

pub const rcc: *volatile Rcc = @ptrFromInt(RCC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x1F0, @sizeOf(Rcc));
}

const FLASH_BASE = 0x52002000;

pub const FlashAcr = bitpack struct(u32) {
    latency: u3 = 0,
    reserved0: u1 = 0,
    wrhighfreq: u2 = 0,
    reserved1: u26 = 24,
};

pub const FlashCr = bitpack struct(u32) {
    lock: bool = false,
    pg: bool = false,
    ser: bool = false,
    ber: bool = false,
    psize: u2 = 0,
    fw: bool = false,
    start: bool = false,
    snb: u3 = 0,
    reserved0: u4 = 0,
    crc_en: bool = false,
    eopie: bool = false,
    wrperrie: bool = false,
    pgserrie: bool = false,
    strberrie: bool = false,
    reserved1: u1 = 0,
    incerrie: bool = false,
    operrie: bool = false,
    rdperrie: bool = false,
    rdserrie: bool = false,
    sneccerrie: bool = false,
    dbeccerrie: bool = false,
    crcendie: bool = false,
    reserved2: u4 = 0,
};

pub const FlashSr = bitpack struct(u32) {
    bsy: bool = false,
    wbne: bool = false,
    qw: bool = false,
    crc_busy: bool = false,
    reserved0: u12 = 0,
    eop: bool = false,
    wrperr: bool = false,
    pgserr: bool = false,
    strberr: bool = false,
    reserved1: u1 = 0,
    incerr: bool = false,
    operr: bool = false,
    rdperr: bool = false,
    rdserr: bool = false,
    sneccerr1: bool = false,
    dbeccerr: bool = false,
    crcend: bool = false,
    reserved2: u4 = 0,
};

pub const FlashCcr = bitpack struct(u32) {
    reserved0: u16 = 0,
    clr_eop: bool = false,
    clr_wrperr: bool = false,
    clr_pgserr: bool = false,
    clr_strberr: bool = false,
    reserved1: u1 = 0,
    clr_incerr: bool = false,
    clr_operr: bool = false,
    clr_rdperr: bool = false,
    clr_rdserr: bool = false,
    clr_sneccerr: bool = false,
    clr_dbeccerr: bool = false,
    clr_crcend: bool = false,
    reserved2: u4 = 0,
};

pub const FlashOptcr = bitpack struct(u32) {
    optlock: bool = false,
    optstart: bool = false,
    reserved0: u2 = 0,
    mer: bool = false,
    reserved1: u25 = 0,
    optchangeerrie: bool = false,
    swap_bank: bool = false,
};

pub const FlashOptsrCur = bitpack struct(u32) {
    opt_busy: bool = false,
    reserved0: u1 = 0,
    bor_lev: u2 = 0,
    iwdg1_hw: bool = false,
    reserved1: u1 = 0,
    nrst_stop_d1: bool = false,
    nrst_stby_d1: bool = false,
    rdp: u8 = 0,
    reserved2: u1 = 0,
    fz_iwdg_stop: bool = false,
    fz_iwdg_sdby: bool = false,
    st_ram_size: u2 = 0,
    security: bool = false,
    reserved3: u4 = 0,
    rss1: bool = false,
    reserved4: u1 = 0,
    perso_ok: bool = false,
    io_hslv: bool = false,
    optchangeerr: bool = false,
    swap_bank_opt: bool = false,
};

pub const FlashOptsrPrg = bitpack struct(u32) {
    reserved0: u2 = 0,
    bor_lev: u2 = 0,
    iwdg1_hw: bool = false,
    reserved1: u1 = 0,
    nrst_stop_d1: bool = false,
    nrst_stby_d1: bool = false,
    rdp: u8 = 0,
    reserved2: u1 = 0,
    fz_iwdg_stop: bool = false,
    fz_iwdg_sdby: bool = false,
    st_ram_size: u2 = 0,
    security: bool = false,
    reserved3: u4 = 0,
    rss1: bool = false,
    rss2: bool = false,
    reserved4: u1 = 0,
    io_hslv: bool = false,
    reserved5: u1 = 0,
    swap_bank_opt: bool = false,
};

pub const FlashOptccr = bitpack struct(u32) {
    reserved0: u30 = 0,
    clr_optchangeerr: bool = false,
    reserved1: u1 = 0,
};

pub const FlashAr = bitpack struct(u32) {
    area_start: u12 = 0,
    reserved0: u4 = 0,
    area_end: u12 = 0,
    reserved1: u3 = 0,
    dme: bool = false,
};

pub const FlashBoot = bitpack struct(u32) {
    boot_add0: u16,
    boot_add1: u16,
};

pub const FlashCrccr = bitpack struct(u32) {
    crc_sect: u3 = 0,
    reserved0: u4 = 0,
    all_bank: bool = false,
    crc_by_sect: bool = false,
    add_sect: bool = false,
    clean_sect: bool = false,
    reserved1: u5 = 0,
    start_crc: bool = false,
    clean_crc: bool = false,
    reserved2: u2 = 0,
    crc_burst: u2 = 0,
    reserved3: u10 = 0,
};

pub const FlashBank = extern struct {
    acr: FlashAcr,
    keyr: u32,
    optkeyr: u32,
    cr: FlashCr,
    sr: FlashSr,
    ccr: FlashCcr,
    optcr: FlashOptcr,
    cur: FlashOptsrCur,
    prg: FlashOptsrPrg,
    optccr: FlashOptccr,
    prar_cur: FlashAr,
    prar_prg: FlashAr,
    scar_cur: FlashAr,
    scar_prg: FlashAr,
    wspn_cur: u32,
    wspn_prg: u32,
    boot_curr: FlashBoot,
    boot_prgr: FlashBoot,
    reserved1: [2]u32,
    crccr: FlashCrccr,
    crcsaddr: u32,
    crceaddr: u32,
    crcdatar: u32,
    ecc_far: u32,
    reserved2: [39]u32,
};

pub const Flash = extern struct {
    bank: [2]FlashBank,
};

pub const flash: *volatile Flash = @ptrFromInt(FLASH_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x200, @sizeOf(Flash));
}

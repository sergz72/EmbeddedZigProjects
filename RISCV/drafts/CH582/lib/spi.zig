const SPI0_BASE = 0x40004000;

pub const SpiCtrlMod = bitpack struct(u8) {
    mode_slave: bool = false,
    all_clear: bool = true,
    mod_2wire: bool = false,
    mst_sck_mod_slv_cmd_mod: bool = false,
    fifo_dir: bool = false,
    sck_oe: bool = false,
    mosi_oe: bool = false,
    miso_oe: bool = false,
};

pub const SpiCtrlCfg = bitpack struct(u8) {
    dma_enable: bool = false,
    reserved0: u1 = 0,
    dma_loop: bool = false,
    reserved1: u1 = 0,
    auto_if: bool = false,
    bit_order: bool = false,
    mst_dly_en: bool = false,
    reserved2: u1 = 0,
};

pub const SpiInterEn = bitpack struct(u8) {
    ie_cnt_end: bool = false,
    ie_byte_end: bool = false,
    ie_fifo_hf: bool = false,
    ie_dma_end: bool = false,
    ie_fifo_ov: bool = false,
    reserved0: u2 = 0,
    ie_fst_byte: bool = false,
};

pub const SpiRunFlag = bitpack struct(u8) {
    reserved0: u4,
    slv_cmd_act: bool,
    fifo_ready: bool,
    slv_cs_load: bool,
    slv_select: bool,
};

pub const SpiIntFlag = bitpack struct(u8) {
    if_cnt_end: bool = false,
    if_byte_end: bool = false,
    if_fifo_hf: bool = false,
    if_dma_end: bool = false,
    if_fifo_ov: bool = false,
    reserved0: u1 = 0,
    free: bool = true,
    if_fst_byte: bool = false,
};

pub const Spi = extern struct {
    ctrl_mod: SpiCtrlMod,
    ctrl_cfg: SpiCtrlCfg,
    inter_en: SpiInterEn,
    clock_div_slave_pre: u8,
    buffer: u8,
    run_flag: SpiRunFlag,
    int_flag: SpiIntFlag,
    fifo_count: u8,
    reserved0: [4]u8,
    total_cnt: u16,
    reserved1: [2]u8,
    fifo: u8,
    reserved2: [2]u8,
    fifo_count1: u8,
    dma_now: u16,
    reserved3: [2]u8,
    dma_beg: u16,
    reserved4: [2]u8,
    dma_end: u16,
};

pub const spi0: *volatile Spi = @ptrFromInt(SPI0_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x1E, @sizeOf(Spi));
}

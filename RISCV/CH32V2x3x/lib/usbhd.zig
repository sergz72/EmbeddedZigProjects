const USBHD_BASE = 0x40023400;

pub const UsbhdSpeed = enum(u2) {
    full = 0,
    high = 1,
    low = 2
};

pub const UsbhdUsbCtrl = bitpack struct(u8) {
    dma_en: bool = false,
    clr_all: bool = true,
    reset_sie: bool = true,
    int_busy: bool = false,
    dev_pu_en: bool = false,
    speed_type: UsbhdSpeed = .full,
    host_mode: bool = false,
};

pub const UsbhdUhostCtrl = bitpack struct(u8) {
    tx_bus_reset: bool = false,
    tx_bus_suspend: bool = false,
    tx_bus_resume: bool = false,
    remote_wkup: bool = false,
    phy_suspendm: bool = false,
    reserved0: u1 = 0,
    sof_free: bool = false,
    sof_en: bool = false,
};

pub const UsbhdIntEn = bitpack struct(u8) {
    bus_rst_or_detect: bool = false,
    transfer: bool = false,
    suspen: bool = false,
    sof_act: bool = false,
    fifo_ov: bool = false,
    setup_act: bool = false,
    iso_act: bool = false,
    dev_nak: bool = false,
};

pub const UsbhdDevAd = bitpack struct(u8) {
    usb_addr: u7 = 0,
    gp_bit: bool = false,
};

pub const UsbhdUsbSuspend = bitpack struct(u8) {
    usb_sys_mod: u2 = 0,
    usb_wakeup: bool = false,
    reserved0: u1 = 0,
    usb_linestate: u2 = 0,
    reserved1: u2 = 0,
};

pub const UsbhdSpeedType = bitpack struct(u8) {
    speed_type: UsbhdSpeed,
    reserved0: u6,
};

pub const UsbhdMisSt = bitpack struct(u8) {
    split_can: bool,
    attach: bool,
    suspen: bool,
    bus_reset: bool,
    r_fifo_rdy: bool,
    sie_free: bool,
    sof_act: bool,
    sof_pres: bool,
};

pub const UsbhdIntFg = bitpack struct(u8) {
    bus_rst: bool = false,
    transfer: bool = false,
    suspen: bool = false,
    hst_sof: bool = false,
    fifo_ov: bool = false,
    setup_act: bool = true,
    iso_act: bool = false,
    is_nak: bool = false,
};

pub const UsbhdToken = enum(u2) {
    out = 0,
    sof = 1,
    in = 2,
    setup = 3
};

pub const UsbhdIntSt = bitpack struct(u8) {
    h_res_or_endp: u4,
    token: u2,
    tog_ok: bool,
    is_nak: bool,
};

pub const UsbhdUepConfig = bitpack struct(u32) {
    reserved0: u1 = 0,
    t_en: u15 = 0,
    reserved1: u1 = 0,
    r_en: u15 = 0,
};

pub const UsbhdUepType = bitpack struct(u32) {
    reserved0: u1 = 0,
    t_type: u15 = 0,
    reserved1: u1 = 0,
    r_type: u15 = 0,
};

pub const UsbhdUepBufMod = bitpack struct(u32) {
    buf_mod: u16 = 0,
    iso_buf_mod: u16 = 0,
};

pub const UsbhdTog = enum(u2) {
    data0 = 0,
    data1 = 1,
    data2 = 2,
    mdata = 3
};

pub const UsbhdRes = enum(u2) {
    ack = 0,
    nyet = 1,
    nak = 2,
    stall = 3,
};

pub const UsbhdUepCtrl = bitpack struct(u8) {
    res: UsbhdRes = .ack,
    reserved0: u1 = 0,
    tog: UsbhdTog = .data0,
    tog_auto: bool = false,
    reserved1: u2 = 0,
};

pub const UsbhdLen = extern struct {
    len: u16,
    reserved: u16
};

pub const UsbhdUep = extern struct {
    t_len: u16,
    tx_ctrl: UsbhdUepCtrl,
    rx_ctrl: UsbhdUepCtrl,
};

pub const Usbhd = extern struct {
    usb_ctrl: UsbhdUsbCtrl,
    host_ctrl: UsbhdUhostCtrl,
    int_en: UsbhdIntEn,
    dev_ad: UsbhdDevAd,
    frame_no: u16,
    usb_suspend: UsbhdUsbSuspend,
    reserved0: u8,
    speed: UsbhdSpeedType,
    mis_st: UsbhdMisSt,
    int_fg: UsbhdIntFg,
    int_st: UsbhdIntSt,
    rx_len: u16,
    reserved1: u16,
    uep_config: UsbhdUepConfig,
    uep_type: UsbhdUepType,
    uep_bufmod: UsbhdUepBufMod,
    dma0: u32,
    rx_dma: [15]u32,
    tx_dma: [15]u32,
    max_len: [16]UsbhdLen,
    ep: [16]UsbhdUep
};

pub const usbhd: *volatile Usbhd = @ptrFromInt(USBHD_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x118, @sizeOf(Usbhd));
}

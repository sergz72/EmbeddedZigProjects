const USB_BASE = 0x4502A000;

pub const UsbDeviceCtrla = bitpack struct(u8) {
    swrst: bool = false,
    enable: bool = false,
    runstdby: bool = false,
    reserved0: u4 = 0,
    mode: bool = false,
};

pub const UsbDeviceSyncbusy = bitpack struct(u8) {
    swrst: bool,
    enable: bool,
    reserved0: u6,
};

pub const UsbDeviceQosctrl = bitpack struct(u8) {
    cqos: u2 = 3,
    dqos: u2 = 3,
    reserved0: u4 = 0,
};

pub const UsbDeviceSpdconf = enum(u2) {
    fs = 0,
    ls = 1,
};

pub const UsbDeviceLpmhdsk = enum(u2) {
    no = 0,
    ack = 1,
    nyet = 2,
    stall = 3,
};

pub const UsbDeviceCtrlb = bitpack struct(u16) {
    detach: bool = true,
    uprsm: bool = false,
    spdconf: DeviceSpdconf = .fs,
    nreply: bool = false,
    reserved0: u3 = 0,
    opmode2: bool = false,
    gnak: bool = false,
    lpmhdsk: DeviceLpmhdsk = .no,
    reserved1: u4 = 0,
};

pub const UsbDeviceDadd = bitpack struct(u8) {
    dadd: u7 = 0,
    adden: bool = false,
};

pub const UsbDeviceSpeed = enum(u2) {
    fs = 0,
    ls = 1,
    hs = 2,
};

pub const UsbDeviceLinestate = enum(u2) {
    se0_reset = 0,
    fsj_or_lsk = 1,
    fsk_or_lsj = 2,
};

pub const UsbDeviceStatus = bitpack struct(u8) {
    reserved0: u2,
    speed: DeviceSpeed = .fs,
    reserved1: u2,
    linestate: DeviceLinestate = .fsj_or_lsk,
};

pub const UsbDeviceFsmstatus = enum(u8) {
    off = 1,
    on = 2,
    suspen = 4,
    sleep = 8,
    dnresume = 16,
    upresume = 32,
    reset = 64,
};

pub const UsbDeviceFnum = bitpack struct(u16) {
    mfnum: u3,
    fnum: u11,
    reserved0: u1,
    fncerr: bool,
};

pub const UsbDeviceInt = bitpack struct(u16) {
    suspen: bool = false,
    msof: bool = false,
    sof: bool = false,
    eorst: bool = false,
    wakeup: bool = false,
    eorsm: bool = false,
    uprsm: bool = false,
    ramacer: bool = false,
    lpmnyet: bool = false,
    lpmsusp: bool = false,
    reserved0: u6 = 0,
};

pub const UsbDeviceEpintsmry = bitpack struct(u16) {
    epint0: bool,
    epint1: bool,
    epint2: bool,
    epint3: bool,
    epint4: bool,
    epint5: bool,
    epint6: bool,
    epint7: bool,
    reserved0: u8,
};

pub const UsbDevicePadcal = bitpack struct(u16) {
    transp: u5 = 0,
    reserved0: u1 = 0,
    transn: u5 = 0,
    reserved1: u1 = 0,
    trim: u3 = 0,
    reserved2: u1 = 0,
};

pub const UsbDeviceEndpointCfg = bitpack struct(u8) {
    eptype0: u3 = 0,
    reserved0: u1 = 0,
    eptype1: u3 = 0,
    nyetdis: bool = false,
};

pub const UsbDeviceEndpointStatus = bitpack struct(u8) {
    dtglout: bool = false,
    dtglin: bool = false,
    curbk: bool = false,
    reserved0: u1 = 0,
    stallrq0: bool = false,
    stallrq1: bool = false,
    bk0rdy: bool = false,
    bk1rdy: bool = false,
};

pub const DeviceEndpointInt = bitpack struct(u8) {
    trcpt0: bool = false,
    trcpt1: bool = false,
    trfail0: bool = false,
    trfail1: bool = false,
    rxstp: bool = false,
    stall0: bool = false,
    stall1: bool = false,
    reserved0: u1 = 0,
};

pub const UsbDeviceEndpoint = extern struct {
    cfg: UsbDeviceEndpointCfg,
    reserved0: [3]u8,
    statusclr: UsbDeviceEndpointStatus,
    statusset: UsbDeviceEndpointStatus,
    status: UsbDeviceEndpointStatus,
    intflag: DeviceEndpointInt,
    intenclr: DeviceEndpointInt,
    intenset: DeviceEndpointInt,
};

pub const UsbDevice = extern struct {
    ctrla: UsbDeviceCtrla,
    reserved0: u8,
    syncbusy: UsbDeviceSyncbusy,
    qosctrl: UsbDeviceQosctrl,
    reserved1: u32,
    ctrlb: UsbDeviceCtrlb,
    dadd: UsbDeviceDadd,
    reserved2: u8,
    status: UsbDeviceStatus,
    fsmstatus: UsbDeviceFsmstatus,
    reserved3: u16,
    fnum: UsbDeviceFnum,
    reserved4: u16,
    intenclr: UsbDeviceInt,
    reserved5: u16,
    intenset: UsbDeviceInt,
    reserved6: u16,
    intflag: UsbDeviceInt,
    reserved7: u16,
    epintsmry: UsbDeviceEpintsmry,
    reserved8: u16,
    descadd: u32,
    padcal: UsbDevicePadcal,
    reserved9: [107]u16,
    ep: [8]UsbDeviceEndpoint
};

pub const usb_device: *volatile UsbDevice = @ptrFromInt(USB_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x200, @sizeOf(UsbDevice));
}

const USBFS_DEVICE_BASE = 0x50000800;

pub const UsbfsDeviceSpeed = enum(u2) {
    reserved0 = 0,
    reserved1 = 1,
    reserved2 = 2,
    full = 3,
};

pub const UsbfsDeviceDcfg = bitpack struct(u32) {
    ds: UsbfsDeviceSpeed = .reserved0,
    nzlsoh: bool = false,
    reserved0: u1 = 0,
    dar: u7 = 0,
    eopft: u2 = 0,
    reserved1: u19 = 0,
};

pub const UsbfsDeviceDctl = bitpack struct(u32) {
    rwkup: bool = false,
    sd: bool = false,
    gins: bool = false,
    gons: bool = false,
    reserved0: u3 = 0,
    sginak: bool = false,
    cginak: bool = false,
    sgonak: bool = false,
    cgonak: bool = false,
    poif: bool = false,
    reserved1: u20 = 0,
};

pub const UsbfsDeviceDstat = bitpack struct(u32) {
    spst: bool,
    es: UsbfsDeviceSpeed,
    reserved0: u5,
    fnrsof: u14,
    reserved1: u10,
};

pub const UsbfsDeviceDiepinten = bitpack struct(u32) {
    tfen: bool = false,
    epdisen: bool = false,
    reserved0: u1 = 0,
    citoen: bool = false,
    eptxfuden: bool = false,
    reserved1: u1 = 0,
    iepneen: bool = false,
    txfeen: bool = false,
    reserved2: u24 = 0,
};

pub const UsbfsDeviceDoepinten = bitpack struct(u32) {
    tfen: bool = false,
    epdisen: bool = false,
    reserved0: u1 = 0,
    stpfen: bool = false,
    eprxfovren: bool = false,
    reserved1: u1 = 0,
    btbstpen: bool = false,
    reserved2: u25 = 0,
};

pub const UsbfsDeviceInt = bitpack struct(u32) {
    iep: u4 = 0,
    reserved0: u12 = 0,
    oep: u4 = 0,
    reserved1: u12 = 0,
};

pub const UsbfsDeviceDiepctl = bitpack struct(u32) {
    mpl: u11 = 0,
    reserved0: u4 = 0,
    epact: bool = true,
    reserved1: u1 = 0,
    naks: bool = false,
    eptype: u2 = 0,
    reserved2: u1 = 0,
    stall: bool = false,
    txfnum: u4 = 0,
    cnak: bool = false,
    snak: bool = false,
    sd0pid_sevenfrm: bool = false,
    sd1pid_soddfrm: bool = false,
    epd: bool = false,
    epen: bool = false,
};

pub const UsbfsDeviceDiepintf = bitpack struct(u32) {
    tf: bool = false,
    epdis: bool = false,
    reserved0: u1 = 0,
    cito: bool = false,
    eptxfud: bool = false,
    reserved1: u1 = 0,
    iepne: bool = false,
    txfe: bool = true,
    reserved2: u24 = 0,
};

pub const UsbfsDeviceDieplen = bitpack struct(u32) {
    tlen: u19 = 0,
    pcnt: u10 = 0,
    reserved0: u3 = 0,
};

pub const UsbfsDeviceDoepintf = bitpack struct(u32) {
    tf: bool = false,
    epdis: bool = false,
    reserved0: u1 = 0,
    stpf: bool = false,
    eprxfovr: bool = false,
    reserved1: u1 = 0,
    btbstp: bool = false,
    reserved2: u25 = 0,
};

pub const UsbfsDeviceDoeplen = bitpack struct(u32) {
    tlen: u19 = 0,
    pcnt: u10 = 0,
    stpcnt_rxdpid: u2 = 0,
    reserved0: u1 = 0,
};

pub const UsbfsDeviceDoepctl = bitpack struct(u32) {
    mpl: u11 = 0,
    reserved0: u4 = 0,
    epact: bool = false,
    eofrm_dpid: bool = false,
    naks: bool = false,
    eptype: u2 = 0,
    snoop: bool = false,
    stall: bool = false,
    reserved1: u4 = 0,
    cnak: bool = false,
    snak: bool = false,
    sd0pid_sevenfrm: bool = false,
    sd1pid_soddfrm: bool = false,
    epd: bool = false,
    epen: bool = false,
};

pub const UsbfsDeviceInEndpoint = extern struct {
    ctl: UsbfsDeviceDiepctl,
    reserved4: u32,
    intf: UsbfsDeviceDiepintf,
    reserved5: u32,
    len: UsbfsDeviceDieplen,
    reserved6: u32,
    tfstat: u32,
    reserved7: u32,
};

pub const UsbfsDeviceOutEndpoint = extern struct {
    ctl: UsbfsDeviceDoepctl,
    reserved4: u32,
    intf: UsbfsDeviceDoepintf,
    reserved5: u32,
    len: UsbfsDeviceDoeplen,
    reserved6: [3]u32,
};

pub const UsbfsDevice = extern struct {
    dcfg: UsbfsDeviceDcfg,
    dctl: UsbfsDeviceDctl,
    dstat: UsbfsDeviceDstat,
    reserved0: u32,
    diepinten: UsbfsDeviceDiepinten,
    doepinten: UsbfsDeviceDoepinten,
    daepint: UsbfsDeviceInt,
    daepinten: UsbfsDeviceInt,
    reserved1: [2]u32,
    dvbusdt: u32,
    dvbuspt: u32,
    reserved2: u32,
    diepfeinten: u32,
    reserved3: [50]u32,
    in_endpoints: [4]UsbfsDeviceInEndpoint,
    reserved19: [96]u32,
    out_endpoints: [4]UsbfsDeviceOutEndpoint,
};

pub const usbfsdevice: *volatile UsbfsDevice = @ptrFromInt(USBFS_DEVICE_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x380, @sizeOf(UsbfsDevice));
}

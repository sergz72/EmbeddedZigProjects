const PORTS_BASE = 0x44800000;
const PORTS_SEC_BASE = 0x44801000;

const PORT_GROUP_NUMBER = 4;

pub const PortSlewlim = enum(u2) {
    fast = 0,
    slow4 = 1,
    slow8 = 2,
    slow12 = 3,
};

pub const PortWrConfig = bitpack struct(u32) {
    pinmask: u16 = 0,
    pmuxen: bool = false,
    inen: bool = false,
    pullen: bool = false,
    odrain: bool = false,
    slewlim: PortSlewlim = .fast,
    reserved2: u2 = 0,
    pmux: u4 = 0,
    wrpmux: bool = false,
    reserved3: u1 = 0,
    wrpincfg: bool = false,
    hwsel: bool = false
};

pub const PortEvact = enum(u2) {
    out = 0,
    set = 1,
    clr = 2,
    tgl = 3,
};

pub const PortEvent = bitpack struct(u8) {
    pid: u5 = 0,
    evact: PortEvact = .out,
    ei: bool = false
};

pub const PortEvCtrl = bitpack struct(u32) {
    ev0: PortEvent,
    ev1: PortEvent,
    ev2: PortEvent,
    ev3: PortEvent
};

pub const PortFunction = enum(u4) {
    A = 0,
    B = 1,
    C = 2,
    D = 3,
    E = 4,
    G = 6,
    H = 7,
    I = 8,
    J = 9,
    K = 10,
    L = 11,
    M = 12,
    P = 13
};

pub const PortPmux = bitpack struct(u8) {
    pmuxe: PortFunction = .A,
    pmuxo: PortFunction = .A
};

pub const PortPinCfg = bitpack struct(u8) {
    pmuxen: bool = false,
    inen: bool = false,
    pullen: bool = false,
    odrain: bool = false,
    slewlim: PortSlewlim = .fast,
    reserved2: u2 = 0
};

pub const Port = extern struct {
    dir: u32,
    dirclr: u32,
    dirset: u32,
    dirtgl: u32,
    out: u32,
    outclr: u32,
    outset: u32,
    outtgl: u32,
    in: u32,
    ctrl: u32,
    wrconfig: PortWrConfig,
    evctrl: PortEvCtrl,
    pmux: [16]PortPmux,
    pincfg: [32]PortPinCfg,
    intenclr: u32,
    intenset: u32,
    intflag: u32,
    nonsec: u32,
    nschk: u32,
    reserved1: [3]u32,

    pub fn setPmux(self: *volatile Port, pin: u5, pmux: PortFunction) void {
        if (pin & 1 != 0) {
            self.pmux[pin/2].pmuxo = pmux;
        } else {
            self.pmux[pin/2].pmuxe = pmux;
        }
    }
};

pub const ports: *volatile [PORT_GROUP_NUMBER]Port = @ptrFromInt(PORTS_BASE);
pub const ports_sec: *volatile [PORT_GROUP_NUMBER]Port = @ptrFromInt(PORTS_SEC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(128, @sizeOf(Port));
}

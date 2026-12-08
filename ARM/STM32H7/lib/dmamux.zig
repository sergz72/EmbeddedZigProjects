const DMAMUX1_BASE = 0x40020800;
const DMAMUX2_BASE = 0x58025800;

pub const DmamuxPol = enum(u2) {
    no_event = 0,
    rising_edge = 1,
    falling_edge = 2,
    both_edges = 3,
};

pub const DmamuxCcr = bitpack struct(u32) {
    dmareq_id: u7 = 0,
    reserved0: u1 = 0,
    soie: bool = false,
    ege: bool = false,
    reserved1: u6 = 0,
    se: bool = false,
    spol: DmamuxPol = .no_event,
    nbreq: u5 = 0,
    sync_id: u3 = 0,
    reserved2: u5 = 0,
};

pub const DmamuxRcr = bitpack struct(u32) {
    sig_id: u3 = 0,
    reserved0: u5 = 0,
    oie: bool = false,
    reserved1: u7 = 0,
    ge: bool = false,
    gpol: DmamuxPol = .no_event,
    gnbreq: u5 = 0,
    reserved2: u8 = 0,
};

pub const Dmamux = extern struct {
    ccr: [16]DmamuxCcr,
    reserved0: [16]u32,
    csr: u32,
    cfr: u32,
    reserved1: [30]u32,
    rcr: [8]DmamuxRcr,
    reserved2: [8]u32,
    rgsr: u32,
    rgcfr: u32,
};

pub const dmamux1: *volatile Dmamux = @ptrFromInt(DMAMUX1_BASE);
pub const dmamux2: *volatile Dmamux = @ptrFromInt(DMAMUX2_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x148, @sizeOf(Dmamux));
}

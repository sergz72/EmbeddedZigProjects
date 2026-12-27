const FMC_BASE = 0x40022000;

pub const FmcWs = bitpack struct(u32) {
    wscnt: u3 = 0,
    reserved0: u29 = 0,
};

pub const FmcStat0 = bitpack struct(u32) {
    busy: bool = false,
    reserved0: u1 = 0,
    pgerr: bool = false,
    reserved1: u1 = 0,
    wperr: bool = false,
    end: bool = false,
    reserved2: u26 = 0,
};

pub const FmcCtl0 = bitpack struct(u32) {
    pg: bool = false,
    per: bool = false,
    mer: bool = false,
    reserved0: u1 = 0,
    obpg: bool = false,
    ober: bool = false,
    start: bool = false,
    lk: bool = true,
    reserved1: u1 = 0,
    obwpe: bool = false,
    erie: bool = false,
    reserved2: u1 = 0,
    endie: bool = false,
    reserved3: u19 = 0,
};

pub const FmcObctl = bitpack struct(u32) {
    rerr: bool,
    spc: bool,
    user: u8,
    data: u16,
    reserved0: u6,
};

pub const FmcStat1 = bitpack struct(u32) {
    busy: bool = false,
    reserved0: u1 = 0,
    pgerr: bool = false,
    reserved1: u1 = 0,
    wperr: bool = false,
    end: bool = false,
    reserved2: u26 = 0,
};

pub const FmcCtl1 = bitpack struct(u32) {
    pg: bool = false,
    per: bool = false,
    mer: bool = false,
    reserved0: u3 = 0,
    start: bool = false,
    lk: bool = true,
    reserved1: u2 = 0,
    erie: bool = false,
    reserved2: u1 = 0,
    endie: bool = false,
    reserved3: u19 = 0,
};

pub const FmcWsen = bitpack struct(u32) {
    wsen: bool = false,
    reserved0: u31 = 0,
};

pub const Fmc = extern struct {
    ws: FmcWs,
    key: u32,
    obkey: u32,
    stat0: FmcStat0,
    ctl0: FmcCtl0,
    addr0: u32,
    reserved0: u32,
    obctl: FmcObctl,
    wpr: u32,
    reserved1: [8]u32,
    key1: u32,
    reserved2: u32,
    stat1: FmcStat1,
    ctl1: FmcCtl1,
    addr1: u32,
    reserved3: [41]u32,
    wsen: FmcWsen,
    pid: u32,
};

pub const fmc: *volatile Fmc = @ptrFromInt(FMC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x104, @sizeOf(Fmc));
}

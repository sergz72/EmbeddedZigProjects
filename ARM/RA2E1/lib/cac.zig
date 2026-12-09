const mstp = @import("mstp");

const CAC_BASE = 0x40044600;

pub const Cacr0 = bitpack struct(u8) {
    cfme: bool = false,
    reserved: u7 = 0,
};

pub const CacCs = enum(u3) {
    main_clock = 0,
    sub_clock = 1,
    hoco = 2,
    moco = 3,
    loco = 4,
    pclkb = 5,
    iwdtclk = 6,
};

pub const CacTcss = enum(u2) {
    div1 = 0,
    div4 = 1,
    div8 = 2,
    div32 = 3,
};

pub const CacEdges = enum(u2) {
    rising_edge = 0,
    falling_edge = 1,
    both_edges = 2,
};

pub const Cacr1 = bitpack struct(u8) {
    cacrefe: bool = false,
    fmcs: CacCs = .main_clock,
    tcss: CacTcss = .div1,
    edges: CacEdges = .rising_edge,
};

pub const CacRcds = enum(u2) {
    div32 = 0,
    div128 = 1,
    div1024 = 2,
    div8192 = 3,
};

pub const CacDfs = enum(u2) {
    disable = 0,
    sampling_clock = 1,
    sampling_clock_div4 = 2,
    sampling_clock_div16 = 3,
};

pub const Cacr2 = bitpack struct(u8) {
    rps: bool = false,
    rscs: CacCs = .main_clock,
    rcds: CacRcds = .div32,
    dfs: CacDfs = .disable,
};

pub const CacCaicr = bitpack struct(u8) {
    ferrie: bool = false,
    mendie: bool = false,
    ovfie: bool = false,
    reserved: u1 = 0,
    ferrfcl: bool = false,
    mendfcl: bool = false,
    ovffcl: bool = false,
    reserved2: u1 = 0,
};

pub const CacCastr = bitpack struct(u8) {
    ferrf: bool,
    mendf: bool,
    ovff: bool,
    reserved0: u5,
};

pub const Cac = extern struct {
    cacr0: Cacr0,
    cacr1: Cacr1,
    cacr2: Cacr2,
    caicr: CacCaicr,
    castr: CacCastr,
    reserved0: u8,
    caulvr: u16,
    callvr: u16,
    cacntbr: u16,
};

pub fn measure(source: CacCs, source_divider: CacTcss, reference: CacCs, reference_frequency: usize, reference_divider: CacRcds) ?usize {
    cac.cacr0 = Cacr0{};
    cac.cacr1 = Cacr1{.fmcs = source, .tcss = source_divider};
    cac.cacr2 = Cacr2{.rscs = reference, .rcds = reference_divider, .rps = true};
    cac.caicr = CacCaicr{}; // disable all interrupts
    cac.caicr = CacCaicr{.ferrfcl = true, .mendfcl = true, .ovffcl = true}; // clear all flags
    cac.cacr0 = Cacr0{.cfme = true}; // enable measurement
    while (!cac.castr.mendf) {
        asm volatile ("nop");
    }
    cac.cacr0 = Cacr0{};
    if (cac.castr.ovff) {
        return null;
    }
    const fref = switch (reference_divider) {
        .div32 => reference_frequency / 32,
        .div128 => reference_frequency / 128,
        .div1024 => reference_frequency / 1024,
        .div8192 => reference_frequency / 8192,
    };
    const f = fref * cac.cacntbr * switch (source_divider) {
        .div1 => @as(usize, 1),
        .div4 => @as(usize, 4),
        .div8 => @as(usize, 8),
        .div32 => @as(usize, 32),
    };
    return f;
}
pub const cac: *volatile Cac = @ptrFromInt(CAC_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x0C, @sizeOf(Cac));
}

const EXTI_BASE = 0x58000000;

pub const ExtiD3pmr1 = bitpack struct(u32) {
    mr0: bool = false,
    mr1: bool = false,
    mr2: bool = false,
    mr3: bool = false,
    mr4: bool = false,
    mr5: bool = false,
    mr6: bool = false,
    mr7: bool = false,
    mr8: bool = false,
    mr9: bool = false,
    mr10: bool = false,
    mr11: bool = false,
    mr12: bool = false,
    mr13: bool = false,
    mr14: bool = false,
    mr15: bool = false,
    reserved0: u3 = 0,
    mr19: bool = false,
    mr20: bool = false,
    mr21: bool = false,
    reserved1: u3 = 0,
    mr25: bool = false,
    reserved2: u6 = 0,
};

pub const ExtiD3pcr1h = bitpack struct(u32) {
    reserved0: u6 = 0,
    pcs19: u2 = 0,
    pcs20: u2 = 0,
    pcs21: u2 = 0,
    reserved1: u6 = 0,
    pcs25: u2 = 0,
    reserved2: u12 = 0,
};

pub const ExtiTsr2 = bitpack struct(u32) {
    reserved0: u17 = 0,
    tr49: bool = false,
    reserved1: u1 = 0,
    tr51: bool = false,
    reserved2: u12 = 0,
};

pub const ExtiSwier2 = bitpack struct(u32) {
    reserved0: u17 = 0,
    swier49: bool = false,
    reserved1: u1 = 0,
    swier51: bool = false,
    reserved2: u12 = 0,
};

pub const ExtiD3pmr2 = bitpack struct(u32) {
    reserved0: u2 = 0,
    mr34: bool = false,
    mr35: bool = false,
    reserved1: u5 = 0,
    mr41: bool = false,
    reserved2: u6 = 0,
    mr48: bool = false,
    mr49: bool = false,
    mr50: bool = false,
    mr51: bool = false,
    mr52: bool = false,
    mr53: bool = false,
    reserved3: u10 = 0,
};

pub const ExtiD3pcr2l = bitpack struct(u32) {
    reserved0: u4 = 0,
    pcs34: u2 = 0,
    pcs35: u2 = 0,
    reserved1: u10 = 0,
    pcs41: u2 = 0,
    reserved2: u12 = 0,
};

pub const ExtiRtsr3 = bitpack struct(u32) {
    reserved0: u18 = 0,
    tr82: bool = false,
    reserved1: u1 = 0,
    tr84: bool = false,
    tr85: bool = false,
    tr86: bool = false,
    reserved2: u9 = 0,
};

pub const ExtiFtsr3 = bitpack struct(u32) {
    reserved0: u18 = 0,
    tr82: bool = false,
    reserved1: u1 = 0,
    tr84: bool = false,
    tr85: bool = false,
    tr86: bool = false,
    reserved2: u9 = 0,
};

pub const ExtiSwier3 = bitpack struct(u32) {
    reserved0: u18 = 0,
    swier82: bool = false,
    reserved1: u1 = 0,
    swier84: bool = false,
    swier85: bool = false,
    swier86: bool = false,
    reserved2: u9 = 0,
};

pub const ExtiD3pmr3 = bitpack struct(u32) {
    reserved0: u24 = 0,
    mr88: bool = false,
    reserved1: u7 = 0,
};

pub const ExtiD3pcr3h = bitpack struct(u32) {
    reserved0: u18 = 0,
    pcs88: u2 = 0,
    reserved1: u12 = 0,
};

pub const ExtiCpr2 = bitpack struct(u32) {
    reserved0: u17,
    pr49: bool,
    reserved1: u1,
    pr51: bool,
    reserved2: u12,
};

pub const ExtiCimr3 = bitpack struct(u32) {
    mr64: bool,
    mr65: bool,
    mr66: bool,
    mr67: bool,
    mr68: bool,
    mr69: bool,
    mr70: bool,
    mr71: bool,
    mr72: bool,
    mr73: bool,
    mr74: bool,
    mr75: bool,
    mr76: bool,
    mr77: bool,
    mr78: bool,
    mr79: bool,
    mr80: bool,
    reserved0: u1,
    mr82: bool,
    reserved1: u1,
    mr84: bool,
    mr85: bool,
    mr86: bool,
    mr87: bool,
    mr88: bool,
    reserved2: u7,
};

pub const ExtiCemr3 = bitpack struct(u32) {
    mr64: bool,
    mr65: bool,
    mr66: bool,
    mr67: bool,
    mr68: bool,
    mr69: bool,
    mr70: bool,
    mr71: bool,
    mr72: bool,
    mr73: bool,
    mr74: bool,
    mr75: bool,
    mr76: bool,
    mr77: bool,
    mr78: bool,
    mr79: bool,
    mr80: bool,
    reserved0: u1,
    mr82: bool,
    reserved1: u1,
    mr84: bool,
    mr85: bool,
    mr86: bool,
    mr87: bool,
    mr88: bool,
    reserved2: u7,
};

pub const ExtiCpr3 = bitpack struct(u32) {
    reserved0: u18,
    pr82: bool,
    reserved1: u1,
    pr84: bool,
    pr85: bool,
    pr86: bool,
    reserved2: u9,
};

pub const ExtiCh = extern struct {
    imr1: u32,
    emr1: u32,
    pr1: u32,
    reserved4: u32,
    imr2: u32,
    emr2: u32,
    pr2: ExtiCpr2,
    reserved5: u32,
    imr3: ExtiCimr3,
    emr3: ExtiCemr3,
    pr3: ExtiCpr3,
    reserved: [5]u32
};

pub const Exti = extern struct {
    rtsr1: u32,
    ftsr1: u32,
    swier1: u32,
    d3pmr1: ExtiD3pmr1,
    d3pcr1l: u32,
    d3pcr1h: ExtiD3pcr1h,
    reserved0: [2]u32,
    rtsr2: u32,
    ftsr2: u32,
    swier2: ExtiSwier2,
    d3pmr2: ExtiD3pmr2,
    d3pcr2l: ExtiD3pcr2l,
    d3pcr2h: u32,
    reserved1: [2]u32,
    rtsr3: ExtiRtsr3,
    ftsr3: ExtiFtsr3,
    swier3: ExtiSwier3,
    d3pmr3: ExtiD3pmr3,
    reserved2: u32,
    d3pcr3h: ExtiD3pcr3h,
    reserved3: [10]u32,
    ch: [2]ExtiCh
};

pub const exti: *volatile Exti = @ptrFromInt(EXTI_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x100, @sizeOf(Exti));
}

const PMU_BASE = 0x40007000;

pub const PmuLden = enum(u2) {
    disabled = 0,
    enabled = 3,
};

pub const PmuLdovs = enum(u2) {
    low = 1,
    mid = 2,
    high = 3,
};

pub const PmuLvdt = enum(u3) {
    _2v1 = 0,
    _2v3 = 1,
    _2v4 = 2,
    _2v6 = 3,
    _2v7 = 4,
    _2v9 = 5,
    _3v0 = 6,
    _3v1 = 7,
};

pub const PmuCtl = bitpack struct(u32) {
    ldolp: bool = false,
    stbmod: bool = false,
    wurst: bool = false,
    stbrst: bool = false,
    lvden: bool = false,
    lvdt: PmuLvdt = ._2v1,
    bkpwen: bool = false,
    reserved0: u1 = 0,
    ldlp: bool = false,
    ldnp: bool = false,
    reserved1: u2 = 0,
    ldovs: PmuLdovs = .high,
    hden: bool = false,
    hds: bool = false,
    lden: PmuLden = .disabled,
    reserved2: u12 = 0,
};

pub const PmuLdrf = enum(u2) {
    normal = 0,
    low = 3,
};

pub const PmuCs = bitpack struct(u32) {
    wuf: bool = false,
    stbf: bool = false,
    lvdf: bool = false,
    reserved0: u5 = 0,
    wupen: bool = false,
    reserved1: u5 = 0,
    ldovsrf: bool = false,
    reserved2: u1 = 0,
    hdrf: bool = false,
    hdsrf: bool = false,
    ldrf: PmuLdrf = .normal,
    reserved3: u12 = 0,
};

pub const Pmu = extern struct {
    ctl: PmuCtl,
    cs: PmuCs,
};

pub const pmu: *volatile Pmu = @ptrFromInt(PMU_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(8, @sizeOf(Pmu));
}

const HRTIM_MASTER_BASE = 0x40017400;

pub const HrtimMasterMcr = bitpack struct(u32) {
    ck_psc: u3 = 0,
    cont: bool = false,
    retrig: bool = false,
    half: bool = false,
    reserved0: u2 = 0,
    sync_in: u2 = 0,
    syncrstm: bool = false,
    syncstrtm: bool = false,
    sync_out: u2 = 0,
    sync_src: u2 = 0,
    mcen: bool = false,
    tacen: bool = false,
    tbcen: bool = false,
    tccen: bool = false,
    tdcen: bool = false,
    tecen: bool = false,
    reserved1: u3 = 0,
    dacsync: u2 = 0,
    preen: bool = false,
    reserved2: u1 = 0,
    mrepu: bool = false,
    brstdma: u2 = 0,
};

pub const HrtimMasterMir = bitpack struct(u32) {
    mcmp1: bool = false,
    mcmp2: bool = false,
    mcmp3: bool = false,
    mcmp4: bool = false,
    mrep: bool = false,
    sync: bool = false,
    mupd: bool = false,
    reserved0: u25 = 0,
};

pub const HrtimMasterMdier4 = bitpack struct(u32) {
    mcmp1ie: bool = false,
    mcmp2ie: bool = false,
    mcmp3ie: bool = false,
    mcmp4ie: bool = false,
    mrepie: bool = false,
    syncie: bool = false,
    mupdie: bool = false,
    reserved0: u9 = 0,
    mcmp1de: bool = false,
    mcmp2de: bool = false,
    mcmp3de: bool = false,
    mcmp4de: bool = false,
    mrepde: bool = false,
    syncde: bool = false,
    mupdde: bool = false,
    reserved1: u9 = 0,
};

pub const HrtimMaster = extern struct {
    mcr: HrtimMasterMcr,
    misr: HrtimMasterMir,
    micr: HrtimMasterMir,
    mdier4: HrtimMasterMdier4,
    mcntr: u32,
    mper: u32,
    mrep: u32,
    mcmp1r: u32,
    reserved0: u32,
    mcmp2r: u32,
    mcmp3r: u32,
    mcmp4r: u32,
};

pub const hrtim_master: *volatile HrtimMaster = @ptrFromInt(HRTIM_MASTER_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x30, @sizeOf(HrtimMaster));
}

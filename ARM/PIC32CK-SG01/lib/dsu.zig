const DSU_BASE = 0x44000000;

pub const DsuCmd = enum(u16) {
    noop = 0,
    crc32 = 0xA500,
    mbist = 0xA501,
    mset = 0xA502,
};

pub const DsuCtrl = bitpack struct(u32) {
    swrst: bool = false,
    reserved0: u15 = 0,
    cmd: DsuCmd = .noop,
};

pub const DsuCfg = bitpack struct(u32) {
    dccdmalevel0: bool = false,
    dccdmalevel1: bool = false,
    mbfi: bool = false,
    reserved0: u5 = 0,
    misc: u24 = 0,
};

pub const DsuMbfi0 = bitpack struct(u32) {
    bidx: u5 = 0,
    reserved0: u1 = 0,
    ammod: bool = false,
    ftype: bool = false,
    ammsk: u24 = 0,
};

pub const DsuStatusa = bitpack struct(u32) {
    done: bool = false,
    fail: bool = false,
    berr: bool = false,
    perr: bool = false,
    reserved0: u4 = 0,
    crstext0: bool = false,
    crstext1: bool = false,
    reserved1: u6 = 0,
    brext0: bool = false,
    brext1: bool = false,
    reserved2: u14 = 0,
};

pub const DsuStatusb = bitpack struct(u32) {
    bccd0: bool,
    bccd1: bool,
    dccd0: bool,
    dccd1: bool,
    reserved0: u4,
    dbgpres: bool,
    reserved1: u1,
    hpe: bool,
    reserved2: u21,
};

pub const DsuState = enum(u5) {
    idle = 0,
    crc32 = 1,
    mset = 4,
    mbist_fill = 8,
    mbist_set1 = 9,
    mbist_set2 = 10,
    mbist_set2b = 11,
    mbist_clear1 = 12,
    mbist_clear2 = 13,
    mbist_clear2b = 14,
    mbist_read = 15,
};

pub const DsuStatusc = bitpack struct(u32) {
    state: DsuState = .idle,
    reserved0: u3,
    index: u5,
    reserved1: u19,
};

pub const DsuDid = bitpack struct(u32) {
    marker: bool,
    manid: u11,
    devsel: u8,
    product: u8,
    revision: u4,
};

pub const DsuCpu = enum(u2) {
    secured = 0,
    ns_debug = 1,
    full_debug = 2,
    unimplemented = 3,
};

pub const DsuDal = bitpack struct(u32) {
    cpu0: DsuCpu = .secured,
    cpu1: DsuCpu = .secured,
    reserved0: u28,
};

pub const DsuEntry = bitpack struct(u32) {
    epres: bool,
    fmt: bool,
    reserved0: u10,
    addoff: u20,
};

pub const DsuMemtype = bitpack struct(u32) {
    smemp: bool,
    reserved0: u31,
};

pub const DsuPid4 = bitpack struct(u32) {
    jepcc: u4,
    fkbc: u4,
    reserved0: u24,
};

pub const DsuPid0 = bitpack struct(u32) {
    partnbl: u8,
    reserved0: u24,
};

pub const DsuPid1 = bitpack struct(u32) {
    partnbh: u4,
    jepidcl: u4,
    reserved0: u24,
};

pub const DsuPid2 = bitpack struct(u32) {
    jepidch: u3,
    jepu: bool,
    revision: u4,
    reserved0: u24,
};

pub const DsuPid3 = bitpack struct(u32) {
    cusmod: u4,
    revand: u4,
    reserved0: u24,
};

pub const DsuCid0 = bitpack struct(u32) {
    preambleb0: u8,
    reserved0: u24,
};

pub const DsuCid1 = bitpack struct(u32) {
    preamble: u4,
    cclass: u4,
    reserved0: u24,
};

pub const DsuCid2 = bitpack struct(u32) {
    preambleb2: u8,
    reserved0: u24,
};

pub const DsuCid3 = bitpack struct(u32) {
    preambleb3: u8,
    reserved0: u24,
};

pub const Dsu = extern struct {
    ctrl: DsuCtrl,
    addr: u32,
    length: u32,
    data: u32,
    cfg: DsuCfg,
    mbfi0: DsuMbfi0,
    mbfi1: u32,
    reserved2: [57]u32,
    statusa: DsuStatusa,
    statusb: DsuStatusb,
    statusc: DsuStatusc,
    reserved3: u32,
    bcc: [2]u32,
    dcc: [2]u32,
    did: DsuDid,
    dal: DsuDal,
    reserved6: [950]u32,
    entry: [8]DsuEntry,
    reserved7: [1003]u32,
    memtype: DsuMemtype,
    pid4: DsuPid4,
    pid5: u32,
    pid6: u32,
    pid7: u32,
    pid0: DsuPid0,
    pid1: DsuPid1,
    pid2: DsuPid2,
    pid3: DsuPid3,
    cid0: DsuCid0,
    cid1: DsuCid1,
    cid2: DsuCid2,
    cid3: DsuCid3,
};

pub const DsuError = error {
    BusError,
    Failure,
    ProtectionError
};

pub fn crc32(data: []const u32) DsuError!u32 {
    dsu.addr = @intFromPtr(data.ptr);
    dsu.length = data.len * 4;
    dsu.data = 0xFFFFFFFF; // initial value
    dsu.statusa = DsuStatusa{.done = true, .berr = true, .fail = true, .perr = true};
    dsu.ctrl = DsuCtrl{.cmd = .crc32};
    while (true) {
        if (dsu.statusa.berr) return DsuError.BusError;
        if (dsu.statusa.fail) return DsuError.Failure;
        if (dsu.statusa.perr) return DsuError.ProtectionError;
        if (dsu.statusa.done) break;
    }
    return dsu.data;
}

pub const dsu: *volatile Dsu = @ptrFromInt(DSU_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x2000, @sizeOf(Dsu));
}

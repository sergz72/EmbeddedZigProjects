const std = @import("std");

const CAU_BASE = 0x4C060000;

pub const CauCcmph = enum(u2) {
    prepare = 0,
    aad = 1,
    encryption_decryption = 2,
    tag = 3
};

pub const CauKeyMode = enum(u2) {
    _128bit = 0,
    _192bit = 1,
    _256bit = 2,
};

pub const CauDataMode = enum(u2) {
    no_swap = 0,
    half_word_swap = 1,
    byte_swap = 2,
    bit_swap = 3
};

pub const CauAlgorithm = enum(u4) {
    tdes_ecb = 0,
    tdes_cbc = 1,
    des_ecb = 2,
    des_cbc = 3,
    aes_ecb = 4,
    aes_cbc = 5,
    aes_ctr = 6,
    aes_key_derivation = 7,
    aes_gcm = 8,
    aes_ccm = 9,
    aes_cfb = 10,
    aes_ofb = 11,
};

pub const CauCtl = bitpack struct(u32) {
    reserved0: u2 = 0,
    caudir: bool = false,
    algm: u3 = 0,
    datam: CauDataMode = .no_swap,
    keym: CauKeyMode = ._128bit,
    reserved1: u4 = 0,
    fflush: bool = false,
    cauen: bool = false,
    gcm_ccmph: CauCcmph = .prepare,
    reserved2: u1 = 0,
    algm_3: u1 = 0,
    reserved3: u12 = 0,
};

pub const CauStat0 = bitpack struct(u32) {
    iem: bool = true,
    inf: bool = true,
    one: bool = false,
    ofu: bool = false,
    busy: bool = false,
    reserved0: u27 = 0,
};

pub const CauDmaen = bitpack struct(u32) {
    dmaien: bool = false,
    dmaoen: bool = false,
    reserved0: u30 = 0,
};

pub const CauInten = bitpack struct(u32) {
    iinten: bool = false,
    ointen: bool = false,
    reserved0: u30 = 0,
};

pub const CauStat1 = bitpack struct(u32) {
    ista: bool = true,
    osta: bool = false,
    reserved0: u30 = 0,
};

pub const CauIntf = bitpack struct(u32) {
    iintf: bool = false,
    ointf: bool = false,
    reserved0: u30 = 0,
};

pub const Cau = extern struct {
    ctl: CauCtl,
    stat0: CauStat0,
    di: u32,
    do: u32,
    dmaen: CauDmaen,
    inten: CauInten,
    stat1: CauStat1,
    intf: CauIntf,
    key: [8]u32,
    iv: [4]u32,
    gcmccmctxs: [8]u32,
    gcmctxs: [8]u32,
};

pub fn setKey(key: []const u8) bool {
    if (key.len != 16 and key.len != 32) {
        return false;
    }
    var idx: usize = 0;
    var keyidx: usize = 8 - key.len / 4;
    while (idx < key.len) : (idx += 4) {
        const k = std.mem.readInt(u32, key[idx..][0..4], .big);
        cau.key[keyidx] = k;
        keyidx += 1;
    }
    return true;
}

pub fn setIv(iv: []const u8) bool {
    if (iv.len != 16) {
        return false;
    }
    var idx: usize = 0;
    var ividx: usize = 0;
    while (idx < iv.len) : (idx += 4) {
        const k = std.mem.readInt(u32, iv[idx..][0..4], .big);
        cau.iv[ividx] = k;
        ividx += 1;
    }
    return true;
}

pub fn config(algorithm: CauAlgorithm, key_mode: CauKeyMode, decrypt: bool) void {
    const alg = @backingInt(algorithm);
    cau.ctl = CauCtl{
        .algm = @truncate(alg),
        .algm_3 = @truncate(alg >> 3),
        .keym = key_mode,
        .caudir = decrypt,
        .datam = .byte_swap
    };
}

pub fn fifoFlush() void {
    cau.ctl.fflush = true;
}

pub fn enable() void {
    cau.ctl.cauen = true;
}

pub fn disable() void {
    cau.ctl.cauen = false;
}

fn processBlock(data: []const u8, output: []u8) bool {
    if (data.len < 16 or output.len < 16) {
        return false;
    }
    var idx: usize = 0;
    while (idx < 16) : (idx += 4) {
        const d = std.mem.readInt(u32, data[idx..][0..4], .little);
        while (!cau.stat0.inf) {
            asm volatile ("nop");
        }
        cau.di = d;
    }
    idx = 0;
    while (idx < 16) : (idx += 4) {
        while (!cau.stat0.one) {
            asm volatile ("nop");
        }
        const d = cau.do;
        std.mem.writeInt(u32, output[idx..][0..4], d, .little);
    }
    return true;
}

pub fn processBlocks(data: []const u8, output: []u8) bool {
    if (data.len != output.len or data.len & 0x0F != 0) {
        return false;
    }
    if (data.len == 0) {
        return true;
    }
    fifoFlush();
    enable();
    defer disable();
    var i: usize = 0;
    while (i < data.len) : (i += 16) {
        if (!processBlock(data[i..], output[i..])) {
            return false;
        }
    }
    return true;
}

pub fn key_derivation(key: []const u8) bool {
    config(.aes_key_derivation, if (key.len == 32) ._256bit else ._128bit, true);
    if (!setKey(key)) return false;
    enable();
    while (cau.stat0.busy or cau.ctl.cauen) {
        asm volatile ("nop");
    }
    return true;
}

pub fn setAlgorithm(algorithm: CauAlgorithm) void {
    const alg = @backingInt(algorithm);
    cau.ctl.algm = @truncate(alg);
    cau.ctl.algm_3 = @truncate(alg >> 3);
}

pub const cau: *volatile Cau = @ptrFromInt(CAU_BASE);

test "sizeof test" {
    try std.testing.expectEqual(0x90, @sizeOf(Cau));
}

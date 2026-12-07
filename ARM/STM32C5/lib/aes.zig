const std = @import("std");

const AES_BASE = 0x420C0000;

pub const AesDatatype = enum(u2) {
    no_swap = 0,
    half_word_swap = 1,
    byte_swap = 2,
    bit_level_swap = 3
};

pub const AesMode = enum(u2) {
    encryption = 0,
    key_derivation = 1,
    decryption = 2
};

pub const AesCphase = enum(u2) {
    init = 0,
    header = 1,
    payload = 2,
    final = 3
};

pub const AesKmod = enum(u2) {
    normal = 0,
    shared = 2
};

pub const AesCr = bitpack struct(u32) {
    en: bool = false,
    datatype: AesDatatype = .no_swap,
    mode: AesMode = .encryption,
    chmod: u2 = 0,
    reserved0: u4 = 0,
    dmainen: bool = false,
    dmaouten: bool = false,
    cphase: AesCphase = .init,
    reserved1: u1 = 0,
    chmod_2: u1 = 0,
    reserved2: u1 = 0,
    keysize: bool = false,
    reserved3: u1 = 0,
    npblb: u4 = 0,
    kmod: AesKmod = .normal,
    reserved4: u5 = 0,
    iprst: bool = false,
};

pub const AesSr = bitpack struct(u32) {
    reserved0: u1,
    rderrf: bool,
    wrerrf: bool,
    busy: bool,
    reserved1: u3,
    keyvalid: bool,
    reserved2: u24,
};

pub const AesIr = bitpack struct(u32) {
    ccf: bool = false,
    rweif: bool = false,
    keif: bool = false,
    reserved0: u29 = 0,
};

pub const AesChMode = enum(u3) {
    ecb = 0,
    cbc = 1,
    ctr = 2,
    gcm = 3,
    ccm = 4
};

pub const AesError = error {
    InvalidKeyLength,
    InvalidDataLength,
    InvalidIvLength,
    WriteError,
    ReadError,
    InvalidKey
};

pub const Aes = extern struct {
    cr: AesCr,
    sr: AesSr,
    dinr: u32,
    doutr: u32,
    keyr03: [4]u32,
    ivr: [4]u32,
    keyr47: [4]u32,
    suspr: [8]u32,
    reserved0: [168]u32,
    ier: AesIr,
    isr: AesIr,
    icr: AesIr,
};

pub fn enable() void {
    aes.cr.en = true;
}

pub fn disable() void {
    aes.cr.en = false;
}

pub fn waitCCF() AesError!void {
    defer aes.icr = AesIr{ .ccf = true, .keif = true, .rweif = true };
    while (true) {
        const isr = aes.isr;
        if (isr.ccf) {
            return;
        }
        if (isr.rweif) {
            if (aes.sr.rderrf) {
                return AesError.ReadError;
            }
            return AesError.WriteError;
        }
        if (isr.keif) {
            return AesError.InvalidKey;
        }
    }
}

pub fn setKey(key: []const u8) AesError!void {
    var idx: usize = 0;
    if (key.len == 16) {
        while (idx < key.len) : (idx += 4) {
            const k = std.mem.readInt(u32, key[idx..][0..4], .big);
            switch (idx) {
                0 => aes.keyr03[3] = k,
                4 => aes.keyr03[2] = k,
                8 => aes.keyr03[1] = k,
                12 => aes.keyr03[0] = k,
                else => {},
            }
        }
    } else if (key.len == 32) {
        while (idx < key.len) : (idx += 4) {
            const k = std.mem.readInt(u32, key[idx..][0..4], .big);
            switch (idx) {
                0 => aes.keyr47[3] = k,
                4 => aes.keyr47[2] = k,
                8 => aes.keyr47[1] = k,
                12 => aes.keyr47[0] = k,
                16 => aes.keyr03[3] = k,
                20 => aes.keyr03[2] = k,
                24 => aes.keyr03[1] = k,
                28 => aes.keyr03[0] = k,
                else => {},
            }
        }
    } else {
        return AesError.InvalidKeyLength;
    }
    if (!aes.sr.keyvalid) {
        return AesError.InvalidKey;
    }
}

pub fn setIv(iv: []const u8) AesError!void {
    if (iv.len != 16) {
        return AesError.InvalidIvLength;
    }
    var idx: usize = 0;
    var iv_idx: usize = 4;
    while (idx < iv.len) : (idx += 4) {
        const v = std.mem.readInt(u32, iv[idx..][0..4], .big);
        iv_idx -= 1;
        aes.ivr[iv_idx] = v;
    }
}

pub fn setDataIn(data: []const u8) AesError!void {
    if (data.len < 16) {
        return AesError.InvalidDataLength;
    }
    var idx: usize = 0;
    while (idx < 16) : (idx += 4) {
        const d = std.mem.readInt(u32, data[idx..][0..4], .big);
        aes.dinr = d;
    }
}

pub fn getDataOut(data: []u8) AesError!void {
    if (data.len < 16) {
        return AesError.InvalidDataLength;
    }
    var idx: usize = 0;
    while (idx < 16) : (idx += 4) {
        const d = aes.doutr;
        std.mem.writeInt(u32, data[idx..][0..4], d, .big);
    }
}

pub fn initWithKey(ch_mode: AesChMode, mode: AesMode, key: []const u8) AesError!void {
    const mode_int = @backingInt(ch_mode);
    if (key.len == 16) {
        aes.cr = AesCr{.chmod = @truncate(mode_int), .chmod_2 = @truncate(mode_int >> 2), .keysize = false, .mode = mode};
    } else if (key.len == 32) {
        aes.cr = AesCr{.chmod = @truncate(mode_int), .chmod_2 = @truncate(mode_int >> 2), .keysize = true, .mode = mode};
    } else {
        return AesError.InvalidKeyLength;
    }
    try setKey(key);
}

pub inline fn setMode(mode: AesMode) void {
    aes.cr.mode = mode;
}

pub fn process(in: []const u8, out: []u8) AesError!void {
    if (in.len < 16 or out.len < 16) {
        return AesError.InvalidDataLength;
    }
    try setDataIn(in);
    try waitCCF();
    try getDataOut(out);
}

pub fn processBlocks(in: []const u8, out: []u8) AesError!void {
    if (in.len & 0x0F != 0 or out.len & 0x0F != 0) {
        return AesError.InvalidDataLength;
    }
    enable();
    var idx: usize = 0;
    while (idx < in.len) : (idx += 16) {
        try process(in[idx..], out[idx..]);
    }
    disable();
}

pub const aes: *volatile Aes = @ptrFromInt(AES_BASE);

test "sizeof test" {
    try std.testing.expectEqual(0x30C, @sizeOf(Aes));
}

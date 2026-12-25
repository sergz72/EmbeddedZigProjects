const BDMA_BASE = 0x58025400;

pub const Bdmaf = bitpack struct(u4) {
    gif: bool = false,
    tcif: bool = false,
    htif: bool = false,
    teif: bool = false,
};

pub const BdmaIr = bitpack struct(u32) {
    ch1: Bdmaf = Bdmaf{},
    ch2: Bdmaf = Bdmaf{},
    ch3: Bdmaf = Bdmaf{},
    ch4: Bdmaf = Bdmaf{},
    ch5: Bdmaf = Bdmaf{},
    ch6: Bdmaf = Bdmaf{},
    ch7: Bdmaf = Bdmaf{},
    ch8: Bdmaf = Bdmaf{},
};

pub const BdmaPrio = enum(u2) {
    low = 0,
    mid = 1,
    high = 2,
    very_high = 3
};

pub const BdmaSize = enum(u2) {
    byte = 0,
    half_word = 1,
    word = 2
};

pub const BdmaCcr = bitpack struct(u32) {
    en: bool = false,
    tcie: bool = false,
    htie: bool = false,
    teie: bool = false,
    read_from_memory: bool = false,
    circ: bool = false,
    pinc: bool = false,
    minc: bool = false,
    psize: BdmaSize = .byte,
    msize: BdmaSize = .byte,
    pl: BdmaPrio = .low,
    mem2mem: bool = false,
    reserved0: u17 = 0,
};

pub const BdmaChannel = extern struct {
    ccr: BdmaCcr,
    cndtr: u32,
    cpar: u32,
    cm0ar: u32,
    cm1ar: u32,
};

pub const Bdma = extern struct {
    isr: BdmaIr,
    ifcr: BdmaIr,
    channels: [8]BdmaChannel
};

pub fn initMemoryToPeripheral8(channel_no: u3, peripheral_address: u32) void {
    const channel = &bdma.channels[channel_no];
    channel.ccr = BdmaCcr{.tcie = true, .teie = true, .minc = true, .read_from_memory = true};
    channel.cpar = peripheral_address;
}

pub fn clearInterruptFlags(channel_no: u3) void {
    switch (channel_no) {
        0 => bdma.ifcr.ch1 = Bdmaf{.gif = true, .tcif = true, .htif = true, .teif = true},
        1 => bdma.ifcr.ch2 = Bdmaf{.gif = true, .tcif = true, .htif = true, .teif = true},
        2 => bdma.ifcr.ch3 = Bdmaf{.gif = true, .tcif = true, .htif = true, .teif = true},
        3 => bdma.ifcr.ch4 = Bdmaf{.gif = true, .tcif = true, .htif = true, .teif = true},
        4 => bdma.ifcr.ch5 = Bdmaf{.gif = true, .tcif = true, .htif = true, .teif = true},
        5 => bdma.ifcr.ch6 = Bdmaf{.gif = true, .tcif = true, .htif = true, .teif = true},
        6 => bdma.ifcr.ch7 = Bdmaf{.gif = true, .tcif = true, .htif = true, .teif = true},
        7 => bdma.ifcr.ch8 = Bdmaf{.gif = true, .tcif = true, .htif = true, .teif = true},
    }
}

pub fn startTransferMemoryToPeripheral8(channel_no: u3, data: []const u8) void {
    const channel = &bdma.channels[channel_no];
    clearInterruptFlags(channel_no);
    channel.cm0ar = @intFromPtr(data.ptr);
    channel.cndtr = @truncate(data.len);
    channel.ccr.en = true;
}

pub fn disable(channel_no: u3) void {
    const channel = &bdma.channels[channel_no];
    channel.ccr.en = false;
}

pub const bdma: *volatile Bdma = @ptrFromInt(BDMA_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xA8, @sizeOf(Bdma));
}

const DMA1_BASE: usize = 0x40020000;
const DMA2_BASE: usize = 0x40020400;

pub const DmaSize = enum(u2) {
    _8 = 0,
    _16 = 1,
    _32 = 2
};

pub const DmaChannelCfgr = bitpack struct(u32) {
    en: bool = false,
    tcie: bool = false,
    htie: bool = false,
    teie: bool = false,
    dir_from_memory: bool = false,
    circ: bool = false,
    pinc: bool = false,
    minc: bool = false,
    psize: DmaSize = ._8,
    msize: DmaSize = ._8,
    pl: u2 = 0,
    mem2mem: bool = false,
    reserved: u17 = 0
};

pub const DmaChannel = extern struct {
    cfgr: DmaChannelCfgr,
    cntr: u32,
    paddr: u32,
    maddr: u32,
    reserved: u32,

    pub fn initMemoryToPeripheral8(self: *volatile DmaChannel, peripheral_address: u32) void {
        self.cfgr = DmaChannelCfgr{.dir_from_memory = true, .minc = true, .teie = true, .tcie = true};
        self.paddr = peripheral_address;
    }

    pub fn startTransferMemoryToPeripheral8(self: *volatile DmaChannel, data: []const u8) void {
        self.maddr = @intFromPtr(data.ptr);
        self.cntr = data.len;
        self.cfgr.en = true;
    }

    pub fn initMemoryToPeripheral32(self: *volatile DmaChannel, peripheral_address: u32) void {
        self.cfgr = DmaChannelCfgr{.dir_from_memory = true, .minc = true, .teie = true, .tcie = true, .msize = ._32, .psize = ._32};
        self.paddr = peripheral_address;
    }

    pub fn startTransferMemoryToPeripheral32(self: *volatile DmaChannel, data: []const u32) void {
        self.maddr = @intFromPtr(data.ptr);
        self.cntr = data.len;
        self.cfgr.en = true;
    }

    pub inline fn isEnabled(self: *volatile DmaChannel) bool {
        return self.cfgr.en;
    }
};

pub const DmaInterruptFlags = bitpack struct(u4) {
    gif: bool = false,
    tcif: bool = false,
    htif: bool = false,
    teif: bool = false,
};

pub const DmaIntfr = bitpack struct(u32) {
    ch1: DmaInterruptFlags = DmaInterruptFlags{},
    ch2: DmaInterruptFlags = DmaInterruptFlags{},
    ch3: DmaInterruptFlags = DmaInterruptFlags{},
    ch4: DmaInterruptFlags = DmaInterruptFlags{},
    ch5: DmaInterruptFlags = DmaInterruptFlags{},
    ch6: DmaInterruptFlags = DmaInterruptFlags{},
    ch7: DmaInterruptFlags = DmaInterruptFlags{},
    ch8: DmaInterruptFlags = DmaInterruptFlags{}
};

pub const DmaEIntfr = bitpack struct(u32) {
    ch9: DmaInterruptFlags = DmaInterruptFlags{},
    ch10: DmaInterruptFlags = DmaInterruptFlags{},
    ch11: DmaInterruptFlags = DmaInterruptFlags{},
    ch12: DmaInterruptFlags = DmaInterruptFlags{},
    reserved: u16 = 0
};

pub const Dma = extern struct {
    intfr: DmaIntfr,
    intfcr: DmaIntfr,
    channels: [10]DmaChannel,
    extem_intfr: DmaEIntfr,
    extem_intfcr: DmaEIntfr,

    pub inline fn clearInterruptFlags1(self: *volatile Dma) void {
        self.intfcr = DmaIntfr{
            .ch1 = DmaInterruptFlags{.gif = true, .tcif = true, .htif = true, .teif = true}
        };
    }

    pub inline fn clearInterruptFlags2(self: *volatile Dma) void {
        self.intfcr = DmaIntfr{
            .ch2 = DmaInterruptFlags{.gif = true, .tcif = true, .htif = true, .teif = true}
        };
    }

    pub inline fn clearInterruptFlags3(self: *volatile Dma) void {
        self.intfcr = DmaIntfr{
            .ch3 = DmaInterruptFlags{.gif = true, .tcif = true, .htif = true, .teif = true}
        };
    }

    pub inline fn clearInterruptFlags4(self: *volatile Dma) void {
        self.intfcr = DmaIntfr{
            .ch4 = DmaInterruptFlags{.gif = true, .tcif = true, .htif = true, .teif = true}
        };
    }

    pub inline fn clearInterruptFlags5(self: *volatile Dma) void {
        self.intfcr = DmaIntfr{
            .ch5 = DmaInterruptFlags{.gif = true, .tcif = true, .htif = true, .teif = true}
        };
    }

    pub inline fn clearInterruptFlags6(self: *volatile Dma) void {
        self.intfcr = DmaIntfr{
            .ch6 = DmaInterruptFlags{.gif = true, .tcif = true, .htif = true, .teif = true}
        };
    }

    pub inline fn clearInterruptFlags7(self: *volatile Dma) void {
        self.intfcr = DmaIntfr{
            .ch7 = DmaInterruptFlags{.gif = true, .tcif = true, .htif = true, .teif = true}
        };
    }

    pub inline fn clearInterruptFlags8(self: *volatile Dma) void {
        self.intfcr = DmaIntfr{
            .ch8 = DmaInterruptFlags{.gif = true, .tcif = true, .htif = true, .teif = true}
        };
    }

    pub inline fn clearInterruptFlags9(self: *volatile Dma) void {
        self.extem_intfcr = DmaEIntfr{
            .ch9 = DmaInterruptFlags{.gif = true, .tcif = true, .htif = true, .teif = true}
        };
    }

    pub inline fn clearInterruptFlags10(self: *volatile Dma) void {
        self.extem_intfcr = DmaEIntfr{
            .ch10 = DmaInterruptFlags{.gif = true, .tcif = true, .htif = true, .teif = true}
        };
    }

    pub inline fn clearInterruptFlags11(self: *volatile Dma) void {
        self.extem_intfcr = DmaEIntfr{
            .ch11 = DmaInterruptFlags{.gif = true, .tcif = true, .htif = true, .teif = true}
        };
    }

    pub inline fn clearInterruptFlags12(self: *volatile Dma) void {
        self.extem_intfcr = DmaEIntfr{
            .ch12 = DmaInterruptFlags{.gif = true, .tcif = true, .htif = true, .teif = true}
        };
    }
};

pub const dma1: *volatile Dma = @ptrFromInt(DMA1_BASE);
pub const dma2: *volatile Dma = @ptrFromInt(DMA2_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xD8, @sizeOf(Dma));
}



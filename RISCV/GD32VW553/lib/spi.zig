const cpu = @import("cpu");

const SPI_BASE = 0x40013000;

pub const SpiPsc = enum(u3) {
    div2 = 0,
    div4 = 1,
    div8 = 2,
    div16 = 3,
    div32 = 4,
    div64 = 5,
    div128 = 6,
    div256 = 7,
};

pub const SpiCtl0 = bitpack struct(u32) {
    ckph: bool = false,
    ckpl: bool = false,
    mstmod: bool = false,
    psc: SpiPsc = .div2,
    spien: bool = false,
    lf: bool = false,
    swnss: bool = false,
    swnssen: bool = false,
    ro: bool = false,
    ff16: bool = false,
    crcnt: bool = false,
    crcen: bool = false,
    bdoen: bool = false,
    bden: bool = false,
    reserved0: u16 = 0,
};

pub const SpiCtl1 = bitpack struct(u32) {
    dmaren: bool = false,
    dmaten: bool = false,
    nssdrv: bool = false,
    reserved0: u1 = 0,
    tmod: bool = false,
    errie: bool = false,
    rbneie: bool = false,
    tbeie: bool = false,
    reserved1: u24 = 0,
};

pub const SpiStat = bitpack struct(u32) {
    rbne: bool = false,
    tbe: bool = true,
    reserved0: u1 = 0,
    txurerr: bool = false,
    crcerr: bool = false,
    conferr: bool = false,
    rxorerr: bool = false,
    trans: bool = false,
    ferr: bool = false,
    reserved1: u23 = 0,
};

pub const Spi = extern struct {
    ctl0: SpiCtl0,
    ctl1: SpiCtl1,
    stat: SpiStat,
    data: u32,
    crcpoly: u32,
    rcrc: u32,
    tcrc: u32,
};

pub fn initMasterSoftwareCs(speed: usize) void {
    if (speed == 0) {
        @trap();
    }
    var psc: SpiPsc = .div2;
    const div = cpu.cpu.apb2_frequency / speed;
    if (div > 2) {
        if (div <= 4) {
            psc = .div4;
        } else if (div <= 8) {
            psc = .div8;
        } else if (div <= 16) {
            psc = .div16;
        } else if (div <= 32) {
            psc = .div32;
        } else if (div <= 64) {
            psc = .div64;
        } else if (div <= 128) {
            psc = .div128;
        } else {
            psc = .div256;
        }
    }
    spi.ctl0 = SpiCtl0{.mstmod = true, .psc = psc, .swnss = true, .swnssen = true, .spien = true};
}

pub fn sendPoll8(data: []const u8) void {
    for (data) |b| {
        while (!spi.stat.tbe) {
            asm volatile ("nop");
        }
        spi.data = b;
        while (!spi.stat.rbne) {
            asm volatile ("nop");
        }
        _ = spi.data;
    }
}

pub fn waitForTransferComplete() void {
    while (spi.stat.trans) {
        asm volatile ("nop");
    }
}

pub fn sendReceivePoll8(data_in: []const u8, data_out: []u8) void {
    var idx: usize = 0;
    for (data_in) |b| {
        while (!spi.stat.tbe) {
            asm volatile ("nop");
        }
        spi.data = b;
        while (!spi.stat.rbne) {
            asm volatile ("nop");
        }
        data_out[idx] = @truncate(spi.data);
        idx += 1;
    }
}

pub fn receivePoll8(data_out: []u8) void {
    for (0..data_out.len) |idx| {
        while (!spi.stat.tbe) {
            asm volatile ("nop");
        }
        spi.data = 0;
        while (!spi.stat.rbne) {
            asm volatile ("nop");
        }
        data_out[idx] = @truncate(spi.data);
    }
}

pub fn transferPoll8(write_data: []const u8, read_data: ?[]u8) void {
    sendPoll8(write_data);
    if (read_data != null)
        receivePoll8(read_data.?);
}

pub const spi: *volatile Spi = @ptrFromInt(SPI_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x1C, @sizeOf(Spi));
}

const interrupts = @import("interrupts");

const DMA_BASE = 0x40026000;

pub const Dmaf = bitpack struct(u6) {
    fee: bool = false,
    reserved0: u1 = 0,
    sde: bool = false,
    tae: bool = false,
    htf: bool = false,
    ftf: bool = false,
};

pub const DmaInt0 = bitpack struct(u32) {
    ch0: Dmaf,
    ch1: Dmaf,
    reserved0: u4 = 0,
    ch2: Dmaf,
    ch3: Dmaf,
    reserved1: u4 = 0,
};

pub const DmaInt1 = bitpack struct(u32) {
    ch4: Dmaf,
    ch5: Dmaf,
    reserved0: u4 = 0,
    ch6: Dmaf,
    ch7: Dmaf,
    reserved1: u4 = 0,
};

pub const DmaBurst = enum(u2) {
    single = 0,
    incr4 = 1,
    incr8 = 2,
    incr16 = 3,
};

pub const DmaSize = enum(u2) {
    _8 = 0,
    _16 = 1,
    _32 = 2
};

pub const DmaTm = enum(u2) {
    peripheral_to_memory = 0,
    memory_to_peripheral = 1,
    memory_to_memory = 2
};

pub const DmaChCtl = bitpack struct(u32) {
    chen: bool = false,
    sdeie: bool = false,
    taeie: bool = false,
    htfie: bool = false,
    ftfie: bool = false,
    tfcs: bool = false,
    tm: DmaTm = .peripheral_to_memory,
    cmen: bool = false,
    pnaga: bool = false,
    mnaga: bool = false,
    pwidth: DmaSize = ._8,
    mwidth: DmaSize = ._8,
    paif: bool = false,
    prio: u2 = 0,
    sbmen: bool = false,
    mbs: bool = false,
    reserved0: u1 = 0,
    pburst: DmaBurst = .single,
    mburst: DmaBurst = .single,
    perien: u3 = 0,
    reserved1: u4 = 0,
};

pub const DmaFcnt = enum(u3) {
    not_empty = 0,
    more_than_1_word = 1,
    more_than_2_words = 2,
    more_than_3_words = 3,
    empty = 4,
    full = 5,
};

pub const DmaFccv = enum(u2) {
    one_word = 0,
    two_words = 1,
    three_words = 2,
    four_words = 3,
};

pub const DmaChFctl = bitpack struct(u32) {
    fccv: DmaFccv = .one_word,
    mdmen: bool = false,
    fcnt: DmaFcnt = .not_empty,
    reserved0: u1 = 0,
    feeie: bool = false,
    reserved1: u24 = 0,
};

//format: [perien:3bit][channel:3bit]
pub const DmaRequest = enum(u6) {
    adc = 0,
    timer1_tg = 1,
    timer2_tg = 2,
    timer2_ch1 = 3,
    adc2 = 4,
    timer0_ch0_ch1_ch2 = 6,
    i2c0_rx = 0o10,
    timer2_up = 0o12,
    timer2_ch2 = 0o13,
    i2c0_rx2 = 0o15,
    i2c0_tx = 0o16,
    i2c0_tx2 = 0o17,
    timer2_ch0 = 0o22,
    timer2_ch3 = 0o23,
    cau_out = 0o25,
    cau_in = 0o26,
    hau_in = 0o27,
    spi_rx = 0o30,
    timer1_ch2_up = 0o31,
    spi_rx2 = 0o32,
    spi_tx = 0o33,
    spi_tx2 = 0o34,
    timer1_ch0 = 0o35,
    timer1_ch1_ch3 = 0o36,
    timer1_up_ch3 = 0o37,
    uart1_rx = 0o40,
    uart1_tx = 0o41,
    usart0_rx = 0o42,
    usart0_rx2 = 0o44,
    uart2_rx = 0o45,
    uart2_tx = 0o46,
    usart0_tx = 0o47,
    qspi = 0o50,
    qspi2 = 0o51,
    timer15_ch0_up = 0o52,
    timer16_ch0_up = 0o53,
    timer15_ch0_up2 = 0o56,
    timer16_ch0_up2 = 0o57,
    timer0_tg = 0o60,
    timer0_ch0 = 0o61,
    timer0_ch1 = 0o62,
    timer0_ch0_2 = 0o63,
    timer0_ch0_tg_cmt = 0o64,
    timer0_up = 0o65,
    timer0_ch2 = 0o66,
    timer5_up = 0o71,
    i2c1_rx = 0o72,
    i2c1_rx2 = 0o73,
    i2c1_tx = 0o77
};

pub const DmaChannel = extern struct {
    ctl: DmaChCtl,
    cnt: u32,
    paddr: u32,
    m0addr: u32,
    m1addr: u32,
    fctl: DmaChFctl,
};

pub const Dma = extern struct {
    intf0: DmaInt0,
    intf1: DmaInt1,
    intc0: DmaInt0,
    intc1: DmaInt1,
    ch: [8]DmaChannel,
};

pub const DmaInit = struct {
    prio: u2 = 0,
    request: DmaRequest,
    mwidth: DmaSize = ._8,
    pwidth: DmaSize = ._8,
    mnaga: bool = true,
    pnaga: bool = false,
    cmen: bool = false,
    tm: DmaTm = .memory_to_peripheral,
    tfcs: bool = false, // memory is the transfer flow controller
    ftfie: bool = true,
    htfie: bool = false,
    taeie: bool = true,
    sdeie: bool = true,
    maddr: u32,
    paddr: u32,
    cnt: u16
};

pub const DmaInitMemoryToPeripheral = struct {
    prio: u2 = 0,
    request: DmaRequest,
    mwidth: DmaSize = ._8,
    pwidth: DmaSize = ._8,
    cmen: bool = false,
    paddr: u32,
};

pub fn init(init_data: *const DmaInit) void {
    const req = @backingInt(init_data.request);
    const channel: u3 = @truncate(req);
    const perien: u3 = @truncate(req >> 3);
    var ch = &dma.ch[channel];
    ch.ctl = DmaChCtl{
        .perien = perien,
        .prio = init_data.prio,
        .mwidth = init_data.mwidth,
        .pwidth = init_data.pwidth,
        .mnaga = init_data.mnaga,
        .pnaga = init_data.pnaga,
        .cmen = init_data.cmen,
        .tm = init_data.tm,
        .tfcs = init_data.tfcs,
        .ftfie = init_data.ftfie,
        .htfie = init_data.htfie,
        .taeie = init_data.taeie,
        .sdeie = init_data.sdeie,
    };
    ch.m0addr = init_data.maddr;
    ch.paddr = init_data.paddr;
    ch.cnt = init_data.cnt;
}

pub fn initMemoryToPeripheral(init_data: *const DmaInitMemoryToPeripheral) void {
    const req = @backingInt(init_data.request);
    const channel: u3 = @truncate(req);
    const perien: u3 = @truncate(req >> 3);
    var ch = &dma.ch[channel];
    ch.ctl = DmaChCtl{
        .perien = perien,
        .prio = init_data.prio,
        .mwidth = init_data.mwidth,
        .pwidth = init_data.pwidth,
        .mnaga = true,
        .pnaga = false,
        .cmen = init_data.cmen,
        .tm = .memory_to_peripheral,
        .tfcs = false,
        .ftfie = true,
        .htfie = false,
        .taeie = true,
        .sdeie = true,
    };
    ch.paddr = init_data.paddr;
}

pub fn startTransferMemoryToPeripheral(request: DmaRequest, data: []const u8) void {
    const req = @backingInt(request);
    const channel: u3 = @truncate(req);
    var ch = &dma.ch[channel];
    ch.m0addr = @intFromPtr(data.ptr);
    ch.cnt = @truncate(data.len);
    ch.ctl.chen = true;
}

pub fn clearInterruptFlags(channel: u3) void {
    const f = Dmaf{.fee = true, .tae = true, .sde = true, .ftf = true, .htf = true};
    switch (channel) {
        0 => {
            dma.intc0.ch0 = f;
        },
        1 => {
            dma.intc0.ch1 = f;
        },
        2 => {
            dma.intc0.ch2 = f;
        },
        3 => {
            dma.intc0.ch3 = f;
        },
        4 => {
            dma.intc1.ch4 = f;
        },
        5 => {
            dma.intc1.ch5 = f;
        },
        6 => {
            dma.intc1.ch6 = f;
        },
        7 => {
            dma.intc1.ch7 = f;
        },
    }
}

pub fn getIrq(request: DmaRequest) interrupts.Interrupt {
    const req = @backingInt(request);
    const channel: u3 = @truncate(req);
    return switch (channel) {
        0 => interrupts.Interrupt.DMA_Channel0,
        1 => interrupts.Interrupt.DMA_Channel1,
        2 => interrupts.Interrupt.DMA_Channel2,
        3 => interrupts.Interrupt.DMA_Channel3,
        4 => interrupts.Interrupt.DMA_Channel4,
        5 => interrupts.Interrupt.DMA_Channel5,
        6 => interrupts.Interrupt.DMA_Channel6,
        7 => interrupts.Interrupt.DMA_Channel7,
    };
}

pub const dma: *volatile Dma = @ptrFromInt(DMA_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0xD0, @sizeOf(Dma));
}

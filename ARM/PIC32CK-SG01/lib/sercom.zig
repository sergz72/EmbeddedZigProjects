const port = @import("port");

const SERCOM0_BASE = 0x44810000;
const SERCOM1_BASE = 0x44812000;
const SERCOM2_BASE = 0x44814000;
const SERCOM3_BASE = 0x44816000;
const SERCOM4_BASE = 0x45000000;
const SERCOM5_BASE = 0x45002000;
const SERCOM6_BASE = 0x45004000;
const SERCOM7_BASE = 0x45006000;

pub const SercomMode = enum(u3) {
    usart_ext_clk = 0,
    usart_int_clk = 1,
    spi_client = 2,
    spi_host = 3,
    i2c_client = 4,
    i2c_host = 5
};

pub const SercomI2cSpeed = enum(u2) {
    standard_and_fast_mode = 0,
    fastplus_mode = 1,
    high_speed_mode = 2,
};

pub const SercomI2cInactOut = enum(u2) {
    disabled = 0,
    _55us = 1,
    _105us = 2,
    _205us = 3,
};

pub const SercomI2cHostCtrlA = bitpack struct(u32) {
    swrst: bool = false,
    enable: bool = false,
    mode: SercomMode = .usart_ext_clk,
    reserved: u2 = 0,
    runstdby: bool = false,
    reserved2: u8 = 0,
    pinout: bool = false,
    reserved3: u3 = 0,
    sdahold: SercomSdaHold = .disabled,
    mexttoen: bool = false,
    sexttoen: bool = false,
    speed: SercomI2cSpeed = .standard_and_fast_mode,
    reserved5: u1 = 0,
    sclsm: bool = false,
    inactout: SercomI2cInactOut = .disabled,
    lowtouten: bool = false,
    reserved7: u1 = 0
};

pub const SercomFifoclr = enum(u2) {
    none = 0,
    txfifo = 1,
    rxfifo = 2,
    both = 3,
};

pub const SercomI2cHostCmd = enum(u2) {
    none = 0,
    repeated_start = 1,
    byte_read = 2,
    stop = 3
};

pub const SercomI2cHostCtrlB = bitpack struct(u32) {
    reserved: u8 = 0,
    smen: bool = false,
    gcen: bool = false,
    reserved3: u6 = 0,
    cmd: SercomI2cHostCmd = .none,
    ackact: bool = false,
    reserved2: u3 = 0,
    fifoclr: SercomFifoclr = .none,
    reserved1: u8 = 0,
};

pub const SercomFifoRxhold = enum(u2) {
    default = 0,
    half = 1,
    full = 2,
};

pub const SercomFifoTxhold = enum(u2) {
    default = 0,
    half = 1,
    empty = 2,
};

pub const SercomI2cHostCtrlC = bitpack struct(u32) {
    reserved0: u24 = 0,
    data32b: bool = false,
    reserved1: u2 = 0,
    fifoen: bool = false,
    rxtrhold: SercomFifoRxhold = .default,
    txtrhold: SercomFifoTxhold = .default,
};

pub const SercomI2cHostInt = bitpack struct(u8) {
    mb: bool = false,
    sb: bool = false,
    reserved0: u1 = 0,
    txfe: bool = false,
    rxff: bool = false,
    reserved1: u2 = 0,
    err: bool = false
};

pub const SercomI2cBusState = enum(u2) {
    unknown = 0,
    idle = 1,
    owner = 2,
    busy = 3
};

pub const SercomI2cHostStatus = bitpack struct(u16) {
    buserr: bool = false,
    arblost: bool = false,
    rxnack: bool = false,
    reserved: u1 = 0,
    busstate: SercomI2cBusState = .unknown,
    lowtout: bool = false,
    clkhold: bool = false,
    mexttout: bool = false,
    sexttout: bool = false,
    lenerr: bool = false,
    reserve3: u5 = 0
};

pub const SercomI2cHostSyncBusy = bitpack struct(u32) {
    swrst: bool,
    enable: bool,
    sysop: bool,
    reserved: u29
};

pub const SercomI2cHostAddr = bitpack struct(u32) {
    addr: u11 = 0,
    reserved: u2 = 0,
    lenen: bool = false,
    hs: bool = false,
    tenbiten: bool = false,
    len: u8 = 0,
    reserved2: u8 = 0
};

pub const SercomI2cHostBaud = bitpack struct(u32) {
    baud: u8 = 0,
    baudlow: u8 = 0,
    hsbaud: u8 = 0,
    hsbaudlow: u8 = 0
};

pub const SercomFifospace = bitpack struct(u16) {
    txspace: u5,
    reserved0: u3,
    rxspace: u5,
    reserved1: u3,
};

pub const SercomFifoptr = bitpack struct(u16) {
    cpuwrptr: u4 = 0,
    reserved0: u4 = 0,
    cpurdptr: u4 = 0,
    reserved1: u4 = 0,
};

pub const I2CHostInitParameters = struct {
    sclsm: bool,
    baud: usize,
    clock_frequency: usize,
    scl_pin: u5,
    sda_pin: u5,
    port: usize,
    pmux: u4
};

pub const SercomI2cHost = extern struct {
    ctrla: SercomI2cHostCtrlA,
    ctrlb: SercomI2cHostCtrlB,
    ctrlc: SercomI2cHostCtrlC,
    baud: SercomI2cHostBaud,
    reserved2: u32,
    intenclr: SercomI2cHostInt,
    reserved3: u8,
    intenset: SercomI2cHostInt,
    reserved4: u8,
    intflag: SercomI2cHostInt,
    reserved5: u8,
    status: SercomI2cHostStatus,
    syncbusy: SercomI2cHostSyncBusy,
    reserved6: u32,
    addr: SercomI2cHostAddr,
    data: u32,
    reserved7: u32,
    dbgctrl: u8,
    reserved8: [3]u8,
    fifospace: SercomFifospace,
    fifoptr: SercomFifoptr,
    
    pub fn init(self: *volatile SercomI2cHost, parameters: I2CHostInitParameters) bool {
        @setRuntimeSafety(false);
        if (parameters.baud == 0) {
            return false;
        }
        const coef = parameters.clock_frequency / parameters.baud;
        if (coef < 10) {
            return false;
        }
        const b = (coef - 10) / 2;
        if (b > 255) {
            return false;
        }

        port.ports_sec[parameters.port].outset = (@as(u32, 1)<<parameters.scl_pin)|(@as(u32, 1)<<parameters.sda_pin);
        port.ports_sec[parameters.port].pincfg[parameters.scl_pin] = port.PortPincfg{.pmuxen = true, .pullen = true};
        port.ports_sec[parameters.port].pincfg[parameters.sda_pin] = port.PortPincfg{.pmuxen = true, .pullen = true};
        port.ports_sec[parameters.port].setPmux(parameters.scl_pin, parameters.pmux);
        port.ports_sec[parameters.port].setPmux(parameters.sda_pin, parameters.pmux);

        const a = SercomI2cHostCtrlA{.mode = .i2c_host, .sdahold = ._75ns, .sclsm = parameters.sclsm};
        self.ctrla = a;
        self.ctrlb = SercomI2cHostCtrlB{.smen = true};
        self.baud = SercomI2cHostBaud{.baud = @truncate(b)};
        self.ctrla.enable = true;
        while (self.syncbusy.enable) {
            asm volatile("nop");
        }
        self.status = SercomI2cHostStatus{.busstate = .idle, .lenerr = true, .sexttout = true,
                        .mexttout = true, .lowtout = true, .arblost = true, .buserr = true};
        while (self.syncbusy.sysop) {
            asm volatile("nop");
        }
        self.intenset = SercomI2cHostInt{.mb = true, .sb = true, .err = true};
        return true;
    }
};

pub const SercomSdaHold = enum(u2) {
    disabled = 0,
    _75ns = 1,
    _450ns = 2,
    _600ns = 3
};

pub const SercomI2cClientCtrlA = bitpack struct(u32) {
    swrst: bool = false,
    enable: bool = false,
    mode: SercomMode = .usart_ext_clk,
    reserved: u2 = 0,
    runstdby: bool = false,
    reserved2: u8 = 0,
    pinout: bool = false,
    reserved3: u3 = 0,
    sdahold: SercomSdaHold = .disabled,
    reserved4: u1 = 0,
    sexttoen: bool = false,
    speed: SercomI2cSpeed = .standard_and_fast_mode,
    reserved5: u1 = 0,
    sclsm: bool = false,
    reserved6: u2 = 0,
    lowtout: bool = false,
    reserved7: u1 = 0
};

pub const SercomI2cClientCmd = enum(u2) {
    none = 0,
    start_wait = 2,
    byte_read = 3
};

pub const SercomI2cClientCtrlB = bitpack struct(u32) {
    reserved: u8 = 0,
    smen: bool = false,
    gcmd: bool = false,
    aacken: bool = false,
    reserved3: u3 = 0,
    amode: SercomAmode = .mask,
    cmd: SercomI2cClientCmd = .none,
    ackact: bool = false,
    reserved2: u3 = 0,
    fifoclr: SercomFifoclr = .none,
    reserved1: u8 = 0,
};

pub const SercomI2cClientInt = bitpack struct(u8) {
    prec: bool = false,
    amatch: bool = false,
    drdy: bool = false,
    txfe: bool = false,
    rxff: bool = false,
    reserved0: u2 = 0,
    err: bool = false
};

pub const SercomI2cClientStatus = bitpack struct(u16) {
    buserr: bool = false,
    coll: bool = false,
    rxnack: bool = false,
    dir: bool = false,
    sr: bool = false,
    reserved: u1 = 0,
    lowtout: bool = false,
    clkhold: bool = false,
    reserved2: u1 = 0,
    sexttout: bool = false,
    hs: bool = false,
    lenerr: bool = false,
    reserve3: u4 = 0
};

pub const SercomI2cClientSyncBusy = bitpack struct(u32) {
    swrst: bool,
    enable: bool,
    reserved: u2,
    length: bool,
    reserved2: u27
};

pub const SercomI2cClientAddr = bitpack struct(u32) {
    gencen: bool = false,
    addr: u10 = 0,
    reserved: u4 = 0,
    tenbiten: bool = false,
    reserved2: u1 = 0,
    addrmask: u10 = 0,
    reserved3: u5 = 0
};

pub const SercomI2cClientCtrlC = bitpack struct(u32) {
    sdasetup: u4 = 0,
    reserved0: u20 = 0,
    data32b: bool = false,
    reserved1: u2 = 0,
    fifoen: bool = false,
    rxtrhold: SercomFifoRxhold = .default,
    txtrhold: SercomFifoTxhold = .default,
};

pub const SercomLength = bitpack struct(u16) {
    len: u8 = 0,
    lenen: bool = false,
    reserved0: u7 = 0,
};

pub const SercomI2cClient = extern struct {
    ctrla: SercomI2cClientCtrlA,
    ctrlb: SercomI2cClientCtrlB,
    ctrlc: SercomI2cClientCtrlC,
    reserved1: [2]u32,
    intenclr: SercomI2cClientInt,
    reserved2: u8,
    intenset: SercomI2cClientInt,
    reserved3: u8,
    intflag: SercomI2cClientInt,
    reserved4: u8,
    status: SercomI2cClientStatus,
    syncbusy: SercomI2cClientSyncBusy,
    reserved5: u16,
    length: SercomLength,
    addr: SercomI2cClientAddr,
    data: u32,
    reserved6: [2]u32,
    fifospace: SercomFifospace,
    fifoptr: SercomFifoptr,
};

pub const SercomSpiForm = enum(u4) {
    spi_frame = 0,
    spi_frame_with_address = 2
};

pub const SercomSpiCtrlA = bitpack struct(u32) {
    swrst: bool = false,
    enable: bool = false,
    mode: SercomMode = .usart_ext_clk,
    reserved: u2 = 0,
    runstdby: bool = false,
    ibon: bool = false,
    reserved2: u7 = 0,
    dopo: u2 = 0,
    reserved3: u2 = 0,
    dipo: u2 = 0,
    reserved4: u2 = 0,
    form: SercomSpiForm = .spi_frame,
    cpha: bool = false,
    cpol: bool = false,
    dord: bool = false,
    reserved5: u1 = 0
};

pub const SercomSpiChSize = enum(u3) {
    _8 = 0,
    _9 = 1
};

pub const SercomAmode = enum(u2) {
    mask = 0,
    addr2 = 1,
    range = 2
};

pub const SercomSpiCtrlB = bitpack struct(u32) {
    chsize: SercomSpiChSize = ._8,
    reserved: u3 = 0,
    ploaden: bool = false,
    reserved2: u2 = 0,
    ssde: bool = false,
    reserved3: u3 = 0,
    mssen: bool = false,
    amode: SercomAmode = .mask,
    reserved4: u1 = 0,
    rxen: bool = false,
    reserved5: u4 = 0,
    fifoclr: SercomFifoclr = .none,
    reserved6: u8 = 0,
};

pub const SercomSpiCtrlC = bitpack struct(u32) {
    icspace: u6 = 0,
    reserved0: u18 = 0,
    data32b: bool = false,
    reserved1: u2 = 0,
    fifoen: bool = false,
    rxtrhold: SercomFifoRxhold = .default,
    txtrhold: SercomFifoTxhold = .default,
};

pub const SercomSpiInt = bitpack struct(u8) {
    dre: bool = false,
    txc: bool = false,
    rxc: bool = false,
    ssl: bool = false,
    reserved: u3 = 0,
    err: bool = false
};

pub const SercomSpiStatus = bitpack struct(u16) {
    reserved: u2 = 0,
    bufovf: bool = false,
    reserved1: u8 = 0,
    lenerr: bool = false,
    reserved2: u4 = 0
};

pub const SercomSpiSyncBusy = bitpack struct(u32) {
    swrst: bool,
    enable: bool,
    ctrlb: bool,
    reserved0: u1,
    length: bool,
    reserved1: u27
};

pub const SercomSpiAddr = bitpack struct(u32) {
    addr: u8 = 0,
    reserved: u8 = 0,
    addrmask: u8 = 0,
    reserved2: u8 = 0
};

pub const SpiHostInitParameters = struct {
    baud: usize,
    clock_frequency: usize,
    dipo: u2,
    dopo: u2,
    tx_pin: u5,
    tx_pmux: u4,
    rx_pin: u5,
    rx_pmux: u4,
    sck_pin: u5,
    sck_pmux: u4,
    ss_pin: ?u5,
    ss_pmux: u4,
    port: usize,
    cpol: bool,
    cpha: bool
};

pub const SercomSpi = extern struct {
    ctrla: SercomSpiCtrlA,
    ctrlb: SercomSpiCtrlB,
    ctrlc: SercomSpiCtrlC,
    baud: u8,
    reserved2: [7]u8,
    intenclr: SercomSpiInt,
    reserved3: u8,
    intenset: SercomSpiInt,
    reserved4: u8,
    intflag: SercomSpiInt,
    reserved5: u8,
    status: SercomSpiStatus,
    syncbusy: SercomSpiSyncBusy,
    reserved6: u16,
    length: SercomLength,
    addr: SercomSpiAddr,
    data: u32,
    reserved7: u32,
    dbgctrl: u8,
    reserved8: [3]u8,
    fifospace: SercomFifospace,
    fifoptr: SercomFifoptr,

    pub fn initHost(self: *volatile SercomSpi, params: SpiHostInitParameters) bool {
        @setRuntimeSafety(false);
        if (params.baud == 0) {
            return false;
        }
        const baud = params.clock_frequency / (params.baud << 1);
        if (baud == 0 or baud > 256) {
            return false;
        }
        port.ports_sec[params.port].outset = @as(u32, 1)<<params.rx_pin;
        port.ports_sec[params.port].pincfg[params.tx_pin] = port.PortPincfg{.pmuxen = true};
        port.ports_sec[params.port].pincfg[params.sck_pin] = port.PortPincfg{.pmuxen = true};
        port.ports_sec[params.port].pincfg[params.rx_pin] = port.PortPincfg{.pmuxen = true, .inen = true, .pullen = true};
        port.ports_sec[params.port].setPmux(params.tx_pin, params.tx_pmux);
        port.ports_sec[params.port].setPmux(params.rx_pin, params.rx_pmux);
        port.ports_sec[params.port].setPmux(params.sck_pin, params.sck_pmux);
        if (params.ss_pin) |ss_pin| {
            port.ports_sec[params.port].setPmux(ss_pin, params.ss_pmux);
            self.ctrlb = SercomSpiCtrlB{.rxen = true, .mssen = true};
        } else {
            self.ctrlb = SercomSpiCtrlB{.rxen = true};
        }
        while (self.syncbusy.ctrlb) {
            asm volatile("nop");
        }
        self.baud = @truncate(baud - 1);
        const a = SercomSpiCtrlA{.mode = .spi_host, .enable = true, .dopo = params.dopo,
                        .dipo = params.dipo, .cpol = params.cpol, .cpha = params.cpha};
        self.ctrla = a;
        while (self.syncbusy.enable) {
            asm volatile("nop");
        }
        return true;
    }

    fn rxFlush(self: *volatile SercomSpi) void {
        while (self.intflag.rxc) {
            _ = self.data;
        }
        self.status.bufovf = true;
        self.intflag.err = true;
    }

    pub fn sendPoll8(self: *volatile SercomSpi, data: []const u8) void {
        for (data) |b| {
            while (!self.intflag.dre) {
                asm volatile ("nop");
            }
            self.data = b;
            while (!self.intflag.rxc) {
                asm volatile ("nop");
            }
            _ = self.data;
        }
    }

    pub fn sendReceivePoll8(self: *volatile SercomSpi, data_in: []const u8, data_out: []u8) void {
        self.rxFlush();
        var idx: usize = 0;
        for (data_in) |b| {
            while (!self.intflag.dre) {
                asm volatile ("nop");
            }
            self.data = b;
            while (!self.intflag.rxc) {
                asm volatile ("nop");
            }
            data_out[idx] = @truncate(self.data);
            idx += 1;
        }
    }

    pub fn receivePoll8(self: *volatile SercomSpi, data_out: []u8) void {
        self.rxFlush();
        for (0..data_out.len) |idx| {
            while (!self.intflag.dre) {
                asm volatile ("nop");
            }
            self.data = 0;
            while (!self.intflag.rxc) {
                asm volatile ("nop");
            }
            data_out[idx] = @truncate(self.data);
        }
    }

    pub fn transferPoll8(self: *volatile SercomSpi, write_data: []const u8, read_data: ?[]u8) void {
        self.sendPoll8(write_data);
        if (read_data != null)
            self.receivePoll8(read_data.?);
    }
};

pub const SercomUsartSampr = enum(u3) {
    over16_int = 0,
    over16_frac = 1,
    over8_int = 2,
    over8_frac = 3,
    over3_int = 4
};

pub const SercomUsartForm = enum(u4) {
    usart = 0,
    usart_with_parity = 1,
    linbrkgen = 2,
    auto_baud_no_parity = 4,
    auto_baud_with_parity = 5,
    iso7816 = 7
};

pub const SercomUsartCtrlA = bitpack struct(u32) {
    swrst: bool = false,
    enable: bool = false,
    mode: SercomMode = .usart_ext_clk,
    reserved: u2 = 0,
    runstdby: bool = false,
    ibon: bool = false,
    rxinv: bool = false,
    txinv: bool = false,
    reserved2: u2 = 0,
    sampr: SercomUsartSampr = .over16_int,
    txpo: u2 = 0,
    reserved3: u2 = 0,
    rxpo: u2 = 0,
    sampa: u2 = 0,
    form: SercomUsartForm = .usart,
    cmode: bool = false,
    cpol: bool = false,
    dord: bool = false,
    reserved4: u1 = 0
};

pub const SercomUsartChSize = enum(u3) {
    _8 = 0,
    _9 = 1,
    _5 = 5,
    _6 = 6,
    _7 = 7
};

pub const SercomUsartLincmd = enum(u2) {
    none = 0,
    software_control_transmit_cmd = 1,
    auto_transmit_cmd = 2,
};

pub const SercomUsartCtrlB = bitpack struct(u32) {
    chsize: SercomUsartChSize = ._8,
    reserved: u3 = 0,
    sbmode: bool = false,
    reserved2: u1 = 0,
    colden: bool = false,
    sfde: bool = false,
    enc: bool = false,
    reserved3: u2 = 0,
    pmode: bool = false,
    reserved4: u2 = 0,
    txen: bool = false,
    rxen: bool = false,
    reserved5: u4 = 0,
    fifoclr: SercomFifoclr = .none,
    lincmd: SercomUsartLincmd = .none,
    reserved6: u6 = 0,
};

pub const SercomUsartBrklen = enum(u2) {
    _13bit = 0,
    _17bit = 1,
    _21bit = 2,
    _26bit = 3,
};

pub const SercomUsartData32b = enum(u2) {
    data_read_write_chsize = 0,
    data_read_chsize_write_32bit = 1,
    data_read_32bit_write_chsize = 2,
    data_read_write_32bit = 3,
};

pub const SercomUsartHdrdly = enum(u2) {
    _1bit = 0,
    _4bits = 1,
    _8bits = 2,
    _14bits = 3,
};

pub const SercomUsartCtrlC = bitpack struct(u32) {
    gtime: u3 = 0,
    reserved0: u5 = 0,
    brklen: SercomUsartBrklen = ._13bit,
    hdrdly: SercomUsartHdrdly = ._1bit,
    reserved1: u4 = 0,
    inack: bool = false,
    dsnack: bool = false,
    reserved2: u2 = 0,
    maxiter: u3 = 0,
    reserved3: u1 = 0,
    data32b: SercomUsartData32b = .data_read_write_chsize,
    reserved4: u1 = 0,
    fifoen: bool = false,
    rxtrhold: SercomFifoRxhold = .default,
    txtrhold: SercomFifoTxhold = .default,
};

pub const SercomUsartInt = bitpack struct(u8) {
    dre: bool = false,
    txc: bool = false,
    rxc: bool = false,
    rxs: bool = false,
    ctsic: bool = false,
    rxbrk: bool = false,
    reserved: u1 = 0,
    err: bool = false
};

pub const SercomUsartStatus = bitpack struct(u16) {
    perr: bool = false,
    ferr: bool = false,
    bufovf: bool = false,
    cts: bool = false,
    isf: bool = false,
    coll: bool = false,
    txe: bool = false,
    iter: bool = false,
    reserved: u8 = 0
};

pub const SercomUsartSyncBusy = bitpack struct(u32) {
    swrst: bool,
    enable: bool,
    ctrlb: bool,
    rxerrcnt: bool,
    length: bool,
    reserved: u27
};

pub const UsartInitParameters = struct {
    baud: u64,
    clock_frequency: usize,
    rxpo: u2,
    txpo: u2,
    tx_pin: u5,
    rx_pin: u5,
    port: usize,
    pmux: u4
};

pub const SercomUsart = extern struct {
    ctrla: SercomUsartCtrlA,
    ctrlb: SercomUsartCtrlB,
    ctrlc: SercomUsartCtrlC,
    baud: u16,
    rxpl: u8,
    reserved1: [5]u8,
    intenclr: SercomUsartInt,
    reserved2: u8,
    intenset: SercomUsartInt,
    reserved3: u8,
    intflag: SercomUsartInt,
    reserved4: u8,
    status: SercomUsartStatus,
    syncbusy: SercomUsartSyncBusy,
    rxerrcnt: u8,
    reserved: u8,
    length: SercomLength,
    reserved5: [4]u8,
    data: u8,
    reserved55: [3]u8,
    reserved6: u32,
    dbgctrl: u8,
    reserved8: [3]u8,
    fifospace: SercomFifospace,
    fifoptr: SercomFifoptr,

    pub fn init(self: *volatile SercomUsart, params: UsartInitParameters) void {
        @setRuntimeSafety(false);
        port.ports_sec[params.port].outset = @as(u32, 1)<<params.rx_pin;
        port.ports_sec[params.port].pincfg[params.tx_pin] = port.PortPincfg{.pmuxen = true};
        port.ports_sec[params.port].pincfg[params.rx_pin] = port.PortPincfg{.pmuxen = true, .inen = true, .pullen = true};
        port.ports_sec[params.port].setPmux(params.tx_pin, params.pmux);
        port.ports_sec[params.port].setPmux(params.rx_pin, params.pmux);

        self.baud = @truncate(65536 - (params.baud << 20) / params.clock_frequency);
        self.ctrlb = SercomUsartCtrlB{.rxen = true, .txen = true, .sfde = true};
        while (self.syncbusy.ctrlb) {
            asm volatile("nop");
        }
        const a = SercomUsartCtrlA{.dord = true, .rxpo = params.rxpo, .txpo = params.txpo, .runstdby = true,
                        .mode = .usart_int_clk, .enable = true};
        self.ctrla = a;
        self.intenset = SercomUsartInt{.err = true, .rxc = true};
    }

    pub fn write(self: *volatile SercomUsart, data: u8) void {
        while (!self.intflag.dre) {
            asm volatile("nop");
        }
        self.data = data;
    }
};

pub const Sercom = extern union {
    i2cs: SercomI2cClient,
    i2cm: SercomI2cHost,
    spi: SercomSpi,
    usart: SercomUsart
};

pub const sercom0: *volatile Sercom = @ptrFromInt(SERCOM0_BASE);
pub const sercom1: *volatile Sercom = @ptrFromInt(SERCOM1_BASE);
pub const sercom2: *volatile Sercom = @ptrFromInt(SERCOM2_BASE);
pub const sercom3: *volatile Sercom = @ptrFromInt(SERCOM3_BASE);
pub const sercom4: *volatile Sercom = @ptrFromInt(SERCOM4_BASE);
pub const sercom5: *volatile Sercom = @ptrFromInt(SERCOM5_BASE);
pub const sercom6: *volatile Sercom = @ptrFromInt(SERCOM6_BASE);
pub const sercom7: *volatile Sercom = @ptrFromInt(SERCOM7_BASE);

test "sizeof test" {
    const std = @import("std");
    try std.testing.expectEqual(0x38, @sizeOf(SercomI2cClient));
    try std.testing.expectEqual(0x38, @sizeOf(SercomI2cHost));
    try std.testing.expectEqual(0x38, @sizeOf(SercomSpi));
    try std.testing.expectEqual(0x38, @sizeOf(SercomUsart));
}

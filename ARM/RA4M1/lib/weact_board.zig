const std = @import("std");
const cpu = @import("cpu");
const system = @import("system");
const sci = @import("sci");
const icu = @import("icu");
const mstp = @import("mstp");
const port = @import("port");
const nvic = @import("nvic");
const system_timer = @import("system_timer");
const usart_writer = @import("usart_writer");
const dma_sender = @import("dma_sender");
const dmac = @import("dmac");

//P012
const LED_PIN = 12;
const LED_PIN_MASK: u16 = 1 << LED_PIN;
const LED_PORT = 0;

//P013
const BUTTON_PIN = 13;
const BUTTON_PIN_MASK: u16 = 1 << BUTTON_PIN;
const BUTTON_PORT = 0;

//P201
const MD_BUTTON_PIN = 1;
const MD_BUTTON_PIN_MASK: u16 = 1 << MD_BUTTON_PIN;
const MD_BUTTON_PORT = 2;

//P407
const VBUS_PIN = 1;
const VBUS_PIN_MASK: u16 = 1 << VBUS_PIN;
const VBUS_PORT = 4;

pub const UART_INSTANCE = sci.sci9;
const UART_PORT = 1;
const UART_TX_PIN = 9;
const UART_RX_PIN = 10;
const UART_PSEL = 5;

var uart_callback: *const fn(u8) void = undefined;
var uart_interrupt_no: u8 = undefined;
var dma_sender_instance = dma_sender.DmaSender {
    .dma_start = &usartDmaStart,
    .delayms = system_timer.delayms,
};
var dma_interrupt_no: u8 = undefined;

fn initClocks(frequency: usize) void {
    cpu.prcr.* = cpu.Prcr{.prc0 = true}; // Enable write access to the clock registers

    // 16 MHz crystal oscillator onboard
    system.system.mosccr = system.SystemClockStop{.stop = false};
    while (!system.system.oscsf.moscsf) {
        asm volatile ("nop");
    }

    // 32768 Hz crystal oscillator onboard
    system.system.sosccr = system.SystemClockStop{.stop = false};

    switch (frequency) {
        48_000_000 => {
            // Set the system clock to 48 MHz
            system.system.hococr2 = system.SystemHocoCr2{.hcfrq1 = ._48MHz};
            system.system.hococr = system.SystemClockStop{.stop = false};
            while (!system.system.oscsf.hocosf) {
                asm volatile ("nop");
            }
            system.system.memwait = system.SystemMemwait{.memwait = true};
            system.system.sckscr = .hoco;
            system.system.sckdivcr.ick = .div1;
            system.system.sckdivcr.fck = .div2;
            system.system.sckdivcr.pcka = .div1;
            system.system.sckdivcr.pckb = .div2;
            system.system.sckdivcr.pckc = .div1;
            system.system.sckdivcr.pckd = .div1;
            _ = system.system.sckdivcr;
            cpu.cpu.current_frequency = frequency;
            cpu.cpu.pcka_frequency = 48_000_000;
            cpu.cpu.pckb_frequency = 24_000_000;
            cpu.cpu.pckc_frequency = 48_000_000;
            cpu.cpu.pckd_frequency = 48_000_000;
        },
        32_000_000 => {
            // Set the system clock to 32 MHz
            system.system.hococr2 = system.SystemHocoCr2{.hcfrq1 = ._32MHz};
            system.system.hococr = system.SystemClockStop{.stop = false};
            while (!system.system.oscsf.hocosf) {
                asm volatile ("nop");
            }
            system.system.sckscr = .hoco;
            system.system.sckdivcr.ick = .div1;
            system.system.sckdivcr.fck = .div1;
            system.system.sckdivcr.pcka = .div1;
            system.system.sckdivcr.pckb = .div1;
            system.system.sckdivcr.pckc = .div1;
            system.system.sckdivcr.pckd = .div1;
            _ = system.system.sckdivcr;
            cpu.setAll(frequency);
        },
        24_000_000 => {
            // Set the system clock to 24 MHz
            system.system.hococr2 = system.SystemHocoCr2{.hcfrq1 = ._24MHz};
            system.system.hococr = system.SystemClockStop{.stop = false};
            while (!system.system.oscsf.hocosf) {
                asm volatile ("nop");
            }
            system.system.sckscr = .hoco;
            system.system.sckdivcr.ick = .div1;
            system.system.sckdivcr.fck = .div1;
            system.system.sckdivcr.pcka = .div1;
            system.system.sckdivcr.pckb = .div1;
            system.system.sckdivcr.pckc = .div1;
            system.system.sckdivcr.pckd = .div1;
            _ = system.system.sckdivcr;
            cpu.setAll(frequency);
        },
        16_000_000 => {
            // Set the system clock to 16 MHz
            system.system.sckscr = .mosc;
            system.system.sckdivcr.ick = .div1;
            system.system.sckdivcr.fck = .div1;
            system.system.sckdivcr.pcka = .div1;
            system.system.sckdivcr.pckb = .div1;
            system.system.sckdivcr.pckc = .div1;
            system.system.sckdivcr.pckd = .div1;
            _ = system.system.sckdivcr;
            cpu.setAll(frequency);
        },
        else => {
            // Set the system clock to 8 MHz
            system.system.sckscr = .mosc;
            system.system.sckdivcr.ick = .div2;
            system.system.sckdivcr.fck = .div2;
            system.system.sckdivcr.pcka = .div2;
            system.system.sckdivcr.pckb = .div2;
            system.system.sckdivcr.pckc = .div2;
            system.system.sckdivcr.pckd = .div2;
            _ = system.system.sckdivcr;
        },
    }

    cpu.prcr.* = cpu.Prcr{}; // Disable write access to the clock registers

    system_timer.delay_init(system_timer.init_div1);
}

pub fn uartDmaInit(buffer_size: usize, allocator: std.mem.Allocator) error{OutOfMemory}!void {
    try dma_sender_instance.init(buffer_size, allocator);
    dma_interrupt_no = dmac.initMemoryToPeripheral8(0, @intFromPtr(&UART_INSTANCE.tdr), .SCI9_TXI, &dmaHandler);
}

pub fn initUart(baud: usize, callback: *const fn(u8) void, use_dma: bool) void {
    uart_callback = callback;
    mstp.mstp.mstpcrb.sci9 = false;
    port.pmisc.pwpr = port.PmiscPwpr{.pfswe = false, .b0wi = false};
    port.pmisc.pwpr = port.PmiscPwpr{.pfswe = true, .b0wi = false};
    port.pfs[UART_PORT][UART_TX_PIN] = port.Pfs{.pmr = true, .psel = UART_PSEL}; // TXD
    port.pfs[UART_PORT][UART_RX_PIN] = port.Pfs{.pmr = true, .psel = UART_PSEL, .pcr = true}; // RXD
    port.pmisc.pwpr = port.PmiscPwpr{.pfswe = false, .b0wi = false};
    port.pmisc.pwpr = port.PmiscPwpr{.pfswe = false, .b0wi = true};
    sci.sci9.init(baud);
    uart_interrupt_no = icu.registerInterrupt(.SCI9_RXI, &uartHandler, false);
    if (use_dma) {
        usart_writer.usart_writer.writeCharFunc = usartWriteDma;
        usart_writer.usart_writer.writeFlushFunc = usartFlushDma;
    } else {
        usart_writer.usart_writer.writeCharFunc = uartWrite;
    }
}

pub fn init(frequency: usize) void {
    initClocks(frequency);
    port.port[LED_PORT].setAsOutput(LED_PIN_MASK);
}

pub fn ledOn() void {
    port.port[LED_PORT].setBits(LED_PIN_MASK);
}

pub fn ledOff() void {
    port.port[LED_PORT].clearBits(LED_PIN_MASK);
}

pub fn uartWrite(byte: u8) void {
    UART_INSTANCE.write(byte);
}

pub fn shellWriteCharDma(byte: u8) void {
    usartWriteDma(byte);
    usartFlushDma();
}

pub fn usartWriteDma(byte: u8) void {
    dma_sender_instance.sendChar(byte);
}

pub fn usartFlushDma() void {
    dma_sender_instance.start();
}

fn usartDmaStart(data: []const u8) usize {
    dmac.dmac[0].startTransferMemoryToPeripheral8(data);
    sci.sci9.enableTie(true);
    return data.len;
}

fn dmaHandler() callconv(.c) void {
    dmac.dmac[0].dmsts = dmac.DmacDmsts{}; // clear interrupt flags
    sci.sci9.enableTie(false);
    dma_sender_instance.dmaDone();
    icu.interruptFinished(dma_interrupt_no);
}

fn uartHandler() callconv(.c) void {
    @setRuntimeSafety(false);
    const data = sci.sci9.rdr;
    uart_callback(data);
    icu.interruptFinished(uart_interrupt_no);
}

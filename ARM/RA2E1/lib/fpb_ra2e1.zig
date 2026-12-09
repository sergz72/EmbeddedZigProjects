const std = @import("std");
const cpu = @import("cpu");
const sysc = @import("sysc");
const sci = @import("sci");
const icu = @import("icu");
const mstp = @import("mstp");
const port = @import("port");
const nvic = @import("nvic");
const system_timer = @import("system_timer");
const usart_writer = @import("usart_writer");

//P015
const LED1_PIN = 15;
const LED1_PIN_MASK = 1 << LED1_PIN;
const LED1_PORT = 0;

//P914
const LED2_PIN = 14;
const LED2_PIN_MASK = 1 << LED2_PIN;
const LED2_PORT = 9;

//P205
const BUTTON_PIN = 5;
const BUTTON_PIN_MASK = 1 << BUTTON_PIN;
const BUTTON_PORT = 2;

pub const UART_INSTANCE = sci.sci9;
const UART_PORT = 1;
const UART_TX_PIN = 9;
const UART_RX_PIN = 10;
const UART_PSEL = 5;

var uart_callback: *const fn(u8) void = undefined;
var uart_interrupt_no: u8 = undefined;

fn initClocks(frequency: usize) void {
    cpu.prcr.* = cpu.Prcr{.prc0 = true}; // Enable write access to the clock registers

    // 32768 Hz crystal oscillator onboard
    sysc.sysc.sosccr = sysc.SyscClockStop{.stop = false};

    switch (frequency) {
        48_000_000 => {
            // Set the sysc clock to 48 MHz
            sysc.sysc.hococr = sysc.SyscClockStop{.stop = false};
            while (!sysc.sysc.oscsf.hocosf) {
                asm volatile ("nop");
            }
            sysc.sysc.memwait = sysc.SyscMemwait{.memwait = true};
            sysc.sysc.sckscr = .hoco;
            sysc.sysc.sckdivcr.ick = .div1;
            sysc.sysc.sckdivcr.pckb = .div2;
            sysc.sysc.sckdivcr.pckd = .div1;
            _ = sysc.sysc.sckdivcr;
            cpu.cpu.current_frequency = frequency;
            cpu.cpu.pckb_frequency = 24_000_000;
            cpu.cpu.pckd_frequency = 48_000_000;
        },
        24_000_000 => {
            // Set the sysc clock to 24 MHz
            sysc.sysc.hococr = sysc.SyscClockStop{.stop = false};
            while (!sysc.sysc.oscsf.hocosf) {
                asm volatile ("nop");
            }
            sysc.sysc.sckscr = .hoco;
            sysc.sysc.sckdivcr.ick = .div2;
            sysc.sysc.sckdivcr.pckb = .div2;
            sysc.sysc.sckdivcr.pckd = .div2;
            _ = sysc.sysc.sckdivcr;
            cpu.setAll(frequency);
        },
        12_000_000 => {
            // Set the sysc clock to 12 MHz
            sysc.sysc.hococr = sysc.SyscClockStop{.stop = false};
            while (!sysc.sysc.oscsf.hocosf) {
                asm volatile ("nop");
            }
            sysc.sysc.sckscr = .hoco;
            sysc.sysc.sckdivcr.ick = .div4;
            sysc.sysc.sckdivcr.pckb = .div4;
            sysc.sysc.sckdivcr.pckd = .div4;
            _ = sysc.sysc.sckdivcr;
            cpu.setAll(frequency);
        },
        6_000_000 => {
            // Set the sysc clock to 6 MHz
            sysc.sysc.hococr = sysc.SyscClockStop{.stop = false};
            while (!sysc.sysc.oscsf.hocosf) {
                asm volatile ("nop");
            }
            sysc.sysc.sckscr = .hoco;
            sysc.sysc.sckdivcr.ick = .div8;
            sysc.sysc.sckdivcr.pckb = .div8;
            sysc.sysc.sckdivcr.pckd = .div8;
            _ = sysc.sysc.sckdivcr;
            cpu.setAll(frequency);
        },
        3_000_000 => {
            // Set the sysc clock to 3 MHz
            sysc.sysc.hococr = sysc.SyscClockStop{.stop = false};
            while (!sysc.sysc.oscsf.hocosf) {
                asm volatile ("nop");
            }
            sysc.sysc.sckscr = .hoco;
            sysc.sysc.sckdivcr.ick = .div16;
            sysc.sysc.sckdivcr.pckb = .div16;
            sysc.sysc.sckdivcr.pckd = .div16;
            _ = sysc.sysc.sckdivcr;
            cpu.setAll(frequency);
        },
        else => {
            // Set the sysc clock to 8 MHz
            sysc.sysc.sckscr = .moco;
            sysc.sysc.sckdivcr.ick = .div1;
            sysc.sysc.sckdivcr.pckb = .div1;
            sysc.sysc.sckdivcr.pckd = .div1;
            _ = sysc.sysc.sckdivcr;
        },
    }

    cpu.prcr.* = cpu.Prcr{}; // Disable write access to the clock registers

    system_timer.delayInit(system_timer.init_div1);
}

pub fn initUart(baud: usize, callback: *const fn(u8) void) void {
    uart_callback = callback;
    mstp.mstp.mstpcrb.sci9 = false;
    port.pmisc.pwpr = port.PmiscPwpr{.pfswe = false, .b0wi = false};
    port.pmisc.pwpr = port.PmiscPwpr{.pfswe = true, .b0wi = false};
    port.pfs[UART_PORT][UART_TX_PIN] = port.Pfs{.pmr = true, .psel = UART_PSEL}; // TXD
    port.pfs[UART_PORT][UART_RX_PIN] = port.Pfs{.pmr = true, .psel = UART_PSEL, .pcr = true}; // RXD
    port.pmisc.pwpr = port.PmiscPwpr{.pfswe = false, .b0wi = false};
    port.pmisc.pwpr = port.PmiscPwpr{.pfswe = false, .b0wi = true};
    sci.sci9.init(baud);
    uart_interrupt_no = 4;
    icu.registerInterrupt(4, 0x1E, &uartHandler, false);
    usart_writer.usart_writer.writeCharFunc = uartWrite;
}

pub fn init(frequency: usize) void {
    initClocks(frequency);
    port.port[LED1_PORT].setAsOutput(LED1_PIN_MASK);
    port.port[LED2_PORT].setAsOutput(LED2_PIN_MASK);
}

pub fn led1On() void {
    port.port[LED1_PORT].setBits(LED1_PIN_MASK);
}

pub fn led1Off() void {
    port.port[LED1_PORT].clearBits(LED1_PIN_MASK);
}

pub fn led2On() void {
    port.port[LED2_PORT].setBits(LED2_PIN_MASK);
}

pub fn led2Off() void {
    port.port[LED2_PORT].clearBits(LED2_PIN_MASK);
}

pub fn uartWrite(byte: u8) void {
    UART_INSTANCE.write(byte);
}

fn uartHandler() callconv(.c) void {
    @setRuntimeSafety(false);
    const data = sci.sci9.rdr;
    uart_callback(data);
    icu.interruptFinished(uart_interrupt_no);
}

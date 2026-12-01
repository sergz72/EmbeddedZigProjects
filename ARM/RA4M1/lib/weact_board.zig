const cpu = @import("cpu");
const system = @import("system");
const sci = @import("sci");
const icu = @import("icu");
const mstp = @import("mstp");
const port = @import("port");
const nvic = @import("nvic");
const system_timer = @import("system_timer");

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

const UART_INSTANCE = sci.sci9;
const UART_PORT = 1;
const UART_TX_PIN = 9;
const UART_RX_PIN = 10;
const UART_PSEL = 5;
const UART_BAUD_RATE = 115200;

export fn ApplicationInterrupt0Handler() callconv(.c) void {
    const data = sci.sci9.rdr;
    sci.sci9.tdr = data;
    icu.icu.ielsr[0].ir = false;
}

fn initClocks() void {
    cpu.prcr.* = cpu.Prcr{.prc0 = true}; // Enable write access to the clock registers

    // 16 MHz crystal oscillator onboard
    system.system.mosccr = system.SystemClockStop{.stop = false};
    while (!system.system.oscsf.moscsf) {
        asm volatile ("nop");
    }

    // 32768 Hz crystal oscillator onboard
    system.system.sosccr = system.SystemClockStop{.stop = false};

    system.system.sckscr = .mosc;
    system.system.sckdivcr.ick = .div2;
    system.system.sckdivcr.fck = .div2;
    system.system.sckdivcr.pcka = .div2;
    system.system.sckdivcr.pckb = .div2;
    system.system.sckdivcr.pckc = .div2;
    system.system.sckdivcr.pckd = .div2;
    _ = system.system.sckdivcr;

    cpu.prcr.* = cpu.Prcr{}; // Disable write access to the clock registers
}

pub fn initUart() void {
    mstp.mstp.mstpcrb.sci9 = false;
    port.pmisc.pwpr = port.PmiscPwpr{.pfswe = false, .b0wi = false};
    port.pmisc.pwpr = port.PmiscPwpr{.pfswe = true, .b0wi = false};
    port.pfs[UART_PORT][UART_TX_PIN] = port.Pfs{.pmr = true, .psel = UART_PSEL}; // TXD
    port.pfs[UART_PORT][UART_RX_PIN] = port.Pfs{.pmr = true, .psel = UART_PSEL, .pcr = true}; // RXD
    port.pmisc.pwpr = port.PmiscPwpr{.pfswe = false, .b0wi = false};
    port.pmisc.pwpr = port.PmiscPwpr{.pfswe = false, .b0wi = true};
    sci.sci9.brr = 1; // 115200 baud rate, 8 MHz clock
    sci.sci9.mddr = 236; // 115200 baud rate, 8 MHz clock
    sci.sci9.semr = sci.SciSemr{.brme = true};
    sci.sci9.scr = sci.SciScr{.rie = true, .re = true, .te = true};
    icu.icu.ielsr[0] = icu.IcuIelsr{.iels = .SCI9_RXI};
    nvic.enableInterrupt(0);
}

pub fn init() void {
    initClocks();
    system_timer.delay_init(system_timer.init_div1);
    port.port[LED_PORT].setAsOutput(LED_PIN_MASK);
}

pub fn ledOn() void {
    port.port[LED_PORT].setBits(LED_PIN_MASK);
}

pub fn ledOff() void {
    port.port[LED_PORT].clearBits(LED_PIN_MASK);
}

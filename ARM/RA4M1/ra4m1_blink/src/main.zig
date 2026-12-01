const cpu = @import("cpu");
const system = @import("system");
const port = @import("port");
const gpt = @import("gpt");
const nvic = @import("nvic");
const icu = @import("icu");
const agt = @import("agt");
const mstp = @import("mstp");
const system_timer = @import("system_timer");
const sci = @import("sci");

const LED_PIN = 12;
const LED_PIN_MASK: u16 = 1 << LED_PIN;
const LED_PORT = 0;

const UART_INSTANCE = sci.sci9;
const UART_PORT = 1;
const UART_TX_PIN = 9;
const UART_RX_PIN = 10;
const UART_PSEL = 5;
const UART_BAUD_RATE = 115200;

var timer_interrupt: bool = undefined;

export fn ApplicationInterrupt0Handler() callconv(.c) void {
    timer_interrupt = true;
    agt.agt[0].agtcr.tundf = false;
    icu.icu.ielsr[0].ir = false;
}

export fn ApplicationInterrupt1Handler() callconv(.c) void {
    const data = sci.sci9.rdr;
    sci.sci9.tdr = data;
    icu.icu.ielsr[1].ir = false;
}

fn initClocks() void {
    cpu.prcr.* = cpu.Prcr{.prc0 = true}; // Enable write access to the clock registers
    // 16 mhz crystal oscillator onboard
    system.system.mosccr = system.SystemClockStop{.stop = false};
    while (!system.system.oscsf.moscsf) {
        asm volatile ("nop");
    }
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

fn initGpt() void {
    system.system.mstpcrd.gpt32 = false;
    timer_interrupt = false;
    gpt.gpt32[0].gtpr = cpu.cpu.pckd_frequency / 10 - 1;
    icu.icu.ielsr[0] = icu.IcuIelsr{.iels = .GPT0_COUNTER_OVERFLOW};
    nvic.nvic.interrupt_enable(0);
    gpt.gpt32[0].gtcr = gpt.GptCr{.cst = true}; // start timer
}

fn initAgt() void {
    system.system.vbtcr1 = system.SystemVbtcr1{.bpwswstp = true}; // Stop battery power supply switch.
    mstp.mstp.mstpcrd.agt0 = false;
    timer_interrupt = false;
    agt.agt[0].agt = 32768 - 1;
    agt.agt[0].agtmr1 = agt.AgtMr1{.tck = .agtlclk};
    icu.icu.ielsr[0] = icu.IcuIelsr{.iels = .AGT0_INT};
    nvic.enableInterrupt(0);
    agt.agt[0].agtcr = agt.AgtCr{.tstart = true};
}

fn initUart() void {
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
    icu.icu.ielsr[1] = icu.IcuIelsr{.iels = .SCI9_RXI};
    nvic.enableInterrupt(1);
}

export fn SystemInit() callconv(.c) void {
    initClocks();
    system_timer.delay_init(system_timer.init_div1);
    port.port[LED_PORT].setAsOutput(LED_PIN_MASK);
    //initGpt();
    initAgt();
    initUart();
}

export fn main() callconv(.c) noreturn {
    var led_state = false;
    while (true) {
        asm volatile ("wfi");
        if (!timer_interrupt)
            continue;
        timer_interrupt = false;
        led_state = !led_state;
        if (led_state) {
            port.port[LED_PORT].setBits(LED_PIN_MASK);
        } else {
            port.port[LED_PORT].clearBits(LED_PIN_MASK);
        }
    }
}

const cpu = @import("cpu");
const system = @import("system");
const gpt = @import("gpt");
const nvic = @import("nvic");
const icu = @import("icu");
const agt = @import("agt");
const mstp = @import("mstp");
const board = @import("board");

var timer_interrupt: bool = undefined;

export fn ApplicationInterrupt1Handler() callconv(.c) void {
    timer_interrupt = true;
    agt.agt[0].agtcr.tundf = false;
    icu.icu.ielsr[1].ir = false;
}

fn initGpt() void {
    system.system.mstpcrd.gpt32 = false;
    timer_interrupt = false;
    gpt.gpt32[0].gtpr = cpu.cpu.pckd_frequency / 10 - 1;
    icu.icu.ielsr[1] = icu.IcuIelsr{.iels = .GPT0_COUNTER_OVERFLOW};
    nvic.nvic.interrupt_enable(1);
    gpt.gpt32[0].gtcr = gpt.GptCr{.cst = true}; // start timer
}

fn initAgt() void {
    system.system.vbtcr1 = system.SystemVbtcr1{.bpwswstp = true}; // Stop battery power supply switch.
    mstp.mstp.mstpcrd.agt0 = false;
    timer_interrupt = false;
    agt.agt[0].agt = 32768 - 1;
    agt.agt[0].agtmr1 = agt.AgtMr1{.tck = .agtlclk};
    icu.icu.ielsr[1] = icu.IcuIelsr{.iels = .AGT0_INT};
    nvic.enableInterrupt(1);
    agt.agt[0].agtcr = agt.AgtCr{.tstart = true};
}

export fn SystemInit() callconv(.c) void {
    board.init(48_000_000);
    //initGpt();
    initAgt();
    board.initUart();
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
            board.ledOn();
        } else {
            board.ledOff();
        }
    }
}

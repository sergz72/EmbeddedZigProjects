const cpu = @import("cpu");
const system = @import("system");
const nvic = @import("nvic");
const icu = @import("icu");
const agt = @import("agt");
const mstp = @import("mstp");
const board = @import("board");
const shell = @import("shell");
const scb = @import("scb");
const dmac = @import("dmac");

pub var timer_interrupt: bool = undefined;
var timer_interrupt_no: u8 = undefined;
pub var sh: *shell.Shell = undefined;

export fn timerHandler() callconv(.c) void {
    timer_interrupt = true;
    agt.agt[0].agtcr.tundf = false;
    icu.interruptFinished(timer_interrupt_no);
}

fn initAgt() void {
    system.system.vbtcr1 = system.SystemVbtcr1{.bpwswstp = true}; // Stop battery power supply switch.
    mstp.mstp.mstpcrd.agt0 = false;
    timer_interrupt = false;
    agt.agt[0].agt = 32768 - 1;
    agt.agt[0].agtmr1 = agt.AgtMr1{.tck = .agtlclk};
    timer_interrupt_no = icu.registerInterrupt(.AGT0_INT, &timerHandler, false);
}

export fn SystemInit() callconv(.c) void {
    board.init(48000000);
    initAgt();
    dmac.init();
    board.initUart(115200, &usartCallback, true);
    mstp.mstp.mstpcrc.cac = false;
}

fn usartCallback(data: u8) void {
    sh.processChar(0, data);
}

pub fn reboot() void {
    scb.reboot();
}

pub fn wdtReset() void {
    //iwdg.iwdg.reload();
}

pub fn getResetCause() []const u8 {
    return "Unknown"; //rcc.rcc.getResetCause();
}

pub fn startTimer() void {
    agt.agt[0].agtcr = agt.AgtCr{.tstart = true};
}
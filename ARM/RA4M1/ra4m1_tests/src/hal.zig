const cpu = @import("cpu");
const system = @import("system");
const gpt = @import("gpt");
const nvic = @import("nvic");
const icu = @import("icu");
const agt = @import("agt");
const mstp = @import("mstp");
const board = @import("board");
const shell = @import("shell");
const scb = @import("scb");

pub var timer_interrupt: bool = undefined;
pub var sh: *shell.Shell = undefined;

export fn ApplicationInterrupt1Handler() callconv(.c) void {
    timer_interrupt = true;
    agt.agt[0].agtcr.tundf = false;
    icu.icu.ielsr[1].ir = false;
}

fn initAgt() void {
    system.system.vbtcr1 = system.SystemVbtcr1{.bpwswstp = true}; // Stop battery power supply switch.
    mstp.mstp.mstpcrd.agt0 = false;
    timer_interrupt = false;
    agt.agt[0].agt = 32768 - 1;
    agt.agt[0].agtmr1 = agt.AgtMr1{.tck = .agtlclk};
    icu.icu.ielsr[1] = icu.IcuIelsr{.iels = .AGT0_INT};
    nvic.enableInterrupt(1);
}

export fn SystemInit() callconv(.c) void {
    board.init(48000000);
    initAgt();
    board.initUart(115200, &usartCallback);
    mstp.mstp.mstpcrc.cac = false;
}

fn usartCallback(data: u8) void {
    sh.processChar(0, data);
}

pub fn reboot() void {
    scb.scb.reboot();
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
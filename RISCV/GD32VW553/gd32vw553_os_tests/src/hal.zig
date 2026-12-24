const cpu_timer = @import("cpu_timer");
const board = @import("board");
const cpu = @import("cpu");
const eclic = @import("eclic");
const interrupts = @import("interrupts");
const rcu = @import("rcu");
const shell = @import("shell");
const fwdgt = @import("fwdgt");

pub var sh: *shell.Shell = undefined;

fn usart_callback(c: u8) void {
    sh.processChar(0, c);
}

inline fn initClock() void {
    rcu.enableIrc32k();
}

export fn SystemInit() callconv(.c) void {
    board.init();
    rcu.enableHxtal();
    if (!rcu.pllInit(true, 40000000, 80000000)) {
        @trap();
    }
    cpu_timer.delayInit();
    board.initUsart(115200, &usart_callback, true);
    if (!fwdgt.init(10000)) {
        while (true) {}
    }
}

pub fn reboot() void {
    cpu_timer.softwareReset();
}

pub fn wdtReset() void {
    fwdgt.reload();
}

pub fn getResetCause() []const u8 {
    return rcu.getResetCause();
}

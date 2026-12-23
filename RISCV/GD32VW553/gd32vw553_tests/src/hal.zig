const cpu_timer = @import("cpu_timer");
const board = @import("board");
const timer = @import("timer");
const cpu = @import("cpu");
const eclic = @import("eclic");
const interrupts = @import("interrupts");
const rcu = @import("rcu");
const shell = @import("shell");
const fmc = @import("fmc");
const trng = @import("trng");
const rtc = @import("rtc");

const TIMER_INSTANCE = timer.bctm5;

pub var timer_interrupt: bool = undefined;
pub var sh: *shell.Shell = undefined;

fn usart_callback(c: u8) void {
    sh.processChar(0, c);
}

inline fn initClock() void {
    rcu.enableIrc32k();
}

fn initTimer() void {
    rcu.rcu.apb1en.timer5en = true;
    TIMER_INSTANCE.psc = @truncate(cpu.cpu.apb1_frequency / 10000 - 1);
    TIMER_INSTANCE.car = 10000 - 1; //1 second interval
    TIMER_INSTANCE.dmainten = .{.upie = true};
    eclic.enableIrq(interrupts.Interrupt.TIMER5);
    timer_interrupt = false;
}

export fn SystemInit() callconv(.c) void {
    board.init();
    rcu.enableHxtal();
    if (!rcu.pllInit(true, 40000000, 80000000)) {
        @trap();
    }
    cpu_timer.delayInit();
    board.initUsart(115200, &usart_callback, true);
    initTimer();
    trng.init();
    rcu.rcu.ahb1en.crcen = true;
    rcu.rcu.ahb2en.cauen = true;
    rtc.init(3);
}

pub inline fn startTimer() void {
    TIMER_INSTANCE.ctl0 = .{.cen = true, .arse = true};
}

pub fn flashWrite(address: usize, data: []const u8) fmc.FmcError!void {
    fmc.flashUnlock();
    defer fmc.flashLock();
    try fmc.write(address, data);
}

pub fn flashSectorErase(address: usize) fmc.FmcError!void {
    fmc.flashUnlock();
    defer fmc.flashLock();
    try fmc.pageErase(address);
}

pub fn reboot() void {
    cpu_timer.softwareReset();
}

pub fn wdtReset() void {
    //iwdg.iwdg.reload();
}

pub fn getResetCause() []const u8 {
    return rcu.getResetCause();
}

export fn TIMER5_IRQHandler() callconv(.c) void {
    if (TIMER_INSTANCE.intf.upif) {
        timer_interrupt = true;
        // clear interrupt flag
        TIMER_INSTANCE.intf = timer.TimerIntf{};
    }
}

const nucleo = @import("nucleo");
const hal = @import("hal");
const system_timer = @import("system_timer");

export fn SystemInit() callconv(.c) void {
}

export fn main() callconv(.c) noreturn {
    hal.init_core0();
    while (true) {
        nucleo.ledGreenOn();
        system_timer.delayms(1000);
        nucleo.ledGreenOff();
        system_timer.delayms(1000);
    }
}

export fn ExitRun0Mode() callconv(.c) void {
}
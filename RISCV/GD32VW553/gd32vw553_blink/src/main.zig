const cpu = @import("cpu");
const gpio = @import("gpio");
const handlers = @import("handlers");
const eclic = @import("eclic");
const interrupts = @import("interrupts");
const csrs = @import("csrs");

const LED_PIN = 2;
const LED_PIN_MASK = 1 << LED_PIN;
const LED_PORT = gpio.gpiob;

comptime {
    // Forces Zig to analyze and keep exported symbols/declarations
    _ = handlers; 
}

export fn eclic_mtip_handler() callconv(.c) void {
    eclic.clearPendingIrq(interrupts.Interrupt.CLIC_INT_TMR);
}

export fn SystemInit() callconv(.c) void {
    csrs.enableICache();
    eclic.init();
    csrs.disableAllCounters();
}

fn ledOn() void {
    //LED_PORT.bshr = LED_PIN_MASK;
}

fn ledOff() void {
    //LED_PORT.bcr = LED_PIN_MASK;
}

export fn main() callconv(.c) noreturn {
    while (true) {
        asm volatile ("wfi");
    }
}

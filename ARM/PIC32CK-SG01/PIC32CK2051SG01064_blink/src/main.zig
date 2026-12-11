const std = @import("std");
const port = @import("port");
const system_timer = @import("system_timer");

//PD05
const LED_PIN = 5;
const LED_PIN_MASK = 1 << LED_PIN;
const LED_PORT = 3; // Port D

pub const panic = std.debug.no_panic;

export fn SystemInit() callconv(.c) void {
    system_timer.delayInit(system_timer.init_div1);
    port.ports_sec[LED_PORT].dirset = LED_PIN_MASK;
}

export fn main() callconv(.c) noreturn {
    while (true) {
        system_timer.delayms(1000);
        port.ports_sec[LED_PORT].outtgl = LED_PIN_MASK;
    }
}

const system_timer = @import("system_timer");
const gpio = @import("gpio");
const io_mux = @import("io_mux");
const rtc_cntl = @import("rtc_cntl");
const timg = @import("timg");

const LED_PIN = 7;
const LED_PIN_MASK = 1 << LED_PIN;

export fn SystemInit() callconv(.c) void {
}

fn ledOn() void {
}

fn ledOff() void {
}

export fn main() callconv(.c) noreturn {
    while (true) {
        system_timer.delayms(1000);
        ledOn();
        system_timer.delayms(1000);
        ledOff();
    }
}

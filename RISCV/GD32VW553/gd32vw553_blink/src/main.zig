const cpu = @import("cpu");
const gpio = @import("gpio");
const handlers = @import("handlers");
const eclic = @import("eclic");
const csrs = @import("csrs");
const rcu = @import("rcu");
const cpu_timer = @import("cpu_timer");

const LED_PIN = 13;
const LED_PIN_MASK = 1 << LED_PIN;
const LED_PORT = gpio.gpioc;
const LED_INIT: gpio.GpioInit = .{
    .mode = .output
};

comptime {
    // Forces Zig to analyze and keep exported symbols/declarations
    _ = handlers; 
}

fn ledInit() void {
    rcu.rcu.ahb1en = rcu.RcuAhb1en{.pcen = true};
    LED_PORT.init(LED_PIN_MASK, LED_INIT);
}

export fn SystemInit() callconv(.c) void {
    csrs.enableICache();
    eclic.init();
    csrs.disableAllCounters();
    ledInit();
    cpu_timer.delayInit();
}

fn ledToggle() void {
    LED_PORT.toggle(LED_PIN_MASK);
}


export fn main() callconv(.c) noreturn {
    while (true) {
        cpu_timer.delayUs(1000000);
        ledToggle();
    }
}

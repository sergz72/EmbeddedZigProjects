const rcu = @import("rcu");
const gpio = @import("gpio");
const cpu = @import("cpu");
const system_timer = @import("system_timer");

const LED_PIN = 2;
const LED_PIN_MASK: u16 = 1 << LED_PIN;
const LED_PORT = gpio.gpiob;

export fn SystemInit() callconv(.c) void {
    system_timer.delayInit(system_timer.init_div1);
    rcu.rcu.apb2en = rcu.RcuApb2{.pb = true};
    LED_PORT.init(LED_PIN_MASK, .output_push_pull, .low);
}

export fn main() callconv(.c) noreturn {
    while (true) {
        LED_PORT.set(LED_PIN_MASK);
        system_timer.delayms(1000);
        LED_PORT.clear(LED_PIN_MASK);
        system_timer.delayms(1000);
    }
}

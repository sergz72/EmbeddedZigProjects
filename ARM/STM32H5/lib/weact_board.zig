const gpio = @import("gpio");
const rcc = @import("rcc");
const cpu = @import("cpu");
const system_timer = @import("system_timer");

const LED_PIN = 13;
const LED_PIN_MASK = 1 << LED_PIN;
const LED_PORT = gpio.gpioc;
const LED_GPIO_INIT: gpio.GpioInit = .{
    .mode = .output,
    .speed = .low
};

const BUTTON_PIN = 0;
const BUTTON_PIN_MASK = 1 << BUTTON_PIN;
const BUTTON_PORT = gpio.gpioa;
const BUTTON_GPIO_INIT: gpio.GpioInit = .{
    .mode = .input
};

var rcc_init = rcc.RccInit{};

pub inline fn ledOn() void {
    LED_PORT.setPins(LED_PIN_MASK);
}

pub inline fn ledOff() void {
    LED_PORT.clearPins(LED_PIN_MASK);
}

pub fn initClock(cpu_frequency: usize) void {
    rcc_init.pll1_init.pllp_frequency = cpu_frequency;
    rcc_init.pll1_init.pll_characteristics = rcc.PllCharacteristicsH503;
    rcc.init(&rcc_init) catch {
        while (true) {}
    };
    cpu.setAll(cpu_frequency);
}

pub fn initLeds() void {
    rcc.rcc.hpenr.ahb2.gpiocen = true;
    LED_PORT.init(LED_PIN_MASK, LED_GPIO_INIT);
}

pub fn initButton() void {
    rcc.rcc.hpenr.ahb2.gpioaen = true;
    BUTTON_PORT.init(BUTTON_PIN_MASK, BUTTON_GPIO_INIT);
}

pub fn init(cpu_frequency: usize) void {
    initClock(cpu_frequency);
    system_timer.delayInit(system_timer.init_div8);
    initLeds();
    initButton();
}

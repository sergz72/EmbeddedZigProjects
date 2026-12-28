const gpio = @import("gpio");
const rcc = @import("rcc");

const LED_PORT = gpio.gpiob;
const LED_PIN = 2;
const LED_PIN_MASK = 1 << LED_PIN;

const KEY_PIN = 0;
const KEY_PIN_MASK = 1 << KEY_PIN;
const KEY_PORT = gpio.gpioa;

inline fn initLed() void {
    LED_PORT.init(LED_PIN_MASK, gpio.GpioModeOutputSlowSpeed | gpio.GpioCnfOutputPushPull);
}

inline fn initKey() void {
    KEY_PORT.init(KEY_PIN_MASK, gpio.GpioModeInput | gpio.GpioCnfInputPullupPulldown);
}

pub fn init() void {
    rcc.rcc.apb2pcenr = rcc.RccCfgrApb2pcEnr{
        .iopaen = true, .iopben = true, .afioen = true
    };
    initLed();
    initKey();
}

pub inline fn ledOn() void {
    LED_PORT.set(LED_PIN_MASK);
}

pub inline fn ledOff() void {
    LED_PORT.clear(LED_PIN_MASK);
}

pub inline fn keyPressed() bool {
    return KEY_PORT.in() & KEY_PIN_MASK != 0;
}

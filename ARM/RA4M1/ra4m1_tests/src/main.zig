const hal = @import("hal");
const board = @import("board");

export fn main() callconv(.c) noreturn {
    var led_state = false;
    while (true) {
        asm volatile ("wfi");
        if (!hal.timer_interrupt)
            continue;
        hal.timer_interrupt = false;
        led_state = !led_state;
        if (led_state) {
            board.ledOn();
        } else {
            board.ledOff();
        }
    }
}

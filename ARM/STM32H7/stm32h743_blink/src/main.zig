const board = @import("nucleo");
const hal = @import("hal");
const system_timer = @import("system_timer");

export fn main() callconv(.c) noreturn {
    while (true) {
        hal.ledRedToggle();
        system_timer.delayms(500);
        hal.ledYellowToggle();
        system_timer.delayms(500);
        hal.ledGreenToggle();
        system_timer.delayms(500);
    }
}

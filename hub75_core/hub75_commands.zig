const std = @import("std");
const hal = @import("hal");
const hub75 = @import("hub75");
const init_image = @import("init_image");

var dma_buffer: []u16 = undefined;

fn hub75Convert(image: []const u8, config: *const hub75.Config) void {
    hal.ledProcessingOn();
    if (!hub75.convert(image, dma_buffer, config)) {
        hal.ledErrorOn();
        hal.stopHub75Dma();
        while (true) {}
    }
    hal.ledProcessingOff();
}

pub fn mainLoop(a: std.mem.Allocator, periodic_timer_frequency: usize) noreturn {
    dma_buffer = a.alloc(u16, hub75.getArraySize(&init_image.hub75_config)) catch {
        hal.ledErrorOn();
        while (true){}
    };
    hub75Convert(&init_image.init_image, &init_image.hub75_config);
    hal.startHub75Dma(dma_buffer);

    hal.startTimer();

    var led_counter: usize = 0;
    while (true) {
        asm volatile ("wfi");
        hal.wdtReset();
        if (hal.timer_interrupt) {
            hal.timer_interrupt = false;
            led_counter += 1;
            if (led_counter >= periodic_timer_frequency) {
                led_counter = 0;
                hal.ledTimerToggle();
            }
        }
    }
}

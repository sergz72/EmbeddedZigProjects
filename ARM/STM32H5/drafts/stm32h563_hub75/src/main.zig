const std = @import("std");
const hal = @import("hal");
const allocator = @import("allocator");
const board = @import("board");
const usb_cdc_impl = @import("usb_cdc_impl");
const rcc = @import("rcc");
const init_image = @import("init_image");
const hub75 = @import("hub75");

const hub75_config = hub75.Config{
    .width = 64,
    .colors = 16,
    .brightness = 10
};

var dma_buffer: []u16 = undefined;

fn cdcRxCallback(data: []const u8) void {
    for (data) |c| {
        _ = c;
        //todo: handle received character
    }
}

fn hub75Convert(image: []const u8) void {
    board.ledYellowOn();
    if (!hub75.convert(image, dma_buffer, &hub75_config)) {
        board.ledRedOn();
        hal.stopHub75Dma();
        while (true) {}
    }
    board.ledYellowOff();
}

export fn main() callconv(.c) noreturn {
    const a = allocator.buildAllocator();

    usb_cdc_impl.init(.pll1q, &cdcRxCallback, 10240, a) catch {
        board.ledRedOn();
        while (true){}
    };

    dma_buffer = a.alloc(u16, hub75.getArraySize(&hub75_config)) catch {
        board.ledRedOn();
        while (true){}
    };
    hub75Convert(&init_image.init_image);
    hal.startHub75Dma(dma_buffer);

    hal.startTimer();

    while (true) {
        asm volatile ("wfi");
        hal.wdtReset();
        if (hal.timer_interrupt) {
            hal.timer_interrupt = false;
            hal.ledToggle();
        }
    }
}

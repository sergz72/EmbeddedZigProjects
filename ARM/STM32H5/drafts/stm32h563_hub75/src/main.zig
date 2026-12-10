const std = @import("std");
const hal = @import("hal");
const allocator = @import("allocator");
const board = @import("board");
const usb_cdc_impl = @import("usb_cdc_impl");
const rcc = @import("rcc");

fn cdcRxCallback(data: []const u8) void {
    for (data) |c| {
        _ = c;
        //todo: handle received character
    }
}

export fn main() callconv(.c) noreturn {
    const a = allocator.buildAllocator();

    usb_cdc_impl.init(.pll1q, &cdcRxCallback, 10240, a) catch { while (true){} };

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

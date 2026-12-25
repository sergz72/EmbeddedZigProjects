const std = @import("std");

extern var _ram_start: anyopaque;
extern var _ram_end: anyopaque;

var allocator = std.heap.FixedBufferAllocator{
    .buffer = undefined,
    .end_index = 0
};

pub fn buildAllocator() std.mem.Allocator {
    const start_addr = @intFromPtr(&_ram_start);
    const end_addr = @intFromPtr(&_ram_end);

    const heap_len = end_addr - start_addr;

    const raw_ptr: [*]u8 = @ptrCast(&_ram_start);

    allocator.buffer = raw_ptr[0..heap_len];
    return allocator.allocator();
}

pub fn getFreeSize() usize {
    return allocator.buffer.len - allocator.end_index;
}

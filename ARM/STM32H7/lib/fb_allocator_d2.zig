const std = @import("std");

extern var _d2_start: anyopaque;
extern var _d2_end: anyopaque;

var allocator = std.heap.FixedBufferAllocator{
    .buffer = undefined,
    .end_index = 0
};

pub fn buildAllocator() std.mem.Allocator {
    const start_addr = @intFromPtr(&_d2_start);
    const end_addr = @intFromPtr(&_d2_end);

    const heap_len = end_addr - start_addr;

    const raw_ptr: [*]u8 = @ptrCast(&_d2_start);

    allocator.buffer = raw_ptr[0..heap_len];
    return allocator.allocator();
}

pub fn getFreeSize() usize {
    return allocator.buffer.len - allocator.end_index;
}

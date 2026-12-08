const std = @import("std");

pub fn lock(ptr: *volatile usize) void {
    asm volatile (
        \\  movs r1, #1
        \\1:
        \\  ldrex r2, [%[lock]]
        \\  cmp   r2, #1
        \\  beq   2f
        \\  strex r2, r1, [%[lock]]
        \\  cmp   r2, #0
        \\  bne   1b
        \\  dmb
        \\  b     3f
        \\2:
        \\  wfe
        \\  b     1b
        \\3:
        :
        : [lock] "r" (ptr),
        : .{.r1 = true, .r2 = true}
    );
}

pub fn unlock(ptr: *volatile usize) void {
    asm volatile (
        \\  movs r1, #0
        \\  dmb
        \\  str r1, [%[lock]]
        \\  dsb
        \\  sev
        :
        : [lock] "r" (ptr),
        : .{.r1 = true}
    );
}

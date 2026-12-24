const std = @import("std");
const cpu = @import("cpu");

const Task = extern struct {
    sp: usize,
    reserved: usize,
    sleep_to: u64
};

var tasks: [16]Task = undefined;
var next_task: usize = undefined;
export var current_task: *Task = undefined;
var current_task_id: usize = undefined;
var get_time: *const fn() u64 = undefined;
var sleep_until: *const fn(u64) void = undefined;

pub extern fn osDelay(delay_ms: usize) callconv(.c) void;

pub fn init(get_time_func: *const fn() u64, sleep_until_func: *const fn(u64) void) void {
    get_time = get_time_func;
    sleep_until = sleep_until_func;
    current_task = &tasks[0];
    current_task.sleep_to = 0;
    current_task_id = 0;
    next_task = 1;
}

pub fn createTask(stack_size: usize, allocator: std.mem.Allocator, handler: *const fn() void) error{OutOfMemory,NoFreeTasks,InvalidSize}!void {
    @setRuntimeSafety(false);
    if (stack_size < 4096 or stack_size & 3 != 0) return error.InvalidSize;
    if (next_task >= tasks.len) return error.NoFreeTasks;
    const stack = try allocator.alloc(u32, stack_size / 4);
    const stack_top = @intFromPtr(stack.ptr) + stack_size;
    var t = &tasks[next_task];
    t.sp = stack_top - cpu.OS_CONTEXT_SIZE;
    t.sleep_to = 0;
    next_task += 1;
    const pcp: *usize = @ptrFromInt(t.sp + cpu.OS_CONTEXT_PC_OFFSET);
    pcp.* = @intFromPtr(handler);
}

export fn taskSwitch(delay_ms: usize) callconv(.c) void {
    @setRuntimeSafety(false);
    const time = get_time();
    var min_time = time + delay_ms;
    var min_time_task = current_task;
    var min_time_task_id = current_task_id;
    current_task.sleep_to = min_time;
    var ct = current_task_id;
    while (true) {
        ct += 1;
        if (ct >= next_task) ct = 0;
        if (ct == current_task_id) break;
        const ctask = &tasks[ct];
        if (ctask.sleep_to <= time) {
            current_task_id = ct;
            current_task = ctask;
            return;
        }
        if (ctask.sleep_to < min_time) {
            min_time = ctask.sleep_to;
            min_time_task = ctask;
            min_time_task_id = ct;
        }
    }
    sleep_until(min_time);
    current_task = min_time_task;
    current_task_id = min_time_task_id;
}
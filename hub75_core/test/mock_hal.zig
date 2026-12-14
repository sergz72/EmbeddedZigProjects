pub fn ledProcessingOn() void {}

pub fn ledProcessingOff() void {}

pub fn ledErrorOn() void {}

pub fn ledTimerToggle() void {}

pub fn stopHub75Dma() void {}

pub fn crc32(data: []const u8) u32 {
    _ = data;
    return 0;
}

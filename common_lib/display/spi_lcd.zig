const font = @import("font");

pub const BLACK_COLOR   : u16 = 0;
pub const BLUE_COLOR    : u16 = 0x1F00;
pub const RED_COLOR     : u16 = 0x00F8;
pub const GREEN_COLOR   : u16 = 0xE007;
pub const CYAN_COLOR    : u16 = 0xFF7F;
pub const MAGENTA_COLOR : u16 = 0x1FF8;
pub const YELLOW_COLOR  : u16 = 0xE0FF;
pub const WHITE_COLOR   : u16 = 0xFFFF;
pub const GRAY_COLOR    : u16 = 0x3084;

pub const SpiLcdInterface = struct {
    writer: *const fn ([]const u8) void,
    dc_set: *const fn (bool) void,
    cs_set: *const fn (bool) void,
    set_window: *const fn (*anyopaque, u16, u16, u16, u16) void,
};

pub const SpiLcd = struct {
    interface: SpiLcdInterface,
    width: u16,
    height: u16,
    ctx: *anyopaque,

    pub fn sendCommand(self: *const SpiLcd, cmd: u8) void {
        self.interface.dc_set(false);
        self.interface.writer((&cmd)[0..1]);
    }

    pub fn sendCommands(self: *const SpiLcd, cmd: []const u8) void {
        self.interface.dc_set(false);
        self.interface.writer(cmd);
    }

    pub fn sendData(self: *const SpiLcd, data: []u8) void {
        self.interface.dc_set(true);
        self.interface.writer(data);
    }

    pub fn rectFill(self: *const SpiLcd, x: u16, y: u16, dx: u16, dy: u16, color: u16) void {
        self.interface.set_window(self.ctx, x, y, x + dx - 1, y + dy - 1);
        self.writeColor(color, @as(usize, dx) * @as(usize, dy));
        self.interface.cs_set(true);
    }

    pub fn screenFill(self: *const SpiLcd, color: u16) void {
        self.rectFill(0, 0, self.width, self.height, color);
    }

    pub fn drawChar(self: *const SpiLcd, x: u16, y: u16, c: u8, f: *const font.FontInfo, text_color: u16, bk_color: u16) void {
        if (c < f.start_character or c > f.start_character + f.character_count or x >= self.width or y >= self.height)
            return;
        const char_bytes = f.getCharTotalBytes();
        var idx = @as(usize, c - f.start_character) * char_bytes;
        self.interface.set_window(self.ctx, x, y, x + f.character_width + f.character_spacing - 1, y + f.character_height - 1);
        for (0..f.character_height) |_| {
            var cnt: usize = 0;
            var ch = f.character_bitmaps[idx];
            idx += 1;
            for (0..f.character_width) |_| {
                if ((ch & 0x80) != 0) {
                    self.writeColor(text_color, 1);
                } else {
                    self.writeColor(bk_color, 1);
                }
                if (cnt == 7) {
                    cnt = 0;
                    ch = f.character_bitmaps[idx];
                    idx += 1;
                } else {
                    ch <<= 1;
                    cnt += 1;
                }
            }
            self.writeColor(bk_color, f.character_spacing);
        }
        self.interface.cs_set(true);
    }

    pub fn writeColor(self: *const SpiLcd, color: u16, count: usize) void {
        const data: [2]u8 = @bitCast(color);
        self.interface.dc_set(true);
        for (0..count) |_| {
            self.interface.writer(data[0..]);
        }
    }
};

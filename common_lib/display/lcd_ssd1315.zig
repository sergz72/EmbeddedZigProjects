const std = @import("std");
const lcd_bw = @import("lcd_bw");

const SSD1315_SETCONTRAST = 0x81;
const SSD1315_DISPLAYALLON_RESUME = 0xA4;
const SSD1315_DISPLAYALLON = 0xA5;
const SSD1315_NORMALDISPLAY = 0xA6;
const SSD1315_INVERTDISPLAY = 0xA7;
const SSD1315_DISPLAYOFF = 0xAE;
const SSD1315_DISPLAYON = 0xAF;

const SSD1315_SETDISPLAYOFFSET = 0xD3;
const SSD1315_SETCOMPINS = 0xDA;

const SSD1315_SETVCOMDETECT = 0xDB;

const SSD1315_SETDISPLAYCLOCKDIV = 0xD5;
const SSD1315_SETPRECHARGE = 0xD9;

const SSD1315_SETMULTIPLEX = 0xA8;

const SSD1315_SETLOWCOLUMN = 0x00;
const SSD1315_SETHIGHCOLUMN = 0x10;

const SSD1315_SETSTARTLINE = 0x40;

const SSD1315_MEMORYMODE = 0x20;
const SSD1315_COLUMNADDR = 0x21;
const SSD1315_PAGEADDR   = 0x22;

const SSD1315_CHARGEPUMP = 0x8D;

// Scrolling #defines
const SSD1315_ACTIVATE_SCROLL = 0x2F;
const SSD1315_DEACTIVATE_SCROLL = 0x2E;
const SSD1315_SET_VERTICAL_SCROLL_AREA = 0xA3;
const SSD1315_RIGHT_HORIZONTAL_SCROLL = 0x26;
const SSD1315_LEFT_HORIZONTAL_SCROLL = 0x27;
const SSD1315_VERTICAL_AND_RIGHT_HORIZONTAL_SCROLL = 0x29;
const SSD1315_VERTICAL_AND_LEFT_HORIZONTAL_SCROLL = 0x2A;

pub const SSD1315_I2C_ADDRESS = 0x3C;

const SSD1315_SWITCHCAPVCC = 0x02;

const SSD1315_MAX_CONTRAST = 0x8F;

pub const SSD1315_COMSCANINC = 0xC0;
pub const SSD1315_COMSCANDEC = 0xC8;

pub const SSD1315_SEGREMAPINC = 0xA0;
pub const SSD1315_SEGREMAPDEC = 0xA1;

pub const LcdType = enum(usize) {
    SH1106 = 0,
    SSD1306 = 1,
    SSD1315 = 2,
};

pub const LcdInit = struct {
    lcd_type: LcdType,
    height: u8,
    width: u8,
    external_vcc: bool,
    init_off: bool,
    orientation: lcd_bw.Orientation,
    segremap_command: u8,
    comscan_command: u8,
    write: *const fn(command: u8, data: []const u8) bool,
    delayms: *const fn (usize) void,
};

pub const LcdError = error{
    OutOfMemory,
    WriteError
};

pub const LcdSSD1315 = struct {
    init_data: *const LcdInit,
    canvas: lcd_bw.LcdBw = undefined,

    fn command(self: *const LcdSSD1315, cmd: u8) LcdError!void {
        if (!self.init_data.write(0, &[_]u8{cmd})) {
            return LcdError.WriteError;
        }
    }

    fn writeRam(self: *const LcdSSD1315, length: usize, idx: usize) LcdError!void {
        if (!self.init_data.write(0x40, self.canvas.buffer[idx..][0..length])) {
            return LcdError.WriteError;
        }
    }

    pub fn init(self: *LcdSSD1315, allocator: std.mem.Allocator) LcdError!void {
        self.canvas = lcd_bw.LcdBw {
            .width = self.init_data.width,
            .height = self.init_data.height,
            .orientation = self.init_data.orientation,
            .getPixelIndexAndBit = getPixelIndexAndBit
        };
        try self.canvas.init(allocator);

        if (self.init_data.lcd_type == .SH1106) {
            self.init_data.delayms(50);
        }

        // Init sequence
        try self.command(SSD1315_DISPLAYOFF);                    // 0xAE
        try self.command(SSD1315_SETDISPLAYCLOCKDIV);            // 0xD5
        try self.command(0x80);                                  // the suggested ratio 0x80

        try self.command(SSD1315_SETMULTIPLEX);                  // 0xA8
        try self.command(self.init_data.height - 1);

        try self.command(SSD1315_SETDISPLAYOFFSET);              // 0xD3
        try self.command(0x0);                                   // no offset
        try self.command(SSD1315_SETSTARTLINE | 0x0);            // line #0
        try self.command(SSD1315_CHARGEPUMP);                    // 0x8D
        if (self.init_data.external_vcc) {
            try self.command(0x10);
        } else {
            try self.command(0x14);
        }
        try self.command(SSD1315_MEMORYMODE);                    // 0x20
        try self.command(0x00);                                  // 0x0 act like ks0108
        try self.command(self.init_data.segremap_command);
        try self.command(self.init_data.comscan_command);

        if (self.init_data.height == 32 and self.init_data.width == 128) {
            try self.command(SSD1315_SETCOMPINS);                    // 0xDA
            try self.command(0x02);
            try self.setContrast(SSD1315_MAX_CONTRAST);
        } else if (self.init_data.height == 64 and self.init_data.width == 128) {
            try self.command(SSD1315_SETCOMPINS);                    // 0xDA
            try self.command(0x12);
            try self.command(SSD1315_SETCONTRAST);                   // 0x81
            if (self.init_data.external_vcc) {
                try self.command(0x9F);
            } else {
                try self.command(0xCF);
            }
        } else if (self.init_data.height == 16 and self.init_data.width == 96) {
            try self.command(SSD1315_SETCOMPINS);                    // 0xDA
            try self.command(0x2);   //ada x12
            try self.command(SSD1315_SETCONTRAST);                   // 0x81
            if (self.init_data.external_vcc) {
                try self.command(0x10);
            } else {
                try self.command(0xAF);
            }
        }

        try self.command(SSD1315_SETPRECHARGE);                  // 0xd9
        if (self.init_data.external_vcc) {
            try self.command(0x22);
        } else {
            try self.command(0xF1);
        }
        try self.command(SSD1315_SETVCOMDETECT);                 // 0xDB
        try self.command(0x40);
        try self.command(SSD1315_DISPLAYALLON_RESUME);           // 0xA4
        try self.command(SSD1315_NORMALDISPLAY);                 // 0xA6

        try self.command(SSD1315_DEACTIVATE_SCROLL);

        if (!self.init_data.init_off) {
            try self.command(SSD1315_DISPLAYON);
        }
    }

    pub fn lcdOn(self: *const LcdSSD1315) LcdError!void {
        try self.command(SSD1315_DISPLAYON);
    }
    
    pub fn lcdOff(self: *const LcdSSD1315) LcdError!void {
        try self.command(SSD1315_DISPLAYOFF);
    }

    pub fn setContrast(self: *const LcdSSD1315, contrast: u8) LcdError!void {
        try self.command(SSD1315_SETCONTRAST);
        try self.command(contrast);
    }

    pub fn invertDisplay(self: *const LcdSSD1315, invert: bool) LcdError!void {
        if (invert) {
            try self.command(SSD1315_INVERTDISPLAY);
        } else {
            try self.command(SSD1315_NORMALDISPLAY);
        }
    }

    pub fn update(self: *const LcdSSD1315) LcdError!void {
        if (self.init_data.lcd_type != .SH1106) {
            try self.command(SSD1315_COLUMNADDR);
            try self.command(0);   // Column start address (0 = reset)
            try self.command(self.init_data.width - 1); // Column end address (127 = reset)

            try self.command(SSD1315_PAGEADDR);
            try self.command(0); // Page start address (0 = reset)
            if (self.init_data.height == 64) {
                try self.command(7); // Page end address
            } else if (self.init_data.height == 32) {
                try self.command(3); // Page end address
            } else if (self.init_data.height == 16) {
                try self.command(1); // Page end address
            }
        }

        var idx: usize = 0;
        if (self.init_data.lcd_type == .SH1106) {
            for (0..self.init_data.height/8) |i| {
                try self.command(0xB0 + @as(u8, @truncate(i)));
                try self.command(2);
                try self.command(0x10);
                try self.writeRam(self.init_data.width, idx);
                idx += self.init_data.width;
            }
        } else {
            for (0..self.canvas.buffer.len/16) |_| {
                // send a bunch of data in one xmission
                try self.writeRam(16, idx);
                idx += 16;
            }
        }
    }
};

fn getPixelIndexAndBit(canvas: *const lcd_bw.LcdBw, x: u16, y: u16) struct { usize, u3 } {
    switch (canvas.orientation) {
        .portrait => {
            const idx = ((canvas.height - 1 - x) >> 3) * canvas.width + y;
            const bit: u3 = @truncate(7 - (x & 7));
            return .{ idx, bit };
        },
        .landscape => {
            const idx = (y >> 3) * canvas.width + x;
            const bit: u3 = @truncate(y & 7);
            return .{ idx, bit };
        },
        .reverse_portrait => {
            const idx = (x >> 3) * canvas.width + (canvas.width - 1 - y);
            const bit: u3 = @truncate(x & 7);
            return .{ idx, bit };
        },
        .reverse_landscape => {
            const idx = ((canvas.height - 1 - y) >> 3) * canvas.width + (canvas.width - 1 - x);
            const bit: u3 = @truncate(7 - (y & 7));
            return .{ idx, bit };
        },
    }
} 

const std = @import("std");

pub const DisplayCharacter = struct {
    x: u16,
    y: u16,
    inverted: bool = false,
    c: u8 = ' '
};

pub const DisplayRectangle = struct {
    x: u16,
    y: u16,
    width: u16,
    height: u16,
    color: bool = true,
};

pub const Display = struct {
    characters: []DisplayCharacter = undefined,
    rectangles: []DisplayRectangle = undefined,
    width: usize,
    //x,y,char,inverted
    draw_char: *const fn (u16, u16, u8, bool) void,
    //x,y,width,height,color
    rect_fill: *const fn (u16, u16, u16, u16, bool) void,

    pub fn init(self: *Display, allocator: std.mem.Allocator,
        rows: usize, symbol_width: u16, symbol_height: u16, rectangle_count: usize) !void {
        self.characters = try allocator.alloc(DisplayCharacter, rows * self.width);
        self.rectangles = try allocator.alloc(DisplayRectangle, rectangle_count);
        var y: u16 = 0;
        var idx: usize = 0;
        for (0..rows) |_| {
            var x: u16 = 0;
            for (0..self.width) |_| {
                self.characters[idx] = DisplayCharacter{
                    .x = x,
                    .y = y
                };
                x += symbol_width;
                idx += 1;
            }
            y += symbol_height;
        }
        for (0..rectangle_count) |ridx| {
            self.rectangles[ridx].color = true;
        }
    }

    pub fn initRectangle(self: *Display, idx: usize, x: u16, y: u16, width: u16, height: u16) void {
        var r = &self.rectangles[idx];
        r.x = x;
        r.y = y;
        r.width = width;
        r.height = height;
    }

    pub fn setRectangleColor(self: *Display, idx: usize, color: bool) void {
        var r = &self.rectangles[idx];
        if (r.color == color)
            return;
        r.color = color;
        self.rect_fill(r.x, r.y, r.width, r.height, color);
    }

    pub fn setChar(self: *Display, column: usize, row: usize, c: u8, inverted: bool) void {
        var ch = &self.characters[self.width * row + column];
        if (ch.c == c and ch.inverted == inverted)
            return;
        ch.c = c;
        ch.inverted = inverted;
        self.draw_char(ch.x, ch.y, c, inverted);
    }
};

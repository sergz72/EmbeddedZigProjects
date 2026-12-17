const std = @import("std");
const posix = std.posix;

const Command = enum(u8) {
    convert = 3,
    brightness = 4,
    init = 5,
};

const SerialCommand = struct {
    buffer: [10240]u8 = undefined,
    idx: usize = 0,

    fn init(self: *SerialCommand) void {
        self.buffer[0] = 0xFF;
        self.idx = 1;
    }

    fn addCharWithReplace(self: *SerialCommand, c: u8) void {
        switch (c) {
            0xFF => {
                self.buffer[self.idx] = 0xFE;
                self.idx += 1;
                self.buffer[self.idx] = 0xFF;
                self.idx += 1;
            },
            0xFE => {
                self.buffer[self.idx] = 0xFE;
                self.idx += 1;
                self.buffer[self.idx] = 0xFE;
                self.idx += 1;
            },
            else  => {
                self.buffer[self.idx] = c;
                self.idx += 1;
            }
        }
    }
};

var wbuffer: [10240]u8 = undefined;
var rbuffer: [16]u8 = undefined;

fn openSerialPort(io: std.Io, dir: std.Io.Dir, port_name: []const u8) !std.Io.File {
    const file = try dir.openFile(io, port_name, .{
        .mode = .read_write,
    });

    // Fetch current terminal attributes
    var termios = try posix.tcgetattr(file.handle);

    // Configure baud rate (e.g., 115200)
    termios.ispeed = .B500000;
    termios.ospeed = .B500000;

    // 8N1 configuration (8 data bits, no parity, 1 stop bit)
    termios.cflag.CSIZE = .CS8;
    termios.cflag.PARENB = false;
    termios.cflag.CSTOPB = false;
    termios.cflag.CRTSCTS = false; // Disable hardware flow control
    termios.cflag.CLOCAL = true;   // Ignore modem status lines
    termios.cflag.CREAD = true;    // Enable receiver

    // Raw mode (disable canonical line buffering, echo, and signal chars)
    termios.lflag.ICANON = false;
    termios.lflag.ECHO = false;
    termios.lflag.ECHOE = false;
    termios.lflag.ISIG = false;

    // Disable software flow control and input/output post-processing
    termios.iflag.IXON = false;
    termios.iflag.IXOFF = false;
    termios.iflag.IXANY = false;
    termios.oflag.OPOST = false;

    // Blocking read: wait for at least 1 byte, timeout is 500 ms
    termios.cc[@intFromEnum(posix.V.MIN)] = 0;
    termios.cc[@intFromEnum(posix.V.TIME)] = 10;

    // Apply settings immediately
    try posix.tcsetattr(file.handle, .NOW, termios);

    return file;
}

fn sendCommand(reader: *std.Io.File.Reader, writer: *std.Io.File.Writer, cmd: Command, brightness: u8) ![]const u8 {
    var c: SerialCommand = undefined;
    c.init();
    const b1 = @backingInt(cmd);
    const b2 = brightness;
    const b3 = ~b1;
    const b4 = ~b2;
    c.addCharWithReplace(b1);
    c.addCharWithReplace(b2);
    c.addCharWithReplace(b3);
    c.addCharWithReplace(b4);
    const command = c.buffer[0..c.idx];
    std.debug.print("Sending command: {x}\n", .{command});
    try writer.interface.writeAll(command);
    try writer.interface.flush();
    const length = try reader.interface.readSliceShort(&rbuffer);
    std.debug.print("Response length: {d}\n", .{length});
    return rbuffer[0..length];
}

fn sendData(reader: *std.Io.File.Reader, writer: *std.Io.File.Writer, data: []const u8) ![]const u8 {
    const Crc32Mpeg2 = std.hash.crc.@"CRC-32/MPEG-2";
    const checksum = Crc32Mpeg2.hash(data);
    var crc_buffer: [4]u8 = undefined;
    std.mem.writeInt(u32, &crc_buffer, checksum, .little);
    var c = SerialCommand{};
    for (data) |b| {
        c.addCharWithReplace(b);
    }
    for (crc_buffer) |b| {
        c.addCharWithReplace(b);
    }
    try writer.interface.writeAll(c.buffer[0..c.idx]);
    try writer.interface.flush();
    const length = try reader.interface.readSliceShort(&rbuffer);
    std.debug.print("Response length: {d}\n", .{length});
    return rbuffer[0..length];
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();

    const args = try init.minimal.args.toSlice(allocator);

    if (args.len != 3 and args.len != 4) {
        std.debug.print("Usage: image_sender device_name command,brightness [file_name]\n", .{});
        return;
    }

    const device_name = args[1];
    const command = args[2];

    var it = std.mem.splitScalar(u8, command, ',');
    const cmd = if (it.next()) |c| 
        c
    else {
        std.debug.print("Command expected", .{});
        return;
    };
    const brightness = if (it.next()) |b| 
        std.fmt.parseInt(u8, b, 10) catch {
            std.debug.print("Invalid brightness: {s}\n", .{b});
            return;
        }
    else {
        std.debug.print("Missing brightness", .{});
        return;
    };
    if (brightness > 100) {
        std.debug.print("Brightness must be between 0 and 100\n", .{});
        return;
    }
    
    if (std.meta.stringToEnum(Command, cmd)) |c| {

        const io = init.io;
        const dir = std.Io.Dir.cwd();

        var data: ?[]const u8 = null;
        if (c == .convert) {
            if (args.len != 4) {
                std.debug.print("File name expected for convert command\n", .{});
                return;
            }
            data = try dir.readFileAlloc(io, args[3], allocator, .unlimited);
            if (data.?.len & 4095 != 0) {
                allocator.free(data.?);
                std.debug.print("File size must be a multiple of 4096\n", .{});
                return;
            }
        }
        defer if (data) |d| allocator.free(d);

        const file = try openSerialPort(io, dir, device_name);
        defer file.close(io);
        var reader = file.reader(io, &.{});
        var writer = file.writer(io, &wbuffer);

        const response = try sendCommand(&reader, &writer, c, brightness);
        std.debug.print("{s}\n", .{response});

        if (c == .convert and response.len == 1 and response[0] == 'k') {
            const response2 = try sendData(&reader, &writer, data.?);
            std.debug.print("{s}\n", .{response2});
        }
    } else {
        std.debug.print("Invalid command: {s}\n", .{cmd});
    }
}

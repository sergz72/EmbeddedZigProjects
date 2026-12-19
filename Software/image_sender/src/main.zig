const std = @import("std");
const posix = std.posix;

const ConfigError = error {
    InvalidBaudRate,
    InvalidReadTimeout,
    InvalidCrcType,
};

const CrcType = enum(u32) {
    mpeg2,
    jamcrc,
};

const Config = struct {
    baud_rate: u32,
    read_timeout: u8,
    crc_type: []u8,

    fn validate(self: *const Config) ConfigError!CrcType {
        if (self.baud_rate == 0) {
            return ConfigError.InvalidBaudRate;
        }
        if (self.read_timeout == 0) {
            return ConfigError.InvalidReadTimeout;
        }
        if (std.mem.eql(u8, self.crc_type, "MPEG-2")) {
            return CrcType.mpeg2;
        }
        if (std.mem.eql(u8, self.crc_type, "JAMCRC")) {
            return CrcType.jamcrc;
        }
        return ConfigError.InvalidCrcType;
    }
};

fn readConfig(dir: std.Io.Dir, io: std.Io, allocator: std.mem.Allocator, path: []const u8) !std.json.Parsed(Config) {
    const data = try dir.readFileAlloc(io, path, allocator, .unlimited);
    defer allocator.free(data);
    return std.json.parseFromSlice(Config, allocator, data, .{.allocate = .alloc_always});
}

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

const Termios2 = extern struct {
    iflag: std.os.linux.tc_iflag_t,
    oflag: std.os.linux.tc_oflag_t,
    cflag: std.os.linux.tc_cflag_t,
    lflag: std.os.linux.tc_lflag_t,
    line: std.os.linux.cc_t,
    cc: [std.os.linux.NCCS]std.os.linux.cc_t,
    ispeed: u32,
    ospeed: u32,
};

fn openSerialPort(io: std.Io, dir: std.Io.Dir, port_name: []const u8, config: *const Config) !std.Io.File {
    const file = try dir.openFile(io, port_name, .{
        .mode = .read_write,
    });

    var termios: Termios2 = undefined;
    if (std.os.linux.ioctl(file.handle, std.os.linux.T.CGETS2, @intFromPtr(&termios)) != 0) {
        return error.IoctlFailed;
    }

    // Clear existing baud rate bits and set BOTHER (0o010000)
    var cflag: u32 = @bitCast(termios.cflag);
    const CBAUD: u32 = 0o010017;
    const BOTHER: u32 = 0o010000;
    const IBSHIFT: u32 = 16;
    cflag &= ~(CBAUD | (CBAUD << IBSHIFT));
    cflag |= BOTHER | (BOTHER << IBSHIFT);
    termios.cflag = @bitCast(cflag);

    // Set exact numeric baud rate
    termios.ispeed = config.baud_rate;
    termios.ospeed = config.baud_rate;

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
    termios.cc[@intFromEnum(posix.V.TIME)] = config.read_timeout;

    if (std.os.linux.ioctl(file.handle, std.os.linux.T.CSETS2, @intFromPtr(&termios)) != 0) {
        return error.IoctlFailed;
    }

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

fn sendData(reader: *std.Io.File.Reader, writer: *std.Io.File.Writer, data: []const u8, crc_type: CrcType) ![]const u8 {
    const checksum = switch (crc_type) {
        CrcType.mpeg2 => std.hash.crc.@"CRC-32/MPEG-2".hash(data),
        CrcType.jamcrc => std.hash.crc.@"CRC-32/JAMCRC".hash(data),
    };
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

    if (args.len != 4 and args.len != 5) {
        std.debug.print("Usage: image_sender config_file device_name command,brightness [file_name]\n", .{});
        return;
    }

    const io = init.io;
    const dir = std.Io.Dir.cwd();

    const pconfig = try readConfig(dir, io, allocator, args[1]);
    const config = pconfig.value;
    const crc_type = try config.validate();

    const device_name = args[2];
    const command = args[3];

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

        var data: ?[]const u8 = null;
        if (c == .convert) {
            if (args.len != 5) {
                std.debug.print("File name expected for convert command\n", .{});
                return;
            }
            data = try dir.readFileAlloc(io, args[4], allocator, .unlimited);
            if (data.?.len & 4095 != 0) {
                allocator.free(data.?);
                std.debug.print("File size must be a multiple of 4096\n", .{});
                return;
            }
        }
        defer if (data) |d| allocator.free(d);

        const file = try openSerialPort(io, dir, device_name, &config);
        defer file.close(io);
        var reader = file.reader(io, &.{});
        var writer = file.writer(io, &wbuffer);

        const response = try sendCommand(&reader, &writer, c, brightness);
        std.debug.print("{s}\n", .{response});

        if (c == .convert and response.len == 1 and response[0] == 'k') {
            const response2 = try sendData(&reader, &writer, data.?, crc_type);
            std.debug.print("{s}\n", .{response2});
        }
    } else {
        std.debug.print("Invalid command: {s}\n", .{cmd});
    }
}

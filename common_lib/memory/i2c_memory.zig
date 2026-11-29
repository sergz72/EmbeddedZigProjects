const std = @import("std");

pub const AddressSize = enum(usize) {
    _1byte = 1,
    _2bytes = 2,
};

pub const I2cMemoryInit = struct {
    address_size: AddressSize,
    write: *const fn(address: []const u8, write_data: []const u8) bool,
    read: *const fn(address: []const u8, read_data: []u8) bool
};

const Address = struct {
    size: AddressSize,
    address: [2]u8 = undefined,
    bytes: []u8 = undefined,

    pub fn set(self: *Address, address: u16) void {
        switch (self.size) {
            ._1byte => {
                self.address[0] = @truncate(address);
                self.bytes = self.address[0..1];
            },
            ._2bytes => {
                self.address[0] = @truncate(address >> 8);
                self.address[1] = @truncate(address);
                self.bytes = self.address[0..2];
            },
        }
    }
};

pub const I2cMemory = struct {
    writef: *const fn(address: []const u8, write_data: []const u8) bool,
    readf: *const fn(address: []const u8, read_data: []u8) bool,
    address: Address,

    pub fn init(self: *I2cMemory, chip_init: *const I2cMemoryInit) void {
        self.writef = chip_init.write;
        self.readf = chip_init.read;
        self.address.size = chip_init.address_size;
    }

    pub fn write(self: *I2cMemory, address: u16, data: []const u8) bool {
        self.address.set(address);
        return self.writef(self.address.bytes, data);
    }

    pub fn read(self: *I2cMemory, address: u16, data: []u8) bool {
        self.address.set(address);
        return self.readf(self.address.bytes, data);
    }
};

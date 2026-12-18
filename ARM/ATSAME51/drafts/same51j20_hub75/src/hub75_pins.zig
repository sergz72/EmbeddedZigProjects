pub const Pins = bitpack struct(u16) {
    a: bool = false,
    c: bool = false,
    clk: bool = false,
    b1: bool = false,
    g1: bool = false,
    r1: bool = false,
    b0: bool = false,
    g0: bool = false,
    r0: bool = false,
    reserved: u1 = 0,
    oe: bool = true,
    reserved2: u1 = 0,
    latch: bool = false,
    d: bool = false,
    b: bool = false,
    e: bool = false,

    pub fn setRowNumber(self: *Pins, row: u5) void {
        self.a = (row & 0b00001) != 0;
        self.b = (row & 0b00010) != 0;
        self.c = (row & 0b00100) != 0;
        self.d = (row & 0b01000) != 0;
        self.e = (row & 0b10000) != 0;
    }
};

pub const Cpu = struct {
    current_frequency: usize,

    pub fn setAll(self: *Cpu, frequency: usize) void {
        self.current_frequency = frequency;
    }
};

pub var cpu = Cpu{
    .current_frequency = 20000000,
};

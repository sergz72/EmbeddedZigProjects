pub const OS_CONTEXT_SIZE = 36;
pub const OS_CONTEXT_PC_OFFSET = 32;

pub const Cpu = struct {
    current_frequency: usize
};

pub var cpu = Cpu{.current_frequency = 8000000};

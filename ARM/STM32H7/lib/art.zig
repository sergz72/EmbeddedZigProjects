const ART_BASE = 0x40024400;

pub const ArtCtr = bitpack struct(u32) {
    en: bool = false,
    reserved0: u7 = 0,
    pcacheaddr: u12 = 0,
    reserved1: u12 = 0,
};

pub const Art = extern struct {
    ctr: ArtCtr,
};

pub const art: *volatile Art = @ptrFromInt(ART_BASE);

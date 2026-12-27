const USBFS_PWRCLK_BASE = 0x50000E00;

pub const UsbfsPwrclkPwrclkctl = bitpack struct(u32) {
    suclk: bool = false,
    shclk: bool = false,
    reserved0: u30 = 0,
};

pub const usbfspwrclk: *volatile UsbfsPwrclkPwrclkctl = @ptrFromInt(USBFS_PWRCLK_BASE);

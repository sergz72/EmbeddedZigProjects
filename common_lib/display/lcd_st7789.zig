const spi_lcd = @import("spi_lcd");
const system_timer = @import("system_timer");

// MADCTL Parameters
pub const ST7789_MADCTL_MH  = 0x04;  // Bit 2 - Refresh Left to Right
pub const ST7789_MADCTL_RGB = 0x00;  // Bit 3 - RGB Order
pub const ST7789_MADCTL_BGR = 0x08;  // Bit 3 - BGR Order
pub const ST7789_MADCTL_ML  = 0x10;  // Bit 4 - Scan Address Increase
pub const ST7789_MADCTL_MV  = 0x20;  // Bit 5 - X-Y Exchange
pub const ST7789_MADCTL_MX  = 0x40;  // Bit 6 - X-Mirror
pub const ST7789_MADCTL_MY  = 0x80;  // Bit 7 - Y-Mirror

const ST7789_NOP       = 0x00;
const ST7789_SWRESET   = 0x01; // software reset
const ST7789_RDDID     = 0x04; // read display id
const ST7789_RDDST     = 0x09; // read display status
const ST7789_RDDPM     = 0x0A; // read display power mode
const ST7789_RDDMADCTL = 0x0B; // read display MADCTL
const ST7789_RDDCOLMOD = 0x0C; // read display pixel format
const ST7789_RDDIM     = 0x0D; // read display image mode
const ST7789_RDDSM     = 0x0E; // read display signal mode
const ST7789_RDDSDR    = 0x0F; // read display self-diagnostic result

const ST7789_SLPIN   = 0x10; // sleep in
const ST7789_SLPOUT  = 0x11; // sleep out
const ST7789_PTLON   = 0x12; // partial display mode on
const ST7789_NORON   = 0x13; // normal display mode on

const ST7789_INVOFF  = 0x20; // display inversion off
const ST7789_INVON   = 0x21; // display inversion on
const ST7789_GAMSET  = 0x26; // gamma set
const ST7789_DISPOFF = 0x28; // display off
const ST7789_DISPON  = 0x29; // display on
pub const ST7789_CASET   = 0x2A; // column address set
pub const ST7789_RASET   = 0x2B; // row address set
pub const ST7789_RAMWR   = 0x2C; // memory write
const ST7789_RAMRD   = 0x2E; // memory read

const ST7789_PTLAR   = 0x30; // partial area
const ST7789_VSCRDEF = 0x33; // vertical scrolling definition
const ST7789_TEOFF   = 0x34; // tearing effect line off
const ST7789_TEON    = 0x35; // tearing effect line on
const ST7789_MADCTL  = 0x36; // memory data access control
const ST7789_VSCSAD  = 0x37; // vertical scroll start address in RAM
const ST7789_IDMOFF  = 0x38; // idle mode off
const ST7789_IDMON   = 0x39; // idle mode on
const ST7789_COLMOD  = 0x3A; // interface pixel format
const ST7789_WRMEMC  = 0x3C; // write memory continue
const ST7789_RDMEMC  = 0x3E; // read memory continue

const ST7789_STE     = 0x44; // set tear scanline
const ST7789_GSCAN   = 0x45; // get scanline

const ST7789_WRDISBV  = 0x51; // write display brightness
const ST7789_RDDISBV  = 0x52; // read display brightness
const ST7789_WRCTRLD  = 0x53; // write CTRL display
const ST7789_RDCTRLD  = 0x54; // read CTRL display
const ST7789_WRCACE   = 0x55; // write content adaptive brightness control and color enhancement
const ST7789_RDCABC   = 0x56; // read content adaptive brightness control
const ST7789_WRCABCMB = 0x5E; // write CABC minimum brightness
const ST7789_RDCABCMB = 0x5F; // read CABC minimum brightness

const ST7789_RDABCSDR = 0x68; // Read Automatic Brightness Control Self-Diagnostic Result

const ST7789_RAMCTRL = 0xB0; // ram control
const ST7789_RGBCTRL = 0xB1; // RGB interface control
const ST7789_PORCTRL = 0xB2; // porch setting
const ST7789_FRCTLT1 = 0xB3; // frame rate control 1
const ST7789_PARCTRL = 0xB5; // partial control
const ST7789_GCTRL   = 0xB7; // gate control
const ST7789_GTADJ   = 0xB8; // gate on timing adjustment
const ST7789_DGMEN   = 0xBA; // digital gamma enable
const ST7789_VCOMS   = 0xBB; // VCOM setting
const ST7789_POWSAVE = 0xBC; // power saving mode
const ST7789_DLPOFFSAVE = 0xBD; // display off power save

const ST7789_LCMCTRL  = 0xC0; // lcm control
const ST7789_IDSET    = 0xC1; // id code setting
const ST7789_VDVVRHEN = 0xC2; // VDV and VRH command enable
const ST7789_VRHS     = 0xC3; // VRH set
const ST7789_VDVS     = 0xC4; // VDV set
const ST7789_VCMOFSET = 0xC5; // VCM offset set
const ST7789_FRCTLT2  = 0xC6; // frame rate control in normal mode
const ST7789_CABCCTRL = 0xC7; // CABC control
const ST7789_REGSEL1  = 0xC8; // register value selection 1
const ST7789_REGSEL2  = 0xCA; // register value selection 2
const ST7789_PWMFRSEL = 0xCC; // PWM frequency selection

const ST7789_PWCTRL1  = 0xD0; // power control 1
const ST7789_VAPVANEN = 0xD2; // enable VAP/VAN signal output
const ST7789_CMD2EN   = 0xDF; // command 2 enable


const ST7789_RDID1   = 0xDA; // read id1
const ST7789_RDID2   = 0xDB; // read id2
const ST7789_RDID3   = 0xDC; // read id3
const ST7789_RDID4   = 0xDD; // read id4

const ST7789_PVGAMCTRL = 0xE0; // Positive Voltage Gamma Control
const ST7789_NVGAMCTRL = 0xE1; // Negative Voltage Gamma Control
const ST7789_DGMLUTR   = 0xE2; // Digital Gamma Look-up Table for Red
const ST7789_DGMLUTB   = 0xE3; // Digital Gamma Look-up Table for Blue
const ST7789_GATECTRL  = 0xE4; // Gate Control
const ST7789_SPI2EN    = 0xE7; // SPI2 enable
const ST7789_PWCTRL2   = 0xE8; // power control 2
const ST7789_EQCTRL    = 0xE9; // Equalize time control

const ST7789_PROMEN  = 0xFA; // Program Mode Enable
const ST7789_NVMSET  = 0xFC; // NVM setting
const ST7789_PROMACT = 0xFE; // Program Action

const ST7789_COLMOD_16_BPP = 0x55 ; // 01010101 - 65K of RGB interface, 16-bit/pixel

pub const ST7789_XOFFSET = 40;
pub const ST7789_YOFFSET = 53;

pub const LcdST7789 = struct {
    spi_lcd: spi_lcd.SpiLcd,
    reset_set: *const fn (bool) void,
    delayms: *const fn (usize) void,

    pub fn reset(self: *const LcdST7789) void {
        self.reset_set(true);
        system_timer.delayus(20);
        self.reset_set(false);
        system_timer.delayus(20);
        self.reset_set(true);
        self.delayms(120);
    }

    pub fn init(self: *const LcdST7789, madctl: u8) void {
        var data: [1]u8 = .{ST7789_COLMOD_16_BPP};
        self.reset();
        //Sleep exit
        self.spi_lcd.interface.cs_set(false);
        self.spi_lcd.sendCommand(ST7789_SLPOUT);
        self.spi_lcd.interface.cs_set(true);
        self.delayms(5);
        // Set Interface Pixel Format - 16-bit/pixel
        self.spi_lcd.interface.cs_set(false);
        self.spi_lcd.sendCommand(ST7789_INVON);

        self.spi_lcd.sendCommand(ST7789_COLMOD);
        self.spi_lcd.sendData(&data);

        self.spi_lcd.sendCommand(ST7789_MADCTL);
        data[0] = madctl;
        self.spi_lcd.sendData(&data);

        self.spi_lcd.sendCommand(ST7789_DISPON);
        self.spi_lcd.screenFill(spi_lcd.BLACK_COLOR);
    }

    pub fn setWindow(ctx: *anyopaque, x1: u16, y1: u16, x2: u16, y2: u16) void {
        var data: [4]u8 = undefined;

        const self: *LcdST7789 = @ptrCast(@alignCast(ctx));

        self.spi_lcd.interface.cs_set(false);

        const xx1 = x1 + ST7789_XOFFSET;
        const xx2 = x2 + ST7789_XOFFSET;
        const yy1 = y1 + ST7789_YOFFSET;
        const yy2 = y2 + ST7789_YOFFSET;

        data[0] = @truncate(xx1 >> 8);
        data[1] = @truncate(xx1);
        data[2] = @truncate(xx2 >> 8);
        data[3] = @truncate(xx2);
        self.spi_lcd.sendCommand(ST7789_CASET);
        self.spi_lcd.sendData(&data);

        data[0] = @truncate(yy1 >> 8);
        data[1] = @truncate(yy1);
        data[2] = @truncate(yy2 >> 8);
        data[3] = @truncate(yy2);

        self.spi_lcd.sendCommand(ST7789_RASET);
        self.spi_lcd.sendData(&data);

        self.spi_lcd.sendCommand(ST7789_RAMWR);
    }
};

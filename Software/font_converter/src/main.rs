use std::env::args;
use std::io::{Error, ErrorKind};
use freetype as ft;
use std::cmp::max;

const MIN_CHAR: usize = 32;
const MAX_CHAR: usize = 127;

fn print_empty(w: i32, row_bytes: i32) {
    for _ in 0..w {
        print!("    ");
        for _ in 0..row_bytes {
            print!("0x00, ");
        }
        println!("//");
    }
}

fn main() -> Result<(), Error> {
    let arguments: Vec<String> = args().skip(1).collect();
    if arguments.len() != 3 {
        println!("Usage: font_viewer font_file_name.ttf font_name size");
        return Ok(());
    }
    let font_name = &arguments[1];
    let  char_size = arguments[2].parse::<f64>()
        .map_err(|e|Error::new(ErrorKind::InvalidInput, e))?;
    let library = ft::Library::init().unwrap();
    let face = library.new_face(&arguments[0], 0)
        .map_err(|e|Error::new(ErrorKind::Other, e))?;
    face.set_char_size(0, (char_size * 64.0) as isize,96, 96)
        .map_err(|e|Error::new(ErrorKind::Other, e))?;
    println!("const font = @import(\"font\");\n");
    println!("const {}CharBitmaps= [_]u8{{", font_name);
    let mut x_min = i32::MAX;
    let mut x_max = 0;
    let mut y_min = i32::MAX;
    let mut y_max = 0;
    for c in MIN_CHAR..MAX_CHAR {
        face.load_char(c, ft::face::LoadFlag::RENDER)
            .map_err(|e|Error::new(ErrorKind::Other, e))?;

        let glyph = face.glyph();
        let bitmap = glyph.bitmap();
        let w = bitmap.width();
        let h = bitmap.rows();
        let left = glyph.bitmap_left();
        let top = glyph.bitmap_top();
        let advance = glyph.advance();
        if left < x_min { x_min = left; }
        let right = left + max(w, (advance.x >> 6) as i32);
        if right > x_max { x_max = right; }
        if top > y_max { y_max = top; }
        let bottom = top - h;
        if bottom < y_min { y_min = bottom; }
    }
    let mut max_bit = 0;
    for c in MIN_CHAR..MAX_CHAR {
        face.load_char(c, ft::face::LoadFlag::RENDER)
            .map_err(|e| Error::new(ErrorKind::Other, e))?;

        let glyph = face.glyph();
        let bitmap = glyph.bitmap();
        let pitch = bitmap.pitch();
        let buffer = bitmap.buffer();
        let padding = x_min - glyph.bitmap_left();
        for y in 0..bitmap.rows() {
            let mut bit = padding;
            let offset = y * pitch;
            for x in 0..bitmap.width() {
                let idx = (offset + x) as usize;
                let pixel = buffer[idx];
                bit = bit + 1;
                if pixel != 0 && bit > max_bit {
                    max_bit = bit;
                }
            }
        }
    }
    let width = x_max - x_min + 1;
    let height = y_max - y_min + 1;
    let row_bytes = (max_bit + 7) / 8;
    let spacing = width - max_bit;
    //println!("x_min: {}, x_max: {}", x_min, x_max);
    //println!("y_min: {}, y_max: {}", y_min, y_max);
    //println!("width: {}, height: {}", width, height);
    //println!("row_bytes: {}", row_bytes);
    //println!("//max_bit: {}", max_bit);
    for c in MIN_CHAR..MAX_CHAR {
        let ch = char::from_u32(c as u32).unwrap();
        println!("    // '{}' ({} pixels wide)", ch, max_bit);
        face.load_char(c, ft::face::LoadFlag::RENDER)
            .map_err(|e| Error::new(ErrorKind::Other, e))?;
        let glyph = face.glyph();
        let bitmap = glyph.bitmap();
        let pitch = bitmap.pitch();
        let buffer = bitmap.buffer();
        let top = glyph.bitmap_top();
        let bottom = top - bitmap.rows();
        print_empty(bottom - y_min, row_bytes);
        for y in 0..bitmap.rows() {
            let mut current_byte = 0;
            let offset = y * pitch;
            let mut bit = 0;
            let mut value = 0;
            print!("    ");
            for _ in x_min..glyph.bitmap_left() {
                if bit == 7 {
                    bit = 0;
                    print!("0x00, ");
                    current_byte += 1;
                } else {
                    bit += 1;
                }
            }
            for x in 0..bitmap.width() {
                let idx = (offset + x) as usize;
                let pixel = buffer[idx];
                value <<= 1;
                value |= if pixel == 0 { 0 } else { 1 };
                if bit == 7 {
                    bit = 0;
                    if current_byte < row_bytes {
                        print!("0x{:02X}, ", value);
                    }
                    current_byte += 1;
                    value = 0;
                } else {
                    bit += 1;
                }
            }
            let padding = row_bytes * 8 - glyph.bitmap_left() - bitmap.width();
            for _ in 0..padding {
                value <<= 1;
                if bit == 7 {
                    bit = 0;
                    print!("0x{:02X}, ", value);
                    value = 0;
                } else {
                    bit += 1;
                }
            }
            print!("// ");
            for _ in x_min..glyph.bitmap_left() {print!(" ");}
            for x in 0..bitmap.width() {
                let idx = (offset + x) as usize;
                let pixel = buffer[idx];
                print!("{}", if pixel == 0 { ' ' } else { '#' });
            }
            println!();
        }
        let padding = y_max - bottom - bitmap.rows() + 1;
        print_empty(padding, row_bytes);
    }
    println!("}};\n");
    println!("pub const {}FontInfo: font.FontInfo = .{{", font_name);
    println!("    .character_height = {},", height);
    println!("    .start_character = ' ',");
    println!("    .character_count = 95,");
    println!("    .character_width = {},", max_bit);
    println!("    .character_spacing = {}", spacing);
    println!("    .character_bitmaps = {}CharBitmaps[0..],", font_name);
    println!("}};");
    Ok(())
}

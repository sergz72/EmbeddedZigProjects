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
    //let metrics = face.size_metrics().ok_or(Error::new(ErrorKind::Other, "Failed to get size metrics"))?;
    //println!("", metrics.)
    println!("const font = @import(\"font\");\n");
    println!("const {}CharBitmaps= [_]u8{{", font_name);
    let mut width = 0;
    let mut baseline = 0;
    let mut height = 0;
    for c in MIN_CHAR..MAX_CHAR {
        face.load_char(c, ft::face::LoadFlag::RENDER | ft::face::LoadFlag::TARGET_MONO)
            .map_err(|e|Error::new(ErrorKind::Other, e))?;

        let glyph = face.glyph();
        let bitmap = glyph.bitmap();
        let h = bitmap.rows();
        let top = glyph.bitmap_top();
        let advance = glyph.advance();
        let ax = (advance.x >> 6) as i32;
        let w = glyph.bitmap_left() + bitmap.width();
        width = max(width, ax);
        width = max(width, w);
        baseline = max(baseline, top);
        height = max(height, h);
    }
    let mut max_bit = 0;
    for c in MIN_CHAR..MAX_CHAR {
        face.load_char(c, ft::face::LoadFlag::RENDER | ft::face::LoadFlag::TARGET_MONO)
            .map_err(|e| Error::new(ErrorKind::Other, e))?;

        let glyph = face.glyph();
        let bitmap = glyph.bitmap();
        let pitch = bitmap.pitch();
        let buffer = bitmap.buffer();
        let padding = glyph.bitmap_left();
        for y in 0..bitmap.rows() {
            let mut bit = padding;
            let mut offset = (y * pitch) as usize;
            //8 pixels per byte, pixels are MSB (most significant bit ist leftmost)
            let mut mask = 0x80;
            let mut pixel = buffer[offset];
            for _ in 0..bitmap.width() {
                bit = bit + 1;
                if pixel & mask != 0 && bit > max_bit {
                    max_bit = bit;
                }
                if mask == 1 {
                    mask = 0x80;
                    offset = offset + 1;
                    if offset < buffer.len() {
                        pixel = buffer[offset];
                    }
                } else {
                    mask = mask >> 1;
                }
            }
        }
        let top = baseline - glyph.bitmap_top();
        let bottom = top + bitmap.rows() - 1;
        if height <= bottom {
            height = bottom + 1;
        }
    }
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
        face.load_char(c, ft::face::LoadFlag::RENDER | ft::face::LoadFlag::TARGET_MONO)
            .map_err(|e| Error::new(ErrorKind::Other, e))?;
        let glyph = face.glyph();
        let bitmap = glyph.bitmap();
        let pitch = bitmap.pitch();
        let buffer = bitmap.buffer();
        let top = baseline - glyph.bitmap_top();
        let bottom = top + bitmap.rows() - 1;
        print_empty(top, row_bytes);
        for y in 0..bitmap.rows() {
            let mut current_byte = 0;
            let mut offset = (y * pitch) as usize;
            let mut bit = 0;
            let mut value = 0;
            print!("    ");
            for _ in 0..glyph.bitmap_left() {
                if bit == 7 {
                    bit = 0;
                    print!("0x00, ");
                    current_byte += 1;
                } else {
                    bit += 1;
                }
            }
            let mut pixel = buffer[offset];
            let mut mask = 0x80;
            for _ in 0..bitmap.width() {
                value <<= 1;
                value |= if pixel & mask == 0 { 0 } else { 1 };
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
                if mask == 1 {
                    mask = 0x80;
                    offset = offset + 1;
                    if offset < buffer.len() {
                        pixel = buffer[offset];
                    }
                } else {
                    mask = mask >> 1;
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
            for _ in 0..glyph.bitmap_left() {print!(" ");}
            offset = (y * pitch) as usize;
            pixel = buffer[offset];
            mask = 0x80;
            for _ in 0..bitmap.width() {
                print!("{}", if pixel & mask == 0 { ' ' } else { '#' });
                if mask == 1 {
                    mask = 0x80;
                    offset = offset + 1;
                    if offset < buffer.len() {
                        pixel = buffer[offset];
                    }
                } else {
                    mask = mask >> 1;
                }
            }
            println!();
        }
        if height < bottom {
            println!("Error: Glyph height mismatch1");
            return Ok(());
        }
        let padding = height - bottom - 1;
        let total_rows = top + bitmap.rows() + padding;
        if total_rows != height {
            println!("Error: Glyph height mismatch2");
            return Ok(());
        }
        print_empty(padding, row_bytes);
    }
    println!("}};\n");
    println!("pub const {}FontInfo: font.FontInfo = .{{", font_name);
    println!("    .character_height = {},", height);
    println!("    .start_character = ' ',");
    println!("    .character_count = 95,");
    println!("    .character_width = {},", max_bit);
    println!("    .character_spacing = {},", spacing);
    println!("    .character_bitmaps = {}CharBitmaps[0..]", font_name);
    println!("}};");
    Ok(())
}

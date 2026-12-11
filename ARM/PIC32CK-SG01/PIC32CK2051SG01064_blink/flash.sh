#! /bin/sh

pyocd flash --target PIC32CK2051SG01064 $* zig-out/bin/PIC32CK2051SG01064_blink.elf

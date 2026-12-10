#! /bin/sh

pyocd flash --target MCXN236VDF zig-out/bin/mcxn236_tests.elf $*

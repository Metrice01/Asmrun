# Asmrun

A small Automated Bash script for Assembly x84_64 that assembles, links and runs the .asm files.

Started as a small inconvenience for manually typing NASM/GAS and linking.

## Features

- NASM, GNU ASM, and GNU as with the C preprocessor
- Picks the linker automatically
- Builds with debug info (DWARF) so gdb works out of the box
- Flags can go in any order

## Requirements

- Linux on x86-64 machine
- NASM or GNU ASM
- Binutils
- GCC

## Installation

Right now, You have to clone the repo, chmod the file, and optionaly put it
in the /usr/bin directory for ease of use.

## Usage

asmrun [options] file.asm|file.s|file.S

| Option | Meaning |
|--------|---------|
| `-r`   | Run the program after building |
| `-c`   | Force linking with gcc |
| `-i`   | GNU as only: treat the source as Intel syntax |

## Notes

- GNU as defaults to AT&T syntax. Use `-i`, or put
  `.intel_syntax noprefix` at the top of your file, for Intel syntax.
- The `_start` detection is a simple text search. If it guesses wrong,
  use `-c` to force gcc.

## License

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License version 3 as published by
the Free Software Foundation.

#!/usr/bin/env python3

"""
menu code generation script

Used to convert the *.menu toml files I made into 4 things, 
which are then compiled into the code correctly

1. a C header of constants only (like enums, defines, and macros)
    This gets put in build/<Name>_menu.gen.h

2. a packed little endian binary of all per-element data
    this is put in romfs/menus/<Name>.mnu

3. a tex3ds atlas list of every image the menu uses
    this is put in build/menus/<Name>.t3s
    This is used to have all the images that are 
    used in a scene not need to be loaded when the scene is not active

4. a make fragment, which contains the sheet to build, and the pngs to depend on
    this is put in build/menus/<Name>.mk

Secondary use of this script - 
    Turns menus/palette.toml into build/palette.gen.h



how to use 
    for compiling the menus
    menugen.py --format-version N [--gfx DIR] <in.menu> <palette.toml>
        <out.gen.h> <out.mnu> <out.t3s> <out.mk> [--dump]

    for creating the palettes
    menugen.py --palette <palette.toml> <out palette.gen.h>

N is the MENUFILE_VERSION from version.env, the makefile should pass it in, and the C side gets 
the same number as _MENUFILE_VERSION_, so the 2 are on the same page, like the save files
"""

import argparse
import math
import os
import struct
import sys
import zlib
from dataclasses import dataclass, field




#need ver 3.11 for toml
if sys.version_info < (3, 11):
    sys.exit("menugen: error: needs Python 3.11 or newer for tomllib")
import tomllib

from mg_formats import *
from mg_helpers import *
from mg_palette import *










def main(argv):
    global FORMAT_VERSION
    if len(argv) == 3 and argv[0] == "--palette":
        palette_mode(argv[1], argv[2])
        return

    ap = argparse.ArgumentParser(prog="menugen.py", usage=__doc__)
    ap.add_argument("--format-version", type=int, required=True)
    ap.add_argument("--gfx", default="gfx", help="folder holding the PNGs image items name")
    ap.add_argument("--dump", action="store_true")
    ap.add_argument("menu")
    ap.add_argument("palette")
    ap.add_argument("out_h")
    ap.add_argument("out_mnu")
    ap.add_argument("out_t3s")
    ap.add_argument("out_mk")
    a = ap.parse_args(argv)
    if not 1 <= a.format_version <= 0xFFFF:
        fail(f"--format-version must be 1-65525 (it is a u16 in the file), got {a.format_version}")
    FORMAT_VERSION = a.format_version
    #generate(a.menu, a.palette, a.out_h, a.out_mnu, a.out_3ts, a.out_mk, gfx_dir=a.gfx, show=a.dump)


if __name__ == "__main__":
    main(sys.argv[1:])
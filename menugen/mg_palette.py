"""the palette (menus/palette.toml), every color that a .menu file may use, 
and the --palette mode that writes palette.gen.h"""

from typing import Any

from mg_formats import RGBA, fail
from mg_helpers import ident, load_toml, write_if_changed





def rgba32(r: int, g: int, b: int, a: int) -> int:
    return r | (g << 8) | (b << 16) | (a << 24)


def color_u32(value: Any, where: str) -> int:
    """convert any value into an u32 rgba color value"""
    if isinstance(value, str) and value.startswith("#"):
        full = value[1:]
        if len(full) == 6:
            full += "FF"
        try:
            if len(full) != 8:
                raise ValueError
            return rgba32(*(int(full[i:i + 2], 16) for i in range(0, 8, 2)))
        except ValueError:
            fail(f"{where}: bad hex color {value!r}, use #RRGGBB or #RRGGBBAA")

    if isinstance(value, list):
        if len(value) == 4 and all(isinstance(v, int) and 0 <= v <= 255 for v in value):
            return rgba32(*value)
        fail(f"{where}: an RGBA colour is [r, g, b, a] with each 0-255, got {value!r}")
    if isinstance(value, str):
        if value.upper() not in PALETTE:
            fail(f"{where}: unknown palette colour '{value}' (see palette.toml)")
        return rgba32(*PALETTE[value.upper()])
    
    fail(f"{where}: a colour is a palette name, [r,g,b,a] or \"#RRGGBB[AA]\", got {value!r}")

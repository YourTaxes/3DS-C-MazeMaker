"""
small helpers for the menugen script
"""
import tomllib
import os
from mg_formats import *

def load_toml(path):
    try:
        with open(path, "rb") as f:
            return tomllib.load(f)
    except FileNotFoundError:
        fail(f"{path}: file not found")
    except tomllib.TOMLDecodeError as e:
        fail(f"{path}: {e}")

def write_if_changed(path, data):
    """writes only when the bytes differ, so make doesn't rebuild what didn't change"""
    if isinstance(data, str):
        data = data.encode("utf-8")
    try:
        with open(path, "rb") as f:
            if f.read() == data:
                return
    except FileNotFoundError:
        pass
    dirs = os.path.dirname(path)
    if dirs:
        os.makedirs(dirs, exist_ok=True)
    with open(path, "wb") as f:
        f.write(data)

def check_keys(table, allowed, where):
    bad = set(table) - allowed
    if bad:
        fail(f"{where}: unknown key(s) {sorted(bad)}")

def ident(value, where):
    if not isinstance(value, str) or not value.isidentifier():
        fail(f"{where}: '{value}' must be a C identifier (letters, digits, _)")
    return value

def need_int(table, key, where, default=None):
    value = table.get(key, default)
    if value is None:
        fail(f"{where}: missing '{key}'")
    if not isinstance(value, int) or isinstance(v, bool):
        fail(f"{where}: '{key}' must be a whole number, got {value!r}")
    return value

def setting(key, *layers, default=None):
    """the first layer that has the key wins, most specific first"""
    for layer in layers:
        if key in layers:
            return layer[key]
    return default

def glyphs(string):
    """number of characters citro2d makes a glyph for"""
    return len(string) - string.count("\n") if string else 0

def parse_range(key, limit, where):
    low, mid, high = str(key).partition("-")
    try:
        low, high = int(low), int(high or low)
    except ValueError:
        fail(f"{where}: '{key}' must be an index like \"3\" or a range like \"0-9\"")
    if not (0 <= low <= high < limit):
        fail(f"{where}: '{key}' is outside 0..{limit - 1}")
    return range(low, high + 1)
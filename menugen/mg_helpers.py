"""
small helpers for the menugen script, 
with things like 
writing outputs only when they change, 
and checking values.
"""
import os
from typing import Any
from mg_formats import Table, fail


def write_if_changed(path: str, data: str | bytes) -> None:
    """writes only when the bytes differ, so make doesn't rebuild what didn't change"""
    if isinstance(data, str):
        data = data.encode("utf-8")
    try:
        with open(path, "rb") as file:
            if file.read() == data:
                return
    except FileNotFoundError:
        pass
    dirs = os.path.dirname(path)
    if dirs:
        os.makedirs(dirs, exist_ok=True)
    with open(path, "wb") as file:
        file.write(data)


def check_keys(table: Table, allowed: set[str], where: str) -> None:
    """stop the build if a table has a key that isn't allowed"""
    bad = set(table) - allowed
    if bad:
        fail(f"{where}: unknown key(s) {sorted(bad)}")


def ident(value: Any, where: str) -> str:
    """Check if a value is a valid C identifier"""
    if not isinstance(value, str) or not value.isidentifier():
        fail(f"{where}: '{value}' must be a C identifier (letters, digits, _)")
    return value


def need_int(table: Table, key: str, where: str, default: int | None = None) -> int:
    """read a whole number setting from a table, with an optional default"""
    value = table.get(key, default)
    if value is None:
        fail(f"{where}: missing '{key}'")
    if not isinstance(value, int) or isinstance(value, bool):
        fail(f"{where}: '{key}' must be a whole number, got {value!r}")
    return value


def setting(key: str, *layers: Table, default: Any = None) -> Any:
    """the first layer that has the key wins, most specific first"""
    for layer in layers:
        if key in layer:
            return layer[key]
    return default


def glyphs(string: str | None) -> int:
    """number of characters citro2d makes a glyph for, so just character count - num of spaces and newlines"""
    return sum(1 for character in string if character not in " \n") if string else 0


def parse_range(key: str, limit: int, where: str) -> range:
    """get the range of values from a key value that holds one"""
    low, unused, high = str(key).partition("-")
    try:
        low, high = int(low), int(high or low)
    except ValueError:
        fail(f"{where}: '{key}' must be an index like \"3\" or a range like \"0-9\"")
    if not (0 <= low <= high < limit):
        fail(f"{where}: '{key}' is outside 0..{limit - 1}")
    return range(low, high + 1)
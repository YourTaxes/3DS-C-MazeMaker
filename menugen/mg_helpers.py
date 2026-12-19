"""
small helpers for the menugen script
"""
import tomllib
import os
from mg_formats import fail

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


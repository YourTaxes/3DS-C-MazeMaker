"""
The binary contract: the .mnu record formats and the tables that turn .ui XML words into numbers.
every constant here has it's twin in datatypes/menu_types.h, menu_nav.h, loader.c,
Which need to be kept in step. also holds the 2 type aliases and fail/warn, which every other file uses,
and they are here because this imports nothing I wrote so there is no circular dependancys
"""


import sys
import struct
from typing import Any, NoReturn

Table = dict[str, Any]          #the toml table, as tomllib returns it
RGBA = tuple[int, int, int, int]#holds the values r, g, b, and a


#-----------------------------------------------------------------------------------------
#the format of the binary
#-----------------------------------------------------------------------------------------
MAGIC = b"MNU1"             #magic number for determining valid binary
HDR_FMT = "<4sHHHHHHIIIIIII"   #4s = magic number, 4 chars, "MNU1"
                                #H = version, u16, MENUFILE_VERSION
                                #H = button count, u16, 
                                #H = text count, u16
                                #H = tappable count, u16, <PREFIX>_TAPPABLE_COUNT
                                #H = image count, u16, number of images in the layout, include empty slots
                                #H = sheet count, u16, number of unique pngs, PREFIX_SHEET_COUNT
                                #I = hash, u32, <PREFIX>_FILE_HASH
                                #I = defsOff, u32, the offset of the menudefs from the start of the file
                                #I = layoutOff, u32, the offset of the button layouts from the start of the file
                                #I = textsOff, u32, the offset of the texts from the start of the file
                                #I = imagesOff, u32, the offset of the images from the start of the file
                                #I = stringsOff, u32, the offset of the strings from the start of the file
                                #I = stringsSize, u32, the size of the strings in the file

DEF_FMT = "<4hBBBB"             #the format for each button's menudef object
                                #4h = link[4], s16, the 4 directional links
                                #B = click, u8, the index of the function in the lookup table that the button uses when clicked
                                #B = hover, u8, the index of the function in the lookup table that the button uses when hovered
                                #B = flags, u8, the flags for each button
                                #B = screen, u8, the screen that the button is on

LAYOUT_FMT = "<4hIIHHB3x"       #the format for the button's layout
                                #4h = x, y, w, h, s16, the dimensions of the rectangle
                                #I = color, u32, the color of the background rect
                                #I = text color, u32, the color of the underlying text
                                #H = labelStr, u16, offset into the strings list, 0xFFFF = no label
                                #H = labelSlot, u16, which C2D_Text holds the parsed label (0..LABEL_COUNT-1), 0xFFFF = none
                                #B = depth, u8, the depth id, 0:Base, 1:inset, 2:Popup
                                #3x = 3 u8 byte padding

TEXT_FMT = "<4hhHIffHBBB3x"      #the format for the text's layout
                                #4h = x, y, w, h, s16 the position of the text
                                #h = in button, s16, index of the button that this text is inside of
                                #H = string, u16, the offset into strings that hold's the text, 0xFFFF = placeholder
                                #I = color, u32, the text color
                                #ff = scale X, scale Y, float, the scaling factor of the text
                                #H = max glyphs, u16, the amount of glyphs a placeholder's buffer should be
                                #B = align, u8, the way to allign the text
                                #B = screen, u8 the screen the text belongs on
                                #B = depth, u8, the depth index
                                #3x = 3 u8 byte padding

IMAGE_FMT = "<4hHBBBB2x"        #the layout data for an image
                                #4h = x, y, w, h, s16, the position of the top left corner of the image
                                #H = sheet index, u16, the location of the picture in this menu's sheet, 0xFFFF = placeholder
                                #B = fit, u8, 0 stretch, 1 contain
                                #B = screen, u8, same as above
                                #B = depth, u8, same as above
                                #B = layer, u8, 0 back (behind buttons), 1 front (over buttons)
                                #2x = 2 u8 bytes padding

assert struct.calcsize(HDR_FMT) == 44
assert struct.calcsize(DEF_FMT) == 12
assert struct.calcsize(LAYOUT_FMT) == 24
assert struct.calcsize(TEXT_FMT) == 32
assert struct.calcsize(IMAGE_FMT) == 16

NO_INDEX = 0xFFFF #no string / no label slot
MENU_NONE = -1
LINK_MAX = 32767 #links are s16
GLYPHS_MAX = 0xFFFF #LayoutText.MaxGlyphs is u16


FLAG_BITS = {"NO_CURSOR": 1, "NO_TOUCH": 2, "NO_TAP_CLICK": 4, "DISABLED": 3}
SCREEN_ID = {"bottom": 0, "top": 1}  
SCREEN_SIZE = {"top": (400, 240), "bottom": (320, 240)}
DEPTH_ID = {None: 0, "BASE": 0, "INSET": 1, "POPUP": 2}
ALIGN_ID = {"center": 0, "left": 1}
FIT_ID = {"stretch": 0, "contain": 1}
LAYER_ID = {"back": 0, "front": 1}
SHEET_MAX = 1024
KEYS = {k: f"KEY_{k}" for k in
        ("A", "B", "X", "Y", "L", "R", "ZL", "ZR", "START", "SELECT")}
DIRS = ("left", "right", "up", "down")
DIR_STEP = {"left": (0, -1), "right": (0, 1), "up": (-1, 0), "down": (1, 0)}


MENU_KEYS = {"prefix", "color", "text_color", "highlight_color", "disabled_color",
             "highlight_pad", "active_key", "touch", "selected",
             "default_on_click", "default_on_highlight", "default_flags", "extra_images"}
BUTTON_KEYS = {"kind", "name", "label", "screen", "depth", "x", "y", "w", "h",
               "left", "right", "up", "down", "on_click", "on_highlight", "flags",
               "color", "text_color"}
GRID_KEYS = {"kind", "name", "screen", "depth", "rows", "cols", "x0", "y0",
             "cell_w", "cell_h", "gap_x", "gap_y",
             "edge_left", "edge_right", "edge_up", "edge_down",
             "on_click", "on_highlight", "flags", "flag_rows", "flag_cols",
             "color", "text_color", "names", "text", "cells"}
TEXT_KEYS = {"kind", "name", "text", "screen", "depth", "x", "y", "w", "h", "in",
             "align", "scale", "text_color", "color", "max_size"}
IMAGE_KEYS = {"kind", "name", "image", "screen", "depth", "layer", "x", "y", "w", "h",
              "in", "pad", "align", "scale", "fit"}
CELL_FIELDS = {"color", "text_color", "label", "flags", "on_click", "on_highlight"}


def fail(msg: str) -> NoReturn:
    """stop the run with an error, print "menugen: error: <msg>" to stderr and exit with status 1
    all problems go through here, so debugging should be easier"""
    sys.exit(f"menugen: error: {msg}")

def warn(msg: str) -> None:
    """almost the same as fail, but for things that the execution can recover from, such as buttons overlapping"""
    print(f"menugen: warning: {msg}", file=sys.stderr)
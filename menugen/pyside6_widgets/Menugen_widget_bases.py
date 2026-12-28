import enum
from PySide6.QtCore import QEnum, QFlag
from PySide6.QtWidgets import QLabel, QTableWidget, QWidget




#enum and flag choices
DEPTH = [("NONE", 0), ("BASE", 1), ("INSET", 2), ("POPUP", 3)]
FIT = [("CONTAIN", 0), ("STRETCH", 1)]
LAYER = [("BACK", 0), ("FRONT", 1)]
ACTIVE_KEY = [(key, number) for number, key in enumerate(("A", "B", "X", "Y", "L", "R", "ZL", "ZR", "START", "SELECT"))]
TEXT_MODE = [("NONE", 0), ("CELLS", 1), ("FORMAT", 2)]
BUTTON_FLAG = [("NONE", 0), ("NO_CURSOR", 1), ("NO_TOUCH", 2), ("NO_TAP_CLICK", 4)]
TEXT_FLAGS = [("NONE", 0), ("AT_BASELINE", 1), ("WITH_COLOR", 2)]
TEXT_ALIGNMENT = [("ALIGN_LEFT", 0), ("ALIGN_RIGHT", 1), ("ALIGN_CENTER", 2), ("ALIGN_JUSTIFIED", 3)]

#these are seperate classes due to inheritance with python, but they include all the enums/flags that 
#all users could use, they do not each use all of them though

class MenuWidgetBase(QWidget):
    """base of the Template3DSMenu, MenuButton, and menuImage
    declares their drop down enums and flag types, so the widgets properties can name them"""
    ButtonFlag = QFlag(enum.Flag("ButtonFlag", BUTTON_FLAG, qualname="MenuWidgetBase.ButtonFlag", module=__name__))
    Depth = QEnum(enum.Enum("Depth", DEPTH, qualname="MenuWidgetBase.Depth", module=__name__))
    Fit = QEnum(enum.Enum("Fit", FIT, qualname="MenuWidgetBase.Fit", module=__name__))
    Layer = QEnum(enum.Enum("Layer", LAYER, qualname="MenuWidgetBase.Layer", module=__name__))
    ActiveKey = QEnum(enum.Enum("ActiveKey", ACTIVE_KEY, qualname="MenuWidgetBase.ActiveKey", module=__name__))

class MenuTextBase(QLabel):
    """base of MenuText, allows for the depth enum"""
    Depth = QEnum(enum.Enum("Depth", DEPTH, qualname="MenuTextBase.Depth", module=__name__))
    TextFlags = QFlag(enum.Flag("TextFlags", TEXT_FLAGS, qualname="MenuTextBase.TextFlags", module=__name__))
    TextAlignment = QEnum(enum.Enum("TextAlignment", TEXT_ALIGNMENT, qualname="MenuTextBase.TextAlignment", module=__name__))


class MenuGridBase(QTableWidget):
    """base of MenuGrid, so that it can have the enums and flags"""
    ButtonFlag = QFlag(enum.Flag("ButtonFlag", BUTTON_FLAG, qualname="MenuGridBase.ButtonFlag", module=__name__))
    Depth = QEnum(enum.Enum("Depth", DEPTH, qualname="MenuGridBase.Depth", module=__name__))
    TextMode = QEnum(enum.Enum("TextMode", TEXT_MODE, qualname="MenuGridBase.TextMode", module=__name__))

from PySide6.QtCore import QSize
from PySide6.QtGui import QColor, QPainter, QPaintEvent
from PySide6.QtWidgets import QSizePolicy
from Menugen_widget_bases import MenuWidgetBase
from Menugen_widget_helpers import menu_property

class MenuImage(MenuWidgetBase):
    """My implementation of images for the designer"""

    backgroundColor = menu_property("backgroundColor", QColor, QColor(255, 255, 255, 0))
    placeholder = menu_property("placeholder", bool, False)
    image = menu_property("image", str, "")
    fit = menu_property("fit", MenuWidgetBase.Fit, MenuWidgetBase.Fit.CONTAIN)
    layer = menu_property("layer", MenuWidgetBase.Layer, MenuWidgetBase.Layer.BACK)
    depth = menu_property("depth", MenuWidgetBase.Depth, MenuWidgetBase.Depth.NONE)
    in_button = menu_property("in_button", bool, False)
    pad = menu_property("pad", int, 0)

    ALLOWED_PROPERTIES = ("objectName", "geometry", "sizePolicy", "minimumSize", "maximumSize",
                          "image", "fit", "layer", "depth", "in_button", "pad")

    
    #Set the default size for when dragged out into the form
    def sizeHint(self):
        return QSize(200, 200)
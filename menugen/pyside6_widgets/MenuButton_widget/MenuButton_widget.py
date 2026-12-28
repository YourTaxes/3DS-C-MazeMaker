from PySide6.QtCore import QRect, Qt, QSize
from PySide6.QtGui import QColor, QPainter, QPaintEvent
from PySide6.QtWidgets import QWidget, QSizePolicy
from Menugen_widget_bases import MenuWidgetBase
from Menugen_widget_helpers import menu_property


class MenuButton(MenuWidgetBase):
    """singular button for the menu system"""

    backgroundColor = menu_property("backgroundColor", QColor, QColor(Qt.GlobalColor.darkGray))
    label = menu_property("label", str, "")
    on_click = menu_property("on_click", str, "")
    on_highlight = menu_property("on_highlight", str, "")

    flags = menu_property("flags", MenuWidgetBase.ButtonFlag, MenuWidgetBase.ButtonFlag.NONE)


    ALLOWED_PROPERTIES = ("objectName", "geometry", "sizePolicy", "minimumSize", "maximumSize",
                          "enabled", "depth", "left", "right", "up", "down", "on_click", 
                          "on_highlight", "flags", "color", "text_color")

    
    #Set the default size for when dragged out into the form
    def sizeHint(self):
        return QSize(100, 50)
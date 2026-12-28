from PySide6.QtCore import QSize
from PySide6.QtGui import QColor, QPainter, QPaintEvent
from PySide6.QtWidgets import QWidget, QSizePolicy
from Menugen_widget_helpers import menu_property

class MenuWidget(QWidget):
    """My version of the standard empty widget, used to create colored sections
    and use layouts"""

    backgroundColor = menu_property("backgroundColor", QColor, QColor(255, 255, 255, 0))

    ALLOWED_PROPERTIES = ("objectName", "enabled", "geometry", "sizePolicy", "minimumSize", "maximumSize",
                            "backgroundColor")

    #Set the default size for when dragged out into the form
    def sizeHint(self):
        return QSize(200, 200)

    def paintEvent(self, event: QPaintEvent) -> None:
        painter = QPainter(self)
        painter.fillRect(self.rect(), self.backgroundColor)
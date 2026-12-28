from PySide6.QtCore import QRect, Qt, Slot
from PySide6.QtGui import QColor, QMoveEvent, QPainter, QPaintEvent, QResizeEvent, QShowEvent
from PySide6.QtWidgets import QMdiSubWindow, QWidget
from Menugen_widget_helpers import menu_property
from Menugen_widget_bases import MenuWidgetBase

SCREEN_RECTS: dict[str, QRect] = {"top_screen": QRect(0,0,400,240), "bottom_screen": QRect(40,240,320,240)}

class MenuScreen(QWidget):
    """locked subscreen canvas, snaps back whenever it is moved"""

    backgroundColor = menu_property("backgroundColor", QColor, QColor(Qt.GlobalColor.white)) #Property(QColor, _get_background, _set_background)

    ALLOWED_PROPERTIES = ("backgroundColor",)

    def __init__(self, parent=None) -> None:
        super().__init__(parent)
        self._given_name: str | None = None
        self.objectNameChanged.connect(self._keep_name)

    @Slot(str)
    def _keep_name(self, name: str) -> None:
        """a screen keeps the name it was given: any later rename is reverted"""
        if self._given_name is None:
            self._given_name = name
        elif self._given_name in SCREEN_RECTS and name != self._given_name:
            self.setObjectName(self._given_name)

    def _lock(self) -> None:
        """keeps a locked screen directly under the form, as it's fixed rect"""
        rect = SCREEN_RECTS.get(self.objectName())
        if rect is None:
            return
        form: QWidget | None = self.parentWidget()
        while form is not None and not isinstance(form, Template3DSMenu):
            form = form.parentWidget()
        if form is not None and self.parentWidget() is not form:
            self.setParent(form)
            self.show()
        if self.geometry() != rect:
            self.setGeometry(rect)

    def moveEvent(self, event: QMoveEvent) -> None:
        self._lock()

    def resizeEvent(self, event: QResizeEvent) -> None:
        self._lock()

    def paintEvent(self, event: QPaintEvent) -> None:
        painter = QPainter(self)
        painter.fillRect(self.rect(), self.backgroundColor)
        if self.objectName() == "top_screen":
            painter.setPen(Qt.GlobalColor.black)
            painter.drawLine(0, self.height(), self.width(), self.height())


class Template3DSMenu(MenuWidgetBase):
    """fixed 400x480 root form with a divider, removes the title bar off whatever window designer shows it in"""
    #valid property definition
    menuPrefix = menu_property("menuPrefix", str, "")
    color = menu_property("color", QColor, QColor(64, 64, 64))
    label_scale = menu_property("label_scale", float, 0.6)
    text_color = menu_property("text_color", QColor, QColor(255, 255, 255))
    highlight_color = menu_property("highlight_color", QColor, QColor(255, 255, 0))
    disabled_color = menu_property("disabled_color", QColor, QColor(0,0,0))
    highlight_pad = menu_property("highlight_pad", int, 5)
    active_key = menu_property("active_key", MenuWidgetBase.ActiveKey, MenuWidgetBase.ActiveKey.A)
    touch = menu_property("touch", bool, True)
    selected = menu_property("selected", str, "")
    default_on_click = menu_property("default_on_click", str, "")
    default_on_highlight = menu_property("default_on_highlight", str, "")
    default_flags = menu_property("default_flags", MenuWidgetBase.ButtonFlag, MenuWidgetBase.ButtonFlag.NONE)
    extra_images = menu_property("extra_images", 'QStringList', [])

    IS_MENU_TEMPLATE = True

    ALLOWED_PROPERTIES = ("menuPrefix", "color", "text_color", "label_scale", "highlight_color",
                          "disabled_color", "highlight_pad", "active_key", "touch", "selected",
                          "default_on_click", "default_on_highlight", "default_flags", "extra_images")
    
    def __init__(self, parent=None) -> None:
        super().__init__(parent)
        self.setFixedSize(400, 480)

    def showEvent(self, event: QShowEvent) -> None:
        widget: QWidget | None = self
        while widget is not None and not (widget.isWindow() or isinstance(widget, QMdiSubWindow)):
            widget = widget.parentWidget()
        if widget is not None and not (widget.windowFlags() & Qt.WindowType.FramelessWindowHint):
            widget.setWindowFlags(widget.windowFlags() | Qt.WindowType.FramelessWindowHint)
            widget.show()
        super().showEvent(event)
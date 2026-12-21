from PySide6.QtCore import Property, QRect, Qt
from PySide6.QtGui import QColor, QMoveEvent, QPainter, QPaintEvent, QResizeEvent, QShowEvent
from PySide6.QtWidgets import QMdiSubWindow, QWidget

SCREEN_RECTS: dict[str, QRect] = {"top_screen": QRect(0,0,400,240), "bottom_screen": QRect(40,240,320,240)}

class MenuScreen(QWidget):
    """locked subscreen canvas, snaps back whenever it is moved"""

    def __init__(self, parent=None) -> None:
        super().__init__(parent)
        self._background: QColor = QColor(Qt.GlobalColor.white)

    def _get_background(self) -> QColor:
        return self._background

    def _set_background(self, color: QColor) -> None:
        self._background = QColor(color)
        self.update()

    backgroundColor = Property(QColor, _get_background, _set_background)

    def _lock(self) -> None:
        """keeps a locked screen directly under the form, as it's fixed rect"""
        rect = SCREEN_RECTS.get(self.objectName())
        if rect is None:
            return
        form: QWidget | None = self.parentWidget()
        while form is not None and not isinstance(form, MenuScreenTemplateWidget):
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
        painter.fillRect(self.rect(), self._background)
        if self.objectName() == "top_screen":
            painter.setPen(Qt.GlobalColor.black)
            painter.drawLine(0, self.height() - 1, self.width(), self.height() - 1)


class MenuScreenTemplateWidget(QWidget):
    """fixed 400x480 root form with a divider, removes the title bar off whatever window designer shows it in"""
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
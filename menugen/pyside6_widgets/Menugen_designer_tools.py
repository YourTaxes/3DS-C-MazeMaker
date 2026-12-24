from PySide6.QtCore import Qt, QTimer, QEvent, QObject
from PySide6.QtWidgets import QTreeWidget, QTreeWidgetItem, QDialog, QWidget
from MenuScreen_widget import SCREEN_RECTS, MenuScreen
from shiboken6 import isValid

HIDDEN_FROM_BOX = {"MenuScreen"}
HIDDEN_FROM_NEW_FORM = {"MenuScreen"}
_installed = False

def lock(item: QTreeWidgetItem) -> None:
    item.setFlags(item.flags() & ~Qt.ItemFlag.ItemIsEnabled)
    for index in range(item.childCount()):
        lock(item.child(index))

def lock_unused_rows(core) -> None:
    """greys out property editor rows not in the selected widget's ALLOWED_PROPERTIES"""
    editor = core.propertyEditor()
    widget = editor.object()
    allowed = getattr(type(widget), "ALLOWED_PROPERTIES", None)
    if allowed is None:
        return
    for tree in editor.findChildren(QTreeWidget):
        for item in tree.findItems("*", Qt.MatchFlag.MatchWildcard | Qt.MatchFlag.MatchRecursive):
            name = item.text(0)
            if widget.metaObject().indexOfProperty(name) >= 0 and name not in allowed and item.flags() & Qt.ItemFlag.ItemIsEnabled:
                lock(item)


def remove_from_new_form(dialog: QDialog) -> None:
    """takes HIDEN_FROM_NEW_FORM classes out of the new form dialog's custom widgets list"""
    for tree in dialog.findChildren(QTreeWidget):
        for category in tree.findItems("Custom Widgets", Qt.MatchFlag.MatchExactly):
            for index in reversed(range(category.childCount())):
                if category.child(index).text(0) in HIDDEN_FROM_NEW_FORM:
                    category.removeChild(category.child(index))


class NewFormWatcher(QObject):
    """sees each dialog opened on designer's main window just before it is first"""

    def eventFilter(self, watched: QObject, event: QEvent) -> bool:
        if event.type() == QEvent.Type.ChildPolished and isinstance(event.child(), QDialog):
            remove_from_new_form(event.child())
        return False


def guard_screens(form_window) -> None:
    """undoes any command that takes top_screen or bottom_screen off this form, so they can't be deleted"""
    removed_screens: list[QWidget] = []

    def restore_screens() -> None:
        pending_screens = removed_screens[:]
        removed_screens.clear()
        if isValid(form_window) and any(isValid(screen) and not form_window.isManaged(screen) for screen in pending_screens):
            form_window.commandHistory().undo()

    def screen_unmanaged(widget: QWidget) -> None:
        """Designer unmanages a widget while deleting it, before moving it off it's parent"""
        if (isinstance(widget, MenuScreen) and widget.objectName() in SCREEN_RECTS
                and widget.parentWidget() is form_window.mainContainer()):
            if not removed_screens:
                QTimer.singleShot(0, restore_screens)
            removed_screens.append(widget)
    form_window.widgetUnmanaged.connect(screen_unmanaged)


def install(core) -> None:
    """runs once, after designer's window exists"""
    global _installed
    if _installed:
        return
    _installed = True
    box = core.widgetBox()
    if box is not None:
        for category in range(box.categoryCount()):
            for index in reversed(range(box.widgetCount(category))):
                if box.widget(category, index).name() in HIDDEN_FROM_BOX:
                    box.removeWidget(category, index)
    relock = lambda *args: QTimer.singleShot(0, lambda: lock_unused_rows(core))
    for tree in core.propertyEditor().findChildren(QTreeWidget):
        tree.model().rowsInserted.connect(relock)
        tree.model().dataChanged.connect(relock)

    top_level = core.topLevel()
    if top_level is not None:
        top_level.installEventFilter(NewFormWatcher(top_level))
        for dialog in top_level.findChildren(QDialog):
            remove_from_new_form(dialog)

    manager = core.formWindowManager()
    manager.formWindowAdded.connect(guard_screens)
    for index in range(manager.formWindowCount()):
        guard_screens(manager.formWindow(index))
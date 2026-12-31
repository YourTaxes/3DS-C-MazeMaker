from PySide6.QtCore import Qt, QTimer, QEvent, QObject
from PySide6.QtWidgets import QTreeWidget, QTreeWidgetItem, QDialog, QWidget, QLineEdit
from MenuScreens_format.MenuScreen_widget import SCREEN_RECTS, MenuScreen
from shiboken6 import isValid

#the widgets that designer offers to the user
ALLOWED_IN_BOX = {"MenuWidget", "MenuButton", "MenuText", "MenuImage", "MenuGrid",
                  "Horizontal Spacer", "Vertical Spacer", "Template 3DS Menu"}
HIDDEN_IN_BOX = {"3DS Menu Template"} #this box category is kept but never shown
ALLOWED_IN_NEW_FORM = {"Template3DSMenu"}

_installed = False
_relock_timer = None

def hide_categories(box) -> None:
    """hides the Hidden in box categories, the entries stay, so file->New can still read them"""
    for tree in box.findChildren(QTreeWidget):
        for index in range(tree.topLevelItemCount()):
            category = tree.topLevelItem(index)
            category.setHidden(category.text(0) in HIDDEN_IN_BOX)

def set_row(item: QTreeWidgetItem, enabled: bool, unused: set[str] | frozenset[str] = frozenset()) -> None:
    """makes a property row and its sub rows editable, or greys them out"""
    enabled = enabled and item.text(0) not in unused
    flags = item.flags() | Qt.ItemFlag.ItemIsEnabled if enabled else item.flags() & ~Qt.ItemFlag.ItemIsEnabled
    if flags != item.flags():
        item.setFlags(flags)
    for index in range(item.childCount()):
        set_row(item.child(index), enabled, unused)

def laid_out(widget) -> bool:
    """shows if the widget's geometry is being controlled by a layout, and needs to be greyed out"""
    parent = widget.parentWidget()
    return parent is not None and parent.layout() is not None

def lock_unused_rows(core) -> None:
    """greys out property editor rows not in the selected widget's ALLOWED_PROPERTIES,
    and makes the rest editable. 
    designer by default keeps the rows from the last widget, so each row is set both ways.
    no list means that every row is editable"""
    editor = core.propertyEditor()
    widget = editor.object()
    if widget is None:
        return
    allowed = getattr(type(widget), "ALLOWED_PROPERTIES", None)
    unused = widget.unused_rows() if hasattr(widget, "unused_rows") else set() #rows that it's own settings turn off
    for tree in editor.findChildren(QTreeWidget):
        for item in tree.findItems("*", Qt.MatchFlag.MatchWildcard | Qt.MatchFlag.MatchRecursive):
            name = item.text(0)
            if widget.metaObject().indexOfProperty(name) >= 0:
                set_row(item, (allowed is None or name in allowed) and not (name == "geometry" and laid_out(widget)), unused)


def filter_box(box) -> None:
    """keeps only the ALLOWED IN BOX entries in the widget box, and removes the categories that are empty"""
    if ALLOWED_IN_BOX is None:
        return
    for category in reversed(range(box.categoryCount())):
        for index in reversed(range(box.widgetCount(category))):
            if box.widget(category, index).name() not in ALLOWED_IN_BOX:
                box.removeWidget(category, index)
        if box.widgetCount(category) == 0:
            box.removeCategory(category)

def filter_new_form(dialog: QDialog) -> None:
    """keeps only the ALLOWED IN NEW FORM entries in the New form dialog list, with the first one selected"""
    if ALLOWED_IN_NEW_FORM is None:
        return
    for tree in dialog.findChildren(QTreeWidget):
        if not tree.findItems("Custom Widgets", Qt.MatchFlag.MatchExactly):
            continue
        kept = [item for item in tree.findItems("*", Qt.MatchFlag.MatchWildcard | Qt.MatchFlag.MatchRecursive)
                if item.text(0) in ALLOWED_IN_NEW_FORM]
        if kept:
            tree.setCurrentItem(kept[0]) #make it first, so the dialog is never on a removed entry
        for category in reversed(range(tree.topLevelItemCount())):
            top = tree.topLevelItem(category)
            for index in reversed(range(top.childCount())):
                if top.child(index).text(0) not in ALLOWED_IN_NEW_FORM:
                    top.removeChild(top.child(index))
            if top.childCount() == 0:
                tree.takeTopLevelItem(category)

class NewFormWatcher(QObject):
    """sees each dialog opened on designer's main window just before it is first shown"""

    def eventFilter(self, watched: QObject, event: QEvent) -> bool:
        if event.type() == QEvent.Type.ChildPolished and isinstance(event.child(), QDialog):
            filter_new_form(event.child())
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
    global _relock_timer
    if _installed:
        return
    _installed = True
    box = core.widgetBox()
    if box is not None:
        filter_box(box)
        hide_categories(box)
        for edit in box.findChildren(QLineEdit):
            edit.textChanged.connect(lambda *args: hide_categories(box))

    _relock_timer = QTimer(core.propertyEditor())
    _relock_timer.setSingleShot(True)
    _relock_timer.setInterval(0)
    _relock_timer.timeout.connect(lambda: lock_unused_rows(core))
    for tree in core.propertyEditor().findChildren(QTreeWidget):
        tree.model().rowsInserted.connect(lambda *args: _relock_timer.start())
        tree.model().dataChanged.connect(lambda *args: _relock_timer.start())

    top_level = core.topLevel()
    if top_level is not None:
        top_level.installEventFilter(NewFormWatcher(top_level))

    manager = core.formWindowManager()
    manager.formWindowAdded.connect(guard_screens)
    for index in range(manager.formWindowCount()):
        guard_screens(manager.formWindow(index))
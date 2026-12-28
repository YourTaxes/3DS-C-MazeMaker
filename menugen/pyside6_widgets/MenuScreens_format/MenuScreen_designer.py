"""The template's designer interface"""
from PySide6.QtCore import QTimer
from PySide6.QtGui import QIcon
from PySide6.QtDesigner import QDesignerCustomWidgetInterface
from MenuScreen_widget import Template3DSMenu
from Menugen_designer_tools import install

SCREEN = '<widget class="MenuScreen" name="{}"><property name="geometry"><rect><x>{}</x><y>{}</y><width>{}</width><height>240</height></rect></property></widget>'
TEMPLATE = ('<ui language="c++" displayname="Template 3DS Menu"><widget class="Template3DSMenu" name="3DS Menu Template">'
            + SCREEN.format("top_screen", 0, 0, 400) + SCREEN.format("bottom_screen", 40, 240, 320)
            + '</widget></ui>')


class Template3DSMenuInterface(QDesignerCustomWidgetInterface):
    """registers the template like register custom widget does, plus initalize(core) to get designer's core"""
    def __init__(self) -> None:
        super().__init__()
        self._initialized = False

    def name(self) -> str: return "Template3DSMenu"
    def group(self) -> str: return "3DS Menu Template"
    def toolTip(self) -> str: return "the two 3DS screens"
    def whatsThis(self) -> str: return self.toolTip()
    def includeFile(self) -> str: return "MenuScreen_widget"
    def icon(self) -> QIcon: return QIcon()
    def isContainer(self) -> bool: return True
    def domXml(self) -> str: return TEMPLATE
    def createWidget(self, parent): return Template3DSMenu(parent)
    def isInitialized(self) -> bool: return self._initialized
    def initialize(self, core) -> None:
        if not self._initialized:
            self._initialized = True
            QTimer.singleShot(0, lambda: install(core))

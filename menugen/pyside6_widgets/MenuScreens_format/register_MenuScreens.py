from typing import Any
from PySide6.QtDesigner import QPyDesignerCustomWidgetCollection as Designer
from MenuScreen_widget import MenuScreen
from MenuScreen_designer import MenuScreenTemplateInterface


# SCREEN: str = '<widget class="MenuScreen" name="{}"><property name="geometry"><rect><x>{}</x><y>{}</y><width>{}</width><height>240</height></rect></property></widget>'
# TEMPLATE: str = ('<ui language="c++"><widget class="MenuScreenTemplateWidget" name="MenuScreenForm">'
#                  + SCREEN.format("top_screen", 0, 0, 400) + SCREEN.format("bottom_screen", 40, 240, 320)
#                  + '</widget></ui>')

# common: dict[str, Any] = dict(module="MenuScreen_widget", group="3DS Menu", container=True)
# Designer.registerCustomWidget(MenuScreen, xml='<widget class="MenuScreen" name="menuScreen"/>', **common)
# Designer.registerCustomWidget(MenuScreenTemplateWidget, xml=TEMPLATE, **common)

Designer.registerCustomWidget(MenuScreen, xml='<widget class="MenuScreen" name="menuScreen"/>',
                              module="MenuScreen_widget", group="3DS Menu", container=True)

template_interface = MenuScreenTemplateInterface()
Designer.addCustomWidget(template_interface)
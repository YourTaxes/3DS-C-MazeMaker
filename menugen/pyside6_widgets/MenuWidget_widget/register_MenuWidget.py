from PySide6.QtDesigner import QPyDesignerCustomWidgetCollection as Designer
from MenuWidget_widget import MenuWidget

Designer.registerCustomWidget(MenuWidget, xml='<widget class="MenuWidget" name="MenuWidget"/>',
                              module="MenuWidget_widget", group="3DS Menu", container=True)
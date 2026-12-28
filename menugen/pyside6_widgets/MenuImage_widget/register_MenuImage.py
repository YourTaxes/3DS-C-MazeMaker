from PySide6.QtDesigner import QPyDesignerCustomWidgetCollection as Designer
from MenuImage_widget import MenuImage

Designer.registerCustomWidget(MenuImage, xml='<widget class="MenuImage" name="MenuImage"/>',
                              module="MenuImage_widget", group="3DS Menu", container=False)
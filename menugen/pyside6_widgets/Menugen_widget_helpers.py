import enum
from PySide6.QtCore import Property
from PySide6.QtGui import QColor



TEMPLATE_DEFAULTS = {
    "color": "default_color", 
    "text_color": "default_text_color",
    "on_click": "default_on_click",
    "on_highlight": "default_on_highlight",
    "flags": "default_flags"
}

def find_template(widget):
    """the Template3DSMenu this widget sits in, or none"""
    parent = widget.parentWidget()
    while parent is not None and not getattr(type(parent), "IS_MENU_TEMPLATE", False):
        parent = parent.parentWidget()
    return parent

def copier(kind):
    """how a value of this property type is copied in and out"""
    if kind is QColor:
        return lambda value: QColor(value)
    if kind == 'QStringList':
        return lambda value: list(value)
    if isinstance(kind, type) and issubclass(kind, enum.Enum): #enums and flags
        #also turns the form's MenuWidgetBase.ButtonFlag into a grid's MenuGridBase.ButtonFlag
        return lambda value: kind(value.value if isinstance(value, enum.Enum) else int(value))
    return lambda value: value

def menu_property(name: str, kind, default, reset: bool = True, designable: bool = True) -> Property:
    """a Designer property stored on the instance as _<name>; reads as 'default' until set"""
    attr = "_" + name
    copy = copier(kind)
    template_attr = "_" + TEMPLATE_DEFAULTS[name] if name in TEMPLATE_DEFAULTS else None

    def get(self): 
        if hasattr(self, attr): #check for the item's value
            return copy(getattr(self, attr))
        template = find_template(self) if template_attr else None #check the template's value
        if template is not None and hasattr(template, template_attr):
            return copy(getattr(template, template_attr))
        return copy(getattr(self, attr, default)) #return the widget's code default

    def changed(self):
        getattr(self, "property_changed", self.update)()
    
    def set(self, value): 
        setattr(self, attr, copy(value))
        changed(self)

    def clear(self):
        if hasattr(self, attr):
            delattr(self, attr)
        changed(self)

    return Property(kind, get, set, clear if reset else None, designable=designable)
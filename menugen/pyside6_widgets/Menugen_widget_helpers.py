from typing import Any
from PySide6.QtCore import Property
from PySide6.QtGui import QColor

def menu_property(name: str, kind, default, reset: bool = True) -> Property:
    """a Designer property stored on the instance as _<name>; reads as 'default' until set"""
    attr = "_" + name
    copy = (lambda value: QColor(value)) if kind is QColor else (lambda value: list(value)) if kind == 'QStringList' else (lambda value : value)
    def get(self): 
        return copy(getattr(self, attr, default))
    
    def set(self, value): 
        setattr(self, attr, copy(value))
        self.update() #repaint for preview

    def clear(self):
        setattr(self, attr, copy(default))
        self.update()

    return Property(kind, get, set, clear if reset else None)

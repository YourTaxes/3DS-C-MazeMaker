#------------------------------------------------------
#menu files, for layout of screens

MENUS		:= menus
MENUBUILD	:= $(ROMFS)/menus
MENUGENDIR	:= $(BUILD)/menus
MENUGEN		:= menugen
MENUGEN_SCRIPT	:= $(MENUGEN)/menugen.py
WIDGETS		:= $(MENUGEN)/pyside6_widgets


#------------------------------------------------------
# Should not need editing by user
#------------------------------------------------------

#Every menu is a designer .ui in menus/
MENUFILES	:= 	$(notdir $(wildcard $(MENUS)/*.ui))
ROMFS_MENUS	:= 	$(patsubst %.ui,$(MENUBUILD)/%.mnu,$(MENUFILES))
MENUHFILES	:=	$(patsubst %.ui,$(BUILD)/%_menu.gen.h,$(MENUFILES))
MENUMKFILES	:=	$(patsubst %.ui,$(MENUGENDIR)/%.mk,$(MENUFILES))

#the inputs that change every menu's output, the generator, and the widget classes
#(because their property defaults are read by menugen)
MENUGEN_PY	:=	$(wildcard menugen/*.py)
MENUWIDGETS	:= 	$(wildcard $(WIDGETS)/*.py $(WIDGETS)/*/*.py)

#Designer's plugin and import path: pyside6_widgets/(for the widget helpers)
#plus every widget folder, joined with ':'
#mg_ui uses the same list
WIDGET_DIRS	:= $(CURDIR)/$(WIDGETS) $(patsubst %/,%,$(filter %/,$(wildcard $(CURDIR)/$(WIDGETS)/*/)))

#each menu's .mk adds it's sprite sheet to MENU_SHEETS(if it has one)
#make remakes any stale .mk with the menugen rule. skipped for targets that do not run menugen first
MENU_SHEETS		:= 
ifeq ($(filter clean distclean designer,$(MAKECMDGOALS)),)
-include $(MENUMKFILES)
endif



#-----------------------------------------------------
#RULES
#-----------------------------------------------------

#create the menus folder in the romfs
$(MENUBUILD) $(MENUGENDIR):
	@mkdir -p $@

#---------------------------------------------------------------------------------
# menus: one menugen run (the venv's python) writes the header, the romfs data, the atlas list and the .mk
#---------------------------------------------------------------------------------
$(BUILD)/%_menu.gen.h $(MENUBUILD)/%.mnu $(MENUGENDIR)/%.t3s $(MENUGENDIR)/%.mk : $(MENUS)/%.ui $(MENUGEN_PY) $(MENUWIDGETS) $(TOPDIR)/version.env $(VENV_STAMP) | $(BUILD) $(MENUBUILD) $(MENUGENDIR)
	@echo $(notdir $<)
	@$(PYTHON) $(MENUGEN_SCRIPT) --format-version $(MENUFILE_VERSION) --gfx $(GRAPHICS) $< \
		$(BUILD)/$*_menu.gen.h $(MENUBUILD)/$*.mnu $(MENUGENDIR)/$*.t3s	$(MENUGENDIR)/$*.mk
	
#a menu's sprite sheet, only menus who's .mk add it to MENU_SHEETS are build
$(MENUBUILD)/%.t3x : $(MENUGENDIR)/%.t3s | $(MENUBUILD)
	@echo $(notdir $@)
	@tex3ds -i $< -o $@


#---------------------------------------------------------------------------------
# open QT Designer with the 3DS menu widgets loaded, to create the menus
#---------------------------------------------------------------------------------
designer: $(VENV_STAMP)
	@paths="$$(echo $(WIDGET_DIRS) | tr ' ' ':')";\
	PYSIDE_DESIGNER_PLUGINS="$$paths" PYTHONPATH="$$paths" \
	MENU_GFX_DIR="$(CURDIR)/$(GRAPHICS)" \
	QT_STYLE_OVERRIDE=Fusion \
	$(VENV)/bin/pyside6-designer
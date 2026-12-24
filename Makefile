#Credit to all the contributers to the 3ds homebrew examples,
#This makefile is based a large amount on them, and I learned a lot from their examples


#---------------------------------------------------------------------------------
.SUFFIXES:
#---------------------------------------------------------------------------------

ifeq ($(strip $(DEVKITARM)),)
$(error "Please set DEVKITARM in your environment. export DEVKITARM=<path to>devkitARM")
endif

TOPDIR ?= $(CURDIR)
include $(DEVKITARM)/3ds_rules
include $(TOPDIR)/version.env

#holds the location of the azahar emulator I use for debugging
-include $(TOPDIR)/outsidedirectores.env

#---------------------------------------------------------------------------------
# TARGET is the name of the output
# BUILD is the directory where object files & intermediate files will be placed
# SOURCES is a list of directories containing source code
# DATA is a list of directories containing data files
# INCLUDES is a list of directories containing header files
# GRAPHICS is a list of directories containing graphics files
# GFXBUILD is the directory where converted graphics files will be placed
#   If set to $(BUILD), it will statically link in the converted
#   files as if they were data files.
#
# NO_SMDH: if set to anything, no SMDH file is generated.
# ROMFS is the directory which contains the RomFS, relative to the Makefile (Optional)
# APP_TITLE is the name of the app stored in the SMDH file (Optional)
# APP_DESCRIPTION is the description of the app stored in the SMDH file (Optional)
# APP_AUTHOR is the author of the app stored in the SMDH file (Optional)
# ICON is the filename of the icon (.png), relative to the project folder.
#   If not set, it attempts to use one of the following (in this order):
#     - <Project name>.png
#     - icon.png
#     - <libctru folder>/default_icon.png
#---------------------------------------------------------------------------------
TARGET		:=	$(notdir $(CURDIR))
BUILD		:=	build
OUTDIR		:=	output
SOURCES		:=	source source/datatypes source/utils source/game_logic \
			source/states \
			source/states/Debug source/states/LevelSelect \
			source/states/MainMenu source/states/Maker \
			source/states/Maze \
			source/states/forgotten \
			source/menu_navigation
DATA		:=	data
INCLUDES	:=	source
GRAPHICS	:=	gfx
ROMFS		:=	romfs
#the t3x files go into romfs rather than being linked into the executable, so the game
#loads them at runtime with C2D_SpriteSheetLoad("romfs:/gfx/<name>.t3x")
GFXBUILD	:=	$(ROMFS)/gfx
MUSIC		:= 	music
MUSICBUILD	:= 	$(ROMFS)/music

#menu files, for layout of screens
MENUS		:= menus
MENUBUILD	:= $(ROMFS)/menus
MENUGENDIR	:= $(BUILD)/menus
MENUGEN		:= menugen
MENUGEN_SCRIPT	:= $(MENUGEN)/menugen.py
WIDGETS		:= $(MENUGEN)/pyside6_widgets

#meta files, for the home menu
META_DIR	:=	meta
ICON		:= 	$(META_DIR)/MenuIcon.png
APP_TITLE	:= 	Maze Maker 3DS
APP_AUTHOR	:= 	Finnegan McDevitt
APP_DESCRIPTION	:= 	Maze Maker 3DS: Make, Play, and Share Mazes

#==========================
#makerom stuff for cia file
#==========================
APP_RSF		:= 	$(META_DIR)/MazeMaker.rsf
#This is a placeholder until I finish the model
BANNER_IMAGE	:= 	$(META_DIR)/PlaceholderBanner.png
#Will add this, I am stil working on the model itself
BANNER_MODEL	:=	$(META_DIR)/Banner.glb
BANNER_AUDIO	:= 	$(META_DIR)/BannerAudio.ogg
#left this here in case it needs to be changed in the future
STREETPASS_ID	:= 	$(UNIQUE_ID)
BANNER_FLAGS	:= 	visible,allow3d,extendedbanner,savedata,recordusage

#==========================
#???
#==========================
HIM				:= $(ROMFS)/his_lines.egg

#==========================
#build directories for banner stuff
#==========================
BANNER_AUDIO_BUILD	:= 	$(BUILD)/banner.wav
BANNER_MODEL_BUILD	:=	$(BUILD)/banner.cgfx
BANNER_BUILD	:= 	$(BUILD)/banner.bnr
SMDH_BUILD		:=	$(BUILD)/icon.icn


#==========================
#directories of submodules to check for
#==========================
#this is the list of submodue libraries
SUBMODULE_LIBS	:= 	libs/liBeedle/include/libeedle.h

#the list of submodule compile tools for cia
SUBMODULE_RELEASE_TOOLS	:= 	compile_tools/pycgfx/main.py \
							compile_tools/bcmatools/creator.py

#---------------------------------------------------------------------------------
# determine which args to use for bannertool, depending on if I choose to eventually do flat or 3d 
#---------------------------------------------------------------------------------
ifneq ($(wildcard $(BANNER_MODEL)),)
BANNER_SRC		:=	$(BANNER_MODEL_BUILD)
BANNER_ARG		:=	-ci "$(BANNER_MODEL_BUILD)"
else
BANNER_SRC		:=	$(BANNER_IMAGE)
BANNER_ARG		:=	-i "$(TOPDIR)/$(BANNER_IMAGE)"
endif

#---------------------------------------------------------------------------------
# DEBUG=1 (or `make debug`) disables compiler optimizations and defines DEBUG.
# both of them build into the $(BUILD) directory, so they restart everything when switching modes
#---------------------------------------------------------------------------------
DEBUG		?=	0

ifeq ($(DEBUG),0)
OPTIMIZE	:=	-O2
else
OPTIMIZE	:=	-O0 -DDEBUG
endif

#---------------------------------------------------------------------------------
# options for code generation
#---------------------------------------------------------------------------------
ARCH	:=	-march=armv6k -mtune=mpcore -mfloat-abi=hard -mtp=soft

CFLAGS	:=	-g -Wall $(OPTIMIZE) -mword-relocations \
			-ffunction-sections \
			$(ARCH) -std=gnu23

CFLAGS	+=	$(INCLUDE) -D__3DS__

#add the env file's defines 
CFLAGS	+= -D_VERSION_MAJOR_=$(MAZEMAKER_VERSION_MAJOR) \
			-D_VERSION_MINOR_=$(MAZEMAKER_VERSION_MINOR) \
			-D_VERSION_MICRO_=$(MAZEMAKER_VERSION_MICRO) \
			-D_SAVEFILE_VERSION_=$(SAVEFILE_VERSION) \
			-D_SAVEFILE_MAGIC_=$(SAVEFILE_MAGIC) \
			-D_SAVEFILE_SIZE_=$(SAVEFILE_SIZE) \
			-D_STREETPASS_FILE_VERSION_=$(STREETPASS_FILE_VERSION) \
			-D_MENUFILE_VERSION_=$(MENUFILE_VERSION)

CXXFLAGS	:= $(CFLAGS) -fno-rtti -fno-exceptions -std=gnu++11

ASFLAGS	:=	-g $(ARCH)
LDFLAGS	=	-specs=3dsx.specs -g $(ARCH) -Wl,-Map,$(notdir $*.map)

LIBS	:= -lcitro2d -lcitro3d -lctru -lm -lliBeedle

#---------------------------------------------------------------------------------
# list of directories containing libraries, this must be the top level containing
# include and lib
#---------------------------------------------------------------------------------
LIBDIRS	:= $(CTRULIB) $(PORTLIBS)
INSTALLED_LIBS    :=    $(PORTLIBS)/lib/libliBeedle.a $(PORTLIBS)/include/libeedle.h



#---------------------------------------------------------------------------------
# no real need to edit anything past this point unless you need to add additional
# rules for different file extensions
#---------------------------------------------------------------------------------
ifneq ($(notdir $(BUILD)),$(notdir $(CURDIR)))
#---------------------------------------------------------------------------------

export OUTPUT	:=	$(CURDIR)/$(OUTDIR)/$(TARGET)
export TOPDIR	:=	$(CURDIR)

export VPATH	:=	$(foreach dir,$(SOURCES),$(CURDIR)/$(dir)) \
			$(foreach dir,$(GRAPHICS),$(CURDIR)/$(dir)) \
			$(foreach dir,$(DATA),$(CURDIR)/$(dir))

export DEPSDIR	:=	$(CURDIR)/$(BUILD)

CFILES		:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.c)))
CPPFILES	:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.cpp)))
SFILES		:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.s)))
PICAFILES	:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.v.pica)))
SHLISTFILES	:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.shlist)))
GFXFILES	:=	$(foreach dir,$(GRAPHICS),$(notdir $(wildcard $(dir)/*.t3s)))
MUSICFILES	:= 	$(foreach dir,$(MUSIC),$(notdir $(wildcard $(dir)/*.wav)))
BINFILES	:=	$(foreach dir,$(DATA),$(notdir $(wildcard $(dir)/*.*)))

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

#---------------------------------------------------------------------------------
# use CXX for linking C++ projects, CC for standard C
#---------------------------------------------------------------------------------
ifeq ($(strip $(CPPFILES)),)
#---------------------------------------------------------------------------------
	export LD	:=	$(CC)
#---------------------------------------------------------------------------------
else
#---------------------------------------------------------------------------------
	export LD	:=	$(CXX)
#---------------------------------------------------------------------------------
endif
#---------------------------------------------------------------------------------

#---------------------------------------------------------------------------------
ifeq ($(GFXBUILD),$(BUILD))
#---------------------------------------------------------------------------------
export T3XFILES :=  $(GFXFILES:.t3s=.t3x)
#---------------------------------------------------------------------------------
else
#---------------------------------------------------------------------------------
export ROMFS_T3XFILES	:=	$(patsubst %.t3s, $(GFXBUILD)/%.t3x, $(GFXFILES))
export ROMFS_MUSIC		:=	$(patsubst %, $(MUSICBUILD)/%.opus, $(basename $(MUSICFILES)))
export T3XHFILES		:=	$(patsubst %.t3s, $(BUILD)/%.h, $(GFXFILES)) 
#---------------------------------------------------------------------------------
endif
#---------------------------------------------------------------------------------

export OFILES_SOURCES 	:=	$(CPPFILES:.cpp=.o) $(CFILES:.c=.o) $(SFILES:.s=.o)

export OFILES_BIN	:=	$(addsuffix .o,$(BINFILES)) \
			$(PICAFILES:.v.pica=.shbin.o) $(SHLISTFILES:.shlist=.shbin.o) \
			$(addsuffix .o,$(T3XFILES))

export OFILES := $(OFILES_BIN) $(OFILES_SOURCES)

export HFILES	:=	$(PICAFILES:.v.pica=_shbin.h) $(SHLISTFILES:.shlist=_shbin.h) \
			$(addsuffix .h,$(subst .,_,$(BINFILES))) \
			$(GFXFILES:.t3s=.h)

export INCLUDE	:=	$(foreach dir,$(INCLUDES),-I$(CURDIR)/$(dir)) \
			$(foreach dir,$(LIBDIRS),-I$(dir)/include) \
			-I$(CURDIR)/$(BUILD)

export LIBPATHS	:=	$(foreach dir,$(LIBDIRS),-L$(dir)/lib)

export _3DSXDEPS	:=	$(if $(NO_SMDH),,$(OUTPUT).smdh)

#defines for the python envirenment
#HOST_PYTHON only creates the venv, everything else uses the venv's python
HOST_PYTHON			?=	python3
VENV				:=	.venv
PYTHON				:=	$(VENV)/bin/python3
VENV_STAMP			:=	$(VENV)/.installed
TOOL_REQUIREMENTS	:=	compile_tools/requirements.txt

#Assign the tools 
BANNERTOOL		?=	bannertool
FFMPEG			?=	ffmpeg
PYCGFX			?=	compile_tools/pycgfx/main.py

MAKEROM 		?=	makerom

MAKEROM_ARGS	:= 	-elf $(OUTPUT).elf -rsf $(APP_RSF) \
					-major $(MAZEMAKER_VERSION_MAJOR) -minor $(MAZEMAKER_VERSION_MINOR) -micro $(MAZEMAKER_VERSION_MICRO) \
					-icon "$(SMDH_BUILD)" -banner "$(BANNER_BUILD)" \
					-DUNIQUE_ID=$(UNIQUE_ID) -DAPP_TITLE="$(TITLE)" \
					-DSAVEFILE_SIZE=$(SAVEFILE_SIZE)K -DROOTPATH=$(ROMFS)
#later: -logo meta/logo.bcma.lz -content "$(BUILD)/manual.cfa:1:1"

ROMFS_FILES 	:=	$(ROMFS_T3XFILES) $(ROMFS_MUSIC) $(ROMFS_MENUS) $(MENU_SHEETS) $(HIM)
PACKAGE_DEPS 	:= 	$(ROMFS_FILES) $(OUTPUT).elf $(APP_RSF) $(BANNER_BUILD) $(SMDH_BUILD) 

SUBMODULE_CHECK_FUNC	=	test -f $(file) || (echo "ERROR: Need to pull submodule $(file). Run: git submodule update --init --recursive"; exit 1);

ifeq ($(strip $(ICON)),)
	icons := $(wildcard *.png)
	ifneq (,$(findstring $(TARGET).png,$(icons)))
		export APP_ICON := $(TOPDIR)/$(TARGET).png
	else
		ifneq (,$(findstring icon.png,$(icons)))
			export APP_ICON := $(TOPDIR)/icon.png
		endif
	endif
else
	export APP_ICON := $(TOPDIR)/$(ICON)
endif

ifeq ($(strip $(NO_SMDH)),)
	export _3DSXFLAGS += --smdh=$(OUTPUT).smdh
endif

ifneq ($(ROMFS),)
	export _3DSXFLAGS += --romfs=$(CURDIR)/$(ROMFS)
endif

.PHONY: all clean debug checkmode submodule_libs_check submodule_release_tools_check cia cci full distclean designer

#---------------------------------------------------------------------------------
all: submodule_libs_check $(BUILD) $(OUTDIR) checkmode $(GFXBUILD) $(MUSICBUILD) $(DEPSDIR) $(T3XHFILES) $(MENUHFILES) $(ROMFS_FILES)
	@$(MAKE) --no-print-directory -C $(BUILD) -f $(CURDIR)/Makefile

#---------------------------------------------------------------------------------
# unoptimized build (-O0), easier to step through in a debugger
#---------------------------------------------------------------------------------
debug:
	@$(MAKE) --no-print-directory DEBUG=1 all

#---------------------------------------------------------------------------------
# drop the objects if the last build used the other DEBUG setting, so everything
# gets recompiled with the new flags instead of mixing the two
#---------------------------------------------------------------------------------
checkmode: $(BUILD)
	@if [ "$$(cat $(BUILD)/.buildmode 2>/dev/null)" != "$(DEBUG)" ]; then \
		echo "DEBUG=$(DEBUG), rebuilding ..."; \
		rm -f $(BUILD)/*.o $(BUILD)/*.d $(OUTPUT).elf; \
		echo $(DEBUG) > $(BUILD)/.buildmode; \
	fi

#============================================
#RomFS preparing rules
#============================================
#Make all of the music files into opus files, so they could be used in the future
$(MUSICBUILD)/%.opus: $(MUSIC)/%.wav | $(MUSICBUILD)
	@echo $(notdir $<)
	@$(FFMPEG) -y -loglevel error -i $< -ar 48000 -ac 2 -c:a libopus $@

#===========================================
#Venv Setup
#===========================================
#Install the venv and all of the dependancies
$(VENV_STAMP): $(TOOL_REQUIREMENTS)
	@echo "Setting up the Python venv for release tools"
	$(HOST_PYTHON) -m venv $(VENV)
	$(PYTHON) -m pip install --upgrade pip
	$(PYTHON) -m pip install -r $(TOOL_REQUIREMENTS)
#Remove devkit pro compiler flags for this line so that the library installs correctly.

	env -u CC -u CXX -u AS -u AR -u LD -u NM -u RANLIB -u STRIP -u OBJCOPY $(PYTHON) -m pip install ./compile_tools/bcmatools/nlzss3_src
	@touch $@

#=============================================
#Banner Creation Rules
#=============================================

#prepare the audio file for use, and ensure build exists as well
$(BANNER_AUDIO_BUILD): $(BANNER_AUDIO) | $(BUILD)
	@echo "Formatting banner audio..."
#set it's bitrate and sampling rate correctly
	@$(FFMPEG) -y -loglevel error -i $(BANNER_AUDIO) -ac 2 -ar 44100 -t 3 -c:a pcm_s16le $@

#prepare the model from the blender export
$(BANNER_MODEL_BUILD): $(BANNER_MODEL) $(PYCGFX) | $(BUILD) $(VENV_STAMP)
	@echo "Converting banner model"
	@$(PYTHON) $(PYCGFX) $(BANNER_MODEL) $@


# makes the banner for the cia and cci
#  updates when the audio or the image update
$(BANNER_BUILD): $(BANNER_AUDIO_BUILD) $(BANNER_SRC) | $(BUILD)
	@echo "Creating Banner..."
	@$(BANNERTOOL) makebanner $(BANNER_ARG) -a "$(BANNER_AUDIO_BUILD)" -o $@

#===========================================

# makes the smdh for the cia and cci
# updates only when the icon or makefile update
$(SMDH_BUILD): $(ICON) Makefile | $(BUILD)
	@echo "Creating smdh..."
	@$(BANNERTOOL) makesmdh -s "$(APP_TITLE)" -l "$(APP_DESCRIPTION)" -p "$(APP_AUTHOR)" -i "$(TOPDIR)/$(ICON)" -f $(BANNER_FLAGS) -o "$(SMDH_BUILD)"

#===========================================
#Rules to actually create packaged files
#===========================================

#wrapper for cia 
cia: all submodule_release_tools_check
	@$(MAKE) --no-print-directory $(OUTPUT).cia

# makes the project into a cia file
# does everything in all first 
$(OUTPUT).cia: $(PACKAGE_DEPS) | $(OUTDIR)
	@echo "Packaging $(TARGET).cia..."
	@$(MAKEROM) -f cia -o "$(OUTPUT).cia" -target t -exefslogo $(MAKEROM_ARGS)


cci: all submodule_release_tools_check
	@$(MAKE) --no-print-directory $(OUTPUT).cci

$(OUTPUT).cci: $(PACKAGE_DEPS) | $(OUTDIR)
	@echo "Packaging $(TARGET).cci..."
	@$(MAKEROM) -f cci -o $(OUTPUT).cci -target t -exefslogo $(MAKEROM_ARGS)


full: cia cci

#==========================
#Create the directories to put things into
#==========================
$(BUILD):
	@mkdir -p $@

ifneq ($(GFXBUILD),$(BUILD))
$(GFXBUILD):
	@mkdir -p $@
endif

ifneq ($(MUSICBUILD),$(BUILD))
$(MUSICBUILD):
	@mkdir -p $@
endif

ifneq ($(DEPSDIR),$(BUILD))
$(DEPSDIR):
	@mkdir -p $@
endif

$(OUTDIR):
	@mkdir -p $@

$(MENUBUILD) $(MENUGENDIR):
	@mkdir -p $@

#---------------------------------------------------------------------------------
clean:
	@echo clean ...
	@rm -fr $(BUILD) $(OUTDIR) $(MUSICBUILD) $(MENUBUILD)

#this cleans and also destroys the venv
distclean: clean
	rm -fr $(VENV)

submodule_libs_check:
#@echo "Submodule libs are $(SUBMODULE_LIBS)"
	@$(foreach file, $(SUBMODULE_LIBS), $(SUBMODULE_CHECK_FUNC) echo "Submodule exists - $(file)";)
	@$(foreach file, $(INSTALLED_LIBS), test -f $(file) || (echo "ERROR: $(file) missing. Run: make -C libs/liBeedle && make -C libs/liBeedle install"; exit 1);)

submodule_release_tools_check:
#@echo "Submodule compile tools are $(SUBMODULE_RELEASE_TOOLS)"
	@$(foreach file, $(SUBMODULE_RELEASE_TOOLS), $(SUBMODULE_CHECK_FUNC) echo "Submodule exists - $(file)";)

#---------------------------------------------------------------------------------
$(GFXBUILD)/%.t3x	$(BUILD)/%.h	:	%.t3s
#---------------------------------------------------------------------------------
	@echo $(notdir $<)
	@tex3ds -i $< -H $(BUILD)/$*.h -d $(DEPSDIR)/$*.d -o $(GFXBUILD)/$*.t3x

#---------------------------------------------------------------------------------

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
	PYSIDE_DESIGNER_PLUGINS="$$paths" PYTHONPATH="$$paths" MENU_GFX_DIR="$(CURDIR)/$(GRAPHICS)" \
		$(VENV)/bin/pyside6-designer



else

#---------------------------------------------------------------------------------
# main targets
#---------------------------------------------------------------------------------
$(OUTPUT).3dsx	:	$(OUTPUT).elf $(_3DSXDEPS)

$(OFILES_SOURCES) : $(HFILES)

$(OUTPUT).elf	:	$(OFILES)

#---------------------------------------------------------------------------------
# you need a rule like this for each extension you use as binary data
#---------------------------------------------------------------------------------
%.bin.o	%_bin.h :	%.bin
#---------------------------------------------------------------------------------
	@echo $(notdir $<)
	@$(bin2o)

#---------------------------------------------------------------------------------
.PRECIOUS	:	%.t3x %.shbin
#---------------------------------------------------------------------------------
%.t3x.o	%_t3x.h :	%.t3x
#---------------------------------------------------------------------------------
	$(SILENTMSG) $(notdir $<)
	$(bin2o)

#---------------------------------------------------------------------------------
%.shbin.o %_shbin.h : %.shbin
#---------------------------------------------------------------------------------
	$(SILENTMSG) $(notdir $<)
	$(bin2o)

-include $(DEPSDIR)/*.d

#---------------------------------------------------------------------------------------
endif
#---------------------------------------------------------------------------------------

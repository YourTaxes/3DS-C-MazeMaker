#Credit to all the contributers to the 3ds homebrew examples,
#This makefile is based a large amount on them (it is what I built off to start),
#and I learned a lot from their examples


#---------------------------------------------------------------------------------
.SUFFIXES:
#---------------------------------------------------------------------------------

ifeq ($(strip $(DEVKITARM)),)
$(error "Please set DEVKITARM in your environment. export DEVKITARM=<path to>devkitARM")
endif

TOPDIR ?= $(CURDIR)
include $(DEVKITARM)/3ds_rules
include $(TOPDIR)/version.env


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
APP_TITLE	:= 	Maze Maker 3DS
APP_AUTHOR	:= 	Finnegan McDevitt
APP_DESCRIPTION	:= 	Maze Maker 3DS: Make, Play, and Share Mazes
#the t3x files go into romfs rather than being linked into the executable, so the game
#loads them at runtime with C2D_SpriteSheetLoad("romfs:/gfx/<name>.t3x")
GFXBUILD	:=	$(ROMFS)/gfx
MUSIC		:= 	music
MUSICBUILD	:= 	$(ROMFS)/music


#==========================
#???
#==========================
HIM				:= $(ROMFS)/his_lines.egg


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

#empty all so that all is the first rule found 
all: 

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


include $(TOPDIR)/Menugen.mk
include $(TOPDIR)/Meta.mk
include $(TOPDIR)/Testing.mk



ROMFS_FILES 	:=	$(ROMFS_T3XFILES) $(ROMFS_MUSIC) $(ROMFS_MENUS) $(MENU_SHEETS) $(HIM)
PACKAGE_DEPS 	:= 	$(ROMFS_FILES) $(OUTPUT).elf $(APP_RSF) $(BANNER_BUILD) $(SMDH_BUILD) 

SUBMODULE_CHECK_FUNC	=	test -f $(file) || (echo "ERROR: Need to pull submodule $(file). Run: git submodule update --init --recursive"; exit 1);



ifeq ($(strip $(NO_SMDH)),)
	export _3DSXFLAGS += --smdh=$(OUTPUT).smdh
endif

ifneq ($(ROMFS),)
	export _3DSXFLAGS += --romfs=$(CURDIR)/$(ROMFS)
endif

.PHONY: all clean debug checkmode submodule_libs_check submodule_release_tools_check cia cci full distclean designer azahar azahar_check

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

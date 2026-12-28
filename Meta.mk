#makes the metadata related components of the project, like it's home menu presence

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
# AFTER THIS POINT, this could be edited, I can't stop you, but not recommended
#---------------------------------------------------------------------------------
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


#-------------------------------------------------------------------------------------
# MAKE RULES
#-------------------------------------------------------------------------------------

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



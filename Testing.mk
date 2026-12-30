
#holds the location of the azahar emulator I use for debugging
-include $(TOPDIR)/outsidedirectories.env

AZAHAR_PIPE	=	$(BUILD)/azahar.pipe

#RULES

#create the outsidedirectories.env for use below
# AZAHAR_BIN: the Azahar program, on macos, it is <appimage location>/Azahar.app/Contents/MacOs/azahar
# AZAHAR_LOG: the log file, it's location is where it says in settings. 
$(TOPDIR)/outsidedirectories.env:
	@printf 'AZAHAR_BIN := \nAZAHAR_LOG := \n' > $@
	@echo "made outsidedirectories.env: now set AZAHAR_BIN and AZAHAR_LOG in it to use make azahar"

#stops the run of make azahar if outsidedirectories isn't filled in
azahar_check:
#check for a bin file or app folder
	@case "$(AZAHAR_BIN)" in *.app|*.app/) test -d "$(AZAHAR_BIN)" ;; \
	*) test -n "$(AZAHAR_BIN)" && command -v "$(AZAHAR_BIN)" > /dev/null ;; \
	esac || \
		{ echo "azahar: set AZAHAR_BIN in outsidedirectories.env to the Azahar app on mac, or Azahar program elsewhere"; exit 1; }
#check for a log file
	@test -n "$(AZAHAR_LOG)" && test -d "$$(dirname "$(AZAHAR_LOG)")" || \
		{ echo "azahar: set AZAHAR_LOG in outsidedirectories.env to Azahar's log file"; exit 1; }


#runs the game in the instance of azahar in the outside directories.env
#also prints all debug statements to the terminal that this command is run in
#.app files are started with open
azahar: azahar_check cci 
#set up traps for updating the terminal
	@rm -f $(AZAHAR_PIPE); mkfifo $(AZAHAR_PIPE); \
	sed -n 's/.*OutputDebugString:[0-9]*: \(..*\)/\1/p' < $(AZAHAR_PIPE) & \
	tail -n 0 -F "$(AZAHAR_LOG)" > $(AZAHAR_PIPE) 2> /dev/null & follow=$$!; \
	trap 'kill $$follow 2> /dev/null; wait; rm -f $(AZAHAR_PIPE)' EXIT INT TERM; \
	case "$(AZAHAR_BIN)" in \
		*.app|*.app/) open -n -W -a "$(AZAHAR_BIN)" --args "$(OUTPUT).cci" ;; \
		*) "$(AZAHAR_BIN)" "$(OUTPUT).cci" > /dev/null 2>&1 ;; \
	esac; \
	sleep 1
#above 2 lines actually start the emulator
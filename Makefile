# Pascal Demo Makefile

# Compiler and flags
PC = ppcross8086
PCFLAGS = -Un -WmLarge -Cp80186
UNITPATHS = -Fu/usr/lib/fpc/3.2.2/units/msdos/8086-large/rtl/ \
            -Fu/usr/lib/fpc/3.2.2/units/msdos/8086-large/rtl-console/

# Source files
MAIN = DEMO.PAS

# Default target
all: DEMO

# Build the main program
DEMO: $(MAIN)
	$(PC) $(PCFLAGS) $(UNITPATHS) $(MAIN)

# Clean build artifacts
clean:
	rm -f *.a *.ppu *.exe

# Run the demo in dosbox
run: DEMO
	dosbox -conf dosbox.conf DEMO.exe

.PHONY: all clean run

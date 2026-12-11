# Volkor's Echelon trainer menu ("Gagaintro", 2001), built with a modern toolchain.
# Bare-metal Dreamcast binary: no KOS, no libc. See README.md.
#
#   make                          -> Trainer.bin (the menu) and TRlinker (the host linker)
#   make disc GINEXIT=path/to/GINEXIT.BIN
#                                 -> gagaintro_disc.bin: the menu of the released trainers
#                                    (../assets/Trainer_release.bin) linked by TRlinker with
#                                    the example texts, cheat and music of gagaintro.ini, and
#                                    GINEXIT.BIN as the "game" it starts on exit
#   make disc GINEXIT=... MENU=Trainer.bin
#                                 -> the same with the menu built from source (not yet run
#                                    on a console)
#
# Run make from this directory (src/). Default toolchain: DreamSDK / KOS sh-elf.
# Load address 0x8c010000 (1ST_READ.BIN).

CROSS   ?= sh-elf-
CC       = $(CROSS)gcc
AS       = $(CROSS)as
OBJCOPY  = $(CROSS)objcopy
HOSTCC  ?= gcc

# The 2001 code is K&R-era C: keep the old dialect and silence what newer GCC rejects.
# -fno-reorder-functions: GCC would put main() (.text.startup) before crt0's start
# at 0x8c010000, the entry point of the binary.
CFLAGS  ?= -ml -m4-single-only -mhitachi -O2 -std=gnu89 -fno-reorder-functions \
           -Wno-implicit-function-declaration -Wno-incompatible-pointer-types -Wno-int-conversion
ASFLAGS ?= -little
LDFLAGS ?= -ml -m4-single-only -nostdlib -nostartfiles -Wl,-Ttext,0x8c010000
LIBS    ?= -lgcc
HOSTCFLAGS ?= -std=gnu89 -w

MENU    ?= ../assets/Trainer_release.bin

OBJS = crt0.o fmath.o dc.o amiga.fnt.o maple.o memory.o affpal.o spu.o writechar.o \
       TR_install.o TR_reloc.o TRdatas.o

all: Trainer.bin TRlinker

%.o: %.s
	$(AS) $(ASFLAGS) -o $@ $<

%.o: %.c
	$(CC) $(CFLAGS) -c -o $@ $<

intro.o: intro.c maple.h TRdatas.h writechar.h logo_vmu.h LOGO_ECH.H JB.h
spu.o: spu.c s3mplay.h
TR_install.o: TR_install.c TRdatas.h CHUNK10.H handler.h

Trainer.elf: $(OBJS) intro.o
	$(CC) $(LDFLAGS) -o $@ $(OBJS) intro.o $(LIBS)

# The .stack section sits at 0x3FFFFF00: leave it out, or the binary is 1 GB.
Trainer.bin: Trainer.elf
	$(OBJCOPY) -R .stack -O binary $< $@

TRlinker: TRlinker.c minilzo.c TRdatas.h tetsuo2.h minilzo.h lzoconf.h
	$(HOSTCC) $(HOSTCFLAGS) -o $@ TRlinker.c minilzo.c

# TRlinker also writes gagaintro_disc.bin.lzo, the packed form its documentation
# recommends. The plain file is kept: the exit program stays readable in it, so a
# disc build can patch it (binhack's MSINFO hack).
disc: gagaintro_disc.bin

gagaintro_disc.bin: $(MENU) TRlinker gagaintro.ini description.txt f_chip07.s3m $(GINEXIT)
	@test -n "$(GINEXIT)" || { echo "GINEXIT=path/to/GINEXIT.BIN is required"; exit 1; }
	cp "$(MENU)" MENU.BIN
	cp "$(GINEXIT)" GINEXIT.BIN
	./TRlinker gagaintro.ini

clean:
	rm -f *.o *.elf Trainer.bin TRlinker TRlinker.exe MENU.BIN GINEXIT.BIN \
	      gagaintro_disc.bin gagaintro_disc.bin.lzo

.PHONY: all disc clean

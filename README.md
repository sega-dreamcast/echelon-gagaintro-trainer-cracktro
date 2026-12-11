# Gagaintro Trainer Cracktro (Echelon, Dreamcast)

The trainer menu written in 2001 by **Volkor** for the console cracking group **Echelon**, as seen
on their Dreamcast trainers (Giga Wing 2 +12, Skies of Arcadia +16, The Last Blade 2 +9...).
This repository builds it on its own, with the example texts and cheat of its sources.

The original sources come from the `gagaintro` folder of the
[DreamCastIntros](https://github.com/miniupnp/DreamCastIntros) repository. This is a bare-metal
program: no KallistiOS, no libc, linked directly at `0x8c010000`.

## How it works

The menu (`Trainer.bin`) is not run alone: `TRlinker`, a host tool, links it with a text file, an
S3M module, a list of cheats and the game's boot file, then LZO-packs the result (see
`src/Trainor_doc.txt`). The first screen shows the text, then the menu lists the cheats with a
scroll text below; leaving the menu installs the enabled cheats and starts the game.

`gagaintro.ini` keeps the example inputs of the sources: `description.txt` ("game Name (c) SEGA
+72 Trainer"), the `DTC yops!---` scroll text, `f_chip07.s3m` and one cheat, "Player 1 unlimited
life !!!". The "game" is an exit program given at build time, such as GinExit, which returns to a
Ginsu disc menu, or to the Dreamcast menu when there is none.

## What changed for a modern toolchain

- `TRlinker` wrote its `TR_datas` struct of pointers and longs with `fwrite`: built for a 64-bit
  host, every pointer took 8 bytes and the menu read garbage (wrong texts, wrong game address,
  then a reset). On the host side `TRdatas.h` now has fixed 32-bit fields, and `TRlinker.c` stores
  the addresses it computes as 32-bit values; the Dreamcast side keeps the original struct.
- `maple.s`: `shll r4,r5,16` is rejected by modern gas, now `mov r4,r5` / `shll16 r5`.
- The few files used from the `myintros` and `lzo` folders (`dc.*`, `fmath.*`, `minilzo.*`,
  `lzoconf.h`, `tetsuo2.h`) are copied into `src/`, and their `#include`s made local.
- `src/Makefile` is new: gnu89 dialect, `-fno-reorder-functions` (otherwise GCC puts `main()`
  before crt0's `start` at the load address), `TRlinker` built by the host compiler, and the
  `.stack` section left out of `Trainer.bin` (it sits at `0x3FFFFF00`).
- `TrainerGD.bin` (the "test" version, reading the GD-ROM) is not built. The host tools
  (`bin2c.c`, `bmp2vmulcd.c`, `seek.c`) are in `tools/`.

`assets/Trainer_release.bin` is the menu of the released trainers (cut from The Last Blade 2 +9,
August 2001), which is known to run on the console. `make disc` links it by default; the menu built
from source has not been run on a console yet.

## Build

Using [DreamSDK](https://www.dreamsdk.org/) (or any `sh-elf` toolchain and a host `gcc`), from the
project root:

```bash
./build.sh
./build.sh disc GINEXIT=path/to/GINEXIT.BIN
./build.sh disc GINEXIT=path/to/GINEXIT.BIN MENU=Trainer.bin
```

The first command makes `src/Trainer.bin` and `src/TRlinker`, the second `src/gagaintro_disc.bin`
(and its packed form, `gagaintro_disc.bin.lzo`) with the released menu, the third the same with the
menu built from source. `./clean.sh` removes the build outputs. Relative `GINEXIT` and `MENU` paths
are relative to `src/`.

## Disc

`cd_root/` holds the files of the selfboot disc: `IP.BIN` (bootstrap loading an unscrambled
`00GAGA.BIN`, with the Echelon license screen logo). The disc also gets a copy of `LICENSE`
and `00GAGA.BIN`, which is `gagaintro_disc.bin` patched by binhack for the disc's MSINFO.

## Credits

- **Volkor** (Echelon): code
- **Magician Lord**: code (intro)
- **JiBe** (Echelon): graphics
- **Xenon**, **rez**: music
- **Megan Potter**: AICA S3M player (credited as Dan Potter in the original notice)
- **Markus F.X.J. Oberhumer**: miniLZO

## License

Public domain (see `LICENSE`), except the S3M player (`LICENSE.s3mplay`) and miniLZO (GPL, see
`src/minilzo.c`).

# Loader for NACHTFALTER (ca65)
Everything is in `loader/`. All generated files (`ldinfo.inc`, `lddrv.bin`, chunks, NFDATENx.PRG) are written by `ldtool.py`.
## src/build.py (as it already does)
    chunks=ldtool.split(blob[1])                  # 0x8000-byte pieces, REU address 0xF30000+offset; or any [(bytes, 24-bit address)], 1..4 chunks, max 0x8000 each
    ldtool.make(chunks,'../loader/out')           # BEFORE assembling: writes ../loader/ldinfo.inc, lddrv.bin, out/NFDATA1.. and out/NFDATEN*.PRG
    assemble src/ldr.s (jmp ld_boot + .include "loader.s") linked to $C000 (about 2.5 KB, limit $1000), put it at $C000 in the PRG
    mkdisk.make('../nachtfalter.d64','../nf.prg',['../loader/out/NFDATA1',...])   # -> free blocks; NFSAVE needs some
Command line: `python3 mkdisk.py out.d64 nf.prg NFDATA1 NFDATA2 [-t TITLE] [-i INTERLEAVE] [-s SKEW]`.
Every change of the data changes LD_VER: always rebuild and ship PRG, D64 and NFDATEN together.
## main.s
The loader runs at $C000, so chunks may only use $4000-$BFFF. After saving $4000-$BFFF to the REU: `jsr $C000`, `bcs nodata`.
- ld_boot in: KERNAL zero page $90-$FF, vectors $0314-$0333 and page 2 still original. It sets $01=$37, CIAs ($FF84), $D031/$D030 itself.
- ld_boot out: C=0 data valid in the REU; C=1 failed. ld_err: 0 ok, 1 not found / no drive, 2 file found but wrong version or damaged.
  Registers undefined, SEI, CIA interrupts off, $01=$37, $D031=$8F, $D030=1. After C=0 the screen is off ($D011=$0B).
- destroys: $02-$1F, $FB-$FE, $4000-$BFFF, $E000-$E6FF, $FFFA/B (RAM), text screen $0400. Code runs once: the space can be reused afterwards.
- Main.s sets $D011=0 and $DC0D/$DD0D=$7F before the save: that is fine.
## Data files
NFDATAn = PRG, load address $4000, then the chunk bytes. File names on disk: NFDATA1..NFDATA4. NFSAVE is not touched by the loader.
NFDATEN.PRG (or NFDATEN1.PRG, NFDATEN2.PRG): start directly, copies its chunks to the REU, any order; the REU keeps them over a reset.
## Validity record: bank $F2:8000 + 16*n for chunk n
    0-3 "NFDT"   4-5 version (LD_VER, crc of all chunks)   6-7 length   8-9 checksum   10-12 REU address   13-15 zero
Valid = record equals the one in ldinfo.inc AND the checksum recomputed over the REU contents matches (about 0.1 s at 48 MHz).
Consequence: the program must never write to the chunk areas or to $F2:8000-$803F.
## Checksum
    def cksum(d):
        a,c=0x4E,0x46
        for b in d: a=(a+b)&255; c=(c+a)&255
        return a|c<<8
## Size, speed, tests (test/)
2525 bytes at $C000 incl. 256 bytes drive code (over the 1.5 KB target), free again after the start; nothing stays resident.
Interleave: data 6 with skew 15 (needs the turbo for decoding between two sectors), main program 10 (KERNAL LOAD). Measured numbers: 32 KB chunk,
c64-ready drive emulation at 1 MHz, decoding included: 1.5 KB/s (interleave 6), 2.4 KB/s (interleave 9, `-i 9 -s 14`). With decoding left out, i.e. the limit
of drive + bus that a 48 MHz CPU should come close to: 3.7 KB/s. NOT yet measured on a real Ultimate 64.
test/t2.py speed + memory compare, t5.py missing/damaged file and KERNAL path, t6.py sample window, damaged blocks, foreign drive ROM, reu.py REU logic + NFDATEN.
Known limit: if the drive CPU crashes completely, the KERNAL fallback can hang (reset needed).

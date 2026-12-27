# NACHTFALTER ULTIMATE
# cc65 im PATH oder: make CC65_BIN=/pfad/zu/cc65/bin
export CC65_BIN
CC ?= gcc
PY ?= python3

.PHONY: all game audio levels gfx test clean
all: game

src/pk2: src/pk2.c
	$(CC) -O2 -o $@ $< -lm

src/pk: src/pk.c
	$(CC) -O2 -o $@ $<

emu/u64: emu/u64.c
	$(CC) -O3 -o $@ $< -lm

game: src/pk src/pk2
	$(PY) src/build.py

# Quellen neu erzeugen (nur noetig, wenn man Musik, Level oder Grafik aendert)
audio:
	sh audio/work/mk.sh
levels:
	cd world && $(PY) levels.py
gfx:
	cd gfx && $(PY) gfx.py && $(PY) spr2.py && $(PY) lampen.py && $(PY) loadpic.py

# braucht C64-ROMs, siehe emu/README.md
test: emu/u64
	$(PY) tests/test_code.py
	$(PY) tests/test_spawn.py
	$(PY) tests/test_daten.py
	$(PY) tests/test_boot.py
	$(PY) tests/test_boss.py
	$(PY) tests/test_level.py

clean:
	git clean -fdX

# NACHTFALTER ULTIMATE - our own original C64 game (a glowing moth flies through a dark world), new engine for the Ultimate 64
Target: Ultimate 64, PAL 50 Hz, CPU 48 MHz ($D031=$8F: speed index 15 + badline timing off), 16 MB REU ($DF00-$DF0A, DMA stays at ~1 byte per 1 MHz cycle),
SID 1 at $D400 (left), SID 2 at $D420 (right). All I/O accesses ($D000-$DFFF) take a full 1 MHz bus cycle. All content must be original.
Tools: ca65 + ld65 (cc65). Python3, numpy, pillow, gcc, ffmpeg. Old 1 MHz game for reference: gfx/old_gfx.py, src/old_game.s, audio/old_snd.py.
Game: shoot'em up scrolling right, 4 nights (dusk forest, frost peaks, poison swamp, ember dawn), each with a boss (spider ARACHNA, bat NOKTUR, owl STRIX, shadow moth UMBRA).
New: everything is dark, the moth's light reveals the world cell by cell (dynamic lighting), hundreds of particles, TIME REWIND with the REU
(the complete state incl. music is stored every frame and can run backwards) and a time echo (your undone self fights beside you).
## Memory ($01=$35 at run time)
 $0801-$3FFF code | $4000 screen A, $4400-$5FFF sprites (112, pointers 16-127), $6000 bitmap A | $8000-$BFFF current stage graphics | $C000 screen B, $C400-$DFFF sprite copy, $E000 bitmap B
## Display: multicolour bitmap, double buffered, 40x25 cells. Rows 0-1 HUD | 2-8 sky (static) | 9-13 mountains (slow) | 14-19 forest (medium) | 20-24 ground (fast).
 Each band has its own hardware x-scroll; $D021 and $D016 can change on every raster line.

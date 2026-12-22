# ov_boss.bin - DIE LEERE (final boss overlay, 9856 bytes at $8000, ~7.3 KB packed, uses all of $8000-$BFFF at run time)
Entries: $8000 init | $8003 draw | $8006 logic | $8009 hit (X = shot object, kept; C=1 = remove the shot) | $800C touch (C=1 = deadly)
Uses zero page $D0-$EF, state $C6C0-$C6FF (+0 energy, +1 finished, +4 phase 0-3, +26 collapse counter 0-250).

## Integration rules (important)
1. BUILD ORDER: the module contains absolute engine addresses. After every change of main.s/play.in:
   build main (writes src/mainlab.inc) -> `python3 boss/build.py real` (writes boss/ov_boss.bin) -> pack again.
   `python3 boss/build.py` without argument builds the stand-alone test (test.prg) instead.
2. Load the module FRESH from the REU before every init: buffers overwrite the init code. Never call $8000 twice on one load.
3. The first raster IRQ of a frame must be at line 50, not 30: in irqb `lda #30 / sta ln / sta $d012` -> `lda #50`.
   Reason: draw ends as late as line 307, then the REU save (32 lines) can cover line 30. The kernel would then miss
   its line, lose the whole frame (hires garbage) and fall to 25 fps. This was seen in the test harness.
4. L21/L16 lines 67-250 belong to the module (laser glow, heat shimmer): `raster` must not write them, sc2 = 0.
   Normal $D016 value is $14 (shifted 4 hires pixels); add 4 to sprite x if you want exact alignment.
5. Do not run sky/bands/ambient/lights/colors. Rows 2-24 of screen and colour RAM belong to the module (pair 11 = yellow).
6. Order per frame: draw, then HUD/messages/particles/shots, then logic. draw waits for the beam itself (starts at line 75).
7. logic needs efire, dir16, sfx, spray, random. Only 7 bullet slots (20-26) exist; more slots make the attacks denser.
8. In the suction phase logic moves oX (max 120) and oY itself.

## Fight
1 (255-192) aimed fans of 3 | 2 (191-128) eye spiral, whipping tentacles whose tips shoot | 3 (127-64) suction + fans of 5, shimmer
4 (63-1) darkness, laser sweep: thin warning line for 48 frames, then 118 frames of beam moving 1 line per frame.
Weak point: iris while the lid is open. Tips: 5 hits, tentacle is cut off and grows back after about 20 s.
Shots pass through the body in front of the eye and vanish behind its centre.

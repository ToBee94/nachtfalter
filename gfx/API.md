# GFX API (formats are stable; contents may still get prettier)
`python3 gfx.py` writes everything, `python3 preview.py` renders pv_*.png from the exported binaries only.

## stage1..4.bin, title.bin (load $8000, 16384 bytes)
| addr | size | content |
|---|---|---|
| $8000 | 2048 | map low bytes, 16 rows x 128 columns, row-major, stride 128 |
| $8800 | 2048 | map high bytes |
| $9000 | 9728 | up to 1216 unique 8-byte cells, cell 0 ($9000) = empty |
| $B600 | 2240 | static sky bitmap 40x7 cells, cell-row-major |
| $BEC0 | 1+3*n | light emitters: n (<=32), then n * (column 0-127, map row 5-15, strength 2-4): windows, lanterns, glowing fungi, lava |
| $BF30 | 1+2*n | stars: n (<=24), then n * (x 0-159 multicolour px, y 0-55) for twinkling (all are bit pair 11 in the sky) |

Map rows 0-4 mountains, 5-10 forest, 11-15 ground. Wraps after 128 columns.
Bit pairs: 01 = screen RAM high nibble, 10 = screen RAM low nibble, 11 = colour RAM, 00 = $D021.
* mountains: 00 st_grad, 01/10/11 = st_mtn+0/+1/+2 (unlit)
* forest: 00 = $D021 = st_mtn+0, 01 fbody, 10 fedge, 11 fglow (by light level)
* ground: 01 gbody, 10 gbg (always identical to fbody, so the seam is invisible), 11 gglow; 00 never used
* sky: 00 st_grad, 01/10/11 = st_sky+0/+1/+2

## colours.inc
Index stage 0-3, title = 4. `st_grad` 5*112 (raster lines 67-178; the last 16 = lines 163-178 are already st_mtn+0),
`st_sky` 5*3, `st_mtn` 5*3, `st_fbody st_fedge st_fglow st_gbody st_gbg st_gglow` 5*8 each (level 0 dark .. 7 beside the light).
`logo_c01 logo_c10 logo_c11`: 7 bytes each, one colour per logo cell row. `spr_col`: suggested sprite colours, same order as the P_ names in gfx.inc (see comments there).

## sprites.bin (112*64, load at $4400 / $C400), gfx.inc
$D025 = 0 (pair 01), $D026 = 1 (pair 11), own colour = pair 10. `P_x = 16+index`, `N_x` = frames.
MOTH 8 (0-3 wings level, 4-7 tilted/climbing; play 0,1,2,3), GNAT 2, BAT 4, WASP 2, WISP 3 (0,1,2,1), BEET 2, GLOW 2 (firefly), THIEF 2, EYEB 2, EXPL 6,
ORB **3 frames only** (play 0,1,2,1 = the 4 steps; a 4th would be the 113th sprite), EYE 4 (open..closed).
Bosses SPID KBAT OWL DARK: 3 frames x 6 sprites, frame f at P+6*f, order: top left, middle, right, bottom left, middle, right (72x42).
Enemies face left.

## logo.bin: 40x7 cells multicolour, 2240 bytes, cell-row-major, 00 = transparent (gradient)
## font.bin: 64 glyphs * 8 bytes, index = ASCII - 32 ($20-$5F). `[ \ ]` = AE OE UE umlauts, `^` = up arrow, `@` = little moth, `_` = solid block.
Every pixel is a 11 pair (3x7 multicolour px). AND with $55 / $AA to get colour 01 / 10.
## fontw.bin: same 64 glyphs, two cells wide (16 bytes: left cell 8, right cell 8), 5x7 px, for headlines.
## hud.bin: multicolour cells, see H_ constants in gfx.inc
H_LIFE 2 cells, H_LIFE0 2 cells (lost), H_BAR 5 cells (0..4 of 4 px filled), H_BARL / H_BARR end caps, H_REW 2 cells (rewind <<), H_ECHO 2 cells, H_SUN 1 (light symbol), H_ORB 1.
Pairs: 01 dark, 10 main, 11 bright.

## map.bin (10000 bytes), map.inc: overworld with 20 nodes
8000 bytes bitmap (cell-row-major), 1000 bytes screen RAM, 1000 bytes colour RAM, $D021 = 0. Rows 0-1 and 23-24 are empty.
Nodes 0-4 dusk forest, 5-9 frost peaks, 10-14 poison swamp, 15-19 ember land; 4, 9, 14, 19 are boss lairs (skull nodes; web, ice cave, dead owl tree, dark temple).
`map_x map_y`: sprite position (x2, Y) as requested. A node is centred on a cell CORNER: `map_cx map_cy` = TOP LEFT cell of its 2x2 block (recolour cx, cx+1 / cy, cy+1).
Inside these 4 cells pair 11 belongs only to the node, colour RAM there is 1 at the start. Path dots are pair 11 too, colour 7.

## Packed size
`python3 packsize.py` measures. stage1-4 + title: about 24 KB with deflate-class packing (bit-coded LZ), but about 34 KB with src/pack.py (byte tokens, 16-bit offsets).
The number of cells per stage is limited by LIM in gfx.py (now about 430 of 1216): higher = finer picture, bigger file.
`python3 check.py` verifies all promises of this file on the binaries. `python3 gfx.py map` rebuilds only the map.

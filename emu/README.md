# u64 - Ultimate 64 emulator for automated tests
Build: `gcc -O3 -march=native -o u64 u64.c -lm`   ROMs: `../roms` (relative to the binary)

`./u64 game.prg FRAMES [options]` boots the real ROMs, injects the PRG and types RUN (SYS if the load address is not $0801).
Frame 0 contains the moment RUN is executed. Frame N runs from raster line 0 to 311; screenshots and dumps are taken at its end, input and pokes apply at its start.

    -o prefix            screenshots become prefix_FRAME.ppm (384x272; raster 16..287, sprite x -8..375; the 320x200 picture starts at 32,35)
    -s f1,f2,...         screenshots at these frames
    -e every start       a screenshot every N frames from frame START
    -i input.txt         lines `frame token+token`, held until the next line: up down left right fire (port 2), j1:up ... (port 1), key:NAME, none
                         key names: A-Z 0-9 SPACE RETURN DEL F1 F3 F5 F7 CRSRLR CRSRUD LSHIFT RSHIFT CTRL COMMODORE RUNSTOP HOME PLUS MINUS
                         PERIOD COMMA COLON SEMICOLON AT ASTERISK EQUAL SLASH POUND ARROWUP ARROWLEFT; `#` starts a comment
    -w out.wav           48 kHz stereo, SID $D400 left, SID $D420 right
    -m addr:len@frame    hex dump of RAM (addr hex, len decimal); reu:addr..., col:0 (colour RAM), vic:0 (VIC registers)
    -poke f:addr=val,..  RAM writes (hex) at the start of frame f (writes RAM, not I/O)
    -prof labels.lbl     time per label, and per-frame 1 MHz cycles outside the label `idle`
                         (VICE label file; time goes to the nearest label at or below the PC)
    -sid regs.txt        SID write log: frame, absolute 1 MHz cycle, sid 0/1, register, value
    -noreu               no REU;   -brk  execute BRK instead of stopping
Repeat -m and -poke as often as needed. Exit code 3 after BRK/JAM (with a trace of the last 32 PCs). Writes to unmapped I/O print a WARN.

## Timing model
CPU speed from $D031 bits 0-3; each I/O access waits for the next 1 MHz cycle and uses all of it, including dummy accesses
(`sta $d000,x` = 2 I/O cycles, `inc $d019` = 3). $D031 bit 7 = 1: no badline or sprite stalls. REU: 1 bus cycle per byte, swap 2.
A VIC register write in cycle n is visible from the 8 pixels of cycle n+1 (cycle 17 = sprite x 24..31).

## Known inaccuracies
Colour/mode changes snap to 8-pixel cells (the real chip is up to 1 pixel off, no grey dots). CIA timer start delay is approximate (+-1 cycle), TOD has no
alarm, no serial shift register, light pen or IEC. SID: 8580-like, combined waveforms are a plain AND, no $D418 sample playback offset.
$D031 always works (on the real machine the U64 turbo registers must be enabled in the menu). Turbo speed is ideal: no extra memory wait states.
IRQ latency in turbo mode is that of an ideal 6510.
Test programs: `test/*.s` (built with test/t.cfg and cc65).

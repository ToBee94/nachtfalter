# WORLD API: Oberwelt, Level, Spielstand

## Bauen
`python3 build.py [main.lbl]` erzeugt `ov_map.bin`. Es liest Adressen aus `src/main.lbl` und `src/aulab.inc`: nach JEDEM Linken von main neu aufrufen und danach neu packen,
sonst springt das Modul ins Leere (Reihenfolge wie in test/mk.sh). Module samt Puffern belegen $8000-$BFFF ganz.
`python3 levels.py` erzeugt `levels.bin`, `levels.inc`, `names.inc` und druckt die Zeitkurve.
Dateien: world.s (Modul), disk.s + code.s, menu.s (Teile des Moduls), save.s (resident, in main einbinden), test/ (Pruefprogramme).

## levels.bin: 21 Plaetze zu je 256 Bytes (0-19 Level, 20 = Anflug zum Endkampf)
Platz n liegt bei n*256; ins REU legen und nach Auswahl eine Seite an eine feste RAM-Seite holen (`lvl`, seitenbuendig oder nicht).
| Byte | LV_ | Inhalt |
|---|---|---|
| 0 | WORLD | 0-3, Grafiksatz = stage (nie aus level/5 ableiten, Platz 20 hat Welt 3) |
| 1 | SONG | 2-5 |
| 2 | SPEED | Scrolltempo, 16 = normal: bS = speeds*SPEED/16 |
| 3 | FLAGS | 1 LF_BOSS Boss am Ende, 2 LF_BONUS Traumlevel, 4 LF_TIME Zeitlimit, 8 LF_FINAL Endkampf |
| 4 | EVENT | siehe unten |
| 5 / 6 | EVSTART / EVLEN | Beginn / Dauer in Sekunden (0/0 = ganzes Level) |
| 7 | EVPAR | Staerke 1-4 |
| 8 | PAL | Farbvariante 0-3 (0 Original, 1 kuehler, 2 blasser, 3 gluehend) |
| 9 | LIMIT | Zeitlimit in Sekunden, 0 = keins |
| 10 | LIGHT | Startlicht 0-32 |
| 11 | HP | Zuschlag auf die Lebenspunkte (statt loopN) |
| 12 | FIRE | Schussabstand, 16 = normal, kleiner = aggressiver |
| 13 | ORBS | so viele Lichtkugeln fuer Stern 2 (75 % der Gluehkaefer) |
| 14 | WAVES | Anzahl Wellen |
| 15 | WOFS | Offset der ersten Welle = 56 |
| 16-55 | NAME | 40 Zeichen, zentriert, direkt fuer setmsg/textat (ohne $ff) |
| 56.. | WAVE | Wellen: Typ, Anzahl, Abstand (Bilder), y, dy je Gegner, Pause (x2 Bilder); Ende $ff |

Wellenformat = play.in, nur `waves` durch `lvl` ersetzen und wtp mit 56 beginnen. KEIN gespiegelter zweiter Durchlauf (wPass gleich auf 1 setzen):
die Laengen (66-96 s) gelten fuer einen Durchlauf, die Spiegelung steckt schon in den Daten.
Sterne-Vorschlag: 1 = geschafft, 2 = ORBS erreicht, 3 = zusaetzlich ohne Treffer. Boss: mit `bossini`, wenn das Feld leer ist.

### Ereignisse (EV_)
1 DARK Finsternis: Lichtradius um EVPAR Zellen kleiner, Emitter aus | 2 STORM Sturm: Wetter x EVPAR, Falter driftet alle 8/EVPAR Bilder nach links, Sicht -2
3 SWARM Schwarm: wo moeglich mehr Objektplaetze (20 statt 10), sonst wartet der Spawner von selbst | 4 THIEVES: alle 4 s zusaetzlich ein Lichtdieb (Typ 6) aus zufaelliger Hoehe
5 TIME: jede Lichtkugel gibt EVPAR Sekunden | 6 DREAM: Typ 5 erscheint direkt als Lichtkugel (oT=5, oU=-1, driftend), keine Gegner, kein Schaden
7 GUST Boeen: alle 4 s fuer 1 s Gegner- und Scrolltempo x EVPAR

## Weltkarte (ov_map.bin, $8000)
Vorher: `off`, `clrobj`, ttl=2, nolit=1, Modul nach $8000 entpacken. Das Modul nutzt NICHT `frame`, sondern eine eigene Bildschleife (vb, input, au_tick);
der Raster-IRQ laeuft weiter, die Tabellen L21/L16 und bL1/bL2/evN setzt es selbst. Es schaltet den Schirm selbst ein und am Ende wieder aus.
* `jsr $8000` map_run -> A = 0-20 gewaehltes Level (20 = Endkampf), auch in svNode
* `jsr $8003` map_menu -> wie map_run, beginnt aber mit offenem Menue (SPIELEN, SPEICHERN, LADEN, CODE EINGEBEN), z.B. vom Titel aus
Danach: clrobj, Levelgrafik laden, colset, hudcol, hudstat, speeds. Zerstoert: $0300-$07FF (Farbtabellen), $4000-$43FF, $6000-$7FFF, Farb-RAM, lit, pXl-pL, L21 (0), L16 ($10), $D0-$EF, t0-t7, sp0-sp3.
Musik startet das Modul nicht, das macht der Aufrufer (Lied 1).
Tasten: Richtungen fliegen, Feuer startet, F1 oder Hoch+Feuer = Menue.

## Spielstand: save.s (resident)
`.include "save.s"` im CODE-Segment; 32 Byte `svb` liegen im Code (kein BSS, ueberlebt clrobj).
1. GANZ am Anfang, direkt nach `probe` ($01 noch $37, vor `lda #$35 / sta 1` und vor jedem Schreiben nach $02-$07FF): `jsr sv_keep`
   (sichert Seite $00-$07 nach REU $F1:0000; ohne das ist kein Diskettenzugriff moeglich). Bank $F1:0000-$0FFF gehoert danach dem Spielstand.
2. Nach dem Loeschen des RAM, vor `intro`: `jsr sv_boot` (holt $F2:0000; ungueltig -> neuer Stand).
   Danach hisc aus svHi uebernehmen: `ldx #2 / lda svHi,x / sta hisc,x`.
3. Level geschafft: `ldx level / lda sterne (0-3) / jsr sv_done` (behaelt den besseren Wert, schreibt ins REU).
4. Neuer Rekord: `jsr sv_hi` (vergleicht score mit svHi, uebernimmt, sichert). Optionen: svOpt aendern, dann `jsr sv_store`.
svb: Kennung "NFU1", svF 21 Byte (Bit 7 geschafft, Bit 0-1 Sterne), svHi 3 Byte BCD, svOpt 1, svNode 1, Pruefsumme 2.

## Diskette
Datei NFSAVE (PRG, 32 Byte = svb). Sichern: NFNEW schreiben, zuruecklesen, vergleichen, erst dann NFSAVE loeschen und umbenennen; Laden nimmt notfalls NFNEW.
Laufwerk = $BA vom Start (8-11), sonst 8. Waehrenddessen: IRQ aus, $D031=0, $D030=0, $01=$36, Startseiten 0-3 aktiv; Spielseiten liegen in $F1:0800.
Haenger faengt ein CIA2-Wachhund (25 s) oder RESTORE ab. Danach setzt das Modul $D031=$8F, $D030=1, $DC02/03, Raster-IRQ selbst.
Code: 12 Zeichen = Sterne und Geschafft-Flags aller 21 Plaetze + 12 Bit Pruefsumme; Rekord und Optionen passen nicht hinein. Eingabe verbessert nur, loescht nie.

## Tests
test/mk.sh snap (Abzug von src bauen), test/codetest.py (Code-Rundlauf), test/dtest.sh (Diskettenteil mit echter Laufwerks-Emulation, 1 MHz, ohne REU)

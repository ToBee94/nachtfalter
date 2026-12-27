# Nachtfalter Ultimate 🦋

Ein Shoot'em up für das **Ultimate 64**: 48 MHz, 16 MB REU und zwei SIDs, geschrieben in 6502-Assembler.
Ein kleiner Nachtfalter sucht die Scherben des zerbrochenen Mondes.

## Was drinsteckt

- 87 Level in 16 Welten mit je vier bis acht Leveln, 16 Bosse und ein großes Finale
- Scrollende Weltkarte: Der Falter fliegt durch die echte Landschaft jeder Welt, von Laterne zu Laterne
- Engpässe: Felstore, wandernde Tore und lange Tunnel, die von Welt zu Welt enger werden
- Gegner kommen von rechts, oben und unten, aber nie im linken Drittel
- 14 Gegner- und Hindernistypen, dazu Minibosse in jeder Welt
- **Zeit zurückdrehen**: Der Spielzustand liegt Bild für Bild im REU
- **Zeit-Echo**: Das frühere Ich kämpft neben dir mit
- Echtzeit-Beleuchtung, Parallaxe im Multicolour-Bitmap, Sprite-Multiplexer, Partikel
- Sieben Powerups, vierzehn Musikstücke in Stereo, Spielstand auf Diskette oder als Code

## Starten

Einstellungen am Ultimate 64 (F2):

| Einstellung | Wert |
|---|---|
| RAM Expansion Unit | Enabled |
| REU Size | 16 MB |
| Turbo Control | U64 Turbo Registers |
| SID 1 / SID 2 | `$D400` / `$D420` |
| Bild | PAL |

Nacheinander starten: `NFDATEN1.prg`, `NFDATEN2.prg`, `NFDATEN3.prg`, `Nachtfalter_Ultimate.prg`.
Die Daten bleiben bis zum Ausschalten im REU. 

Bequemer: `Nachtfalter_Ultimate.d64` in Laufwerk 8 einhängen und nur `Nachtfalter_Ultimate.prg` starten, oder ganz von Diskette mit `LOAD"*",8,1` und `RUN`.
Dann erscheint das Ladebild: Der Falter fliegt durchs Bild und bringt das Licht zurück.

**Nach jedem neuen Build alle NFDATEN-Dateien neu starten**, sonst passen Daten und Programm nicht zusammen.

## Welten

| | | | |
|---|---|---|---|
| 1 Dämmerwald | 5 Versunkene Stadt | 9 Sternenwiese | 13 Tiefsee |
| 2 Frostgipfel | 6 Uhrwerkstadt | 10 Nordlicht | 14 Nachtschicht |
| 3 Giftsumpf | 7 Blutmond | 11 Pilzgrotte | 15 Kristallhöhle |
| 4 Letzte Glut | 8 Spiegelreich | 12 Vulkanherz | 16 Wolkenschloss, danach der Endkampf |

Auf der Karte: links und rechts zur nächsten Laterne, über die letzte Laterne hinaus in die nächste Welt. Feuer startet das Level.

## Spielstand

Speichern und Laden auf Diskette oder als Code im Kartenmenü. Der Code hat 9 Zeichen und enthält Level und Rekord. Die Sterne stehen nur im Spielstand auf Diskette.
Codes und Diskettenstände aus älteren Versionen werden weiter angenommen.

## Steuerung

| | Joystick (Port 2) | Tastatur |
|---|---|---|
| Fliegen | Richtungen | W A S D |
| Schießen | Feuer | J |
| Lichtnova bei vollem Licht | Leertaste | K oder Leertaste |
| Zeit zurückdrehen | L | L |
| Kartenmenü | Hoch + Feuer | F1 |

## Powerups

Etwa jeder achte Abschuss lässt eine Kapsel fallen. In Bosskämpfen fliegt Nachschub von rechts ein.

| Kapsel | Wirkung |
|---|---|
| Z | Zielsucher: Schüsse lenken nach, etwa 20 s |
| D | Zwei Drohnen schießen mit, etwa 20 s |
| T | Zeitlupe für alle Gegner, etwa 20 s |
| M | Salvenfeuer: zwei Schüsse mehr und höhere Feuerrate, etwa 20 s |
| S | Lichtschild: hält drei Treffer aus |
| B | Lichtblitz: räumt den Bildschirm |
| L | Extraleben und volle Zeitleiste |

## Sprachen

Alle Texte stehen in `src/lang.py`, je Eintrag fünf Fassungen. Die Längen werden beim Bauen geprüft.
Das Spiel entpackt die gewählte Sprache ins REU und lädt je Programmteil nur seinen Textblock.

## Bauen

Benötigt: [cc65](https://cc65.github.io) (ca65, ld65), gcc, make, Python 3.

```sh
make                              # Ergebnis in dist/
make CC65_BIN=/pfad/zu/cc65/bin   # falls cc65 nicht im PATH liegt
```

## Testen

```sh
C64_ROMS=/pfad/zu/roms make test
```

Der Emulator in `emu/` braucht die C64-ROMs (`basic-901226-01.bin`, `kernal-901227-03.bin`, `chargen-901225-01.bin`).
Sie sind urheberrechtlich geschützt und deshalb nicht enthalten. Die Tests prüfen, dass Gegner von rechts einfliegen und an der richtigen Stelle gezeichnet werden, dass alle Bosse und der Endkampf besiegbar sind und dass Codes und alte Spielstände stimmen (dafür `pip install py65`).

## Aufbau

| Ordner | Inhalt |
|---|---|
| `src/` | Engine (`main.s`), Spiellogik (`play.in`), Intro, Packer, Build |
| `src/ext.in` | Zusatzmodul: Wellen, Gegner, Minibosse, Bosse |
| `world/` | Weltkarte (`karte.s`), Menü (`world.s`), Level, Spielstand |
| `boss/` | Endkampf |
| `audio/` | Musik und Effekte, Quellen in `audio/work/` |
| `gfx/` | Grafik samt Generatoren |
| `loader/` | Schnelllader mit animiertem Ladebild und Disketten-Erzeugung |
| `emu/` | Ultimate-64-Emulator für die Tests |
| `docs/` | Technische Beschreibung |

`src/play.s` wird aus `play.in` und Teilen von `old_game.s` erzeugt (`mkplay.py`), also immer `play.in` ändern. Dasselbe gilt für `ext.s` und `ext.in`.

## Bekannte Grenzen

- Nur für PAL (50 Hz)
- Im Endkampf sinkt die Bildrate in dichten Phasen kurz
- Der Endkampf liegt seit 2.0 am Ende von Welt 16. Wer ihn schon geschafft hatte, spielt ihn dort neu
- In sehr vollen Momenten sinkt die Bildrate kurz
- Schnelllader und Speichern auf Diskette sind bisher nicht auf echter Hardware bestätigt

⚠️ Das Spiel blitzt und flackert. Vorsicht bei Fotosensibilität.

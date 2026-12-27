#!/usr/bin/env python3
"""Leveldaten -> levels.bin (41 Plaetze zu 256 Bytes: 0-19 erste Karte, 20-39 zweite Karte, 40 Endkampf), levels.inc, names.inc"""
import os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
GNAT,BAT,WASP,WISP,BEET,GLOW,THIEF,EYEB,SPIN,DRAG,SPOR,MORT,DORN,FELS=range(14)
NONE,DARK,STORM,SWARM,THIEVES,TIME,DREAM,GUST=range(8)
BOSS,FBONUS,FTIME,FFINAL,FMIRROR,FMINI=1,2,4,8,16,32
WORLDS=["DAEMMERWALD","FROSTGIPFEL","GIFTSUMPF","LETZTE GLUT"]
L=[]
def lv(name,waves,world=None,ev=(NONE,0,0,0),speed=16,pal=0,limit=0,light=8,hp=0,fire=16,flags=0,song=None):
    L.append(dict(name=name,w=waves,world=len(L)//5 if world is None else world,ev=ev,speed=speed,pal=pal,limit=limit,light=light,hp=hp,fire=fire,flags=flags,song=song))
def boden(n,p=60): return (DORN,n,1,220,-20,p)
def decke(n,p=60): return (DORN,n,1,80,20,p)
# Welle: Typ, Anzahl, Abstand (Bilder), y (66-228), dy je Gegner, Pause danach (x2 Bilder)
# ================= Welt 1: Daemmerwald - Grundlagen, viel Luft
lv("ERSTES LICHT",[ # Idee: ruhiger Einstieg, jede Welle eine neue Hoehe, viel Licht
 (GLOW,1,10,140,0,90),(GNAT,3,30,110,0,90),(GNAT,3,30,170,0,80),(GLOW,2,40,120,50,80),(GNAT,5,20,100,20,90),
 (BAT,2,40,120,50,100),(GLOW,1,10,150,0,60),(GNAT,6,16,190,-16,90),(BAT,3,34,100,40,90),(GLOW,2,30,170,-50,70),
 (GNAT,8,14,90,14,90),(BAT,4,30,190,-30,100),(GLOW,2,30,110,60,60),(GNAT,10,12,140,0,60)],speed=14,light=16,fire=24)
lv("FLUESTERNDE FARNE",[ # Idee: Zange - Muecken immer abwechselnd oben/unten, Mitte ist der Weg
 (GNAT,4,16,84,0,20),(GNAT,4,16,204,0,70),(GLOW,1,10,144,0,40),(GNAT,5,14,90,8,16),(GNAT,5,14,200,-8,80),
 (WASP,2,40,110,70,90),(GLOW,2,30,130,30,60),(GNAT,6,12,84,10,10),(GNAT,6,12,206,-10,80),(BAT,4,26,144,0,80),
 (WASP,3,30,90,54,90),(GLOW,2,30,100,80,50),(GNAT,8,10,84,4,6),(GNAT,8,10,210,-4,70),(BAT,3,30,84,56,60),
 (WASP,4,24,190,-32,90),(GLOW,1,10,144,0,40),(GNAT,12,8,88,10,60)],speed=16,light=12,fire=22)
lv("DER HOHLE BAUM",[ # Idee: Kaeferpanzer als wandernde Mauern, dazwischen Muecken; kurze Finsternis im Stamm
 (BEET,1,10,144,0,70),(GLOW,2,24,110,60,50),(GNAT,6,14,100,16,60),(BEET,2,60,100,80,90),(BAT,4,24,190,-30,50),
 (GLOW,3,30,120,24,70),(GNAT,9,9,144,0,50),(BEET,2,20,96,96,100),(WASP,3,30,144,0,70),(GLOW,2,20,90,100,40),
 (BAT,5,20,90,22,60),(BEET,3,44,90,50,110),(GNAT,10,8,200,-10,60)],pal=1,light=12,fire=20,ev=(DARK,22,14,3))
lv("TANZ DER IRRLICHTER",[ # Idee: Walzer - alles im Dreiertakt (3 Gegner, Abstand 25 = halbe Sekunde)
 (WISP,3,25,90,45,75),(GLOW,3,25,180,-30,50),(GNAT,3,25,100,0,25),(GNAT,3,25,144,0,25),(GNAT,3,25,188,0,75),
 (WISP,3,25,200,-45,75),(BAT,3,25,100,45,50),(BAT,3,25,190,-45,75),(GLOW,3,25,110,30,50),(WISP,3,50,144,0,75),
 (WASP,3,25,90,45,50),(WASP,3,25,200,-45,75),(GLOW,3,25,144,0,25),(WISP,3,25,84,56,100),(GNAT,9,12,96,12,50)],pal=2,light=12,fire=18,speed=15)
lv("IM NETZ DER WEBERIN",[ # Boss: faecherfoermige Faeden, dann Arachna
 (GNAT,5,8,84,26,60),(GNAT,5,8,204,-26,70),(GLOW,2,30,120,50,50),(WASP,4,16,90,38,80),(BAT,6,14,206,-22,70),
 (GLOW,2,20,100,80,40),(BEET,2,30,110,70,90),(WASP,5,14,200,-28,80),(GNAT,12,7,84,11,60),(GLOW,3,30,96,48,50),
 (BAT,6,14,84,24,70),(WISP,2,40,110,70,90),(WASP,5,20,144,0,70),(GNAT,12,7,210,-11,60),(GLOW,3,20,144,0,80)],pal=0,light=12,flags=BOSS)
# ================= Welt 2: Frostgipfel - Waende, Wetter, erste Augen
lv("ATEM AUS EIS",[ # Idee: Boeen - Gegner kommen in dichten Stoessen, danach Stille
 (BAT,6,8,100,18,120),(GLOW,2,30,130,30,40),(BAT,7,7,200,-18,120),(WASP,5,8,90,28,130),(GLOW,2,30,100,80,40),
 (GNAT,12,5,90,10,130),(EYEB,2,40,110,60,110),(GLOW,2,20,144,0,30),(BAT,8,6,84,17,120),(WASP,6,7,206,-24,130),
 (GLOW,3,20,110,34,40),(GNAT,14,5,204,-8,110)],speed=20,light=10,fire=18,ev=(GUST,15,50,2))
lv("SCHNEEBLIND",[ # Idee: Schneesturm, man sieht nur Augen; Gluehwuermchen sind Wegweiser zur sicheren Bahn
 (GLOW,2,40,100,0,30),(EYEB,2,40,160,30,100),(GLOW,2,40,190,0,30),(EYEB,3,40,90,30,100),(BAT,5,18,144,0,70),
 (GLOW,3,40,144,0,40),(EYEB,3,30,84,60,110),(WISP,2,40,100,80,80),(GLOW,2,40,90,0,20),(BAT,6,16,150,12,80),
 (GLOW,2,40,205,0,20),(EYEB,4,30,84,24,110),(GNAT,10,8,144,0,60),(GLOW,2,30,120,50,40),(WASP,4,24,100,30,60)],pal=1,speed=18,light=14,ev=(STORM,8,60,3))
lv("DAS GLAESERNE TAL",[ # Idee: Spiegelbild - jede Welle gleich noch einmal gespiegelt
 (WASP,4,16,86,14,20),(WASP,4,16,208,-14,80),(GLOW,1,10,100,0,5),(GLOW,1,10,194,0,60),(EYEB,2,30,90,20,10),(EYEB,2,30,204,-20,100),
 (BAT,5,14,84,12,10),(BAT,5,14,210,-12,80),(BEET,1,10,96,0,5),(BEET,1,10,198,0,110),(GLOW,2,20,110,0,5),(GLOW,2,20,184,0,50),
 (GNAT,8,8,84,7,5),(GNAT,8,8,210,-7,70),(WISP,1,10,100,0,5),(WISP,1,10,194,0,90),(THIEF,1,10,90,0,10),(THIEF,1,10,204,0,80)],pal=2,light=10)
lv("TRAUM VOM SOMMER",[ # Bonus: nur Lichtkugeln; Bahnen zeichnen Boegen, Treppen, Herzschlag
 (GLOW,8,14,84,16,30),(GLOW,8,14,200,-16,30),(GLOW,6,10,144,0,40),(GLOW,5,8,100,22,8),(GLOW,5,8,188,-22,40),
 (GLOW,10,10,206,-12,30),(GLOW,10,10,90,12,30),(GLOW,4,6,120,0,10),(GLOW,4,6,168,0,10),(GLOW,4,6,120,0,10),(GLOW,4,6,168,0,40),
 (GLOW,12,12,84,11,20),(GLOW,12,12,210,-11,20),(GLOW,8,6,100,12,30),(GLOW,8,6,188,-12,30),(GLOW,16,8,84,8,30),(GLOW,16,8,208,-8,30),
 (GLOW,6,5,84,24,16),(GLOW,6,5,84,24,16),(GLOW,6,5,84,24,16),(GLOW,20,5,144,0,60)],pal=3,speed=22,light=24,song=2,flags=FBONUS,ev=(DREAM,0,0,0))
lv("THRON DES FROSTFUERSTEN",[ # Boss Noktur: Fledermausgarde
 (BAT,8,10,84,16,60),(GLOW,2,30,120,50,40),(BAT,8,10,208,-16,70),(EYEB,3,24,100,40,90),(WASP,6,12,90,22,70),(GLOW,2,20,144,0,30),
 (BEET,3,24,96,48,100),(BAT,10,7,144,0,80),(GLOW,3,20,100,40,40),(EYEB,4,20,200,-32,100),(BAT,6,10,84,8,5),(BAT,6,10,208,-8,80),(GLOW,3,24,190,-40,80)],light=12,hp=0,fire=15,flags=BOSS)
# ================= Welt 3: Giftsumpf - Diebe, Finsternis, Zeitdruck
lv("ERTRUNKENE STERNE",[ # Idee: Licht liegt am Boden - Gluehkaefer nur ganz unten, Gefahr kommt von oben
 (GLOW,2,30,214,0,30),(WASP,5,16,84,10,80),(GLOW,2,30,210,0,20),(THIEF,2,30,90,20,80),(BEET,2,40,190,14,90),
 (GLOW,3,24,214,0,20),(WASP,6,12,84,12,80),(EYEB,3,24,90,24,90),(GLOW,2,30,212,0,20),(GNAT,14,6,84,6,70),
 (BEET,2,30,205,-20,60),(THIEF,3,24,84,16,80),(GLOW,3,24,214,0,20),(WASP,7,10,140,-8,80),(WISP,3,30,90,40,80)],light=10,fire=15)
lv("DIE LICHTDIEBE",[ # Idee: Diebe ueberall; wer sein Licht verliert, ist blind
 (THIEF,1,10,144,0,60),(GLOW,2,20,110,60,50),(THIEF,3,30,90,50,80),(GNAT,8,10,96,12,40),(THIEF,2,16,200,-90,70),(GLOW,3,24,144,0,40),
 (THIEF,4,20,84,38,90),(WASP,5,14,190,-20,60),(GLOW,2,20,90,100,30),(THIEF,3,12,144,0,80),(BAT,8,10,84,14,60),(THIEF,5,16,206,-28,100),
 (GLOW,3,20,120,24,40),(THIEF,6,14,90,20,90)],pal=1,light=24,fire=15,ev=(THIEVES,10,60,2))
lv("BLASEN IM SCHWARZ",[ # Idee: totale Finsternis; Irrlichter sind Gegner UND einzige Lampen
 (WISP,2,60,100,80,80),(EYEB,2,40,144,0,60),(WISP,3,40,90,50,90),(BAT,6,14,190,-14,50),(GLOW,2,20,144,0,40),(WISP,2,30,200,-60,60),
 (BEET,2,40,110,70,80),(EYEB,4,24,84,36,80),(WISP,4,30,84,40,90),(GLOW,2,20,100,90,40),(GNAT,12,7,90,8,50),(WISP,3,24,144,0,70),(EYEB,4,20,204,-34,80)],pal=2,light=8,fire=15,ev=(DARK,5,70,4))
lv("EHE DER NEBEL STEIGT",[ # Idee: Zeitlimit 80 s, wenig Pausen, schnelles Rollen; Lichtkugeln geben Sekunden
 (WASP,4,12,90,30,30),(GNAT,10,6,200,-10,25),(GLOW,2,16,130,30,20),(BEET,2,20,100,80,40),(BAT,8,8,84,14,30),(WASP,5,10,200,-22,35),(GLOW,2,16,100,80,20),
 (THIEF,3,16,90,50,40),(GNAT,14,5,86,8,25),(EYEB,4,16,96,32,45),(GLOW,2,16,190,-90,20),(BEET,3,20,90,54,50),(WASP,7,8,86,18,40),(BAT,10,7,206,-12,30),
 (GLOW,3,12,144,0,20),(WISP,3,20,90,50,50),(THIEF,4,14,206,-34,40),(GNAT,16,4,144,0,30),(WASP,8,8,208,-16,40),(GLOW,2,16,120,50,30),(BEET,4,16,90,38,50)],pal=3,speed=26,limit=80,light=14,fire=14,flags=FTIME,ev=(TIME,0,0,3))
lv("NEST DER GIFTEULE",[ # Boss Strix: Augenpaare im Rohr
 (EYEB,2,6,100,16,50),(EYEB,2,6,190,16,60),(GLOW,2,20,144,0,30),(WASP,7,10,84,18,60),(THIEF,4,18,204,-34,70),(GLOW,3,20,96,48,40),
 (EYEB,2,6,84,16,16),(EYEB,2,6,140,16,16),(EYEB,2,6,196,16,90),(BEET,4,20,90,38,100),(GLOW,2,20,190,-90,30),(BAT,12,7,84,10,60),(WISP,4,20,90,38,80),(WASP,8,8,210,-17,70),(GLOW,4,20,100,28,80)],light=12,fire=14,flags=BOSS)
# ================= Welt 4: Letzte Glut - alles zusammen
lv("ASCHEREGEN",[ # Idee: Diagonalen - steile Reihen wie fallende Glut, abwechselnd auf und ab
 (GNAT,16,4,84,8,30),(WASP,8,7,84,17,50),(GLOW,2,20,190,0,20),(BAT,10,6,210,-14,50),(EYEB,5,12,84,30,70),(GLOW,2,20,100,0,20),(GNAT,16,4,210,-8,30),
 (BEET,4,14,84,40,80),(WASP,8,7,210,-17,50),(GLOW,3,16,120,24,30),(THIEF,5,12,84,30,70),(BAT,12,5,84,11,50),(WISP,4,14,90,38,70),(GLOW,2,20,144,0,20),(EYEB,6,10,206,-24,80),(WASP,9,6,84,15,60)],light=12,fire=13,hp=0,speed=20)
lv("ZEHNTAUSEND FLUEGEL",[ # Idee: Schwarm - Wellen aus lauter Muecken und Fledermaeusen ohne Pause
 (GNAT,20,5,144,0,10),(GNAT,20,5,84,6,10),(GLOW,2,12,144,0,10),(BAT,16,6,206,-8,14),(GNAT,24,4,206,-5,10),(GLOW,3,12,100,40,10),(BAT,18,6,84,7,16),(GNAT,24,4,120,2,10),
 (GLOW,3,12,190,-40,10),(BAT,10,5,84,4,4),(BAT,10,5,210,-4,20),(GNAT,30,4,84,4,10),(GLOW,3,12,144,0,10),(BAT,20,5,206,-6,20),(GNAT,30,4,208,-4,10),(GLOW,4,10,110,20,10),
 (GNAT,16,4,84,2,2),(GNAT,16,4,210,-2,10),(BAT,20,5,144,0,30),(GLOW,3,12,120,24,10),(GNAT,40,4,86,3,40)],pal=1,light=20,fire=16,ev=(SWARM,5,60,3))
lv("DER LETZTE DOCHT",[ # Idee: Licht geht staendig aus; sehr viele Gluehkaefer hinter schweren Kaefern versteckt
 (BEET,2,16,110,60,14),(GLOW,2,16,110,60,60),(THIEF,3,16,90,50,60),(BEET,3,14,90,52,14),(GLOW,3,14,90,52,60),(WASP,7,9,206,-18,50),(EYEB,5,14,86,30,70),
 (BEET,3,14,200,-20,14),(GLOW,3,14,200,-20,60),(THIEF,5,14,206,-28,60),(WISP,4,16,90,38,60),(BEET,4,12,86,40,14),(GLOW,4,12,86,40,70),(BAT,14,6,84,9,50),(EYEB,6,12,206,-24,80)],pal=2,light=28,fire=13,ev=(DARK,15,60,3))
lv("SPIEGEL DER ZEIT",[ # Idee: gebaut fuer das Zeit-Echo - zwei weit getrennte Gruppen gleichzeitig, eine schafft man nur mit dem Echo
 (BEET,1,10,84,0,2),(BEET,1,10,210,0,90),(GLOW,1,10,144,0,40),(WASP,5,8,84,4,2),(WASP,5,8,210,-4,80),(THIEF,2,12,84,8,2),(THIEF,2,12,210,-8,80),(GLOW,2,16,130,30,40),
 (EYEB,3,12,84,10,2),(EYEB,3,12,210,-10,90),(BEET,2,16,84,14,2),(BEET,2,16,210,-14,100),(GLOW,2,16,144,0,30),(WISP,2,16,90,10,2),(WISP,2,16,206,-10,90),(BAT,8,6,84,4,2),(BAT,8,6,210,-4,70),(GLOW,3,16,120,24,30),(BEET,3,14,84,12,2),(EYEB,4,12,210,-10,100)],pal=3,light=14,fire=12,song=4)
lv("SCHLUND DER SCHATTEN",[ # Boss Umbra: alles, immer dichter, immer dunkler
 (GNAT,20,4,84,6,20),(WASP,8,8,208,-16,40),(GLOW,2,16,120,50,20),(THIEF,5,12,90,28,50),(EYEB,6,10,206,-24,60),(GLOW,3,12,96,48,20),(BEET,5,12,86,30,80),(BAT,16,5,84,8,40),
 (WISP,5,12,90,28,60),(GLOW,3,12,190,-40,20),(WASP,10,6,84,13,50),(EYEB,6,8,84,8,2),(THIEF,3,12,208,-10,70),(GNAT,30,3,208,-4,30),(GLOW,4,16,100,28,90)],light=14,fire=12,flags=BOSS,ev=(DARK,40,40,2))
# ================= Welt 5: Versunkene Stadt - alles treibt, viel von oben und unten
lv("AB IN DIE TIEFE",[ # Idee: langsames Treiben, Sporen als Minen
 (GLOW,2,30,110,60,40),(SPOR,2,40,110,60,70),(BAT,6,14,90,20,60),(GLOW,2,20,190,-40,30),boden(3,20),decke(2,50),(WASP,6,12,200,-20,60),(SPOR,3,30,90,50,80),
 (DRAG,2,24,110,60,80),(GLOW,2,20,144,0,30),(EYEB,4,18,90,32,70),(FELS,3,24,80,0,50),(BAT,8,8,206,-14,60),(BEET,3,24,100,44,80),(GLOW,3,20,100,40,40)],speed=16,light=16,fire=15)
lv("KORALLENGARTEN",[ # Idee: Slalom durch Korallen
 boden(4,40),decke(4,40),(GLOW,1,10,144,0,20),boden(3,2),decke(3,60),(WASP,6,10,144,0,50),(GLOW,2,16,130,30,20),decke(5,50),(SPIN,3,20,110,24,60),boden(5,50),
 (GLOW,2,16,100,0,20),(SPOR,3,26,96,44,60),boden(2,2),decke(2,30),boden(4,40),(DRAG,2,20,100,80,70),(GNAT,14,5,90,8,50),(MORT,2,40,214,0,60),(GLOW,2,20,150,20,40)],light=14,fire=14)
lv("DAS WRACK",[ # Idee: Finsternis im Rumpf, Diebe wohnen darin
 (GLOW,2,24,120,50,40),(THIEF,3,18,90,50,60),(WISP,3,26,90,50,70),(GLOW,2,20,190,-60,20),(EYEB,5,14,84,30,70),(BEET,3,20,96,48,80),(GLOW,3,18,110,34,30),
 (THIEF,5,12,206,-28,70),(SPOR,3,24,100,40,70),(FELS,4,18,80,0,50),(WISP,4,18,90,38,70),(GLOW,2,20,144,0,30),(BAT,12,6,84,10,60),(SPIN,4,16,110,20,60)],light=20,fire=14,ev=(DARK,14,60,3))
lv("TRAUM DER QUALLEN",[ # Bonus: Lichtkugeln wie aufsteigende Blasen
 (GLOW,10,9,210,-13,24),(GLOW,10,9,84,13,24),(GLOW,5,6,100,0,8),(GLOW,5,6,144,0,8),(GLOW,5,6,188,0,30),(GLOW,14,8,206,-9,24),(GLOW,14,8,84,9,24),
 (GLOW,6,8,84,12,6),(GLOW,6,8,210,-12,30),(GLOW,6,8,84,12,6),(GLOW,6,8,210,-12,30),(GLOW,20,5,144,0,24),(GLOW,8,10,90,16,6),(GLOW,8,10,204,-16,30),
 (GLOW,16,7,84,8,24),(GLOW,16,7,208,-8,24),(GLOW,4,5,110,20,14),(GLOW,4,5,110,20,14),(GLOW,4,5,110,20,14),(GLOW,24,5,206,-5,60)],speed=20,light=24,flags=FBONUS,song=2,ev=(DREAM,0,0,0))
lv("DAS FALSCHE LICHT",[ # Boss Lophia
 (GNAT,16,5,84,8,40),(DRAG,3,18,96,48,70),(GLOW,2,20,120,50,30),(SPOR,4,20,90,38,60),(THIEF,4,14,206,-36,60),boden(3,16),decke(3,50),(GLOW,3,16,100,40,30),
 (EYEB,6,10,84,24,60),(BEET,4,14,90,38,80),(WASP,8,8,206,-16,50),(MORT,3,30,214,0,50),(GLOW,3,16,190,-40,60)],light=14,fire=13,flags=BOSS)
# ================= Welt 6: Uhrwerkstadt - Takt, Genauigkeit, Zeitdruck
lv("TICK TACK",[ # Idee: alles kommt genau im Takt (Abstand 24 = zwei Schlaege), abwechselnd oben und unten
 (GNAT,8,12,90,0,4),(GNAT,8,12,200,0,50),(GLOW,2,24,144,0,30),(WASP,4,24,100,28,48),(DRAG,2,24,100,80,72),(BAT,8,12,96,14,48),(GLOW,2,24,110,60,24),
 (BEET,4,24,90,38,72),(WASP,4,12,86,0,2),(WASP,4,12,206,0,48),(GLOW,2,24,190,-90,24),(EYEB,4,24,96,32,72),(FELS,4,24,80,0,48),(WISP,4,24,200,-36,72),(GLOW,2,24,144,0,48)],light=14,fire=14,speed=18)
lv("ZWISCHEN DEN RAEDERN",[ # Idee: Kolben oben und unten, die Luecke wandert
 boden(5,34),decke(5,34),boden(2,2),decke(4,50),(GLOW,2,16,190,10,20),boden(4,2),decke(2,50),(GLOW,2,16,100,10,20),(FELS,5,16,80,0,50),boden(3,2),decke(3,40),(DRAG,3,18,100,40,70),
 (MORT,3,30,214,0,60),(GLOW,2,16,144,0,20),decke(5,30),boden(5,30),(WASP,8,8,84,17,50),(BEET,3,18,96,48,70),(GLOW,2,20,130,30,40)],light=14,fire=13,speed=18)
lv("SCHICHTWECHSEL",[ # Idee: Schwarm - Schicht fuer Schicht
 (GNAT,20,5,90,0,6),(GNAT,20,5,144,0,6),(GNAT,20,5,200,0,20),(GLOW,3,12,100,44,10),(BAT,14,6,84,9,10),(WASP,12,6,206,-10,20),(GLOW,3,12,190,-44,10),(GNAT,30,4,84,4,14),
 (DRAG,4,12,96,34,50),(BAT,16,5,206,-8,14),(GLOW,4,10,110,20,10),(WASP,14,5,84,9,20),(GNAT,30,4,206,-4,20),(EYEB,6,10,90,22,50),(GLOW,3,12,144,0,20)],light=20,fire=16,ev=(SWARM,5,60,3))
lv("FUENF VOR ZWOELF",[ # Idee: Zeitlimit 70 s, Lichtkugeln geben Sekunden
 (WASP,5,10,90,24,24),(GLOW,2,14,120,50,16),(DRAG,2,14,100,80,34),(GNAT,16,4,206,-7,20),(FELS,4,12,80,0,24),(GLOW,2,14,190,-60,16),(BAT,12,5,84,10,24),(BEET,3,16,96,48,40),
 (GLOW,3,10,110,34,16),(EYEB,5,12,204,-28,34),(WASP,10,6,84,13,28),boden(3,24),(GLOW,2,14,100,30,16),(THIEF,4,12,90,36,34),(GNAT,20,4,84,6,20),(GLOW,3,10,180,-30,16),
 (WISP,4,14,90,38,40),(BAT,12,5,206,-10,24),(GLOW,2,14,144,0,20),(DRAG,3,12,100,40,50)],speed=26,limit=70,light=16,fire=13,flags=FTIME,ev=(TIME,0,0,3))
lv("DER UHRMACHER",[ # Boss Tick-Tack
 (WASP,6,12,86,24,40),(WASP,6,12,206,-24,60),(GLOW,2,20,144,0,30),(DRAG,4,14,96,34,70),(BEET,4,12,86,40,80),(GLOW,3,14,190,-40,30),(MORT,3,24,214,0,50),(FELS,5,14,80,0,40),
 (EYEB,6,10,90,22,60),(GLOW,3,14,100,40,30),(BAT,16,5,84,8,50),(THIEF,5,12,206,-28,60),(WISP,4,14,90,38,70),(GLOW,4,14,100,28,70)],light=14,fire=12,flags=BOSS)
# ================= Welt 7: Blutmond - Jagd, dichte Rudel
lv("ROTER MOND",[ # Idee: Boeen treiben Rudel vor sich her
 (BAT,10,6,84,13,60),(BAT,10,6,206,-13,70),(GLOW,2,20,144,0,30),(SPIN,4,14,110,22,60),(EYEB,5,10,90,28,70),boden(4,40),(GLOW,2,18,100,40,20),(WASP,10,6,206,-13,60),
 (THIEF,4,12,90,36,60),(GLOW,3,16,190,-40,30),(BEET,4,14,86,40,80),(BAT,16,4,144,0,60),(DRAG,3,14,100,40,70),(GLOW,2,20,120,40,40)],light=14,fire=13,speed=20,ev=(GUST,12,70,2))
lv("WO DIE WOELFE SCHWEIGEN",[ # Idee: lange Ruhe, dann bricht es los
 (GLOW,1,10,144,0,90),(SPIN,6,6,100,14,2),(EYEB,4,8,90,34,110),(GLOW,2,20,110,60,60),(BEET,5,8,84,32,2),(WASP,8,6,206,-15,120),(GLOW,2,20,190,-60,60),(DRAG,5,8,90,26,110),
 (GLOW,2,16,130,30,60),(BAT,14,4,84,9,2),(THIEF,4,10,206,-30,110),(GLOW,3,14,100,44,50),(MORT,4,20,214,0,2),(WISP,4,12,90,30,110)],light=16,fire=12)
lv("BLUTIGER NEBEL",[ # Idee: Finsternis, nur Augen und Irrlichter
 (EYEB,3,20,90,50,50),(WISP,3,20,110,40,60),(GLOW,2,20,144,0,30),(SPIN,4,14,100,26,60),(EYEB,6,9,206,-24,60),(GLOW,2,20,100,80,30),(THIEF,5,12,84,30,60),(BAT,14,5,84,9,50),
 (WISP,5,12,90,28,70),(GLOW,3,16,190,-40,30),(BEET,4,12,90,38,70),(DRAG,3,14,100,40,60),(EYEB,8,7,84,18,70),(GLOW,2,20,144,0,40)],light=14,fire=12,ev=(DARK,6,90,3))
lv("JAGD DURCHS UNTERHOLZ",[ # Idee: Ranken und Diebe, wer stehen bleibt, verliert
 boden(4,24),decke(3,24),(THIEF,4,10,100,30,40),(GLOW,2,14,110,60,20),boden(3,2),decke(3,30),(WASP,10,5,206,-13,40),(SPIN,5,12,100,20,50),(GLOW,2,14,190,-60,20),(THIEF,6,9,86,24,50),
 decke(4,2),boden(2,30),(BAT,14,5,84,9,40),(GLOW,3,12,100,44,20),(EYEB,6,9,90,22,50),(FELS,5,12,80,0,40),(DRAG,4,12,96,34,60),(GLOW,2,20,144,0,40)],speed=22,light=22,fire=12,ev=(THIEVES,8,90,2))
lv("DER BLUTGRAF",[ # Boss
 (BAT,16,5,84,8,30),(BAT,16,5,206,-8,50),(GLOW,2,16,144,0,20),(EYEB,6,8,84,24,50),(BEET,5,10,86,30,70),(GLOW,3,12,190,-40,20),(DRAG,4,12,96,34,60),(THIEF,6,10,206,-24,60),
 (WISP,5,12,90,28,60),(GLOW,3,12,100,40,20),(SPIN,6,9,90,20,50),(WASP,12,5,84,11,50),(MORT,4,18,214,0,60),(GLOW,4,14,110,24,70)],light=14,fire=11,flags=BOSS,ev=(DARK,50,30,2))
# ================= Welt 8: Spiegelreich - alles doppelt, alles gespiegelt
lv("VERKEHRTE WELT",[ # Idee: jede Welle kommt gleichzeitig mit ihrem Spiegelbild
 (WASP,5,8,84,10,2),(WASP,5,8,210,-10,60),(GLOW,1,10,100,0,2),(GLOW,1,10,194,0,30),(DRAG,2,10,90,20,2),(DRAG,2,10,204,-20,70),(EYEB,3,10,84,16,2),(EYEB,3,10,210,-16,70),
 boden(3,2),decke(3,40),(GLOW,2,16,144,0,20),(BEET,2,12,86,20,2),(BEET,2,12,208,-20,80),(BAT,8,5,84,7,2),(BAT,8,5,210,-7,60),(SPOR,2,14,100,20,2),(SPOR,2,14,194,-20,70),(GLOW,2,18,120,50,40)],light=14,fire=12)
lv("TAUSEND SCHERBEN",[ # Idee: Splittersturm - Brocken und dichte Schwaerme
 (FELS,6,10,80,0,30),(GNAT,24,4,84,5,20),(GLOW,2,14,120,50,20),(FELS,6,8,80,0,30),(WASP,10,5,206,-13,40),(EYEB,6,8,84,24,50),(GLOW,3,12,190,-40,20),(DRAG,4,10,96,34,50),
 (FELS,8,8,80,0,30),(BAT,16,4,206,-8,40),(GLOW,2,14,100,40,20),(BEET,4,10,86,40,70),(SPOR,4,14,90,38,60),(GNAT,30,3,206,-4,30),(GLOW,3,14,110,34,40)],light=16,fire=12,speed=20,ev=(STORM,10,80,3))
lv("OHNE SCHATTEN",[ # Idee: Schwarm der Spiegelbilder
 (GNAT,24,4,84,5,8),(GNAT,24,4,210,-5,14),(GLOW,3,12,144,0,10),(WASP,12,5,84,11,14),(WASP,12,5,210,-11,20),(GLOW,3,10,110,34,10),(EYEB,8,7,84,18,40),(BAT,20,4,206,-6,20),
 (GLOW,4,10,190,-26,10),(DRAG,5,9,90,28,50),(THIEF,6,9,86,24,40),(GNAT,40,3,84,3,20),(GLOW,3,12,100,44,10),(WISP,5,10,90,28,50),(BAT,20,4,84,6,30)],light=22,fire=14,ev=(SWARM,5,90,4))
lv("DER LETZTE SPIEGEL",[ # Idee: gebaut fuer das Zeit-Echo, schwerste Doppelgruppen
 (BEET,2,10,84,16,2),(BEET,2,10,210,-16,80),(GLOW,2,14,144,0,30),(MORT,3,16,214,0,2),(SPIN,4,10,90,14,80),(DRAG,3,9,88,14,2),(DRAG,3,9,206,-14,80),(GLOW,2,14,100,80,30),
 (WISP,3,10,88,14,2),(WISP,3,10,206,-14,80),boden(3,2),decke(3,30),(EYEB,4,8,84,10,2),(EYEB,4,8,210,-10,80),(GLOW,3,12,120,24,30),(THIEF,4,8,84,10,2),(BEET,3,10,210,-14,90)],light=16,fire=11)
lv("ICH GEGEN MICH",[ # Boss Spiegelfalter
 (GNAT,30,3,84,4,20),(WASP,12,5,208,-10,40),(GLOW,2,14,120,50,20),(EYEB,8,7,84,18,50),(DRAG,5,9,90,28,50),(GLOW,3,12,100,44,20),(BEET,5,10,86,30,70),(SPOR,4,12,90,38,50),
 (THIEF,6,9,206,-24,50),(GLOW,3,12,190,-40,20),(MORT,4,16,214,0,40),(WISP,5,10,90,28,50),(BAT,24,4,84,5,40),(FELS,6,9,80,0,40),(GLOW,4,12,100,28,70)],light=16,fire=11,flags=BOSS,ev=(DARK,60,30,2))
# ================= 41: Endkampf
lv("DER ZERBROCHENE MOND",[ # kurzer Anflug durch die Scherben, dann gehoert die Buehne dem Endboss
 (GLOW,6,14,100,16,50),(GNAT,12,6,86,10,20),(BEET,2,16,96,90,60),(EYEB,4,12,90,34,60),(GLOW,4,14,190,-28,80)],world=3,pal=3,speed=24,light=32,fire=11,flags=BOSS|FFINAL)
XF=[1.25,.875,1.25,.5,.4375,1.0,.75,.625,.75,1.4,.5,1.25,1.25,1.0]
# ================= neue Gegner und Hindernisse: Level -> (Platz in der Liste, Welle). Saeulen: Anzahl Stuecke, Abstand 1
ADD={0:[(9,(SPIN,1,10,120,0,80))],
 1:[(3,(SPIN,2,50,110,40,80)),(8,boden(2)),(13,(SPIN,2,40,120,30,60))],
 2:[(2,boden(3,30)),(3,decke(3,60)),(7,(SPIN,2,40,110,40,80)),(11,boden(4,60))],
 3:[(4,(SPIN,3,25,110,24,75)),(8,(FELS,2,50,80,0,60)),(12,boden(3,40))],
 4:[(3,(SPIN,3,30,110,24,70)),(7,boden(3,25)),(8,decke(3,60)),(12,(SPIN,3,20,130,0,70))],
 5:[(3,(FELS,3,30,80,0,80)),(7,(DRAG,1,10,130,0,90)),(10,decke(3,50))],
 6:[(5,(FELS,3,40,80,0,60)),(9,(DRAG,2,40,110,60,90)),(12,boden(4,50))],
 7:[(4,boden(2,2)),(5,decke(2,80)),(10,(DRAG,2,20,100,80,90)),(14,(FELS,4,24,80,0,60))],
 9:[(3,(DRAG,2,30,100,70,90)),(6,(FELS,4,20,80,0,60)),(9,boden(3,25)),(10,decke(3,60))],
 10:[(2,(SPOR,2,50,110,50,80)),(5,(MORT,1,10,214,0,80)),(9,boden(3,50)),(12,(MORT,2,50,214,0,80))],
 11:[(4,(SPOR,3,40,100,40,90)),(8,(MORT,2,60,214,0,70)),(11,decke(4,60))],
 12:[(3,(SPOR,3,36,100,40,90)),(7,boden(3,20)),(8,decke(3,60)),(11,(MORT,2,40,214,0,60))],
 13:[(6,(DRAG,2,20,110,60,40)),(12,(FELS,4,16,80,0,30)),(17,boden(3,30))],
 14:[(3,(SPOR,3,30,100,44,70)),(8,(MORT,3,40,214,0,70)),(12,boden(4,60))],
 15:[(3,(FELS,5,16,80,0,50)),(7,(DRAG,3,20,100,40,80)),(10,(MORT,2,40,214,0,50)),(13,boden(3,20)),(14,decke(3,50))],
 16:[(6,(FELS,4,14,80,0,20)),(12,(SPIN,5,14,120,10,20))],
 17:[(4,(SPOR,4,26,90,36,60)),(8,(DRAG,3,16,100,44,70)),(12,boden(4,40)),(14,(SPIN,4,16,120,14,60))],
 18:[(4,boden(3,2)),(5,decke(3,80)),(10,(DRAG,2,12,90,100,80)),(15,(MORT,2,30,214,0,20)),(16,(FELS,4,20,80,0,70))],
 19:[(4,(DRAG,3,16,100,40,60)),(7,(MORT,3,30,214,0,60)),(10,(SPOR,4,20,90,36,60)),(13,(FELS,5,14,80,0,50)),(16,boden(3,20)),(17,decke(3,50))],
 40:[(3,(DRAG,3,16,100,40,60)),(5,(FELS,5,14,80,0,50))]}
MINI={1,3,5,7,11,12,15,18, 21,22,25,26,30,31,33,36,38}
HP={10:1,11:1,12:1,13:0,14:1,15:1,16:0,17:1,18:1,19:2, 20:1,21:1,22:1,24:1,25:1,26:2,27:0,28:0,29:2,30:1,31:2,32:2,33:1,34:2,35:2,36:1,37:0,38:3,39:2,40:1}
# Laenge in Sekunden (Byte 15): danach endet das Level bzw. kommt der Boss; reichen die Wellen nicht, kommen sie gespiegelt wieder
LEN=[60,66,72,78,84, 88,92,96,66,104, 108,112,116,68,124, 128,132,138,144,150, 120,126,130,70,140, 132,138,140,66,150, 142,146,150,154,160, 150,156,160,166,176, 40]
for i,a in ADD.items():
    for k,(pos,w) in enumerate(a): L[i]['w'].insert(pos,w)
assert len(L)==41
for i in MINI: L[i]['flags']|=FMINI
for i,h in HP.items(): L[i]['hp']=h
def sim(w,surv=.55):
    """laeuft wie spawner in play.in; Gegner leben surv ihres Weges (10 Plaetze)"""
    t=0;live=[];mx=0;stall=0
    for ty,n,iv,y,dy,p in w:
        t+=1
        for k in range(n):
            if k: t+=iv
            live=[e for e in live if e>t]
            while len(live)>=10: t+=1;stall+=1;live=[e for e in live if e>t]
            live.append(t+180/XF[ty]*surv);mx=max(mx,len(live))
        t+=p*2
    return t/50,mx,stall/50
TARGET=[66,70,72,74,78, 72,76,78,66,82, 78,80,82,68,86, 84,80,88,86,96, 84,86,88,70,86, 86,90,84,68,90, 86,90,90,88,92, 88,86,88,92,96, 40]
NOMIRROR={10}
def reprise(w,goal,mir):
    'zweiter Teil: die Wellen kehren gespiegelt, dichter und mit kleinen Zugaben wieder, bis die Zeit fast reicht'
    v=list(w)
    for k,(ty,n,iv,y,dy,p) in enumerate(w[1:]):
        if len(v)>=32 or sim(v)[0]>=goal*.9: break
        if mir: y=294-y;dy=-dy
        y=max(80,min(220,y));m=n+(1 if ty not in(GLOW,BEET,DORN,MORT) else 0)
        if not 80<=y+(m-1)*dy<=220: m=n
        while not 80<=y+(m-1)*dy<=220: dy=int(dy*.9)
        v.append((ty,m,iv if ty==DORN else max(4,iv*4//5),y,dy,p))
    return v
def tune(w,goal):
    'streckt die langen Pausen (>=30), bis die Zielzeit erreicht ist; der Rhythmus der kurzen bleibt'
    f=1.0
    for _ in range(200):
        v=[x[:5]+((min(250,round(x[5]*f)) if x[5]>=30 else x[5]),) for x in w]
        if sim(v)[0]>=goal: break
        f+=.02
    return v
def build():
    out=bytearray();print(' #  Welt Zeit   max Stau Bytes Gluehk. Name')
    for i,l in enumerate(L):
        raw=sim(l['w'])[0];l['w']=tune(reprise(l['w'],TARGET[i],i not in NOMIRROR),TARGET[i])
        for ty,n,iv,y,dy,p in l['w']:
            y1=y+(n-1)*dy;assert 80<=y<=220 and 80<=y1<=220,(l['name'],ty,n,y,dy,y1)
            assert 0<n<128 and 0<iv<256 and 0<p<256 and -128<=dy<128
        g=sum(w[1] for w in l['w'] if w[0]==GLOW);dur,mx,st=sim(l['w'])
        nm=l['name'];assert len(nm)<=24
        h=bytes([l['world'],l['song'] or l['world']%4+2,l['speed'],l['flags'],*l['ev'],l['pal'],l['limit'],l['light'],l['hp'],l['fire'],(g*3+3)//4,len(l['w']),LEN[i]])
        w=b''.join(bytes([a,b,c,d,e&255,f]) for a,b,c,d,e,f in l['w'])+b'\xff'
        d=h+bytes(40)+w;assert len(d)<=256,(nm,len(d))
        assert i==40 or 60<=dur<=100,(nm,dur)
        print(f'{i:2d} {l["world"]+1}   {dur:5.1f}s {mx:3d} {st:4.1f} {len(d):4d} {g:3d}   {nm} (roh {raw:.0f}s)')
        out+=d.ljust(256,b'\0')
    open('levels.bin','wb').write(out)
    c='; erzeugt von levels.py\nLV_COUNT=40\nLV_FINAL=40\nLV_SIZE=256\n'
    for i,n in enumerate('WORLD SONG SPEED FLAGS EVENT EVSTART EVLEN EVPAR PAL LIMIT LIGHT HP FIRE ORBS WAVES WOFS'.split()): c+=f'LV_{n}={i}\n'
    c+='LV_NAME=16\nLV_WAVE=56\nLF_BOSS=1\nLF_BONUS=2\nLF_TIME=4\nLF_FINAL=8\nLF_MINI=32\n'
    for i,n in enumerate('NONE DARK STORM SWARM THIEVES TIME DREAM GUST'.split()): c+=f'EV_{n}={i}\n'
    open('levels.inc','w').write(c)
    s='; erzeugt von levels.py: Zeiger auf die Namen (Texte: ../src/lang.py)\nlnL: .byte '+','.join(f'<ln{i}' for i in range(42))+'\nlnH: .byte '+','.join(f'>ln{i}' for i in range(42))+'\n'
    s+='wnL: .byte '+','.join(f'<wn{i}' for i in range(9))+'\nwnH: .byte '+','.join(f'>wn{i}' for i in range(9))+'\n'
    s+='lvEv: .byte '+','.join(str(l['ev'][0]) for l in L)+',0\n'
    open('names.inc','w').write(s)
build()

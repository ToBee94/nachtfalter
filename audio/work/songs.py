NOP='.:16'
# generic parts (chord tones follow the chord track)
UP='@pluck 0d:1 1d 2d 3d 2d 1d 0e 2d 1d 3d 2d 0d 1d 2d 3d 1e'
DN='@pluck 2d:1 3d 1e 0e 3d 2d 1d 0d 3d 1d 0e 2d 1e 3d 2d 1d'
PADL='@pad 0c:16'; PADR='@pad 1c:16'
STR='@str 2d:16'
# ---------------------------------------------------------------- 0 studio jingle: owl in the dark
song('jingle',(8,8),'9.m9 5.M7 9.m9',dict(
  a='@sub A1:14 _:2 F1:14 _:2 A1:16', o='.:4 @owl E4:2 .:1 E4:1 .:1 E4:5 .:4 | .:2 C4:2 .:1 C4:1 .:1 E4:7 .:20',
  g='@glass .:12 E6:1 B5 C6 G5 | .:12 A5:1 C6 E6 B6 | A6:16', p='@pad 0c:14 .:2 0c:14 .:2 0c:16',
  q='@pad 2c:14 .:2 1c:14 .:2 3c:16', s='@sub A2:14 _:2 F2:14 _:2 A2:16'),
  ['a','o','p','=mid s','=echo d3 o','q'],filt(17,40,60,res=6,route=4),filt(27,33,60,res=6,route=4))
# ---------------------------------------------------------------- 1 title: wide, mysterious
TA='''@flute E5:12 D5:2 C5:2 | A4:8 ~B4:2 C5:2 E5:4 | G5:12 E5:4 | D5:10 B4:2 C5:2 D5:2 |
 E5:12 G5:2 E5:2 | A5:8 G5:4 E5:4 | F5:8 D5:4 F5:4 | E5:8 ~G#5:8'''
TB='''@lead A5:6 B5:2 C6:8 | A5:6 G5:2 E5:8 | G5:6 A5:2 G5:4 E5:4 | D5:12 .:4 |
 F5:6 G5:2 A5:8 | C6:6 B5:2 A5:4 E5:4 | G#5:8 B5:4 ~D6:4 | C6:4 ~B5:4 A5:8'''
song('title',(8,8),'9.m9 5.M7 9.m9 5.M7 LOOP 9.m9 5.M7 0.M9 7.M 9.m9 5.M7 2.m7 4.M 9.m9 5.M7 0.M9 7.s4 2.m9 5.M7 4.7 9.m 5.M7 7.M 4.m7 9.m9 2.m9 5.M7 4.s4 4.M',dict(
  n=NOP,A=TA,B=TB,b='@sub 0b:10 0b:2 2b:4', b2='@bass 0b:6 0c:2 0b:4 2b:2 0c:2',
  l=UP,r=DN,L='@glass 0e:3 2e 1e 3d 0e:4',R='.:2 @glass 3d:3 1e 2d 0e 1d:2',
  p=PADL,q=PADR,d='!K:6 !h:2 !S:6 !h:2',s='@str 2d:8 3d:8',e='@bell 0e:4 2e 1e 3e'),
  ['x4 b LOOP x8 b x8 b2 x8 b','x4 n LOOP A B x8 e','x4 p LOOP =pan x8 l x8 l =full x8 L',
   'x4 q LOOP x8 s x8 d x8 q','=echo d3 x4 n LOOP A B x8 e','x4 R LOOP =pan x8 r x8 r =full x8 R'],
  filt(15,22,120,res=5,route=5),filt(23,17,120,res=5,route=5))
# ---------------------------------------------------------------- 2 dusk forest: driving, hook, E minor
FA='''@lead E5:3 G5:3 B5:4 A5:2 G5:2 F#5:2 | E5:6 B4:2 D5:4 ~E5:4 | G5:3 E5:3 C5:4 D5:2 E5:2 G5:2 | F#5:6 E5:2 D5:4 F#5:4 |
 E5:3 G5:3 B5:4 D6:2 B5:2 A5:2 | B5:6 A5:2 G5:4 D5:4 | E5:3 G5:3 C6:4 B5:2 A5:2 G5:2'''
FB='''@hero A5:4 C6:4 B5:2 A5:2 E5:4 | G5:6 E5:2 C5:4 E5:4 | B5:4 D6:4 C6:2 B5:2 G5:4 | A5:6 F#5:2 D5:4 F#5:4 |
 C6:3 B5:3 A5:2 E5:4 A5:4 | E5:3 G5:3 C6:2 G5:8 | F#5:3 A5:3 D6:2 A5:4 D6:4 | D#6:6 B5:2 F#5:4 B5:4'''
FH='''@soft B4:6 E5:10 | G4:8 B4:8 | E5:6 G4:10 | A4:8 D5:8 | B4:6 E5:10 | D5:8 B4:8 | C5:6 E5:10 | D#5:8 F#5:8'''
song('dusk',(6,6),'4.m 4.m 0.M 2.M 4.m 7.M 0.M 11.M 4.m 4.m 0.M 2.M 4.m 7.M 0.M 11.M 9.m7 0.M 7.M 2.M 9.m7 0.M 2.M 11.M 4.m9 0.M7 7.M 2.s4 4.m9 0.M7 9.m7 11.7',dict(
  n=NOP,A=FA,e1='F#5:6 ~D#5:2 B4:8',e2='F#5:4 B5:4 ~D#6:8',B=FB,H=FH,
  b='!K:2 @bass 0b:1 0b 0c:2 0b !S:2 0b:1 0c 3b:2 0c', c='!K:2 @bass 0b:2 !H:1 0b !O:2 !S:2 0b:1 0c !H:1 !h !O:2',
  f='!K:2 @bass 0b 0c !S !T:1 !T !U:2 !S:1 !S !S:2',
  b0='@bass 0b:6 0b:2 2b:4 0c:4',c0='!K:4 !H:2 !h !P:4 !H:2 !h',
  l=UP,r=DN,i='@bell .:4 1e:2 2e 3e:4 2e:2 0e:2',t='.:3',T='.:13'),
  ['LOOP x7 b f x7 b f x7 b f x7 b0 f','LOOP A e1 A e2 B x8 i','LOOP x16 l =pan x8 l =full x8 l','LOOP x7 c f x7 c f x7 c f x7 c0 f',
   'LOOP =mid H H =echo t B i i i i i i i T','LOOP x16 r =pan x8 r =full x8 r'],
  filt(11,30,60,env=40,spd=5,res=4,route=7,m=0),filt(17,26,60,env=40,spd=5,res=4,route=6,m=3),force=0)
# ---------------------------------------------------------------- 3 frost peaks: crystalline, fast, B minor
CA='''@bell F#5:6 B5:6 C#6:4 | D6:8 B5:4 G5:4 | A5:6 F#5:6 D5:4 | E5:8 C#5:4 E5:4 | F#5:6 B5:6 D6:4 | E6:4 D6:4 B5:8 | G5:6 B5:6 E6:4 | C#6:8 A#5:8'''
CB='''@hero D6:4 B5:2 G5:2 D5:8 | C#6:4 A5:2 E5:2 C#5:4 E5:4 | F#5:2 B5:2 D6:2 F#6:2 E6:4 D6:4 | A5:10 .:2 F#5:4 |
 B5:4 D6:2 E6:2 D6:8 | C#6:4 E6:2 F#6:2 E6:8 | C#6:6 A5:6 F#5:4 | B5:14 .:2'''
CC='''@flute B4:1 D5 F#5 B5 A5:4 F#5:8 | G5:1 B5 D6 G6 F#6:4 D6:8 | F#5:1 A5 D6 F#6 E6:4 D6:8 | E5:1 A5 C#6 E6 C#6:4 A5:8'''
song('frost',(5,5),'11.m 7.M7 2.M 9.M 11.m 7.M7 4.m7 6.M 11.m9 7.M7 2.M9 9.s4 11.m9 7.M7 4.m7 6.M 7.M 9.M 11.m 2.M 7.M 9.M 6.m7 11.m 11.m 7.M 2.M 9.M 11.m 7.M 2.M 6.7',dict(
  A=CA,B=CB,C=CC,n=NOP,
  b='!K:2 @stac 0b 0c 0b !S 0b 0c 0b',c='!K:2 !H:1 !h !O:2 !H !S:2 !H:1 !h !O:2 !H',f='!K:2 @stac 0b !T:1 !T !T:2 !U !U:1 !U !S !S !S:2',
  b0='@bass 0b:8 2b:4 0c:4',
  l='@glass 0e:1 2d 3d 1e 2e 0e 1e 3d 0f 2e 1e 2e 0e 1e 2d 3d',r='@glass 2e:1 1e 0e 3d 0f 2e 1e 0e 1e 3d 2d 0e 1e 2e 3d 1e',
  s2='@str 1d:16',o='@oct 0d:2 2d 3d 2d 1e 2d 3d 2d',t='.:2',T='.:14'),
  ['LOOP x7 b f x7 b f x7 b f x4 b0 x3 b f','LOOP A A B C C','LOOP x16 l =pan x8 o =full x8 l','LOOP x7 c f x7 c f x7 c f x4 c x3 c f',
   'd2 LOOP =echo A =full x8 s2 =echo B C C','LOOP x16 r =pan x8 o =full x8 r'],
  filt(25,41,90,res=5,route=6),filt(31,35,90,res=5,route=6),force=0)
# ---------------------------------------------------------------- 4 poison swamp: dirty funk, swing, ring mod, C
SA='''@ring .:2 C5:1 D#5 F5:2 F#5:1 F5 D#5:2 C5 A#4 C5 | .:4 G4:2 A#4 C5:6 .:2 | .:2 C5:1 D#5 F5:3 D#5:1 C5:2 D#5 F5 C5 | A5:2 G5:1 F5 D#5:4 C5:2 D#5 F5:4 |
 G#5:3 G5 D#5:2 C5:4 D#5:2 G#5 | G5:3 F5 D5:2 B4:4 D5:2 F5 | D#5:2 F5:1 F#5 F5:2 D#5 C5 A#4 G4 A#4 | C5:10 .:6'''
SB='''@slime C3:3 C3 D#3:2 F3 F#3 F3 D#3 | C3:3 A#2 C3:6 .:4 | F3:3 F3 G#3:2 A3 C4 A3 F3 | F3:3 D#3 F3:6 .:4'''
song('swamp',(8,6),'0.m7 0.m7 5.7 5.7 8.M 7.7 0.m7 0.m7 0.m7 0.m7 5.7 5.7 0.m7 0.m7 5.7 5.7 0.m7 0.m7 5.7 5.7 8.M 7.7 0.m7 0.m7',dict(
  A=SA,B=SB,n=NOP,
  b='!K:2 .:1 @sbass 0c 0b:2 3b:1 0c !S:2 0b:1 3b !K:2 0c:1 2b',b2='!K:3 @sbass 0b:1 .:2 0c:1 3b !S:2 .:1 0b 0b:2 2b:1 3b',
  c='!K:2 !H:1 !h !O:2 !H:1 !h !S:2 !H:1 !h !K:2 !O',c2='!K:3 !h:1 !H:2 !t:1 !O !S:2 !H:1 !t !T !T !U:2',
  l='@stab .:2 1d:1 .:3 1d:2 .:3 1d:1 .:2 1d:2',r='@stab .:4 1d:1 .:1 2d:1 .:5 1d:2 .:2',
  g='@pluck 0d:1 . 3d . 2d 3d . 0e . 2d 3d . 0e . 3d 2d',s='@soft 3c:6 2c:2 1d:8',q='@owl .:8 0d:3 .:1 2c:4',t='.:3',T='.:13',e='@bell .:12 3d:1 2d 1d 0d'),
  ['LOOP b b2 b b2 b b2 b b2 x8 b b b2 b b2 b b2 b b2','LOOP A B B A','LOOP x8 l =pan x8 g =full x8 l','LOOP c c2 c c2 c c2 c c2 x7 c c2 c c2 c c2 c c2 c c2',
   'd3 LOOP =full x8 s q e q e q e q e =echo A','LOOP x8 r =pan x8 g =full x8 r'],
  filt(4,90,50,env=110,spd=9,res=12,route=5,m=0),filt(5,70,50,env=90,spd=9,res=11,route=4,m=5),force=0)
# ---------------------------------------------------------------- 5 ember dawn: heroic, fast, D minor -> F
EA='''@hero A4:2 D5:4 E5:2 F5:4 E5:2 D5 | F5:6 D5:2 A#4:8 | A4:2 C5 F5:4 G5:2 A5:6 | G5:6 E5:2 C5:8 | D5:2 E5 F5:4 A5:2 G5 F5:4 |
 D6:6 C6:2 A#5:4 F5 | G5:3 A5 A#5:2 G5:4 E5 | A5:12 C#5:2 E5'''
EB='''@hero F5:2 A#5 D6:8 C6:2 A#5 | C6:6 G5:2 E5:4 G5 | A5:2 D6 F6:8 E6:2 D6 | C6:6 A5:2 F5:8 | A#5:2 D6 G6:6 D6:2 A#5:4 | F6:6 D6:2 A#5:4 D6 | E6:4 C6:2 G5 C6:4 E6 | C#6:8 E6:4 A5'''
EH='''@soft F5:8 A5:8 | D5:8 F5:8 | A5:8 C6:8 | E5:8 G5:8 | F5:8 A5:8 | A#5:8 D5:8 | E5:8 G5:8 | C#5:8 E5:8'''
song('ember',(5,5),'2.m 10.M 5.M 0.M 2.m 10.M 0.M 9.M 2.m 10.M 5.M 0.M 2.m 10.M 0.M 9.M 10.M 0.M 2.m 5.M 7.m 10.M 0.M 9.M 2.s2 10.M7 5.M9 0.M 7.m7 10.M7 9.s4 9.M',dict(
  A=EA,B=EB,H=EH,
  b='!K:2 @bass 0b:1 0b 0c:2 0b:1 0b !S:2 0b:1 0b 0c:2 2b:1 0c',c='!K:2 @bass 0b:1 0b !O:2 !H:1 0b !S:2 0b:1 !H !O:2 !h:1 !h',
  f='!X:4 !S:2 !S:1 !S !T:2 !T:1 !T !U:2 !S:1 !S',b0='@sbass 0b:2 0b 0c 0b 2b 0b 0c 3b',c0='!K:4 !H:2 !h !K !K !P:2 !h',
  l=UP,r=DN,o='@oct 0d:2 0d 2d 0d 3d 2d 1d 2d',m='@flute 2d:8 3d:4 1e | 1e:12 0e:4 | 2e:8 1e:4 0e | 1e:14 .:2',
  M='@str 0d:16 2d 1d 2d',t='.:3',T='.:13'),
  ['LOOP x7 b f x7 b f x7 b f x7 b0 f','LOOP A A B m m','LOOP x16 l =pan x8 o =full x8 l','LOOP x7 c f x7 c f x7 c f x7 c0 f',
   'LOOP =mid H H =echo B =full M M','LOOP x16 r =pan x8 o =full x8 r'],
  filt(19,35,80,env=40,spd=6,res=3,route=7,m=0),filt(25,29,80,env=40,spd=6,res=3,route=6,m=5),force=0)
# ---------------------------------------------------------------- 6 boss: threatening, E phrygian
BA='''@hero E5:2 F5 E5 .:2 A#4:2 B4 .:4 | E5:2 F5 G5 .:2 F5:2 E5:6 | F5:2 G5 F5 .:2 C5:2 C#5 .:4 | E5:4 ~F5:4 ~E5:4 ~D#5:4'''
BB='''@lead B5:6 A#5:2 B5:4 E6 | D6:6 B5:2 G5:8 | C6:6 B5:2 A5:4 F5 | A#5:6 C#6:2 E6:8 | E6:6 D#6:2 E6:4 B5 | D6:3 D6 C#6:2 B5:4 G5 | C6:3 C6 B5:2 A5:4 C6 | A#5:4 C#6 E6 ~G6'''
song('boss',(5,5),'4.5 4.m 5.M 4.5 4.5 4.m 5.M 4.d 4.m 7.M 5.M 10.d 4.m 7.M 5.M 10.d 4.5 4.5 5.5 4.5 4.5 7.5 5.5 11.d 4.5 4.m 5.M 4.5 4.5 4.m 5.M 4.d',dict(
  A=BA,B=BB,n=NOP,
  b='!K:2 @bass 0b:1 0b !K:2 0b:1 0b !S:2 0b:1 0c 0b:2 0b:1 0b',c='!K:2 !H:1 0b !K:2 !H !S !H:1 !h !O:2 0b:1 !h'.replace('0b','@bass 0b',1),
  f='!X:2 !U:1 !U !T:2 !U !S:1 !S !T !T !U:2 !U',
  d='!K:4 @growl 0b:2 0b !S:4 0b',e='!K:4 !t:2 !H !P:4 !U:2 !H',
  g='@growl 0c:6 0c:2 0c:4 3b:4',
  l='@stab 0d:2 .:1 1d .:2 0d .:3 1d:1 .:2 2d',r='@stab .:2 0d:1 . 2d:2 .:2 1d:1 .:3 0d:2 .:2',
  a='@arp 0d:1 1d 2d 3d 2d 1d 0d 1d 0d 1d 2d 0e 3d 2d 1d 2d',z='@str 0c:8 1c:8',x='@owl 3c:12 .:4'),
  ['LOOP x7 b f x7 b f x7 d f x7 b f','LOOP A A B x4 x x4 x A A','LOOP x8 l =pan x8 a x8 a =full x8 l','LOOP x7 c f x7 c f x7 e f x7 c f',
   'LOOP x8 z =echo B =full x8 z -5 A A +0','LOOP x8 r =pan x8 a x8 a =full x8 r'],
  filt(4,60,60,env=80,spd=7,res=7,route=7,m=0),filt(9,50,60,env=70,spd=7,res=7,route=6,m=5),force=0)
# ---------------------------------------------------------------- 7 victory
song('victory',(5,5),'2.M 7.M 9.s4 2.M9',dict(
  a='@hero D5:2 F#5 A5 D6:4 A5:2 D6:2 E6 | D6:2 B5 G5:2 B5:4 D6:2 G6:4 | E6:3 D6 E6:2 F#6:4 E6 | F#6:20 .:12',
  h='@soft F#4:2 A4 D5 F#5:4 D5:2 F#5 A5 | B4:8 G5 | A4:3 A4 A4:2 C#5:4 C#5 | A5:20 .:12',
  b='!K:2 @bass 0b 0c 0b !S:2 0b 0c 0b',b3='!X:4 @bass 0b:16 .:12',l=UP,r=DN,c='!K:2 !H !O !H !S !H !S:1 !S !S !S',e='@glass 3d:4 0e 1e 2e 0f:16'),
  ['x3 b b3','a','x3 l e','x3 c b3','h','x3 r e'],filt(127),filt(127))
# ---------------------------------------------------------------- 8 game over
song('gameover',(8,8),'9.m9 5.M7 2.m9 9.m',dict(
  a='@flute E5:6 D5:2 C5:8 | A4:6 G4:2 ~F4:8 | F4:4 A4 ~D5:4 C5 | A4:20 .:12',b='@sub 0b:16',c='@sub 0c:16',l=UP.replace('pluck','bell'),p='@pad 0c:16',q='@pad 1c:16',
  g='@glass 3d:4 2d 1d 0d 3c:16'),
  ['x4 b','a','x3 p g','=mid x4 c','=echo d3 a','x3 q g'],filt(37,10,90,res=5,route=4),filt(47,10,90,res=5,route=4))
# ---------------------------------------------------------------- 9 finale: warm, triumphant, title motif in D major
ZA='''@flute F#5:12 E5:2 D5 | C#5:8 ~E5:4 A5 | F#5:10 D5:2 B4:2 D5 | B4:8 D5:4 G5 | F#5:12 A5:2 F#5 | C#6:8 A5:4 F#5 | B5:8 G5:4 B5 | A5:8 ~C#6:8'''
ZB='''@hero D6:4 A5:2 F#5 A5:4 D6 | E6:6 C#6:2 A5:8 | D6:4 B5:2 F#5 B5:4 D6 | D6:4 B5:2 G5 B5:8 | F#6:4 D6:2 A5 D6:4 F#6 | E6:6 C#6:2 A5:4 C#6 | D6:3 E6 F#6:2 G6:4 F#6 | E6:8 ~C#6:4 A5'''
song('finale',(6,6),'2.M 9.M 11.m7 7.M9 2.M 6.m7 7.M 9.M 2.M 9.M 11.m 7.M 2.M 9.M 7.M 9.M 7.M9 9.M 6.m7 11.m7 7.M9 9.M 2.s4 2.M 2.M 9.M 11.m 7.M 2.M 9.M 7.M 9.7',dict(
  A=ZA,B=ZB,b0='@bass 0b:6 0b:2 2b:4 0c:4',
  b='!K:2 @bass 0b:2 0c 0b !S 0b 0c:1 0c 2b:2',c='!K:2 !H:1 !h !O:2 !H !S !H:1 !h !O:2 !H',f='!K:2 @bass 0b !T:1 !T !T:2 !U:1 !U !U:2 !S:1 !S !S !S',
  c0='!K:6 !h:2 !P:6 !h:2',l=UP,r=DN,p=PADL,q=PADR,m='@str 2d:8 3d',e='@bell 0e:3 2d 1e 0e 2d:4',s='@soft 1d:8 2d'),
  ['LOOP x7 b0 f x7 b f x7 b0 f x7 b f','LOOP A B x8 e B','LOOP x8 p x8 l =pan x8 l =full x8 l','LOOP x7 c0 f x7 c f x7 c0 f x7 c f',
   'LOOP =mid x8 s =full x8 s x8 m =mid B','LOOP x8 q x8 r =pan x8 r =full x8 r'],
  filt(43,24,90,env=30,spd=4,res=3,route=5,m=0),filt(49,20,90,env=30,spd=4,res=3,route=4,m=5))

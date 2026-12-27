# Musik der zweiten Karte: Stuecke 2-5
# ---------------------------------------------------------------- 2 versunkene Stadt: schwebend, F#-Moll
RA='''@flute C#6:6 A5:2 F#5:8 | A5:6 C#6:2 F#5:4 E5:4 | C#5:4 E5:4 A5:6 B5:2 | G#5:12 .:4 |
 C#6:6 A5:2 F#5:8 | D6:6 C#6:2 A5:4 F#5:4 | B5:6 A5:2 F#5:4 D5:4 | E#5:0'''.replace(' | E#5:0',' | G#5:8 ~F5:8')
RB='''@bell F#5:3 A5:3 C#6:2 E6:4 C#6:4 | D6:3 A5:3 F#5:2 A5:8 | E6:3 C#6:3 A5:2 B5:4 C#6:4 | B5:6 G#5:2 E5:8 |
 F#6:4 E6:2 C#6:2 A5:8 | F#5:3 A5:3 D6:2 C#6:4 A5:4 | B5:4 D6:4 F#6:4 D6:4 | C#6:8 ~F6:8'''
RC='''@soft A4:16 | F#4:8 A4:8 | C#5:16 | B4:8 G#4:8 | A4:16 | D5:8 F#4:8 | F#4:8 B4:8 | G#4:8 F4:8'''
song('riff',(7,7),'6.m9 2.M7 9.M 4.M 6.m9 2.M7 11.m7 1.7 6.m 2.M7 9.M 4.M 6.m 2.M7 11.m7 1.7 6.m9 2.M7 9.M 4.M 6.m9 2.M7 11.m7 1.7 2.M7 4.M 6.m9 6.m9 2.M7 4.M 1.s4 1.7',dict(
  A=RA,B=RB,H=RC,n=NOP,
  b='!K:2 @sub 0b:6 !S:2 0b:4 2b:2',b0='@sub 0b:10 0b:2 2b:4',c='!K:2 !h:2 !H:2 !h:2 !S:2 !h:2 !H:2 !h:2',c0='!K:6 !h:2 !P:6 !h:2',f='!K:2 @sub 0b:4 !T:2 !T !U !U !S',
  l='@glass 0d:2 2d 1e 3d 0e 3d 1e 2d',r='@glass 1e:2 3d 0e 2e 1e 0e 2d 3d',p=PADL,q=PADR,e='@bell 0e:6 2e:2 1e:4 3d:4',s='@str 1d:16'),
  ['LOOP x7 b0 f x7 b f x7 b f x7 b0 f','LOOP A B A x8 e','LOOP x8 l x8 p =pan x8 l =full x8 l','LOOP x7 c0 f x7 c f x7 c f x7 c0 f',
   'LOOP =mid H =echo A =mid H x8 s','LOOP x8 r x8 q =pan x8 r =full x8 r'],
  filt(13,24,110,env=20,spd=3,res=6,route=5),filt(19,20,110,env=20,spd=3,res=6,route=5),force=0)
# ---------------------------------------------------------------- 3 Uhrwerkstadt: tickt, A harmonisch Moll
UA='''@stac A5:2 E5 A5 B5 C6 B5 A5 E5 | F5:2 C5 F5 A5 G5:4 F5:4 | D5:2 A4 D5 F5 E5 D5 C5 B4 | G#5:2 E5 G#5 B5 E6:8 |
 A5:2 E5 A5 B5 C6 D6 E6 C6 | D6:2 A5 F5 A5 D6:4 C6:4 | B5:2 G#5 E5 G#5 B5 C6 D6 B5 | A5:12 .:4'''
UB='''@hero E6:4 C6:2 A5 E5:4 A5 | F6:4 D6:2 A5 D6:8 | D6:4 B5:2 G5 B5:4 D6 | C6:10 B5:2 A5:4 |
 A5:4 C6:2 F6 E6:4 D6 | C6:4 A5:2 E5 A5:8 | F5:4 A5:2 D6 C6:4 B5 | G#5:8 B5:4 E6'''
UC='''@soft C5:8 E5:8 | A4:8 C5:8 | F4:8 A4:8 | G#4:8 B4:8 | C5:8 E5:8 | D5:8 F5:8 | B4:8 G#4:8 | A4:16'''
song('uhrwerk',(6,6),'9.m 5.M 2.m 4.7 9.m 2.m 4.7 9.m 9.m 5.M 2.m 4.7 9.m 2.m 4.7 9.m 9.m 2.m 7.M 0.M 5.M 9.m 2.m 4.7 9.m 2.m 7.M 0.M 5.M 9.m 4.s4 4.7',dict(
  A=UA,B=UB,H=UC,n=NOP,
  b='!K:2 @stac 0b 2b 0b !S 0b 2b 0c',b2='@stac 0b:2 .:2 2b .:2 0b .:2 2b .:2',f='!K:2 @stac 0b !t:1 !t !t !t !U:2 !U !S !S',
  c='!P:2 !h !O !h !P !h !O !h',c1='!P:4 !O !P !O',c0='!K:2 !h !O !h !S !h !O !H',
  l='@pluck 0d:2 2d 1d 2d 3d 2d 1d 2d',r='@stab .:2 1d .:2 2d .:2 1d .:2 3d',o='@oct 0d:2 0d 1d 0d 2d 0d 1d 0d',e='@bell 0e:2 .:6 2e:2 .:6',a='@glass 3d:2 2d 1d 0d 1e 0e 3d 2d'),
  ['LOOP x8 b2 x7 b f x7 b f x7 b f','LOOP A A B B','LOOP x16 l =pan x8 o =full x8 l','LOOP x8 c1 x7 c f x7 c0 f x7 c0 f',
   'LOOP x8 e =mid H =echo B =full x8 a','LOOP x16 r =pan x8 o =full x8 a'],
  filt(21,36,70,env=50,spd=7,res=5,route=6),filt(27,30,70,env=50,spd=7,res=5,route=6),force=0)
# ---------------------------------------------------------------- 4 Blutmond: gejagt, D-Moll
MA='''@lead D5:3 F5:3 A5:4 G#5:2 A5 F5 | E5:3 G5:3 A#5:4 A5:2 G5 E5 | F5:3 A5:3 D6:4 C6:2 A#5 A5 | A5:6 G#5:2 E5:4 C#5 |
 D5:3 F5:3 A5:4 D6:2 C6 A5 | A#5:6 A5:2 G5:4 D5 | G5:3 A#5:3 D6:4 C#6:2 A#5 G5 | A5:10 .:2 C#6:4'''
MB='''@hero D6:6 F6:2 E6:4 D6 | A#5:6 D6:2 C6:4 A#5 | C6:6 E6:2 D6:4 C6 | A5:12 C#6:4 |
 D6:4 A5:2 F5 D6:4 F6 | G6:6 F6:2 D6:4 A#5 | E6:3 E6 D6:2 C#6:4 A5 | D6:12 .:4'''
MC='''@soft F4:8 A4 | G4:8 E4 | A4:8 F4 | E4:8 C#5 | F4:8 A4 | D5:8 A#4 | A#4:8 G4 | A4:16'''
song('blutmond',(5,5),'2.m 0.7 10.M 9.7 2.m 7.m 7.m 9.7 2.m 0.7 10.M 9.7 2.m 7.m 7.m 9.7 2.m 10.M 0.M 9.7 2.m 7.m 9.7 2.m 2.m 10.M 0.M 9.7 2.m 7.m 9.s4 9.7',dict(
  A=MA,B=MB,H=MC,n=NOP,
  b='!K:2 @bass 0b:1 0b 0b:2 0c !S:2 0b:1 0b 3b:2 0c',c='!K:2 @bass 0b:1 !h !O:2 0c !S:2 !H:1 0b !O:2 !h',f='!X:2 !T:1 !T !T:2 !U !S:1 !S !S !S !U:2 !S',
  b0='@sbass 0b:2 0b 0b 0c 0b 0b 2b 0c',c0='!K:4 !H:2 !h !K !K !S !H',
  l='@arp 0d:1 1d 2d 0e 2d 1d 0d 1d 2d 0e 1e 0e 2d 1d 0d 1d',r='@stab 2d:2 .:1 1d .:2 2d .:3 1d:1 .:2 0e',g='@growl 0c:6 0c:2 3b:4 0c',w='@owl .:4 0d:3 .:1 0d:5 .:3',z='@str 0d:8 1d'),
  ['LOOP x7 b0 f x7 b f x7 b f x7 b f','LOOP x4 w x4 g A B A','LOOP x8 l x8 l =pan x8 r =full x8 l','LOOP x7 c0 f x7 c f x7 c f x7 c f',
   'LOOP x8 z =mid H =echo B =mid H','LOOP x8 r x8 r =pan x8 l =full x8 r'],
  filt(5,46,60,env=80,spd=7,res=7,route=7,m=0),filt(9,40,60,env=70,spd=7,res=7,route=6,m=5),force=0)
# ---------------------------------------------------------------- 5 Spiegelreich: fremd und weit, C-Moll, Melodie und Spiegelbild
SA='''@bell G5:4 D#5:2 C5 D5:4 D#5 | G#5:4 G5:2 D#5 C5:8 | A#5:4 G5:2 D#5 F5:4 G5 | F5:4 D5:2 A#4 D5:8 |
 C6:4 G5:2 D#5 G5:4 C6 | D#6:4 C6:2 G#5 C6:8 | D6:4 C6:2 G#5 F5:4 G#5 | G5:8 ~B5:8'''
SI='''@glass C5:4 D#5:2 G5 F5:4 D#5 | C5:4 D#5:2 G5 G#5:8 | D#5:4 G5:2 A#5 G5:4 F5 | A#4:4 D5:2 F5 D5:8 |
 G4:4 C5:2 D#5 C5:4 G4 | C5:4 D#5:2 G#5 D#5:8 | F5:4 G#5:2 C6 D6:4 C6 | B5:8 ~G5:8'''
SB='''@hero C6:2 D6 D#6:4 D6:2 C6 G5:4 | G#5:2 C6 D#6:4 F6:2 D#6 C6:4 | A#5:2 D#6 G6:4 F6:2 D#6 A#5:4 | F6:6 D6:2 A#5:8 |
 D#6:2 D6 C6:4 G5:2 C6 D#6:4 | C6:2 A#5 G#5:4 D#5:2 G#5 C6:4 | F5:2 G#5 D6:4 C6:2 G#5 F5:4 | G5:2 B5 D6:4 G6:8'''
song('spiegel',(5,5),'0.m 8.M7 3.M 10.M 0.m 8.M7 2.d 7.7 0.m 8.M7 3.M 10.M 0.m 8.M7 2.d 7.7 0.m 8.M7 3.M 10.M 0.m 8.M7 2.d 7.7 5.m7 0.m 5.m7 3.M 8.M7 10.M 7.s4 7.7',dict(
  A=SA,I=SI,B=SB,n=NOP,
  b='!K:2 @bass 0b 0c 0b !S 0b:1 0b 2b:2 0c',c='!K:2 !H:1 !h !O:2 !H !S !h:1 !h !O:2 !H',f='!K:2 @bass 0b !T:1 !U !T !U !S:2 !U:1 !T !S:2 !S',
  b0='@sub 0b:8 2b:4 0b',c0='!K:4 !h !P !h',
  l='@arp 3d:1 2d 1d 0d 1d 2d 3d 2d 0e 3d 2d 1d 2d 3d 0e 3d',r='@arp 0d:1 1d 2d 3d 2d 1d 0d 1d 3c 0d 1d 2d 1d 0d 3c 0d',p=PADL,q=PADR,m='@flute 2d:8 3d:4 1e',s='@str 1d:16',S='@str 3c:16'),
  ['LOOP x7 b0 f x7 b f x7 b f x7 b f','LOOP A A B x8 m','LOOP x8 p x8 l =pan x8 l =full x8 l','LOOP x7 c0 f x7 c f x7 c f x7 c f',
   'LOOP =mid I I =echo B =full x8 s','LOOP x8 q x8 r =pan x8 r =full x8 r'],
  filt(23,38,100,env=30,spd=5,res=6,route=6),filt(29,32,100,env=30,spd=5,res=6,route=6),force=0)

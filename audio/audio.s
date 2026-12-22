; NACHTFALTER ULTIMATE - dual SID engine. generated from work/engine.s + work/build.py, see API.md
.segment "ZEROPAGE"
au_zp:	.res 6
au_p0 = au_zp		; song header
au_p1 = au_zp+2		; order / pattern / chords
au_m0 = au_zp+4		; multiply
au_m1 = au_zp+5
.segment "CODE"
; ---------------------------------------------------------------- state
au_state:
au_regs:	.res 50
au_songno:	.res 1
au_run:		.res 1
au_rt:		.res 1	; frames left in row
au_par:		.res 1
au_frm:		.res 1
au_chpos:	.res 1
au_chrow:	.res 1
au_root:	.res 1
au_ctype:	.res 1
au_flo:		.res 2	; filter lfo phase
au_fhi:		.res 2
au_c_ord:	.res 6
au_c_pat:	.res 6
au_c_rep:	.res 6
au_c_tr:	.res 6
au_c_lvl:	.res 6
au_c_lv:	.res 6
au_c_pl:	.res 6
au_c_ph:	.res 6
au_c_dur:	.res 6
au_c_def:	.res 6
au_c_base:	.res 6
au_c_ins:	.res 6
au_c_note:	.res 6
au_c_wp:	.res 6
au_c_wd:	.res 6
au_c_age:	.res 6
au_c_fl:	.res 6
au_c_fh:	.res 6
au_c_pwp:	.res 6
au_c_vib:	.res 6
au_c_gate:	.res 6
au_c_por:	.res 6
au_c_mut:	.res 6
au_keep:			; from here on: survives au_song
au_lowamt:	.res 1
au_s_prio:	.res 2	; 0 = idle
au_s_id:	.res 2
au_s_seg:	.res 2
au_s_cnt:	.res 2
au_s_ctl:	.res 2
au_s_fl:	.res 2
au_s_fh:	.res 2
au_s_dt:	.res 2
au_s_vol:	.res 2
au_s_hr:	.res 2
au_state_end:
AU_STATE_SIZE = au_state_end-au_state
.assert AU_STATE_SIZE <= 256, error, "au_state too big"
; ---------------------------------------------------------------- outside of the state
au_layer:	.byte 3
au_low:		.byte 0
au_effl:	.byte 0		; scratch from here
au_leg:		.byte 0
au_ctl:		.byte 0
au_arp:		.byte 0
au_n:		.byte 0
au_tl:		.byte 0
au_th:		.byte 0
au_x:		.byte 0
au_ad:		.byte 0
au_sr:		.byte 0
au_tmp:		.byte 0
au_tmp2:	.byte 0

au_init:
	php
	sei
	lda #0
	ldx #0
@l:	sta au_state,x
	inx
	cpx #<AU_STATE_SIZE
	bne @l
	sta au_low
	lda #3
	sta au_layer
	lda #15
	sta au_regs+24
	sta au_regs+49
	jsr au_out
	plp
	rts

au_song:
	php
	sei
	sta au_tmp
	lda #0
	ldx #au_keep-au_state
@l:	sta au_state-1,x
	dex
	bne @l
	lda #15
	sta au_regs+24
	sta au_regs+49
	lda au_tmp
	sta au_songno
	lda #1
	sta au_run
	sta au_rt
	sta au_par
	sta au_chrow
	ldx #5
@c:	lda #1
	sta au_c_dur,x
	sta au_c_def,x
	lda #<au_endpat
	sta au_c_pl,x
	lda #>au_endpat
	sta au_c_ph,x
	dex
	bpl @c
	plp
	rts

; A = effect, X = pan. registers + scratch only
au_sfx:
	php
	sei
	tay
	txa
	lsr
	lsr
	lsr
	cmp #16
	bcc @r
	lda #15
@r:	sta au_sfr
	txa
	eor #$ff
	lsr
	lsr
	lsr
	cmp #16
	bcc @k
	lda #15
@k:	ldx #0
	jsr @one
	lda au_sfr
	ldx #1
	jsr @one
	plp
	rts
@one:	cmp #3
	bcc @no
	sta au_sfv
	lda au_sfx_prio,y
	cmp au_s_prio,x
	bcc @no
	sta au_s_prio,x
	tya
	sta au_s_id,x
	lda au_sfv
	sta au_s_vol,x
	lda au_sfx_seg,y
	sta au_s_seg,x
	lda #0
	sta au_s_cnt,x
	lda #1
	sta au_s_hr,x
@no:	rts
au_sfr:	.byte 0
au_sfv:	.byte 0

; ---------------------------------------------------------------- chip output
au_out:				; unrolled: one bus cycle per register, gate last
	lda au_regs+23
	sta $d417
	lda au_regs+48
	sta $d437
	lda au_regs+22
	sta $d416
	lda au_regs+47
	sta $d436
	lda au_regs+21
	sta $d415
	lda au_regs+46
	sta $d435
	lda au_regs+24
	sta $d418
	lda au_regs+49
	sta $d438
	lda au_regs+14
	sta $d40e
	lda au_regs+39
	sta $d42e
	lda au_regs+15
	sta $d40f
	lda au_regs+40
	sta $d42f
	lda au_regs+16
	sta $d410
	lda au_regs+41
	sta $d430
	lda au_regs+17
	sta $d411
	lda au_regs+42
	sta $d431
	lda au_regs+19
	sta $d413
	lda au_regs+44
	sta $d433
	lda au_regs+20
	sta $d414
	lda au_regs+45
	sta $d434
	lda au_regs+18
	sta $d412
	lda au_regs+43
	sta $d432
	lda au_regs+7
	sta $d407
	lda au_regs+32
	sta $d427
	lda au_regs+8
	sta $d408
	lda au_regs+33
	sta $d428
	lda au_regs+9
	sta $d409
	lda au_regs+34
	sta $d429
	lda au_regs+10
	sta $d40a
	lda au_regs+35
	sta $d42a
	lda au_regs+12
	sta $d40c
	lda au_regs+37
	sta $d42c
	lda au_regs+13
	sta $d40d
	lda au_regs+38
	sta $d42d
	lda au_regs+11
	sta $d40b
	lda au_regs+36
	sta $d42b
	lda au_regs+0
	sta $d400
	lda au_regs+25
	sta $d420
	lda au_regs+1
	sta $d401
	lda au_regs+26
	sta $d421
	lda au_regs+2
	sta $d402
	lda au_regs+27
	sta $d422
	lda au_regs+3
	sta $d403
	lda au_regs+28
	sta $d423
	lda au_regs+5
	sta $d405
	lda au_regs+30
	sta $d425
	lda au_regs+6
	sta $d406
	lda au_regs+31
	sta $d426
	lda au_regs+4
	sta $d404
	lda au_regs+29
	sta $d424
	rts

; ---------------------------------------------------------------- frame
au_tick:
	inc au_frm
	lda au_low
	beq @open
	lda au_lowamt
	cmp #228
	bcs @ld
	adc #19
	bcc @ls
@open:	lda au_lowamt
	beq @ld
	sec
	sbc #10
	bcs @ls
	lda #0
@ls:	sta au_lowamt
@ld:	lda au_run
	bne @run
	jmp @sfx
@run:	lda au_songno
	asl
	tax
	lda au_songs,x
	sta au_p0
	lda au_songs+1,x
	sta au_p0+1
	ldy #3
	lda (au_p0),y
	bne @ef
	lda au_layer
@ef:	sta au_effl
	dec au_rt
	bne @norow
	jsr au_row
@norow:	ldx #5
@c:	jsr au_chframe
	dex
	bpl @c
	jsr au_filter
@sfx:	jsr au_sfxrun
	jmp au_out

; ---------------------------------------------------------------- row
au_row:
	lda au_par
	eor #1
	sta au_par
	tay
	lda (au_p0),y
	sta au_rt
	dec au_chrow
	bne @nc
	ldy #2
	lda (au_p0),y
	sta au_chrow
	ldy #4
	jsr au_getp
	ldy au_chpos
@g:	lda (au_p1),y
	cmp #$ff
	bne @ok
	iny
	lda (au_p1),y
	tay
	jmp @g
@ok:	iny
	sty au_chpos
	pha
	and #15
	sta au_root
	pla
	lsr
	lsr
	and #$fc
	sta au_ctype
@nc:	ldx #5
@l:	dec au_c_dur,x
	bne @s
	jsr au_event
@s:	dex
	bpl @l
	rts
au_getp:
	lda (au_p0),y
	sta au_p1
	iny
	lda (au_p0),y
	sta au_p1+1
	rts

au_event:
	lda #0
	sta au_leg
	lda au_c_pl,x
	sta au_p1
	lda au_c_ph,x
	sta au_p1+1
	ldy #0
@next:	lda (au_p1),y
	iny
	cmp #$60
	bcc @note
	cmp #$80
	bcs @cmd
	cmp #$64
	bcs @note
	cmp #$61
	beq @fin
	bcs @leg
	lda #0
	sta au_c_gate,x
	beq @fin
@leg:	sta au_leg
	bne @next
@cmd:	cmp #$a0
	bcs @c1
	and #$1f
	adc #1
	sta au_c_def,x
	bne @next
@c1:	cmp #$e0
	bcs @c2
	sbc #$9f
	sta au_c_base,x
	jmp @next
@c2:	cmp #$ff
	beq @end
	and #$1f			; drum: A = instrument
	jmp @start
@note:	sta au_c_note,x
	lda au_leg
	beq @new
	sta au_c_por,x
	bne @fin
@new:	lda au_c_base,x
@start:	jsr au_noteon
@fin:	lda au_c_def,x
@dur:	sta au_c_dur,x
	tya
	clc
	adc au_p1
	sta au_c_pl,x
	lda au_p1+1
	adc #0
	sta au_c_ph,x
	rts
@end:	lda au_c_rep,x
	beq @ord
	dec au_c_rep,x
@setp:	ldy au_c_pat,x
	lda au_patl,y
	sta au_p1
	lda au_path,y
	sta au_p1+1
	ldy #0
	jmp @next
@ord:	txa
	asl
	adc #6
	tay
	jsr au_getp
	ldy au_c_ord,x
@o:	lda (au_p1),y
	iny
	cmp #$80
	bcs @o1
	sta au_c_pat,x
	tya
	sta au_c_ord,x
	jmp @setp
@o1:	cmp #$c0
	bcs @o2
	sbc #$9f
	sta au_c_tr,x
	jmp @o
@o2:	cmp #$f0
	bcs @o3
	and #15
	sta au_c_rep,x
	jmp @o
@o3:	cmp #$f8
	bcs @o4
	and #7
	sta au_c_lvl,x
	jmp @o
@o4:	cmp #$fe
	bcc @dly
	beq @loop
	dey				; $ff: stop, stay here
	lda #32
	bne @wait
@loop:	lda (au_p1),y
	tay
	jmp @o
@dly:	lda (au_p1),y
	iny
@wait:	pha
	tya
	sta au_c_ord,x
	lda #0
	sta au_c_gate,x
	lda #<au_endpat
	sta au_p1
	lda #>au_endpat
	sta au_p1+1
	ldy #0
	pla
	jmp @dur

; X = channel, A = instrument, keeps Y
au_noteon:
	sta au_c_ins,x
	sty au_tmp
	tay
	lda au_i_wt,y
	sec
	sbc #1
	sta au_c_wp,x
	lda #0
	sta au_c_wd,x
	sta au_c_vib,x
	sta au_c_por,x
	sta au_c_mut,x
	lda #$ff
	sta au_c_age,x
	lda #1
	sta au_c_gate,x
	lda au_effl
	cmp au_i_lay,y
	bcc @mute
	txa
	clc
	adc #18
	tay
	lda au_effl
	cmp (au_p0),y
	bcs @lv
@mute:	inc au_c_mut,x
@lv:	ldy au_c_lvl,x
	lda au_lvtab,y
	bne @s
	lda au_frm			; auto pan
	asl
	bcc @t
	eor #$ff
@t:	lsr
	lsr
	lsr
	lsr
	cpx #3
	bcc @u
	eor #15
@u:	ora #3
	bne @sx
@s:	cmp #15
	bcs @sx
	ldy au_effl			; full intensity: louder echo
	cpy #3
	bcc @sx
	adc #1
@sx:	sta au_c_lv,x
	ldy au_tmp
	rts
au_lvtab:	.byte 15,9,5,0,12

; A * au_m1 -> A = high, au_m0 = low
au_mul:
	sta au_m0
	lda #0
	ldy #8
	lsr au_m0
@l:	bcc @n
	clc
	adc au_m1
@n:	ror
	ror au_m0
	dey
	bne @l
	rts

; ---------------------------------------------------------------- one voice, one frame
au_chframe:
	stx au_x
	lda au_c_age,x
	cmp #$fe
	beq @a
	inc au_c_age,x
@a:	lda au_c_wd,x
	beq @adv
	dec au_c_wd,x
	ldy au_c_wp,x
	jmp @got
@adv:	inc au_c_wp,x
	ldy au_c_wp,x
@w:	lda au_wave,y
	bne @wok
	lda au_warp,y
	sta au_c_wp,x
	tay
	jmp @w
@wok:	lda au_wdl,y
	sta au_c_wd,x
@got:	lda au_wave,y
	sta au_ctl
	lda au_warp,y
	bmi @abs
	sta au_arp
	lda au_c_note,x
	cmp #$64
	bcs @chd
	adc au_c_tr,x
	sta au_n
	jmp @arp
@abs:	and #$7f
	tay
	lda au_ftl,y
	sta au_c_fl,x
	sta au_tl
	lda au_fth,y
	sta au_c_fh,x
	sta au_th
	jmp @pulse
@chd:	sbc #$64
	pha
	lsr
	lsr
	tay
	lda au_oct,y
	clc
	adc au_root
	sta au_n
	pla
	ldy au_arp
	cpy #$40
	bcc @tone
	cpy #$60
	bcc @arp
@tone:	and #3
	ora au_ctype
	tay
	lda au_chords,y
	clc
	adc au_n
	sta au_n
@arp:	lda au_arp
	cmp #$40
	bcc @add
	cmp #$60
	bcs @neg
	and #3
	ora au_ctype
	tay
	lda au_arp
	and #4
	beq @lo
	lda #12
@lo:	clc
	adc au_chords,y
	bcc @add
@neg:	ora #$80
@add:	clc
	adc au_n
	cmp #96
	bcc @nok
	lda #95
@nok:	tay
	lda au_c_por,x
	bne @glide
	lda au_ftl,y
	sta au_c_fl,x
	lda au_fth,y
	sta au_c_fh,x
	jmp @det
@glide:	sec
	lda au_ftl,y
	sbc au_c_fl,x
	sta au_tl
	lda au_fth,y
	sbc au_c_fh,x
	ldy #2
@gs:	cmp #$80
	ror
	ror au_tl
	dey
	bne @gs
	sta au_th
	clc
	lda au_tl
	adc au_c_fl,x
	sta au_c_fl,x
	lda au_th
	adc au_c_fh,x
	sta au_c_fh,x
@det:	ldy au_c_ins,x
	cpx #3
	bcs @dr
	sec
	lda au_c_fl,x
	sbc au_i_det,y
	sta au_tl
	lda au_c_fh,x
	sbc #0
	jmp @dd
@dr:	lda au_c_fl,x
	clc
	adc au_i_det,y
	sta au_tl
	lda au_c_fh,x
	adc #0
@dd:	sta au_th
	; vibrato
	lda au_i_vd,y
	beq @pulse
	sta au_m1
	lda au_c_age,x
	cmp au_i_vw,y
	bcc @pulse
	lda au_c_vib,x
	clc
	adc #27
	sta au_c_vib,x
	pha
	asl
	bpl @v1
	eor #$ff
@v1:	and #$7f
	lsr				; 0..63 triangle
	jsr au_mul
	lda au_m0
	sta au_m1
	lda au_c_fh,x
	jsr au_mul
	ldy #6
@vs:	lsr
	ror au_m0
	dey
	bne @vs
	sta au_m1
	pla
	bmi @vm
	clc
	lda au_tl
	adc au_m0
	sta au_tl
	lda au_th
	adc au_m1
	jmp @vd
@vm:	sec
	lda au_tl
	sbc au_m0
	sta au_tl
	lda au_th
	sbc au_m1
@vd:	sta au_th
@pulse:	ldy au_c_ins,x
	lda au_c_pwp,x
	clc
	adc au_i_ps,y
	sta au_c_pwp,x
	cpx #3
	bcc @p0
	eor #$80
@p0:	asl
	bcc @p1
	eor #$ff
@p1:	sta au_m0			; 0..255 triangle
	lda au_i_pd,y			; depth: * depth / 16
	sta au_m1
	lda au_m0
	jsr au_mul
	ldy #4
@ps:	lsr
	ror au_m0
	dey
	bne @ps
	sta au_m1
	ldy au_c_ins,x
	lda au_i_pw,y			; base * 16
	sta au_tmp
	lda #0
	ldy #4
@pb:	asl au_tmp
	rol
	dey
	bne @pb
	pha
	clc
	lda au_tmp
	adc au_m0
	sta au_tmp
	pla
	adc au_m1
	sta au_tmp2
	; envelope and gate
	ldy au_c_ins,x
	lda au_i_ad,y
	sta au_ad
	lda au_c_lv,x
	sta au_m1
	cmp #12
	bcs @full
	lda au_ad
	and #15
	lsr
	sta au_sr
	lda au_ad
	and #$f0
	ora au_sr
	sta au_ad
@full:	lda au_i_sr,y
	pha
	lsr
	lsr
	lsr
	lsr
	jsr au_mul
	lda au_m0
	clc
	adc #15
	and #$f0
	sta au_sr
	pla
	and #15
	ora au_sr
	sta au_sr
	ldy au_c_ins,x
	lda au_c_mut,x
	bne @off
	lda au_c_gate,x
	beq @off
	lda au_i_gl,y
	beq @hr
	sta au_m0
	lda au_c_age,x
	cmp au_m0
	bcs @off
	bcc @hr
@off:	lda au_ctl
	and #$fe
	sta au_ctl
@hr:	; last two frames before a new note: gate off, envelope to zero
	lda au_c_dur,x
	cmp #1
	bne @wr
	lda au_rt
	cmp #3
	bcs @wr
	lda au_c_pl,x
	sta au_p1
	lda au_c_ph,x
	sta au_p1+1
	ldy #0
	lda (au_p1),y
	cmp #$60
	bcc @cut
	cmp #$63
	bcc @wr
@cut:	lda au_ctl
	and #$fe
	sta au_ctl
	sty au_ad
	sty au_sr
@wr:	ldy au_ro,x
	lda au_tl
	sta au_regs,y
	lda au_th
	sta au_regs+1,y
	lda au_tmp
	sta au_regs+2,y
	lda au_tmp2
	sta au_regs+3,y
	lda au_ctl
	sta au_regs+4,y
	lda au_ad
	sta au_regs+5,y
	lda au_sr
	sta au_regs+6,y
	rts
au_ro:	.byte 0,7,14,25,32,39

; ---------------------------------------------------------------- filters
au_filter:
	ldx #0
	ldy #24
	jsr @one
	ldx #1
	ldy #32
@one:	sty au_tmp2
	lda (au_p0),y
	sta au_tmp			; cutoff
	iny
	clc
	lda au_flo,x
	adc (au_p0),y
	sta au_flo,x
	lda au_fhi,x
	adc #0
	sta au_fhi,x
	asl
	bcc @t
	eor #$ff
@t:	sta au_m1
	iny
	lda (au_p0),y			; lfo depth /256
	beq @nl
	sty au_n
	jsr au_mul
	jsr @sat
	ldy au_n
@nl:	; intensity
	lda au_effl
	asl
	asl
	asl
	sta au_x
	asl
	adc au_x
	jsr @sat
	; filter envelope from the master voice
	tya
	clc
	adc #5
	tay
	lda (au_p0),y
	stx au_x
	tax
	lda au_c_age,x
	ldx au_x
	sta au_m1
	dey
	dey
	dey
	lda (au_p0),y			; +4: speed
	sty au_n
	jsr au_mul
	tay				; overflow -> 0
	bne @ne
	ldy au_n
	dey
	lda (au_p0),y			; +3: amount
	sec
	sbc au_m0
	bcc @ne
	jsr @sat
@ne:	lda au_n
	clc
	adc #1
	tay
	lda (au_p0),y			; +5: res/route
	sta au_ad
	iny
	lda (au_p0),y			; +6: mode/vol
	sta au_sr
	lda au_lowamt
	beq @norm
	lda au_ad
	and #$70
	ora #7
	sta au_ad
	lda au_sr
	and #$0f
	ora #$10
	sta au_sr
	lda #$ff
	sec
	sbc au_lowamt
	cmp au_tmp
	bcs @norm
	sta au_tmp
@norm:	txa
	beq @l
	ldx #25
@l:	lda #0
	sta au_regs+21,x
	lda au_tmp
	sta au_regs+22,x
	lda au_ad
	sta au_regs+23,x
	lda au_sr
	sta au_regs+24,x
	rts
@sat:	clc
	adc au_tmp
	bcc @s1
	lda #$ff
@s1:	sta au_tmp
	rts

; ---------------------------------------------------------------- effects
au_sfxrun:
	ldx #1
@l:	lda au_s_prio,x
	beq @n
	jsr @do
@n:	dex
	bpl @l
	rts
@do:	ldy au_sch,x
	lda #1
	sta au_c_mut,y
	lda au_sreg,x
	sta au_x
	lda au_s_hr,x
	beq @go
	dec au_s_hr,x
	ldy au_x
	lda #0
	sta au_regs+4,y
	sta au_regs+5,y
	sta au_regs+6,y
	jmp @route
@end:	sta au_s_prio,x
	rts
@go:	lda au_s_cnt,x
	bne @cont
	ldy au_s_seg,x
	inc au_s_seg,x
	lda au_g_ctl,y
	beq @end
	pha
	and #$f7
	sta au_s_ctl,x
	lsr
	bcs @pr
	lda #1
	sta au_s_prio,x
@pr:	lda au_g_len,y
	sta au_s_cnt,x
	lda au_g_dt,y
	sta au_s_dt,x
	pla
	and #8
	beq @raw
	lda au_g_f,y			; note
	tay
	lda au_ftl,y
	sta au_s_fl,x
	lda au_fth,y
	sta au_s_fh,x
	jmp @cont
@raw:	lda au_g_f,y
	beq @cont
	sta au_s_fh,x
	lda #0
	sta au_s_fl,x
@cont:	dec au_s_cnt,x
	ldy au_x
	lda au_s_fl,x
	sta au_regs,y
	lda au_s_fh,x
	sta au_regs+1,y
	txa
	beq @dt				; right chip slightly higher
	lda au_s_fh,x
	lsr
	clc
	adc au_regs,y
	sta au_regs,y
	bcc @dt
	lda au_s_fh,x
	adc #0
	sta au_regs+1,y
@dt:	lda au_s_dt,x			; freq += delta * 32
	sta au_tl
	and #$80
	beq @po
	lda #$ff
@po:	sta au_th
	ldy #5
@sh:	asl au_tl
	rol au_th
	dey
	bne @sh
	clc
	lda au_tl
	adc au_s_fl,x
	sta au_s_fl,x
	lda au_th
	adc au_s_fh,x
	sta au_s_fh,x
	ldy au_s_id,x
	lda au_sfx_vr,y
	pha
	lsr
	lsr
	lsr
	lsr
	sta au_m1
	lda au_s_vol,x
	jsr au_mul
	lda au_m0
	clc
	adc #15
	and #$f0
	sta au_sr
	pla
	and #15
	ora au_sr
	ldy au_x
	sta au_regs+6,y
	lda #0
	sta au_regs+5,y
	lda au_s_ctl,x
	sta au_regs+4,y
	lda au_s_cnt,x			; moving pulse width
	asl
	asl
	asl
	sta au_regs+2,y
	lda #6
	sta au_regs+3,y
@route:	lda au_lowamt			; effects bypass the filter
	bne @rx
	ldy au_froute,x
	lda au_regs,y
	and #$fb
	sta au_regs,y
@rx:	rts
au_sch:	.byte 2,5
au_sreg:	.byte 14,39
au_froute:	.byte 23,48
.segment "RODATA"
au_ftl:
	.byte $16,$27,$39,$4b,$5f,$74,$8a,$a1,$ba,$d4,$f0,$0e,$2d,$4e,$71,$96
	.byte $be,$e7,$14,$42,$74,$a9,$e0,$1b,$5a,$9c,$e2,$2d,$7b,$cf,$27,$85
	.byte $e8,$51,$c1,$37,$b4,$38,$c4,$59,$f7,$9d,$4e,$0a,$d0,$a2,$81,$6d
	.byte $67,$70,$89,$b2,$ed,$3b,$9c,$13,$a0,$45,$02,$da,$ce,$e0,$11,$64
	.byte $da,$76,$39,$26,$40,$89,$04,$b4,$9c,$c0,$23,$c8,$b4,$eb,$72,$4c
	.byte $80,$12,$08,$68,$39,$80,$45,$90,$68,$d6,$e3,$99,$00,$24,$10,$ff
au_fth:
	.byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$02,$02,$02,$02,$02
	.byte $02,$02,$03,$03,$03,$03,$03,$04,$04,$04,$04,$05,$05,$05,$06,$06
	.byte $06,$07,$07,$08,$08,$09,$09,$0a,$0a,$0b,$0c,$0d,$0d,$0e,$0f,$10
	.byte $11,$12,$13,$14,$15,$17,$18,$1a,$1b,$1d,$1f,$20,$22,$24,$27,$29
	.byte $2b,$2e,$31,$34,$37,$3a,$3e,$41,$45,$49,$4e,$52,$57,$5c,$62,$68
	.byte $6e,$75,$7c,$83,$8b,$93,$9c,$a5,$af,$b9,$c4,$d0,$dd,$ea,$f8,$ff
au_oct:
	.byte $0c,$18,$24,$30,$3c,$48,$54
au_chords:
	.byte $00,$03,$07,$0c,$00,$04,$07,$0c,$00,$03,$07,$0a,$00,$04,$07,$0b
	.byte $00,$02,$07,$0c,$00,$05,$07,$0c,$00,$03,$06,$09,$00,$04,$07,$0e
	.byte $00,$03,$07,$0e,$00,$04,$07,$0a,$00,$07,$0c,$13,$00,$04,$08,$0c
au_wave:
	.byte $81,$41,$11,$11,$11,$11,$10,$00,$81,$41,$81,$41,$81,$80,$00,$81
	.byte $80,$00,$81,$81,$00,$81,$11,$11,$11,$11,$10,$00,$81,$11,$11,$11
	.byte $11,$10,$00,$81,$81,$81,$00,$81,$80,$81,$80,$81,$80,$00,$81,$41
	.byte $41,$00,$41,$21,$41,$00,$11,$00,$21,$21,$41,$00,$81,$21,$41,$21
	.byte $00,$41,$00,$81,$11,$00,$11,$11,$11,$00,$41,$11,$11,$11,$11,$00
	.byte $41,$41,$41,$41,$00,$21,$41,$41,$41,$41,$41,$00,$21,$00,$15,$15
	.byte $00,$15,$43,$43,$43,$43,$43,$43,$43,$43,$00,$43,$43,$43,$43,$43
	.byte $43,$43,$43,$43,$00,$11,$11,$11,$11,$00,$21,$41,$00
au_warp:
	.byte $cc,$b2,$aa,$a4,$9f,$9b,$98,$06,$d2,$b5,$ce,$af,$d0,$d4,$0d,$de
	.byte $df,$10,$df,$dc,$13,$c6,$ba,$b7,$b4,$b1,$ae,$1a,$c2,$b2,$ae,$ab
	.byte $a8,$a5,$21,$da,$df,$d7,$24,$d0,$d0,$d1,$d0,$cf,$cf,$2c,$ca,$0c
	.byte $00,$30,$0c,$00,$00,$34,$00,$36,$0c,$00,$00,$3a,$d6,$0c,$00,$00
	.byte $3e,$00,$41,$da,$00,$44,$18,$0c,$00,$48,$18,$13,$0c,$00,$0c,$4d
	.byte $40,$41,$42,$43,$50,$40,$41,$42,$44,$43,$42,$55,$00,$5c,$0c,$00
	.byte $5f,$07,$0c,$09,$07,$04,$02,$00,$02,$05,$66,$1e,$1a,$17,$15,$13
	.byte $11,$10,$0e,$10,$72,$7d,$00,$7f,$7e,$78,$00,$0c,$7a
au_wdl:
	.byte $00,$00,$00,$00,$01,$01,$08,$00,$00,$00,$00,$00,$01,$08,$00,$01
	.byte $08,$00,$00,$08,$00,$00,$01,$01,$02,$03,$08,$00,$00,$01,$01,$02
	.byte $03,$08,$00,$01,$02,$08,$00,$00,$00,$00,$00,$02,$08,$00,$00,$00
	.byte $62,$00,$00,$01,$62,$00,$62,$00,$00,$01,$62,$00,$00,$00,$02,$00
	.byte $00,$62,$00,$00,$62,$00,$00,$01,$62,$00,$00,$00,$01,$02,$00,$00
	.byte $00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$01,$00,$62,$00,$00,$62
	.byte $00,$00,$00,$00,$00,$00,$01,$02,$01,$01,$00,$00,$00,$00,$00,$01
	.byte $01,$02,$02,$02,$00,$01,$07,$02,$62,$00,$01,$01,$00
au_i_wt:
	.byte $00,$08,$0f,$12,$15,$1c,$23,$27,$0f,$15,$00,$2e,$32,$2e,$36,$38
	.byte $3c,$41,$43,$46,$4a,$41,$41,$50,$55,$5c,$5e,$61,$6b,$50,$75,$7a
au_i_ad:
	.byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$09,$08,$06,$0a,$09
	.byte $0a,$3a,$2a,$0a,$07,$06,$00,$08,$7a,$6a,$09,$08,$09,$05,$49,$07
au_i_sr:
	.byte $f7,$c8,$64,$78,$e8,$f9,$ab,$a7,$43,$96,$f7,$a5,$85,$54,$c8,$a8
	.byte $b8,$9a,$ca,$5a,$29,$26,$77,$67,$8b,$8b,$99,$97,$a6,$36,$ba,$55
au_i_pw:
	.byte $80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$60,$40,$50,$80,$50
	.byte $60,$30,$80,$80,$80,$30,$28,$40,$40,$80,$80,$70,$60,$60,$80,$50
au_i_ps:
	.byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$03,$05,$04,$00,$02
	.byte $03,$02,$00,$00,$00,$06,$04,$05,$03,$00,$00,$07,$06,$06,$00,$05
au_i_pd:
	.byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$30,$50,$40,$00,$50
	.byte $40,$60,$00,$00,$00,$40,$50,$40,$50,$00,$00,$40,$40,$30,$00,$40
au_i_vd:
	.byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$03
	.byte $03,$03,$04,$02,$00,$00,$00,$00,$00,$02,$03,$00,$00,$00,$03,$00
au_i_vw:
	.byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0e
	.byte $0e,$12,$0e,$08,$00,$00,$00,$00,$00,$14,$0e,$00,$00,$00,$10,$00
au_i_gl:
	.byte $08,$06,$02,$05,$0a,$0b,$08,$07,$02,$06,$08,$00,$00,$05,$00,$00
	.byte $00,$00,$00,$00,$00,$00,$04,$00,$00,$00,$00,$00,$00,$07,$00,$09
au_i_lay:
	.byte $00,$01,$02,$02,$01,$01,$01,$01,$03,$03,$00,$00,$00,$00,$00,$00
	.byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
au_i_det:
	.byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$02,$02,$02,$01,$02
	.byte $03,$02,$03,$03,$04,$03,$03,$03,$04,$05,$00,$00,$00,$04,$02,$03
au_sfx_prio:
	.byte $02,$04,$07,$08,$05,$0a,$09,$03,$03,$0a,$07,$05,$08,$09
au_sfx_vr:
	.byte $33,$b5,$fa,$fb,$b6,$fb,$fc,$54,$73,$c9,$a9,$96,$ec,$fa
au_sfx_seg:
	.byte $00,$03,$08,$0e,$15,$1b,$23,$28,$2b,$2f,$35,$3e,$43,$4b
au_g_ctl:
	.byte $19,$10,$00,$81,$41,$81,$80,$00,$81,$41,$81,$81,$80,$00,$81,$41
	.byte $81,$81,$81,$80,$00,$19,$19,$19,$19,$18,$00,$81,$21,$81,$21,$81
	.byte $21,$20,$00,$21,$81,$81,$80,$00,$41,$40,$00,$49,$49,$40,$00,$81
	.byte $81,$21,$11,$10,$00,$19,$49,$19,$49,$19,$49,$19,$18,$00,$49,$48
	.byte $49,$48,$00,$81,$81,$81,$81,$81,$81,$80,$00,$21,$81,$21,$81,$21
	.byte $81,$41,$81,$21,$20,$00
au_g_f:
	.byte $58,$00,$00,$70,$2a,$48,$00,$00,$90,$1a,$48,$18,$10,$00,$80,$14
	.byte $30,$20,$24,$0c,$00,$4c,$51,$55,$58,$5d,$00,$a0,$30,$30,$20,$18
	.byte $10,$00,$00,$08,$f0,$c0,$40,$00,$1a,$00,$00,$51,$58,$00,$00,$06
	.byte $00,$90,$20,$00,$00,$45,$4c,$53,$4c,$51,$58,$5f,$58,$00,$45,$45
	.byte $41,$41,$00,$d0,$30,$18,$1c,$0a,$0c,$06,$00,$05,$14,$0b,$10,$0a
	.byte $0e,$08,$0c,$06,$00,$00
au_g_dt:
	.byte $a6,$a6,$00,$c4,$c4,$c4,$c4,$00,$00,$d8,$ea,$fa,$fc,$00,$00,$f2
	.byte $ec,$1e,$f2,$fd,$00,$00,$00,$00,$00,$00,$00,$00,$c4,$e2,$d8,$f4
	.byte $f2,$fc,$00,$46,$a6,$ce,$f7,$00,$e2,$e2,$00,$00,$00,$00,$00,$18
	.byte $5a,$88,$64,$78,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.byte $00,$00,$00,$00,$d8,$14,$f2,$06,$fd,$00,$00,$14,$00,$fb,$00,$fb
	.byte $00,$fd,$fc,$fe,$fe,$00
au_g_len:
	.byte $02,$02,$00,$01,$02,$02,$03,$00,$02,$03,$08,$08,$10,$00,$01,$04
	.byte $06,$03,$10,$1e,$00,$02,$02,$02,$02,$08,$00,$02,$06,$04,$07,$06
	.byte $09,$0e,$00,$0a,$03,$18,$22,$00,$03,$04,$00,$01,$01,$03,$00,$0c
	.byte $0a,$06,$0c,$0a,$00,$02,$02,$02,$02,$03,$02,$03,$10,$00,$04,$03
	.byte $05,$08,$00,$02,$03,$04,$0c,$08,$0e,$28,$00,$06,$01,$05,$01,$06
	.byte $01,$08,$03,$0a,$14,$00
au_patl:
	.byte <au_pt0
	.byte <au_pt1
	.byte <au_pt2
	.byte <au_pt3
	.byte <au_pt4
	.byte <au_pt5
	.byte <au_pt6
	.byte <au_pt7
	.byte <au_pt8
	.byte <au_pt9
	.byte <au_pt10
	.byte <au_pt11
	.byte <au_pt12
	.byte <au_pt13
	.byte <au_pt14
	.byte <au_pt15
	.byte <au_pt16
	.byte <au_pt17
	.byte <au_pt18
	.byte <au_pt19
	.byte <au_pt20
	.byte <au_pt21
	.byte <au_pt22
	.byte <au_pt23
	.byte <au_pt24
	.byte <au_pt25
	.byte <au_pt26
	.byte <au_pt27
	.byte <au_pt28
	.byte <au_pt29
	.byte <au_pt30
	.byte <au_pt31
	.byte <au_pt32
	.byte <au_pt33
	.byte <au_pt34
	.byte <au_pt35
	.byte <au_pt36
	.byte <au_pt37
	.byte <au_pt38
	.byte <au_pt39
	.byte <au_pt40
	.byte <au_pt41
	.byte <au_pt42
	.byte <au_pt43
	.byte <au_pt44
	.byte <au_pt45
	.byte <au_pt46
	.byte <au_pt47
	.byte <au_pt48
	.byte <au_pt49
	.byte <au_pt50
	.byte <au_pt51
	.byte <au_pt52
	.byte <au_pt53
	.byte <au_pt54
	.byte <au_pt55
	.byte <au_pt56
	.byte <au_pt57
	.byte <au_pt58
	.byte <au_pt59
	.byte <au_pt60
	.byte <au_pt61
	.byte <au_pt62
	.byte <au_pt63
	.byte <au_pt64
	.byte <au_pt65
	.byte <au_pt66
	.byte <au_pt67
	.byte <au_pt68
	.byte <au_pt69
	.byte <au_pt70
	.byte <au_pt71
	.byte <au_pt72
	.byte <au_pt73
	.byte <au_pt74
	.byte <au_pt75
	.byte <au_pt76
	.byte <au_pt77
	.byte <au_pt78
	.byte <au_pt79
	.byte <au_pt80
	.byte <au_pt81
	.byte <au_pt82
	.byte <au_pt83
	.byte <au_pt84
	.byte <au_pt85
	.byte <au_pt86
	.byte <au_pt87
	.byte <au_pt88
	.byte <au_pt89
	.byte <au_pt90
	.byte <au_pt91
	.byte <au_pt92
	.byte <au_pt93
	.byte <au_pt94
	.byte <au_pt95
	.byte <au_pt96
	.byte <au_pt97
	.byte <au_pt98
	.byte <au_pt99
au_path:
	.byte >au_pt0
	.byte >au_pt1
	.byte >au_pt2
	.byte >au_pt3
	.byte >au_pt4
	.byte >au_pt5
	.byte >au_pt6
	.byte >au_pt7
	.byte >au_pt8
	.byte >au_pt9
	.byte >au_pt10
	.byte >au_pt11
	.byte >au_pt12
	.byte >au_pt13
	.byte >au_pt14
	.byte >au_pt15
	.byte >au_pt16
	.byte >au_pt17
	.byte >au_pt18
	.byte >au_pt19
	.byte >au_pt20
	.byte >au_pt21
	.byte >au_pt22
	.byte >au_pt23
	.byte >au_pt24
	.byte >au_pt25
	.byte >au_pt26
	.byte >au_pt27
	.byte >au_pt28
	.byte >au_pt29
	.byte >au_pt30
	.byte >au_pt31
	.byte >au_pt32
	.byte >au_pt33
	.byte >au_pt34
	.byte >au_pt35
	.byte >au_pt36
	.byte >au_pt37
	.byte >au_pt38
	.byte >au_pt39
	.byte >au_pt40
	.byte >au_pt41
	.byte >au_pt42
	.byte >au_pt43
	.byte >au_pt44
	.byte >au_pt45
	.byte >au_pt46
	.byte >au_pt47
	.byte >au_pt48
	.byte >au_pt49
	.byte >au_pt50
	.byte >au_pt51
	.byte >au_pt52
	.byte >au_pt53
	.byte >au_pt54
	.byte >au_pt55
	.byte >au_pt56
	.byte >au_pt57
	.byte >au_pt58
	.byte >au_pt59
	.byte >au_pt60
	.byte >au_pt61
	.byte >au_pt62
	.byte >au_pt63
	.byte >au_pt64
	.byte >au_pt65
	.byte >au_pt66
	.byte >au_pt67
	.byte >au_pt68
	.byte >au_pt69
	.byte >au_pt70
	.byte >au_pt71
	.byte >au_pt72
	.byte >au_pt73
	.byte >au_pt74
	.byte >au_pt75
	.byte >au_pt76
	.byte >au_pt77
	.byte >au_pt78
	.byte >au_pt79
	.byte >au_pt80
	.byte >au_pt81
	.byte >au_pt82
	.byte >au_pt83
	.byte >au_pt84
	.byte >au_pt85
	.byte >au_pt86
	.byte >au_pt87
	.byte >au_pt88
	.byte >au_pt89
	.byte >au_pt90
	.byte >au_pt91
	.byte >au_pt92
	.byte >au_pt93
	.byte >au_pt94
	.byte >au_pt95
	.byte >au_pt96
	.byte >au_pt97
	.byte >au_pt98
	.byte >au_pt99
au_endpat:
	.byte $ff
au_pt0:
	.byte $ae,$8d,$15,$62,$81,$61,$8d,$11,$62,$81,$61,$8f,$15,$ff
au_pt1:
	.byte $62,$83,$60,$be,$81,$34,$62,$80,$60,$34,$60,$84,$34,$62,$83,$60
	.byte $62,$81,$60,$30,$62,$80,$60,$30,$60,$86,$34,$62,$93,$60,$ff
au_pt2:
	.byte $b4,$62,$8b,$60,$80,$4c,$47,$48,$43,$62,$8b,$60,$80,$45,$48,$4c
	.byte $53,$8f,$51,$ff
au_pt3:
	.byte $b8,$8d,$6c,$62,$81,$60,$8d,$6c,$62,$81,$60,$8f,$6c,$ff
au_pt4:
	.byte $b8,$8d,$6e,$62,$81,$60,$8d,$6d,$62,$81,$60,$8f,$6f,$ff
au_pt5:
	.byte $ae,$8d,$21,$62,$81,$61,$8d,$1d,$62,$81,$61,$8f,$21,$ff
au_pt6:
	.byte $62,$8f,$60,$ff
au_pt7:
	.byte $b2,$8b,$40,$81,$3e,$3c,$87,$39,$62,$81,$3b,$3c,$83,$40,$8b,$43
	.byte $83,$40,$89,$3e,$81,$3b,$3c,$3e,$8b,$40,$81,$43,$40,$87,$45,$83
	.byte $43,$40,$87,$41,$83,$3e,$41,$87,$40,$62,$44,$ff
au_pt8:
	.byte $af,$85,$45,$81,$47,$87,$48,$85,$45,$81,$43,$87,$40,$85,$43,$81
	.byte $45,$83,$43,$40,$8b,$3e,$62,$83,$60,$85,$41,$81,$43,$87,$45,$85
	.byte $48,$81,$47,$83,$45,$40,$87,$44,$83,$47,$62,$4a,$48,$62,$47,$87
	.byte $45,$ff
au_pt9:
	.byte $ae,$89,$68,$81,$68,$83,$6a,$ff
au_pt10:
	.byte $ab,$85,$68,$81,$6c,$83,$68,$81,$6a,$6c,$ff
au_pt11:
	.byte $b5,$80,$70,$71,$72,$73,$72,$71,$74,$72,$71,$73,$72,$70,$71,$72
	.byte $73,$75,$ff
au_pt12:
	.byte $b5,$80,$72,$73,$75,$74,$73,$72,$71,$70,$73,$71,$74,$72,$75,$73
	.byte $72,$71,$ff
au_pt13:
	.byte $b4,$82,$74,$76,$75,$73,$83,$74,$ff
au_pt14:
	.byte $62,$81,$60,$b4,$82,$73,$75,$72,$74,$81,$71,$ff
au_pt15:
	.byte $b8,$8f,$6c,$ff
au_pt16:
	.byte $b8,$8f,$6d,$ff
au_pt17:
	.byte $85,$e0,$81,$e8,$85,$e1,$81,$e8,$ff
au_pt18:
	.byte $b9,$87,$72,$73,$ff
au_pt19:
	.byte $b3,$83,$74,$76,$75,$77,$ff
au_pt20:
	.byte $af,$82,$40,$43,$83,$47,$81,$45,$43,$42,$85,$40,$81,$3b,$83,$3e
	.byte $62,$40,$82,$43,$40,$83,$3c,$81,$3e,$40,$43,$85,$42,$81,$40,$83
	.byte $3e,$42,$82,$40,$43,$83,$47,$81,$4a,$47,$45,$85,$47,$81,$45,$83
	.byte $43,$3e,$82,$40,$43,$83,$48,$81,$47,$45,$43,$ff
au_pt21:
	.byte $85,$42,$62,$81,$3f,$87,$3b,$ff
au_pt22:
	.byte $83,$42,$47,$62,$87,$4b,$ff
au_pt23:
	.byte $b0,$83,$45,$48,$81,$47,$45,$83,$40,$85,$43,$81,$40,$83,$3c,$40
	.byte $47,$4a,$81,$48,$47,$83,$43,$85,$45,$81,$42,$83,$3e,$42,$82,$48
	.byte $47,$81,$45,$83,$40,$45,$82,$40,$43,$81,$48,$87,$43,$82,$42,$45
	.byte $81,$4a,$83,$45,$4a,$85,$4b,$81,$47,$83,$42,$47,$ff
au_pt24:
	.byte $b1,$85,$3b,$89,$40,$87,$37,$3b,$85,$40,$89,$37,$87,$39,$3e,$85
	.byte $3b,$89,$40,$87,$3e,$3b,$85,$3c,$89,$40,$87,$3f,$42,$ff
au_pt25:
	.byte $81,$e0,$ab,$80,$68,$68,$81,$6c,$68,$e1,$80,$68,$6c,$81,$6b,$6c
	.byte $ff
au_pt26:
	.byte $81,$e0,$ab,$68,$80,$e2,$68,$81,$e3,$e1,$80,$68,$6c,$e2,$e8,$81
	.byte $e3,$ff
au_pt27:
	.byte $81,$e0,$ab,$68,$6c,$e1,$80,$e4,$e4,$81,$e5,$80,$e1,$e1,$81,$e1
	.byte $ff
au_pt28:
	.byte $ab,$85,$68,$81,$68,$83,$6a,$6c,$ff
au_pt29:
	.byte $83,$e0,$81,$e2,$e8,$83,$e7,$81,$e2,$e8,$ff
au_pt30:
	.byte $b3,$62,$83,$60,$81,$75,$76,$83,$77,$81,$76,$74,$ff
au_pt31:
	.byte $62,$82,$60,$ff
au_pt32:
	.byte $62,$8c,$60,$ff
au_pt33:
	.byte $b3,$85,$42,$47,$83,$49,$87,$4a,$83,$47,$43,$85,$45,$42,$83,$3e
	.byte $87,$40,$83,$3d,$40,$85,$42,$47,$83,$4a,$4c,$4a,$87,$47,$85,$43
	.byte $47,$83,$4c,$87,$49,$46,$ff
au_pt34:
	.byte $b0,$83,$4a,$81,$47,$43,$87,$3e,$83,$49,$81,$45,$40,$83,$3d,$40
	.byte $81,$42,$47,$4a,$4e,$83,$4c,$4a,$89,$45,$62,$81,$60,$83,$42,$47
	.byte $81,$4a,$4c,$87,$4a,$83,$49,$81,$4c,$4e,$87,$4c,$85,$49,$45,$83
	.byte $42,$8d,$47,$62,$81,$60,$ff
au_pt35:
	.byte $b2,$80,$3b,$3e,$42,$47,$83,$45,$87,$42,$80,$43,$47,$4a,$4f,$83
	.byte $4e,$87,$4a,$80,$42,$45,$4a,$4e,$83,$4c,$87,$4a,$80,$40,$45,$49
	.byte $4c,$83,$49,$87,$45,$ff
au_pt36:
	.byte $81,$e0,$ad,$68,$6c,$68,$e1,$68,$6c,$68,$ff
au_pt37:
	.byte $81,$e0,$80,$e2,$e8,$81,$e3,$e2,$e1,$80,$e2,$e8,$81,$e3,$e2,$ff
au_pt38:
	.byte $81,$e0,$ad,$68,$80,$e4,$e4,$81,$e4,$e5,$80,$e5,$e5,$e1,$e1,$81
	.byte $e1,$ff
au_pt39:
	.byte $ab,$87,$68,$83,$6a,$6c,$ff
au_pt40:
	.byte $b4,$80,$74,$72,$73,$75,$76,$74,$75,$73,$78,$76,$75,$76,$74,$75
	.byte $72,$73,$ff
au_pt41:
	.byte $b4,$80,$76,$75,$74,$73,$78,$76,$75,$74,$75,$73,$72,$74,$75,$76
	.byte $73,$75,$ff
au_pt42:
	.byte $b9,$8f,$71,$ff
au_pt43:
	.byte $bf,$81,$70,$72,$73,$72,$75,$72,$73,$72,$ff
au_pt44:
	.byte $62,$81,$60,$ff
au_pt45:
	.byte $62,$8d,$60,$ff
au_pt46:
	.byte $ba,$62,$81,$60,$80,$3c,$3f,$81,$41,$80,$42,$41,$81,$3f,$3c,$3a
	.byte $3c,$62,$83,$60,$81,$37,$3a,$85,$3c,$62,$81,$60,$60,$80,$3c,$3f
	.byte $82,$41,$80,$3f,$81,$3c,$3f,$41,$3c,$45,$80,$43,$41,$83,$3f,$81
	.byte $3c,$3f,$83,$41,$82,$44,$43,$81,$3f,$83,$3c,$81,$3f,$44,$82,$43
	.byte $41,$81,$3e,$83,$3b,$81,$3e,$41,$3f,$80,$41,$42,$81,$41,$3f,$3c
	.byte $3a,$37,$3a,$89,$3c,$62,$85,$60,$ff
au_pt47:
	.byte $bb,$82,$24,$24,$81,$27,$29,$2a,$29,$27,$82,$24,$22,$85,$24,$62
	.byte $83,$60,$82,$29,$29,$81,$2c,$2d,$30,$2d,$29,$82,$29,$27,$85,$29
	.byte $62,$83,$60,$ff
au_pt48:
	.byte $81,$e0,$62,$80,$60,$ac,$6c,$81,$68,$80,$6b,$6c,$81,$e1,$80,$68
	.byte $6b,$81,$e0,$80,$6c,$6a,$ff
au_pt49:
	.byte $82,$e0,$ac,$80,$68,$62,$81,$60,$80,$6c,$6b,$81,$e1,$62,$80,$60
	.byte $68,$81,$68,$80,$6a,$6b,$ff
au_pt50:
	.byte $81,$e0,$80,$e2,$e8,$81,$e3,$80,$e2,$e8,$81,$e1,$80,$e2,$e8,$81
	.byte $e0,$e3,$ff
au_pt51:
	.byte $82,$e0,$80,$e8,$81,$e2,$80,$e9,$e3,$81,$e1,$80,$e2,$e9,$e4,$e4
	.byte $81,$e5,$ff
au_pt52:
	.byte $bd,$62,$81,$60,$80,$71,$62,$82,$60,$81,$71,$62,$82,$60,$80,$71
	.byte $62,$81,$60,$71,$ff
au_pt53:
	.byte $bd,$62,$83,$60,$80,$71,$60,$72,$62,$84,$60,$81,$71,$60,$ff
au_pt54:
	.byte $b5,$80,$70,$60,$73,$60,$72,$73,$60,$74,$60,$72,$73,$60,$74,$60
	.byte $73,$72,$ff
au_pt55:
	.byte $b1,$85,$6f,$81,$6e,$87,$71,$ff
au_pt56:
	.byte $be,$62,$87,$60,$82,$70,$62,$80,$60,$83,$6e,$ff
au_pt57:
	.byte $b3,$62,$8b,$60,$80,$73,$72,$71,$70,$ff
au_pt58:
	.byte $b0,$81,$39,$83,$3e,$81,$40,$83,$41,$81,$40,$3e,$85,$41,$81,$3e
	.byte $87,$3a,$81,$39,$3c,$83,$41,$81,$43,$85,$45,$43,$81,$40,$87,$3c
	.byte $81,$3e,$40,$83,$41,$81,$45,$43,$83,$41,$85,$4a,$81,$48,$83,$46
	.byte $41,$82,$43,$45,$81,$46,$83,$43,$40,$8b,$45,$81,$3d,$40,$ff
au_pt59:
	.byte $b0,$81,$41,$46,$87,$4a,$81,$48,$46,$85,$48,$81,$43,$83,$40,$43
	.byte $81,$45,$4a,$87,$4d,$81,$4c,$4a,$85,$48,$81,$45,$87,$41,$81,$46
	.byte $4a,$85,$4f,$81,$4a,$83,$46,$85,$4d,$81,$4a,$83,$46,$4a,$4c,$81
	.byte $48,$43,$83,$48,$4c,$87,$49,$83,$4c,$45,$ff
au_pt60:
	.byte $b1,$87,$41,$45,$3e,$41,$45,$48,$40,$43,$41,$45,$46,$3e,$40,$43
	.byte $3d,$40,$ff
au_pt61:
	.byte $81,$e0,$ab,$80,$68,$68,$81,$6c,$80,$68,$68,$81,$e1,$80,$68,$68
	.byte $81,$6c,$80,$6a,$6c,$ff
au_pt62:
	.byte $81,$e0,$ab,$80,$68,$68,$81,$e3,$80,$e2,$68,$81,$e1,$80,$68,$e2
	.byte $81,$e3,$80,$e8,$e8,$ff
au_pt63:
	.byte $83,$e6,$81,$e1,$80,$e1,$e1,$81,$e4,$80,$e4,$e4,$81,$e5,$80,$e1
	.byte $e1,$ff
au_pt64:
	.byte $ac,$81,$68,$68,$6c,$68,$6a,$68,$6c,$6b,$ff
au_pt65:
	.byte $83,$e0,$81,$e2,$e8,$e0,$e0,$e7,$e8,$ff
au_pt66:
	.byte $bf,$81,$70,$70,$72,$70,$73,$72,$71,$72,$ff
au_pt67:
	.byte $b2,$87,$72,$83,$73,$75,$8b,$75,$83,$74,$87,$76,$83,$75,$74,$8d
	.byte $75,$62,$81,$60,$ff
au_pt68:
	.byte $b9,$8f,$70,$72,$71,$72,$ff
au_pt69:
	.byte $b0,$81,$40,$41,$40,$60,$3a,$3b,$62,$83,$60,$81,$40,$41,$43,$60
	.byte $41,$85,$40,$81,$41,$43,$41,$60,$3c,$3d,$62,$83,$60,$40,$62,$41
	.byte $62,$40,$62,$3f,$ff
au_pt70:
	.byte $af,$85,$47,$81,$46,$83,$47,$4c,$85,$4a,$81,$47,$87,$43,$85,$48
	.byte $81,$47,$83,$45,$41,$85,$46,$81,$49,$87,$4c,$85,$4c,$81,$4b,$83
	.byte $4c,$47,$82,$4a,$4a,$81,$49,$83,$47,$43,$82,$48,$48,$81,$47,$83
	.byte $45,$48,$46,$49,$4c,$62,$4f,$ff
au_pt71:
	.byte $81,$e0,$ab,$80,$68,$68,$81,$e0,$80,$68,$68,$81,$e1,$80,$68,$6c
	.byte $81,$68,$80,$68,$68,$ff
au_pt72:
	.byte $81,$e0,$80,$e2,$ab,$68,$81,$e0,$e2,$e1,$80,$e2,$e8,$81,$e3,$80
	.byte $68,$e8,$ff
au_pt73:
	.byte $81,$e6,$80,$e5,$e5,$81,$e4,$e5,$80,$e1,$e1,$e4,$e4,$81,$e5,$e5
	.byte $ff
au_pt74:
	.byte $83,$e0,$bc,$81,$68,$68,$83,$e1,$68,$ff
au_pt75:
	.byte $83,$e0,$81,$e9,$e2,$83,$e7,$81,$e5,$e2,$ff
au_pt76:
	.byte $bc,$85,$6c,$81,$6c,$83,$6c,$6b,$ff
au_pt77:
	.byte $bd,$81,$70,$62,$80,$60,$71,$62,$81,$60,$70,$62,$82,$60,$80,$71
	.byte $62,$81,$60,$72,$ff
au_pt78:
	.byte $bd,$62,$81,$60,$80,$70,$60,$81,$72,$60,$80,$71,$62,$82,$60,$81
	.byte $70,$60,$ff
au_pt79:
	.byte $b6,$80,$70,$71,$72,$73,$72,$71,$70,$71,$70,$71,$72,$74,$73,$72
	.byte $71,$72,$ff
au_pt80:
	.byte $b9,$87,$6c,$6d,$ff
au_pt81:
	.byte $be,$8b,$6f,$62,$83,$60,$ff
au_pt82:
	.byte $b0,$81,$3e,$42,$45,$83,$4a,$81,$45,$4a,$4c,$4a,$47,$43,$83,$47
	.byte $81,$4a,$83,$4f,$82,$4c,$4a,$81,$4c,$83,$4e,$4c,$93,$4e,$62,$8b
	.byte $60,$ff
au_pt83:
	.byte $b1,$81,$36,$39,$3e,$83,$42,$81,$3e,$42,$45,$87,$3b,$43,$82,$39
	.byte $39,$81,$39,$83,$3d,$3d,$93,$45,$62,$8b,$60,$ff
au_pt84:
	.byte $81,$e0,$ab,$68,$6c,$68,$e1,$68,$6c,$68,$ff
au_pt85:
	.byte $83,$e6,$ab,$8f,$68,$62,$8b,$60,$ff
au_pt86:
	.byte $81,$e0,$e2,$e3,$e2,$e1,$e2,$80,$e1,$e1,$e1,$e1,$ff
au_pt87:
	.byte $b4,$83,$73,$74,$75,$76,$8f,$78,$ff
au_pt88:
	.byte $b2,$85,$40,$81,$3e,$87,$3c,$85,$39,$81,$37,$62,$87,$35,$83,$35
	.byte $39,$62,$3e,$3c,$93,$39,$62,$8b,$60,$ff
au_pt89:
	.byte $ae,$8f,$68,$ff
au_pt90:
	.byte $ae,$8f,$6c,$ff
au_pt91:
	.byte $b3,$80,$70,$71,$72,$73,$72,$71,$74,$72,$71,$73,$72,$70,$71,$72
	.byte $73,$75,$ff
au_pt92:
	.byte $b4,$83,$73,$72,$71,$70,$8f,$6f,$ff
au_pt93:
	.byte $b2,$8b,$42,$81,$40,$3e,$87,$3d,$62,$83,$40,$45,$89,$42,$81,$3e
	.byte $3b,$3e,$87,$3b,$83,$3e,$43,$8b,$42,$81,$45,$42,$87,$49,$83,$45
	.byte $42,$87,$47,$83,$43,$47,$87,$45,$62,$49,$ff
au_pt94:
	.byte $b0,$83,$4a,$81,$45,$42,$83,$45,$4a,$85,$4c,$81,$49,$87,$45,$83
	.byte $4a,$81,$47,$42,$83,$47,$4a,$4a,$81,$47,$43,$87,$47,$83,$4e,$81
	.byte $4a,$45,$83,$4a,$4e,$85,$4c,$81,$49,$83,$45,$49,$82,$4a,$4c,$81
	.byte $4e,$83,$4f,$4e,$87,$4c,$62,$83,$49,$45,$ff
au_pt95:
	.byte $81,$e0,$ab,$68,$6c,$68,$e1,$68,$80,$6c,$6c,$81,$6a,$ff
au_pt96:
	.byte $81,$e0,$ab,$68,$80,$e4,$e4,$81,$e4,$80,$e5,$e5,$81,$e5,$80,$e1
	.byte $e1,$e1,$e1,$ff
au_pt97:
	.byte $85,$e0,$81,$e8,$85,$e7,$81,$e8,$ff
au_pt98:
	.byte $b3,$82,$74,$72,$75,$74,$83,$72,$ff
au_pt99:
	.byte $b1,$87,$71,$72,$ff
au_songs:
	.word au_sg0
	.word au_sg1
	.word au_sg2
	.word au_sg3
	.word au_sg4
	.word au_sg5
	.word au_sg6
	.word au_sg7
	.word au_sg8
	.word au_sg9
; song 0 jingle
au_sg0:
	.byte $08,$08,$10,$03
	.word au_ch0
	.word au_or0_0
	.word au_or0_1
	.word au_or0_2
	.word au_or0_3
	.word au_or0_4
	.word au_or0_5
	.byte $00,$01,$00,$00,$01,$00
	.byte $11,$28,$3c,$00,$00,$64,$1d,$00
	.byte $1b,$21,$3c,$00,$00,$64,$1f,$00
au_ch0:
	.byte $89,$35,$89,$ff,$00
au_or0_0:
	.byte $00,$ff
au_or0_1:
	.byte $01,$ff
au_or0_2:
	.byte $03,$ff
au_or0_3:
	.byte $f4,$05,$ff
au_or0_4:
	.byte $f1,$fb,$03,$01,$ff
au_or0_5:
	.byte $04,$ff
; song 1 title
au_sg1:
	.byte $08,$08,$10,$03
	.word au_ch1
	.word au_or1_0
	.word au_or1_1
	.word au_or1_2
	.word au_or1_3
	.word au_or1_4
	.word au_or1_5
	.byte $00,$01,$00,$00,$01,$00
	.byte $0f,$16,$78,$00,$00,$55,$1d,$00
	.byte $17,$11,$78,$00,$00,$55,$1f,$00
au_ch1:
	.byte $89,$35,$89,$35,$89,$35,$70,$17,$89,$35,$22,$14,$89,$35,$70,$57
	.byte $82,$35,$94,$09,$35,$17,$24,$89,$82,$35,$54,$14,$ff,$04
au_or1_0:
	.byte $e3,$09,$e7,$09,$e7,$0a,$e7,$09,$fe,$02
au_or1_1:
	.byte $e3,$06,$07,$08,$e7,$13,$fe,$02
au_or1_2:
	.byte $e3,$0f,$f3,$e7,$0b,$e7,$0b,$f0,$e7,$0d,$fe,$02
au_or1_3:
	.byte $e3,$10,$e7,$12,$e7,$11,$e7,$10,$fe,$02
au_or1_4:
	.byte $f1,$fb,$03,$e3,$06,$07,$08,$e7,$13,$fe,$05
au_or1_5:
	.byte $e3,$0e,$f3,$e7,$0c,$e7,$0c,$f0,$e7,$0e,$fe,$02
; song 2 dusk
au_sg2:
	.byte $06,$06,$10,$00
	.word au_ch2
	.word au_or2_0
	.word au_or2_1
	.word au_or2_2
	.word au_or2_3
	.word au_or2_4
	.word au_or2_5
	.byte $00,$01,$00,$00,$01,$00
	.byte $0b,$1e,$3c,$28,$05,$47,$1d,$00
	.byte $11,$1a,$3c,$28,$05,$46,$1f,$03
au_ch2:
	.byte $04,$04,$10,$12,$04,$17,$10,$1b,$04,$04,$10,$12,$04,$17,$10,$1b
	.byte $29,$10,$17,$12,$29,$10,$12,$1b,$84,$30,$17,$52,$84,$30,$29,$9b
	.byte $ff,$00
au_or2_0:
	.byte $e6,$19,$1b,$e6,$19,$1b,$e6,$19,$1b,$e6,$1c,$1b,$fe,$00
au_or2_1:
	.byte $14,$15,$14,$16,$17,$e7,$1e,$fe,$00
au_or2_2:
	.byte $ef,$0b,$f3,$e7,$0b,$f0,$e7,$0b,$fe,$00
au_or2_3:
	.byte $e6,$1a,$1b,$e6,$1a,$1b,$e6,$1a,$1b,$e6,$1d,$1b,$fe,$00
au_or2_4:
	.byte $f4,$18,$18,$f1,$1f,$17,$1e,$1e,$1e,$1e,$1e,$1e,$1e,$20,$fe,$00
au_or2_5:
	.byte $ef,$0c,$f3,$e7,$0c,$f0,$e7,$0c,$fe,$00
; song 3 frost
au_sg3:
	.byte $05,$05,$10,$00
	.word au_ch3
	.word au_or3_0
	.word au_or3_1
	.word au_or3_2
	.word au_or3_3
	.word au_or3_4
	.word au_or3_5
	.byte $00,$01,$00,$00,$01,$00
	.byte $19,$29,$5a,$00,$00,$56,$1d,$00
	.byte $1f,$23,$5a,$00,$00,$56,$1f,$00
au_ch3:
	.byte $0b,$37,$12,$19,$0b,$37,$24,$16,$8b,$37,$72,$59,$8b,$37,$24,$16
	.byte $17,$19,$0b,$12,$17,$19,$26,$0b,$0b,$17,$12,$19,$0b,$17,$12,$96
	.byte $ff,$00
au_or3_0:
	.byte $e6,$24,$26,$e6,$24,$26,$e6,$24,$26,$e3,$27,$e2,$24,$26,$fe,$00
au_or3_1:
	.byte $21,$21,$22,$23,$23,$fe,$00
au_or3_2:
	.byte $ef,$28,$f3,$e7,$2b,$f0,$e7,$28,$fe,$00
au_or3_3:
	.byte $e6,$25,$26,$e6,$25,$26,$e6,$25,$26,$e3,$25,$e2,$25,$26,$fe,$00
au_or3_4:
	.byte $fb,$02,$f1,$21,$f0,$e7,$2a,$f1,$22,$23,$23,$fe,$02
au_or3_5:
	.byte $ef,$29,$f3,$e7,$2b,$f0,$e7,$29,$fe,$00
; song 4 swamp
au_sg4:
	.byte $08,$06,$10,$00
	.word au_ch4
	.word au_or4_0
	.word au_or4_1
	.word au_or4_2
	.word au_or4_3
	.word au_or4_4
	.word au_or4_5
	.byte $00,$01,$00,$00,$01,$00
	.byte $04,$5a,$32,$6e,$09,$c5,$1d,$00
	.byte $05,$46,$32,$5a,$09,$b4,$1f,$05
au_ch4:
	.byte $20,$20,$95,$95,$18,$97,$20,$20,$20,$20,$95,$95,$20,$20,$95,$95
	.byte $20,$20,$95,$95,$18,$97,$20,$20,$ff,$00
au_or4_0:
	.byte $30,$31,$30,$31,$30,$31,$30,$31,$e7,$30,$30,$31,$30,$31,$30,$31
	.byte $30,$31,$fe,$00
au_or4_1:
	.byte $2e,$2f,$2f,$2e,$fe,$00
au_or4_2:
	.byte $e7,$34,$f3,$e7,$36,$f0,$e7,$34,$fe,$00
au_or4_3:
	.byte $32,$33,$32,$33,$32,$33,$32,$33,$e6,$32,$33,$32,$33,$32,$33,$32
	.byte $33,$32,$33,$fe,$00
au_or4_4:
	.byte $fb,$03,$f0,$e7,$37,$38,$39,$38,$39,$38,$39,$38,$39,$f1,$2e,$fe
	.byte $02
au_or4_5:
	.byte $e7,$35,$f3,$e7,$36,$f0,$e7,$35,$fe,$00
; song 5 ember
au_sg5:
	.byte $05,$05,$10,$00
	.word au_ch5
	.word au_or5_0
	.word au_or5_1
	.word au_or5_2
	.word au_or5_3
	.word au_or5_4
	.word au_or5_5
	.byte $00,$01,$00,$00,$01,$00
	.byte $13,$23,$50,$28,$06,$37,$1d,$00
	.byte $19,$1d,$50,$28,$06,$36,$1f,$05
au_ch5:
	.byte $02,$1a,$15,$10,$02,$1a,$10,$19,$02,$1a,$15,$10,$02,$1a,$10,$19
	.byte $1a,$10,$02,$15,$07,$1a,$10,$19,$42,$3a,$75,$10,$27,$3a,$59,$19
	.byte $ff,$00
au_or5_0:
	.byte $e6,$3d,$3f,$e6,$3d,$3f,$e6,$3d,$3f,$e6,$40,$3f,$fe,$00
au_or5_1:
	.byte $3a,$3a,$3b,$43,$43,$fe,$00
au_or5_2:
	.byte $ef,$0b,$f3,$e7,$42,$f0,$e7,$0b,$fe,$00
au_or5_3:
	.byte $e6,$3e,$3f,$e6,$3e,$3f,$e6,$3e,$3f,$e6,$41,$3f,$fe,$00
au_or5_4:
	.byte $f4,$3c,$3c,$f1,$3b,$f0,$44,$44,$fe,$00
au_or5_5:
	.byte $ef,$0c,$f3,$e7,$42,$f0,$e7,$0c,$fe,$00
; song 6 boss
au_sg6:
	.byte $05,$05,$10,$00
	.word au_ch6
	.word au_or6_0
	.word au_or6_1
	.word au_or6_2
	.word au_or6_3
	.word au_or6_4
	.word au_or6_5
	.byte $00,$01,$00,$00,$01,$00
	.byte $04,$3c,$3c,$50,$07,$77,$1d,$00
	.byte $09,$32,$3c,$46,$07,$76,$1f,$05
au_ch6:
	.byte $a4,$04,$15,$a4,$a4,$04,$15,$64,$04,$17,$15,$6a,$04,$17,$15,$6a
	.byte $a4,$a4,$a5,$a4,$a4,$a7,$a5,$6b,$a4,$04,$15,$a4,$a4,$04,$15,$64
	.byte $ff,$00
au_or6_0:
	.byte $e6,$47,$49,$e6,$47,$49,$e6,$4a,$49,$e6,$47,$49,$fe,$00
au_or6_1:
	.byte $45,$45,$46,$e3,$51,$e3,$51,$45,$45,$fe,$00
au_or6_2:
	.byte $e7,$4d,$f3,$e7,$4f,$e7,$4f,$f0,$e7,$4d,$fe,$00
au_or6_3:
	.byte $e6,$48,$49,$e6,$48,$49,$e6,$4b,$49,$e6,$48,$49,$fe,$00
au_or6_4:
	.byte $e7,$50,$f1,$46,$f0,$e7,$50,$9b,$45,$45,$a0,$fe,$00
au_or6_5:
	.byte $e7,$4e,$f3,$e7,$4f,$e7,$4f,$f0,$e7,$4e,$fe,$00
; song 7 victory
au_sg7:
	.byte $05,$05,$10,$03
	.word au_ch7
	.word au_or7_0
	.word au_or7_1
	.word au_or7_2
	.word au_or7_3
	.word au_or7_4
	.word au_or7_5
	.byte $00,$01,$00,$00,$01,$00
	.byte $7f,$00,$00,$00,$00,$00,$1d,$00
	.byte $7f,$00,$00,$00,$00,$00,$1f,$00
au_ch7:
	.byte $12,$17,$59,$72,$ff,$00
au_or7_0:
	.byte $e2,$54,$55,$ff
au_or7_1:
	.byte $52,$ff
au_or7_2:
	.byte $e2,$0b,$57,$ff
au_or7_3:
	.byte $e2,$56,$55,$ff
au_or7_4:
	.byte $53,$ff
au_or7_5:
	.byte $e2,$0c,$57,$ff
; song 8 gameover
au_sg8:
	.byte $08,$08,$10,$03
	.word au_ch8
	.word au_or8_0
	.word au_or8_1
	.word au_or8_2
	.word au_or8_3
	.word au_or8_4
	.word au_or8_5
	.byte $00,$01,$00,$00,$01,$00
	.byte $25,$0a,$5a,$00,$00,$54,$1d,$00
	.byte $2f,$0a,$5a,$00,$00,$54,$1f,$00
au_ch8:
	.byte $89,$35,$82,$09,$ff,$00
au_or8_0:
	.byte $e3,$59,$ff
au_or8_1:
	.byte $58,$ff
au_or8_2:
	.byte $e2,$0f,$5c,$ff
au_or8_3:
	.byte $f4,$e3,$5a,$ff
au_or8_4:
	.byte $f1,$fb,$03,$58,$ff
au_or8_5:
	.byte $e2,$10,$5c,$ff
; song 9 finale
au_sg9:
	.byte $06,$06,$10,$03
	.word au_ch9
	.word au_or9_0
	.word au_or9_1
	.word au_or9_2
	.word au_or9_3
	.word au_or9_4
	.word au_or9_5
	.byte $00,$01,$00,$00,$01,$00
	.byte $2b,$18,$5a,$1e,$04,$35,$1d,$00
	.byte $31,$14,$5a,$1e,$04,$34,$1f,$05
au_ch9:
	.byte $12,$19,$2b,$77,$12,$26,$17,$19,$12,$19,$0b,$17,$12,$19,$17,$19
	.byte $77,$19,$26,$2b,$77,$19,$52,$12,$12,$19,$0b,$17,$12,$19,$17,$99
	.byte $ff,$00
au_or9_0:
	.byte $e6,$1c,$60,$e6,$5f,$60,$e6,$1c,$60,$e6,$5f,$60,$fe,$00
au_or9_1:
	.byte $5d,$5e,$e7,$62,$5e,$fe,$00
au_or9_2:
	.byte $e7,$0f,$e7,$0b,$f3,$e7,$0b,$f0,$e7,$0b,$fe,$00
au_or9_3:
	.byte $e6,$61,$60,$e6,$25,$60,$e6,$61,$60,$e6,$25,$60,$fe,$00
au_or9_4:
	.byte $f4,$e7,$63,$f0,$e7,$63,$e7,$12,$f4,$5e,$fe,$00
au_or9_5:
	.byte $e7,$10,$e7,$0c,$f3,$e7,$0c,$f0,$e7,$0c,$fe,$00

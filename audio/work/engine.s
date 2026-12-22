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

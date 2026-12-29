	.module env
	.include "choffs.inc"
	.include "opl.inc"
	.globl _env_tick,_es_c,_es_i,_es_x,_env_seg
	.area _DATA
_es_c:	.ds 2
_es_x:	.ds 2
_es_i:	.ds 1
	.area _PLAY
; HL = ix + O_venv + 4*A
eptr:	add a,a
	add a,a
	add a,#O_venv
	push ix
	pop hl
	add a,l
	ld l,a
	ret nc
	inc h
	ret
; void env_tick(chan_t *c) __sdcccall(0)
_env_tick:
	push ix
	ld hl,#4
	add hl,sp
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	push hl
	pop ix
	bit 0,O_vtype(ix)
	jp z,noenv
	ld e,O_etick(ix)
	ld d,O_etick+1(ix)
	ld c,O_eseg(ix)
	ld b,O_vpts(ix)
	ld l,O_elast(ix)
	ld h,O_elast+1(ix)
	or a
	sbc hl,de
	jr nz,e1
	ld a,c
	inc a
	jp nz,adv
e1:	ld a,h
	and l
	inc a
	jr nz,e2
	ld a,c
	cp b
	jr c,e3
e2:	ld c,#0
e3:	ld a,c
	call eptr
e4:	ld a,c
	inc a
	cp b
	jr nc,e5
	push hl
	inc hl
	inc hl
	inc hl
	inc hl
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	ex de,hl
	or a
	sbc hl,de
	add hl,de
	ex de,hl
	pop hl
	jr c,e5
	inc c
	inc hl
	inc hl
	inc hl
	inc hl
	jr e4
e5:	; hl -> point i
	ld a,c
	inc a
	cp b
	jr nc,flat
	push hl
	ld a,(hl)
	inc hl
	push af
	ld a,(hl)
	inc hl
	inc hl
	inc hl
	ex af,af'
	pop af
	cp (hl)
	jr nz,e6
	inc hl
	ex af,af'
	cp (hl)
	jr nz,e6
	pop hl
	jr flat
e6:	pop hl
	; interpolate: consecutive if i==eseg && x==elast+1
	ld a,c
	cp O_eseg(ix)
	jr nz,eseg_c
	ld l,O_elast(ix)
	ld h,O_elast+1(ix)
	inc hl
	or a
	sbc hl,de
	jr nz,eseg_c
	ld l,O_eacc(ix)
	ld h,O_eacc+1(ix)
	ld a,l
	add a,O_eslope(ix)
	ld l,a
	ld a,h
	adc a,O_eslope+1(ix)
	ld h,a
	ld O_eacc(ix),l
	ld O_eacc+1(ix),h
	jr e7
eseg_c:	push ix
	pop hl
	ld (_es_c),hl
	ld (_es_x),de
	ld a,c
	ld (_es_i),a
	push bc
	push de
	push ix
	call _env_seg
	pop ix
	pop de
	pop bc
	ld l,O_eacc(ix)
	ld h,O_eacc+1(ix)
e7:	ld O_elast(ix),e
	ld O_elast+1(ix),d
	push de
	ld de,#128
	add hl,de
	pop de
	ld a,h
	bit 7,a
	jr z,e8
	xor a
e8:	ld O_envv(ix),a
	jr clamp
flat:	inc hl
	inc hl
	ld a,(hl)
	ld O_envv(ix),a
	ld O_eseg(ix),c
	ld O_elast(ix),e
	ld O_elast+1(ix),d
clamp:	ld a,O_envv(ix)
	cp #65
	jr c,adv
	ld O_envv(ix),#64
adv:	; C=i, B=np, DE=x
	ld O_est(ix),#0
	; S = (vtype&2) && keyon && x==e[2*vsus]
	ld l,#0
	bit 1,O_vtype(ix)
	jr z,s1
	ld a,O_keyon(ix)
	or a
	jr z,s1
	push hl
	ld a,O_vsus(ix)
	call eptr
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	or a
	sbc hl,de
	pop hl
	jr nz,s1
	ld l,#1
s1:	ld a,l
	ld O_est(ix),a
	ld a,c
	inc a
	cp b
	jr c,s2
	bit 2,O_vtype(ix)
	jr nz,s2
	ld O_est(ix),#1
s2:	ld a,l
	or a
	jr nz,fade
	inc de
	ld O_etick(ix),e
	ld O_etick+1(ix),d
	bit 2,O_vtype(ix)
	jr z,fade
	ld a,O_vle(ix)
	cp b
	jr nc,fade
	call eptr
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	ex de,hl
	or a
	sbc hl,de
	jr c,fade
	ld a,O_vls(ix)
	call eptr
	ld a,(hl)
	ld O_etick(ix),a
	inc hl
	ld a,(hl)
	ld O_etick+1(ix),a
	jr fade
noenv:	ld O_envv(ix),#64
	ld O_est(ix),#1
fade:	ld a,O_keyon(ix)
	or a
	jr nz,fx
	ld l,O_fade(ix)
	ld h,O_fade+1(ix)
	ld e,O_fadeout(ix)
	ld d,O_fadeout+1(ix)
	or a
	sbc hl,de
	jr z,f0
	jr nc,f1
f0:	ld hl,#0
f1:	ld O_fade(ix),l
	ld O_fade+1(ix),h
fx:	pop ix
	ret
	.globl _hw_note,_PANT
	.globl _hw_fast,_LT,_g_gl,_g_hr,_LIN
	.area _DATA
_g_gl:	.ds 1
_g_hr:	.ds 1
	.area _PLAY
owr:	; register A, value E
	push hl			; address+data pair is atomic (no ISR between them), IFF restored
	push af
	ld a,i
	di
	push af
	pop hl
1$:	WBUSY
	pop af
	out (0x7E),a
2$:	WBUSY
	ld a,e
	out (0x7F),a
	WAFTER
	bit 2,l
	pop hl
	ret z
	ei
	ret
; uint8_t hw_fast(chan_t *c) __sdcccall(0): steady hw channel, non-row tick, no effects
_hw_fast:
	push ix
	ld hl,#4
	add hl,sp
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	push hl
	pop ix
	ld l,#0
	bit 7,O_v(ix)
	jp nz,hfx
	ld a,O_has(ix)
	or a
	jp z,hfx
	ld a,O_xact(ix)
	or a
	jp nz,hfx
	ld a,O_eff(ix)
	or O_par(ix)
	or O_dtick(ix)
	jp nz,hfx
	ld a,O_volc(ix)
	cp #0x60
	jp nc,hfx
	ld a,O_cutt(ix)
	inc a
	jp nz,hfx
	ld a,O_trig(ix)
	or a
	jr z,hnt
	; note-on fast path: hw channel, F_OK, offs==0, keyon
	bit 3,O_s+S_flags(ix)
	jp z,hfx
	ld a,O_offs(ix)
	or O_offs+1(ix)
	jp nz,hfx
	ld a,O_keyon(ix)
	or a
	jp z,hfx
	ld a,O_period(ix)
	ld O_outp(ix),a
	ld a,O_period+1(ix)
	ld O_outp+1(ix),a
	push ix
	call _env_tick
	pop ix
	jp hf1
hnt:	ld a,O_active(ix)
	or a
	jp z,hfx
	ld a,O_steady(ix)
	or a
	jp z,hfx
hm0:
	push ix
	call _env_tick
	pop ix
	ld a,O_keyon(ix)
	or a
	jr nz,hf1
	ld a,O_fade(ix)
	or O_fade+1(ix)
	jr nz,hf1
hm1:
	ld a,O_hw_pan(ix)
	or #0x40
	ld e,a
	ld a,O_v(ix)
	add a,#0x68
	call owr
	ld O_active(ix),#0
	jp hfok
hf1:	ld bc,#_LT
	ld a,O_vol(ix)
	ld l,a
	ld h,#0
	add hl,bc
	ld d,(hl)
	ld l,O_envv(ix)
	ld h,#0
	add hl,bc
	ld a,(hl)
	add a,d
	ld d,a
	ld a,O_fade+1(ix)
	srl a
	ld l,a
	ld h,#0
	add hl,bc
	ld a,(hl)
	add a,d
	jr c,hsat
	ld d,a
	ld a,(_g_gl)
	add a,d
	jr c,hsat
	cp #128
	jr c,hs1
hsat:	ld a,#127
hs1:	ld d,a
hm2:	ld a,(_g_hr)
	add a,d
	cp #128
	jr c,hs2
	ld a,#127
hs2:	; quiet = est && keyon
	ld e,a
	ld a,O_est(ix)
	and O_keyon(ix)
	jr z,hq0
	ld a,#1
hq0:	ld O_quiet(ix),a
	ld a,O_trig(ix)
	or a
	jr z,hq1
	; trigger: hw_pan=PANT[pan], hw_tl=t, note on
	ld O_trig(ix),#0
	ld O_hw_tl(ix),e
	ld hl,#_PANT
	ld c,O_pan(ix)
	ld O_fpan(ix),c
	ld b,#0
	add hl,bc
	ld a,(hl)
	ld O_hw_pan(ix),a
	push ix
	call _hw_note
	pop ix
	jp hfok
hq1:
	.if NOPP
	jr hq2
	.endif
	ld a,O_fpan(ix)
	ld hl,#_PANT
	ld c,a
	ld b,#0
	add hl,bc
	ld a,(hl)
	cp O_hw_pan(ix)
	jr z,hq2
	ld O_hw_pan(ix),a
	or #0x80
	push de
	ld e,a
	ld a,O_v(ix)
	add a,#0x68
	call owr
	pop de
hq2:	ld a,e
	cp O_hw_tl(ix)
	jp z,hfok
	.if ENVQ
	sub O_hw_tl(ix)		; ENVQ: skip small steps unless going silent
	jr nc,hq3
	neg
hq3:	cp #ENVQ
	jr nc,hq4
	ld a,e
	cp #127
	jp nz,hfok
hq4:	ld a,e
	.endif
	ld O_hw_tl(ix),a
	add a,a
	.if ENVLD
	inc a			; ENVLD: always LD=1 (direct)
	.else
	cp #0xFE
	jr nz,hs3
	inc a
	.endif
hs3:	ld e,a
	ld a,O_v(ix)
	add a,#0x50
	call owr
hfok:	ld l,#1
hfx:	pop ix
	ret

	.area _PLAY
; void ch_loop(uint16_t arg) sdcccall(0): lo=gq, hi=mode (0=hw voices +svc, 1=mixed voices)
	.globl _ch_loop,_nchp,_tick,_chan_tick_s,_g_chb
cl_gq:	.db 0
cl_md:	.db 0
cl_c:	.db 0
_ch_loop:
	push ix
	ld hl,#4
	add hl,sp
	ld a,(hl)
	ld (cl_gq),a
	inc hl
	ld a,(hl)
	ld (cl_md),a
	ld ix,(_g_chb)
	xor a
	ld (cl_c),a
cl1:	ld a,(_nchp)
	ld b,a
	ld a,(cl_c)
	cp b
	jr nc,cl9
cl2:
cl4:	ld a,O_active(ix)
	or O_trig(ix)
	or O_dtick(ix)
	jr z,cln
	ld a,(_tick)
	or a
	jr z,cl5
	ld a,(cl_gq)
	or a
	jr z,cl5
	ld a,O_quiet(ix)
	or a
	jr nz,cln
cl5:	push ix
	call _hw_fast
	pop ix
	ld a,l
	or a
	jr nz,cln
	ld a,(cl_c)
	ld l,a
	ld h,#0
	push ix
	push hl
	call _chan_tick_s
	pop hl
	pop ix
cln:	ld de,#O_SZ
	add ix,de
	ld hl,#cl_c
	inc (hl)
	jr cl1
cl9:	pop ix
	ret

	.area _PLAY

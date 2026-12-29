; cto.s - v8: per-tick channel output in R800 asm (was C: ct_out, hw_pitch, trk_acc, mx_tick, mx_pitch, ch_stop)
	.module cto
	.r800
	.include "choffs.inc"
	.include "opl.inc"
	.if HOVER
	.globl hv_svc
	.endif
	.if HGRID
	.globl _hv_any
	.endif
XB = 0x70
	.globl ct_asm,_hw_pitch_f,_trk_acc,_ch_stop,_ch_fl,_fl_any
	.globl _ct_t,_ct_pn,_g_hr,_tper,_g_fnt,_LIN,_gvol
	.globl _note_on,_repoint
	.globl chix,calcx,hwp,trk,cstop
	.macro MULUW
	.db 0xED,0xC3
	.endm
	.area _DATA
cc:	.ds 1
ctt:	.ds 1
fm_sub:	.ds 1
fm_op:	.ds 1
	.area _PLAY
; OPL4 wave register write: a=reg, e=val
owr:	push hl			; address+data pair is atomic (no ISR between them), IFF restored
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

; ct_asm: ix=chan+XB, a=channel index (called from rowa chan_tick)
ct_asm:
	ld (cc),a
	.if HOVER
	call hv_svc
	.endif
	bit 7,O_v-XB(ix)
	jp nz,fm_ct
	ld a,(_g_hr)
	ld b,a
	ld a,(_ct_t)
	add a,b
	cp #128
	jr c,1$
	ld a,#127
1$:	ld (ctt),a
	ld a,O_trig-XB(ix)
	or a
	jr z,2$
	ld O_trig-XB(ix),#0
	ld a,(_ct_pn)
	ld O_hw_pan-XB(ix),a
	ld a,(ctt)
	ld O_hw_tl-XB(ix),a
	ld a,(cc)
	push ix
	push iy
	call _note_on
	pop iy
	pop ix
2$:	ld a,O_active-XB(ix)
	or a
	ret z
	ld a,O_keyon-XB(ix)
	or a
	jr nz,3$
	ld a,O_fade-XB(ix)
	or O_fade+1-XB(ix)
	jp z,cstop
3$:	xor a
	call hwp
	ld a,O_steady-XB(ix)
	or a
	jr nz,5$
	; fpt=((r16>>8)*tper)>>8 (16 bit); r16 read before trk_acc (unchanged by it)
	ld l,O_r16+1-XB(ix)
	ld h,O_r16+2-XB(ix)
	ld bc,(_tper)
	MULUW			; de:hl = (r>>8 & 0xFFFF)*tper
	push de
	push hl
	ld l,O_r16+3-XB(ix)
	ld h,#0
	MULUW			; hl = (r>>24)*tper (low 16 needed)
	pop bc			; bc = low16 of product
	pop de
	add hl,de		; hl = bits 16..31
	ld h,l
	ld l,b			; fpt = bits 8..23
	push hl			; save fpt (h:l)
	call trk
	pop hl
	.if HGRID
	bit 7,O_hq+3-XB(ix)	; grid window: (ppos>>8) + fpt >= D (hq) -> timed handover inside the next tick
	jr z,60$
	ld e,O_ppos+1-XB(ix)
	ld d,O_ppos+2-XB(ix)
	add hl,de
	ld a,#0
	adc a,O_ppos+3-XB(ix)
	jr nz,4$
	ld e,O_hq-XB(ix)
	ld d,O_hq+1-XB(ix)
	or a
	sbc hl,de
	jr c,5$
	jr 4$
60$:
	.endif
	; (ppos>>8) + 2*fpt >= 49152 ?
	add hl,hl		; 2*fpt, carry = bit16
	ld a,#0
	adc a,#0
	ld c,a			; c:hl = 2*fpt (17 bit)
	ld e,O_ppos+1-XB(ix)
	ld d,O_ppos+2-XB(ix)
	add hl,de
	ld a,c
	adc a,O_ppos+3-XB(ix)
	jr nz,4$		; >= 65536
	ld de,#49152
	or a
	sbc hl,de
	jr c,5$
4$:
	.if NORP
	jr 5$			; NORP: never repoint (no memory-access mode during play)
	.endif
	ld a,(cc)
	push ix
	push iy
	call _repoint
	pop iy
	pop ix
5$:	; TL
	ld a,(ctt)
	ld b,a
	ld a,O_hw_tl-XB(ix)
	cp b
	jr z,7$
	sub b
	jr nc,51$
	neg
51$:	ld c,a			; d=|t-hw_tl|
	.if ENVQ
	cp #ENVQ		; ENVQ: skip TL steps smaller than ENVQ (unless going silent)
	jr nc,54$
	ld a,b
	cp #127
	jr nz,7$
54$:
	.endif
	ld O_hw_tl-XB(ix),b
	ld a,b
	add a,a
	ld e,a
	; always LD=0 on sounding voices so note-cuts (TL=127) and large drops ramp smoothly without popping
53$:	ld a,O_v-XB(ix)
	add a,#0x50
	call owr
7$:
	.if NOPP
	ret
	.endif
	ld a,(_ct_pn)
	cp O_hw_pan-XB(ix)
	ret z
	ld O_hw_pan-XB(ix),a
	or #0x80
	ld e,a
	ld a,O_v-XB(ix)
	add a,#0x68
	jp owr
cstop:	bit 7,O_v-XB(ix)
	jp nz,fm_stop
	ld a,O_hw_pan-XB(ix)
	or #0x40
	ld e,a
	ld a,O_v-XB(ix)
	add a,#0x68
	call owr
1$:	ld O_active-XB(ix),#0
	ret

; void ch_stop(uint8_t ch) C ABI (A=ch)
_ch_stop:
	push ix
	call chix
	call cstop
	pop ix
	ret
; ix = CH[a]+XB
	.globl _g_chb
chix:	ld l,a
	ld h,#0
	ld bc,#O_SZ
	MULUW
	ld de,(_g_chb)
	add hl,de
	ld de,#XB
	add hl,de
	push hl
	pop ix
	ret

; x = 3534 - outp - 768*shift -> hl
calcx:	ld hl,#3534
	ld e,O_outp-XB(ix)
	ld d,O_outp+1-XB(ix)
	or a
	sbc hl,de
	ld b,O_s+S_shift-XB(ix)
	inc b
	ld de,#768
	jr 2$
1$:	or a
	sbc hl,de
2$:	djnz 1$
	ret

; clamp hl (x) to -5376..6143, xo=x+6144 -> octave b (-8..), hl=FNT[xo%768] value in de
fnlook:	ld de,#5376
	add hl,de
	bit 7,h
	jr z,1$
	ld hl,#0
1$:	ld de,#11519
	or a
	sbc hl,de
	jr c,2$
	ld hl,#0
2$:	add hl,de
	ld de,#768
	add hl,de
	ld b,#0xF8
3$:	or a
	sbc hl,de
	jr c,4$
	inc b
	jr 3$
4$:	add hl,de
	add hl,hl
	ld de,(_g_fnt)
	add hl,de
	ld e,(hl)
	inc hl
	ld d,(hl)
	ret

; hwp: hw pitch for ix; a=force flag
hwp:
	.if NOPP
	ret			; NOPP: no pitch writes after key-on
	.endif
	push af
	call calcx
	pop af
	or a
	jr nz,1$
	ld a,O_hw_x-XB(ix)
	cp l
	jr nz,1$
	ld a,O_hw_x+1-XB(ix)
	cp h
	ret z
1$:
	ld O_hw_x-XB(ix),l
	ld O_hw_x+1-XB(ix),h
	call fnlook		; b=oct, de=fn
	push bc
	push de
	ld a,O_active-XB(ix)
	or a
	jr z,2$
	ld a,O_steady-XB(ix)
	or a
	call z,trk
2$:	pop de
	pop bc
	push bc
	push de
	ld a,b
	add a,a
	add a,a
	add a,a
	add a,a
	ld c,a
	ld a,e
	rla
	ld a,d
	rla
	or c
	ld e,a
	ld a,O_v-XB(ix)
	add a,#0x38
	call owr
	pop de
	push de
	ld a,e
	add a,a
	or #1
	ld e,a
	ld a,O_v-XB(ix)
	add a,#0x20
	call owr
	pop hl
	ld de,#1024
	add hl,de
	ld bc,#45224
	MULUW
	pop bc
	ld a,#13
	sub b
	ld b,a
	.if HGRID
	dec b
	.endif
3$:	srl d
	rr e
	rr h
	rr l
	djnz 3$
	.if HGRID
	srl d
	rr e
	rr h
	rr l
	ld bc,#0
	adc hl,bc
	ex de,hl
	adc hl,bc
	ex de,hl
	.endif
	ld O_r16-XB(ix),l
	ld O_r16+1-XB(ix),h
	ld O_r16+2-XB(ix),e
	ld O_r16+3-XB(ix),d
	ret

; void hw_pitch_f(chan_t *c) C ABI hl=c : forced pitch write
_hw_pitch_f:
	push ix
	ld de,#XB
	add hl,de
	push hl
	pop ix
	ld a,#1
	call hwp
	pop ix
	ret
; void trk_acc(chan_t *c) C ABI hl=c
_trk_acc:
	push ix
	ld de,#XB
	add hl,de
	push hl
	pop ix
	call trk
	pop ix
	ret
; trk: ppos += (r16>>8)*dt + ((r16&255)*dt)>>8, tlast=t
trk:
1$:	in a,(0xE7)
	ld d,a
	in a,(0xE6)
	ld e,a
	in a,(0xE7)
	cp d
	jr nz,1$
	ld l,O_tlast-XB(ix)
	ld h,O_tlast+1-XB(ix)
	ld O_tlast-XB(ix),e
	ld O_tlast+1-XB(ix),d
	ex de,hl
	or a
	sbc hl,de
	ld c,l
	ld b,h			; bc=dt
	ld l,O_r16-XB(ix)
	ld h,#0
	MULUW			; de:hl = (r&255)*dt  (<2^24)
	ld a,h
	ld (frl),a		; (.. )>>8 = e:h
	ld a,e
	ld (frl+1),a
	ld l,O_r16+3-XB(ix)
	ld h,#0
	MULUW			; hl = (r>>24)*dt low16
	push hl
	ld l,O_r16+1-XB(ix)
	ld h,O_r16+2-XB(ix)
	MULUW			; de:hl
	pop bc
	ex de,hl
	add hl,bc
	ex de,hl		; de:hl = (r>>8)*dt (32 bit)
	ld bc,(frl)
	add hl,bc
	jr nc,2$
	inc de
2$:	ld a,O_ppos-XB(ix)
	add a,l
	ld O_ppos-XB(ix),a
	ld a,O_ppos+1-XB(ix)
	adc a,h
	ld O_ppos+1-XB(ix),a
	ld a,O_ppos+2-XB(ix)
	adc a,e
	ld O_ppos+2-XB(ix),a
	ld a,O_ppos+3-XB(ix)
	adc a,d
	ld O_ppos+3-XB(ix),a
	ret

; ---- S3M AdLib/FM OPL3 driver (OPL4 ports 0xC4/0xC5 bank 0, 0xC6/0xC7 bank 1) ----
fm_op1:	.db 0,1,2,8,9,10,16,17,18

; fmwr: write FM reg D = E to bank port C (0xC4 or 0xC6), atomic with WBUSY
fmwr:	push hl
	ld a,i
	di
	push af
	pop hl
	WBUSY
	out (c),d
	WBUSY
	inc c
	out (c),e
	dec c
	WAFTER
	bit 2,l
	pop hl
	ret z
	ei
	ret

; fm_sel: C = 0xC4/0xC6, (fm_sub) = 0..8, (fm_op) = op1
fm_sel:	ld a,O_v-XB(ix)
	and #0x7F
	ld c,#0xC4
	cp #9
	jr c,1$
	sub #9
	ld c,#0xC6
1$:	ld (fm_sub),a
	ld l,a
	ld h,#0
	ld de,#fm_op1
	add hl,de
	ld a,(hl)
	ld (fm_op),a
	ret

; fm_stop: key-off FM channel preserving pitch for clean release
fm_stop:
	call fm_sel
	ld a,(fm_sub)
	add a,#0xB0
	ld d,a
	ld a,O_steady-XB(ix)
	and #0xDF
	ld O_steady-XB(ix),a
	ld e,a
	call fmwr
	ld O_active-XB(ix),#0
	ret

; fm_tl: ST3/libopenmpt OPL volume: E = patch byte A (KSL kept) with TL scaled by tracker volume B (0..63)
;   B>=63: TL unchanged; else TL = 63 - (63-TL)*(B+1)/64
fm_tl:	push bc			; preserve FM port in C (MULUW clobbers BC)
	ld d,a
	ld a,b
	cp #63
	ld a,d
	jr nc,9$
	and #0x3F
	ld e,a
	ld a,#63
	sub e			; 63-TL
	ld e,a
	ld a,b
	inc a			; B+1
	ld c,a
	ld b,e
	MULUW			; hl = B * C
	ld a,l
	rlca
	rlca
	and #0x03
	ld e,a
	ld a,h
	add a,a
	add a,a
	or e			; (hl>>6), hl < 0x4000			; (hl>>6) & 0xFF
	ld e,a
	ld a,#63
	sub e
	ld e,a
	ld a,d
	and #0xC0
	or e
9$:	ld e,a
	pop bc
	ret

; fm_ct: per-tick FM channel update (IX = CH+XB)
fm_ct:	call fm_sel
	ld a,O_trig-XB(ix)
	or a
	jp z,fm_run
	ld O_trig-XB(ix),#0
	ld a,O_has-XB(ix)
	or a
	jr z,fm_stop
	bit 7,O_s+S_flags-XB(ix)
	jr z,fm_stop
	; key-off previous note so envelope retriggers cleanly
	ld a,(fm_sub)
	add a,#0xB0
	ld d,a
	ld a,O_steady-XB(ix)
	and #0xDF
	ld e,a
	call fmwr
	; write operator patch registers (D00..D01 -> 0x20, D02 -> 0x40 mod, D04..D05 -> 0x60, D06..D07 -> 0x80, D08..D09 -> 0xE0)
	ld a,(fm_op)
	ld b,a
	add a,#0x20
	ld d,a
	ld e,O_s+0-XB(ix)
	call fmwr
	ld a,b
	add a,#0x23
	ld d,a
	ld e,O_s+1-XB(ix)
	call fmwr
	ld a,b
	add a,#0x40
	ld d,a
	ld e,O_s+2-XB(ix)
	call fmwr
	ld a,b
	add a,#0x60
	ld d,a
	ld e,O_s+8-XB(ix)
	call fmwr
	ld a,b
	add a,#0x63
	ld d,a
	ld e,O_s+9-XB(ix)
	call fmwr
	ld a,b
	add a,#0x80
	ld d,a
	ld e,O_s+10-XB(ix)
	call fmwr
	ld a,b
	add a,#0x83
	ld d,a
	ld e,O_s+11-XB(ix)
	call fmwr
	ld a,b
	add a,#0xE0
	ld d,a
	ld a,O_s+12-XB(ix)
	and #7
	ld e,a
	call fmwr
	ld a,b
	add a,#0xE3
	ld d,a
	ld a,O_s+13-XB(ix)
	and #7
	ld e,a
	call fmwr
	; mark active, force vol/pan/pitch update, flash visualizer
	ld O_active-XB(ix),#1
	ld O_steady-XB(ix),#0
	ld a,#0xFF
	ld O_hw_tl-XB(ix),a
	ld O_hw_pan-XB(ix),a
	ld O_hw_x-XB(ix),a
	ld O_hw_x+1-XB(ix),a
	ld a,(cc)
	ld e,a
	ld d,#0
	ld hl,#_ch_fl
	add hl,de
	ld (hl),#3
	ld a,#1
	ld (_fl_any),a
fm_run:	ld a,O_active-XB(ix)
	or a
	ret z
	ld a,O_keyon-XB(ix)
	or a
	jp z,fm_stop
	; panning -> OPL3 0xC0+sub (L=0x10, R=0x20, C=0x30)
	ld a,O_fpan-XB(ix)
	ld e,#0x10
	cp #96
	jr c,1$
	ld e,#0x20
	cp #161
	jr nc,1$
	ld e,#0x30
1$:	ld a,e
	cp O_hw_pan-XB(ix)
	jr z,fm_vol
	ld O_hw_pan-XB(ix),a
	ld a,O_s+14-XB(ix)
	and #0x0F
	or e
	ld e,a
	ld a,(fm_sub)
	add a,#0xC0
	ld d,a
	call fmwr
; extern fm_tv, fm_corr in fmh.s (PLAY segment 0x7D90)
	.globl fm_tv,fm_corr
fm_vol:	call fm_tv
	cp O_hw_tl-XB(ix)
	jr z,fm_pit
	ld O_hw_tl-XB(ix),a
	ld b,a
	ld a,O_s+3-XB(ix)
	call fm_tl
	ld a,(fm_op)
	add a,#0x43
	ld d,a
	call fmwr
	bit 0,O_s+14-XB(ix)
	jr z,fm_pit
	ld a,O_s+2-XB(ix)
	call fm_tl
	ld a,(fm_op)
	add a,#0x40
	ld d,a
	call fmwr
fm_pit:	call fm_corr		; hl = outp - exact C2SPD correction
	bit 5,O_steady-XB(ix)
	jr z,2$
	ld a,O_hw_x-XB(ix)
	cp l
	jr nz,2$
	ld a,O_hw_x+1-XB(ix)
	cp h
	ret z
2$:	ld O_hw_x-XB(ix),l
	ld O_hw_x+1-XB(ix),h
	; y = 7242 - outp -> block (0..7) & rem (0..767) -> fnum = (1024 + FNT[rem]) >> 1
	ex de,hl
	ld hl,#7242
	or a
	sbc hl,de
	ld de,#768
	bit 7,h
	jr z,3$
	; sub-octave: add 768 until >= 0, shift fnum right by B
	ld b,#0
21$:	add hl,de
	inc b
	bit 7,h
	jr nz,21$
	add hl,hl
	ld de,(_g_fnt)
	add hl,de
	ld e,(hl)
	inc hl
	ld a,(hl)
	add a,#4
	ld d,a
	srl d
	rr e
22$:	srl d
	rr e
	djnz 22$
	ld b,#0
	jr 6$
3$:	ld b,#0
4$:	or a
	sbc hl,de
	jr c,5$
	inc b
	jr 4$
5$:	add hl,de
	ld a,b
	cp #8
	jr c,51$
	ld b,#7
	ld de,#1023
	jr 6$
51$:	add hl,hl
	ld de,(_g_fnt)
	add hl,de
	ld e,(hl)
	inc hl
	ld a,(hl)
	add a,#4
	ld d,a
	srl d
	rr e
6$:	; write 0xA0+sub = E, 0xB0+sub = 0x20 | (B<<2) | (D&3)
	push de
	ld a,(fm_sub)
	add a,#0xA0
	ld d,a
	call fmwr
	pop de
	ld a,b
	add a,a
	add a,a
	or #0x20
	or d
	ld e,a
	ld O_steady-XB(ix),a
	ld a,(fm_sub)
	add a,#0xB0
	ld d,a
	jp fmwr

	.area _DATA
frl:	.ds 2
	.area _PLAY


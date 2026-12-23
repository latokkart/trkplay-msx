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
	.globl ct_asm,_hw_pitch_f,_trk_acc,_ch_stop
	.globl _ct_t,_ct_pn,_g_hr,_tper,_g_fnt,_LIN
	.globl _note_on,_repoint
	.globl chix,calcx,hwp,trk,cstop
	.macro MULUW
	.db 0xED,0xC3
	.endm
	.area _DATA
cc:	.ds 1
ctt:	.ds 1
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
cstop:	ld a,O_hw_pan-XB(ix)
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
	.area _DATA
frl:	.ds 2
	.area _PLAY


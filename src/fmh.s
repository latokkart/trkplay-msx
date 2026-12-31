	.module fmh
	.r800
	.include "choffs.inc"
	.globl fm_tv,fm_corr,_gvol
XB = 0x70
	.macro MULUW
	.db 0xED,0xC3
	.endm
; FM helper, lives at 0x7D90 in the PLAY segment (above ACCB/GP/GQ/TP scratch which ends at 0x7D90)
	.area _FMH (ABS)
	.org 0x7D90
; ---- v1.8b: ST3 FM volume + exact FM C2SPD pitch ----
; fm_tv: tracker volume for ST3 OPL = (vol+tremolo clamped 0..64) * gvol / 64 * 63/64 -> A (0..63)
fm_tv:	push bc			; fmwr keeps the FM port in C; MULUW clobbers BC
	ld a,O_vol-XB(ix)
	add a,O_trv-XB(ix)
	bit 7,a
	jr z,1$
	xor a
1$:	cp #65
	jr c,2$
	ld a,#64
2$:	ld c,a
	ld b,#0
	ld a,(_gvol)
	ld l,a
	ld h,#0
	MULUW			; de:hl = vol*gvol
	ld a,l
	rlca
	rlca
	and #0x03
	ld e,a
	ld a,h
	add a,a
	add a,a
	or e			; (hl>>6), hl < 0x4000			; >>6 -> 0..64
	and #0x7F
	ld c,a
	ld b,#0
	ld hl,#63
	MULUW			; *63
	ld a,l
	rlca
	rlca
	and #0x03
	ld e,a
	ld a,h
	add a,a
	add a,a
	or e			; (hl>>6), hl < 0x4000			; /64
	and #0x3F
	pop bc
	ret

; fm_corr: hl = O_outp - delta
; delta = exact pitch offset of C2SPD, 768*log2(c2/8363), minus the offset the shared Amiga-period
; path produced: rel*64 + qfine/2, qfine = fine rounded toward -inf to multiples of 16 (1/8 semitone)
fm_corr:	push bc			; preserve FM port in C (MULUW clobbers BC)
	ld l,O_s+S_addr-XB(ix)
	ld h,O_s+S_addr+1-XB(ix)
	ld a,h
	or l
	jr nz,fc_go
	ld l,O_outp-XB(ix)
	ld h,O_outp+1-XB(ix)
	pop bc
	ret
fc_go:	xor a
	ld (fm_oct),a
	ld de,#8363
1$:	or a
	sbc hl,de
	add hl,de
	jr nc,2$
	add hl,hl
	ld a,(fm_oct)
	dec a
	ld (fm_oct),a
	jr 1$
2$:	ld de,#16726
	or a
	sbc hl,de
	jr c,3$
	add hl,de
	srl h
	rr l
	ld a,(fm_oct)
	inc a
	ld (fm_oct),a
	jr 2$
3$:	add hl,de		; normalized c2 8363..16725
	ld de,#8363
	or a
	sbc hl,de		; d = 0..8362
	; 24-bit d*32 -> fm_vl, fm_vh
	xor a
	ld (fm_vh),a
	ld b,#5
4$:	add hl,hl
	ld a,(fm_vh)
	rla
	ld (fm_vh),a
	djnz 4$
	ld (fm_vl),hl
	; idx = 0; while value >= 8363: value -= 8363; idx++
	ld c,#0
5$:	ld hl,(fm_vl)
	ld de,#8363
	or a
	sbc hl,de
	ld a,(fm_vh)
	sbc a,#0
	jr c,6$
	ld (fm_vh),a
	ld (fm_vl),hl		; remainder
	inc c
	jr 5$
6$:	; c = idx, remainder in fm_vl (fm_vh=0)
	ld a,c
	ld (fm_idx),a
	ld l,a
	ld h,#0
	add hl,hl
	ld de,#fm_logt
	add hl,de
	ld e,(hl)
	inc hl
	ld d,(hl)		; de = tab[idx]
	inc hl
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a			; hl = tab[idx+1]
	or a
	sbc hl,de		; diff
	ld (fm_base),de
	; interp = diff * rem / 8363
	ld b,h
	ld c,l			; bc = diff
	ld hl,(fm_vl)		; rem
	; product diff*rem : diff<=34, rem<8363, fits 18 bits. Use loop add? MULUW 16x16 ok if rem<65536 and diff<65536, product fits 32.
	MULUW			; de:hl = diff*rem
	ld (fm_vl),hl
	ld a,e
	ld (fm_vh),a
	ld c,#0
7$:	ld hl,(fm_vl)
	ld de,#8363
	or a
	sbc hl,de
	ld a,(fm_vh)
	sbc a,#0
	jr c,8$
	ld (fm_vh),a
	ld (fm_vl),hl
	inc c
	jr 7$
8$:	ld l,c
	ld h,#0
	ld de,(fm_base)
	add hl,de		; log units of normalized c2
	; + oct*768
	ld a,(fm_oct)
	ld e,a
	add a,a
	sbc a,a
	ld d,a			; de = signed oct
	push hl
	ex de,hl
	; hl = oct, *768 = *512 + *256
	ld d,h
	ld e,l
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl		; *256
	ld b,h
	ld c,l
	ex de,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl		; *512
	add hl,bc		; *768
	pop de
	add hl,de		; exact units
	push hl
	; quantized = rel*64 + q/2
	ld a,O_s+S_fine-XB(ix)
	bit 7,a
	jr z,9$
	; negative: floor(f/16)*16 = -(((-f)+15)&~15)
	neg
	add a,#15
	and #0xF0
	neg
	jr 10$
9$:	and #0xF0
10$:	sra a			; q/2 (multiple of 16, arithmetic ok: if negative, sra keeps sign and low bit 0)
	ld e,a
	add a,a
	sbc a,a
	ld d,a
	ld a,O_s+S_rel-XB(ix)
	ld l,a
	add a,a
	sbc a,a
	ld h,a
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl		; rel*64
	add hl,de		; quantized
	ex de,hl
	pop hl			; exact
	or a
	sbc hl,de		; delta
	ex de,hl
	ld l,O_outp-XB(ix)
	ld h,O_outp+1-XB(ix)
	or a
	sbc hl,de
	pop bc
	ret

fm_logt:	.dw 0,34,67,99,131,161,190,219,247,275,301,327,353,378,402,426,449,472,494,516,538,559,580,600,620,640,659,678,696,715,733,751,768

fm_oct:	.ds 1
fm_vh:	.ds 1
fm_vl:	.ds 2
fm_idx:	.ds 1
fm_base:	.ds 2


; Command-line exit: delete TRKNET.MOD/.S3M/.XM. Placed in ps_seg tail.
	.org 0x7F40
del_ps:
	ld hl,#del_ps_names
	ld b,#3
del_ps_loop:
	push bc
	push hl
	ex de,hl
	ld c,#0x4D
	call 5
	pop hl
del_ps_skip:
	ld a,(hl)
	inc hl
	or a
	jr nz,del_ps_skip
	pop bc
	djnz del_ps_loop
	ret
del_ps_names:
	.ascii "TRKNET.MOD"
	.db 0
	.ascii "TRKNET.S3M"
	.db 0
	.ascii "TRKNET.XM"
	.db 0


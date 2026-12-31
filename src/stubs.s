	.include "opl.inc"
	.module stubs
	.globl _bdos,_put_p2,_put_p2s,_pat_map,_p2_map_ab,_p2_map_hl,_get_p2,_all_seg,_all_seg_any,_map_init,_set_r800,_set_width80,_maptab
	.globl _orig_p2_slot,_cur_p2_slot,_cur_p2_seg,_orig_p2
	.area _DATA
_orig_p2_slot:	.ds 1
_cur_p2_slot:	.ds 1
_cur_p2_seg:	.ds 1
_orig_p2:	.ds 1
	.area _CODE
_bdos:
	push ix
	push iy
	call p2_enter_dos
	push hl
	ld ix,#0
	add ix,sp
	ld c,8(ix)
	ld l,10(ix)
	ld h,11(ix)
	push hl
	push hl
	pop iy
	ld a,0(iy)
	ld b,1(iy)
	ld e,2(iy)
	ld d,3(iy)
	ld l,4(iy)
	ld h,5(iy)
	call 5
	pop iy
	ld 0(iy),a
	ld 1(iy),b
	ld 2(iy),e
	ld 3(iy),d
	ld 4(iy),l
	ld 5(iy),h
	push af
	pop de
	pop hl
	push de
	call p2_leave_dos
	pop de
	ld l,d
	ld h,#0
	pop iy
	pop ix
	ret
callhl:	jp (hl)
_map_init:
	push ix
	push iy
	xor a
	ld de,#0x0402
	call 0xFFCA
	ld (_maptab),hl
	ld a,(0xF343)
	ld (_orig_p2_slot),a
	ld (_cur_p2_slot),a
	ld de,#0x27
	add hl,de
	call callhl
	ld (_cur_p2_seg),a
	ld (_orig_p2),a
	pop iy
	pop ix
	ret
p2_enter_dos:
	ld a,(_cur_p2_slot)
	ld d,a
	ld hl,#_orig_p2_slot
	cp (hl)
	jr nz,1$
	ld a,(_cur_p2_seg)
	ld hl,#_orig_p2
	cp (hl)
	jr nz,1$
	ld hl,#0xFFFF
	ret
1$:	ld a,(_cur_p2_seg)
	ld e,a
	push de
	ld a,(_orig_p2_slot)
	ld b,a
	ld a,(_orig_p2)
	call _p2_map_ab
	ld a,(_orig_p2)
	ld hl,(_maptab)
	ld de,#0x24
	add hl,de
	call callhl
	pop hl
	ret
p2_leave_dos:
	ld a,h
	and l
	inc a
	ret z
	ld a,#0xFF
	ld (_cur_p2_seg),a
	ld a,l
	ld b,h
	jp _p2_map_ab
_all_seg:
	ld b,#0
	jr all_seg_b
_all_seg_any:
	ld b,#0x20
all_seg_b:
	push ix
	push iy
	push bc
	call p2_enter_dos
	pop bc
	push hl
	xor a
	ld hl,(_maptab)
	call callhl
	jr c,1$
	ld e,a
	ld d,b
	jr 2$
1$:	ld de,#0xFFFF
2$:	pop hl
	push de
	call p2_leave_dos
	pop hl
	pop iy
	pop ix
	ret
_put_p2:
	ld hl,#2
	add hl,sp
	ld a,(hl)
	push af
	ld c,a
	ld a,(_orig_p2_slot)
	ld b,a
	ld a,c
	call _p2_map_ab
	pop af
	ld hl,(_maptab)
	ld de,#0x24
	add hl,de
	jp (hl)
_put_p2s:
	ld hl,#2
	add hl,sp
	ld a,(hl)
	inc hl
	ld b,(hl)
	jr _p2_map_ab
_pat_map:
	ld l,a
	ld h,#0xC0
	ld a,(hl)
	ld h,#0xCB
	ld b,(hl)
	jr _p2_map_ab
_p2_map_hl:
	ld a,l
	ld b,h
_p2_map_ab:
	ld e,a
	ld a,(_cur_p2_slot)
	cp b
	jr z,1$
	ld a,b
	ld (_cur_p2_slot),a
	push de
	push ix
	push iy
	ld h,#0x80
	call 0x0024
	ei
	pop iy
	pop ix
	pop de
	ld a,e
	jr 2$
1$:	ld a,(_cur_p2_seg)
	cp e
	ret z
	ld a,e
2$:	ld (_cur_p2_seg),a
	out (0xFE),a
	ret
_get_p2:
	ld hl,(_maptab)
	ld de,#0x27
	add hl,de
	call callhl
	ld l,a
	ld h,#0
	ret
_set_r800:
	push ix
	push iy
	ld iy,(0xFCC0)
	ld ix,#0x0180
	ld a,#0x82
	call 0x001C
	ei
	pop iy
	pop ix
	ret
_set_width80:
	push ix
	push iy
	ld a,#80
	ld (0xF3AE),a
	ld iy,(0xFCC0)
	ld ix,#0x006C
	call 0x001C
	ei
	pop iy
	pop ix
	ret
; ---- fast sample conversion (sdcccall(0): args on stack, 16-bit each) ----
	.globl _delta8,_delta16,_out8,_out16be,_out16hi
; void delta8(uint8_t *p, uint16_t n, uint8_t *acc)
	.area _LOAD
_delta8:
	push ix
	ld ix,#0
	add ix,sp
	ld l,4(ix)
	ld h,5(ix)
	ld e,6(ix)
	ld d,7(ix)
	push hl
	ld l,8(ix)
	ld h,9(ix)
	ld c,(hl)
	pop hl
	ld a,d
	or e
	jr z,9$
1$:	ld a,(hl)
	add a,c
	ld c,a
	ld (hl),a
	inc hl
	dec de
	ld a,d
	or e
	jr nz,1$
9$:	ld l,8(ix)
	ld h,9(ix)
	ld (hl),c
	pop ix
	ret
; void delta16(uint8_t *p, uint16_t nwords, uint16_t *acc)
_delta16:
	push ix
	ld ix,#0
	add ix,sp
	ld l,8(ix)
	ld h,9(ix)
	ld c,(hl)
	inc hl
	ld b,(hl)
	ld l,4(ix)
	ld h,5(ix)
	ld e,6(ix)
	ld d,7(ix)
	ld a,d
	or e
	jr z,9$
1$:	ld a,(hl)
	add a,c
	ld c,a
	ld (hl),a
	inc hl
	ld a,(hl)
	adc a,b
	ld b,a
	ld (hl),a
	inc hl
	dec de
	ld a,d
	or e
	jr nz,1$
9$:	ld l,8(ix)
	ld h,9(ix)
	ld (hl),c
	inc hl
	ld (hl),b
	pop ix
	ret
; void out8(uint8_t *p, uint16_t n)  (reg 6 already selected)
_out8:
	ld hl,#2
	add hl,sp
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a          ; HL = n
	ex de,hl        ; HL = p, DE = n
	ld a,d
	or e
	ret z
1$:	WBUSY
	ld a,(hl)
	out (0x7F),a
	inc hl
	dec de
	ld a,d
	or e
	jr nz,1$
	WAFTER
	ret
; void out16be(uint8_t *p, uint16_t nwords): LE words -> MSB first
_out16be:
	ld hl,#2
	add hl,sp
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld c,(hl)
	inc hl
	ld b,(hl)
	ex de,hl
	ld a,b
	or c
	ret z
1$:	WBUSY
	inc hl
	ld a,(hl)
	out (0x7F),a
	WAFTER
	dec hl
	ld a,(hl)
	out (0x7F),a
	inc hl
	inc hl
	dec bc
	ld a,b
	or c
	jr nz,1$
	ret
; void out16hi(uint8_t *p, uint16_t nwords): high bytes only (16->8 bit)
_out16hi:
	ld hl,#2
	add hl,sp
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld c,(hl)
	inc hl
	ld b,(hl)
	ex de,hl
	ld a,b
	or c
	ret z
	inc hl
1$:	WBUSY
	ld a,(hl)
	out (0x7F),a
	inc hl
	inc hl
	dec bc
	ld a,b
	or c
	jr nz,1$
	ret
	.globl _halve16,_expand8
; void halve16(uint8_t *p, uint16_t npairs): w[i] = (w[2i]>>1)+(w[2i+1]>>1)
_halve16:
	push ix
	ld ix,#0
	add ix,sp
	ld l,4(ix)
	ld h,5(ix)
	ld e,l
	ld d,h
	ld c,6(ix)
	ld b,7(ix)
	ld a,b
	or c
	jr z,9$
1$:	push bc
	ld c,(hl)
	inc hl
	ld b,(hl)
	inc hl
	ld a,(hl)
	inc hl
	push hl
	ld h,(hl)
	ld l,a
	sra h
	rr l
	sra b
	rr c
	add hl,bc
	ex de,hl
	ld (hl),e
	inc hl
	ld (hl),d
	inc hl
	ex de,hl
	pop hl
	inc hl
	pop bc
	dec bc
	ld a,b
	or c
	jr nz,1$
9$:	pop ix
	ret
; void expand8(uint8_t *p, uint16_t n): bytes -> LE words (byte<<8), in place
_expand8:
	push ix
	ld ix,#0
	add ix,sp
	ld c,6(ix)
	ld b,7(ix)
	ld a,b
	or c
	jr z,9$
	ld l,4(ix)
	ld h,5(ix)
	add hl,bc
	dec hl
	push hl
	add hl,bc       ; DE = p+2n-1 (high byte of last word)
	ex de,hl
	pop hl
1$:	ld a,(hl)
	dec hl
	ex de,hl
	ld (hl),a
	dec hl
	ld (hl),#0
	dec hl
	ex de,hl
	dec bc
	ld a,b
	or c
	jr nz,1$
9$:	pop ix
	ret
	.area _CODE
	.globl _play_x,_play_l,s__PLAY,l__PLAY
_play_x:	.dw s__PLAY
_play_l:	.dw l__PLAY

; void in8(uint8_t *p, uint16_t n) sdcccall(0) : read n bytes from OPL4 wave data port
	.globl _in8
_in8:
	ld hl,#2
	add hl,sp
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a          ; HL = n
	ex de,hl        ; HL = p, DE = n
	ld a,d
	or e
	ret z
1$:	WBUSY
	in a,(0x7F)
	ld (hl),a
	inc hl
	dec de
	ld a,d
	or e
	jr nz,1$
	ret

; ---- v8: play code segment in page 1 ----
	.globl _put_p1,_get_p1
_put_p1:	; void put_p1(uint16_t seg) sdcccall(0)
	ld hl,#2
	add hl,sp
	ld a,(hl)
	ld hl,(_maptab)
	ld de,#0x1E
	add hl,de
	jp (hl)
_get_p1:
	ld hl,(_maptab)
	ld de,#0x21
	add hl,de
	call callhl
	ld l,a
	ld h,#0
	ret
; void seg_decomp(uint16_t seg, uint16_t src, uint16_t dst) sdcccall(0)
; Decompresses LZSS stream at src (page 2) into dst (page 1 = seg)
	.globl _seg_decomp,_seg_dup,_pl_off,_fm_off,_fs_off
_pl_off:	.dw 0xFFFC
_fm_off:	.dw 0xFFFD
_fs_off:	.dw 0xFFFE
_seg_decomp:
	jp	0x8000
; void seg_dup(uint16_t p1_seg_dir, uint16_t p2_ss) sdcccall(0)
; Copy 16 KB between primary-mapper page-1 segment (low byte of arg0)
; and any-slot page-2 segment/slot (arg1: low=seg, high=slot).
; Direction: high byte of arg0 == 0 -> p2->p1 (restore); != 0 -> p1->p2 (save).
_seg_dup:
	ld	hl,#2
	add	hl,sp
	ld	c,(hl)		; C = p1_seg
	inc	hl
	ld	d,(hl)		; D = dir (0=p2->p1, 1=p1->p2)
	inc	hl
	ld	a,(hl)		; A = p2_seg
	inc	hl
	ld	b,(hl)		; B = p2_slot
	push	bc
	push	de
	call	_p2_map_ab
	ld	e,#0x21
	call	sd_m
	ld	(pscur),a
	pop	de
	pop	bc
	di
	ld	a,c
	push	de
	call	sd_p1
	pop	de
	ld	a,d
	ld	hl,#0x8000
	ld	de,#0x4000
	or	a
	jr	z,sd_go
	ex	de,hl
sd_go:
	ld	bc,#0x4000
	ldir
	ld	a,(pscur)
	call	sd_p1
	ld	a,(_orig_p2)
	ld	l,a
	ld	h,#0
	push	hl
	call	_put_p2
	pop	af
	ei
	ret
sd_p1:	ld	e,#0x1E
sd_m:	ld	d,#0
	ld	hl,(_maptab)
	add	hl,de
	jp	(hl)
pscur:	.db 0
	.globl _ovl_base,s__LOAD
_ovl_base:	.dw s__LOAD
; ---- conservative exit helpers ----
	.globl _get_cpu,_set_cpu,_fre_seg
	.area _CODE
_get_cpu:	; uint8_t get_cpu(void): BIOS GETCPU (0x0183) via CALSLT; 0xFF if not turboR
	push ix
	push iy
	ld a,(0xFCC1)
	ld hl,#0x002D
	call 0x000C	; RDSLT main ROM: MSX version
	ei
	cp #3
	ld l,#0xFF
	jr c,1$
	ld iy,(0xFCC0)
	ld ix,#0x0183
	call 0x001C
	ei
	and #3
	ld l,a
1$:	pop iy
	pop ix
	ret
_set_cpu:	; void set_cpu(uint16_t m): BIOS CHGCPU (0x0180)
	ld hl,#2
	add hl,sp
	ld a,(hl)
	push ix
	push iy
	ld iy,(0xFCC0)
	ld ix,#0x0180
	call 0x001C
	ei
	pop iy
	pop ix
	ret
_fre_seg:	; void fre_seg(uint16_t ss): DOS2 mapper FRE_SEG (maptab+3), low=seg, high=slot
	ld hl,#2
	add hl,sp
	ld e,(hl)
	inc hl
	ld d,(hl)
	push ix
	push iy
	push de
	call p2_enter_dos
	pop de
	push hl
	ld a,e
	ld b,d
	ld hl,(_maptab)
	inc hl
	inc hl
	inc hl
	call callhl
	ei
	pop hl
	call p2_leave_dos
	pop iy
	pop ix
	ret

; ---- file selector support ----
	.globl _dosix
	.area _CODE
; uint8_t dosix(uint16_t fn, uint16_t de, uint16_t b, uint16_t ix) sdcccall(0): BDOS call with DE, B, IX (FFIRST/FNEXT); returns A
_dosix:
	push ix
	push iy
	ld hl,#6
	add hl,sp
	ld c,(hl)
	inc hl
	inc hl
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld b,(hl)
	inc hl
	inc hl
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	push hl
	pop ix
	call 5
	pop iy
	pop ix
	ld l,a
	ret

; ---- visited (pos,row) 8KB bitmap in mapper segment _vis_ss ----
	.globl _vis_ss,_vis_clr,_vis_set,_vis_tst
	.area _DATA
_vis_ss:	.dw 0xFFFF
	.area _CODE
	.area _CODE
; HL = address of the instruction following the call (used by the startup relocator in its file location)
	.globl _getpc
_getpc::
	pop hl
	jp (hl)

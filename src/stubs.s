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

; void pick(uint8_t *dst, uint8_t *src, uint16_t n, uint8_t stp) sdcccall(0)
	.globl _pick
_pick:
	push ix
	ld ix,#4
	add ix,sp
	ld e,0(ix)
	ld d,1(ix)
	ld l,2(ix)
	ld h,3(ix)
	ld c,4(ix)
	ld b,5(ix)
	ld a,6(ix)
	dec a
	jr z,3$         ; stp 1 -> ldir
	ld (pk_sk),a
	ld a,b
	or c
	jr z,4$
2$:	ldi
	jp po,4$
	ld a,(pk_sk)
	add a,l
	ld l,a
	adc a,h
	sub l
	ld h,a
	jr 2$
4$:	pop ix
	ret
3$:	ld a,b
	or c
	jr z,6$
	ldir
6$:	pop ix
	ret

pk_sk:	.db 0

; ---- v8: play code segment in page 1 ----
	.globl _put_p1,_get_p1,_ps_copy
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
; void ps_copy(uint16_t seg) sdcccall(0): copy l__PLAY bytes from 0x8000 (COM image) to segment seg at 0x4000
_ps_copy:
	ld hl,#2
	add hl,sp
	ld a,(hl)
	push af
	ld hl,(_maptab)
	ld de,#0x21
	add hl,de
	call callhl		; a = current p1
	ld (pscur),a
	pop af
	di
	ld hl,(_maptab)
	ld de,#0x1E
	add hl,de
	call callhl		; put_p1(seg)
	ld hl,#0x8000
	ld de,#0x4000
	ld bc,#l__PLAY
	ldir
	; v1.8b: FM helper stored after FSEL in the COM image -> PLAY segment 0x7D90
	ld hl,#0x8000
	ld de,#l__PLAY
	add hl,de
	ld de,#l__FSEL
	add hl,de
	ld de,#0x7D90
	ld bc,#0xFFFE	; patched by build.sh with FM helper length
	ldir
	ld a,(pscur)
	ld hl,(_maptab)
	ld de,#0x1E
	add hl,de
	call callhl
	ei
	ret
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
	.globl _seg_copy,_dosix,_play_len,_fsel_len,l__FSEL,l__PLAY
	.area _CODE
_play_len:	.dw l__PLAY
_fsel_len:	.dw l__FSEL
; void seg_copy(uint16_t seg, uint16_t src, uint16_t len) sdcccall(0): copy len bytes from src (page 0/2/3) to segment seg at 0x4000
_seg_copy:
	ld hl,#2
	add hl,sp
	ld a,(hl)
	inc hl
	inc hl
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld c,(hl)
	inc hl
	ld b,(hl)
	push de
	push bc
	push af
	ld hl,(_maptab)
	ld de,#0x21
	add hl,de
	call callhl
	ld (pscur),a
	pop af
	di
	ld hl,(_maptab)
	ld de,#0x1E
	add hl,de
	call callhl
	pop bc
	pop hl
	ld de,#0x4000
	ldir
	ld a,(pscur)
	ld hl,(_maptab)
	ld de,#0x1E
	add hl,de
	call callhl
	ei
	ret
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
_vis_clr:
	ld hl,(_vis_ss)
	inc h
	ret z
	dec h
	call _p2_map_hl
	ld hl,#0x8000
	ld de,#0x8001
	ld bc,#0x1FFF
	ld (hl),#0
	ldir
	ret
; A=pos, L=row -> maps _vis_ss, HL=0x8000+pos*32+(row>>3), A=1<<(row&7), NZ (or Z if _vis_ss==0xFFFF)
vis_ptr:
	ld h,a
	push hl
	ld hl,(_vis_ss)
	inc h
	jr z,vp_no
	dec h
	call _p2_map_hl
	pop de
	ld l,d
	ld h,#0
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	ld a,e
	rrca
	rrca
	rrca
	and #0x1F
	or l
	ld l,a
	set 7,h
	ld a,e
	and #7
	inc a
	ld b,a
	xor a
	scf
1$:	rla
	djnz 1$
	or a
	ret
vp_no:	pop hl
	xor a
	ret
_vis_set:
	call vis_ptr
	ret z
	or (hl)
	ld (hl),a
	ret
_vis_tst:
	call vis_ptr
	ret z
	and (hl)
	ret


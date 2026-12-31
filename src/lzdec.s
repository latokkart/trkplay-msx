	.module lzdec
	.r800
	.globl _maptab
	.area _LZDEC (ABS)
	.org 0x8000
; void seg_decomp(uint16_t seg, uint16_t src, uint16_t dst) __sdcccall(0) at 0x8000
	push	ix
	ld	ix,#4
	add	ix,sp
	ld	hl,(_maptab)
	ld	de,#0x21
	add	hl,de
	call	lz_callhl
	ld	(lz_cur),a
	di
	ld	a,0(ix)
	ld	(lz_dst),a
	ld	hl,(_maptab)
	ld	de,#0x1E
	add	hl,de
	call	lz_callhl
	ld	l,2(ix)
	ld	h,3(ix)		; HL = src
	ld	e,4(ix)
	ld	d,5(ix)		; DE = dst
	; --- dzx7_standard (Einar Saukas) ---
	ld	a,#0x80
dzx7s_copy_byte_loop:
	bit	7,h
	jp	z,lz_literal_low
	ldi
dzx7s_main_loop:
	call	dzx7s_next_bit
	jr	nc,dzx7s_copy_byte_loop
	push	de
	ld	bc,#0
	ld	d,b
dzx7s_len_size_loop:
	inc	d
	call	dzx7s_next_bit
	jr	nc,dzx7s_len_size_loop
	jr	dzx7s_len_value_skip
dzx7s_len_value_loop:
	call	dzx7s_next_bit
dzx7s_len_value_skip:
	rl	c
	rl	b
	jr	c,dzx7s_exit
	dec	d
	jr	nz,dzx7s_len_value_loop
	inc	bc
	bit	7,h
	jp	z,lz_offset_low
	ld	e,(hl)
	inc	hl
lz_offset_ready:
	sla	e
	inc	e
	jr	nc,dzx7s_offset_end
	ld	d,#0x10
dzx7s_rld_next_bit:
	call	dzx7s_next_bit
	rl	d
	jr	nc,dzx7s_rld_next_bit
	inc	d
	srl	d
dzx7s_offset_end:
	rr	e
	ex	(sp),hl		; HL = dst, (sp) = src
	push	hl		; save dst
	sbc	hl,de		; HL = dst - off (CF=1 from rr e)
	pop	de		; DE = dst
	ldir			; copy BC bytes from dst-off -> dst; DE = new dst
	pop	hl		; HL = src
	jr	dzx7s_main_loop
dzx7s_exit:
	pop	de
	ld	a,(lz_cur)
	ld	hl,(_maptab)
	ld	de,#0x1E
	add	hl,de
	call	lz_callhl
	ei
	pop	ix
	ret
dzx7s_next_bit:
	add	a,a
	ret	nz
	bit	7,h
	jr	z,lz_bit_low
	ld	a,(hl)
	inc	hl
	rla
	ret

; Compressed data may also occupy the startup-only gap 0x7800..0x7FFF
; in the original page 1. Switch to that page only for source reads.
lz_literal_low:
	call	lz_lowread
	push	af
	ld	a,(lz_byte)
	ld	(de),a
	pop	af
	inc	de
	call	lz_lowinc
	jp	dzx7s_main_loop

lz_offset_low:
	call	lz_lowread
	push	af
	ld	a,(lz_byte)
	ld	e,a
	pop	af
	call	lz_lowinc
	jp	lz_offset_ready

lz_bit_low:
	call	lz_lowread
	call	lz_lowinc
	ld	a,(lz_byte)
	rla
	ret

lz_lowinc:
	inc	hl
	push	af
	ld	a,h
	cp	#0x80
	jr	nz,li_ns
	ld	a,l
	or	a
	jr	nz,li_ns
	ld	hl,(_ld_tab+18)		; crossed 0x8000: continue in saved slice at sl
	jr	li_done
li_ns:	; end of saved slice (sl + lzd_len) -> base
	push	de
	ld	de,(_ld_tab+18)
	push	hl
	or	a
	sbc	hl,de
	ld	de,(_ld_tab+4)
	or	a
	sbc	hl,de
	pop	hl
	jr	nz,li_keep
	ld	hl,(_ld_tab+16)
li_keep:
	pop	de
li_done:
	pop	af
	ret

lz_lowread:
	push	af
	push	bc
	push	de
	push	hl
	ld	a,(lz_cur)
	call	lz_setp1
	pop	hl
	push	hl
	ld	a,(hl)
	ld	(lz_byte),a
	ld	a,(lz_dst)
	call	lz_setp1
	pop	hl
	pop	de
	pop	bc
	pop	af
	ret

lz_setp1:
	ld	hl,(_maptab)
	ld	de,#0x1E
	add	hl,de
	jp	(hl)
lz_callhl:
	jp	(hl)
lz_cur:	.db 0
lz_dst:	.db 0
lz_byte:	.db 0
lz_end:

; void ld_unpack(void): decompress the LOAD overlay (stored compressed in the COM)
; from (_ld_off) to s__LOAD in page 0. Plain RAM access: at startup all pages are TPA.
	.globl _ld_unpack,s__LOAD
	.globl _ld_unpack
_ld_unpack::
	push ix
	push iy
	; Runs from its FILE location (sl + offset), before lzdec is at 0x8000.
	; Only relative jumps and PC-relative table access until lzdec is copied to 0x8000.
	.globl _getpc
	call _getpc			; resident: HL = address of p0_pc
p0_pc:	push hl
	pop ix			; IX = address of p0_pc
	push ix
	pop iy
	ld de,#_ld_tab - p0_pc
	add iy,de		; IY = table (file location)
	; 1. move tail [sl, sl+tail_len) -> [R, 0xC800), backwards (dst > src)
	ld l,18(iy)
	ld h,19(iy)		; sl
	ld c,0(iy)
	ld b,1(iy)		; tail_len
	add hl,bc
	dec hl
	ld e,2(iy)
	ld d,3(iy)		; R
	ex de,hl
	add hl,bc
	dec hl
	ex de,hl
	lddr
	; The slice save below uses LDIR. LDIR re-fetches its own opcode, so it must not
	; run from the file location: the slice stored at sl covers that opcode and would
	; stop the copy early (and would also overwrite the file-location table at IY).
	; Continue in the relocated copy of this code at R, with IY on the relocated table.
	ld l,2(iy)
	ld h,3(iy)		; R
	ld de,#_ld_tab - 0x8000
	add hl,de
	push hl
	pop iy			; IY = relocated table
	ld l,2(iy)
	ld h,3(iy)		; R
	ld de,#p0_saveslice - 0x8000
	add hl,de
	jp (hl)			; run the rest from the relocated copy
p0_saveslice:
	; 1b. the combined streams lie linearly across 0x8000, where lzdec will be copied.
	; Save the slice [0x8000, base) into the vacated area at sl (free until LOAD is unpacked,
	; which happens only after all overlays are decompressed).
	ld hl,#0x8000
	ld e,18(iy)
	ld d,19(iy)
	ld c,4(iy)
	ld b,5(iy)
	ldir
	; 2. lzdec: R -> 0x8000 (forward, no overlap)
	ld l,2(iy)
	ld h,3(iy)
	ld de,#0x8000
	ld c,4(iy)
	ld b,5(iy)
	ldir
	jp p0_reloc2		; now in the 0x8000 copy
p0_reloc2:
	ld iy,#_ld_tab
p0_reloc_done:
	pop iy
	pop ix
	ret
; _ld_finish: called at the start of song() (LOAD not yet in use). Copies ld_z from the
; relocated tail to ld_src and unpacks LOAD in place. Runs once.
	.globl _ld_finish
_ld_finish::
	ld a,(p0_done)
	or a
	ret nz
	inc a
	ld (p0_done),a
	push ix
	push iy
	ld iy,#_ld_tab
	ld l,2(iy)
	ld h,3(iy)
	ld c,4(iy)
	ld b,5(iy)
	add hl,bc
	ld e,6(iy)
	ld d,7(iy)
	ld c,8(iy)
	ld b,9(iy)
	call cp_any
	ld hl,(_ld_tab+6)
	ld de,#s__LOAD
	ld a,#0x80
p0_copy_byte_loop:
	ldi
p0_main_loop:
	call p0_next_bit
	jr nc,p0_copy_byte_loop
	push de
	ld bc,#0
	ld d,b
p0_len_size_loop:
	inc d
	call p0_next_bit
	jr nc,p0_len_size_loop
	jr p0_len_value_skip
p0_len_value_loop:
	call p0_next_bit
p0_len_value_skip:
	rl c
	rl b
	jr c,p0_exit
	dec d
	jr nz,p0_len_value_loop
	inc bc
	ld e,(hl)
	inc hl
	sla e
	inc e
	jr nc,p0_offset_end
	ld d,#0x10
p0_rld_next_bit:
	call p0_next_bit
	rl d
	jr nc,p0_rld_next_bit
	inc d
	srl d
p0_offset_end:
	rr e
	ex (sp),hl
	push hl
	sbc hl,de
	pop de
	ldir
	pop hl
	jr p0_main_loop
p0_exit:
	pop de
	pop iy
	pop ix
	; Copy command-line temp-cleanup stub into 0xC8A0 (unused on a command-line run).
	ld hl,#del_stub
	ld de,#0xC8A0
	ld bc,#del_stub_end-del_stub
	ldir
	ret
p0_next_bit:
	add a,a
	ret nz
	ld a,(hl)
	inc hl
	rla
	ret
p0_csrc:	.dw 0
p0_done:	.db 0

; relocation table, patched by build.sh:
; tail_len, R, lzd_len, ld_src, ld_len, comb_len, LOW, LOWLEN, base, sl
	.globl _ld_tab
_ld_tab::
	.dw 0,0,0,0,0,0,0,0,0,0
; copy BC bytes: HL=src, DE=dst, chooses direction (overlap-safe)
cp_any:
	ld a,b
	or c
	ret z
	ld a,d
	cp h
	jr c,cp_fwd
	jr nz,cp_bwd
	ld a,e
	cp l
	jr c,cp_fwd
	jr z,cp_ret
cp_bwd:
	add hl,bc
	dec hl
	ex de,hl
	add hl,bc
	dec hl
	ex de,hl
	lddr
cp_ret:
	ret
cp_fwd:
	ldir
	ret

	.globl _get_p1,_put_p1,_ps_seg,_fre_seg
; Copied to 0xC8A0. Called instead of fre_seg(ps_seg) on command-line exit.
; Stack: return, ps_seg word, saved BC.
del_stub:
	call _get_p1
	push hl
	ld a,(_ps_seg)
	ld l,a
	ld h,#0
	push hl
	call _put_p1
	pop hl
	call 0x7F40
	pop hl
	push hl
	call _put_p1
	pop hl
	jp _fre_seg
del_stub_end:

	.module vis5
	.r800
	.include "choffs.inc"
	.area _VIS (ABS)

; ---- b5b smooth 3-row text visualizer in vis_seg (mapped at 0xA000 via page 2) ----
; NOTE: all entry points (v5_tick, v5_mode, v5_exit, v5_draw) are called via vis_call
; in tka.s with interrupts disabled (DI). Never execute EI inside this module!
	.globl v5_tick,v5_mode,v5_exit,v5_draw
	.globl _vis_on,_nchp,_g_chb,_vw,_vaddr,_ch_fl,_fl_any
	.org 0xA000

VIS_GBASE = 0xF0	; contiguous 9 custom glyphs: 0xF0..0xF7 (1..8px fill), 0xF8 (peak cap)
VIS_PEAK  = 0xF8

vis_levels: .ds 32
vis_peaks:  .ds 32
vis_saved:  .ds 72	; 9 glyphs * 8 bytes
vis_inst:   .db 0

; 9 contiguous 6x8 TEXT2 patterns (bits 7..2 visible, bits 1..0 ignored):
; 0xF0..0xF7 = bottom-up 1..8 pixel rows; 0xF8 = sleek 2px horizontal peak cap
vis_glyph:
	.db 0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFC	; 0xF0: 1/8
	.db 0x00,0x00,0x00,0x00,0x00,0x00,0xFC,0xFC	; 0xF1: 2/8
	.db 0x00,0x00,0x00,0x00,0x00,0xFC,0xFC,0xFC	; 0xF2: 3/8
	.db 0x00,0x00,0x00,0x00,0xFC,0xFC,0xFC,0xFC	; 0xF3: 4/8
	.db 0x00,0x00,0x00,0xFC,0xFC,0xFC,0xFC,0xFC	; 0xF4: 5/8
	.db 0x00,0x00,0xFC,0xFC,0xFC,0xFC,0xFC,0xFC	; 0xF5: 6/8
	.db 0x00,0xFC,0xFC,0xFC,0xFC,0xFC,0xFC,0xFC	; 0xF6: 7/8
	.db 0xFC,0xFC,0xFC,0xFC,0xFC,0xFC,0xFC,0xFC	; 0xF7: 8/8
	.db 0x00,0x00,0x00,0x00,0x00,0xFC,0xFC,0x00	; 0xF8: peak cap

; Set VDP R#14 = A (VRAM A16..A14)
vis_r14:
	out (0x99),a
	ld a,#0x8E
	out (0x99),a
	ret

; Compute TEXT2 Color Table base from VDP R#3 (0xF3E2) and R#10 (0xFFE9)
; Sets R#14 = A16..A14, returns HL = A13..A0
vis_ctbase:
	ld a,(0xFFE9)	; RG10SAV
	and #0x07
	call vis_r14
	ld a,(0xF3E2)	; RG3SAV
	and #0xF8
	rrca
	rrca
	ld h,a
	ld l,#0
	ret

; Compute TEXT2 Pattern Generator Table address for VIS_GBASE (0xF0) from VDP R#4 (0xF3E3)
; PGT base = (R#4 & 0x3F) * 0x0800; offset = 0xF0 * 8 = 0x0780
; Sets R#14 = A16..A14, returns HL = A13..A0
vis_pgtbase:
	ld a,(0xF3E3)	; RG4SAV
	and #0x3F
	ld c,a
	srl a
	srl a
	srl a
	call vis_r14
	ld a,c
	and #0x07
	rlca
	rlca
	rlca
	add a,#0x07	; + high byte of 0x0780
	ld h,a
	ld l,#0x80	; + low byte of 0x0780
	ret

; Set VRAM write address (A13..A0 in HL; caller sets R#14)
vis_setw_raw:
	ld a,l
	out (0x99),a
	ld a,h
	and #0x3F
	or #0x40
	out (0x99),a
	ret

; Set VRAM read address (A13..A0 in HL; caller sets R#14)
vis_setr_raw:
	ld a,l
	out (0x99),a
	ld a,h
	and #0x3F
	out (0x99),a
	ret

; Set VRAM write address in page 0 (R#14 = 0)
vis_setw0:
	xor a
	call vis_r14
	jr vis_setw_raw

vis_install:
	ld a,(vis_inst)
	or a
	ret nz
	inc a
	ld (vis_inst),a
	; Save 72 bytes of original patterns at PGT + 0xF0*8
	call vis_pgtbase
	call vis_setr_raw
	ld hl,#vis_saved
	ld b,#72
vis_sv1:
	in a,(0x98)
	ld (hl),a
	inc hl
	djnz vis_sv1
	; Write 72 bytes of custom bar/peak patterns
	call vis_pgtbase
	call vis_setw_raw
	ld hl,#vis_glyph
	ld b,#72
vis_sv2:
	ld a,(hl)
	out (0x98),a
	inc hl
	djnz vis_sv2
	xor a
	call vis_r14
	; Clear levels and peaks
	ld hl,#vis_levels
	ld de,#vis_levels+1
	ld bc,#63
	ld (hl),#0
	ldir
	ret

vis_restore:
	ld a,(vis_inst)
	or a
	ret z
	xor a
	ld (vis_inst),a
	call vis_pgtbase
	call vis_setw_raw
	ld hl,#vis_saved
	ld b,#72
vis_rs1:
	ld a,(hl)
	out (0x98),a
	inc hl
	djnz vis_rs1
	xor a
	call vis_r14
	; Restore standard MSX2 palette 3 (R=3, G=7, B=3)
	ld a,#0x33
	ld e,#0x07
	jp vis_pal

; A = (R<<4)|B, E = G, color 3 (TEXT2 blink fg)
vis_pal:
	push af
	ld a,#3
	out (0x99),a
	ld a,#0x90
	out (0x99),a
	pop af
	out (0x9A),a
	ld a,e
	out (0x9A),a
	ret

; Fill D bytes with E at HL (R#14 already set)
vis_vfill_raw:
	call vis_setw_raw
	ld b,d
	ld a,e
vis_vf1:
	out (0x98),a
	djnz vis_vf1
	ret

; Fill D bytes with E at HL in VRAM page 0 (R#14 = 0)
vis_vfill0:
	xor a
	call vis_r14
	jr vis_vfill_raw

vis_clearbars:
	; Clear Name Table rows 18..20 (240 bytes) and row 23 (80 bytes)
	ld hl,#18*80
	ld de,#0xF020
	call vis_vfill0
	ld hl,#23*80
	ld de,#0x5020
	call vis_vfill0
	; Clear entire Color Table (240 bytes = rows 0..23)
	call vis_ctbase
	ld de,#0xF000
	call vis_vfill_raw
	xor a
	call vis_r14
	; Restore standard MSX2 palette 3
	ld a,#0x33
	ld e,#0x07
	jp vis_pal

v5_exit:
	call vis_restore
	call vis_clearbars
	; Turn off TEXT2 blink (R#13 = 0, R#12 = 0)
	xor a
	ld (0xFFEC),a
	out (0x99),a
	ld a,#0x8D
	out (0x99),a
	xor a
	ld (0xFFEB),a
	out (0x99),a
	ld a,#0x8C
	out (0x99),a
	xor a
	call vis_r14
	ret

; Compute clean centered layout in 80 columns for any _nchp (1..32)
; <=8 ch: vw=8, vg=min(4, (80-8*n)/(n-1)); >8 ch: vg=1, vw=max(1, (80-(n-1))/n)
; Writes (_vw) and _vaddr[0..31] (base = 23*80 + vl, step = vw + vg)
vis_layout:
	ld a,(_nchp)
	or a
	jr nz,vl_nz
	ld a,#1
vl_nz:
	cp #33
	jr c,vl_ok
	ld a,#32
vl_ok:
	ld c,a		; c = n (1..32)
	cp #9
	jr nc,vl_gt8
	; n <= 8: vw = 8
	ld d,#8		; d = vw
	cp #1
	jr nz,vl_g8
	ld e,#0		; e = vg
	jr vl_tot
vl_g8:
	; vg = min(4, (80 - n*8) / (n - 1))
	ld a,c
	add a,a
	add a,a
	add a,a
	ld b,a
	ld a,#80
	sub b		; a = 80 - n*8
	ld b,c
	dec b		; b = n - 1
	ld e,#0
vl_d1:
	sub b
	jr c,vl_d1e
	inc e
	jr vl_d1
vl_d1e:
	ld a,e
	cp #5
	jr c,vl_tot
	ld e,#4
	jr vl_tot
vl_gt8:
	; n > 8: vg = 1, vw = max(1, (80 - (n - 1)) / n)
	ld e,#1
	ld a,#81
	sub c		; a = 80 - (n - 1)
	ld d,#0
vl_d2:
	sub c
	jr c,vl_d2e
	inc d
	jr vl_d2
vl_d2e:
	ld a,d
	or a
	jr nz,vl_tot
	ld d,#1
vl_tot:
	; d = vw, e = vg, c = n. Compute tot = n*vw + (n-1)*vg
	ld a,d
	ld (_vw),a
	xor a
	ld b,c
vl_m1:
	add a,d
	djnz vl_m1
	ld b,c
	dec b
	jr z,vl_m2e
vl_m2:
	add a,e
	djnz vl_m2
vl_m2e:
	; vl = (80 - tot) >> 1
	ld b,a
	ld a,#80
	sub b
	srl a
	; HL = 23*80 + vl = 1840 + vl
	ld l,a
	ld h,#0
	ld bc,#1840
	add hl,bc
	; step = vw + vg in DE
	ld a,d
	add a,e
	ld e,a
	ld d,#0
	ld ix,#_vaddr
	ld b,#32
vl_fill:
	ld 0(ix),l
	ld 1(ix),h
	add hl,de
	inc ix
	inc ix
	djnz vl_fill
	ret

; Hide the text cursor during playback: CSRSW=0 and erase a cursor block (0xFF) at the cursor position.
vis_cursor_off:
	xor a
	ld (0xFCA9),a
	ld a,(0xF3DC)	; CSRY (1-based)
	dec a
	ld l,a
	ld h,#0
	ld d,h
	ld e,l
	add hl,hl
	add hl,hl
	add hl,de	; *5
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl	; *80
	ld a,(0xF3DD)	; CSRX (1-based)
	dec a
	ld e,a
	ld d,#0
	add hl,de
	xor a
	call vis_r14
	push hl
	call vis_setr_raw
	in a,(0x98)
	pop hl
	cp #0xFF
	ret nz
	call vis_setw_raw
	ld a,#0x20
	out (0x98),a
	ret

v5_mode:
	call vis_cursor_off
	push ix
	call vis_layout
	pop ix
	; First clear entire Color Table (rows 0..23) so header/status never blink
	call vis_ctbase
	ld de,#0xF000
	call vis_vfill_raw
	ld a,(_vis_on)
	or a
	jp z,vis_clearbars
	call vis_install
	; Clear rows 18..20 and 23 in Name Table
	ld hl,#18*80
	ld de,#0xF020
	call vis_vfill0
	ld hl,#23*80
	ld de,#0x5020
	call vis_vfill0
	; Enable alternate color (color 3) ONLY on rows 18..20 (CT bytes 180..209)
	call vis_ctbase
	ld bc,#180
	add hl,bc
	ld de,#0x1EFF
	call vis_vfill_raw
	xor a
	call vis_r14
	; Set fixed hi-fi emerald green palette 3 (R=2, G=7, B=2)
	ld a,#0x22
	ld e,#0x07
	call vis_pal
	jp v5_draw

v5_tick:
	ld a,(_vis_on)
	or a
	ret z
	ld a,(vis_inst)
	or a
	jr nz,vis_t1
	call vis_install
vis_t1:
	call vis_update
	jp v5_draw

; Per-tick attack (from _ch_fl note-on trigger + channel volume) and smooth decay
vis_update:
	ld a,(_nchp)
	or a
	ret z
	push ix
	push iy
	ld b,a
	ld ix,(_g_chb)
	ld hl,#vis_levels
	ld de,#vis_peaks
	ld iy,#_ch_fl
vis_ul:
	push bc
	push hl
	push de
	ld a,0(iy)
	or a
	jr z,vis_dec
	; New note-on on this channel: consume flag, compute target height 4..24 from O_vol
	ld 0(iy),#0
	ld a,O_vol(ix)
	or a
	jr z,vis_dec
	cp #65
	jr c,vis_vok
	ld a,#64
vis_vok:
	; target = (vol * 3) >> 3  (0..24), min 4 for audible notes
	ld e,a
	add a,a
	add a,e
	srl a
	srl a
	srl a
	cp #4
	jr nc,vis_tmin
	ld a,#4
vis_tmin:
	cp (hl)
	jr c,vis_pk
	ld (hl),a
	jr vis_pk
vis_dec:
	ld a,(hl)
	or a
	jr z,vis_pk
	dec (hl)
vis_pk:
	pop de
	pop hl
	push hl
	push de
	; Peak hold: bits 7..5 = hold counter (0..7), bits 4..0 = peak level (0..24)
	ld a,(de)
	and #0x1F
	cp (hl)
	jr c,vis_pset
	jr z,vis_pset
	ld a,(de)
	ld c,a
	and #0xE0
	jr z,vis_pfall
	ld a,c
	sub #0x20
	ld (de),a
	jr vis_pnx
vis_pfall:
	ld a,c
	and #0x1F
	or a
	jr z,vis_pnx
	dec a
	or #0x40
	ld (de),a
	jr vis_pnx
vis_pset:
	ld a,(hl)
	or #0xE0
	ld (de),a
vis_pnx:
	ld bc,#0x00EC
	add ix,bc
	inc iy
	pop de
	pop hl
	inc hl
	inc de
	pop bc
	djnz vis_ul
	xor a
	ld (_fl_any),a
	pop iy
	pop ix
	ret

; C = char, B = count
vis_rep:
	ld a,b
	or a
	ret z
vis_rp1:
	ld a,c
	out (0x98),a
	djnz vis_rp1
	ret

v5_draw:
	ld a,(_nchp)
	or a
	ret z
	xor a
	call vis_r14
	ld a,(_nchp)
	ld (vis_chn),a
	ld hl,#_vaddr
	ld (vis_vp),hl
	ld hl,#vis_levels
	ld (vis_lp),hl
	ld hl,#vis_peaks
	ld (vis_pp),hl
vis_dl:
	; Draw 3 rows: ri=0 -> row 20 (vaddr-240), ri=1 -> row 19 (vaddr-320), ri=2 -> row 18 (vaddr-400)
	xor a
	ld (vis_ri),a
vis_rl:
	ld hl,(vis_vp)
	ld e,(hl)
	inc hl
	ld d,(hl)
	ld hl,#240
	ld a,(vis_ri)
	or a
	jr z,vis_sub
	ld b,a
vis_sb:
	ld a,l
	add a,#80
	ld l,a
	jr nc,vis_sb2
	inc h
vis_sb2:
	djnz vis_sb
vis_sub:
	ex de,hl
	or a
	sbc hl,de
	call vis_setw_raw
	; Fill amount for this row: clamp(level - ri*8, 0..8)
	ld hl,(vis_lp)
	ld a,(hl)
	ld c,a
	ld a,(vis_ri)
	add a,a
	add a,a
	add a,a
	ld b,a
	ld a,c
	sub b
	jr z,vis_blank
	jr c,vis_blank
	cp #8
	jr c,vis_part
	ld a,#8
vis_part:
	add a,#(VIS_GBASE-1)	; 1..8 -> 0xF0..0xF7
	ld c,a
	jr vis_out
vis_blank:
	ld c,#' '
	; idle channel: draw a 2-pixel baseline on the bottom row so every channel slot stays visible
	ld a,(vis_ri)
	or a
	jr nz,vis_out
	ld c,#(VIS_GBASE+1)	; 2-pixel baseline, clearly visible
vis_out:
	ld a,(_vw)
	ld b,a
	call vis_rep
	ld a,(vis_ri)
	inc a
	ld (vis_ri),a
	cp #3
	jr nz,vis_rl
	; Draw falling peak cap (0xF8) only on a cell strictly above the bar's filled cells
	ld hl,(vis_pp)
	ld a,(hl)
	and #0x1F
	or a
	jr z,vis_nx
	dec a
	srl a
	srl a
	srl a
	ld c,a		; c = peak_row (0..2)
	ld hl,(vis_lp)
	ld a,(hl)
	or a
	jr z,vis_pdok
	dec a
	srl a
	srl a
	srl a		; a = level_row (0..2)
	cp c
	jr nc,vis_nx	; skip if peak_row <= level_row
vis_pdok:
	ld hl,(vis_vp)
	ld e,(hl)
	inc hl
	ld d,(hl)
	ld hl,#240
	ld a,c
	or a
	jr z,vis_ps
vis_pb:
	ld a,l
	add a,#80
	ld l,a
	jr nc,vis_pb2
	inc h
vis_pb2:
	dec c
	jr nz,vis_pb
vis_ps:
	ex de,hl
	or a
	sbc hl,de
	call vis_setw_raw
	ld a,(_vw)
	ld b,a
	ld c,#VIS_PEAK
	call vis_rep
vis_nx:
	ld hl,(vis_vp)
	inc hl
	inc hl
	ld (vis_vp),hl
	ld hl,(vis_lp)
	inc hl
	ld (vis_lp),hl
	ld hl,(vis_pp)
	inc hl
	ld (vis_pp),hl
	ld a,(vis_chn)
	dec a
	ld (vis_chn),a
	jp nz,vis_dl
	ret

vis_chn: .db 0
vis_ri:  .db 0
vis_vp:  .dw 0
vis_lp:  .dw 0
vis_pp:  .dw 0

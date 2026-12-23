	.module hwn
	.include "choffs.inc"
	.include "opl.inc"
	.globl _ch_fl,_fl_any
	.globl _hw_note,_g_fnt,_g_chb,_nchp,_hv_st,_hv_t,_hv_nf,vrot
	.area _DATA
_g_fnt:	.ds 2
hn_lp:	.ds 2
hn_en:	.ds 2
_hn_pend:	.ds 2
_hn_pre:	.ds 24
tlp:	.ds 2
vr_rr:	.ds 1
vr_now:	.ds 2
vr_bv:	.ds 1
vr_ba:	.ds 2

; probe: add (timer - tlastp) to 32-bit at addr, tlastp=timer
	.macro TP addr
	push hl
	push de
	call tpr
	ld hl,#addr
	call tad
	pop de
	pop hl
	.endm
	.if HGRID
	.globl hg_init
	.endif
	.area _PLAY

tpr:	in a,(0xE7)
	ld d,a
	in a,(0xE6)
	ld e,a
	in a,(0xE7)
	cp d
	jr nz,tpr
	ld hl,(tlp)
	ld (tlp),de
	ex de,hl
	or a
	sbc hl,de
	ex de,hl
	ret
tad:	ld a,(hl)
	add a,e
	ld (hl),a
	inc hl
	ld a,(hl)
	adc a,d
	ld (hl),a
	inc hl
	ld a,(hl)
	adc a,#0
	ld (hl),a
	inc hl
	ld a,(hl)
	adc a,#0
	ld (hl),a
	ret
F_OK = 8
F_LOOPED = 64
hwr:	push hl			; address+data pair is atomic (no ISR between them), IFF restored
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
; uint8_t hw_note(chan_t*) sdcccall(0): fast note-on for offs==0, else return 0
	.globl _hw_flush,_hn_pend,_hn_pre,hw_prehdr
_hw_note:
	push ix
	ld hl,#4
	add hl,sp
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	push hl
	pop ix
	; note-on flash: ch_fl[(ix-g_chb)/O_SZ]=3
	ld de,(_g_chb)
	or a
	sbc hl,de
	ld de,#O_SZ
	ld bc,#_ch_fl
81$:	or a
	sbc hl,de
	jr c,82$
	inc bc
	jr 81$
82$:	ld a,#3
	ld (bc),a
	ld (_fl_any),a
	push ix
	pop hl
	.if DYNV
	call va_get
	.endif
	TP 0x7D40
	ld a,O_has(ix)
	or a
	jp z,hnno
	ld a,O_s+S_flags(ix)
	and #F_OK
	jp z,hnno
	ld a,O_offs(ix)
	or O_offs+1(ix)
	jp nz,hnno
	; voice rotation: if active, try an idle (hv_st==0) or oldest damping (hv_st==2) voice
	call vrot
	jr nz,920$
	; key off + damp, and mute (level direct) so the wave-number switch below is not heard
	ld a,O_v(ix)
	add a,#0x68
	ld e,O_hw_pan(ix)
	set 6,e
	call hwr
	ld a,O_v(ix)
	add a,#0x50
	ld e,#0xFF
	call hwr
	; give the chip >= 16 timer counts (~62 us, several 23 us sample periods) of damp before the reload
	in a,(0xE6)
	ld e,a
91$:	in a,(0xE6)
	sub e
	cp #16
	jr c,91$
920$:	TP 0x7D24
	ld O_active(ix),#0
	ld hl,#_hn_pre
	ld e,O_v(ix)
	ld d,#0
	add hl,de
	ld a,(hl)
	ld (hl),#0
	or a
	call z,hhdr_w
	xor a
	ld O_hq(ix),a
	ld O_hq+1(ix),a
	ld O_hq+2(ix),a
	ld O_hq+3(ix),a
	ld O_ppos(ix),a
	ld O_ppos+1(ix),a
	ld O_ppos+2(ix),a
	ld O_ppos+3(ix),a
	.if HGRID
	call hg_init
	.endif
	TP 0x7D28
	; pitch: x=3534-outp-768*shift
	ld hl,#3534
	ld e,O_outp(ix)
	ld d,O_outp+1(ix)
	or a
	sbc hl,de
	ld b,O_s+S_shift(ix)
	inc b
	jr 6$
5$:	ld de,#768
	or a
	sbc hl,de
6$:	djnz 5$
	ld O_hw_x(ix),l
	ld O_hw_x+1(ix),h
	; clamp -5376..6143
	ld de,#5376
	add hl,de        ; hl=x+5376 (signed)
	bit 7,h
	jr z,7$
	ld hl,#0
7$:	ld de,#11519
	or a
	sbc hl,de
	jr c,8$
	ld hl,#0
8$:	add hl,de        ; 0..11519
	ld de,#768
	add hl,de        ; xo=x+6144
	ld b,#0xF8       ; oct=-8
9$:	or a
	sbc hl,de
	jr c,10$
	inc b
	jr 9$
10$:	add hl,de
	add hl,hl
	ld de,(_g_fnt)
	add hl,de
	ld e,(hl)
	inc hl
	ld d,(hl)        ; de=fn
	push bc
	push de
	; reg 0x38+v: (oct&15)<<4 | fn>>7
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
	ld a,O_v(ix)
	add a,#0x38
	call hwr
	pop de
	push de
	ld a,e
	add a,a
	or #1
	ld e,a
	ld a,O_v(ix)
	add a,#0x20
	call hwr
	pop hl
	ld de,#1024
	add hl,de
	ld bc,#45224
	.db 0xED,0xC3    ; MULUW HL,BC -> DE:HL
	pop bc           ; b=oct
	ld a,#13
	sub b            ; shift count 6..20
	ld b,a
	.if HGRID
	dec b
	.endif
11$:	srl d
	rr e
	rr h
	rr l
	djnz 11$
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
	ld O_r16(ix),l
	ld O_r16+1(ix),h
	ld O_r16+2(ix),e
	ld O_r16+3(ix),d
	TP 0x7D2C
	call hflush
	; load header (wait for it later, overlapped with the next note)
	ld a,O_v(ix)
	ld e,a
	add a,#0x80
	ld d,a
	ld a,O_s+S_addr+3(ix)	; static header slot k -> wave number 384+k
	or a
	jr z,92$
	add a,#0x80
	ld d,a
92$:	ld a,e
	add a,#0x08
	ld e,d
	call hwr
	TP 0x7D30
	ld (_hn_pend),ix
	call hflush		; real OPL4: finish this header load (LD) before any other register write
	ld O_active(ix),#1
	ld l,#1
	pop ix
	ret
; write header for voice of ix (offs==0 path)
hhdr_w:
	; static header prebuilt at load time (no memory-access mode during play: it stops OPL4 sound generation)
	ld a,O_s+S_addr+3(ix)
	or a
	jr z,hhdr_dyn
	ld O_steady(ix),#1
	bit 5,O_s+S_flags(ix)	; F_LONG: static header covers window 0 only, repoint later
	ret z
	ld O_steady(ix),#0
	ret
hhdr_dyn:
	; lp/en for q=0
	ld l,O_s+S_len(ix)
	ld h,O_s+S_len+1(ix)
	ld c,O_s+S_len+2(ix)
	ld b,O_s+S_len+3(ix)
	ld a,b
	or a
	jr nz,hbig
	bit 6,O_s+S_flags(ix)
	jr z,hnl
	; looped: need LE<=65536
	ld a,c
	or a
	jr z,hl1
	dec a
	jr nz,hbig
	ld a,l
	or h
	jr nz,hbig
hl1:	dec hl
	ld (hn_en),hl
	ld l,O_s+S_ls(ix)
	ld h,O_s+S_ls+1(ix)
	ld (hn_lp),hl
	jr hst1
hnl:	; not looped: av=LE+16 <=65536
	ld a,c
	or a
	jr nz,hbig
	ld de,#16
	push hl
	add hl,de
	pop de
	jr nc,hnl1
	ld a,l
	or h
	jr nz,hbig
hnl1:	dec hl
	ld (hn_en),hl
	ld hl,#8		; loop start len+8: strictly inside the 16 zero frames
	add hl,de
	ld (hn_lp),hl
hst1:	ld O_steady(ix),#1
	jr hhdr
hbig:	ld hl,#0xFFFF
	ld (hn_lp),hl
	ld (hn_en),hl
	ld O_steady(ix),#0
hhdr:	; memaddr(0x200000+v*12)
	WLD
	ld a,#2
	ld e,#0x11
	call hwr
	ld a,O_v(ix)
	ld l,a
	ld h,#0
	add hl,hl
	add hl,hl
	ld e,l
	ld d,h
	add hl,hl
	add hl,de
	push hl
	ld a,#3
	ld e,#0x20
	call hwr
	pop hl
	push hl
	ld a,#4
	ld e,h
	call hwr
	pop hl
	ld a,#5
	ld e,l
	call hwr
3$:	WBUSY
	ld a,#6
	out (0x7E),a
	ld c,#0x7F
	ld a,O_s+S_addr+2(ix)
	and #0x3F
	ld b,O_s+S_out16(ix)
	inc b
	dec b
	jr z,4$
	or #0x80
4$:	call hod
	ld a,O_s+S_addr+1(ix)
	call hod
	ld a,O_s+S_addr(ix)
	call hod
	ld hl,(hn_lp)
	ld a,h
	call hod
	ld a,l
	call hod
	ld hl,(hn_en)
	ld a,h
	cpl
	call hod
	ld a,l
	cpl
	call hod
	xor a
	call hod
	ld a,#ARB
	call hod
	xor a
	call hod
	dec a
	call hod
	inc a
	call hod
	ld a,#2
	ld e,#0x10
	call hwr
	WLDAFTER
	ret
hod:	push af
	WBUSY
	pop af
	out (0x7F),a
	WAFTER
	ret
; void hw_prehdr(ix): pre-write header in previous tick's slack
hw_prehdr:
	ld a,O_mx(ix)
	inc a
	ret nz
	; retrigger ahead (pre-row slack, ~1 tick early): only needed when nchp >= 23 (no spare voice for rotation)
	ld a,(_nchp)
	cp #23
	jr c,80$
	ld a,O_active(ix)
	or a
	jr z,80$
	ld a,O_v(ix)
	add a,#0x68
	ld e,O_hw_pan(ix)
	set 6,e
	call hwr
80$:
	ld a,O_has(ix)
	or a
	ret z
	ld a,O_s+S_flags(ix)
	and #F_OK
	ret z
	ld a,O_offs(ix)
	or O_offs+1(ix)
	ret nz
	ld a,O_s+S_addr+3(ix)
	or a
	ret nz
	call hflush
	call hhdr_w
	ld hl,#_hn_pre
	ld e,O_v(ix)
	ld d,#0
	add hl,de
	ld (hl),#1
	ret
; key on the pending note once its header load is done
_hw_flush:
	push ix
	call hflush
	pop ix
	ret
hflush:	push ix
	ld ix,(_hn_pend)
	push ix
	pop hl
	ld a,h
	or l
	jr z,15$
12$:	WLDM 2
	; header loaded: now set the real level (direct), then key on
	ld a,O_hw_tl(ix)
	add a,a
	or #1
	ld e,a
	ld a,O_v(ix)
	add a,#0x50
	call hwr
	di
	ld a,O_hw_pan(ix)
	or #0x80
	ld e,a
	ld a,O_v(ix)
	add a,#0x68
	call hwr
13$:	in a,(0xE7)
	ld d,a
	in a,(0xE6)
	ld e,a
	in a,(0xE7)
	cp d
	jr nz,13$
	ld O_tlast(ix),e
	ld O_tlast+1(ix),d
	ei
	ld hl,#0
	ld (_hn_pend),hl
	TP 0x7D34
15$:	pop ix
	ret
hnno:	ld l,#0
	pop ix
	ret

; vrot(ix=&CH[ch]): rotate to an idle (hv_st==0) or oldest damping (hv_st==2) OPL4 voice.
; Returns A=1 (NZ) if rotated to an already-idle voice (caller skips damp+mute+62us wait),
; or A=0 (Z) otherwise. Preserves ix, iy.
vrot:
	ld a,O_active(ix)
	or a
	ret z
	ld a,O_v(ix)
	cp #23
	jr c,vr_go
	xor a
	ret
vr_go:
	; Pass 1: round-robin scan 0..22 for completely idle voice (hv_st==0)
	ld a,(vr_rr)
	cp #23
	jr c,1$
	xor a
1$:	ld c,a
	ld b,#23
vr_p1:
	ld hl,#_hv_st
	ld e,c
	ld d,#0
	add hl,de
	ld a,(hl)
	or a
	jr z,vr_idle
	inc c
	ld a,c
	cp #23
	jr c,2$
	ld c,#0
2$:	djnz vr_p1

	; Pass 2: no idle voice -> pick oldest damping voice (hv_st==2) in 0..22, v != v_old
vr_tm2:	in a,(0xE7)
	ld d,a
	in a,(0xE6)
	ld e,a
	in a,(0xE7)
	cp d
	jr nz,vr_tm2
	ld (vr_now),de
	ld a,#0xFF
	ld (vr_bv),a
	ld hl,#0
	ld (vr_ba),hl
	ld c,#0
vr_p2:
	ld a,c
	cp O_v(ix)
	jr z,vr_p2n
	ld hl,#_hv_st
	ld e,c
	ld d,#0
	add hl,de
	ld a,(hl)
	cp #2
	jr nz,vr_p2n
	ld hl,#_hv_t
	add hl,de
	add hl,de
	ld e,(hl)
	inc hl
	ld d,(hl)
	ld hl,(vr_now)
	or a
	sbc hl,de
	ld a,(vr_bv)
	inc a
	jr z,vr_p2b
	ld de,(vr_ba)
	or a
	sbc hl,de
	jr c,vr_p2n
	add hl,de
vr_p2b:
	ld (vr_ba),hl
	ld a,c
	ld (vr_bv),a
vr_p2n:
	inc c
	ld a,c
	cp #23
	jr c,vr_p2

	ld a,(vr_bv)
	cp #0xFF
	jr nz,vr_dmp
	xor a
	ret

vr_dmp:
	ld c,a
	push bc
	call vr_rel
	pop bc
	call vr_clm
	xor a
	ret

vr_idle:
	push bc
vr_tm1:	in a,(0xE7)
	ld d,a
	in a,(0xE6)
	ld e,a
	in a,(0xE7)
	cp d
	jr nz,vr_tm1
	ld (vr_now),de
	call vr_rel
	ld a,(_hv_nf)
	inc a
	ld (_hv_nf),a
	pop bc
	call vr_clm
	ld a,#1
	or a
	ret

vr_rel:
	ld a,O_v(ix)
	add a,#0x68
	ld e,O_hw_pan(ix)
	set 6,e
	call hwr
	ld e,O_v(ix)
	ld d,#0
	ld hl,#_hv_st
	add hl,de
	ld (hl),#2
	ld hl,#_hn_pre
	add hl,de
	ld (hl),#0
	ld hl,#_hv_t
	add hl,de
	add hl,de
	ld de,(vr_now)
	ld (hl),e
	inc hl
	ld (hl),d
	ret

vr_clm:
	ld e,c
	ld d,#0
	ld hl,#_hv_st
	add hl,de
	ld (hl),#1
	ld hl,#_hn_pre
	add hl,de
	ld (hl),#0
	ld O_v(ix),c
	ld a,c
	inc a
	cp #23
	jr c,1$
	xor a
1$:	ld (vr_rr),a
	ret

	.if DYNV
	.area _CODE
; DYNV: a channel without a voice (O_v=23) takes the voice of a silent channel at note-on
va_get:	ld a,O_v(ix)
	cp #23
	ret nz
	push iy
	ld iy,(_g_chb)
	ld a,(_nchp)
	ld b,a
va1:	ld a,O_v(iy)
	cp #23
	jr nc,va3
	ld a,O_active(iy)
	or a
	jr z,va2
	ld a,O_hw_tl(iy)
	cp #0x7F
	jr c,va3
va2:	ld e,O_v(iy)
	ld O_v(iy),#23
	ld O_active(iy),#0
	ld O_v(ix),e
	ld d,#0
	ld hl,#_hn_pre
	add hl,de
	ld (hl),#0
	pop iy
	ret
va3:	ld de,#O_SZ
	add iy,de
	djnz va1
	; v2.0 voice stealing: no free voice -> take the quietest owned voice (released notes count 64 levels quieter).
	; hw_note then keys it off + damps + mutes it and waits ~62 us before the new wave number is written.
	ld iy,(_g_chb)
	ld a,(_nchp)
	ld b,a
	ld c,#0
	ld hl,#0
vs1:	ld a,O_v(iy)
	cp #23
	jr nc,vs3
	ld a,O_trig(iy)
	or a
	jr nz,vs3
	ld a,O_hw_tl(iy)
	srl a
	ld e,a
	ld a,O_keyon(iy)
	or a
	ld a,e
	jr nz,vs2
	add a,#64
vs2:	inc a
	cp c
	jr c,vs3
	jr z,vs3
	ld c,a
	push iy
	pop hl
vs3:	ld de,#O_SZ
	add iy,de
	djnz vs1
	ld a,c
	or a
	jr z,vsx
	push hl
	pop iy
	ld hl,(_g_stl)
	inc hl
	ld (_g_stl),hl
	ld a,O_hw_tl(iy)
	and #0x70
	rrca
	rrca
	rrca
	ld e,a
	ld d,#0
	ld hl,#_g_sth
	add hl,de
	inc (hl)
	jr nz,vs4
	inc hl
	inc (hl)
vs4:	jp va2
vsx:	pop iy
	ret
	.globl _g_stl,_g_sth
_g_stl:	.dw 0
_g_sth:	.ds 16
	.endif

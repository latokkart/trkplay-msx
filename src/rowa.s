	.include "safe.inc"
	.module rowa
	.include "choffs.inc"
XB = 0x70		; IX bias: IX = chan+XB so all fields fit signed displacement
	.globl hw_prehdr,_do_row,_ppos,_pend,_nch,_ninst,_instseg,_instslt,_pos,_g_chb,_row_glob,_put_p2,_p2_map_ab,_p2_map_hl,_g_fmt
	.area _DATA
r_note:	.ds 1
r_ins:	.ds 1
r_vc:	.ds 1
r_ef:	.ds 1
r_pa:	.ds 1
r_c:	.ds 1
r_pseg:	.ds 1
r_pslt:	.ds 1
_g_chb:	.ds 2
	.area _PLAY
MAXCH = 32
; fetch next pattern byte -> A (ppos++, pend--)
pget:	ld hl,(_ppos)
	ld a,(hl)
	inc hl
	ld (_ppos),hl
	ld hl,(_pend)
	dec hl
	ld (_pend),hl
	ret
; HL = note_period(A=note) for channel ix
nper:	dec a
	ld l,a
	ld h,#0
	ld a,O_s+S_rel-XB(ix)
	ld e,a
	rla
	sbc a,a
	ld d,a
	add hl,de
	bit 7,h
	jr z,1$
	ld hl,#0
1$:	ld de,#119
	or a
	sbc hl,de
	jr c,2$
	ld hl,#118-119
2$:	add hl,de
	ld a,(_g_amiga)
	or a
	jp nz,anper
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	ex de,hl
	ld hl,#7680
	or a
	sbc hl,de
	ld a,O_s+S_fine-XB(ix)
	or a
	jp p,5$
	inc a
5$:	sra a
	ld e,a
	rla
	sbc a,a
	ld d,a
	or a
	sbc hl,de
	ret
; inst_trig(ix, A=inst) with r_note
itrig:	or a
	jp z,itno
	ld e,a
	ld a,(_ninst)
	ld d,a
	ld a,(_ninst+1)
	or a
	jr nz,1$
	ld a,d
	cp e
	jp c,itno
1$:	ld a,e
	dec a
	ld e,a
	rrca
	rrca
	rrca
	rrca
	and #7
	ld c,a
	ld b,#0
	push de
	ld hl,#_instseg
	add hl,bc
	ld a,(hl)
	ld hl,#_instslt
	add hl,bc
	ld b,(hl)
	call _p2_map_ab
	pop de
	ld a,e
	and #15
	add a,a
	add a,a
	add a,#0x80
	ld h,a
	ld l,#0
	push hl
	pop iy			; iy = inst
	ld a,I_nsmp(iy)
	or a
	jp z,itno
	ld b,a
	xor a
	ld a,(r_note)
	dec a
	cp #96
	jr nc,2$
	ld e,a
	ld d,#0
	add hl,de
	inc hl
	ld a,(hl)
	jr 3$
2$:	xor a
3$:	cp b
	jp nc,itno
	; s = I->s[sm]  (33 bytes)
	ld l,a
	ld h,#0
	ld e,l
	ld d,h
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,de		; *33
	ld de,#I_s
	add hl,de
	push iy
	pop de
	add hl,de
	push ix
	pop de
	push hl
	ld hl,#O_s-XB
	add hl,de
	ex de,hl
	pop hl
	ld bc,#S_SZ
	ldir
	ld O_has-XB(ix),#1
	ld a,I_vtype(iy)
	ld O_vtype-XB(ix),a
	ld a,I_vpts(iy)
	ld O_vpts-XB(ix),a
	ld a,I_vsus(iy)
	ld O_vsus-XB(ix),a
	ld a,I_vls(iy)
	ld O_vls-XB(ix),a
	ld a,I_vle(iy)
	ld O_vle-XB(ix),a
	ld a,I_fade(iy)
	ld O_fadeout-XB(ix),a
	ld a,I_fade+1(iy)
	ld O_fadeout+1-XB(ix),a
	push iy
	pop hl
	ld de,#I_venv
	add hl,de
	push hl
	push ix
	pop hl
	ld de,#O_venv-XB
	add hl,de
	ex de,hl
	pop hl
	ld bc,#48
	ldir
	push iy
	pop hl
	ld de,#I_ptype
	add hl,de
	push ix
	pop de
	push hl
	ld hl,#O_ptype-XB
	add hl,de
	ex de,hl
	pop hl
	ld bc,#5
	ldir			; ptype..ple
	push ix
	pop de
	push hl
	ld hl,#O_penv-XB
	add hl,de
	ex de,hl
	pop hl
	ld bc,#36
	ldir			; penv
	ld a,(hl)
	ld O_avt-XB(ix),a
	inc hl
	ld a,(hl)
	ld O_avsw-XB(ix),a
	inc hl
	ld a,(hl)
	ld O_avd-XB(ix),a
	inc hl
	ld a,(hl)
	ld O_avr-XB(ix),a
	ld a,O_ptype-XB(ix)
	and #1
	ld b,a
	ld a,O_avd-XB(ix)
	or a
	jr z,7$
	set 1,b
7$:	ld a,(_g_amiga)
	or a
	jr z,8$
	set 2,b
8$:
	ld O_xact-XB(ix),b
	ret
; auto-vibrato amplitude init on note trigger
avini:	ld a,O_avsw-XB(ix)
	or a
	jr nz,1$
	ld O_avamp-XB(ix),#0
	ld a,O_avd-XB(ix)
	ld O_avamp+1-XB(ix),a
	xor a
	ld O_avinc-XB(ix),a
	ld O_avinc+1-XB(ix),a
	ret
1$:	ld e,a
	ld d,#0
	xor a
	ld O_avamp-XB(ix),a
	ld O_avamp+1-XB(ix),a
	ld h,O_avd-XB(ix)
	ld l,a
	call udiv
	ld O_avinc-XB(ix),l
	ld O_avinc+1-XB(ix),h
	xor a
	ret
itno:	ld O_has-XB(ix),#0
	ret
koff:	ld O_keyon-XB(ix),#0
	bit 0,O_ptype-XB(ix)
	jr z,1$
	set 0,O_xact-XB(ix)
1$:	bit 0,O_vtype-XB(ix)
	ret nz
	ld O_vol-XB(ix),#0
	ret
; vol += A, max 64
vadd:	add a,O_vol-XB(ix)
	cp #65
	jr c,1$
	ld a,#64
1$:	ld O_vol-XB(ix),a
	ret
; vol -= A, min 0
vsub:	ld b,a
	ld a,O_vol-XB(ix)
	sub b
	jr nc,1$
	xor a
1$:	ld O_vol-XB(ix),a
	ret

; void do_row(void)
_do_row:
	push ix
	push iy
	ld hl,#0xC700
	ld a,(_pos)
	add a,l
	ld l,a
	adc a,h
	sub l
	ld h,a
	ld a,(hl)		; p=order[pos]  (order at 0xC700)
	ld l,a
	ld h,#0xC0
	ld e,(hl)		; patseg[p]
	ld h,#0xCB
	ld d,(hl)		; patslt[p]
	ld (r_pseg),de
	ex de,hl
	call _p2_map_hl
	ld ix,(_g_chb)
	ld de,#XB
	add ix,de
	xor a
	ld (r_c),a
rloop:	ld a,(r_c)
	ld hl,(_nch)
	ld e,a
	ld d,#0
	or a
	sbc hl,de
	jp z,rdone
	jp c,rdone
	xor a
	ld (r_note),a
	ld (r_ins),a
	ld (r_vc),a
	ld (r_ef),a
	ld (r_pa),a
	ld hl,(_pend)
	ld a,h
	or l
	jr z,rdec
	call pget
	bit 7,a
	jr nz,rpk
	ld (r_note),a
	call pget
	ld (r_ins),a
	call pget
	ld (r_vc),a
	call pget
	ld (r_ef),a
	call pget
	ld (r_pa),a
	jr rdec
rpk:	ld b,a
	bit 0,b
	jr z,2$
	push bc
	call pget
	pop bc
	ld (r_note),a
2$:	bit 1,b
	jr z,3$
	push bc
	call pget
	pop bc
	ld (r_ins),a
3$:	bit 2,b
	jr z,4$
	push bc
	call pget
	pop bc
	ld (r_vc),a
4$:	bit 3,b
	jr z,5$
	push bc
	call pget
	pop bc
	ld (r_ef),a
5$:	bit 4,b
	jr z,rdec
	call pget
	ld (r_pa),a
rdec:	ld a,(r_c)
	cp #MAXCH
	jp nc,rnext
	call rchan
	ld de,#O_SZ
	add ix,de
rnext:	ld hl,#r_c
	inc (hl)
	jp rloop
rdone:	pop iy
	pop ix
	ret

; per-channel row processing, ix=ch
rchan:	ld a,(r_ef)
	ld O_eff-XB(ix),a
	ld a,(r_pa)
	ld O_par-XB(ix),a
	ld a,(r_vc)
	ld O_volc-XB(ix),a
	xor a
	ld O_trig-XB(ix),a
	ld O_dtick-XB(ix),a
	ld O_arp-XB(ix),a
	ld O_cutt-XB(ix),#0xFF
	ld O_kt-XB(ix),#0xFF
	ld a,(r_ef)
	cp #0x1D
	jr z,399$
	ld O_toff-XB(ix),#0
399$:
	; note delay EDx
	ld a,(r_ef)
	cp #0x0E
	jr nz,rch1
	ld a,(r_pa)
	and #0xF0
	cp #0xD0
	jr nz,rch1
	ld a,(r_pa)
	and #15
	jr z,rch1
	ld O_dtick-XB(ix),a
	ld a,(r_note)
	ld O_dnote-XB(ix),a
	ld a,(r_ins)
	ld O_dinst-XB(ix),a
	ld a,(r_vc)
	ld O_dvol-XB(ix),a
	ret
rch1:	ld a,O_inst-XB(ix)
	ld (r_oldi),a
	ld a,(r_ins)
	or a
	jr z,2$
	ld O_inst-XB(ix),a
2$:	ld a,(r_note)
	dec a
	cp #96
	jp nc,rnn
	; porta?
	ld a,(r_ef)
	cp #3
	jr z,3$
	cp #5
	jr z,3$
	ld a,(r_vc)
	cp #0xF0
	jr c,4$
3$:	ld a,O_has-XB(ix)
	or a
	jr z,4$
	ld a,O_active-XB(ix)
	or a
	jr z,4$
	ld a,(r_note)
	call nper
	ld O_target-XB(ix),l
	ld O_target+1-XB(ix),h
	jr rnn
4$:	ld a,O_inst-XB(ix)
	call itrig
	ld hl,(r_pseg)
	call _p2_map_hl
	ld a,(r_ef)		; E5x set finetune
	cp #0x0E
	jr nz,51$
	ld a,(r_pa)
	and #0xF0
	cp #0x50
	jr nz,51$
	ld a,(r_pa)
	add a,a
	add a,a
	add a,a
	add a,a
	sub #128
	ld O_s+S_fine-XB(ix),a
51$:	ld a,(r_note)
	ld O_note-XB(ix),a
	call nper
	ld O_period-XB(ix),l
	ld O_period+1-XB(ix),h
	ld O_target-XB(ix),l
	ld O_target+1-XB(ix),h
	ld O_trig-XB(ix),#1
	xor a
	ld O_vpos-XB(ix),a
	ld O_tpos-XB(ix),a
	ld O_rcnt-XB(ix),a
	ld O_offs-XB(ix),a
	ld O_offs+1-XB(ix),a
	ld a,(r_ef)
	cp #9
	jr nz,rnn0
	ld a,(r_pa)
	or a
	jr z,5$
	ld O_m_off-XB(ix),a
5$:	ld a,O_m_off-XB(ix)
	ld O_offs+1-XB(ix),a
rnn0:	push de
	ld de,#-XB
	add ix,de
	pop de
	call hw_prehdr
	push de
	ld de,#XB
	add ix,de
	pop de
rnn:	; ins && has
	ld a,(r_ins)
	or a
	jp z,6$
	ld a,(_g_fmt)
	dec a
	jr nz,60$
	ld a,O_trig-XB(ix)
	or a
	jr nz,60$
	ld a,(r_ins)
	call itrig
	ld hl,(r_pseg)
	call _p2_map_hl
	ld a,O_has-XB(ix)
	or a
	jp z,6$
	ld a,(r_note)
	or a
	jr nz,60$
	ld a,(r_oldi)
	ld hl,#r_ins
	cp (hl)
	jr z,60$
	ld a,O_active-XB(ix)
	or a
	jr z,60$
	bit 6,O_s+S_flags-XB(ix)
	jr z,60$
	ld a,O_s+S_addr+3-XB(ix)
	or a
	jr z,60$
	ld O_trig-XB(ix),#1
	xor a
	ld O_offs-XB(ix),a
	ld O_offs+1-XB(ix),a
60$:	ld a,O_has-XB(ix)
	or a
	jr z,6$
	ld a,O_s+S_vol-XB(ix)
	cp #65
	jr c,7$
	ld a,#64
7$:	ld O_vol-XB(ix),a
	ld a,(_g_fmt)
	or a
	jr nz,71$
	ld a,O_s+S_pan-XB(ix)
	ld O_pan-XB(ix),a
71$:
	ld O_keyon-XB(ix),#1
	xor a
	ld O_fade-XB(ix),a
	ld O_fade+1-XB(ix),#0x80
	ld O_etick-XB(ix),a
	ld O_etick+1-XB(ix),a
	ld O_eseg-XB(ix),#255
	ld O_ptick-XB(ix),a
	ld O_ptick+1-XB(ix),a
	ld O_avpos-XB(ix),a
	ld O_tcnt-XB(ix),a
	ld O_pseg-XB(ix),#255
	call avini
6$:	ld a,(r_note)
	cp #97
	call z,koff
	; volume column
	ld a,(r_vc)
	cp #0x10
	jr c,rfx
	cp #0x51
	jr nc,8$
	sub #0x10
	ld O_vol-XB(ix),a
	jr rfx
8$:	ld b,a
	and #15
	ld c,a			; c = x
	ld a,b
	and #0xF0
	cp #0x80
	jr nz,9$
	ld a,c
	call vsub
	jr rfx
9$:	cp #0x90
	jr nz,10$
	ld a,c
	call vadd
	jr rfx
10$:	cp #0xA0
	jr nz,11$
	ld O_m_vs-XB(ix),c
	jr rfx
11$:	cp #0xB0
	jr nz,12$
	ld a,c
	or a
	jr z,rfx
	ld O_m_vd-XB(ix),a
	jr rfx
12$:	cp #0xC0
	jr nz,13$
	ld a,c
	add a,a
	add a,a
	add a,a
	add a,a
	add a,c			; *17
	ld O_pan-XB(ix),a
	jr rfx
13$:	cp #0xF0
	jr nz,rfx
	ld a,c
	or a
	jr z,rfx
	add a,a
	add a,a
	add a,a
	add a,a
	ld O_m_tp-XB(ix),a
rfx:	ld a,(r_pa)
	ld c,a
	ld a,(r_ef)
	or a
	ret z
	cp #1
	jr nz,1$
	ld a,(_g_fmt)
	cp #2
	jr z,10$
	dec a
	jr z,109$
	inc c
	dec c
	ret z
109$:	ld O_m_pu-XB(ix),c
	ret
10$:	ld a,c
	or a
	jr z,101$
	ld O_m_pu-XB(ix),a
	ld O_m_pd-XB(ix),a
101$:	ld a,O_m_pu-XB(ix)
	ld e,a
	and #0xF0
	cp #0xF0
	jr z,102$
	cp #0xE0
	ret nz
	ld a,e
	and #15
	ld e,a
	jr 103$
102$:	ld a,e
	and #15
	add a,a
	add a,a
	ld e,a
103$:	ld d,#0
	ld l,O_period-XB(ix)
	ld h,O_period+1-XB(ix)
	or a
	sbc hl,de
	jr z,104$
	jp p,105$
104$:	ld hl,#1
105$:	ld O_period-XB(ix),l
	ld O_period+1-XB(ix),h
	ret
1$:	cp #2
	jr nz,2$
	ld a,(_g_fmt)
	cp #2
	jr z,11$
	dec a
	jr z,119$
	inc c
	dec c
	ret z
119$:	ld O_m_pd-XB(ix),c
	ret
11$:	ld a,c
	or a
	jr z,111$
	ld O_m_pu-XB(ix),a
	ld O_m_pd-XB(ix),a
111$:	ld a,O_m_pd-XB(ix)
	ld e,a
	and #0xF0
	cp #0xF0
	jr z,112$
	cp #0xE0
	ret nz
	ld a,e
	and #15
	ld e,a
	jr 113$
112$:	ld a,e
	and #15
	add a,a
	add a,a
	ld e,a
113$:	ld d,#0
	ld l,O_period-XB(ix)
	ld h,O_period+1-XB(ix)
	add hl,de
	ld O_period-XB(ix),l
	ld O_period+1-XB(ix),h
	ret
2$:	cp #3
	jr nz,3$
	inc c
	dec c
	ret z
	ld O_m_tp-XB(ix),c
	ret
3$:	cp #4
	jr nz,4$
	ld a,c
	and #15
	jr z,31$
	ld O_m_vd-XB(ix),a
31$:	ld a,c
	and #0xF0
	ret z
	rrca
	rrca
	rrca
	rrca
	ld O_m_vs-XB(ix),a
	ret
4$:	cp #5
	jr z,41$
	cp #6
	jr z,41$
	cp #0x0A
	jr z,41$
	cp #9
	jr nz,5$
	ld a,(_g_fmt)
	dec a
	ret nz
	ld a,c
	or a
	ret z
	ld O_m_off-XB(ix),a
	ret
41$:	ld a,(_g_fmt)
	dec a
	jr nz,414$
	ld O_m_vol-XB(ix),c
	ret
414$:	ld a,c
	or a
	jr z,410$
	ld O_m_vol-XB(ix),a
410$:	ld a,(_g_fmt)
	cp #2
	ret nz
	ld a,O_m_vol-XB(ix)
	ld c,a
	and #15
	cp #15
	jr nz,411$
	ld a,c
	and #0xF0
	ret z
	rrca
	rrca
	rrca
	rrca
	jp vadd
411$:	ld a,c
	and #0xF0
	cp #0xF0
	ret nz
	ld a,c
	and #15
	ret z
	jp vsub
5$:	cp #8
	jr nz,51$
	ld O_pan-XB(ix),c
	ret
51$:	cp #7
	jr nz,52$
	ld a,c
	and #15
	jr z,511$
	ld O_m_trd-XB(ix),a
511$:	ld a,c
	and #0xF0
	ret z
	rrca
	rrca
	rrca
	rrca
	ld O_m_trs-XB(ix),a
	ret
52$:	cp #0x15		; Lxx envelope position
	jr nz,53$
	ld O_etick-XB(ix),c
	ld O_etick+1-XB(ix),#0
	ld O_elast-XB(ix),#0xFF
	ld O_elast+1-XB(ix),#0xFF
	ld O_ptick-XB(ix),c
	ld O_ptick+1-XB(ix),#0
	ld O_pseg-XB(ix),#255
	ret
53$:	cp #0x19		; Pxy
	jr z,531$
	cp #0x1D		; Txy
	jr nz,54$
	inc c
	dec c
	ret z
	ld O_m_tor-XB(ix),c
	ret
531$:	inc c
	dec c
	ret z
	ld O_m_pan-XB(ix),c
	ret
54$:	cp #0x1B		; Rxy
	jr nz,55$
	ld a,c
	and #15
	jr z,541$
	ld b,a
	ld a,O_m_rtg-XB(ix)
	and #0xF0
	or b
	ld O_m_rtg-XB(ix),a
541$:	ld a,c
	and #0xF0
	ret z
	ld b,a
	ld a,O_m_rtg-XB(ix)
	and #15
	or b
	ld O_m_rtg-XB(ix),a
	ret
55$:	cp #0x21		; X1x/X2x extra fine porta
	jr nz,6$
	ld a,c
	and #15
	ld e,a
	ld a,c
	and #0xF0
	cp #0x10
	jr nz,551$
	ld a,e
	or a
	jr z,552$
	ld O_m_x1-XB(ix),a
552$:	ld e,O_m_x1-XB(ix)
	ld d,#0
	ld l,O_period-XB(ix)
	ld h,O_period+1-XB(ix)
	or a
	sbc hl,de
	jr 554$
551$:	cp #0x20
	ret nz
	ld a,e
	or a
	jr z,553$
	ld O_m_x2-XB(ix),a
553$:	ld e,O_m_x2-XB(ix)
	ld d,#0
	ld l,O_period-XB(ix)
	ld h,O_period+1-XB(ix)
	add hl,de
554$:	ld O_period-XB(ix),l
	ld O_period+1-XB(ix),h
	ret
6$:	cp #0x0C
	jr nz,7$
	ld a,c
	cp #65
	jr c,61$
	ld a,#64
61$:	ld O_vol-XB(ix),a
	ret
7$:	cp #0x11
	jr nz,8$
	inc c
	dec c
	ret z
	ld O_m_gvs-XB(ix),c
	ret
8$:	cp #0x14
	jr nz,81$
	inc c
	dec c
	jp z,koff
	ld O_kt-XB(ix),c
	ret
81$:
	cp #0x0E
	jr z,rfe
	cp #0x0B
	jr z,rgl
	cp #0x0D
	jr z,rgl
	cp #0x0F
	jr z,rgl
	cp #0x10
	jr z,rgl
	cp #0x22
	jr z,rgl
	cp #0x23
	jr z,rgl
	ret
rgl:	ld b,a			; bc = ef<<8|pa
	push ix
	push bc
	call _row_glob
	pop bc
	pop ix
	ld hl,(r_pseg)
	jp _p2_map_hl
rfe:	ld a,c
	and #15
	ld e,a			; x
	ld a,c
	and #0xF0
	cp #0x10
	jr nz,1$
	ld a,e
	or a
	jr z,11$
	ld O_m_fpu-XB(ix),a
11$:	ld a,O_m_fpu-XB(ix)
	add a,a
	add a,a
	ld e,a
	ld d,#0
	ld l,O_period-XB(ix)
	ld h,O_period+1-XB(ix)
	or a
	sbc hl,de
	jr 22$
1$:	cp #0x20
	jr nz,2$
	ld a,e
	or a
	jr z,21$
	ld O_m_fpd-XB(ix),a
21$:	ld a,O_m_fpd-XB(ix)
	add a,a
	add a,a
	ld e,a
	ld d,#0
	ld l,O_period-XB(ix)
	ld h,O_period+1-XB(ix)
	add hl,de
22$:	ld O_period-XB(ix),l
	ld O_period+1-XB(ix),h
	ret
2$:	cp #0xA0
	jr nz,3$
	ld a,e
	or a
	jr z,31$
	ld O_m_fvu-XB(ix),a
31$:	ld a,O_m_fvu-XB(ix)
	jp vadd
3$:	cp #0xB0
	jr nz,4$
	ld a,e
	or a
	jr z,41$
	ld O_m_fvd-XB(ix),a
41$:	ld a,O_m_fvd-XB(ix)
	jp vsub
4$:	cp #0xC0
	jr nz,5$
	ld O_cutt-XB(ix),e
	ld a,e
	or a
	ret nz
	ld O_vol-XB(ix),a
	ret
5$:	cp #0x30
	jr nz,52$
	ld O_gls-XB(ix),e
	ret
52$:	cp #0x40
	jr nz,53$
	ld a,O_wav-XB(ix)
	and #0xF0
	or e
	ld O_wav-XB(ix),a
	ret
53$:	cp #0x70
	jr nz,54$
	ld a,e
	add a,a
	add a,a
	add a,a
	add a,a
	ld e,a
	ld a,O_wav-XB(ix)
	and #15
	or e
	ld O_wav-XB(ix),a
	ret
54$:	cp #0x60
	jr z,51$
	cp #0xE0
	ret nz
51$:	ld a,#0x0E
	jp rgl

; ======================= v7: per-tick channel processing (asm port of chan_tick) =======================
	.globl _chan_tick,ct_asm,_ct_t,_ct_pn,_tick,_gvol,_g_amiga,_LT,_PANT,_SINT,_env_tick
	.area _DATA
_ct_t:	.ds 1
_ct_pn:	.ds 1
ct_c:	.ds 1
ct_vib:	.ds 2
ct_tk:	.ds 1
pe_y0:	.ds 1
pe_y1:	.ds 1
pe_dx:	.ds 2
pe_t:	.ds 2
_g_amiga:	.ds 1
	.area _PLAY
	.include "ctab.inc"
MULUW_HLBC = 0
	.macro MULUW
	.db 0xED,0xC3
	.endm
	.macro MULUB_C
	.db 0xED,0xC9
	.endm

; HL = HL / DE unsigned (DE < 32768), uses A,B,C
udiv:	ld c,l
	ld a,h
	ld hl,#0
	ld b,#16
1$:	sla c
	rla
	adc hl,hl
	sbc hl,de
	jr nc,2$
	add hl,de
	jr 3$
2$:	inc c
3$:	djnz 1$
	ld h,a
	ld l,c
	ret
; HL = HL(signed) / DE(unsigned)
sdiv:	bit 7,h
	jr z,udiv
	xor a
	sub l
	ld l,a
	sbc a,a
	sub h
	ld h,a
	call udiv
neghl:	xor a
	sub l
	ld l,a
	sbc a,a
	sub h
	ld h,a
	ret
; HL = HL >> 5 / >>6 arithmetic
sra6:	sra h
	rr l
sra5:	sra h
	rr l
	sra h
	rr l
	sra h
	rr l
	sra h
	rr l
	sra h
	rr l
	ret

; amiga period: HL = idx (0..118) -> HL = period (FT2 amiga, x4 units)
anper:	ld b,#7
1$:	add hl,hl
	djnz 1$			; idx*128
	ld a,O_s+S_fine-XB(ix)
	ld e,a
	rla
	sbc a,a
	ld d,a
	add hl,de
	bit 7,h
	jr z,2$
	ld hl,#0
2$:	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l			; v>>4 (1/8 semitone)
	ld b,#0
	ld de,#96
3$:	or a
	sbc hl,de
	jr c,4$
	inc b
	jr 3$
4$:	add hl,de
	add hl,hl
	ld de,#AMT
	add hl,de
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	inc b
	jr 6$
5$:	srl h
	rr l
6$:	djnz 5$
	ld a,h
	or l
	ret nz
	inc l
	ret

; HL = amiga period (>=1) -> equivalent linear period 768*log2(P)-3642
lin:	ld a,h
	or l
	jr nz,0$
	inc l
0$:	ld b,#15
1$:	bit 7,h
	jr nz,2$
	add hl,hl
	dec b
	jr 1$
2$:	ld a,l
	and #127
	ld c,a			; frac
	add hl,hl
	ld l,h
	ld h,#0
	add hl,hl
	ld de,#LG2
	add hl,de
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld a,(hl)
	sub e			; diff (0..5)
	MULUB_C			; HL = A*C
	add hl,hl
	ld l,h
	ld h,#0
	add hl,de		; + LG2[i]
	ld a,b
	ld e,a
	add a,a
	add a,e			; exp*3
	add a,h
	ld h,a			; + 768*exp
	ld de,#3642
	or a
	sbc hl,de
	ret

; wave(A=type, E=pos) -> HL signed -255..255
wave:	and #3
	jr z,3$
	cp #3
	jr z,3$
	cp #2
	jr z,2$
	ld a,e			; 1: ramp
	and #63
	ld l,a
	ld h,#0
	add hl,hl
	add hl,hl
	add hl,hl
	ld de,#255
	or a
	sbc hl,de		; 8p-255 (matches xmp)
	ret
2$:	ld hl,#255
	bit 5,e
	ret z
	ld hl,#-255
	ret
3$:	ld a,e
	and #63
	ld l,a
	ld h,#0
	add hl,hl
	ld de,#_SINT
	add hl,de
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	ret
; HL(signed small) * A(unsigned) -> HL
smul:	ld c,a
	ld b,#0
	MULUW
	ret

; tone portamento
tporta:	ld a,O_m_tp-XB(ix)
	ld l,a
	ld h,#0
	add hl,hl
	add hl,hl
	ex de,hl
	ld c,O_target-XB(ix)
	ld b,O_target+1-XB(ix)
	ld l,O_period-XB(ix)
	ld h,O_period+1-XB(ix)
	or a
	sbc hl,bc
	ret z
	jp m,1$
	or a
	sbc hl,de
	jr c,3$
	jr z,3$
	add hl,bc
	jr 4$
1$:	add hl,de
	bit 7,h
	jr z,3$
	add hl,bc
	jr 4$
3$:	ld l,c
	ld h,b
4$:	ld O_period-XB(ix),l
	ld O_period+1-XB(ix),h
	ret
; pan += A (signed via carry handling): pup A, pdn A
pup:	add a,O_pan-XB(ix)
	jr nc,1$
	ld a,#255
1$:	ld O_pan-XB(ix),a
	ret
pdn:	ld b,a
	ld a,O_pan-XB(ix)
	sub b
	jr nc,1$
	xor a
1$:	ld O_pan-XB(ix),a
	ret
; retrigger sample
retrg:	ld O_trig-XB(ix),#1
	xor a
	ld O_offs-XB(ix),a
	ld O_offs+1-XB(ix),a
	ret
; HL = x of pan env point A; IY unused. DE = ptr to point
pptr:	ld e,a
	add a,a
	add a,e			; *3
	push ix
	pop hl
	ld de,#O_penv-XB
	add hl,de
	ld e,a
	ld d,#0
	add hl,de
	ret
; seek pan envelope segment for ptick
pseek:	ld c,#0
1$:	ld a,c
	inc a
	cp O_ppts-XB(ix)
	jr nc,2$
	call pptr
	ld e,(hl)
	inc hl
	ld d,(hl)
	ld l,O_ptick-XB(ix)
	ld h,O_ptick+1-XB(ix)
	or a
	sbc hl,de
	jr c,3$
	inc c
	jr 1$
2$:	ld O_pseg-XB(ix),c
	ld a,c
	call pptr
	inc hl
	inc hl
	ld a,(hl)
	ld O_pacc+1-XB(ix),a
	xor a
	ld O_pacc-XB(ix),a
	ld O_pslope-XB(ix),a
	ld O_pslope+1-XB(ix),a
	ret
3$:	ld O_pseg-XB(ix),c
	ld a,c
	call pptr
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld a,(hl)
	inc hl
	ld (pe_y0),a
	ld c,(hl)
	inc hl
	ld b,(hl)
	inc hl
	ld a,(hl)
	ld (pe_y1),a
	ld l,c
	ld h,b
	or a
	sbc hl,de
	ld (pe_dx),hl
	ld l,O_ptick-XB(ix)
	ld h,O_ptick+1-XB(ix)
	or a
	sbc hl,de
	ld (pe_t),hl
	ld a,(pe_y0)
	ld b,a
	ld a,(pe_y1)
	sub b
	ld h,a
	ld l,#0
	ld de,(pe_dx)
	call sdiv
	ld O_pslope-XB(ix),l
	ld O_pslope+1-XB(ix),h
	ld bc,(pe_t)
	MULUW
	ld a,(pe_y0)
	add a,h
	ld O_pacc+1-XB(ix),a
	ld O_pacc-XB(ix),l
	ret
; per tick pan envelope -> O_pval
ptick_:	ld a,O_pseg-XB(ix)
	inc a
	call z,pseek
	ld l,O_pacc-XB(ix)
	ld h,O_pacc+1-XB(ix)
	ld de,#128
	add hl,de
	ld a,h
	cp #65
	jr c,1$
	ld a,#64
	bit 7,h
	jr z,1$
	xor a
1$:	ld O_pval-XB(ix),a
	; sustain hold
	bit 1,O_ptype-XB(ix)
	jr z,2$
	ld a,O_keyon-XB(ix)
	or a
	jr z,2$
	ld a,O_psus-XB(ix)
	call pptr
	ld e,(hl)
	inc hl
	ld d,(hl)
	ld l,O_ptick-XB(ix)
	ld h,O_ptick+1-XB(ix)
	or a
	sbc hl,de
	jr nz,2$
	res 0,O_xact-XB(ix)
	ret
2$:	ld l,O_ptick-XB(ix)
	ld h,O_ptick+1-XB(ix)
	inc hl
	ld O_ptick-XB(ix),l
	ld O_ptick+1-XB(ix),h
	bit 2,O_ptype-XB(ix)
	jr z,3$
	ld a,O_ple-XB(ix)
	call pptr
	ld e,(hl)
	inc hl
	ld d,(hl)
	ld l,O_ptick-XB(ix)
	ld h,O_ptick+1-XB(ix)
	or a
	sbc hl,de
	jr nz,3$
	ld a,O_pls-XB(ix)
	call pptr
	ld a,(hl)
	ld O_ptick-XB(ix),a
	inc hl
	ld a,(hl)
	ld O_ptick+1-XB(ix),a
	ld O_pseg-XB(ix),#255
	ret
3$:	ld a,O_pseg-XB(ix)
	inc a
	cp O_ppts-XB(ix)
	jr nc,5$
	call pptr
	ld e,(hl)
	inc hl
	ld d,(hl)
	ld l,O_ptick-XB(ix)
	ld h,O_ptick+1-XB(ix)
	or a
	sbc hl,de
	jr c,4$
	ld O_pseg-XB(ix),#255
	ret
4$:	ld l,O_pacc-XB(ix)
	ld h,O_pacc+1-XB(ix)
	ld e,O_pslope-XB(ix)
	ld d,O_pslope+1-XB(ix)
	add hl,de
	ld O_pacc-XB(ix),l
	ld O_pacc+1-XB(ix),h
	ret
5$:	res 0,O_xact-XB(ix)
	ret

; void chan_tick(uint8_t c)  (sdcccall(1): A=c)
_chan_tick:
	push ix
	push iy
	ld (ct_c),a
	ld l,a
	ld h,#0
	ld bc,#O_SZ
	MULUW
	ld de,(_g_chb)
	add hl,de
	ld de,#XB
	add hl,de
	push hl
	pop ix
	ld a,O_active-XB(ix)
	or O_trig-XB(ix)
	or O_dtick-XB(ix)
	jp z,ctx
	ld a,(_tick)
	ld (ct_tk),a
	or a
	jp z,ct0
	; ---- tick > 0 ----
	ld b,a
	ld a,O_dtick-XB(ix)
	cp b
	jr nz,1$
	call ct_dnote
	ld a,(ct_tk)
	ld b,a
1$:	ld a,O_cutt-XB(ix)
	cp b
	jr nz,2$
	ld O_vol-XB(ix),#0
2$:	ld a,O_kt-XB(ix)
	cp b
	call z,koff
	; volume column
	ld a,O_volc-XB(ix)
	ld c,a
	and #15
	ld e,a
	ld a,c
	and #0xF0
	cp #0x60
	jr nz,3$
	ld a,e
	call vsub
	jr cfx
3$:	cp #0x70
	jr nz,4$
	ld a,e
	call vadd
	jr cfx
4$:	cp #0xD0
	jr nz,5$
	ld a,e
	call pdn
	jr cfx
5$:	cp #0xE0
	jr nz,6$
	ld a,e
	call pup
	jr cfx
6$:	cp #0xF0
	call z,tporta
cfx:	ld a,O_eff-XB(ix)
	cp #1
	jr nz,1$
	ld a,O_m_pu-XB(ix)
	ld c,a
	ld a,(_g_fmt)
	cp #2
	jr nz,100$
	ld a,c
	and #0xF0
	cp #0xE0
	jp nc,ct0
100$:	ld a,c
	ld l,a
	ld h,#0
	add hl,hl
	add hl,hl
	ex de,hl
	ld l,O_period-XB(ix)
	ld h,O_period+1-XB(ix)
	or a
	sbc hl,de
	jr z,11$
	jp p,12$
11$:	ld hl,#1
12$:	jp cper
1$:	cp #2
	jr nz,2$
	ld a,O_m_pd-XB(ix)
	ld c,a
	ld a,(_g_fmt)
	cp #2
	jr nz,200$
	ld a,c
	and #0xF0
	cp #0xE0
	jp nc,ct0
200$:	ld a,c
	ld l,a
	ld h,#0
	add hl,hl
	add hl,hl
	ld e,O_period-XB(ix)
	ld d,O_period+1-XB(ix)
	add hl,de
	ld de,#7680
	ld a,(_g_amiga)
	or a
	jr z,21$
	ld de,#32000
21$:	or a
	sbc hl,de
	jr c,22$
	ld hl,#0
22$:	add hl,de
	jp cper
2$:	cp #3
	jr nz,3$
	call tporta
	jp ct0
3$:	cp #5
	jr nz,4$
	call tporta
	jr 41$
4$:	cp #6
	jr z,41$
	cp #0x0A
	jr nz,5$
41$:	ld a,O_m_vol-XB(ix)
	ld c,a
	ld a,(_g_fmt)
	cp #2
	jr nz,419$
	ld a,c
	and #15
	cp #15
	jr nz,418$
	ld a,c
	and #0xF0
	jp nz,ct0
418$:	ld a,c
	and #0xF0
	cp #0xF0
	jr nz,419$
	ld a,c
	and #15
	jp nz,ct0
419$:	ld a,c
	and #0xF0
	jr z,42$
	rrca
	rrca
	rrca
	rrca
	call vadd
	jp ct0
42$:	ld a,c
	call vsub
	jp ct0
5$:	cp #0x11
	jr nz,6$
	ld a,O_m_gvs-XB(ix)
	ld c,a
	and #0xF0
	jr z,51$
	rrca
	rrca
	rrca
	rrca
	ld b,a
	ld a,(_gvol)
	add a,b
	cp #65
	jr c,52$
	ld a,#64
	jr 52$
51$:	ld a,c
	and #15
	ld b,a
	ld a,(_gvol)
	sub b
	jr nc,52$
	xor a
52$:	ld (_gvol),a
	jp ct0
6$:	cp #0x19		; Pxy pan slide
	jr nz,7$
	ld a,O_m_pan-XB(ix)
	ld c,a
	and #0xF0
	jr z,61$
	rrca
	rrca
	rrca
	rrca
	call pup
	jp ct0
61$:	ld a,c
	and #15
	call pdn
	jp ct0
7$:	cp #0x1D		; Txy tremor
	jr nz,8$
	ld a,O_tcnt-XB(ix)
	ld b,a
	and #0x80
	ld c,a			; sign
	ld a,b
	and #0x7F
	dec a
	jp p,72$
	ld a,c
	or a
	jr z,71$
	ld c,#0
	ld a,O_m_tor-XB(ix)
	and #15
	jr 72$
71$:	ld c,#0x80
	ld a,O_m_tor-XB(ix)
	rrca
	rrca
	rrca
	rrca
	and #15
72$:	or c
	ld O_tcnt-XB(ix),a
	ld a,c
	xor #0x80
	ld O_toff-XB(ix),a
	jp ct0
8$:	cp #0x1B		; Rxy multi retrig
	jr nz,9$
	ld a,O_m_rtg-XB(ix)
	and #15
	ld b,a
	ld a,O_rcnt-XB(ix)
	inc a
	cp b
	jr nc,81$
	ld O_rcnt-XB(ix),a
	jp ct0
81$:	ld O_rcnt-XB(ix),#0
	call retrg
	ld a,O_m_rtg-XB(ix)
	rrca
	rrca
	rrca
	rrca
	and #15
	ld e,a
	ld d,#0
	ld hl,#rvt
	add hl,de
	ld c,O_vol-XB(ix)
	ld a,e
	cp #6
	jr z,82$
	cp #7
	jr z,82$
	cp #14
	jr z,82$
	cp #15
	jr z,82$
	ld a,(hl)
	add a,c			; signed add
	bit 7,a
	jr z,83$
	xor a
83$:	cp #65
	jr c,84$
	ld a,#64
84$:	ld O_vol-XB(ix),a
	jp ct0
82$:	ld a,e
	cp #6
	jr nz,85$
	ld a,c			; *2/3
	add a,a
	ld l,a
	ld h,#0
	ld de,#3
	call udiv
	ld a,l
	jr 84$
85$:	cp #7
	jr nz,86$
	srl c
	ld a,c
	jr 84$
86$:	cp #14
	jr nz,87$
	ld a,c			; *3/2
	srl a
	add a,c
	jr 83$
87$:	ld a,c
	add a,a
	jr 83$
9$:	cp #0x0E		; E9x retrig
	jr nz,ct0
	ld a,O_par-XB(ix)
	ld c,a
	and #0xF0
	cp #0x90
	jr nz,ct0
	ld a,c
	and #15
	jr z,ct0
	ld c,a
	ld a,(ct_tk)
91$:	sub c
	jr z,92$
	jr nc,91$
	jr ct0
92$:	call retrg
	jr ct0
cper:	ld O_period-XB(ix),l
	ld O_period+1-XB(ix),h
	; ---- every tick ----
ct0:	ld hl,#0
	ld (ct_vib),hl
	ld O_trv-XB(ix),l
	ld a,O_eff-XB(ix)
	cp #4
	jr z,1$
	cp #6
	jr z,1$
	ld a,O_volc-XB(ix)
	and #0xF0
	cp #0xB0
	jr nz,2$
1$:	ld e,O_vpos-XB(ix)
	ld a,O_wav-XB(ix)
	call wave
	ld a,O_m_vd-XB(ix)
	call smul
	call sra5
	ld (ct_vib),hl
	ld a,(ct_tk)
	or a
	jr z,2$
	ld a,O_vpos-XB(ix)
	add a,O_m_vs-XB(ix)
	ld O_vpos-XB(ix),a
2$:	ld a,O_eff-XB(ix)
	cp #7
	jr nz,3$
	ld e,O_tpos-XB(ix)
	ld a,O_wav-XB(ix)
	rrca
	rrca
	rrca
	rrca
	call wave
	ld a,O_m_trd-XB(ix)
	call smul
	call sra6
	ld O_trv-XB(ix),l
	ld a,(ct_tk)
	or a
	jr z,3$
	ld a,O_tpos-XB(ix)
	add a,O_m_trs-XB(ix)
	ld O_tpos-XB(ix),a
3$:	; arpeggio
	ld a,O_eff-XB(ix)
	or a
	jr nz,4$
	ld a,O_par-XB(ix)
	or a
	jr z,4$
	ld c,a
	ld a,(ct_tk)
31$:	cp #3
	jr c,32$
	sub #3
	jr 31$
32$:	ld b,#0
	or a
	jr z,33$
	ld b,c
	dec a
	jr nz,34$
	srl b
	srl b
	srl b
	srl b
	jr 33$
34$:	ld a,c
	and #15
	ld b,a
33$:	ld O_arp-XB(ix),b
4$:	; base period (+glissando)
	ld l,O_period-XB(ix)
	ld h,O_period+1-XB(ix)
	ld a,O_gls-XB(ix)
	or a
	jr z,5$
	ld a,O_eff-XB(ix)
	cp #3
	jr z,41$
	cp #5
	jr z,41$
	ld a,O_volc-XB(ix)
	cp #0xF0
	jr c,5$
41$:	ld de,#32
	add hl,de
	ld a,l
	and #0xC0
	ld l,a
5$:	ld de,(ct_vib)
	add hl,de
	; auto-vibrato
	ld a,O_avd-XB(ix)
	or a
	jp z,6$
	ld a,O_has-XB(ix)
	or a
	jp z,6$
	push hl
	ld l,O_avinc-XB(ix)
	ld h,O_avinc+1-XB(ix)
	ld a,h
	or l
	jr z,51$
	ld a,O_keyon-XB(ix)
	or a
	jr z,51$
	ld e,O_avamp-XB(ix)
	ld d,O_avamp+1-XB(ix)
	add hl,de
	ld a,O_avd-XB(ix)
	cp h
	jr nc,52$
	ld h,a
	ld l,#0
	xor a
	ld O_avinc-XB(ix),a
	ld O_avinc+1-XB(ix),a
52$:	ld O_avamp-XB(ix),l
	ld O_avamp+1-XB(ix),h
51$:	ld a,O_avpos-XB(ix)
	add a,O_avr-XB(ix)
	ld O_avpos-XB(ix),a
	ld e,a
	ld a,O_avt-XB(ix)
	and #3
	jr nz,53$
	; sine: SINT[pos>>2]>>2
	ld a,e
	rrca
	rrca
	and #63
	ld e,a
	xor a
	call wave
	sra h
	rr l
	sra h
	rr l
	jr 56$
53$:	cp #1
	jr nz,54$
	ld hl,#64
	bit 7,e
	jr nz,56$
	ld hl,#-64
	jr 56$
54$:	srl e			; pos>>1
	cp #2
	jr z,55$
	xor a
	sub e
	ld e,a
55$:	ld a,e
	add a,#64
	and #127
	sub #64
	ld l,a
	sbc a,a
	ld h,a
56$:	; hl = w (-64..64) ; * (avamp>>6) >> 8
	ld c,O_avamp-XB(ix)
	ld b,O_avamp+1-XB(ix)
	srl b
	rr c
	srl b
	rr c
	srl b
	rr c
	srl b
	rr c
	srl b
	rr c
	srl b
	rr c
	MULUW
	ld l,h
	ld a,h
	rla
	sbc a,a
	ld h,a
	pop de
	add hl,de
6$:	ld a,(_g_amiga)
	or a
	jr z,7$
	bit 7,h
	jr z,61$
	ld hl,#1
61$:	call lin
7$:	ld a,O_arp-XB(ix)
	or a
	jr z,8$
	ld e,a
	ld d,#0
	ex de,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	ex de,hl
	or a
	sbc hl,de
8$:	ld O_outp-XB(ix),l
	ld O_outp+1-XB(ix),h
	; volume envelope
	ld a,O_has-XB(ix)
	or a
	jr z,9$
	ld de,#-XB
	add ix,de
	push ix
	call _env_tick
	pop ix
	ld de,#XB
	add ix,de
9$:	; panning (+ pan envelope)
	ld a,O_pan-XB(ix)
	ld O_fpan-XB(ix),a
	ld a,O_has-XB(ix)
	or a
	jr z,10$
	bit 0,O_ptype-XB(ix)
	jr z,10$
	call ptick_
	ld a,O_pan-XB(ix)
	ld c,a			; m = 128-|pan-128|
	sub #128
	jr nc,91$
	neg
91$:	ld b,a
	ld a,#128
	sub b
	ld c,a
	ld a,O_pval-XB(ix)
	sub #32
	ld l,a
	sbc a,a
	ld h,a			; hl = pval-32
	ld b,#0
	MULUW
	ld a,#5
92$:	sra h
	rr l
	dec a
	jr nz,92$
	ld e,O_pan-XB(ix)
	ld d,#0
	add hl,de
	bit 7,h
	jr z,93$
	ld l,#0
	jr 94$
93$:	ld a,h
	or a
	jr z,94$
	ld l,#255
94$:	ld O_fpan-XB(ix),l
10$:	; quiet flag
	xor a
	ld b,a
	ld a,O_est-XB(ix)
	or a
	jr z,11$
	ld a,O_eff-XB(ix)
	or O_par-XB(ix)
	or O_dtick-XB(ix)
	or O_xact-XB(ix)
	jr nz,11$
	ld a,O_volc-XB(ix)
	cp #0x60
	jr nc,11$
	ld a,O_keyon-XB(ix)
	or a
	jr z,11$
	ld a,O_cutt-XB(ix)
	inc a
	jr nz,11$
	ld a,O_mx-XB(ix)
	inc a
	jr nz,101$
	ld a,O_steady-XB(ix)
	or a
	jr z,11$
101$:	inc b
11$:	ld O_quiet-XB(ix),b
	; total level
	ld a,O_vol-XB(ix)
	add a,O_trv-XB(ix)
	bit 7,a
	jr z,12$
	xor a
12$:	cp #65
	jr c,121$
	ld a,#64
121$:	ld c,a
	ld a,O_eff-XB(ix)
	cp #0x1D
	jr nz,122$
	ld a,O_toff-XB(ix)
	or a
	jr z,122$
	ld c,#0
122$:	ld de,#_LT
	ld l,c
	ld h,#0
	add hl,de
	ld b,(hl)
	ld l,O_envv-XB(ix)
	ld h,#0
	add hl,de
	ld a,(hl)
	add a,b
	jr c,13$
	ld b,a
	ld a,O_fade+1-XB(ix)
	srl a
	ld l,a
	ld h,#0
	add hl,de
	ld a,(hl)
	add a,b
	jr c,13$
	ld b,a
	ld a,(_gvol)
	ld l,a
	ld h,#0
	add hl,de
	ld a,(hl)
	add a,b
	jr c,13$
	cp #128
	jr c,131$
13$:	ld a,#127
131$:	ld (_ct_t),a
	ld l,O_fpan-XB(ix)
	ld h,#0
	ld de,#_PANT
	add hl,de
	ld a,(hl)
	ld (_ct_pn),a
	ld a,(ct_c)
	call ct_asm
ctx:	pop iy
	pop ix
	ret
; Rxy volume change: signed adds, 0x80 = special (6,7,E,F)
rvt:	.db 0,-1,-2,-4,-8,-16,0x80,0x80,0,1,2,4,8,16,0x80,0x80

; delayed note (EDx) at tick==dtick: process stored row data now
ct_dnote:
	ld a,O_dnote-XB(ix)
	ld (r_note),a
	ld a,O_dinst-XB(ix)
	ld (r_ins),a
	ld a,O_dvol-XB(ix)
	ld (r_vc),a
	xor a
	ld (r_ef),a
	ld (r_pa),a
	ld O_dtick-XB(ix),a
	jp rch1

r_oldi:	.ds 1

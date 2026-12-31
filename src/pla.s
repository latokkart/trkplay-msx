; pla.s - v9: event code in R800 asm (was C): note_on, mkhdr, repoint, mx_note, mx_wrap, mx_render, env_seg, row_glob
	.module pla
	.r800
	.include "opl.inc"
	.include "choffs.inc"
XB = 0x70
ACCB = 0x7C00
MIXSEG = 0xC800
	.globl _note_on,_repoint,_env_seg,_row_glob
	.globl chix,calcx,hwp,trk,cstop
	.globl _hw_note,_hw_flush,vrot,_put_p2
	.globl _jump_pos,_brk_row,_speed,_bpm,_tper,_g_bpm,_gvol,_ploop_row,_ploop_cnt,_pos,_row,_ejump,_pdelay,_g_fmt,_loopf,_endf,_nchp
	.globl _es_c,_es_i,_es_x,_g_rp
	.macro MULUW
	.db 0xED,0xC3
	.endm
	.globl _vis_ss,_p2_map_hl
	.area _DATA
q_n:	.ds 4
q_d:	.ds 4
q_r:	.ds 4
mk_q:	.ds 4
t1:	.ds 4
t2:	.ds 4
lp:	.ds 2
en:	.ds 2
st:	.ds 1
w4:	.ds 2
mm:	.ds 1
rn:	.ds 1
rem:	.ds 1
acc:	.ds 2
pp:	.ds 4
off:	.ds 2
kk:	.ds 1
sgn:	.ds 1
tt:	.ds 2
kn:	.ds 1
	.area _PLAY
tmr:	in a,(0xE7)
	ld h,a
	in a,(0xE6)
	ld l,a
	in a,(0xE7)
	cp h
	jr nz,tmr
	ret
wbw:	WBUSY
	ret
ow:	push hl			; atomic address+data pair, IFF restored
	ld a,i
	di
	push af
	pop hl
	call wbw
	ld a,d
	out (0x7E),a
	call wbw
	ld a,e
	out (0x7F),a
	WAFTER
	bit 2,l
	pop hl
	ret z
	ei
	ret
; ---- 32-bit helpers (value in DE:HL, DE high) ----
lq:	ld e,(hl)		; DEHL = (hl)
	inc hl
	ld d,(hl)
	inc hl
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	ex de,hl
	ret
sq:	ld a,l			; (bc) = DEHL
	ld (bc),a
	inc bc
	ld a,h
	ld (bc),a
	inc bc
	ld a,e
	ld (bc),a
	inc bc
	ld a,d
	ld (bc),a
	ret
subq:	push de			; DEHL -= (bc), carry = borrow
	ld a,(bc)
	ld e,a
	inc bc
	ld a,(bc)
	ld d,a
	inc bc
	or a
	sbc hl,de
	pop de
	push hl
	ex de,hl
	ld a,(bc)
	ld e,a
	inc bc
	ld a,(bc)
	ld d,a
	sbc hl,de
	ex de,hl
	pop hl
	ret
addq:	push de			; DEHL += (bc)
	ld a,(bc)
	ld e,a
	inc bc
	ld a,(bc)
	ld d,a
	inc bc
	add hl,de
	pop de
	push hl
	ex de,hl
	ld a,(bc)
	ld e,a
	inc bc
	ld a,(bc)
	ld d,a
	adc hl,de
	ex de,hl
	pop hl
	ret
shrq:	or a			; DEHL >>= a
	ret z
	ld b,a
1$:	srl d
	rr e
	rr h
	rr l
	djnz 1$
	ret
; q_n / q_d -> q_n quotient, q_r remainder
udiv:	ld hl,#0
	ld (q_r),hl
	ld (q_r+2),hl
	ld b,#32
1$:	ld hl,#q_n
	sla (hl)
	inc hl
	rl (hl)
	inc hl
	rl (hl)
	inc hl
	rl (hl)
	ld hl,#q_r
	rl (hl)
	inc hl
	rl (hl)
	inc hl
	rl (hl)
	inc hl
	rl (hl)
	ld hl,(q_r)
	ld de,(q_d)
	or a
	sbc hl,de
	push hl
	ld hl,(q_r+2)
	ld de,(q_d+2)
	sbc hl,de
	jr c,2$
	ld (q_r+2),hl
	pop hl
	ld (q_r),hl
	ld hl,#q_n
	set 0,(hl)
	djnz 1$
	ret
2$:	pop hl
	djnz 1$
	ret
; hl = ix + de
fadr:	push ix
	pop hl
	add hl,de
	ret
; hl = de + (w4)
aw4:	ld hl,(w4)
	add hl,de
	ret
; odw: OPL4 data write a
odw:	push af
	call wbw
	pop af
	out (0x7F),a
	WAFTER
	ret
; owv: ow(a + v, e)
owv:	add a,O_v-XB(ix)
	ld d,a
	jp ow

; ---------------- mkhdr: ix=chan, q in mk_q -> a=1 ok / 0 (Z) ----------------
mkhdr:	xor a
	ld (st),a
	ld a,O_s+S_flags-XB(ix)
	bit 6,a
	jr nz,mk_lp
	; not looped
	ld hl,#mk_q
	call lq
	ld bc,#t1
	call sq			; t1 = q
	ld de,#O_s+S_len-XB
	call fadr
	call lq			; LE
	ld bc,#mk_q
	push de
	push hl
	call subq		; LE-q
	pop bc
	pop bc
	jr c,mk0
	ld a,h
	or l
	or e
	or d
	jr z,mk0		; q>=LE
	push hl
	ld bc,#8
	add hl,bc
	ld (lp),hl		; lp = LE-q+8: loop strictly inside the 16 zero frames
	pop hl
	ld bc,#15
	add hl,bc		; av-1 = LE-q+15
	jr nc,1$
	inc de
1$:	ld a,d
	or e
	jr nz,mk_ff
	ld (en),hl
	ld a,#1
	ld (st),a
	jp mk_wr
mk0:	xor a
	ret
mk_ff:	ld hl,#0xFFFF
	ld (lp),hl
	ld (en),hl
	jp mk_wr
mk_lp:	; looped: q>=LE -> q = LS + (q-LS)%LL
	ld hl,#mk_q
	call lq
	ld de,#O_s+S_len-XB
	push hl
	push de
	ex de,hl
	pop de
	call fadr		; hl=&LE
	ld b,h
	ld c,l
	pop hl
	ld de,(mk_q+2)
	call subq		; q-LE
	jr c,2$
	ld de,#O_s+S_ls-XB
	call fadr
	ld b,h
	ld c,l
	ld hl,#mk_q
	call lq
	call subq		; q-LS
	ld (q_n),hl
	ld (q_n+2),de
	ld de,#O_s+S_ll-XB
	call fadr
	ld de,#q_d
	ld bc,#4
	ldir
	call udiv
	ld hl,(q_r)
	ld de,(q_r+2)
	push de
	ld de,#O_s+S_ls-XB
	call fadr
	ld b,h
	ld c,l
	pop de
	ld hl,(q_r)
	call addq
	ld bc,#mk_q
	call sq
2$:	; LE-q -> t1 ; LS-q -> t2 (borrow = q>LS)
	ld de,#O_s+S_len-XB
	call fadr
	call lq
	ld bc,#mk_q
	call subq
	ld bc,#t1
	call sq
	ld de,#O_s+S_ls-XB
	call fadr
	call lq
	ld bc,#mk_q
	call subq
	jr c,5$			; q>LS
	ld (lp),hl		; lp = LS-q
	; q<=LS: LE-q<=65536 ?
	ld hl,(t1)
	ld de,(t1+2)
	ld a,h
	or l
	jr nz,3$
	dec de			; exactly 65536 -> high 1, low 0
3$:	ld a,d
	or e
	jr nz,6$
	ld hl,(t1)
	dec hl
	ld (en),hl
	jr mk_s1
5$:	; q>LS
	ld a,O_s+S_flags-XB(ix)
	bit 5,a
	jr nz,6$
	ld hl,#0
	ld (lp),hl
	ld hl,(t1)
	dec hl
	ld (en),hl
	jr mk_s1
6$:	; q>LS && LL<=65535 -> en = (65535/LL)*LL-1  (q<=LS path falls here too only if q>LS: recheck)
	ld de,#O_s+S_ls-XB
	call fadr
	call lq
	ld bc,#mk_q
	call subq
	jp nc,mk_ff		; q<=LS -> 65535
	ld de,#O_s+S_ll-XB
	call fadr
	call lq
	ld a,d
	or e
	jp nz,mk_ff
	push hl
	ld (q_d),hl
	ld hl,#0
	ld (q_d+2),hl
	ld (q_n+2),hl
	dec hl
	ld (q_n),hl
	call udiv
	ld hl,(q_n)
	pop bc
	MULUW
	dec hl
	ld (en),hl
	ld hl,#0
	ld (lp),hl
mk_s1:	ld a,#1
	ld (st),a
mk_wr:	; a = addr + q*bps
	ld hl,#mk_q
	call lq
	ld a,O_s+S_out16-XB(ix)
	or a
	jr z,1$
	add hl,hl
	ex de,hl
	adc hl,hl
	ex de,hl
1$:	push de
	push hl
	ld de,#O_s+S_addr-XB
	call fadr
	ld b,h
	ld c,l
	pop hl
	pop de
	call addq
	push de
	push hl
	; memaddr(RAMBASE + slot*12): wait busy+LD before header write
	WLD
	call dyn_slot
	ld l,a
	ld h,#0
	ld bc,#12
	MULUW
	push hl
	ld de,#0x0211
	call ow
	ld de,#0x0320
	call ow
	pop hl
	push hl
	ld d,#4
	ld e,h
	call ow
	pop hl
	ld d,#5
	ld e,l
	call ow
	call wbw
	ld a,#6
	out (0x7E),a
	pop hl
	pop de
	ld a,e
	and #0x3F
	ld b,a
	ld a,O_s+S_out16-XB(ix)
	or a
	ld a,b
	jr z,2$
	or #0x80
2$:	call odw
	ld a,h
	call odw
	ld a,l
	call odw
	ld a,(lp+1)
	call odw
	ld a,(lp)
	call odw
	ld a,(en+1)
	cpl
	call odw
	ld a,(en)
	cpl
	call odw
	xor a
	call odw
	ld a,#ARB
	call odw
	xor a
	call odw
	ld a,#0xFF
	call odw
	xor a
	call odw
	ld de,#0x0210
	call ow
	WLDAFTER
	ld hl,(mk_q)
	ld O_hq-XB(ix),l
	ld O_hq+1-XB(ix),h
	ld hl,(mk_q+2)
	ld O_hq+2-XB(ix),l
	ld O_hq+3-XB(ix),h
	ld a,(st)
	ld O_steady-XB(ix),a
	xor a
	ld O_ppos-XB(ix),a
	ld O_ppos+1-XB(ix),a
	ld O_ppos+2-XB(ix),a
	ld O_ppos+3-XB(ix),a
	inc a
	ret

; wait OPL4 load busy (status bit1)
wld:	WLDM 2
	ret

; ---------------- note_on(a=ch) ----------------
_note_on:
	push ix
	push iy
	call chix
	push ix
	pop hl
	ld de,#-XB
	add hl,de
	push hl
	call _hw_note
	pop bc
	ld a,l
	or a
	jp nz,no_ret
	call _hw_flush
	ld a,O_has-XB(ix)
	or a
	jr z,1$
	ld a,O_s+S_flags-XB(ix)
	and #8
	jr nz,2$
1$:	ld e,#0x40
	ld a,#0x68
	call owv
	ld O_active-XB(ix),#0
	jp no_ret
2$:	push ix
	ld de,#-XB
	add ix,de
	call vrot
	pop ix
	jr nz,910$
	ld e,O_hw_pan-XB(ix)
	set 6,e
	ld a,#0x68
	call owv
	ld e,#0xFF
	ld a,#0x50
	call owv
	in a,(0xE6)
	ld e,a
91$:	in a,(0xE6)
	sub e
	cp #16
	jr c,91$
910$:	ld O_active-XB(ix),#0
	; off = offs >> shift
	ld l,O_offs-XB(ix)
	ld h,O_offs+1-XB(ix)
	ld b,O_s+S_shift-XB(ix)
	inc b
	jr 4$
3$:	srl h
	rr l
4$:	djnz 3$
	ld (mk_q),hl
	ld hl,#0
	ld (mk_q+2),hl
	.if HGRID
	call ofs_mk
	jr z,no_ret
	ld a,#1
	call hwp
	ld a,(ofs_w)
	ld e,a
	.else
	call mkhdr
	jr z,no_ret
	ld a,#1
	call hwp
	ld a,O_v-XB(ix)
	add a,#0x80
	ld e,a
	.endif
	ld a,#0x08
	call owv
	call wld
	ld a,O_hw_tl-XB(ix)
	add a,a
	inc a
	ld e,a
	ld a,#0x50
	call owv
	di
	ld a,O_hw_pan-XB(ix)
	or #0x80
	ld e,a
	ld a,#0x68
	call owv
	call tmr
	ld O_tlast-XB(ix),l
	ld O_tlast+1-XB(ix),h
	ei
	ld O_active-XB(ix),#1
no_ret:	pop iy
	pop ix
	ret

; ---------------- repoint(a=ch) ----------------
_repoint:
	push ix
	push iy
	push af
	call _hw_flush
	pop af
	call chix
	call trk
	; f = (ppos + 2*r16 + 128) >> 8 ; q = hq + f
	ld l,O_r16-XB(ix)
	ld h,O_r16+1-XB(ix)
	ld e,O_r16+2-XB(ix)
	ld d,O_r16+3-XB(ix)
	add hl,hl
	ex de,hl
	adc hl,hl
	ex de,hl
	ld bc,#128
	add hl,bc
	jr nc,1$
	inc de
1$:	push de
	push hl
	ld de,#O_ppos-XB
	call fadr
	ld b,h
	ld c,l
	pop hl
	pop de
	call addq
	ld l,h			; >>8
	ld h,e
	ld e,d
	ld d,#0
	push de
	push hl
	ld de,#O_hq-XB
	call fadr
	ld b,h
	ld c,l
	pop hl
	pop de
	call addq
	ld bc,#mk_q
	call sq
	ld l,O_tlast-XB(ix)
	ld h,O_tlast+1-XB(ix)
	ld de,#512
	add hl,de
	ld (tt),hl
	.if HGRID
	call hg_try
	jp nz,rp_end
	.endif
	.if HOVER-HGRID
	call hv_get
	cp #0xFF
	jp z,hv_no
	ld (hv_nv),a
	ld a,O_v-XB(ix)
	ld (hv_ov),a
	ld a,(hv_nv)
	ld O_v-XB(ix),a
	call mkhdr		; header into the idle voice's slot
	jr nz,hv_go
	ld a,(hv_ov)
	ld O_v-XB(ix),a
	call cstop
	jp rp_end
hv_go:	ld e,#0xFF		; new voice silent (TL 127, direct)
	ld a,#0x50
	call owv
	ld a,#1
	call hwp		; same pitch on the new voice
	di
hv5:	call tmr
	ld de,(tt)
	or a
	sbc hl,de
	bit 7,h
	jr nz,hv5
	ld a,O_v-XB(ix)
	add a,#0x80
	ld e,a
	ld a,#0x08
	call owv		; wave number on the idle (key-off) voice: no envelope restart on a sounding voice
	call wld
	ld e,O_hw_pan-XB(ix)
	set 7,e
	ld a,#0x68
	call owv		; key on
	ld a,O_hw_tl-XB(ix)
	add a,a			; LD=0: chip ramps up from silence
	ld e,a
	ld a,#0x50
	call owv
	ld a,(hv_ov)
	add a,#0x50
	ld d,a
	ld e,#0xFE		; old voice ramps down to silence (LD=0)
	call ow
	ei
	call hv_book
	jr hv6
hv_no:
	.endif
	call mkhdr
	jr nz,2$
	call cstop
	jr rp_end
2$:	di
3$:	call tmr
	ld de,(tt)
	or a
	sbc hl,de
	bit 7,h
	jr nz,3$
	call dyn_slot
	add a,#0x80
	ld e,a
	ld a,#0x08
	call owv
	ei
hv6:
	ld hl,(tt)
	ld O_tlast-XB(ix),l
	ld O_tlast+1-XB(ix),h
	ld hl,(_g_rp)
	inc hl
	ld (_g_rp),hl
rp_end:	pop iy
	pop ix
	ret

	.if HOVER
	.globl _hv_st,_hv_t,_hv_nf,hv_svc
	.if HGRID
	.globl hg_init,_hv_any
	.endif
hv_nv:	.ds 1
hv_ov:	.ds 1
hs_v:	.ds 1
	.area _PLAY
hg_t2:	ld a,O_hq+2-XB(ix)
	ld (hg_k),a		; window to switch to
	ld l,O_tlast-XB(ix)
	ld h,O_tlast+1-XB(ix)
	ld (tt),hl
	; w = ((D<<8) - ppos)*256 / r16 timer counts until the window's handover point D (frames)
	ld a,O_ppos+3-XB(ix)
	or a
	jr nz,hg_w0
	xor a
	sub O_ppos-XB(ix)
	ld (q_n+1),a
	ld a,O_hq-XB(ix)
	sbc a,O_ppos+1-XB(ix)
	ld (q_n+2),a
	ld a,O_hq+1-XB(ix)
	sbc a,O_ppos+2-XB(ix)
	ld (q_n+3),a
	jr c,hg_w0
	xor a
	ld (q_n),a
	ld a,O_r16-XB(ix)
	ld (q_d),a
	ld a,O_r16+1-XB(ix)
	ld (q_d+1),a
	ld a,O_r16+2-XB(ix)
	ld (q_d+2),a
	ld a,O_r16+3-XB(ix)
	ld (q_d+3),a
	call udiv
	ld hl,(q_n+2)
	ld a,h
	or l
	ld hl,(q_n)
	jr nz,hg_cl
	ld a,h
	cp #0x70
	jr c,hg_c2
hg_cl:	ld hl,#0x7000
hg_c2:	ld de,(tt)
	add hl,de
	ld de,#HGB
	add hl,de
	ld (tt),hl
hg_w0:	ld a,O_v-XB(ix)
	ld (hv_ov),a
	ld a,(hv_nv)
	ld O_v-XB(ix),a
	ld e,#0xFF
	ld a,#0x50
	call owv
	ld a,#1
	call hwp
	di
hg5:	call tmr
	ld de,(tt)
	or a
	sbc hl,de
	bit 7,h
	jr nz,hg5
	ld a,(hg_k)
	add a,O_s+S_addr+3-XB(ix)
	add a,#0x80
	ld e,a
	ld a,#0x08
	call owv		; prebuilt window header -> idle voice (no memory access)
	call wld
.if HSP
	jp hs_sw
.else
	ld a,O_hw_tl-XB(ix)	; instant switch: both voices play the same frames in sync
	add a,a
	inc a
	ld e,a
	ld a,#0x50
	call owv
	ld a,(hv_ov)
	add a,#0x50
	ld d,a
	ld e,#0xFF
	call ow
	ld e,O_hw_pan-XB(ix)
	set 7,e
	ld a,#0x68
	call owv
	ei
	jp hg_tail
.endif
	.area _CODE
.if HSP
hs_sw:
	; level split: new voice keyed at -6dB, then old -6dB, old off, new full (halves the switch transient)
	ld a,O_hw_tl-XB(ix)
	add a,#HSP
	cp #0x80
	jr c,hs1
	ld a,#0x7F
hs1:	add a,a
	inc a
	ld (hs_v),a
	ld e,a
	ld a,#0x50
	call owv
	ld e,O_hw_pan-XB(ix)
	set 7,e
	ld a,#0x68
	call owv
	ld a,(hv_ov)
	add a,#0x50
	ld d,a
	ld a,(hs_v)
	ld e,a
	call ow
	ld a,(hv_ov)
	add a,#0x50
	ld d,a
	ld e,#0xFF
	call ow
	ld a,O_hw_tl-XB(ix)
	add a,a
	inc a
	ld e,a
	ld a,#0x50
	call owv
	ei
	jp hg_tail
.endif
hg_tail:
	call hv_book
	ld hl,(tt)
	ld O_tlast-XB(ix),l
	ld O_tlast+1-XB(ix),h
	xor a
	ld O_ppos-XB(ix),a
	ld O_ppos+1-XB(ix),a
	ld O_ppos+2-XB(ix),a
	ld O_ppos+3-XB(ix),a
	ld a,(hg_k)
	ld b,a
	ld a,O_s-XB(ix)		; jl
	cp b
	jr nz,hg_n
	ld a,O_s+1-XB(ix)	; wrap target
	cp #0xFF
	jr z,hg_st
	ld O_hq+2-XB(ix),a
	ld a,O_s+2-XB(ix)
	ld O_hq-XB(ix),a
	ld a,O_s+3-XB(ix)
	ld O_hq+1-XB(ix),a
	jr hg_e
hg_st:	ld O_steady-XB(ix),#1
	jr hg_e
hg_n:	inc b
	ld O_hq+2-XB(ix),b
	ld O_hq-XB(ix),#0
	ld O_hq+1-XB(ix),#0x70
hg_e:	ld hl,(_g_rp)
	inc hl
	ld (_g_rp),hl
	ld a,#1
	or a
	ret
hg_try:	bit 7,O_hq+3-XB(ix)
	ret z
	call hv_get
	cp #0xFF
	jr nz,hg_t1
	or a
	ret			; no idle voice: retry next tick
hg_t1:	ld (hv_nv),a
	jp hg_t2
dyn_slot:
	ld a,(_g_fmt)
	dec a
	jr nz,1$
	ld a,(_nchp)
	cp #9
	jr nc,1$
	xor a
	ret
1$:	ld a,O_v-XB(ix)
	ret
OFS_CNT = 0xC980
OFS_TAB = 0x7800
ofs_mk:	call dyn_slot
	add a,#0x80
	ld (ofs_w),a
	ld a,O_s+S_addr+3-XB(ix)
	or a
	jp z,mkhdr
	ld b,a
	ld c,O_offs+1-XB(ix)
	ld a,(OFS_CNT)
	or a
	jp z,mkhdr
	ld hl,#OFS_TAB
ofs_lp:	push af
	ld a,(hl)
	cp b
	jr nz,ofs_nx
	inc hl
	ld a,(hl)
	dec hl
	cp c
	jr z,ofs_hit
ofs_nx:	ld de,#6
	add hl,de
	pop af
	dec a
	jr nz,ofs_lp
	jp mkhdr
ofs_hit:
	pop af
	inc hl
	inc hl
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld a,d
	cp #0xFF
	jr z,ofs_go
	ld a,(_hv_any)
	or a
	jp z,mkhdr
ofs_go:	ld a,e
	add a,#0x80
	ld (ofs_w),a
	xor a
	ld O_ppos-XB(ix),a
	ld O_ppos+1-XB(ix),a
	ld O_ppos+2-XB(ix),a
	ld O_ppos+3-XB(ix),a
	ld O_hq+3-XB(ix),#0x80
	ld a,(hl)
	ld O_hq-XB(ix),a
	inc hl
	ld a,(hl)
	ld O_hq+1-XB(ix),a
	ld O_hq+2-XB(ix),d
	ld a,d
	inc a
	ld a,#0
	jr nz,ofs1
	inc a
ofs1:	ld O_steady-XB(ix),a
	or #1
	ret
ofs_w:	.ds 1
	.area _PLAY
hg_init:	; ix = channel (no XB): enter grid window 0 of a long sample
	ld a,(_hv_any)
	or a
	ret z
	bit 5,O_s+S_flags(ix)
	ret z
	ld a,O_s+S_addr+3(ix)
	or a
	ret z
	ld a,O_s(ix)
	or a
	ret z
	ld O_hq(ix),#0
	ld O_hq+1(ix),#0x70
	ld O_hq+2(ix),#1
	ld O_hq+3(ix),#0x80
	ret
	.area _CODE
hg_k:	.ds 1
hv_book:
	ld de,#0
	ld a,(hv_nv)
	ld e,a
	ld hl,#_hv_st
	add hl,de
	ld (hl),#1
	ld a,(hv_ov)
	ld e,a
	ld hl,#_hv_st
	add hl,de
	ld (hl),#2
	ld hl,#_hv_t
	add hl,de
	add hl,de
	ld bc,(tt)
	ld (hl),c
	inc hl
	ld (hl),b
	ld a,(_hv_nf)
	inc a
	ld (_hv_nf),a
	ret
hv_get:	ld hl,#_hv_st
	ld b,#0
1$:	ld a,(hl)
	or a
	jr z,2$
	inc hl
	inc b
	ld a,b
	cp #24
	jr c,1$
	ld a,#0xFF
	ret
2$:	ld a,b
	ret
; release faded-out old voices (>= 20 ms after the crossfade started)
hv_svc:	ld a,(_hv_nf)
	or a
	ret z
	push iy
	call tmr
	ld iy,#_hv_st
	ld bc,#_hv_t
	ld e,#0
1$:	ld a,0(iy)
	cp #2
	jr nz,3$
	push hl
	push de
	ld a,(bc)
	ld e,a
	inc bc
	ld a,(bc)
	dec bc
	ld d,a
	or a
	sbc hl,de
	ld a,h
	pop de
	pop hl
	cp #20
	jr c,3$
	push hl
	push de
	push bc
	ld a,#0x68
	add a,e
	ld d,a
	ld e,#0
	call ow
	pop bc
	pop de
	pop hl
	ld 0(iy),#0
	ld a,(_hv_nf)
	dec a
	ld (_hv_nf),a
3$:	inc iy
	inc bc
	inc bc
	inc e
	ld a,e
	cp #24
	jr c,1$
	pop iy
	ret
	.endif

; ---------------- env_seg (es_c, es_i, es_x) ----------------
neghl:	xor a
	sub l
	ld l,a
	sbc a,a
	sub h
	ld h,a
	ret
; hl = (int16)hl / (int16)de, trunc toward 0
sdiv16:	ld a,h
	xor d
	ld (sgn),a
	bit 7,h
	call nz,neghl
	ex de,hl
	bit 7,h
	call nz,neghl
	ld b,h
	ld c,l
	ex de,hl
	ld de,#0
	call divg
	ld a,(sgn)
	bit 7,a
	ret z
	jp neghl
; divg: HL = DE:HL / BC (low 16 of quotient); fast path if DE<BC
divg:	ex de,hl
	or a
	sbc hl,bc
	add hl,bc
	ex de,hl
	jr c,d3216
	ld (q_n),hl
	ld (q_n+2),de
	ld (q_d),bc
	ld hl,#0
	ld (q_d+2),hl
	call udiv
	ld hl,(q_n)
	ret
d3216:	ld a,#16
1$:	add hl,hl
	ex de,hl
	adc hl,hl
	jr c,3$
	or a
	sbc hl,bc
	jr nc,2$
	add hl,bc
	ex de,hl
	jr 4$
3$:	or a
	sbc hl,bc
2$:	ex de,hl
	inc l
4$:	dec a
	jr nz,1$
	ret
_env_seg:
	push ix
	ld hl,(_es_c)
	ld de,#XB
	add hl,de
	push hl
	pop ix
	ld a,(_es_i)
	ld O_eseg-XB(ix),a
	ld l,a
	ld h,#0
	add hl,hl
	add hl,hl
	ld de,#O_venv-XB
	add hl,de
	push ix
	pop de
	add hl,de
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld (t1),de
	ld c,(hl)
	inc hl
	ld b,(hl)
	inc hl
	ld (t1+2),bc
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	or a
	sbc hl,bc
	ld h,l
	ld l,#0
	ld (t2),hl
	ex de,hl
	ld de,(t1)
	or a
	sbc hl,de
	ld (t2+2),hl
	ex de,hl
	ld hl,(t2)
	call sdiv16
	ld O_eslope-XB(ix),l
	ld O_eslope+1-XB(ix),h
	ld hl,(_es_x)
	ld de,(t1)
	or a
	sbc hl,de
	ld b,h
	ld c,l
	xor a
	ld (sgn),a
	ld hl,(t2)
	bit 7,h
	jr z,1$
	call neghl
	ld a,#0x80
	ld (sgn),a
1$:	MULUW
	ld bc,(t2+2)
	call divg
	ld a,(sgn)
	or a
	call nz,neghl
	ld a,(t1+2)
	ld d,a
	ld e,#0
	add hl,de
	ld O_eacc-XB(ix),l
	ld O_eacc+1-XB(ix),h
	pop ix
	ret

; ---------------- row_glob(ep) sdcccall(0): ef<<8|pa ----------------
	.area _PLAY
_row_glob:
	ld hl,#2
	add hl,sp
	ld c,(hl)
	inc hl
	ld b,(hl)
	ld a,b
	cp #0x0B
	jr nz,rg_d
	ld a,c
	ld (_jump_pos),a
	ld a,(_brk_row+1)
	bit 7,a
	ret z
	ld hl,#0
	ld (_brk_row),hl
	ret
rg_d:	cp #0x0D
	jr nz,rg_f
	ld a,c
	rrca
	rrca
	rrca
	rrca
	and #0x0F
	ld l,a
	add a,a
	add a,a
	add a,l
	add a,a
	ld l,a
	ld a,c
	and #0x0F
	add a,l
	ld l,a
	ld h,#0
	ld (_brk_row),hl
	ret
rg_f:	cp #0x22
	jr nz,rg_t
	ld a,c
	or a
	ret z
	ld (_speed),a
	ret
rg_t:	cp #0x23
	jr nz,rg_f0
	ld a,c
	cp #32
	jr nc,rg_bpm
	; S3M T0x (tempo slide down) / T1x (tempo slide up), applied per row
	ld b,a
	and #0x0F
	ret z
	ld d,a
	ld a,(_g_bpm)
	bit 4,b
	jr nz,rg_tup
	sub d
	jr c,rg_tlo
	cp #32
	jr nc,rg_bpm
rg_tlo:	ld a,#32
	jr rg_bpm
rg_tup:	add a,d
	jr nc,rg_bpm
	ld a,#255
	jr rg_bpm
rg_f0:	cp #0x0F
	jr nz,rg_g
	ld a,c
	or a
	jr nz,rg_f1
	ld a,(_g_fmt)
	dec a
	ret nz
	ld a,(_loopf)
	or a
	jr nz,rg_f0l
	ld a,#1
	ld (_endf),a
	ret
rg_f0l:	xor a
	ld (_jump_pos),a
	ld l,a
	ld h,a
	ld (_brk_row),hl
	ret
rg_f1:	cp #32
	jr nc,rg_bpm
	ld (_speed),a
	ret
rg_bpm:	ld l,a
	ld h,#0
	ld (_bpm),hl
	ld (_g_bpm),a
	ld (q_d),hl
	ld hl,#0
	ld (q_d+2),hl
	ld hl,#0xC0F7
	ld (q_n),hl
	ld hl,#0x0009
	ld (q_n+2),hl
	call udiv
	ld hl,(q_n)
	ld (_tper),hl
	ret
rg_g:	cp #0x10
	jr nz,rg_e
	ld a,c
	cp #65
	jr c,1$
	ld a,#64
1$:	ld (_gvol),a
	ret
rg_e:	cp #0x0E
	ret nz
	ld a,c
	and #0xF0
	cp #0x60
	jr nz,rg_ee
	ld a,c
	and #0x0F
	jr nz,2$
	ld a,(_row)
	ld (_ploop_row),a
	ret
2$:	ld b,a
	ld a,(_ploop_cnt)
	or a
	jr nz,3$
	ld a,b
	ld (_ploop_cnt),a
	jr 4$
3$:	dec a
	ld (_ploop_cnt),a
	ret z
4$:	ld a,(_ploop_row)
	ld l,a
	ld h,#0
	ld (_brk_row),hl
	ld a,(_pos)
	ld (_jump_pos),a
	ld a,#1
	ld (_ejump),a
	ret
rg_ee:	cp #0xE0
	ret nz
	ld a,c
	and #0x0F
	ld (_pdelay),a
	ret
	.area _PLAY
; vis_clr/vis_set/vis_tst moved here from stubs (play-only) to free resident space
_vis_clr::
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
_vis_set::
	call vis_ptr
	ret z
	or (hl)
	ld (hl),a
	ret
_vis_tst::
	call vis_ptr
	ret z
	and (hl)
	ret

; tka.s - v8: status line (was C status/u2s) in R800 asm
	.include "safe.inc"
	.include "choffs.inc"
	.module tka
	.r800
ONC = 0x85
OFFC = 0x2D
	.globl _ch_fl,_fl_any,_vdirty,_vaddr,_vw,_vg,_vl,_vt,_nchp,_vis_on,_t_prev,_vis_vdp,_vis_chk
	.globl _shuf,_shuf_lbl,_status,_pos,_songlen,_row,_speed,_bpm,_play_secs,_song_secs,_play_acc
ORDER = 0xC700
PATROWS = 0xC300
	.area _DATA
dg:	.ds 5
	.area _PLAY
; emit decimal hl with at least c digits
vnum:	ld ix,#dg
	ld de,#10000
	call 1$
	ld de,#1000
	call 1$
	ld de,#100
	call 1$
	ld de,#10
	call 1$
	ld a,l
	ld (ix),a
	; find first digit to print
	ld hl,#dg
	ld b,#5
	ld a,#5
	sub c
	ld c,a			; c = index from which we must print
	ld e,#0
2$:	ld a,(hl)
	or a
	jr nz,3$
	ld a,e
	cp c
	jr nc,3$
	inc hl
	inc e
	djnz 2$
	ret
3$:	ld a,(hl)
	add a,#'0
	out (0x98),a
	inc hl
	djnz 3$
	ret
1$:	xor a
4$:	or a
	sbc hl,de
	jr c,5$
	inc a
	jr 4$
5$:	add hl,de
	ld (ix),a
	inc ix
	ret
s_pos:	.asciz "Pos "
s_pat:	.asciz "  Pat "
s_row:	.asciz "  Row "
s_spd:	.asciz "  Speed "
s_bpm:	.asciz "  BPM "
s_esc:	.asciz "[ESC] quit"
; emit HL seconds as mm:ss (clamps >=99:59)
vmmss:	ld b,#0
	ld de,#60
1$:	or a
	sbc hl,de
	jr c,2$
	inc b
	ld a,b
	cp #99
	jr c,1$
	ld hl,#59
	jr 3$
2$:	add hl,de
3$:	push hl
	ld l,b
	ld h,#0
	ld c,#2
	call vnum
	ld a,#':
	out (0x98),a
	pop hl
	ld c,#2
	jp vnum

_status:
	push ix
	di
	; row 21: [========>---------------------------------] mm:ss / mm:ss  [T]oggle Visualizer (79 chars)
	ld a,#<(21*80)
	out (0x99),a
	ld a,#>(21*80)|0x40
	out (0x99),a
	ld a,#'[
	out (0x98),a
	; compute filled k (0..42) = (play_secs * 42) / song_secs (or pos*42/songlen if song_secs==0)
	ld de,(_song_secs)
	ld a,d
	or e
	jr nz,pb_tm
	ld de,(_songlen)
	ld a,(_pos)
	ld l,a
	ld h,#0
	jr pb_div
pb_tm:	ld hl,(_play_secs)
pb_div:	ld a,d
	or e
	jr nz,pb_nz
	ld b,#0
	jr pb_dr
pb_nz:	push hl
	or a
	sbc hl,de
	pop hl
	jr c,pb_lt
	ld b,#42
	jr pb_dr
pb_lt:	; keep hl < 1536 (h < 6) so hl*42 <= 64470 fits 16-bit
pb_sh:	ld a,h
	cp #6
	jr c,pb_m42
	srl h
	rr l
	srl d
	rr e
	jr pb_sh
pb_m42:	add hl,hl
	ld b,h
	ld c,l
	add hl,hl
	add hl,hl
	add hl,bc
	add hl,hl
	add hl,hl
	add hl,bc
	ld b,#0
pb_dv:	or a
	sbc hl,de
	jr c,pb_dr
	inc b
	jr pb_dv
pb_dr:	; b = filled count (0..42)
	ld c,#0
pb_lp:	ld a,c
	cp b
	jr c,pb_eq
	jr z,pb_hd
	ld a,#'-
	jr pb_em
pb_hd:	ld a,#'>
	jr pb_em
pb_eq:	ld a,#'=
pb_em:	out (0x98),a
	inc c
	ld a,c
	cp #42
	jr c,pb_lp
	ld hl,#s_pbm
	call vstr
	ld hl,(_play_secs)
	call vmmss
	ld hl,#s_pbs
	call vstr
	ld hl,(_song_secs)
	call vmmss
	ld hl,#s_tog
	call vstr
	; row 22: Pos / Pat / Row / Speed / BPM

	ld a,#<(22*80)
	out (0x99),a
	ld a,#>(22*80)|0x40
	out (0x99),a
	ld hl,#s_pos
	call vstr
	ld a,(_pos)
	ld l,a
	ld h,#0
	ld c,#3
	call vnum
	ld a,#'/
	out (0x98),a
	ld hl,(_songlen)
	ld c,#3
	call vnum
	ld hl,#s_pat
	call vstr
	ld a,(_pos)
	ld e,a
	ld d,#0
	ld hl,#ORDER
	add hl,de
	ld l,(hl)
	ld h,#0
	push hl
	ld c,#3
	call vnum
	ld hl,#s_row
	call vstr
	ld a,(_row)
	ld l,a
	ld h,#0
	ld c,#3
	call vnum
	ld a,#'/
	out (0x98),a
	pop hl
	add hl,hl
	ld de,#PATROWS
	add hl,de
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	dec hl
	ld c,#3
	call vnum
	ld hl,#s_spd
	call vstr
	ld a,(_speed)
	ld l,a
	ld h,#0
	ld c,#2
	call vnum
	ld hl,#s_bpm
	call vstr
	ld hl,(_bpm)
	ld c,#3
	call vnum
	ld a,#8
	call vspc
	ld hl,#s_esc
	call vstr
	call _shuf_lbl
	ld a,(_vdirty)
	or a
	jr z,chm_end2
	xor a
	ld (_vdirty),a
	ld a,(_vis_on)
	or a
	jr z,chm_end2
	; row 23: per-channel visual activity/level meter (Ch [.#|: ...])
	ld a,#<(23*80)
	out (0x99),a
	ld a,#>(23*80)|0x40
	out (0x99),a
	ld a,(_vl)
	call vspc
	ld a,(_nchp)
	or a
	jr z,chm_end
	ld b,a
	ld hl,#_ch_fl
chm_lp:	push bc
	ld a,(hl)
	or a
	ld a,#OFFC
	jr z,1$
	ld a,#ONC
1$:	ld c,a
	ld a,(_vw)
	ld b,a
	ld a,c
2$:	out (0x98),a
	djnz 2$
	pop bc
	inc hl
	dec b
	jr z,chm_end
	push bc
	ld a,(_vg)
	call vspc
	pop bc
	jr chm_lp
chm_end:	ld a,(_vt)
	call vspc
chm_end2:	ei
	pop ix
	ret
; a spaces to VDP (a may be 0)
vspc:	or a
	ret z
	ld b,a
	ld a,#' 
3$:	out (0x98),a
	djnz 3$
	ret
	.area _CODE
; emit zero-terminated string at hl to VDP data
vstr::	ld a,(hl)
	or a
	ret z
	out (0x98),a
	inc hl
	jr vstr
s_tog:	.asciz "  [T]oggle Visualizer"
; void vis_vdp(uint8_t on) [sdcccall(1): A = on]
; Screen 0 (80-col) hi-fi green (color 3) accent on row 23 via VDP R#12/R#13 + CT at TXTCOL (0xF3B5)
_vis_vdp:
	push af
	ld hl,(0xF3B5)
	ld de,#0xF000		; D=240, E=0
	call vfill
	pop af
	or a
	jr z,vv_r13		; A=0 -> R#13=0, done
	call tkey_a
	ld (_t_prev),a
	ld a,(0xF3E6)		; RG7SAV (current Screen 0 fg/bg)
	and #0x0F
	or #0x30		; MSX2 color 3 = hi-fi light green
	ld (0xFFEB),a		; RG12SAV
	ld c,#0x8C
	call vdpw
	ld a,#0xF0		; permanent highlight (ON=15, OFF=0)
	call vv_r13
vv_row:	ld a,(_vis_on)
	or a
	jr z,vv_off
	ld de,#0x0AFF		; D=10, E=0xFF
	jr vv_ct
vv_off:	ld hl,#23*80
	ld de,#0x5020		; D=80, E=' '
	call vfill
	ld de,#0x0A00		; D=10, E=0x00
vv_ct:	ld hl,(0xF3B5)
	ld bc,#230
	add hl,bc
vfill:	di
	ld a,l
	out (0x99),a
	ld a,h
	or #0x40
	out (0x99),a
	ld b,d
1$:	ld a,e
	out (0x98),a
	djnz 1$
	ei
	ret
vv_r13:	ld (0xFFEC),a		; RG13SAV
	ld c,#0x8D
vdpw:	di
	out (0x99),a
	ld a,c
	out (0x99),a
	ei
	ret
tkey_a:	di
	in a,(0xAA)
	and #0xF0
	or #5
	out (0xAA),a
	in a,(0xA9)
	ei
	and #2
	xor #2			; 2 if T pressed, 0 if released
	ret
	.area _PLAY
_vis_chk:
	call tkey_a
	ld hl,#_t_prev
	ld c,(hl)
	ld (hl),a
	or a
	ret z
	inc c
	dec c
	ret nz
	ld hl,#_vis_on
	ld a,(hl)
	xor #1
	ld (hl),a
	ld (_vdirty),a
	xor a
	ld (_fl_any),a
	jp vv_row
	.area _CODE
; per-tick note-on flash: only channels whose ch_fl is nonzero are touched
_chvis:	ld a,(_vis_on)
	or a
	ret z
	ld a,(_fl_any)
	or a
	ret z
	ld a,(_nchp)
	or a
	ret z
	ld b,a
	ld hl,#_ch_fl
	ld de,#_vaddr
cv_lp:	ld a,(hl)
	or a
	jr z,cv_nx
	dec a
	ld (hl),a
	push bc
	ld c,#OFFC
	jr z,1$
	ld c,#ONC
1$:	ex de,hl
	di
	ld a,(hl)
	out (0x99),a
	inc hl
	ld a,(hl)
	or #0x40
	out (0x99),a
	dec hl
	ex de,hl
	ld a,(_vw)
	ld b,a
	ld a,c
2$:	out (0x98),a
	djnz 2$
	ei
	pop bc
cv_nx:	inc hl
	inc de
	inc de
	djnz cv_lp
	ld a,(_nchp)
	ld b,a
	ld hl,#_ch_fl
	xor a
4$:	or (hl)
	inc hl
	djnz 4$
	ld (_fl_any),a
	ret
	.area _PLAY
s_pbm:	.asciz "] "
s_pbs:	.asciz " / "

; ---------------- do_tick / mxch_run / next_row / open_pattern (was C) ----------------

	.globl _do_tick,_next_row,_open_pattern,_tick,_rowpre,_pdn,_svt,_inrow,_g_rows,_g_pos,_g_row
	.globl _gvol,_gvlast,_LT,_g_gl,_g_hr,_nchp,_g_chb,_g_ticks,_g_speed
	.globl _pdelay,_jump_pos,_brk_row,_loopf,_ejump,_endf,_restart,_nch,_ppos,_pend
	.globl _hn_pre,_hw_flush,_hw_fast,_chan_tick,_do_row,_ch_loop,_put_p2,_p2_map_ab,_vis_set,_vis_tst
PATSEG = 0xC000
PATOFF = 0xC100
PATSIZE = 0xC500
GQ = 0x7D80
GP = 0x7D00
	.area _DATA
dt_a:	.ds 2
dt_a0:	.ds 2
dt_s0:	.ds 2
dt_gq:	.ds 1
dt_c:	.ds 1
op_r:	.ds 1
op_c:	.ds 1
	.area _PLAY
tmr:	in a,(0xE7)
	ld h,a
	in a,(0xE6)
	ld l,a
	in a,(0xE7)
	cp h
	jr nz,tmr
	ret
; hl = timer - (dt_a)
tsince:	call tmr
	ld de,(dt_a)
	or a
	sbc hl,de
	ret
; g_q[a] = max(g_q[a], hl)
qmax:	ex de,hl
	add a,a
	ld l,a
	ld h,#>GQ
	ld a,(hl)
	inc hl
	ld b,(hl)		; b:a = old
	ld c,a
	ex de,hl		; hl=new, de=ptr+1
	push hl
	or a
	sbc hl,bc
	pop hl
	ret z
	ret c
	ex de,hl
	ld (hl),d
	dec hl
	ld (hl),e
	ret
_do_tick:
	push ix
	push iy
	call tmr
	ld (dt_a),hl
	ld (dt_a0),hl
	ld hl,#0
	ld (_svt),hl
	ld a,(_tick)
	or a
	jr nz,1$
	call _status		; speed 1 or 2 never reaches tick 2
	ld a,#1
	ld (_inrow),a
	ld a,(_rowpre)
	ld b,a
	ld a,(_pdn)
	or b
	jr nz,2$
	call _do_row
	call tsince
	ld de,(_svt)
	or a
	sbc hl,de
	xor a
	call qmax
2$:	xor a
	ld (_rowpre),a
	ld (_pdn),a
	ld hl,(_g_rows)
	inc hl
	ld (_g_rows),hl
	ld a,(_pos)
	ld (_g_pos),a
	ld a,(_row)
	ld (_g_row),a
	call tmr
	ld (dt_a),hl
	jr 3$
1$:	xor a
	ld (_inrow),a
	ld a,(_tick)
	cp #2
	call z,_status
3$:	call _chvis
	ld a,(_gvlast)
	ld b,a
	ld a,(_gvol)
	ld (_gvlast),a
	ld e,a
	sub b
	ld a,#0
	jr nz,4$
	inc a
4$:	ld (dt_gq),a
	ld d,#0
	ld hl,#_LT
	add hl,de
	ld a,(hl)
	ld (_g_gl),a
	ld a,#HRV		; v2.0 global headroom (TL units of 0.375 dB)
	ld (_g_hr),a
7$:	call tsince
	ld a,#1
	call qmax
	call tmr
	ld (dt_a),hl
	ld hl,(_svt)
	ld (dt_s0),hl
	; ---- hw channel loop ----
	ld ix,(_g_chb)
	xor a
	ld (dt_c),a
8$:	ld a,(_nchp)
	ld b,a
	ld a,(dt_c)
	cp b
	jr nc,12$
9$:
	ld a,O_active(ix)
	or O_trig(ix)
	or O_dtick(ix)
	jr z,11$
	ld a,(_tick)
	or a
	jr z,10$
	ld a,(dt_gq)
	or a
	jr z,10$
	ld a,O_quiet(ix)
	or a
	jr nz,11$
10$:	push ix
	call _hw_fast
	pop ix
	ld a,l
	or a
	jr nz,11$
	ld a,(dt_c)
	push ix
	call _chan_tick
	pop ix
11$:	ld de,#O_SZ
	add ix,de
	ld hl,#dt_c
	inc (hl)
	jr 8$
12$:	call _hw_flush
	ld hl,#_hn_pre
	ld b,#24
	xor a
13$:	ld (hl),a
	inc hl
	djnz 13$
	; q3 = timer-a-(svt-s0)
	call tsince
	ld de,(_svt)
	or a
	sbc hl,de
	ld de,(dt_s0)
	add hl,de
	ld a,#3
	call qmax
	call tmr
	ld de,(dt_a0)
	or a
	sbc hl,de
	ld de,(_svt)
	or a
	sbc hl,de
	ld a,#4
	call qmax
	ld hl,(_svt)
	ld a,#5
	call qmax
	xor a
	ld (_inrow),a
	ld hl,(_g_ticks)
	inc hl
	ld (_g_ticks),hl
	ld a,(_speed)
	ld (_g_speed),a
	xor a
	and #3
	add a,#5
	add a,a
	add a,a
	add a,#<GP
	ld l,a
	ld h,#>GP
	inc (hl)
	jr nz,14$
	inc l
	inc (hl)
	jr nz,14$
	inc l
	inc (hl)
	jr nz,14$
	inc l
	inc (hl)
14$:	ld a,(_tick)
	inc a
	ld hl,#_speed
	cp (hl)
	jr c,15$
	xor a
	ld (_tick),a
	call _next_row
	jr 16$
15$:	ld (_tick),a
16$:	pop iy
	pop ix
	ret

; pos past song end: if(!loopf) endf=1; pos = restart<songlen ? restart : 0
wrapsong:
	ld a,(_pos)
	ld l,a
	ld h,#0
	ld de,(_songlen)
	or a
	sbc hl,de
	ret c
	ld a,(_loopf)
	or a
	jr nz,1$
	inc a
	ld (_endf),a
	jr 10$
1$:	ld hl,#0
	ld (_play_secs),hl
	ld (_play_acc),hl
	ld (_play_acc+2),hl
10$:	ld hl,(_restart)
	or a
	sbc hl,de
	ld a,#0
	jr nc,2$
	ld a,(_restart)
2$:	ld (_pos),a
	ret
; hl = patrows[order[pos]]
prows:	ld a,(_pos)
	ld e,a
	ld d,#0
	ld hl,#ORDER
	add hl,de
	ld l,(hl)
	ld h,#0
	add hl,hl
	ld de,#PATROWS
	add hl,de
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	ret
; carry set if row < patrows[order[pos]]
rowok:	call prows
	ex de,hl
	ld a,(_row)
	ld l,a
	ld h,#0
	or a
	sbc hl,de
	ret

_next_row:
	ld a,(_pdelay)
	or a
	jr z,1$
	dec a
	ld (_pdelay),a
	ld a,#1
	ld (_pdn),a
	ret
1$:	ld a,(_row)
	ld l,a
	ld a,(_pos)
	call _vis_set
	ld a,(_jump_pos)
	cp #0xFF
	jr nz,2$
	ld a,(_brk_row+1)
	bit 7,a
	jr nz,8$
	; brk only: pos++
	ld hl,#_pos
	inc (hl)
	xor a
	jr 4$
2$:	; Bxx or E6x jump
	ld (_pos),a
	ld a,#1
4$:	push af
	ld a,(_ejump)
	ld c,a
	xor a
	ld (_ejump),a
	ld a,(_brk_row+1)
	bit 7,a
	ld a,#0
	jr nz,5$
	ld a,(_brk_row)
5$:	ld (_row),a
	push bc
	call wrapsong
	call rowok
	jr c,6$
	xor a
	ld (_row),a
6$:	pop bc
	pop af
	or a
	jr z,7$
	ld a,c
	or a
	jr nz,7$		; E6x pattern loop: not a song loop
	ld a,(_loopf)
	or a
	jr nz,10$
	ld a,(_row)
	ld l,a
	ld a,(_pos)
	call _vis_tst
	jr z,7$
	ld a,#1
	ld (_endf),a
	jr 7$
	; ---- UX change (loop timer): Loop on and a Bxx jump landed on an already played (pos,row)
	; = the song loops back -> restart the elapsed timer at 00:00 so elapsed never exceeds total ----
10$:	ld a,(_row)
	ld l,a
	ld a,(_pos)
	call _vis_tst
	jr z,7$
	ld hl,#0
	ld (_play_secs),hl
	ld (_play_acc),hl
	ld (_play_acc+2),hl
	; ---- end UX change ----
7$:	ld a,#0xFF
	ld (_jump_pos),a
	ld (_brk_row),a
	ld (_brk_row+1),a
	jp _open_pattern
8$:	ld hl,#_row
	inc (hl)
	call rowok
	ret c
	xor a
	ld (_row),a
	ld hl,#_pos
	inc (hl)
	call wrapsong
	; fall into open_pattern
_open_pattern:
	ld a,(_pos)
	ld e,a
	ld d,#0
	ld hl,#ORDER
	add hl,de
	ld e,(hl)		; de = p
	push de
	ld h,#0xC0
	ld l,e
	ld a,(hl)
	ld h,#0xCB
	ld b,(hl)
	call _p2_map_ab
	pop de
	ld hl,#PATSIZE
	add hl,de
	add hl,de
	ld c,(hl)
	inc hl
	ld b,(hl)		; bc = pend
	ld hl,#PATOFF
	add hl,de
	add hl,de
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	ld de,#0x8000
	add hl,de		; hl = ppos
	ld a,(_row)
	or a
	jr z,9$
	ld (op_r),a
1$:	ld a,(_nch)
	or a
	jr z,8$
	ld (op_c),a
2$:	ld a,b
	or c
	jr z,8$
	ld e,(hl)
	inc hl
	dec bc
	ld d,#5
	bit 7,e
	jr nz,4$
	ld e,#0x0F		; unpacked: 4 more bytes
	ld d,#4
4$:	rr e
	jr nc,5$
	ld a,b
	or c
	jr z,5$
	inc hl
	dec bc
5$:	dec d
	jr nz,4$
	ld a,(op_c)
	dec a
	ld (op_c),a
	jr nz,2$
8$:	ld a,(op_r)
	dec a
	ld (op_r),a
	jr nz,1$
9$:	ld (_ppos),hl
	ld (_pend),bc
	ret

; PLAY overlay: status label on row 22
	.area _PLAY
_shuf_lbl::
	ld a,(_shuf)
	or a
	ret z
	ld hl,#s_shuf
	jp vstr
s_shuf:	.ascii " [->]next"
	.db 0

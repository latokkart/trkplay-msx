; shuffle.s - local shuffle autoplay (XPFO-22)
; resident flag _shuf lives in _DATA (preserved across snap by main)
	.module shuffle
	.r800
	.globl vstr,_shuf,_shuf_skip,_shuf_lbl,_shuf_hook,_shuf_resume,_shuf_after,_loopf,_endf,_quit
	.area _DATA
_shuf::	.db 0
s_arm:	.db 0
s_svlp:	.db 0
s_pre:	.db 0
	.area _CODE
; called from play_run loop (PLAY overlay -> resident). A=1 if a skip key ends the song.
_shuf_skip::
	ld a,(_shuf)
	or a
	ret z
	di
	in a,(0xAA)
	and #0xF0
	or #8
	out (0xAA),a
	in a,(0xA9)
	ld c,a			; row 8: bit0 SPACE, bit7 RIGHT (0 = pressed)
	in a,(0xAA)
	and #0xF0
	or #5
	out (0xAA),a
	in a,(0xA9)
	ei
	and #0x80		; row 5 bit7 Z
	ld b,a
	ld a,c
	and #0x81
	cp #0x81
	jr nz,sk_dn
	inc b
	dec b
	jr nz,sk_up
sk_dn:	; a skip key is held
	ld a,(s_arm)
	or a
	ret z
	xor a
	ld (s_arm),a
	inc a
	ld (_endf),a
	ret
sk_up:	ld a,#1
	ld (s_arm),a
	xor a
	ret
; called from song() before play_run: ignore Loop while shuffling
_shuf_pre::
	ld a,#1
	ld (s_pre),a
	ld a,(_loopf)
	ld (s_svlp),a
	ld a,(_shuf)
	or a
	ret z
	xor a
	ld (_loopf),a
	ld (s_arm),a
	ret
; called from song() after cleanup: restore Loop; A = song result (0 played/ESC, 1/2 failed)
; returns A = result; clears shuffle on ESC (play or load)
_shuf_after::
	ld c,a
	ld a,(s_pre)
	or a
	jr z,sa_nr
	xor a
	ld (s_pre),a
	ld a,(s_svlp)
	ld (_loopf),a
sa_nr:
	ld a,(_shuf)
	or a
	ld a,c
	ret z
	inc c
	dec c
	jr nz,sa_fail
	ld a,(_endf)
	or a
	jr nz,sa_keep
	jr sa_off
sa_fail:
	ld a,(_quit)
	or a
	jr z,sa_keep
sa_off:	xor a
	ld (_shuf),a
sa_keep:
	ld a,c
	ret
; FSEL overlay
	.area _FSEL
; fsel key hook: A = key. returns A=1 if a file was chosen (shuffle started), A=2 if not handled, A=0 nothing
_shuf_hook::
	or #0x20
	cp #0x7A		; 'z'
	jr z,sh_z
	ld a,#2
	ret
sh_z:
	call sh_countall
	ld a,b
	or c
	jr nz,sh_z1
	xor a
	ret
sh_z1:
	ld hl,#0x7F10
	ld de,#0x7F11
	ld bc,#124
	ld (hl),#0
	ldir
	ld a,#1
	ld (_shuf),a
	jp sh_pick
; fsel entry: if shuffling, rescan happened already; pick next. A=1 chosen, 0 = show selector
_shuf_resume::
	ld a,(_shuf)
	or a
	ret z
	call sh_pick
	or a
	ret nz
	ld (_shuf),a
	ret
; count all music files -> BC
sh_countall:
	ld bc,#0
	ld hl,#0x8000
	ld de,(0x7F04)
sh_ca:	ld a,d
	or e
	ret z
	ld a,(hl)
	cp #2
	jr c,sh_ca1
	inc bc
sh_ca1:	push de
	ld de,#16
	add hl,de
	pop de
	dec de
	jr sh_ca
; count unplayed music files -> BC
sh_count:
	ld bc,#0
	ld ix,#0
sh_cu:	ld hl,(0x7F04)
	push ix
	pop de
	or a
	sbc hl,de
	ret z
	ret c
	call sh_isunp		; A=1 if entry IX is unplayed music
	or a
	jr z,sh_cu1
	inc bc
sh_cu1:	inc ix
	jr sh_cu
; IX = entry index. A=1 if music file and not played
sh_isunp:
	push ix
	pop hl
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	ld de,#0x8000
	add hl,de
	ld a,(hl)
	cp #2
	jr c,sh_no
	push ix
	pop hl
	ld a,l
	and #7
	ld b,a
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	ld de,#0x7F10
	add hl,de
	ld a,(hl)
	inc b
sh_bt:	rrca
	djnz sh_bt
	jr c,sh_no
	ld a,#1
	ret
sh_no:	xor a
	ret
; mark IX played
sh_mark:
	push ix
	pop hl
	ld a,l
	and #7
	ld b,a
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	ld de,#0x7F10
	add hl,de
	ld a,#1
	inc b
sh_mk:	rlca
	djnz sh_mk
	rrca
	or (hl)
	ld (hl),a
	ret
; random 16-bit -> HL (R register + turboR timer)
sh_rnd:
	ld a,r
	ld l,a
	in a,(0xE6)
	xor l
	ld l,a
	in a,(0xE7)
	ld h,a
	ld a,r
	xor h
	ld h,a
	; mix
	ld a,h
	add a,l
	rlca
	rlca
	xor l
	ld l,a
	ld a,(s_seed)
	add a,l
	add a,#0x3D
	ld (s_seed),a
	xor h
	ld h,a
	ret
s_seed:	.db 0x5A
; pick next random unplayed file. A=1 ok, 0 = no music files
sh_pick:
	push ix
	call sh_pick0
	pop ix
	ret
sh_pick0:
	call sh_count
	ld a,b
	or c
	jr nz,sp_go
	call sh_countall
	ld a,b
	or c
	ret z
	push bc
	ld hl,#0x7F10
	ld de,#0x7F11
	ld bc,#124
	ld (hl),#0
	ldir
	pop bc
sp_go:
	push bc
	call sh_rnd
	pop bc
	; HL = HL mod BC  (BC>=1)
	ld a,b
	or c
	ret z
	xor a
	ld d,a
	ld e,a
	ld a,#16
sp_dv:	add hl,hl
	rl e
	rl d
	push hl
	ld h,d
	ld l,e
	or a
	sbc hl,bc
	jr c,sp_dn
	ld d,h
	ld e,l
	pop hl
	inc hl
	jr sp_dn2
sp_dn:	pop hl
sp_dn2:	dec a
	jr nz,sp_dv
	ex de,hl			; remainder
	; HL = remainder = k
	ld b,h
	ld c,l
	ld ix,#0
sp_wk:	push bc
	call sh_isunp
	pop bc
	or a
	jr z,sp_nx
	ld a,b
	or c
	jr z,sp_fnd
	dec bc
sp_nx:	inc ix
	jr sp_wk
sp_fnd:
	call sh_mark
	push ix
	pop hl
	ld (0x7F00),hl		; cursor on the played file
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	ld de,#0x8001
	add hl,de
	ld de,#0xC8C0
	ld bc,#13
	ldir
	xor a
	ld (0xC8BF),a
	ld a,#1
	ret


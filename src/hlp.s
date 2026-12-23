; hlp.s - shared OPL4 helpers (tmr, div16, ow, wbw), v2.0: software mixer removed
	.module hlp
	.r800
	.include "opl.inc"
	.globl _mul16
	.area _PLAY
; HL = timer (A clobbered)
; WFIX: inside memory-access mode use fixed delays (>= 4 us, > 88 OPL4 master clocks) instead of busy polls
OWM = ow
WBM = wbw
owf:	ld a,d
	out (0x7E),a
	call fdly
	ld a,e
	out (0x7F),a
fdly:	push bc
	ld b,#10
fd1:	djnz fd1
	pop bc
	ret
tmr:	in a,(0xE7)
	ld h,a
	in a,(0xE6)
	ld l,a
	in a,(0xE7)
	cp h
	jr nz,tmr
	ret

; HL = HL / DE (unsigned 16/16), DE!=0. clobbers A,BC
div16:	ld b,h
	ld c,l
	ld hl,#0
	ld a,#16
dv1:	sla c
	rl b
	adc hl,hl
	sbc hl,de
	jr nc,dv2
	add hl,de
	jr dv3
dv2:	inc c
dv3:	dec a
	jr nz,dv1
	ld h,b
	ld l,c
	ret

; ow: write OPL4 wave reg D = value E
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

; uint32_t mul16(uint16_t a, uint16_t b) __sdcccall(0)  -- R800 MULUW HL,BC -> DE:HL
_mul16::
	ld hl,#2
	add hl,sp
	ld c,(hl)
	inc hl
	ld b,(hl)
	inc hl
	ld a,(hl)
	inc hl
	ld h,(hl)
	ld l,a
	.db 0xED,0xC3
	ret

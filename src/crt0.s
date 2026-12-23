	.module crt0
	.globl _main, _print_req
	.globl l__DATA, s__DATA, l__INITIALIZER, s__INITIALIZED, s__INITIALIZER
	.area _HEADER (ABS)
	.org 0x0100
	.include "safe.inc"
	.if SIMTOP
	ld sp,#SIMTOP	; test build: pretend TPA top is SIMTOP; paint stack area to measure depth
	ld hl,#0xC920
	ld bc,#SIMTOP-0xC920-8
5$:	ld (hl),#0xA5
	inc hl
	dec bc
	ld a,b
	or c
	jr nz,5$
	.else
	ld sp,(0x0006)
	.endif
	ld a,(0xFCC1)	; Z80-safe turboR check before any R800 opcode
	ld hl,#0x002D	; MSXVER (0=MSX1, 1=MSX2, 2=MSX2+, 3=MSX turboR)
	call 0x000C	; RDSLT
	ei
	cp #3
	jr nc,4$
	call _print_req
	jr 6$
4$:	ld hl,#s__DATA
	ld bc,#l__DATA
	ld a,b
	or c
	jr z,1$
2$:	ld (hl),#0
	inc hl
	dec bc
	ld a,b
	or c
	jr nz,2$
1$:	ld bc,#l__INITIALIZER
	ld a,b
	or c
	jr z,3$
	ld de,#s__INITIALIZED
	ld hl,#s__INITIALIZER
	ldir
3$:	call _main
6$:	ld b,#0
	ld c,#0x62	; DOS2 _TERM (error code 0); DOS1 ignores it and falls through
	call 5
	ld c,#0
	jp 5
	.area _HOME
	.area _CODE
_print_req:
	ld de,#_msg_req
	ld c,#0x09	; BDOS _STROUT ($-terminated)
	jp 5
_msg_req:
	.ascii "MSX turboR and OPL4 required!"
	.db 13, 10, 36
	.area _INITIALIZER
	.area _GSINIT
	.area _GSFINAL
	.area _DATA
	.area _INITIALIZED
	.area _BSEG
	.area _BSS
	.area _HEAP
	.area _LOAD

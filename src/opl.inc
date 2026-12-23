; opl.inc - OPL4 wave port access with busy waits (SAFE=1: also wait after every write, LD after headers)
	.include "safe.inc"
	.globl _g_tob,_g_tol
	; all status waits time out (real HW must never hang on a stuck/missing OPL4 status)
	.macro WBUSY ?l,?p,?d
	in a,(0xC4)
	rra
	jr nc,d
	push bc
	ld b,#0
l:	in a,(0xC4)
	rra
	jr nc,p
	djnz l
	push hl
	ld hl,(_g_tob)
	inc hl
	ld (_g_tob),hl
	pop hl
p:	pop bc
d:
	.endm
	.macro WLDM m,?l,?d
	push bc
	ld bc,#0x0004
l:	in a,(0xC4)
	and #m
	jr z,d
	djnz l
	dec c
	jr nz,l
	push hl
	ld hl,(_g_tol)
	inc hl
	ld (_g_tol),hl
	pop hl
d:	pop bc
	.endm
	.macro WLD
	WLDM 3
	.endm
	.ifndef SAFEW
SAFEW = SAFE
	.endif
	.macro WAFTER
	.if SAFEW
	push af
	WBUSY
	pop af
	.endif
	.endm
	.macro WLDAFTER
	push af
	WLD
	pop af
	.endm

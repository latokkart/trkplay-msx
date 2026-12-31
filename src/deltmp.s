	.module deltmp
	.r800
; Delete leftover network temp files TRKNET.MOD/.S3M/.XM. Ignore errors.
; Lives in LOAD page 0 so it stays visible when page 1 holds an overlay.
	.area _FSEL
	.globl _del_temps,_bdos
del_regs:	.ds 8
_del_temps::
	ld hl,#del_mod
	call del_one
	ld hl,#del_s3m
	call del_one
	ld hl,#del_xm
	call del_one
	ret
del_one:
	ld (del_regs+2),hl
	ld hl,#del_regs
	push hl
	ld hl,#0x004D
	push hl
	call _bdos
	pop hl
	pop hl
	ret
del_mod:	.ascii "TRKNET.MOD"
	.db 0
del_s3m:	.ascii "TRKNET.S3M"
	.db 0
del_xm:	.ascii "TRKNET.XM"
	.db 0

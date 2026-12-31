	.module unapi
	.r800
	.globl _unapi_tramp, _unapi_tramp_end, _maptab
	.area _FSEL

U_BASE   = 0xC000
U_SPEC   = 0xC200	; "TCP/IP\0" (8 bytes)
U_OK     = 0xC208	; 0 or 1
U_SEG    = 0xC209	; 0xFF if ROM/page3, else RAM seg (IYl)
U_SLOT   = 0xC20A	; slot (IYh)
U_ADDR   = 0xC20B	; 2 bytes: entry point (IX)
U_HELPER = 0xC20D	; 2 bytes: RAM helper jump table in page 3
U_FSSEG  = 0xC20F	; fs_seg to restore in page 1
U_ORIGP1 = 0xC210	; orig_p1 to map in page 1 during EXTBIO/UNAPI
U_REGS   = 0xC212	; 7 bytes: a, b, c, d, e, h, l
U_NAME   = 0xC220	; 48 bytes: UNAPI implementation name string

_unapi_tramp:
	; 0xC000: u_disc() -> uint8_t (L=0/1)
	jp	U_BASE + (u_disc - _unapi_tramp)
	; 0xC003: u_call() -> uint8_t (L=A err code)
	jp	U_BASE + (u_call - _unapi_tramp)
	; 0xC006: u_rdstr() -> copies zero-term string from HL=u_regs.hl to U_NAME
	jp	U_BASE + (u_rdstr - _unapi_tramp)

set_p1:
	ld	hl,(_maptab)
	ld	de,#0x1E
	add	hl,de
	jp	(hl)

call_ix:
	jp	(ix)

u_disc:
	push	ix
	push	iy
	ld	a,(U_ORIGP1)
	call	U_BASE + (set_p1 - _unapi_tramp)
	ld	hl,#U_SPEC
	ld	de,#0xF847
	ld	bc,#7
	ldir
	xor	a
	ld	b,a
	ld	de,#0x2222
	call	0xFFCA
	ei
	ld	a,b
	or	a
	jr	z,disc_none
	ld	a,#1
	ld	de,#0x2222
	call	0xFFCA
	ei
	ld	(U_SLOT),a
	ld	a,b
	ld	(U_SEG),a
	ld	(U_ADDR),hl
	ld	a,h
	cp	#0xC0
	jr	nc,disc_ok
	ld	a,b
	cp	#0xFF
	jr	z,disc_ok
	ld	a,#0xFF
	ld	de,#0x2222
	ld	hl,#0
	call	0xFFCA
	ei
	ld	(U_HELPER),hl
	ld	a,h
	or	l
	jr	z,disc_none
disc_ok:
	ld	a,#1
	jr	disc_ret
disc_none:
	xor	a
disc_ret:
	ld	(U_OK),a
	push	af
	ld	a,(U_FSSEG)
	call	U_BASE + (set_p1 - _unapi_tramp)
	pop	af
	ld	l,a
	ld	h,#0
	pop	iy
	pop	ix
	ret

u_call:
	push	ix
	push	iy
	ld	a,(U_ORIGP1)
	call	U_BASE + (set_p1 - _unapi_tramp)
	ld	ix,(U_ADDR)
	ld	iy,(U_SEG)
	ld	a,(U_ADDR+1)
	cp	#0xC0
	jr	nc,uc_p3
	ld	a,(U_SEG)
	cp	#0xFF
	jr	z,uc_rom
	ld	hl,(U_HELPER)
	ld	(U_BASE + (uc_ram_op - _unapi_tramp) + 1),hl
	call	U_BASE + (load_regs - _unapi_tramp)
uc_ram_op:
	call	0x0000
	ei
	jr	uc_done
uc_p3:
	call	U_BASE + (load_regs - _unapi_tramp)
	call	U_BASE + (call_ix - _unapi_tramp)
	jr	uc_done
uc_rom:
	call	U_BASE + (load_regs - _unapi_tramp)
	call	0x001C
	ei
uc_done:
	ld	(U_REGS+0),a
	ld	a,b
	ld	(U_REGS+1),a
	ld	a,c
	ld	(U_REGS+2),a
	ld	a,d
	ld	(U_REGS+3),a
	ld	a,e
	ld	(U_REGS+4),a
	ld	a,h
	ld	(U_REGS+5),a
	ld	a,l
	ld	(U_REGS+6),a
	ld	a,(U_FSSEG)
	call	U_BASE + (set_p1 - _unapi_tramp)
	ld	a,(U_REGS+0)
	ld	l,a
	ld	h,#0
	pop	iy
	pop	ix
	ret

load_regs:
	ld	a,(U_REGS+1)
	ld	b,a
	ld	a,(U_REGS+2)
	ld	c,a
	ld	a,(U_REGS+3)
	ld	d,a
	ld	a,(U_REGS+4)
	ld	e,a
	ld	a,(U_REGS+5)
	ld	h,a
	ld	a,(U_REGS+6)
	ld	l,a
	ld	a,(U_REGS+0)
	ret

u_rdstr:
	push	ix
	push	iy
	ld	a,(U_ORIGP1)
	call	U_BASE + (set_p1 - _unapi_tramp)
	ld	hl,(U_HELPER)
	inc	hl
	inc	hl
	inc	hl
	ld	(U_BASE + (rd_ram_op - _unapi_tramp) + 1),hl
	ld	a,(U_REGS+5)
	ld	h,a
	ld	a,(U_REGS+6)
	ld	l,a
	ld	de,#U_NAME
	ld	c,#47
rd_lp:
	push	bc
	push	de
	push	hl
	ld	a,(U_ADDR+1)
	cp	#0xC0
	jr	nc,rd_p3
	ld	a,(U_SEG)
	cp	#0xFF
	jr	z,rd_rom
	ld	b,a
	ld	a,(U_SLOT)
rd_ram_op:
	call	0x0000
	jr	rd_got
rd_rom:
	ld	a,(U_SLOT)
	call	0x000C
	ei
	jr	rd_got
rd_p3:
	ld	a,(hl)
rd_got:
	pop	hl
	pop	de
	pop	bc
	ld	(de),a
	or	a
	jr	z,rd_end
	inc	hl
	inc	de
	dec	c
	jr	nz,rd_lp
	xor	a
	ld	(de),a
rd_end:
	ld	a,(U_FSSEG)
	call	U_BASE + (set_p1 - _unapi_tramp)
	pop	iy
	pop	ix
	ret

_unapi_tramp_end:

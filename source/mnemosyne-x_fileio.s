; ----------------------------------------------------------------
;	mnemosyne-x_fileio.s
; ----------------------------------------------------------------
;	261214 - DamnedAngel
; ----------------------------------------------------------------
;	File transfers to and from the payload of an active logical
;	segment, wherever its physical segment is.
;
;	Optional module: link it only if _mnemo_readFile or
;	_mnemo_writeFile is used. Nothing else in MnemoSyne-X depends
;	on it, so a program that does not link it does not pay for it.
;
;	It has its own copy of the handler and of the page
;	configurations, so it does not disturb the variables of a
;	routine of the library that is in progress.
; ----------------------------------------------------------------

.include "mnemosyne-x_h.s"
.include "mnemosyne-x_internal_h.s"
.include "mnemosyne-x_fileio_h.s"
.include "MSX/BIOS/msxbios.s"

.EOF					.equ	0xC7		; MSX-DOS2: end of file

.ifne MNEMO_DISK_HOOK
.globl		stdDiskBegin
.globl		stdDiskEnd
.endif
.globl		segTableSegment
.globl		afterSegTable

.ifeq MNEMO_PRIMARY_MAPPER_ONLY
.globl		bufferSegment
.globl		primaryMapperSlot
.globl		usePrimaryMapperOnly
.endif

;   ==================================
;   ========== CODE SEGMENT ==========
;   ==================================
	.area _CODE

; ----------------------------------------------------------------
;	- Reads a file into the payload of an active logical segment
;	  (see mnemosyne-x_fileio_h.s)
; ----------------------------------------------------------------
_mnemo_readFile::
	ld		c, #BDOS_READ
	jr		fio_transfer

; ----------------------------------------------------------------
;	- Writes the payload of an active logical segment to a file
;	  (see mnemosyne-x_fileio_h.s)
; ----------------------------------------------------------------
_mnemo_writeFile::
	ld		c, #BDOS_WRITE

fio_transfer:
	ld		b, a
	ld		(#fio_func), bc			; function, file handle
	ex		de, hl					; HL -> handler
	ld		de, #fio_handler		; copied before any page is switched
	ld		bc, #MNEMO_LOGSEGHOFFSET_PSEGHANDLER + 2
	ldir
	pop		hl						; return address
	pop		de						; offset
	pop		bc						; count
	push	hl						; stack arguments removed
	ld		(#fio_offset), de
	push	ix
	__MNEMO_PUSH_IY

	; offset must be inside the payload; the count is capped to its end
	ld		hl, #MNEMO_SEGPAYLOAD_SIZE
	or		a
	sbc		hl, de					; HL = bytes from offset to the end
	ld		a, #MNEMO_ERROR_BADOFFSET
	jp c,	fio_end
	jp z,	fio_end
	sbc		hl, bc					; (carry is reset)
	jr nc,	fio_countOk
	add		hl, bc
	ld		b, h
	ld		c, l
fio_countOk:
	ld		(#fio_count), bc

	; save the AUX and MAIN pages
	call	_mnemo_getAuxPage
	ld		(#fio_auxSave), de
	call	_mnemo_getMainPage
	ld		(#fio_mainSave), de

	; the handler must hold an active segment
	ld		hl, #segTableSegment
	call	_mnemo_switchAuxPage
	call	fio_checkHandler
	ld		a, #MNEMO_ERROR_SEGNOTACTIVE
	ld		hl, #0
	jp c,	fio_restoreAux

	; map the segment in MAIN
	ld		hl, #fio_handler
	call	_mnemo_switchMainPage
	ld		hl, (#fio_offset)
	ld		de, #MNEMO_MAIN_SEGPAYLOAD
	add		hl, de
	ld		(#fio_mainAddr), hl

.ifeq MNEMO_PRIMARY_MAPPER_ONLY
	; MSX-DOS cannot access a secondary mapper: in that case the
	; data goes through the buffer segment (in the primary mapper)
	xor		a
	ld		(#fio_viaBuffer), a
	ld		a, (#usePrimaryMapperOnly)
	or		a
	jr nz,	fio_direct
	ld		a, (#fio_mapperSlot)
	and		#~(MNEMO_ALLOC_MASK + MNEMO_FLUSH)
	ld		hl, #primaryMapperSlot
	sub		(hl)
	jr z,	fio_direct

	ld		(#fio_viaBuffer), a		; (non-zero)
	ld		hl, #bufferSegment
	call	_mnemo_switchAuxPage
	ld		a, (#fio_func)
	cp		#BDOS_WRITE
	jr nz,	fio_toBuffer
	ld		bc, (#fio_count)
	ld		a, b
	or		c
	jr z,	fio_toBuffer
	ld		hl, (#fio_mainAddr)
	ld		de, #MNEMO_AUX_SEGPAYLOAD
	ldir
fio_toBuffer:
	ld		de, #MNEMO_AUX_SEGPAYLOAD
	jr		fio_dos
.endif

fio_direct:
	ld		de, (#fio_mainAddr)

fio_dos:
.ifne MNEMO_DISK_HOOK
	call	stdDiskBegin
.endif
	ld		hl, (#fio_count)
	ld		bc, (#fio_func)
	call	BDOS_SYSCAL				; A = error, HL = bytes
.ifne MNEMO_DISK_HOOK
	call	stdDiskEnd
.endif
	ld		c, a
	ld		a, (#fio_func)
	cp		#BDOS_WRITE
	ld		a, c
	jr z,	fio_written

	; read: the end of the file is not an error
	or		a
	jr z,	fio_read
	cp		#.EOF
	ld		a, #MNEMO_ERROR_SEGREADFAIL
	jr nz,	fio_restoreMain
	ld		hl, #0					; nothing was read

fio_read:
.ifeq MNEMO_PRIMARY_MAPPER_ONLY
	; copy from the buffer to the segment
	ld		a, (#fio_viaBuffer)
	or		a
	jr z,	fio_success
	ld		a, h
	or		l
	jr z,	fio_success
	push	hl
	ld		b, h
	ld		c, l
	ld		hl, #MNEMO_AUX_SEGPAYLOAD
	ld		de, (#fio_mainAddr)
	ldir
	pop		hl
.endif

fio_success:
	xor		a
	jr		fio_restoreMain

fio_written:
	or		a
	jr z,	fio_restoreMain
	ld		a, #MNEMO_ERROR_SEGWRITEFAIL

	; A = error code, HL = bytes transferred
fio_restoreMain:
	push	af
	push	hl
	ld		hl, #fio_mainSave
	call	_mnemo_switchMainPage
	pop		hl
	pop		af

fio_restoreAux:
	push	af
	push	hl
	ld		hl, #fio_auxSave
	call	_mnemo_switchAuxPage
	pop		de						; DE = bytes transferred
	pop		af

	; A = error code, DE = bytes transferred (if A = 0)
fio_end:
	or		a
	jr z,	fio_return
	ld		e, a
	ld		d, #0xFF				; DE = 0xFF00 + error
fio_return:
	__MNEMO_POP_IY
	pop		ix
	ret

; ----------------------------------------------------------------
;	- Checks that the copied handler holds an active segment
;	  (the Segment Table must be in the AUX page).
;	  Same conditions as the release routines of mnemosyne-x.s:
;	  keep both in step.
; ----------------------------------------------------------------
; OUTPUTS:
;	- Carry set: it does not
;
; CHANGES:
;   - AF, C, DE, HL
; ----------------------------------------------------------------
fio_checkHandler:
	; pSegHandler: even and inside the segment table
	ld		hl, (#fio_pSegHandler)
	bit		0, l
	jr nz,	fio_checkHandler_fail
	ld		de, #MNEMO_AUX_SWAP_PAGE_ADDR
	or		a
	sbc		hl, de
	jr c,	fio_checkHandler_fail
	add		hl, de
	ld		de, (#afterSegTable)
	or		a
	sbc		hl, de
	jr nc,	fio_checkHandler_fail
	add		hl, de

	; same segment number, active, same slot
	ld		a, (#fio_segNumber)
	cp		(hl)
	jr nz,	fio_checkHandler_fail
	inc		hl
	ld		a, (hl)
	ld		c, a
	and		#MNEMO_ALLOC_MASK
	cp		#MNEMO_ALLOC_INUSE
	jr nz,	fio_checkHandler_fail
	ld		a, c
	and		#MNEMO_SLOTID_MASK
	ld		e, a
	ld		a, (#fio_mapperSlot)
	and		#MNEMO_SLOTID_MASK
	cp		e
	jr nz,	fio_checkHandler_fail
	or		a						; carry reset
	ret

fio_checkHandler_fail:
	scf
	ret

;   ==================================
;   ========== DATA SEGMENT ==========
;   ==================================
	.area _DATA

fio_func:			.ds 1			; BDOS function
fio_fileHandle:		.ds 1
fio_offset:			.ds 2
fio_count:			.ds 2
fio_mainAddr:		.ds 2
.ifeq MNEMO_PRIMARY_MAPPER_ONLY
fio_viaBuffer:		.ds 1
.endif
fio_auxSave:		.ds 2
fio_mainSave:		.ds 2

fio_handler:						; copy of the Logical Segment Handler
fio_segNumber:		.ds 1
fio_mapperSlot:		.ds 1
fio_pSegHandler:	.ds 2

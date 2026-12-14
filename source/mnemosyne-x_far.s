; ----------------------------------------------------------------
;	mnemosyne-x_far.s
; ----------------------------------------------------------------
;	261214 - DamnedAngel
; ----------------------------------------------------------------
;	MnemoSyne-X: a virtual memory system for MSX.
;	Optional module: far calls to code in logical segments.
;	Link it only if the application uses them. MDO applications
;	link mnemosyne-x_far_mdo.s instead.
;
;	The module, the far handlers and the CPU stack must be outside
;	0x4000-0xBFFF. Not to be called from interrupt handlers or from
;	load and save hooks.
; ----------------------------------------------------------------

.include "mnemosyne-x_far_h.s"

; declared here, not through mnemosyne-x_h.s, so the hooked version does
; not reference the direct routines
.ifndef MNEMO_FAR_HOOKS
.globl _mnemo_activateLogSeg
.globl _mnemo_getMainPage
.globl _mnemo_getAuxPage
.globl _mnemo_switchMainPage
.globl _mnemo_switchAuxPage
.endif

; far_flags
FAR_F_RESTORE						= 0x01
FAR_F_ALT							= 0x02

; routine of the library: direct, or through the hook of the MDO
.macro	__FAR_CALL name
.ifdef MNEMO_FAR_HOOKS
	call	name'_hook
.else
	call	name
.endif
.endm

.macro	__FAR_LDBC name
.ifdef MNEMO_FAR_HOOKS
	ld		bc, #name'_hook
.else
	ld		bc, #name
.endif
.endm

; jumps if the address in far_target is in the AUX page
.macro	__FAR_JP_IF_AUX label
	ld		a, (#far_target + 1)
	rlca							; C = page 2
.ifeq MNEMO_MAIN_SWAP_PAGE - 2
	jp nc,	label
.else
	jp c,	label
.endif
.endm


	.area _CODE

; ----------------------------------------------------------------
;	- Entries of the dispatcher
; ----------------------------------------------------------------
; Called by the stubs, followed by inline data:
;	.dw		far handler
;	.dw		target address
;	.dw		fail routine
;
; mnemo_far:	C contract: A, DE, HL, the stack arguments, IX and the
;				return values are preserved; BC and flags are not; IY
;				only if MNEMO_PRESERVE_IY = 1
; mnemo_farAlt:	preserves everything
; ----------------------------------------------------------------
.ifne MNEMO_FAR_PRESERVE_ALL
mnemo_farAlt::
	call	far_saveExtras
	ld		c, #FAR_F_ALT
	jr		far_enter

.ifne MNEMO_FAR_SAME_PAGE_SUPPORT
mnemo_farAltRestore::
	call	far_saveExtras
	ld		c, #FAR_F_ALT + FAR_F_RESTORE
	jr		far_enter
.endif
.endif

.ifne MNEMO_FAR_SAME_PAGE_SUPPORT
mnemo_farRestore::
	ld		c, #FAR_F_RESTORE
	jr		far_enter
.endif

mnemo_far::
	ld		c, #0

far_enter:
	ld		(#far_argHL), hl
	pop		hl						; inline data; SP = caller's return address
	push	af
	push	de
	ld		a, c
	ld		(#far_flags), a
	ld		de, #far_handler
	ld		bc, #6
	ldir							; far_handler, far_target, far_fail

	; ------------------------------------------------------------
	; active? pSegHandler points into the Segment Table (AUX page)
	ld		hl, (#far_handler)
	inc		hl
	inc		hl
	inc		hl
	ld		a, (hl)
	and		#0xc0
	cp		#>MNEMO_AUX_SWAP_PAGE_ADDR
	jp nz,	far_activate

far_ready:
	; the segment is active. SP: DE, AF, caller's return address
.ifne MNEMO_FAR_SAME_PAGE_SUPPORT
	ld		a, (#far_flags)
	and		#FAR_F_RESTORE
	jp nz,	far_restore
	ld		hl, #5
	add		hl, sp
	ld		a, (#far_target + 1)
	xor		(hl)
	and		#0xc0
	jp z,	far_restore				; the caller is in the target page
.endif

far_map:
	call	far_mapTarget

far_go:
	; jumps to far_target with the registers of the caller
.ifne MNEMO_FAR_PRESERVE_ALL
	ld		a, (#far_flags)
	and		#FAR_F_ALT
	call nz,	far_restoreExtras
.endif
	pop		de
	pop		af
	ld		hl, (#far_target)
	push	hl
	ld		hl, (#far_argHL)
	ret


; maps the segment of far_handler into the page of far_target
far_mapTarget:
	__FAR_JP_IF_AUX far_mapTargetAux
	ld		hl, (#far_handler)

; HL: pointer to segment handler
far_switchMain:
	__FAR_LDBC _mnemo_switchMainPage
	jr		far_switch

far_mapTargetAux:
	ld		hl, (#far_handler)

; HL: pointer to segment handler
far_switchAux:
	__FAR_LDBC _mnemo_switchAuxPage

; calls BC preserving IX and the interrupt state (a slot change disables them)
far_switch:
	ld		a, i
	jp pe,	far_switch_iffRead
	ld		a, i					; the 1st read may be wrong if interrupted
far_switch_iffRead:
	push	af
	push	ix
	call	far_callBC
	pop		ix
	pop		af
	ret po
	ei
	ret

far_callBC:
	push	bc
	ret


; ----------------------------------------------------------------
;	- Inactive segment: activate it, keeping the MAIN page
; ----------------------------------------------------------------
far_activate:
	__FAR_CALL _mnemo_getMainPage
	ld		(#far_prevMain), de

	ld		a, i
	jp pe,	far_activate_iffRead
	ld		a, i
far_activate_iffRead:
	push	af
	ld		hl, (#far_handler)
	__FAR_CALL _mnemo_activateLogSeg
	ld		(#far_result), a
	ld		hl, #far_prevMain
	call	far_switchMain
	pop		af
	jp po,	far_activate_di
	ei
	jr		far_activate_iffDone
far_activate_di:
	di
far_activate_iffDone:

	ld		a, (#far_result)
	bit		MNEMO_ERROR_BIT, a
	jp z,	far_ready

; A: error code. Runs the fail routine instead of the target
far_failed:
	ld		b, a
	ld		a, (#far_error)
	or		a
	jr nz,	far_failed_keepFirst
	ld		a, b
	ld		(#far_error), a
far_failed_keepFirst:
	ld		hl, (#far_fail)
	ld		(#far_target), hl
	jr		far_go


.ifne MNEMO_FAR_SAME_PAGE_SUPPORT
; ----------------------------------------------------------------
;	- The previous segment of the target page must be restored
; ----------------------------------------------------------------
far_restore:
	__FAR_JP_IF_AUX far_restore_getAux
	__FAR_CALL _mnemo_getMainPage
	jr		far_restore_compare
far_restore_getAux:
	__FAR_CALL _mnemo_getAuxPage
far_restore_compare:
	; DE = current mapping of the target page
	ld		hl, (#far_handler)
	ld		a, (hl)
	cp		e
	jr nz,	far_restore_save
	inc		hl
	ld		a, (hl)
	xor		d
	and		#MNEMO_SLOTID_MASK
	jp z,	far_go					; already mapped: nothing to restore

far_restore_save:
	; push the current mapping and the caller's return address into
	; the side stack
	ld		hl, (#far_sp)
	ld		bc, #far_stackEnd
	or		a
	sbc		hl, bc
	add		hl, bc
	jr nz,	far_restore_room
	ld		a, #MNEMO_ERROR_FARSTACKOVERFLOW
	jr		far_failed
far_restore_room:
	ld		(hl), e
	inc		hl
	ld		(hl), d
	inc		hl
	ex		de, hl
	ld		hl, #4
	add		hl, sp
	ld		bc, #2
	ldir
	ld		(#far_sp), de

	; the target returns to the trampoline of its page
	__FAR_JP_IF_AUX far_restore_aux
	ld		de, #far_retMain
.ifne MNEMO_FAR_PRESERVE_ALL
	ld		a, (#far_flags)
	and		#FAR_F_ALT
	jr z,	far_restore_patch
	ld		de, #far_retAltMain
.endif
	jr		far_restore_patch
far_restore_aux:
	ld		de, #far_retAux
.ifne MNEMO_FAR_PRESERVE_ALL
	ld		a, (#far_flags)
	and		#FAR_F_ALT
	jr z,	far_restore_patch
	ld		de, #far_retAltAux
.endif
far_restore_patch:
	dec		hl
	ld		(hl), d
	dec		hl
	ld		(hl), e
	jp		far_map


; ----------------------------------------------------------------
;	- Return from the target: restore the previous segment
; ----------------------------------------------------------------
.ifne MNEMO_FAR_PRESERVE_ALL
far_retAltMain:
	call	far_saveExtras
	push	hl						; room for the return address
	push	hl
	push	de
	push	af
	ld		a, #FAR_F_ALT
	__FAR_LDBC _mnemo_switchMainPage
	jr		far_return

far_retAltAux:
	call	far_saveExtras
	push	hl
	push	hl
	push	de
	push	af
	ld		a, #FAR_F_ALT
	__FAR_LDBC _mnemo_switchAuxPage
	jr		far_return
.endif

far_retMain:
	push	hl						; room for the return address
	push	hl
	push	de
	push	af
	xor		a
	__FAR_LDBC _mnemo_switchMainPage
	jr		far_return

far_retAux:
	push	hl
	push	hl
	push	de
	push	af
	xor		a
	__FAR_LDBC _mnemo_switchAuxPage

; A: far_flags; BC: switch routine
far_return:
	ld		(#far_flags), a
	push	bc
	ld		hl, #8
	add		hl, sp
	ex		de, hl					; DE = room for the return address
	ld		hl, (#far_sp)
	dec		hl
	dec		hl
	ld		bc, #2
	ldir
	dec		hl
	dec		hl
	dec		hl
	dec		hl
	ld		(#far_sp), hl			; HL = saved mapping
	pop		bc
	call	far_switch
.ifne MNEMO_FAR_PRESERVE_ALL
	ld		a, (#far_flags)
	and		#FAR_F_ALT
	call nz,	far_restoreExtras
.endif
	pop		af
	pop		de
	pop		hl
	ret
.endif


.ifne MNEMO_FAR_PRESERVE_ALL
; ----------------------------------------------------------------
;	- Registers that only mnemo_farAlt preserves
; ----------------------------------------------------------------
far_saveExtras:						; changes nothing
	ld		(#far_xBC), bc
	ld		(#far_xIY), iy
	exx
	ld		(#far_xBC2), bc
	ld		(#far_xDE2), de
	ld		(#far_xHL2), hl
	exx
	ex		af, af'
	push	af
	ex		af, af'
	ex		(sp), hl
	ld		(#far_xAF2), hl
	pop		hl
	ret

far_restoreExtras:					; changes HL
	exx
	ld		bc, (#far_xBC2)
	ld		de, (#far_xDE2)
	ld		hl, (#far_xHL2)
	exx
	ld		hl, (#far_xAF2)
	push	hl
	ex		af, af'
	pop		af
	ex		af, af'
	ld		bc, (#far_xBC)
	ld		iy, (#far_xIY)
	ret
.endif


; ----------------------------------------------------------------
;	- Get and clear the error of the far calls
; ----------------------------------------------------------------
; OUTPUTS:
;	- A: 0 = no far call failed since the last read, or else the
;		 error of the first one that did
; CHANGES:
;	- HL
; ----------------------------------------------------------------
_mnemo_getError::
	ld		hl, #far_error
	ld		a, (hl)
	ld		(hl), #0
	ret

; ----------------------------------------------------------------
;	- Empty the side stack
; ----------------------------------------------------------------
; After an abort that skipped the returns of restoring far calls.
; The pages are not restored.
; CHANGES:
;	- HL
; ----------------------------------------------------------------
_mnemo_farStackReset::
.ifne MNEMO_FAR_SAME_PAGE_SUPPORT
	ld		hl, #far_stack
	ld		(#far_sp), hl
.endif
	ret

; fail routine of an ASM stub without arguments on the stack
mnemo_farNop::
	ret


; initialized variables, in _CODE so they are loaded with the program
far_error:			.db 0
.ifne MNEMO_FAR_SAME_PAGE_SUPPORT
far_sp:				.dw far_stack
.endif


; ----------------------------------------------------------------
;	======================
;	===== DATA SEGMENT ===
;	======================
; ----------------------------------------------------------------
	.area _DATA

far_handler:		.ds 2
far_target:			.ds 2
far_fail:			.ds 2
far_argHL:			.ds 2
far_flags:			.ds 1
far_result:			.ds 1
far_prevMain:		.ds 2

.ifne MNEMO_FAR_PRESERVE_ALL
far_xBC:			.ds 2
far_xIY:			.ds 2
far_xBC2:			.ds 2
far_xDE2:			.ds 2
far_xHL2:			.ds 2
far_xAF2:			.ds 2
.endif

.ifne MNEMO_FAR_SAME_PAGE_SUPPORT
; per level: previous mapping (2) and caller's return address (2)
far_stack:			.ds 4 * MNEMO_FAR_STACK_DEPTH
far_stackEnd:
.endif

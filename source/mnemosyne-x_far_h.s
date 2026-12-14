; ----------------------------------------------------------------
;	mnemosyne-x_far_h.s
; ----------------------------------------------------------------
;	261214 - DamnedAngel
; ----------------------------------------------------------------
;	MnemoSyne-X: a virtual memory system for MSX.
;	ASM headers of the far calls (optional module).
;
;	The configurations are MNEMO_FAR_SAME_PAGE_SUPPORT,
;	MNEMO_FAR_PRESERVE_ALL and MNEMO_FAR_STACK_DEPTH, in
;	mnemosyne-x_config_h.s.
; ----------------------------------------------------------------

.include "mnemosyne-x_general_h.s"

; defaults, for a configuration file without them
.ifndef MNEMO_FAR_SAME_PAGE_SUPPORT
MNEMO_FAR_SAME_PAGE_SUPPORT			= 1
.endif
.ifndef MNEMO_FAR_PRESERVE_ALL
MNEMO_FAR_PRESERVE_ALL				= 0
.endif
.ifndef MNEMO_FAR_STACK_DEPTH
MNEMO_FAR_STACK_DEPTH				= 8
.endif


.globl mnemo_far
.ifne MNEMO_FAR_SAME_PAGE_SUPPORT
.globl mnemo_farRestore
.endif
.ifne MNEMO_FAR_PRESERVE_ALL
.globl mnemo_farAlt
.ifne MNEMO_FAR_SAME_PAGE_SUPPORT
.globl mnemo_farAltRestore
.endif
.endif
.globl _mnemo_getError
.globl _mnemo_farStackReset
.globl mnemo_farNop


; ----------------------------------------------------------------
;	- Far handler
; ----------------------------------------------------------------
; A LOGSEGHANDLER marked as inactive. name: symbol (use a leading
; underscore to share it with C). Place it outside 0x4000-0xBFFF.
; ----------------------------------------------------------------
.macro	MNEMO_FARSEG name, number, mode
name'::
	.db		0, 0					; segHandler
	.dw		0xffff					; pSegHandler: inactive
	.dw		0						; pLogSegTableItem
	.dw		number					; logSegNumber
	.db		mode					; segMode
.endm

; after _mnemo_releaseAll: mark a far handler as inactive again
.macro	MNEMO_FAR_RESET name
	ld		hl, #0xffff
	ld		(#name + MNEMO_LOGSEGHOFFSET_PSEGHANDLER), hl
.endm


; ----------------------------------------------------------------
;	- Far function stubs
; ----------------------------------------------------------------
;	MNEMO_FARFUNC name, handler, address, fail
;
; name:		the stub: call it as the target itself
; handler:	far handler of the segment
; address:	address of the target, in page 1 or 2
; fail:		routine run instead of the target when the call fails.
;			It has the signature of the target (it removes the same
;			arguments from the stack). Optional when the target takes
;			none
;
; MNEMO_FARFUNC restores the previous segment of the target page only
; when the immediate caller is in that page. Use
; MNEMO_FARFUNC_RESTORE when an outer caller may be there.
;
; The _ALT versions preserve every register, BC, IY, flags and the
; alternate set included (MNEMO_FAR_PRESERVE_ALL = 1).
; ----------------------------------------------------------------
.macro	__MNEMO_FARSTUB entry, name, handler, address, fail
name'::
	call	entry
	.dw		handler
	.dw		address
.ifb ^/fail/
	.dw		mnemo_farNop
.else
	.dw		fail
.endif
.endm

.macro	MNEMO_FARFUNC name, handler, address, fail
	__MNEMO_FARSTUB mnemo_far, name, handler, address, fail
.endm

.macro	MNEMO_FARFUNC_RESTORE name, handler, address, fail
	__MNEMO_FARSTUB mnemo_farRestore, name, handler, address, fail
.endm

.macro	MNEMO_FARFUNC_ALT name, handler, address, fail
	__MNEMO_FARSTUB mnemo_farAlt, name, handler, address, fail
.endm

.macro	MNEMO_FARFUNC_ALT_RESTORE name, handler, address, fail
	__MNEMO_FARSTUB mnemo_farAltRestore, name, handler, address, fail
.endm

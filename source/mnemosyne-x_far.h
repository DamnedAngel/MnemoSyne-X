/*
; ----------------------------------------------------------------
;	mnemosyne-x_far.h
; ----------------------------------------------------------------
;	261214 - DamnedAngel
; ----------------------------------------------------------------
;	MnemoSyne-X: a virtual memory system for MSX.
;	C headers of the far calls (optional module: link
;	mnemosyne-x_far.s, or mnemosyne-x_far_mdo.s for an application
;	that uses MnemoSyne-X as an MDO).
; ----------------------------------------------------------------
*/

#ifndef  __MNEMOSYNEX_FAR_H__
#define  __MNEMOSYNEX_FAR_H__

#include "mnemosyne-x.h"

#define				MNEMO_ERROR_SEGOUTOFRANGE		0x82
#define				MNEMO_ERROR_NOFREEPHYSSEG		0x83
#define				MNEMO_ERROR_SEGREADFAIL			0x87
#define				MNEMO_ERROR_SEGALREADYACTIVE	0x8D
#define				MNEMO_ERROR_FARSTACKOVERFLOW	0x90

/*
; ----------------------------------------------------------------
;	- Far handlers
; ----------------------------------------------------------------
; MNEMO_FARSEG defines a LOGSEGHANDLER marked as inactive. It needs
; GLOBALS_INITIALIZER _ON (ApplicationSettings.txt) and must be
; outside 0x4000-0xBFFF.
; MNEMO_FAR_RESET marks it as inactive again: needed after
; mnemo_releaseAll, or a far call jumps into whatever the physical
; segment holds by then.
; ----------------------------------------------------------------
*/
#define MNEMO_FARSEG(name, number, mode) \
	LOGSEGHANDLER name = { {0, 0}, (SEGHANDLER*) 0xFFFF, 0, (number), (mode) }

#define MNEMO_FAR_RESET(name) ((name).pSegHandler = (SEGHANDLER*) 0xFFFF)

/*
; ----------------------------------------------------------------
;	- Far function stubs
; ----------------------------------------------------------------
;	MNEMO_FAR_FUNC(type, name, (parameters), handler, address)
;
; Generates farSeg_name, with the signature of the target, and its
; fail function farFail_name. Use it in one C file, and declare
; "extern type farSeg_name (parameters);" in the others.
;
; type:		return type, one that can be returned as 0
; handler:	far handler of the segment (name of a global variable)
; address:	address of the target, in page 1 or 2. It goes to the
;			assembler as written: a number, or an expression of
;			numbers
;
; _VOID:	for functions that return nothing
; _RESTORE:	restores the previous segment of the target page
;			whenever the call changes the mapping. Without it, only
;			when the immediate caller is in that page: use _RESTORE
;			when an outer caller may be there
;
; A failed call does not run the target and its return value is
; meaningless: check mnemo_getError.
; ----------------------------------------------------------------
*/
#define __MNEMO_FAR_STR2(x) #x
#define __MNEMO_FAR_STR(x) __MNEMO_FAR_STR2(x)

#define __MNEMO_FAR_STUB(entry, type, name, params, handler, address) \
	type farSeg_##name params __naked { \
		__asm__("\tcall\t" entry "\n\t.dw\t_" __MNEMO_FAR_STR(handler) \
				"\n\t.dw\t" __MNEMO_FAR_STR(address) "\n\t.dw\t_farFail_" #name); \
	} \
	struct farSegTag_##name

#define MNEMO_FAR_FUNC(type, name, params, handler, address) \
	type farFail_##name params { return 0; } \
	__MNEMO_FAR_STUB("mnemo_far", type, name, params, handler, address)

#define MNEMO_FAR_FUNC_VOID(name, params, handler, address) \
	void farFail_##name params { } \
	__MNEMO_FAR_STUB("mnemo_far", void, name, params, handler, address)

#define MNEMO_FAR_FUNC_RESTORE(type, name, params, handler, address) \
	type farFail_##name params { return 0; } \
	__MNEMO_FAR_STUB("mnemo_farRestore", type, name, params, handler, address)

#define MNEMO_FAR_FUNC_RESTORE_VOID(name, params, handler, address) \
	void farFail_##name params { } \
	__MNEMO_FAR_STUB("mnemo_farRestore", void, name, params, handler, address)

/*
; ----------------------------------------------------------------
;	- Get and clear the error of the far calls
; ----------------------------------------------------------------
; OUTPUTS:
;   - unsigned char: 0 = no far call failed since the last read, or
;			else the error of the first one that did: an error of
;			mnemo_activateLogSeg or MNEMO_ERROR_FARSTACKOVERFLOW
;
; NOTES:
;   - Check after every far call whose result matters, or after a
;	  batch of them
; ----------------------------------------------------------------
*/
extern unsigned char mnemo_getError(void) __sdcccall(1);

/*
; ----------------------------------------------------------------
;	- Empty the side stack of the far calls
; ----------------------------------------------------------------
; NOTES:
;   - Call it after an abort that skipped the returns of restoring far
;	  calls (longjmp and the like), or their entries stay in the side
;	  stack until it overflows. No restoring call may be in progress
;   - The pages are not restored: map what is needed again
; ----------------------------------------------------------------
*/
extern void mnemo_farStackReset(void) __sdcccall(1);

#endif	//  __MNEMOSYNEX_FAR_H__

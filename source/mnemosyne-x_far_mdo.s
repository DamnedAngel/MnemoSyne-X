; ----------------------------------------------------------------
;	mnemosyne-x_far_mdo.s
; ----------------------------------------------------------------
;	261214 - DamnedAngel
; ----------------------------------------------------------------
;	MnemoSyne-X: a virtual memory system for MSX.
;	Far calls for applications that use MnemoSyne-X as an MDO: the
;	module of mnemosyne-x_far.s, calling the library through hooks.
;
;	The application's MDOSettings.txt must declare the hooks of
;	mnemo_activateLogSeg, mnemo_getMainPage, mnemo_getAuxPage,
;	mnemo_switchMainPage and mnemo_switchAuxPage.
; ----------------------------------------------------------------

MNEMO_FAR_HOOKS						= 1

.globl _mnemo_activateLogSeg_hook
.globl _mnemo_getMainPage_hook
.globl _mnemo_getAuxPage_hook
.globl _mnemo_switchMainPage_hook
.globl _mnemo_switchAuxPage_hook

.include "mnemosyne-x_far.s"

; ----------------------------------------------------------------
;	mnemosyne-x_fileio_mdo_h.s
; ----------------------------------------------------------------
;	261214 - DamnedAngel
; ----------------------------------------------------------------
;	MnemoSyne-X: a virtual memory system for MSX.
;	Asm header of the optional file transfer module, for programs
;	and MDOs that call it through MDO hooks. The project that links
;	mnemosyne-x_fileio.s must declare both hooks in its
;	MDOSettings.txt.
;
;	For the routines' parameters signature, please refer to
;	documentation in mnemosyne-x_fileio_h.s.
; ----------------------------------------------------------------

.include "mnemosyne-x_general_h.s"


; Reads a file into the payload of an active logical segment
.globl _mnemo_readFile_hook

; Writes the payload of an active logical segment to a file
.globl _mnemo_writeFile_hook

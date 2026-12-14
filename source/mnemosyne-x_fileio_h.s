; ----------------------------------------------------------------
;	mnemosyne-x_fileio_h.s
; ----------------------------------------------------------------
;	261214 - DamnedAngel
; ----------------------------------------------------------------
;	MnemoSyne-X: a virtual memory system for MSX.
;	Asm header of the optional file transfer module
;	(mnemosyne-x_fileio.s), for programs linked with it.
;	Programs that call MnemoSyne-X through MDO hooks include
;	mnemosyne-x_fileio_mdo_h.s instead.
; ----------------------------------------------------------------

.include "mnemosyne-x_general_h.s"

; ----------------------------------------------------------------
;	- Reads a file into the payload of an active logical segment
; ----------------------------------------------------------------
; INPUTS:
;	- A: file handle (opened and positioned by the application)
;	- DE: pointer to logical segment handler (of an active segment)
;	- Stack: offset in the segment's payload (0 = first payload byte),
;			 then number of bytes to read (sdcccall(1): the callee
;			 removes them)
;
; OUTPUTS:
;   - A:  0 = Success
;		  MNEMO_ERROR_BADOFFSET = offset beyond the last payload byte
;		  MNEMO_ERROR_SEGNOTACTIVE = the handler does not hold an
;			active segment
;		  MNEMO_ERROR_SEGREADFAIL = the read failed
;	- DE: if A = 0, the number of bytes actually read: the number
;			requested, capped to the last byte of the payload, or less
;			at the end of the file. If A <> 0, 0xFF00 + A
;
; CHANGES:
;   - All registers but IX (and IY if MNEMO_PRESERVE_IY = 1); AUX and
;	  MAIN are restored. The segment header is never touched.
;	  Interrupts may be disabled
; ----------------------------------------------------------------
.globl _mnemo_readFile


; ----------------------------------------------------------------
;	- Writes the payload of an active logical segment to a file
; ----------------------------------------------------------------
; INPUTS:
;	- A: file handle (opened and positioned by the application)
;	- DE: pointer to logical segment handler (of an active segment)
;	- Stack: offset in the segment's payload (0 = first payload byte),
;			 then number of bytes to write
;
; OUTPUTS:
;   - A:  0 = Success
;		  MNEMO_ERROR_BADOFFSET, MNEMO_ERROR_SEGNOTACTIVE (see
;		  _mnemo_readFile)
;		  MNEMO_ERROR_SEGWRITEFAIL = the write failed
;	- DE: if A = 0, the number of bytes written: the number requested,
;			capped to the last byte of the payload. If A <> 0, 0xFF00 + A
;
; CHANGES:
;   - Same as _mnemo_readFile
; ----------------------------------------------------------------
.globl _mnemo_writeFile

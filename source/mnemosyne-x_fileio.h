/*
; ----------------------------------------------------------------
;	mnemosyne-x_fileio.h
; ----------------------------------------------------------------
;	261214 - DamnedAngel
; ----------------------------------------------------------------
;	MnemoSyne-X: a virtual memory system for MSX.
;	C header of the optional file transfer module
;	(mnemosyne-x_fileio.s).
; ----------------------------------------------------------------
*/

#ifndef  __MNEMOSYNEX_FILEIO_H__
#define  __MNEMOSYNEX_FILEIO_H__

#include "mnemosyne-x.h"

/* Error codes of these routines (mnemosyne-x_general_h.s) */
#define				MNEMO_ERROR_SEGREADFAIL		0x87
#define				MNEMO_ERROR_SEGWRITEFAIL	0x8A
#define				MNEMO_ERROR_SEGNOTACTIVE	0x8E
#define				MNEMO_ERROR_BADOFFSET		0x8F

/* A result of mnemo_readFile / mnemo_writeFile is a failure when it
   is above the payload size: 0xFF00 + the error code */
#define				MNEMO_FILE_FAILED(result)	((result) >= 0xFF00u)

/*
; ----------------------------------------------------------------
;	- Reads a file into the payload of an active logical segment
; ----------------------------------------------------------------
; INPUTS:
;	- unsigned char fileHandle: an open file, positioned by the
;			application
;	- LOGSEGHANDLER* pLogSegHandler: handler of an active segment
;	- unsigned int offset: offset in the segment's payload (0 = its
;			first byte; the 16-byte segment header is never touched)
;	- unsigned int count: number of bytes to read
;
; OUTPUTS:
;   - unsigned int: the number of bytes actually read: count, capped
;			to the last byte of the payload, or less at the end of the
;			file. On failure, 0xFF00 + the error:
;			MNEMO_ERROR_BADOFFSET = offset beyond the last payload byte
;			MNEMO_ERROR_SEGNOTACTIVE = the handler does not hold an
;			active segment
;			MNEMO_ERROR_SEGREADFAIL = the read failed
;
; In assembly, the error is also returned in A (0 = Success) and the
; value above in DE.
; ----------------------------------------------------------------
*/
extern unsigned int mnemo_readFile(unsigned char fileHandle, LOGSEGHANDLER* pLogSegHandler, unsigned int offset, unsigned int count) __sdcccall(1);


/*
; ----------------------------------------------------------------
;	- Writes the payload of an active logical segment to a file
; ----------------------------------------------------------------
; INPUTS:
;	- Same as mnemo_readFile
;
; OUTPUTS:
;   - unsigned int: the number of bytes written (count, capped to the
;			last byte of the payload). On failure, 0xFF00 + the error:
;			MNEMO_ERROR_BADOFFSET, MNEMO_ERROR_SEGNOTACTIVE (see
;			mnemo_readFile) or MNEMO_ERROR_SEGWRITEFAIL
; ----------------------------------------------------------------
*/
extern unsigned int mnemo_writeFile(unsigned char fileHandle, LOGSEGHANDLER* pLogSegHandler, unsigned int offset, unsigned int count) __sdcccall(1);

#endif

; ----------------------------------------------------------------
;	mnemosyne-x_general_h.s
; ----------------------------------------------------------------
;	240504 - DamnedAngel
; ----------------------------------------------------------------
;	MnemoSyne-X: a virtual memory system for MSX.
;	This file general asm definitions asm forMnemoSyne-X.
; ----------------------------------------------------------------


.include "mnemosyne-x_config_h.s"

.ifndef MNEMO_PRESERVE_IY
MNEMO_PRESERVE_IY					= 0		; configs without it: IY is not preserved
.endif

.ifndef MNEMO_DISK_HOOK
MNEMO_DISK_HOOK						= 0		; configs without it: no disk hook
.endif

; events of the disk hook
MNEMO_DISK_END							= 0
MNEMO_DISK_BEGIN						= 1


; ----------------------------------------------------------------
;	- Warning codes
; ----------------------------------------------------------------
MNEMO_SUCCESS							= 0x00

MNEMO_WARN_NOSEG						= 0x01
MNEMO_WARN_OUTDATEDPSEGHANDLER			= 0x02
MNEMO_WARN_BANKNOTACTIVE				= 0x03
MNEMO_WARN_ALREADYFLUSHED				= 0x04
MNEMO_WARN_INVALIDSEG					= 0x05
MNEMO_WARN_NOWRITABLESEG				= 0x06


; ----------------------------------------------------------------
;	- Error codes
; ----------------------------------------------------------------
MNEMO_ERROR_MASK						= 0b10000000
MNEMO_ERROR_BIT							= 7

MNEMO_ERROR_SUCCESS						= 0xb0
MNEMO_ERROR_NOINDEXSEG					= 0x81
MNEMO_ERROR_SEGOUTOFRANGE				= 0x82
MNEMO_ERROR_NOFREEPHYSSEG				= 0x83
MNEMO_ERROR_FILEOPENFAIL				= 0x84
MNEMO_ERROR_FILECLOSEFAIL				= 0x85
MNEMO_ERROR_BADSEGINDEX					= 0x86
MNEMO_ERROR_SEGREADFAIL					= 0x87
MNEMO_ERROR_IDXWRITEFAIL				= 0x88
MNEMO_ERROR_READONLYSEG					= 0x89
MNEMO_ERROR_SEGWRITEFAIL				= 0x8A
MNEMO_ERROR_BADFILENAME					= 0x8B
MNEMO_ERROR_BADBANK						= 0x8C
MNEMO_ERROR_SEGALREADYACTIVE			= 0x8D
MNEMO_ERROR_SEGNOTACTIVE				= 0x8E
MNEMO_ERROR_BADOFFSET					= 0x8F
MNEMO_ERROR_FARSTACKOVERFLOW			= 0x90
MNEMO_WARN_SEGINUSE						= 0x07


; ----------------------------------------------------------------
;	- Segment mode
; ----------------------------------------------------------------
MNEMO_SEGMODE_MASK						= 0b00000011

MNEMO_SEGMODE_TEMP						= 0
MNEMO_SEGMODE_READ						= 1
MNEMO_SEGMODE_FORCEDREAD				= 2
MNEMO_SEGMODE_READWRITE					= 3


; ----------------------------------------------------------------
;	- SegHandlers offsets
; ----------------------------------------------------------------
MNEMO_SEGHOFFSET_SEGNUMBER				= 0
MNEMO_SEGHOFFSET_MAPPERSLOT				= 1

MNEMO_SEGHANDLER_SIZE					= 2


; ----------------------------------------------------------------
;	- LogSegHandlers offsets
; ----------------------------------------------------------------
MNEMO_LOGSEGHOFFSET_SEGHANDLER			= 0
MNEMO_LOGSEGHOFFSET_PSEGHANDLER			= 2
MNEMO_LOGSEGHOFFSET_PLOGSEGTABLEITEM	= 4
MNEMO_LOGSEGHOFFSET_LOGSEGNUMBER		= 6
MNEMO_LOGSEGHOFFSET_SEGMODE				= 8

MNEMO_LOGSEGHANDLER_SIZE				= 9


; ----------------------------------------------------------------
;	- allocation status
; ----------------------------------------------------------------
MNEMO_ALLOC_MASK						= 0b00110000
MNEMO_ALLOC_KEEPPRIORITY0				= 0b00000000	; lowest priority
MNEMO_ALLOC_KEEPPRIORITY1				= 0b00010000	
MNEMO_ALLOC_KEEPPRIORITY2				= 0b00100000	; highest priority
MNEMO_ALLOC_INUSE						= 0b00110000	
MNEMO_FLUSH								= 0b01000000

MNEMO_FLUSH_BIT							= 6

MNEMO_SLOTID_MASK						= 0b10001111	; slot ID bits (F000SSPP) of a slot byte


; ----------------------------------------------------------------
;	- Segment header offsets
; ----------------------------------------------------------------
MNEMO_SEG_HEADER_SIZE					= 16

MNEMO_SEGHDROFFSET_LOGSEGNUMBER			= 0
MNEMO_SEGHDROFFSET_SEGMODE				= 2
MNEMO_SEGHDROFFSET_LOADHOOK				= 3
MNEMO_SEGHDROFFSET_PLOADSEG				= 4
MNEMO_SEGHDROFFSET_SAVEHOOK				= 6
MNEMO_SEGHDROFFSET_PSAVESEG				= 7

MNEMO_SEGPAYLOAD_OFFSET					= MNEMO_SEG_HEADER_SIZE


; ----------------------------------------------------------------
;	- Derivative Configuration.
; ----------------------------------------------------------------
.ifne MNEMO_MAIN_SWAP_PAGE - 1
MNEMO_MAIN_SWAP_PAGE					= 2
.endif
MNEMO_AUX_SWAP_PAGE						= 3 - MNEMO_MAIN_SWAP_PAGE

.ifgt MNEMO_MAX_PHYSICAL_SEGMENTS-3072
.define MNEMO_MAX_PHYSICAL_SEGMENTS 3072
.endif

MNEMO_MAX_LOGICAL_MEMORY				= MNEMO_INDEX_SEGMENTS * 128		; in Mbytes				
MNEMO_MAIN_SWAP_PAGE_ADDR				= 0x4000 * MNEMO_MAIN_SWAP_PAGE
MNEMO_AUX_SWAP_PAGE_ADDR				= 0x4000 * MNEMO_AUX_SWAP_PAGE

MNEMO_MAIN_SEGPAYLOAD					= MNEMO_MAIN_SWAP_PAGE_ADDR + MNEMO_SEGPAYLOAD_OFFSET
MNEMO_AUX_SEGPAYLOAD					= MNEMO_AUX_SWAP_PAGE_ADDR + MNEMO_SEGPAYLOAD_OFFSET

MNEMO_SEGPAYLOAD_SIZE					= 1024*16 - MNEMO_SEG_HEADER_SIZE

MNEMO_SEGHDR_LOGSEGNUMBER				= MNEMO_MAIN_SWAP_PAGE_ADDR + MNEMO_SEGHDROFFSET_LOGSEGNUMBER
MNEMO_SEGHDR_SEGMODE					= MNEMO_MAIN_SWAP_PAGE_ADDR + MNEMO_SEGHDROFFSET_SEGMODE
MNEMO_SEGHDR_LOADHOOK					= MNEMO_MAIN_SWAP_PAGE_ADDR + MNEMO_SEGHDROFFSET_LOADHOOK
MNEMO_SEGHDR_PLOADSEG					= MNEMO_MAIN_SWAP_PAGE_ADDR + MNEMO_SEGHDROFFSET_PLOADSEG
MNEMO_SEGHDR_SAVEHOOK					= MNEMO_MAIN_SWAP_PAGE_ADDR + MNEMO_SEGHDROFFSET_SAVEHOOK
MNEMO_SEGHDR_PSAVESEG					= MNEMO_MAIN_SWAP_PAGE_ADDR + MNEMO_SEGHDROFFSET_PSAVESEG

MNEMO_MAX_PSEGHANDLE					= MNEMO_AUX_SWAP_PAGE_ADDR + MNEMO_MAX_PHYSICAL_SEGMENTS * 2

MNEMO_BANK_PERSISTENCE_TABLE			= MNEMO_MAX_PSEGHANDLE
MNEMO_NUM_BANKS							= MNEMO_INDEX_SEGMENTS * 32		; (each index_segment holds 8k SegHandlers, which demands 32 banks)

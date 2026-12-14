; ----------------------------------------------------------------
;	mnemosyne-x_config_h.s
; ----------------------------------------------------------------
;	240123 - DamnedAngel
; ----------------------------------------------------------------
;	MnemoSyne-X: a virtual memory system for MSX.
;	This file contains the configuration of MnemoSyne-X.
; ----------------------------------------------------------------

; ----------------------------------------------------------------
;	- General Configuration.
; ----------------------------------------------------------------
MNEMO_MAIN_SWAP_PAGE				= 2									; Either 1 or 2. Anything else means 2.
MNEMO_INDEX_SEGMENTS				= 4									; 1 (8kSegs/128Mb) to 8 (64ksegs/1Gb)
MNEMO_PRIMARY_MAPPER_ONLY			= 0									; 1 ignores secondary mappers
MNEMO_MAX_PHYSICAL_SEGMENTS			= 3072								; 3072 (48Mb) = max. Anything above this will default to 3072
MNEMO_VERBOSE_MODE					= 1									; 0 = quiet mode; 1 = verbose mode
MNEMO_PRESERVE_IY					= 0									; 1 = the API routines preserve IY (a little slower and larger)
MNEMO_DISK_HOOK						= 0									; 1 = mnemo_setDiskHook: the application is told when the disk is used

; ----------------------------------------------------------------
;	- Far calls (optional module mnemosyne-x_far.s).
; ----------------------------------------------------------------
MNEMO_FAR_SAME_PAGE_SUPPORT			= 1									; 1 = the target may be in the page of a caller (restores segments)
MNEMO_FAR_PRESERVE_ALL				= 0									; 1 = adds mnemo_farAlt, which preserves all registers
MNEMO_FAR_STACK_DEPTH				= 8									; nested calls that restore a segment (4 bytes each)

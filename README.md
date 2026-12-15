# MnemoSyne-X
## A Virtual Memory system for MSX.

### Version 00.00.01 preview

**_Note: Although MnemoSyne-X is already somewhat functional, both its
implementation AND its documentation are works in progress. Feel free to 
try it, but be aware that it is at its peak of childhood immaturity :D.
While it is not first-released, please refer to
[REL_00.00.01 GitHub branch](https://github.com/DamnedAngel/MnemoSyne-X/tree/REL_00.00.01)
for the lastest code and documentation integration._**

May, 2024</br>
Damned Angel

---

## Introduction
**MnemoSyne-X** is a Virtual Memory System developed for the MSX platform,
offering programmers a simple interface to efficiently manage mapped RAM memory.

**MnemoSyne-X** allows for up to 1Gb of addressable memory, divided in 65535
segments of 16kbytes each.

The objective of **MnemoSyne-X** is to unleash MSX RAM Mapper cababilities,
paving the way for innovative MSX-DOS/Nextor applications and games on
the platform.

---

## Integration
**MnemoSyne-X** is distributed with a core module integrated in an 
[MDO (MSX-DOS Overlay)](https://github.com/DamnedAngel/MSX-Templates-for-VisualStudio/blob/master/doc/manual.md#running-your-msx-dos-program-with-overlays-in-webmsx),
as show in the diagram below.

```mermaid
flowchart
    direction BT
    subgraph MnemoSyne-S Pack
        direction BT

        subgraph MnemoSyne-S_Core
        direction BT

           subgraph Core_Headers
                MS-X_RM_H.S["mnemosyne-x_rammapper_h.s"]:::asmHeader
                MS-X_C_H.S["mnemosyne-x_config.s"]:::cfgHeader
                MS-X_G_H.S["mnemosyne-x_general_h.s"]:::asmHeader
                MS-X_H.S["mnemosyne-x_h.s"]:::asmHeader
                MS-X_MDO_H.S["mnemosyne-x_mdo_h.s"]:::asmHeader
                MS-X_I_H.S["mnemosyne-x_internal_h.s"]:::asmHeader
                MS-X_SP_H.S["mnemosyne-x_stdpersist_h.s"]:::asmHeader
                MS-X_D_H.S["mnemosyne-x_dirty_h.s"]:::asmDirtyHeader
                MS-X_FIO_H.S["mnemosyne-x_fileio_h.s"]:::asmHeader
                MS-X_FIO_MDO_H.S["mnemosyne-x_fileio_mdo_h.s"]:::asmHeader
                MS-X_FIO.H["mnemosyne-x_fileio.h"]:::cHeader
                MS-X_FAR_H.S["mnemosyne-x_far_h.s"]:::asmHeader
                MS-X_FAR.H["mnemosyne-x_far.h"]:::cHeader
            end

            MS-X_SP.S["mnemosyne-x_stdpersist.s"]:::asmSource
            MS-X.S["mnemosyne-x.s"]:::asmSource
            MS-X_RM.S["mnemosyne-x_rammapper.s"]:::asmSource
            MS-X_D.S["mnemosyne-x_dirty.s"]:::asmDirtySource
            MS-X_FIO.S["mnemosyne-x_fileio.s (optional)"]:::asmSource
            MS-X_FAR.S["mnemosyne-x_far.s (optional)"]:::asmSource
            MS-X_FAR_MDO.S["mnemosyne-x_far_mdo.s (optional)"]:::asmSource

            MS-X_G_H.S --> MS-X_C_H.S
            MS-X_H.S --> MS-X_G_H.S
            MS-X_MDO_H.S --> MS-X_G_H.S
            MS-X_I_H.S --> MS-X_G_H.S
            MS-X_I_H.S --> MS-X_RM_H.S

            MS-X_RM.S ~~~ MS-X_H.S
            MS-X_SP.S --> MS-X_I_H.S
            MS-X.S --> MS-X_I_H.S
            MS-X.S --> MS-X_SP_H.S
            
            MS-X_D.S ~~~ Core_Headers

            MS-X_FIO_H.S --> MS-X_G_H.S
            MS-X_FIO_MDO_H.S --> MS-X_G_H.S
            MS-X_FIO.S --> MS-X_FIO_H.S
            MS-X_FIO.S --> MS-X_H.S
            MS-X_FIO.S --> MS-X_I_H.S

            MS-X_FAR_H.S --> MS-X_G_H.S
            MS-X_FAR.S --> MS-X_FAR_H.S
            MS-X_FAR_MDO.S --> MS-X_FAR.S

        end

        subgraph Misc
            subgraph Misc_HEADERS
                RANDOM_H.S["random_h.s"]:::miscHeader
                PRINTDEC_H.S["printdec_h.s"]:::miscHeader
                PRINTINTERFACE_H.S["printinterface_h.s"]:::miscHeader
            end
        RANDOM.S["random.s"]:::miscSource
        PRINTDEC.S["printdec.s"]:::miscSource
        end
        
        subgraph MnemoSyne-X_MDO
            subgraph MDO_Headers
                MSXBIOS.S["msxbios.s"]:::mdoHeader
                MDO-TARGETCONFIG.TXT["targetconfig.txt"]:::cfgHeader
                MDO-TARGETCONFIG.S["targetconfig.s"]:::mdoHeader
                MDO-APPLICATIONSETTINGS.TXT["applicationsettings.txt"]:::cfgHeader
                MDO-APPLICATIONSETTINGS.S["applicationsettings.s"]:::mdoHeader

                MDO-TARGETCONFIG.TXT ~~~ MSXBIOS.S
                MDO-TARGETCONFIG.S -.-o MDO-TARGETCONFIG.TXT
                MDO-APPLICATIONSETTINGS.TXT ~~~ MSXBIOS.S
                MDO-APPLICATIONSETTINGS.S -.-o MDO-APPLICATIONSETTINGS.TXT
            end

            MDO-CRT0["msxdosovlcrt0.s"]:::mdoSource
            MDO-MSXDOSOVL.S["msxdosovl.s"]:::mdoSource

            MDO-CRT0 ~~~ MDO-MSXDOSOVL.S
        end
        
        MnemoSyne-X_MDO ~~~ Misc

        MS-X_I_H.S --> |"All"| Misc
        MS-X_I_H.S --> MSXBIOS.S

        MDO-CRT0  --> |All| MDO_Headers
        MDO-MSXDOSOVL.S  --> |All| MDO_Headers
        MDO-MSXDOSOVL.S  --> PRINTINTERFACE_H.S

    end

    classDef cfgHeader fill:#f66
    classDef asmSource fill:#f96
    classDef asmHeader fill:#fda
    classDef asmDirtySource fill:#88f
    classDef asmDirtyHeader fill:#aaf
    classDef cSource fill:#f32
    classDef cHeader fill:#f23
    classDef mdoSource fill:#888
    classDef mdoHeader fill:#aaa
    classDef miscSource fill:#ddd
    classDef miscHeader fill:#fff
    
```

The core module may be integrated directly to the MSX-DOS/Nextor
executable, however. Since **MnemoSyne-X** manages segments in
pages 1 and 2, it must sit on pages 0 or 3. The MDO provided is,
by default, dynamically loaded in the beginning of page 3.

### Integrating **MnemoSyne-X** statically to your executable
In order to statically integrate **MnemoSyne-X** to your MSX-DOS/Nextor
Application, follow the four steps below:

1. Add the following files to your build process (if you are 
using my
[MSX-DOS template](https://github.com/DamnedAngel/MSX-Templates-for-VisualStudio/releases),
add them to **LibrarySources.txt**):

.

    source/mnemosyne-x.s
    source/mnemosyne-x_rammapper.s
    source/mnemosyne-x_stdpersist.s
    
    misc/random.s
    misc/printdec.s

2. Add the following include paths to your build process (if you are 
using my
[MSX-DOS template](https://github.com/DamnedAngel/MSX-Templates-for-VisualStudio/releases),
add them to **IncludeDirectories.txt**):

.

    source
    source\config
    misc
    
3. Add to your ASM program's sources: 

.

    .include "mnemosyne-x_h.s"

4. Add to your C program's sources:

.

    #include "mnemosyne-x.h"



That's it. Your program is now **MnemoSyne-X** capable.

All these steps are contemplated in the **StaticMnemoSyne-XDemo** bundled in **MnemoSyne-X** package.

To transfer data between files and Logical Segments, also add the
optional module **source/mnemosyne-x_fileio.s** and its headers (see
[File Transfers](#file-transfers-an-optional-module)).
For far calls, add **source/mnemosyne-x_far.s** (see
[Far Calls](#far-calls-an-optional-module)).

**Important: Be sure to keep MnemoSyne-X routines in page 0!**

### Using **MnemoSyne-X** in an MDO (MSX-DOS Overlay)
When using **MnemoSyne-X** in the 
[MDO format](https://github.com/DamnedAngel/MSX-Templates-for-VisualStudio/blob/master/doc/manual.md#running-your-msx-dos-program-with-overlays-in-webmsx),
the developer must create, two different projects: the MDO with MnemoSyne-X (using the MDO
template available [here](https://github.com/DamnedAngel/MSX-Templates-for-VisualStudio/releases/tag/v00.06.01)
and an MSX-DOS application with the MSX-DOS template available in the same link.

Configure both projects, as described below:

1. In ApplicationProject -> ApplicationSettings.txt, set **MDO_SUPPORT** to  **_ON**.


2. In ApplicationProject -> MDOSettings.txt, add the following hooks:

.

	; --- MnemoSyneX ---
	MDO_HOOK		unsigned char|mnemo_init|(bool, char*)
	MDO_HOOK		unsigned char|mnemo_finalize|(void)

	MDO_HOOK		unsigned char|mnemo_setStdPersistence|(unsigned char)
	MDO_HOOK		unsigned char|mnemo_setPersistence|(unsigned char, unsigned int, unsigned int)

	MDO_HOOK		unsigned char|mnemo_activateLogSeg|(LOGSEGHANDLER*)
	MDO_HOOK		unsigned char|mnemo_releaseLogSeg|(unsigned char, LOGSEGHANDLER*)		; SDCCCALL(1)
	MDO_HOOK		unsigned char|mnemo_releaseLogSegHL|(unsigned char, LOGSEGHANDLER*)		; ASM ONLY!!!
	MDO_HOOK		void|mnemo_releaseAll|(unsigned char)
	MDO_HOOK		unsigned char|mnemo_flushAll|(void)
	; optional: only if the MDO includes mnemosyne-x_fileio.s (see File Transfers)
	MDO_HOOK		unsigned int|mnemo_readFile|(unsigned char, LOGSEGHANDLER*, unsigned int, unsigned int)
	MDO_HOOK		unsigned int|mnemo_writeFile|(unsigned char, LOGSEGHANDLER*, unsigned int, unsigned int)

	MDO_HOOK		void|mnemo_switchAuxPage|(LOGSEGHANDLER*)
	MDO_HOOK		void|mnemo_switchMainPage|(LOGSEGHANDLER*)
	MDO_HOOK		unsigned char|mnemo_getSlot|(unsigned char)
	MDO_HOOK		unsigned int|mnemo_getAuxPage|(void)
	MDO_HOOK		unsigned int|mnemo_getMainPage|(void)

	MDO_HOOK		unsigned int |mnemo_getManagedSegments|(void)
	MDO_HOOK		unsigned int |mnemo_getUsedSegments|(void)
	MDO_HOOK		unsigned int |mnemo_getFreeSegments|(void)

5. In ApplicationProject -> MDOSettings.txt ->, declare an MDO child:  **MDO_CHILD		MNEMOSYNEX	^/MNEMOSX / DRV #0xc000**

6. In MnemoSyne-X MDO -> MDOSettings, configure **MDO_APPLICATION_PROJECT_PATH** with the **\<path to .COM project\>**.

7. In MnemoSyne-X MDO -> MDOSettings, configure **MDO_PARENT_PROJECT_PATH** with the **\<path to .COM project\>**.

8. Optionally, in MnemoSyne-X MDO -> TargetConfig_Debug.txt, configure **MSX_BIN_PATH** with **\<path to .COM project\>\\[PROFILE]\\bin**

6. Optionally, in MnemoSyne-X MDO -> TargetConfig_Release.txt, configure **MSX_BIN_PATH** with **\<path to .COM project\>\\[PROFILE]\\bin**

8. In ApplicationProject -> Include Directories.txt, add **\<path to MnemoSyne-X\>\\source**

9. In ApplicationProject -> Include Directories.txt, add **\<path to MnemoSyne-X\>\\misc**

10. In ApplicationProject's C application source, add the line **#include \<stdbool.h\>**

11. In ApplicationProject's C application source, add the line **#include "mnemosyne-x.h"** _BEFORE_ **#include "mdointerface.h"**

12. In ApplicationProject's ASM application source, add the line **.include "mnemosyne-x_mdo_h.s"**
(not **mnemosyne-x_h.s**, which declares the routines linked together with **MnemoSyne-X**).
It declares the **_mnemo_\*_hook** symbols of all the hooks listed in step 2, so all of them must be declared.
The same applies to ASM sources of any other MDO in the application, which inherit the hooks from their parent.

13. Add code to (example project available) the  ApplicationProject:

13.1. Load and Link **MnemoSyne-X** MDO:

	// ----------------------------------------------------------
	// Load & Link MDO
	// ----------------------------------------------------------
	// load MnemoSyne-X MDO
	unsigned char r = mdoLoad(&MNEMOSYNEX);
	if (r) {
		print("Error loading MDO.\r\n\0");
		return r;
	}
	dbg("MDO loaded successfully.\r\n\0");

	// link MnemoSyne-X MDO
	r = mdoLink(&MNEMOSYNEX);
	if (r) {
		print("Error linking MDO.\r\n\0");
		return r;
	}
	dbg("MDO linked successfully.\r\n\0");

13.2. Unlink and Release MnemoSyne-X MDO:

	// ----------------------------------------------------------
	// Unload and Release MDO
	// ----------------------------------------------------------
	// unlink MnemoSyne-X MDO
	r = mdoUnlink(&MNEMOSYNEX);
	if (r) {
		print("Error unlinking MDO.\r\n\0");
		return r;
	}
	dbg("MDO unlinked successfully.\r\n\0");

	// release MnemoSyne-X MDO
	r = mdoRelease(&MNEMOSYNEX);
	if (r) {
		print("Error releasing MDO.\r\n\0");
		return r;
	}
	dbg("MDO released successfully.\r\n\0");

14. In ApplicationProject -> Symbols.txt, replace the line **\_[a-zA-Z0-9]\*\_hook** with **\_[a-zA-Z0-9\_]\*\_hook** (This is a Bug in the MSX-DOS template. Will be solved in the future).

15. In ApplicationProject -> Symbols.txt, add the line **printchar** (also a bug to be corrected in the MSX-DOS template).

16. Either add random.s to the **MnemoSyne-X** MDO project 
(MnemoSyne-X -> ApplicationSources.txt ->  ../misc/random.s) or your application project and 
export the symbol to the MDO adding it to application's Symbols.txt file.
16.1. Idem to _PrintDec (../misc/printdec.s).
16.2. In the example, both are added to the application and the symbols exported to the MDO.

All these steps are contemplated in the **MDOMnemoSyne-XDemo** bundled in **MnemoSyne-X** package.

Be sure to read the
[MDO Basics](https://github.com/DamnedAngel/MSX-Templates-for-VisualStudio/blob/master/doc/manual.md#running-your-msx-dos-program-with-overlays-in-webmsx)
in order to learn how to configure your project to take full
advantage of MDOs, how to dynamically load the MDO and how to access
its API from your application.



**In all cases**, remember to configure **MnemoSyne-X** in
**mnemosyne-x_config_h.s**. More on this in the
[Configuration Section](#configuration) below.

---

## Architecture

### Page Structure
The standard MSX architecture define 4 pages to divide the 64kbytes
addressable by the Z80 (page 0 from 0x0000 to 0x3fff, page 1 from 0x4000 to
0x7fff, page 2 from 0x8000 to 0xbfff and page 3 from 0xc000 to 0xffff).
**MnemoSyne-X** uses page 1 and 2 to operate. One of these pages will
be **MnemoSyne-X**'s **MAIN** page and the other **MnemoSyne-X**'s **AUX**
page.

**AUX** page is more easily shared with the application. It is used by
**MnemoSyne-X**'s internal operations, but that should be transparent to 
the programmer and **MnemoSyne-X** will always restore user's segment in
**AUX** page before returning from a service routine (except from 
**_mnemo_switchAuxPage**).

If should be safe to call **MnemoSyne-X**'s API from a user routine in 
**AUX** page.

**MAIN** page is where **MnemoSyne-X** will make segments available after
allocating them.

What each routine does with the **MAIN** page:

| Routine | MAIN page on return |
|---|---|
| **_mnemo_init**, **_mnemo_finalize**, **_mnemo_flushAll** | restored to the user's segment |
| **_mnemo_activateLogSeg** | the activated segment; undefined after a failure |
| **_mnemo_releaseLogSeg**, **mnemo_releaseLogSegHL**, **_mnemo_releaseAll** | untouched |
| **_mnemo_readFile**, **_mnemo_writeFile** | restored to the user's segment |
| **_mnemo_switchMainPage** | the segment of the handler |
| **_mnemo_setStdPersistence**, **_mnemo_setPersistence**, the getters | untouched |

A segment in **MAIN** is only valid until the next call that maps another
segment there (**_mnemo_activateLogSeg** or **_mnemo_switchMainPage**).

The configuration **MNEMO_MAIN_SWAP_PAGE** in **mnemosyne-x_config_h.s**
will define which page will be considered the **MAIN** and **AUX** pages
by **MnemoSyne-X**. Please check [Configuration Section](#configuration)
for further info.

### Registers
Each routine documents the registers it changes (CHANGES). Where a
routine says it preserves IX, it does so always; IY is preserved by the
routines that can change it only with
[MNEMO_PRESERVE_IY](#mnemo_preserve_iy) = 1.

### Slot Selection
Unless initialized to use the primary mapper only, **MnemoSyne-X**
remembers which slot it selected in the **AUX** and **MAIN** pages
and only selects a slot (BIOS ENASLT) when a segment lives in a
mapper other than the one already selected in that page. Switching
between segments of the same mapper costs only the mapper port write.

If the application selects another slot in the **AUX** or **MAIN**
page by itself, it must select the previous slot back before calling
**MnemoSyne-X** again. BIOS and BDOS calls that restore the slots
before returning are safe.

The remembered slot is not checked against the hardware, to keep the
switch fast. If the slot of one of these pages was changed and not
restored, no error is reported: the segment number is written to a
mapper that is not visible, and the application reads and writes the
wrong memory.

### Interrupts
**MnemoSyne-X** does not preserve the interrupt state. Any API routine
may return with interrupts disabled:
- when it selects a slot (see [Slot Selection Section](#slot-selection)),
since BIOS ENASLT returns with interrupts disabled;
- when it loads or saves a segment (**_mnemo_activateLogSeg**,
**_mnemo_flushAll** and **_mnemo_finalize**), since the standard
persistence routines disable interrupts.

The application must enable interrupts again (EI) when it needs them,
for instance before a HALT, which would otherwise hang the computer.

ENASLT is called only when the segment's mapper is not the one already
in that page, so with several mappers an API call may return with
interrupts disabled while the same call leaves them enabled on a
single-mapper machine (or with the primary mapper only). To have
interrupts enabled, execute EI after any API call but the getters.

**MnemoSyne-X** is not reentrant: do not call it from an interrupt
routine.

### Logical Segments
Logical Segments are identifiable and manage instances of standard MSX
Physical Segments in RAM mappers.

**MnemoSyne-X**, in its full configuration, identifies and manages at
most 65535 logical segments (64k minus 1, since segment identifier
*0xffff* is used to denote an invalid segment).

A Logical Segment may be made available by **MnemoSyne-X** in its
**MAIN** or **AUX** page (more on this in the
[Page Structure Section](#page-structure) above).

**MnemoSyne-X**'s Logical Segment, following the standard RAM mapper
segment in the MSX architecture, has 16kbytes, but its first 16 bytes
are reserved for the header. The structure of the Logical Segment Header 
is:

    typedef struct {
    	unsigned int logSegNumber;
    	unsigned char segMode;
    	unsigned char loadHook;         // load hook byte 1: always 0xc3 (jp)
    	unsigned int pLoadSeg;          // load hook bytes 2 and 3: address of segment load routine
    	unsigned char loadHook;         // save hook byte 1: always 0xc3 (jp)
    	unsigned int pLoadSeg;          // save hook bytes 2 and 3: address of segment save routine
    	unsigned char reserved9;
    	unsigned char reserved10;
    	unsigned char reserved11;
    	unsigned char reserved12;
    	unsigned char reserved13;
    	unsigned char reserved14;
    	unsigned char reserved15;
    } LOGSEGHEADER;

Normally, the programmer doesn't have to care about a Logical Segment's
header, though, as long as these 16 bytes are honored.

### Databanks

**Databanks** are swap files dedicated to holding segment backups. Up to 
256 segments may be stored in one **Databank**, and a maximum of 256
**Databanks** may exist.

Since each segment holds 16kbytes, a maximum 16bytes * 256 * 256 = 1GByte
Virtual Memory may be managed by **MnemoSyne-X**.

Each **Databank** file will be named XXXXXXXX._NN, where:
- XXXXXXXX is a string of 1 to 8 characters passed as parameter to
  _mnemo_init (see [_mnemo_init](#_mnemo_init)); and
- NN is the 0-padded hexadecimal representation of the **Databank** number.

The standard persistence opens and creates **Databanks** in the folder of
the program, not in the current directory: it takes drive and path from
the *PROGRAM* environment item of MSX-DOS 2, so the program may be
started from anywhere, and may change the current drive or directory.
Without that item, the current directory is used. The folder of the
program, followed by the **Databank** file name, must fit in an MSX-DOS 2
path (63 characters after the drive).

The number of the **Databank** in which a given Logical Segment, among the
64564 possible Logical Segments, will be stored is the Segment Number DIV
256, or the MSByte of the (16-bit) Segment Number. Segments don't need
to be stored in order inside a **Databank**; every **Databank** has an
index in its beginning with the references to the Segments withing it. As
a consequence, **Databanks** are pontentially incomplete, meaning that it
is likely that a **Databank** will not be holding the 256 segments it 
could hold.

---

## API

**MnemoSyne-X** provides an API to manage physical and, mainly,
logical segments.

Please find below the complete list of **MnemoSyne-X** API routines.
Note that C headers are also provided to allow direct integration
to C projects (SDCCCALL(1) must be used).

### _mnemo_init

    ; ----------------------------------------------------------------
    ;	- Init MnemoSyne-X.
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- A: Use primary mappers only (if MNEMO_PRIMARY_MAPPER_ONLY = 0).
    ;			0 = All mappers
    ;			1 = Primary mapper only
    ;	- DE: pointer to a string with the databanks filename: up to 8
    ;			characters; a shorter name ends at its first space or zero
    ;
    ; OUTPUTS:
    ;   - A:  0 = Success
    ;		  MNEMO_ERROR_BADFILENAME = The databanks filename is empty
    ;			(it starts with a space or a zero)
    ;		  MNEMO_ERROR_NOINDEXSEG = Not enough free segments in the
    ;			primary mapper for the index segments
    ;		  MNEMO_ERROR_NOFREEPHYSSEG = No free segment left to manage
    ;			after the index segments
    ;		  Nothing is allocated when init fails.
    ;		  Calling it again before _mnemo_finalize is not supported (the
    ;		  segments of the session are leaked)
    ;
    ; CHANGES:
    ;   - All registers but IX (and IY if MNEMO_PRESERVE_IY = 1); AUX and
    ;   MAIN are restored. Interrupts may be
    ;	  disabled
    ; ----------------------------------------------------------------

**_mnemo_init** initializes **MnemoSyne-X** subsystem and must be
called before any other accesses to the system. If initialization
succeeds, register A is set to 0. Any other value denotes a failure.

The databanks filename has up to 8 characters, which become the
beginning of every Databank file name (XXXXXXXX._NN). **_mnemo_init**
reads 8 bytes from DE (a name shorter than 8 characters must still be
followed by 8 readable bytes) and the name ends at the first space or
zero among them, so a short name can be padded with spaces ("DATA    ")
or with zeros. A C string literal of at most 7 characters works as is:
it ends with a zero, and the bytes after it are ignored. Every character before the
padding must be valid in a file name. A name that starts with a space or a
zero is empty, and **_mnemo_init** fails with
*MNEMO_ERROR_BADFILENAME* before doing anything else.

Before allocating anything, **_mnemo_init** checks the free segments
reported by the mapper routines: the primary mapper must hold the index
segments and, with all mappers in use, the free segments of all mappers
must leave at least one segment to manage. If it does not, **_mnemo_init**
returns an error and has allocated nothing.

**_mnemo_init** must not be called again before **_mnemo_finalize**: the
segments of the first session would not be released.

### _mnemo_finalize

    ; ----------------------------------------------------------------
    ;	- Finalize MnemoSyne-X.
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- None
    ;
    ; OUTPUTS:
    ;   - A: 0 = Success
    ;		  The error of the flush of the pending segments (see
    ;		  _mnemo_flushAll), or else MNEMO_ERROR_FILECLOSEFAIL. The
    ;		  shutdown is always completed: the segments that were not
    ;		  flushed are lost
    ;
    ; CHANGES:
    ;   - All registers but IX (and IY if MNEMO_PRESERVE_IY = 1); AUX and
    ;   MAIN are restored. Interrupts may be
    ;	  disabled
    ; ----------------------------------------------------------------

**_mnemo_finalize** finalizes **MnemoSyne-X** subsystem and releases
mapper segments. It receives no parameters.

The shutdown is always completed, even if the flush or the close fails:
the mapper segments are released and a new session may start. In that
case, **_mnemo_finalize** returns the error, and the logical segments
that had not been flushed are lost.

Before releasing the mapper segments, **_mnemo_finalize** releases and
flushes all logical segments (see [_mnemo_flushAll](#_mnemo_flushAll))
and closes the standard persistence's open Databank file. After
**_mnemo_finalize**, **_mnemo_init** may start a new session, with the
same or another Databank name.

It is a good practice to call **_mnemo_finalize** before exiting to
MSX-DOS/Nextor.

### _mnemo_setStdPersistence

    ; ----------------------------------------------------------------
    ;	- Set a bank to standard persistence
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- A: Bank number (0 to MNEMO_INDEX_SEGMENTS * 32 - 1)
    ;
    ; OUTPUTS:
    ;	- A:  0 = Success
    ;		  MNEMO_ERROR_BADBANK = The bank number is out of range
    ;
    ; CHANGES:
    ;   - All regs
    ; ----------------------------------------------------------------

**_mnemo_setStdPersistence** associates **MnemoSyne-X**'s standard
persistence routines (Load and Save) to a given Databank. Databank
number must be especified in register A before calling
**_mnemo_setStdPersistence**. The Databanks that can hold logical
segments are 0 to 32 * MNEMO_INDEX_SEGMENTS - 1 (up to 255); a higher
number fails with *MNEMO_ERROR_BADBANK*, without changing anything.

The standard persistence routines are default for all Databanks.

### _mnemo_setPersistence

    ; ----------------------------------------------------------------
    ;	- Set bank persistence
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- A: Bank number (0 to MNEMO_INDEX_SEGMENTS * 32 - 1)
    ;	- DE: pLoadSeg
    ;   - Stack: pSaveSeg
    ;
    ; OUTPUTS:
    ;	- A:  0 = Success
    ;		  MNEMO_ERROR_BADBANK = The bank number is out of range
    ;
    ; CHANGES:
    ;   - All regs
    ; ----------------------------------------------------------------

**_mnemo_setPersistence** associates custom persistence routines
(Load and Save) to a given Databank. Pior to calling
**_mnemo_setPersistence**, Databank number (0 to
32 * MNEMO_INDEX_SEGMENTS - 1, up to 255) must be especified
in register A, DE must point to the custom segment load routine 
(pLoadSeg) and the address of the custom segment load routine
(pSaveSeg) must be pushed to the stack.

In order to comply to SSDCCCALL(1) standard, **_mnemo_setPersistence**
will clean pSaveSeg from the stack. The callee doesn't need to bother
with it, not even when it fails.

A Databank number out of range (no logical segment can be stored in
it) fails with *MNEMO_ERROR_BADBANK*, without changing anything.

Custom persistence routines are not needed in many cases. They are,
however, interesting to provide way of having custom Databank formats
(compressed segments, for instance), to allow for procedural data
generation (i.e. random levels for a game), or simply accessing
different medias (mapped drives, internet access, whatever).

At the moment, **MnemoSyne-X** does not notify custom persistence
routines when a flush or the session ends: a custom segment save
routine must have completed its writes when it returns (any buffering
of its own must be written before returning). The final buffer writing
done by [_mnemo_flushAll](#_mnemo_flushAll) and the Databank closing
done by [_mnemo_finalize](#_mnemo_finalize) cover the standard
persistence only.


### _mnemo_activateLogSeg

    ; ----------------------------------------------------------------
    ;	- Activates a logical segment
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- HL: pointer to logical segment handler
    ;
    ; OUTPUTS:
    ;   - A:  0 = Success: the logical segment is active, mapped in MAIN,
    ;			and the handler is updated
    ;		  MNEMO_ERROR_SEGOUTOFRANGE, MNEMO_ERROR_NOFREEPHYSSEG,
    ;		  MNEMO_ERROR_SEGALREADYACTIVE (the logical segment is already
    ;		  active), or an error of the segment save or load: nothing is
    ;		  activated, the handler is not changed and MAIN is undefined
    ;		  A < 0x80, A <> 0: warning, the segment is active
    ;
    ; CHANGES:
    ;   - All registers but IX (and IY if MNEMO_PRESERVE_IY = 1); AUX is restored. Interrupts may be disabled
    ; ----------------------------------------------------------------

**_mnemo_activateLogSeg** allocates a logical segment, activating it 
in memory and making it available for the user program. HL must point
to a Logical Segment Handler.

The Logical Segment Handler is defined as:

    typedef struct {
    	SEGHANDLER segHandler;
    	SEGHANDLER* pSegHandler;
    	void* pLogSegTableItem;
    	unsigned int logSegNumber;
    	unsigned char segMode;
    } LOGSEGHANDLER;

The (physical) Segment Handler (SEGHANDLER) is defined as:

    typedef struct {
    	unsigned char segNumber;
    	unsigned char mapperSlot;
    } SEGHANDLER;

Upon calling **_mnemo_activateLogSeg**, the only relevant fields
in the Logical Segment Handler pointed by HL that must be already
filled are **logSegNumber** (a number between 0 and 8192 * MNEMO_INDEX_SEGMENTS - 1,
up to 65534; 0xffff is never valid), and 
**segMode** (the mode the segment will operate). The possible modes
are:

    MNEMO_SEGMODE_TEMP			= 0
    MNEMO_SEGMODE_READ			= 1
    MNEMO_SEGMODE_FORCEDREAD		= 2
    MNEMO_SEGMODE_READWRITE			= 3

**MNEMO_SEGMODE_TEMP (0)** indicates that the segment will not be
saved to or retrieved from disk. Once released, the data is simply
discarded when MnemoSyne-X needs to reuse the physical segment.

**MNEMO_SEGMODE_READ (1)** signifies that the segment will be read
from disk if a persisted version is found on Databanks each time the
segment is allocated. After the segment has been released:
- Upon reallocation:
  - If the segment remains consistent, MnemoSyne-X will make it available again upon reallocation.
  - If the segment is no longer available, MnemoSyne-X will reread data from disk (if available).
- When MnemoSyne-X needs to reuse the physical segment, the data is discarded.

**MNEMO_SEGMODE_FORCEDREAD (2)** indicates that the segment will be
read from disk every time it's allocated or reallocated, even if the
in-memory segment is still consistent. This is useful for reloading
game levels after gameplay destroys them. Upon release, when
**MnemoSyne-X** needs to reuse the physical segment, the data is
discarded.

**MNEMO_SEGMODE_WRITE (3)** means that the segment will be read from
disk upon allocation and, after release, when **MnemoSyne-X** needs
to reuse the physical segment, the data is persisted to Databanks.

When selecting a Physical Segment to allocate the requested Logical
Segment, **_mnemo_activateLogSeg** will do its best to keep the other 
Logical Segments consistent and in memory, in order to avoid the
need to persist them to Databanks and to reload it afterwards. To
do so, the following precedence is used:

1. Try to use unused Physical Segments; if not available
1. Try to reuse segments released with NEMO_ALLOC_KEEPPRIORITY0\*; if not available
1. Try to reuse segments released with NEMO_ALLOC_KEEPPRIORITY1\*; if not available
1. Try to reuse segments released with NEMO_ALLOC_KEEPPRIORITY2\*; if not available
1. Fail.

\* For further info on releasing segments and release priority, please
refer to [_mnemo_releaseLogSeg](#_mnemo_releaseLogSeg).

Thus, it is very important, performace-wise, that the programmer 
chooses properly the release priority when releasing segments.

Upon successful allocation, register A is set to 0, the remaining
fields of the Logical Segment Handler are populated (typically, of no
concern to the programmer), and the newly allocated segment will be
made available for use in **MnemoSyne-X**'s **MAIN** page (see 
[Page Structure Section](#page-structure)). Any other value returned
in register A indicates either failure (bit 7 set) or a warning (bit
7 reset).

A logical segment that is already active cannot be activated again:
the call fails with *MNEMO_ERROR_SEGALREADYACTIVE*, without changing
anything. If the segment cannot be saved (the segment it replaces) or
loaded, the call fails and leaves no trace: the physical segment is
free again and the logical segment is not mapped, so the call can be
repeated. After a failure, MAIN is undefined.

With *MNEMO_SEGMODE_TEMP*, a logical segment still in memory keeps its
previous content (it is not cleared). A different *segMode* takes
effect at once, but does not force a new load.


### _mnemo_releaseLogSeg

    ; ----------------------------------------------------------------
    ;	- Releases segment from a logSegHandler pointed by DE
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- A: Release priority
    ;	- DE: pLogSegHandler
    ;
    ; OUTPUTS:
    ;   - A: 0 = Success: the segment is released and the handler is
    ;			invalidated (its pSegHandler = 0xFFFF)
    ;		  MNEMO_WARN_OUTDATEDPSEGHANDLER = The handler does not hold an
    ;		  active segment (invalidated, never activated, released by
    ;		  _mnemo_releaseAll, or reused): nothing was changed
    ;
    ; CHANGES:
    ;   - All registers but IX (and IY if MNEMO_PRESERVE_IY = 1); AUX is restored; MAIN is untouched.
    ;     Interrupts may be disabled
    ; ----------------------------------------------------------------

**_mnemo_releaseLogSeg** releases an allocated logical segment.
Register A must specify the release priority and DE must point to the
Logical Segment Handler (see
[_mnemo_activateLogSeg](#_mnemo_activateLogSeg)) to be released.

The release priority are the following:

    MNEMO_ALLOC_KEEPPRIORITY0				= 0b00000000	; lowest priority
    MNEMO_ALLOC_KEEPPRIORITY1				= 0b00010000	
    MNEMO_ALLOC_KEEPPRIORITY2				= 0b00100000	; highest priority

To learn more how the release priorities are used by **MnemoSyne-X** 
please refer to [_mnemo_activateLogSeg](#_mnemo_activateLogSeg).

Only these three values are valid: the other bits of A are ignored
and a value that denotes an active segment (3) is taken as
MNEMO_ALLOC_KEEPPRIORITY2.

A successful release invalidates the Logical Segment Handler (its
*pSegHandler* becomes 0xFFFF), so it cannot be released twice, nor
release a physical segment that another Logical Segment is using
meanwhile. Releasing a handler that does not hold an active segment
(already released, never activated, or invalidated) changes nothing
and returns *MNEMO_WARN_OUTDATEDPSEGHANDLER*. The handler is valid
again after the next successful [_mnemo_activateLogSeg](#_mnemo_activateLogSeg).


### mnemo_releaseLogSegHL

    ; ----------------------------------------------------------------
    ;	- Releases segment from a logSegHandler pointed by HL
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- A: Release priority (0 - 2)
    ;	- HL: pointer to logical segment handler
    ;
    ; OUTPUTS:
    ;   - A: Error code
    ;
    ; CHANGES:
    ;   - All registers
    ; ----------------------------------------------------------------

Same as above, but the Logical Segment Handler is passed on HL.


### _mnemo_releaseAll
    ; ----------------------------------------------------------------
    ;	- Releases all active segments
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- A: Release priority (0 - 2)
    ;
    ; OUTPUTS:
    ;   - None (A is undefined)
    ;
    ; CHANGES:
    ;   - All registers but IX (and IY if MNEMO_PRESERVE_IY = 1); AUX is restored; MAIN is untouched.
    ;     Interrupts may be disabled
    ; ----------------------------------------------------------------

**_mnemo_releaseAll** will scan the physical segments pool and release
every active logical segment it finds. The release priority for all
these segments shall be passed on register A (see
[_mnemo_releaseLogSeg](#_mnemo_releaseLogSeg) for the valid values).

**_mnemo_releaseAll** does not know the Logical Segment Handlers, so
it does not invalidate them: a handler must not be released after
**_mnemo_releaseAll**, because its physical segment may be in use by
another Logical Segment by then.


### _mnemo_flushAll

    ; ----------------------------------------------------------------
    ;	- Flushes all pending, released segments to disk
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- None
    ;
    ; OUTPUTS:
    ;   - A: 0 = Success
    ;		  An error of the segment save: the flush stops there, the
    ;		  segments after it are not flushed and the failed one is still
    ;		  pending (the call can be repeated)
    ;
    ; CHANGES:
    ;   - All registers but IX (and IY if MNEMO_PRESERVE_IY = 1); AUX and MAIN are restored. Interrupts may be
    ;	  disabled
    ;   - Active segments are not flushed: only the released ones
    ; ----------------------------------------------------------------

**_mnemo_flushAll** will persist all non-persisted, released segments
with mode **MNEMO_SEGMODE_READWRITE** to disk. If the flush process
succeeds, register A is set to 0. Any other value denotes a failure.

Segments that are active (not released) are not flushed: release them
first (see [_mnemo_releaseLogSeg](#_mnemo_releaseLogSeg) and
[_mnemo_releaseAll](#_mnemo_releaseAll)). The segment that is in the
**MAIN** page when **_mnemo_flushAll** is called is back in it when the
call returns, with its content intact.

On the first error the flush stops: the segments after the failed one
are not flushed, and the failed one remains pending, so the call can
be repeated.

At the end, **_mnemo_flushAll** makes sure the buffers of the
standard persistence's open Databank file are written to disk. There
is no such final step for custom persistence routines (see
[_mnemo_setPersistence](#_mnemo_setPersistence)).


### _mnemo_readFile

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

MSX-DOS cannot read a file into a segment of a secondary mapper.
**_mnemo_readFile** does it for you: it reads the file into the payload
of an active logical segment, wherever the segment is, going through the
buffer segment of the primary mapper when needed.

#### File Transfers: an optional module

**_mnemo_readFile** and **_mnemo_writeFile** are in their own source
file, **mnemosyne-x_fileio.s**. A program that does not use them does not
link it and pays nothing for them; one that does adds about 310 bytes of
code and 17 of data (about 230 and 16 with
**MNEMO_PRIMARY_MAPPER_ONLY** = 1).

- **Linked with the program**: add **mnemosyne-x_fileio.s** to the
sources, next to the other library files, and include
**mnemosyne-x_fileio.h** (C) or **mnemosyne-x_fileio_h.s** (asm).
- **In an MDO**: uncomment the module in the MDO's *LibrarySources.txt*
and its two hook implementations in the MDO's *MDOSettings.txt*, and
declare the two hooks in the application's *MDOSettings.txt*. Asm
callers include **mnemosyne-x_fileio_mdo_h.s**.

Like the rest of the library, the module must be linked outside the
**AUX** and **MAIN** pages.

The application opens the file and positions it (MSX-DOS file handle);
**_mnemo_readFile** reads from the current position and leaves the file
positioned after the bytes read. The file is not closed.

The bytes go to the segment's payload, starting at *offset*. The
16-byte segment header is never overwritten: *offset* 0 is the first
payload byte, and an *offset* beyond the last payload byte fails with
*MNEMO_ERROR_BADOFFSET*. If *offset* + *count* goes beyond the last
payload byte, the count is capped to it. The number of bytes actually
read (fewer than requested at the end of the file; 0 at the end) is
returned in DE. On a failure, DE is 0xFF00 + the error, so C callers
can detect it.

The segment must be active (see
[_mnemo_activateLogSeg](#_mnemo_activateLogSeg)); otherwise the call
fails with *MNEMO_ERROR_SEGNOTACTIVE*. The check is the one of
[_mnemo_releaseLogSeg](#_mnemo_releaseLogSeg), so a handler must not be
used after [_mnemo_releaseAll](#_mnemo_releaseAll) either. Mark the
segment **MNEMO_SEGMODE_READWRITE** if the data must be persisted
later. The **MAIN** and **AUX** pages are
restored when the call returns.


### _mnemo_writeFile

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

The counterpart of [_mnemo_readFile](#_mnemo_readFile): it writes
*count* bytes of the segment's payload, starting at *offset*, to the
file, at its current position. The same rules apply (file handled by
the application, header never accessed, count capped to the last
payload byte, bytes transferred returned in DE).


### Far Calls: an optional module

A far call runs a routine that lives in a Logical Segment, like the
BIOS CALSLT does for slots. The segment does not need to be active, and
the call is written like a direct one.

```c
#include "mnemosyne-x_far.h"

MNEMO_FARSEG(gfxSeg, MNEMO_SEG_GFX, MNEMO_SEGMODE_READ);    // far handler
MNEMO_FAR_FUNC(unsigned int, drawSprite, (unsigned char id, unsigned int pos), gfxSeg, 0x4010);

// ...
unsigned int w = farSeg_drawSprite(3, 100);
if (mnemo_getError()) { /* the target did not run */ }
```

```asm
    .include "mnemosyne-x_far_h.s"

    MNEMO_FARSEG    _gfxSeg, 1234, MNEMO_SEGMODE_READ
    MNEMO_FARFUNC   farSeg_drawSprite, _gfxSeg, 0x4010, drawSpriteFail
```

#### Adding the module
- **Linked with MnemoSyne-X**: add **source/mnemosyne-x_far.s**.
- **With MnemoSyne-X as an MDO**: add **source/mnemosyne-x_far_mdo.s**
instead, add **source/config** to the include paths (the module must be
built with the same configuration as the MDO) and declare the hooks of
*mnemo_activateLogSeg*, *mnemo_getMainPage*, *mnemo_getAuxPage*,
*mnemo_switchMainPage* and *mnemo_switchAuxPage*.

The module is linked into the application, which pays about 330 bytes
of code and 44 of data (about 165 and 12 without same-page support).
MnemoSyne-X itself does not change.

#### Far handlers
A far handler is a plain *LOGSEGHANDLER* that starts inactive. Define it
once with **MNEMO_FARSEG** and share it with an ordinary *extern* (a
parent exports it to its MDOs through *Symbols.txt*). A Logical Segment
has one handler: a far call through a second one fails with
*MNEMO_ERROR_SEGALREADYACTIVE*. In C, the initial value needs
**GLOBALS_INITIALIZER _ON**.

A far call never releases. A segment it activates stays active for the
next calls until the application releases it with
*mnemo_releaseLogSeg*; without releases, a later activation can fail
with *MNEMO_ERROR_NOFREEPHYSSEG*. After *mnemo_releaseAll*, reset the
far handlers with **MNEMO_FAR_RESET**, or a far call jumps into whatever
the physical segment holds by then.

#### Stubs
| C | ASM | Restores the previous segment of the target page |
|---|---|---|
| MNEMO_FAR_FUNC, _VOID | MNEMO_FARFUNC | only when the immediate caller is in that page |
| MNEMO_FAR_FUNC_RESTORE, _RESTORE_VOID | MNEMO_FARFUNC_RESTORE | whenever the call changes the mapping |

The target is at any address of page 1 or 2, whichever of them is MAIN
or AUX. The C templates generate *farSeg_name* and its fail function
*farFail_name*; use each in one C file and declare the stub *extern* in
the others. An ASM stub takes a fail routine with the signature of the
target (optional when the target takes no arguments on the stack).

A plain stub only sees its immediate caller. Use a **_RESTORE** stub
whenever an outer caller may be in the target page. For example, code in
a segment of page 1 calls into page 2, and that code far calls another
segment of page 1: without restoring, the first segment is no longer
there when it is returned to.

With **MNEMO_FAR_PRESERVE_ALL** = 1, the ASM macros *MNEMO_FARFUNC_ALT*
and *MNEMO_FARFUNC_ALT_RESTORE* preserve every register: BC, IY, flags
and the alternate set too. Without them a far call preserves what a C
function call does (A, DE, HL, IX, the stack arguments and the return
values; IY with *MNEMO_PRESERVE_IY*), so use the _ALT ones for targets
that take or return values in BC or in flags.

#### Errors
A failed call does not run the target, and its return value is
meaningless. **mnemo_getError** returns the error of the first failed
call since it was last read, and clears it (0 = none): an error of
*mnemo_activateLogSeg*, or *MNEMO_ERROR_FARSTACKOVERFLOW* when more
than **MNEMO_FAR_STACK_DEPTH** restoring calls are nested. Check it
after every call whose result matters, or after a batch of them.

#### Rules
- The module, the far handlers and the CPU stack must be outside
0x4000-0xBFFF.
- Pointers given to the target (IX, IY and the hidden pointer of a
returned structure included) must not point into the page being
switched.
- A far call may leave the target page switched. A pointer to a stub is
only useful where the stub is mapped.
- Code running in MAIN must not call *mnemo_activateLogSeg* or
*mnemo_switchMainPage*; code in AUX must not call
*mnemo_switchAuxPage*.
- No far calls from interrupt routines or from load and save hooks.
- An abort that skips the returns of restoring calls (*longjmp* and the
like) leaves their entries in the side stack: call
**mnemo_farStackReset** afterwards. It does not restore the pages.
- The target gets the interrupt state of the caller, and the caller gets
the state the target left.

### Disk Hook

The disk is slow, and its driver may disable interrupts. With
**MNEMO_DISK_HOOK** = 1 the application registers a routine that is
told about it, to mute music, turn off line interrupts or show a
loading sign:

```c
void onDisk(unsigned char event) __sdcccall(1) {
    if (event == MNEMO_DISK_BEGIN) muteMusic();
    else resumeMusic();
}

mnemo_setDiskHook(onDisk);    // 0 removes it
```

The routine gets **MNEMO_DISK_BEGIN** (1) before a disk operation and
**MNEMO_DISK_END** (0) after it, also when the operation fails, with the
value in A. The operation goes on only when the routine returns. It is
not called for **TEMP** or cached segments, nor while no Databank file
is open. An activation that saves a segment and then loads another one
calls it for each. A flush or a finalize with an open Databank file
calls it even with nothing to write: MSX-DOS may then write other
pending data, such as that of the application's own files.

- Interrupts may already be disabled when it is called: never wait for
one. After **MNEMO_DISK_END** the application decides whether to enable
them (slot switches disable them too).
- It must not call the library nor make far calls, and it must be
outside 0x4000-0xBFFF. It may change every register but the alternate
set.
- It covers the standard persistence and
[_mnemo_readFile](#_mnemo_readFile) / [_mnemo_writeFile](#_mnemo_writeFile).
Custom persistence routines that use the disk call
**mnemo_diskBegin** and **mnemo_diskEnd**.
- If the user answers *Abort* to a disk error, MSX-DOS ends the program
and **MNEMO_DISK_END** does not come. An application that needs it calls
**mnemo_diskEnd** from its abort routine (BDOS function *DEFAB*); it
does nothing when no operation is in progress.
- In an MDO, uncomment the three hook implementations in the MDO's
*MDOSettings.txt* and declare them in the application's:

.

	MDO_HOOK		void|mnemo_setDiskHook|(unsigned int)
	MDO_HOOK		void|mnemo_diskBegin|(void)
	MDO_HOOK		void|mnemo_diskEnd|(void)

Through the hook, the routine is passed as a number:
**mnemo_setDiskHook_hook((unsigned int) onDisk)**.

### _mnemo_switchAuxPage

    ; ----------------------------------------------------------------
    ;	- Enable a segment from a Segment Handler in aux page
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- HL: pointer to Segment handler
    ;
    ; OUTPUTS:
    ;   - None
    ;
    ; CHANGES:
    ;   - All registers
    ;   - Interrupts disabled if a slot change was needed
    ; ----------------------------------------------------------------

**_mnemo_switchAuxPage** will make the Logical Segment associated with
the Logical Segment Handler passed on HL available on **MnemoSyne-X**'s
**AUX** page (see [Page Structure Section](#page-structure)).
It selects a slot only if the segment's mapper is not the one already
selected in that page, and then returns with interrupts disabled (see
[Slot Selection Section](#slot-selection) and
[Interrupts Section](#interrupts)). Execute EI afterwards if needed.

The handler is not validated. A Logical Segment Handler can be passed
(it starts with a Segment Handler), but only while its segment is
active: after the release, it still maps the physical segment, which
may hold other data by then.


### _mnemo_switchMainPage

    ; ----------------------------------------------------------------
    ;	- Enable a segment from a Segment Handler in main page
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- HL: pointer to Segment handler
    ;
    ; OUTPUTS:
    ;   - None
    ;
    ; CHANGES:
    ;   - All registers
    ;   - Interrupts disabled if a slot change was needed
    ; ----------------------------------------------------------------

**_mnemo_switchMainPage** will make the Logical Segment associated with
the Logical Segment Handler passed on HL available on **MnemoSyne-X**'s
**MAIN** page (see [Page Structure Section](#page-structure)).
It selects a slot only if the segment's mapper is not the one already
selected in that page, and then returns with interrupts disabled (see
[Slot Selection Section](#slot-selection) and
[Interrupts Section](#interrupts)). Execute EI afterwards if needed.

The handler is not validated. A Logical Segment Handler can be passed
(it starts with a Segment Handler), but only while its segment is
active: after the release, it still maps the physical segment, which
may hold other data by then.


### _mnemo_getAuxPage

    ; ----------------------------------------------------------------
    ;	- Get the physical segment mapped in the aux page
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- None
    ;
    ; OUTPUTS:
    ;   - DE: SEGHANDLER of the current AUX page mapping
    ;		  (E: segment number, D: slot ID formatted F000SSPP),
    ;
    ; CHANGES:
    ;   - AF, BC, DE, H
    ; ----------------------------------------------------------------

**_mnemo_getAuxPage** returns the physical segment currently mapped in
**MnemoSyne-X**'s **AUX** page (see [Page Structure Section](#page-structure))
as a SEGHANDLER in DE, so that it can be stored with a single
`ld (pSegHandler), de` and mapped back later with
[_mnemo_switchAuxPage](#_mnemo_switchauxpage). It does not change the
interrupt state. The value is a snapshot of the physical mapping: if the
page holds a Logical Segment that is released and reused before the
snapshot is mapped back, the new contents will be mapped. To come back
to a Logical Segment later, keep its Logical Segment Handler instead.

D holds the slot ID only (F000SSPP). The *mapperSlot* byte of a Logical
Segment Handler also holds the release priority and flush flag (bits 4 to
6), so mask it with MNEMO_SLOTID_MASK before comparing it with D.

### _mnemo_getMainPage

    ; ----------------------------------------------------------------
    ;	- Get the physical segment mapped in the main page
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- None
    ;
    ; OUTPUTS:
    ;   - DE: SEGHANDLER of the current MAIN page mapping
    ;		  (E: segment number, D: slot ID formatted F000SSPP),
    ;
    ; CHANGES:
    ;   - AF, BC, DE, H
    ; ----------------------------------------------------------------

**_mnemo_getMainPage** returns the physical segment currently mapped in
**MnemoSyne-X**'s **MAIN** page (see [Page Structure Section](#page-structure))
as a SEGHANDLER in DE, so that it can be stored with a single
`ld (pSegHandler), de` and mapped back later with
[_mnemo_switchMainPage](#_mnemo_switchmainpage). It does not change the
interrupt state. The value is a snapshot of the physical mapping: if the
page holds a Logical Segment that is released and reused before the
snapshot is mapped back, the new contents will be mapped. To come back
to a Logical Segment later, keep its Logical Segment Handler instead.

D holds the slot ID only (F000SSPP). The *mapperSlot* byte of a Logical
Segment Handler also holds the release priority and flush flag (bits 4 to
6), so mask it with MNEMO_SLOTID_MASK before comparing it with D.

### _mnemo_getManagedSegments
    ; ----------------------------------------------------------------
    ;	- Get number of Managed Physical Segments
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- None
    ;
    ; OUTPUTS:
    ;   - DE: number of Managed Physical Segments
    ;
    ; CHANGES:
    ;   - Nothing
    ; ----------------------------------------------------------------

**_mnemo_getManagedSegments** will return the number of Physical 
Segments reserved to manage logical segments.


### _mnemo_getUsedSegments
    ; ----------------------------------------------------------------
    ;	- Get number of Used Managed Physical Segments
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- None
    ;
    ; OUTPUTS:
    ;   - DE: number of Used Managed Physical Segments
    ;
    ; CHANGES:
    ;   - Nothing
    ; ----------------------------------------------------------------

**_mnemo_getUsedSegments** will return the number of Physical 
Segments in use to manage logical segments.


### _mnemo_getFreeSegments
    ; ----------------------------------------------------------------
    ;	- Get number of Free Managed Physical Segments
    ; ----------------------------------------------------------------
    ; INPUTS:
    ;	- None
    ;
    ; OUTPUTS:
    ;   - DE: Number of free segments
    ;
    ; CHANGES:
    ;   - HL
    ; ----------------------------------------------------------------

**_mnemo_getFreeSegments** will return the number of free Physical 
Segments. When no free Physical Segments are available, attempts
to allocate new Logical Segments with
[_mnemo_activateLogSeg](#_mnemo_activateLogSeg) will fail.

---

## Configuration

**MnemoSyne-X** build and operation may be configured with some
settings in the **mnemosyne-x_config_h.s** file.

The possible configurations are:

### MNEMO_MAIN_SWAP_PAGE
This defines **MnemoSyne-X** **MAIN** page (please check
[Page Structure Section](#page-structure)), which can be page 1 or 2.
A value "1" will make **MAIN** page 1, and **AUX** page 2. Anything
else will make **MAIN** page 2 and **AUX** page 1.

### MNEMO_INDEX_SEGMENTS
This determines how many physical segments will be allocated to
manage Logical Segments. Every physical segment will hold 8k Logical
Segments, which corresponds to 128Mbytes of Virtual Memory.
The minimum valid value is 1 physical segment, for an operation of
8k Logical Segments and a total of 128Mbytes of Virtual Memory. The
maximum value is 8 physical segments, for an operation of 64k segments
(minus one, since segment Number 0xFFFF is used by **MnemoSyne-X** as
an indicator of invalid Logical Segment) and a total of 1Gbytes of 
Virtual Memory.

### MNEMO_PRIMARY_MAPPER_ONLY
**MNEMO_PRIMARY_MAPPER_ONLY** determines whether **MnemoSyne-X** will
use secondary RAM mappers or not. A value 0 will make **MnemoSyne-X**
use all RAM memory mappers it finds. 1 will restrict **MnemoSyne-X**
to use only the primary mapper.

Using all mappers available will bring memory swaps to a minimum, but
segment allocation, release and switch operations will be slightly
heavier, and **MnemoSyne-X** subsystem footprint will be slightly
bigger.
Using the primary mappers only will make **MnemoSyne-X** footprint
slightly smaller and operations will be slightly slower, but memory
swap will be maximized. Limiting to primary mapper may also be even
more performatic on the Turbo Rs, since their primary mapper is
reasonably faster.

### MNEMO_MAX_PHYSICAL_SEGMENTS
If, for any reason, the programmer wants to establish an upper limit
for the number of physical segments available to the Virtual Memory
system, this can be configured in **MNEMO_MAX_PHYSICAL_SEGMENTS**.
The possible values for this setting is from 1 to 3072 (that is,
48Mbytes max of physical RAM).

### MNEMO_FAR_SAME_PAGE_SUPPORT
1 (default) = the target of a [far call](#far-calls-an-optional-module)
may be in the page of a caller. With 0 the code that restores segments
and the _RESTORE stubs are not built.

### MNEMO_FAR_PRESERVE_ALL
1 = adds the far calls that preserve every register. Default 0.

### MNEMO_FAR_STACK_DEPTH
Number of nested far calls that restore a segment (4 bytes each).
Default 8.

### MNEMO_DISK_HOOK
1 = builds the [disk hook](#disk-hook). Default 0: it costs nothing.

### MNEMO_PRESERVE_IY
By default **MnemoSyne-X** may return with the IY register changed:
the BIOS, the BDOS and the persistence routines it calls do not
guarantee it, and custom persistence routines may change it freely.
With **MNEMO_PRESERVE_IY** = 1 every routine that can change IY
(**_mnemo_init**, **_mnemo_finalize**, **_mnemo_activateLogSeg**,
**_mnemo_releaseLogSeg**, **mnemo_releaseLogSegHL**,
**_mnemo_releaseAll**, **_mnemo_flushAll** and the slot selection of
**_mnemo_switchAuxPage** and **_mnemo_switchMainPage**) saves IY on
entry and restores it before returning. The cost is two stack
operations per call (one around the slot selection in the switch
routines); the default is 0, and a config file without the setting
also means 0. IX is always preserved by the routines that document it.

---

## Dirty Operations
Dirty operations are dangerous, but significantly faster segment/slot switch
operations.

Don't use Dirty Operations yet. They were implemented but not tested in any way.
They are already included in the pack for the curious and for the masochists only.

---

## Final notes

- There currently is no way of deleting segments within Databanks. Data may be 
"erased" by overriding a segment with new data or with junk data.

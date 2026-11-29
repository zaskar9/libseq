# Who reads and writes which word of the data segment: TTSSEQ 1.01

This table closes question S1 of `../code-reading.md`. It joins three things:

- [code] For every routine of the DLL, the fixed addresses of the data segment it reads, tests or writes, and the exported
  functions from which the routine is reached. Only addresses, sizes and function names were kept.
- [watch] The whole data segment (50784 bytes), read in each of the 21 states of the state matrix at the place where the matrix makes its calls.
- [watch] All 136 suites run under watch: which bytes each call changed.

The full lists are in `access-101.tsv` (one line for each word, with every function, state and suite).

## The verdicts

| Verdict | Words | Meaning |
|---|---|---|
| matrix | 114 | The word differs from its value in the state `open` in at least one state of the matrix. Every function is called with it at another value. |
| suites | 120 | The same in all states of the matrix, but calls in the suites change it. |
| inside a call only | 5 | Set and put back inside one call. Nothing can be seen of it between two calls. |
| interrupt side only | 3 | Set by the timer or the input routine and used up by the next one. Not seen at a call. |
| a half never needed | 16 | The upper half of a 32-bit number that stays below 65,536 in all suites, or the offset half of a pointer, which is always 0. |
| dead | 13 | Written, but no code that anything reaches reads it; or read, but nothing reaches the code that writes it. |
| fixed | 7 | A fixed entry of a table. |
| table | 6 | Not a word of its own: part of a table, reached by an index or a block copy. |

284 words in all. "Written from" and "read from" name the exported functions that reach the code. `(interrupt side)` stands for
`TimerTrap`, `RxTrap` and the routines they reach through stored addresses; `(file chunk routines)` for the routines a load or a save calls for
each chunk; `(a routine nothing calls)` for code no call leads to.

## Words that neither the matrix nor the suites vary

Each was read in the code [code]. None has a suite, because nothing can be seen of them from outside.

| Address | Size | Verdict | What it is | Written from | Read from |
|---|---|---|---|---|---|
| 01E8 | 2 | a half never needed | the offset half of a pointer to a buffer; the buffer is held only inside a call | 4 functions | 4 functions, (interrupt side) |
| 02A6 | 2 | inside a call only | a "busy" flag, set and cleared inside one call (a chase) | `SeqIdle`, `SeqReceiveSysxBank`, `SeqSendSysxBank` | 17 functions, (file chunk routines), (interrupt side) |
| 02A8 | 2 | inside a call only | the MIDI Clocks that come due while 02A6 is set; they are sent when it is cleared. Virtual time lets no tick fall inside a call | `SeqIdle`, `SeqReceiveSysxBank`, `SeqSendSysxBank`, (interrupt side) | `SeqIdle`, `SeqReceiveSysxBank`, `SeqSendSysxBank`, (interrupt side) |
| 02C4 | 2 | dead | a mask of 16 channels tested for every input message; always FFFF: nothing reaches the routine that sets it | (a routine nothing calls) | (interrupt side) |
| 02D4 | 2 | dead | set once at the opening from an option; no code reads it | `SeqConfigMidi`, `SeqOpen` | none |
| 02D8 | 2 | interrupt side only | time code: a position has been taken; set by the input side and cleared at the next timer tick | 5 functions, (interrupt side) | (interrupt side) |
| 02EE | 2 | dead | time code: a Full Frame message has come and waits for the next quarter frame. The input routine never sees such a message whole, so nothing sets it (`ttsseq-api.md`, Full Frame messages) | (interrupt side) | (interrupt side) |
| 02F0 | 2 | dead | error bits the input side sets; the routine that reads and clears them is reached by nothing | (a routine nothing calls), (interrupt side) | (a routine nothing calls), (interrupt side) |
| 02F2 | 2 | dead | the upper half of the same | (a routine nothing calls) | (a routine nothing calls) |
| 035A | 2 | inside a call only | a counter of the output routine against being entered twice | 17 functions, (file chunk routines), (interrupt side) | 17 functions, (file chunk routines), (interrupt side) |
| 035E | 2 | dead | a count of input notes held; the routine that reads it is reached by nothing | `SeqStepRecSetup`, (interrupt side) | (interrupt side) |
| 0DA0 | 2 | fixed | the first entry of the table of sounding notes of a playback; always zero | (interrupt side) | none |
| 0DA2 | 2 | fixed | the same | (interrupt side) | none |
| 0DA9 | 2 | fixed | part of the table at 0DA0, read at a fixed place | none | (interrupt side) |
| 0DAC | 1 | fixed | the same | none | (interrupt side) |
| 0DAD | 1 | fixed | the same | none | (interrupt side) |
| 14A2 | 2 | table | the start of a table; only its address is taken | none | none |
| 26BA | 2 | a half never needed | the offset half of a pointer | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart` | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) |
| 26BE | 2 | a half never needed | the offset half of a pointer | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart` | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) |
| 412E | 2 | a half never needed | the upper half of the word at 412C | none | (interrupt side) |
| 4134 | 2 | table | part of a record that a block copy fills | none | (interrupt side) |
| 4136 | 2 | table | the same | none | (interrupt side) |
| 4338 | 2 | a half never needed | the upper half of the take's room; needs 65,536 events | `SeqRecordStart`, `SeqStepRecSetup` | 5 functions, (interrupt side) |
| 4340 | 2 | a half never needed | the upper half of the take's count; needs 65,536 events | 4 functions, (interrupt side) | 7 functions, (interrupt side) |
| 4348 | 2 | a half never needed | the upper half of a time of the take; needs a tick of 65,536 or more at a start | `SeqRecordStart` | `SeqRecordCleanup`, `SeqRecordStart`, `SeqStepRecSetup` |
| 434C | 2 | a half never needed | the upper half of a time of the take; the same | `SeqRecordStart` | `SeqRecordCleanup` |
| 4350 | 2 | a half never needed | the upper half of a time of the take; the same | `SeqRecordStart` | `SeqRecordCleanup`, `SeqRecordStart` |
| 435A | 2 | a half never needed | the upper half of a file position; needs a file of 65,536 bytes | 9 functions, (file chunk routines) | 9 functions, (file chunk routines) |
| 435E | 2 | a half never needed | the upper half of a file length; the same | 9 functions, (file chunk routines) | 9 functions, (file chunk routines) |
| 4360 | 2 | a half never needed | the offset half of a pointer to the memory of a file | 7 functions, (file chunk routines) | 8 functions, (file chunk routines) |
| 4364 | 2 | a half never needed | the offset half of a pointer to the file buffer | 6 functions | 9 functions, (file chunk routines) |
| 4384 | 2 | inside a call only | a value one file routine hands to the next | `SeqLoadCakewalkFile` | (file chunk routines) |
| 4390 | 2 | a half never needed | the upper half of a time in a file | `SeqSaveCakewalkFile` | (file chunk routines) |
| 4392 | 2 | dead | written by a file routine; no code reads it | `SeqSaveCakewalkFile` | none |
| 4394 | 2 | dead | the same | `SeqSaveCakewalkFile` | none |
| 43A0 | 2 | dead | written by a file routine; no code reads it | `SeqSaveCakewalkFile` | none |
| 43A2 | 2 | dead | the same | `SeqSaveCakewalkFile` | none |
| 43A8 | 1 | dead | the same | `SeqSaveCakewalkFile` | none |
| 43AA | 2 | dead | the same | `SeqSaveCakewalkFile` | none |
| 43B2 | 2 | fixed | the first entry of the table of sounding notes of a MIDI file save; always zero | `SeqSaveMidiFile` | none |
| 43B4 | 2 | fixed | the same | `SeqSaveMidiFile` | none |
| 4532 | 2 | inside a call only | the number of entries of that table; zero again when the save ends | `SeqSaveMidiFile` | `SeqSaveMidiFile` |
| 4534 | 1 | table | part of a record that a block copy fills | none | `SeqLoadMidiFile` |
| 4536 | 1 | table | the same | none | `SeqLoadMidiFile` |
| 4538 | 1 | table | the same | none | `SeqLoadMidiFile` |
| 656E | 1 | dead | a byte the input side keeps; the routine that reads it is reached by nothing | (interrupt side) | (a routine nothing calls) |
| 767C | 2 | interrupt side only | where the next message enters the queue of the output routine (64 entries) | 17 functions, (file chunk routines), (interrupt side) | 17 functions, (file chunk routines), (interrupt side) |
| 767E | 2 | interrupt side only | where the next message leaves it; the two are equal between calls | 17 functions, (file chunk routines), (interrupt side) | 17 functions, (file chunk routines), (interrupt side) |
| 79A6 | 2 | a half never needed | the offset half of a pointer | `SeqReceiveSysxBank` | `SeqReceiveSysxBank`, (interrupt side) |
| BE46 | 2 | a half never needed | the upper half of a chunk length of a MIDI file; needs a chunk of 65,536 bytes | `SeqLoadMidiFile` | `SeqLoadMidiFile` |

## Words that only the suites vary

The matrix never calls its functions with these at another value. The suites named in `access-101.tsv` do change them.
Those read by exported functions are the candidates for further states of the matrix.

| Address | Size | Meaning | Written from | Read from | Calls that changed it |
|---|---|---|---|---|---|
| 0056 | 2 | the first-opening flag | `SeqOpen` | `SeqOpen` | `SeqOpen` |
| 01D4 | 2 |  | `SeqConfigMidi`, `SeqOpen` | `SeqReceiveSysxBank` | `SeqOpen` |
| 01D6 | 2 |  | `SeqConfigMidi`, `SeqOpen` | `SeqReceiveSysxBank` | `SeqOpen` |
| 01DC | 2 |  | `SeqIdle`, `SeqSetPlayingSeq` | 19 functions, (file chunk routines), (interrupt side) | `SeqIdle`, `SeqSetPlayingSeq` |
| 01DE | 2 |  | `SeqIdle`, `SeqSetStandbySeq` | `SeqIdle` | `SeqIdle`, `SeqSetStandbySeq` |
| 01E4 | 2 |  | `SeqConfigMidi`, `SeqOpen` | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | `SeqOpen` |
| 01E6 | 2 | the engine is up | `SeqConfigMidi`, `SeqOpen` | `SeqClose`, `SeqConfigMidi`, `WEP` | `SeqOpen` |
| 01F6 | 2 | the file error | 6 functions, (file chunk routines) | 7 functions, (file chunk routines) | 5 functions |
| 02AA | 2 |  | 4 functions | 20 functions, (file chunk routines), (interrupt side) | `SeqOpen`, `SeqSetPlayingSeq` |
| 02AC | 2 |  | 4 functions | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | `SeqOpen`, `SeqSetPlayingSeq` |
| 02B0 | 2 | the clock's tempo ratio, in 64ths | 6 functions | 4 functions | 4 functions |
| 02B2 | 2 |  | 5 functions, (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | `SeqPlayStart` |
| 02B8 | 2 |  | `SeqLoadCakewalkFile`, `SeqSetSeqParam`, (file chunk routines) | `SeqGetSeqParam`, `SeqSaveCakewalkFile`, (interrupt side) | `SeqSetSeqParam` |
| 02BA | 2 | the metronome: the MIDI clocks of a beat | 12 functions, (interrupt side) | (a routine nothing calls), (interrupt side) | `SeqClose`, `SeqPlayStart`, `SeqSetMeter` |
| 02C0 | 2 |  | 4 functions, (file chunk routines), (interrupt side) | 5 functions, (a routine nothing calls), (interrupt side) | `SeqSetPlayingSeq`, `SeqSetSeqParam` |
| 02C2 | 1 |  | 4 functions, (file chunk routines), (interrupt side) | (a routine nothing calls), (interrupt side) | `SeqLoadCakewalkFile`, `SeqSetPlayingSeq`, `SeqSetSeqParam` |
| 02C6 | 2 |  | 4 functions, (file chunk routines), (interrupt side) | (a routine nothing calls), (interrupt side) | `SeqLoadCakewalkFile`, `SeqSetPlayingSeq`, `SeqSetSeqParam` |
| 02C8 | 2 |  | `SeqLoadCakewalkFile`, `SeqSetSeqParam`, (file chunk routines) | `SeqGetSeqParam`, `SeqSaveCakewalkFile`, (interrupt side) | `SeqLoadCakewalkFile`, `SeqSetSeqParam` |
| 02CA | 2 |  | 4 functions, (file chunk routines), (interrupt side) | (a routine nothing calls), (interrupt side) | `SeqSetSeqParam` |
| 02CC | 2 |  | 4 functions, (file chunk routines), (interrupt side) | (a routine nothing calls), (interrupt side) | `SeqLoadCakewalkFile`, `SeqSetPlayingSeq`, `SeqSetSeqParam` |
| 02CE | 1 |  | 4 functions, (file chunk routines), (interrupt side) | (a routine nothing calls), (interrupt side) | `SeqLoadCakewalkFile`, `SeqSetPlayingSeq`, `SeqSetSeqParam` |
| 02CF | 1 |  | 4 functions, (file chunk routines), (interrupt side) | (a routine nothing calls), (interrupt side) | `SeqLoadCakewalkFile`, `SeqSetSeqParam` |
| 02D0 | 1 |  | `SeqConfigMidi`, `SeqOpen` | `SeqConfigMidi`, `SeqOpen` | `SeqOpen` |
| 02D2 | 2 | the engine's copy of the output count | `SeqConfigMidi`, `SeqOpen` | 17 functions, (file chunk routines), (interrupt side) | `SeqOpen` |
| 02DA | 2 | the SMPTE offset set last, in frames: by `SeqSetFrameOfs` on any sequence and by a Cakewalk load; unchanged by `SeqCreateSeq`, `SeqDestroySeq`, `SeqSetPlayingSeq`, `SeqClose`, `SeqOpen`. T at a lock counts from it | `SeqSetFrameOfs`, (file chunk routines) | (interrupt side) | `SeqLoadCakewalkFile`, `SeqSetFrameOfs` |
| 02DC | 2 |  | `SeqSetFrameOfs`, (file chunk routines) | (interrupt side) | `SeqLoadCakewalkFile`, `SeqSetFrameOfs` |
| 02E0 | 2 |  | `SeqSetFps`, (file chunk routines) | 5 functions, (a routine nothing calls), (interrupt side) | `SeqLoadCakewalkFile`, `SeqSetFps` |
| 02EC | 1 | time code: 4 when the frame of the label at the lock is odd | (interrupt side) | (interrupt side) | `SeqPlayStart` |
| 035C | 2 |  | (interrupt side) | (a routine nothing calls) | `SeqRecordStart` |
| 0360 | 1 |  | (interrupt side) | (interrupt side) | `SeqPlayStart` |
| 0362 | 2 |  | `SeqConfigMidi`, `SeqOpen`, `SeqSetFps`, (file chunk routines) | `SeqConfigMidi`, `SeqOpen`, `SeqSetFps`, (file chunk routines) | `SeqOpen` |
| 0364 | 2 |  | `SeqConfigMidi`, `SeqOpen`, `SeqSetFps`, (file chunk routines) | `SeqConfigMidi`, `SeqOpen`, `SeqSetFps`, (file chunk routines) | `SeqOpen` |
| 0366 | 2 |  | `SeqConfigMidi`, `SeqOpen`, `ord167`, (a routine nothing calls) | 10 functions, (interrupt side) | `SeqOpen` |
| 0812 | 2 |  | 9 functions | 6 functions | 5 functions |
| 0814 | 2 | the timer runs | 8 functions | 8 functions | 4 functions |
| 14A0 | 2 |  | `SeqConfigMidi`, `SeqOpen` | `SeqIdle`, `SeqReceiveSysxBank`, `SeqSendSysxBank` | `SeqOpen` |
| 3EDE | 2 |  | (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | `SeqPlayStart` |
| 3EE0 | 2 |  | `SeqIdle` | `SeqIdle` | `SeqIdle` |
| 3F28 | 2 |  | `SeqIdle` | `SeqIdle` | `SeqIdle` |
| 4330 | 2 |  | `SeqStepRecSetup`, `SeqStepRecTerm` | (interrupt side) | `SeqStepRecSetup`, `SeqStepRecTerm` |
| 4332 | 2 | the take's time: the tick of the last message recorded | `SeqRecordStart`, `SeqStepRecParams`, `SeqStepRecSetup`, (interrupt side) | 4 functions, (interrupt side) | `SeqRecordStart`, `SeqStepRecParams` |
| 4334 | 2 |  | `SeqRecordStart`, `SeqStepRecParams`, `SeqStepRecSetup`, (interrupt side) | (interrupt side) | `SeqStepRecParams` |
| 433E | 2 | the number of events of the take | 4 functions, (interrupt side) | 7 functions, (interrupt side) | 4 functions |
| 4342 | 2 |  | `SeqStepRecParams` | (interrupt side) | `SeqStepRecParams` |
| 4344 | 1 |  | `SeqStepRecParams` | (interrupt side) | `SeqStepRecParams` |
| 434A | 2 |  | `SeqRecordStart` | `SeqRecordCleanup` | `SeqRecordStart` |
| 434E | 2 |  | `SeqRecordStart` | `SeqRecordCleanup`, `SeqRecordStart` | `SeqRecordStart` |
| 4352 | 2 |  | `SeqRecordCleanup`, `SeqRecordStart` | `SeqRecordCleanup`, `SeqRecordStart` | `SeqRecordCleanup`, `SeqRecordStart` |
| 4353 | 1 |  | none | `SeqRecordStart` | `SeqRecordCleanup`, `SeqRecordStart` |
| 4354 | 2 |  | `SeqRecordStart` | `SeqRecordCleanup` | `SeqRecordStart` |
| 4356 | 2 |  | `SeqRecordStart` | `SeqRecordCleanup` | `SeqRecordStart` |
| 4362 | 2 |  | 7 functions, (file chunk routines) | 8 functions, (file chunk routines) | `SeqSaveCakewalkFile`, `SeqSaveMidiFile` |
| 436A | 2 |  | 6 functions | 8 functions, (file chunk routines) | 4 functions |
| 4374 | 2 |  | none | `SeqLoadCakewalkFile`, (file chunk routines) | `SeqLoadCakewalkFile` |
| 4378 | 2 |  | `SeqSaveCakewalkFile`, `SeqSaveMidiFile` | none | `SeqSaveCakewalkFile`, `SeqSaveMidiFile` |
| 4386 | 2 |  | `SeqLoadMidiFile`, (file chunk routines) | `SeqLoadMidiFile`, (file chunk routines) | `SeqLoadCakewalkFile`, `SeqLoadMidiFile` |
| 4388 | 2 |  | `SeqLoadMidiFile`, (file chunk routines) | `SeqLoadMidiFile`, (file chunk routines) | `SeqLoadCakewalkFile`, `SeqLoadMidiFile` |
| 438A | 1 |  | `SeqLoadMidiFile`, (file chunk routines) | `SeqLoadMidiFile`, (file chunk routines) | `SeqLoadCakewalkFile`, `SeqLoadMidiFile` |
| 438B | 1 |  | `SeqLoadMidiFile`, (file chunk routines) | `SeqLoadMidiFile`, (file chunk routines) | `SeqLoadCakewalkFile`, `SeqLoadMidiFile` |
| 438C | 2 |  | `SeqLoadMidiFile`, (file chunk routines) | none | `SeqLoadCakewalkFile`, `SeqLoadMidiFile` |
| 438E | 2 |  | `SeqSaveCakewalkFile` | (file chunk routines) | `SeqLoadCakewalkFile`, `SeqSaveCakewalkFile` |
| 4396 | 2 |  | `SeqSaveCakewalkFile` | (file chunk routines) | `SeqLoadCakewalkFile`, `SeqSaveCakewalkFile` |
| 43A4 | 2 |  | `SeqSaveCakewalkFile` | (file chunk routines) | `SeqLoadCakewalkFile`, `SeqSaveCakewalkFile` |
| 43A6 | 1 |  | `SeqSaveCakewalkFile` | (file chunk routines) | `SeqLoadCakewalkFile`, `SeqSaveCakewalkFile` |
| 43A7 | 1 |  | `SeqSaveCakewalkFile` | (file chunk routines) | `SeqLoadCakewalkFile`, `SeqSaveCakewalkFile` |
| 43AC | 2 |  | `SeqSaveCakewalkFile` | (file chunk routines) | `SeqLoadCakewalkFile`, `SeqSaveCakewalkFile` |
| 43AE | 1 |  | `SeqSaveCakewalkFile` | (file chunk routines) | `SeqLoadCakewalkFile`, `SeqSaveCakewalkFile` |
| 43AF | 1 |  | `SeqSaveCakewalkFile` | (file chunk routines) | `SeqLoadCakewalkFile`, `SeqSaveCakewalkFile` |
| 43B0 | 1 |  | `SeqSaveCakewalkFile` | (file chunk routines) | `SeqLoadCakewalkFile`, `SeqSaveCakewalkFile` |
| 43B8 | 2 |  | none | `SeqSaveMidiFile` | `SeqSaveMidiFile` |
| 43BA | 2 |  | none | `SeqSaveMidiFile` | `SeqSaveMidiFile` |
| 43BC | 1 |  | none | `SeqSaveMidiFile` | `SeqSaveMidiFile` |
| 43BD | 1 |  | none | `SeqSaveMidiFile` | `SeqSaveMidiFile` |
| 4535 | 1 |  | none | `SeqLoadMidiFile` | `SeqLoadMidiFile` |
| 4537 | 1 |  | none | `SeqLoadMidiFile` | `SeqLoadMidiFile` |
| 4539 | 1 |  | none | `SeqLoadMidiFile` | `SeqLoadMidiFile` |
| 453A | 2 |  | `SeqLoadMidiFile` | `SeqLoadMidiFile`, (file chunk routines) | `SeqLoadMidiFile` |
| 453C | 2 |  | none | `SeqLoadMidiFile`, (file chunk routines) | `SeqLoadMidiFile` |
| 4544 | 2 |  | (interrupt side) | (interrupt side) | `SeqPlayStart` |
| 4546 | 2 |  | (interrupt side) | (interrupt side) | `SeqPlayStart` |
| 454C | 1 |  | (interrupt side) | (interrupt side) | `SeqPlayStart` |
| 454D | 1 |  | (interrupt side) | (interrupt side) | `SeqPlayStart`, `SeqRecordStart` |
| 4550 | 2 |  | (interrupt side) | (interrupt side) | `SeqPlayStart` |
| 655C | 2 |  | `SeqConfigMidi`, `SeqOpen` | 5 functions, (interrupt side) | `SeqLoadCakewalkFile`, `SeqSetSeqParam` |
| 655E | 2 |  | `SeqConfigMidi`, `SeqOpen` | 5 functions, (interrupt side) | 4 functions |
| 6560 | 2 |  | `SeqConfigMidi`, `SeqOpen` | 5 functions, (interrupt side) | 4 functions |
| 6562 | 2 |  | `SeqConfigMidi`, `SeqOpen` | (interrupt side) | 4 functions |
| 6564 | 2 |  | `SeqConfigMidi`, `SeqOpen` | (interrupt side) | 4 functions |
| 6570 | 2 |  | 5 functions, (interrupt side) | (interrupt side) | `SeqPlayStart` |
| 6574 | 2 |  | (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | `SeqPlayStart` |
| 7576 | 2 |  | 5 functions, (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (a routine nothing calls), (interrupt side) | `SeqIdle` |
| 7578 | 2 |  | 5 functions, (interrupt side) | (interrupt side) | `SeqIdle` |
| 757A | 2 | the driver is open | `SeqConfigMidi`, `SeqOpen` | 4 functions | `SeqOpen` |
| 76DA | 2 | by how many quarter frames the last one moved the count: its piece less the count, modulo 8, between -3 and 4 [code] (0 and 1 in step; -2, 2 and 3 after gaps) | (interrupt side) | (interrupt side) | `SeqGetNow`, `SeqPlayStart` |
| 76DE | 2 |  | `SeqConfigMidi`, `SeqOpen`, `ord167` | (interrupt side) | `SeqOpen` |
| 76E0 | 2 |  | `SeqConfigMidi`, `SeqOpen`, `ord167` | (interrupt side) | `SeqOpen` |
| 79A0 | 2 |  | `SeqReceiveSysxBank` | `SeqReceiveSysxBank` | `SeqReceiveSysxBank` |
| 79A4 | 2 |  | (interrupt side) | `SeqReceiveSysxBank`, (interrupt side) | `SeqReceiveSysxBank` |
| 79AA | 2 |  | 10 functions, (interrupt side) | (interrupt side) | 4 functions |
| 79AC | 2 |  | 10 functions, (interrupt side) | (interrupt side) | 4 functions |
| 79B4 | 2 |  | 6 functions | (interrupt side) | `SeqOpen`, `SeqSetPlayingSeq` |
| 79B6 | 2 |  | 6 functions | (interrupt side) | `SeqOpen`, `SeqSetPlayingSeq` |
| 79B8 | 2 |  | 6 functions | (interrupt side) | `SeqOpen`, `SeqSetPlayingSeq` |
| 79BA | 2 |  | 6 functions | (interrupt side) | `SeqOpen`, `SeqSetPlayingSeq` |
| 79C6 | 2 | the clock's ppq | 4 functions | 9 functions | `SeqOpen`, `SeqSetPlayingSeq` |
| 79C8 | 2 |  | 6 functions | 8 functions | `SeqOpen` |
| 79CA | 2 |  | 6 functions | (interrupt side) | `SeqOpen` |
| 79D0 | 2 |  | 6 functions | 9 functions | `SeqOpen` |
| 79D2 | 2 | the timer's period in ms (10) | 6 functions | 6 functions, (interrupt side) | `SeqOpen` |
| 79D8 | 2 |  | 6 functions, (interrupt side) | (interrupt side) | `SeqPlayStart`, `SeqRecordStart` |
| 79DC | 2 | 8 times 79E8 [code] | 9 functions, (interrupt side) | (interrupt side) | 7 functions |
| 79DE | 2 |  | 9 functions, (interrupt side) | (interrupt side) | 7 functions |
| 79E4 | 2 | 128 times 79E8 (153,600,000; 115,200,000; 229,200,000): the span after which the code's speed is measured again [code] | 9 functions, (interrupt side) | (interrupt side) | 7 functions |
| 79E6 | 2 |  | 9 functions, (interrupt side) | (interrupt side) | 7 functions |
| 79E8 | 2 | what the timer adds to T at a run: 1,200,000 for code at its own speed, 900,000 after a chase of code at 0.75 times, 1,790,625 at 1.5 times | 9 functions, (interrupt side) | (interrupt side) | 7 functions |
| 79EA | 2 |  | 9 functions, (interrupt side) | (interrupt side) | 7 functions |
| 7A22 | 2 |  | `SeqConfigMidi`, `SeqOpen` | 5 functions, (interrupt side) | `SeqOpen` |
| BE3C | 2 |  | `SeqConfigMidi`, `SeqOpen` | 5 functions, (interrupt side) | `SeqOpen` |
| BE44 | 2 |  | `SeqLoadMidiFile` | `SeqLoadMidiFile` | `SeqLoadMidiFile` |
| BE48 | 2 |  | `SeqConfigMidi`, `SeqOpen` | (interrupt side) | `SeqOpen` |

## Words that differ between states of the matrix

| Address | Size | Meaning | Written from | Read from | States that differ from `open` |
|---|---|---|---|---|---|
| 01D8 | 2 |  | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | 12 states |
| 01DA | 2 |  | `SeqLoadCakewalkFile`, `SeqSetSrcClock` | 9 functions, (interrupt side) | 6 states |
| 01E0 | 2 |  | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | none | 15 states |
| 01E2 | 2 | a count-in's countdown: the ticks it has left | `SeqRecordStart`, (interrupt side) | `SeqRecordStart`, (interrupt side) | countin |
| 01EA | 2 |  | 4 functions | 4 functions, (interrupt side) | 5 states |
| 01EC | 2 |  | 5 functions | none | 6 states |
| 01EE | 2 |  | `SeqStepRecSetup`, `SeqStepRecTerm` | (interrupt side) | steprec |
| 0294 | 2 |  | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | 5 functions, (interrupt side) | 12 states |
| 0296 | 2 |  | 5 functions, (interrupt side) | (interrupt side) | clockplay, clockrec, codeplay, coderec |
| 0298 | 2 |  | 5 functions, (interrupt side) | (interrupt side) | 10 states |
| 029A | 2 |  | `SeqIdle`, `SeqRecordStart`, `SeqRecordStop` | 5 functions, (interrupt side) | clockrec, coderec, record, recpause |
| 029C | 2 |  | 4 functions | 13 functions, (a routine nothing calls), (interrupt side) | 6 states |
| 029E | 2 |  | 4 functions | 5 functions, (a routine nothing calls), (interrupt side) | codeplay, coderec, waitcode |
| 02A0 | 2 |  | `SeqRecordStart`, `SeqStepRecSetup`, `SeqStepRecTerm` | (interrupt side) | countin, steprec |
| 02A2 | 2 |  | 5 functions, (interrupt side) | `SeqRecordStart`, (interrupt side) | 6 states |
| 02A4 | 2 |  | `SeqReceiveSysxBank` | none | sysxrecv |
| 02AE | 2 | the running tempo, bpm times 100 | 13 functions, (file chunk routines), (interrupt side) | 4 functions, (a routine nothing calls) | 12 states |
| 02B6 | 2 | the metronome: 0 when it is off | 5 functions, (interrupt side) | (interrupt side) | coderec, countin, record, recpause |
| 02BC | 2 | the metronome: the beats of its measure | 12 functions, (interrupt side) | (a routine nothing calls), (interrupt side) | codeplay, coderec, ended |
| 02BE | 2 | the metronome: the MIDI clocks into its measure | 5 functions, (interrupt side) | (interrupt side) | coderec, record, recpause |
| 02D6 | 2 |  | 5 functions, (interrupt side) | (interrupt side) | waitcode |
| 02DE | 2 | the frame rate set last: 30 after loading the DLL; by `SeqSetFPS` on any sequence and by a Cakewalk load | `SeqSetFps`, (file chunk routines) | 8 functions, (a routine nothing calls), (file chunk routines), (interrupt side) | codeplay, coderec |
| 02E2 | 1 |  | `SeqSetFps`, (file chunk routines) | (interrupt side) | codeplay, coderec |
| 02E4 | 2 |  | `SeqConfigMidi`, `SeqOpen`, `SeqSetFps`, (file chunk routines) | (interrupt side) | codeplay, coderec |
| 02E6 | 2 |  | `SeqConfigMidi`, `SeqOpen`, `SeqSetFps`, (file chunk routines) | (interrupt side) | codeplay, coderec |
| 02E8 | 2 | the time of the start position | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | codeplay, coderec, ended, shuttle |
| 02EA | 2 |  | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | codeplay, coderec, ended, shuttle |
| 0D9E | 2 |  | `SeqIdle`, `SeqRecordStart`, `SeqRecordStop` | 17 functions, (file chunk routines), (interrupt side) | 5 states |
| 0DA7 | 2 |  | none | (interrupt side) | 8 states |
| 0DAB | 1 |  | none | (interrupt side) | 8 states |
| 26B6 | 2 |  | 5 functions, (interrupt side) | 19 functions, (file chunk routines), (interrupt side) | 13 states |
| 26BC | 2 |  | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart` | 5 functions, (interrupt side) | 15 states |
| 26C0 | 2 |  | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart` | 5 functions, (interrupt side) | 15 states |
| 2CC2 | 2 |  | 5 functions, (interrupt side) | 7 functions, (interrupt side) | 13 states |
| 2CC4 | 2 |  | none | none | codeplay, coderec, ended, shuttle |
| 3ED8 | 2 |  | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | `SeqIdle`, (interrupt side) | 8 states |
| 3EDA | 2 |  | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | 15 states |
| 3EDC | 2 |  | (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | codeplay, coderec |
| 3F22 | 2 |  | (interrupt side) | `SeqIdle`, (interrupt side) | 8 states |
| 3F24 | 2 |  | `SeqReceiveSysxBank` | `SeqReceiveSysxBank` | sysxrecv |
| 3F26 | 2 |  | `SeqReceiveSysxBank` | `SeqReceiveSysxBank` | sysxrecv |
| 3F27 | 1 |  | none | `SeqReceiveSysxBank` | sysxrecv |
| 412A | 2 |  | (interrupt side) | `SeqIdle`, (interrupt side) | rings |
| 412C | 2 |  | none | (interrupt side) | 8 states |
| 432C | 2 | the handle of the take's stream | `SeqRecordStart`, `SeqStepRecSetup` | 6 functions, (interrupt side) | 7 states |
| 432D | 1 |  | none | 5 functions, (interrupt side) | 7 states |
| 432E | 2 |  | `SeqRecordStart`, `SeqStepRecSetup`, (interrupt side) | `SeqIdle`, `SeqRecordStart`, `SeqRecordStop` | recpause, recstop |
| 4336 | 2 |  | `SeqRecordStart`, `SeqStepRecSetup` | 5 functions, (interrupt side) | 7 states |
| 433A | 2 |  | `SeqRecordStart`, `SeqStepRecSetup` | `SeqRecordEvent`, (interrupt side) | 7 states |
| 433C | 2 |  | `SeqRecordStart`, `SeqStepRecSetup` | 5 functions, (interrupt side) | 7 states |
| 4346 | 2 |  | `SeqRecordStart` | `SeqRecordCleanup`, `SeqRecordStart`, `SeqStepRecSetup` | coderec |
| 4358 | 2 |  | 9 functions, (file chunk routines) | 9 functions, (file chunk routines) | loadcb, savecb |
| 435C | 2 |  | 9 functions, (file chunk routines) | 9 functions, (file chunk routines) | loadcb, savecb |
| 4366 | 2 |  | 6 functions | 9 functions, (file chunk routines) | 6 states |
| 4368 | 2 |  | 6 functions | 7 functions, (file chunk routines) | savecb |
| 436C | 1 |  | none | `SeqLoadCakewalkFile`, `SeqLoadMidiFile`, (file chunk routines) | loadcb |
| 436D | 1 |  | `SeqSaveCakewalkFile`, `SeqSaveMidiFile`, (file chunk routines) | none | savecb |
| 436E | 2 |  | none | `SeqLoadCakewalkFile`, (file chunk routines) | loadcb |
| 4370 | 2 |  | `SeqSaveCakewalkFile`, `SeqSaveMidiFile` | none | savecb |
| 4372 | 2 |  | none | `SeqLoadCakewalkFile`, (file chunk routines) | loadcb |
| 4376 | 2 |  | `SeqSaveCakewalkFile`, `SeqSaveMidiFile` | none | savecb |
| 453E | 2 |  | 5 functions, (interrupt side) | (interrupt side) | codeplay, coderec, waitcode |
| 4540 | 2 |  | 5 functions, (interrupt side) | (interrupt side) | codeplay, coderec, waitcode |
| 4542 | 1 |  | 5 functions, (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | clockplay, clockrec, codeplay, coderec |
| 4548 | 2 |  | (interrupt side) | none | codeplay, coderec |
| 454A | 1 |  | (interrupt side) | (interrupt side) | codeplay, coderec |
| 454B | 1 |  | (interrupt side) | (interrupt side) | codeplay, coderec |
| 454E | 2 |  | (interrupt side) | (interrupt side) | codeplay, coderec |
| 4552 | 2 |  | (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | codeplay, coderec |
| 4554 | 2 |  | 5 functions, (interrupt side) | (interrupt side) | codeplay, coderec |
| 6556 | 2 |  | 5 functions, (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | codeplay, coderec |
| 6558 | 2 |  | (interrupt side) | (interrupt side) | codeplay, coderec |
| 655A | 2 |  | (interrupt side) | (interrupt side) | codeplay, coderec |
| 6566 | 2 | the metronome's click sounds | 7 functions, (interrupt side) | 5 functions, (interrupt side) | record, recpause, recstop |
| 6568 | 2 | the take's counter: the ticks since the last message a take recorded, counted down from 240 | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | (interrupt side) | 12 states |
| 656A | 2 | the ticks to the next MIDI Clock of the sync output | (interrupt side) | (interrupt side) | 12 states |
| 656C | 2 | the ticks to the playback's next step | (interrupt side) | 5 functions, (interrupt side) | 12 states |
| 6572 | 2 |  | (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | codeplay, coderec |
| 76D0 | 2 |  | (interrupt side) | (interrupt side) | codeplay, coderec |
| 76D2 | 2 |  | (interrupt side) | (interrupt side) | codeplay, coderec |
| 76D4 | 1 |  | (interrupt side) | (interrupt side) | codeplay, coderec |
| 76D6 | 2 | at the first quarter frame of a group, the frame number of that group; 0x8000 at the others | (interrupt side) | (interrupt side) | codeplay, coderec |
| 76D8 | 2 |  | (interrupt side) | (interrupt side) | codeplay, coderec |
| 76DC | 1 |  | (interrupt side) | (interrupt side) | codeplay, coderec |
| 7702 | 2 |  | `SeqConfigMidi`, `SeqOpen`, `ord167`, (interrupt side) | (interrupt side) | clockplay, clockrec, codeplay, coderec |
| 7704 | 4 |  | `SeqConfigMidi`, `SeqOpen`, `ord167` | (interrupt side) | clockplay, clockrec, codeplay, coderec |
| 7706 | 2 |  | `SeqConfigMidi`, `SeqOpen`, `ord167` | none | clockplay, clockrec, codeplay, coderec |
| 7708 | 2 | the number of open input ports | 6 functions | 7 functions | closed, closedplay |
| 770A | 2 |  | none | `SeqReceiveSysxBank` | sysxrecv |
| 799C | 2 | the number of open output ports | 6 functions | 22 functions, (file chunk routines), (interrupt side) | closed, closedplay |
| 799E | 2 |  | `SeqConfigMidi`, `SeqOpen`, `ord167`, (interrupt side) | (interrupt side) | clockplay, clockrec, codeplay, coderec |
| 79A2 | 2 |  | `SeqReceiveSysxBank` | `SeqReceiveSysxBank`, (interrupt side) | sysxrecv |
| 79A8 | 2 |  | `SeqReceiveSysxBank` | `SeqReceiveSysxBank` | sysxrecv |
| 79AE | 2 |  | 6 functions | (interrupt side) | codeplay, coderec, waitcode |
| 79B0 | 2 |  | 10 functions, (interrupt side) | (interrupt side) | codeplay, coderec, ended, shuttle |
| 79B2 | 2 |  | 10 functions, (interrupt side) | (interrupt side) | codeplay, coderec, ended, shuttle |
| 79BC | 2 | T: the time the clock has run since it last started, in units of 1 / (1000 times ppq) ms, times the ratio | 10 functions, (interrupt side) | (interrupt side) | 9 states |
| 79BE | 2 |  | 10 functions, (interrupt side) | (interrupt side) | 9 states |
| 79C0 | 2 | U: the time the ticks counted so far take | 10 functions, (interrupt side) | (a routine nothing calls), (interrupt side) | 9 states |
| 79C2 | 2 |  | 10 functions, (interrupt side) | (a routine nothing calls), (interrupt side) | 9 states |
| 79C4 | 2 | a count of the timer's starts | 6 functions | 8 functions | 7 states |
| 79CC | 2 | the length of a tick: the microseconds of a quarter note at the running tempo | 13 functions, (file chunk routines), (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | 12 states |
| 79CE | 2 |  | 13 functions, (file chunk routines), (interrupt side) | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart`, (interrupt side) | 12 states |
| 79D4 | 2 |  | 6 functions | (interrupt side) | codeplay, coderec, waitcode |
| 79D6 | 2 | a clock in ms | 6 functions, (interrupt side) | (interrupt side) | 13 states |
| 79DA | 2 | the timer's gate | 12 functions, (interrupt side) | (interrupt side) | clockplay, clockrec, waitclock |
| 79E0 | 4 |  | 6 functions | (interrupt side) | 5 states |
| 79E2 | 2 |  | 6 functions | none | clockplay, clockrec, codeplay, coderec |
| 79EC | 2 | A: by how much the clock moved by itself since the last measurement; it changes only at a run that takes a quarter frame | (interrupt side) | (interrupt side) | codeplay, coderec |
| 79EE | 2 |  | (interrupt side) | (interrupt side) | codeplay, coderec |
| 79F0 | 2 | B: by how much the code moved since the last measurement. One quarter frame's time more for each; after a gap in the arrivals it jumps (9 after gaps of 50 and 100 ms, 33 after 300 ms). T is B plus a constant at every run that takes a quarter frame | (interrupt side) | (interrupt side) | codeplay, coderec |
| 79F2 | 2 |  | (interrupt side) | (interrupt side) | codeplay, coderec |
| 7A20 | 2 |  | (a routine nothing calls) | `SeqConfigMidi`, `SeqOpen`, `ord167` | clockplay, clockrec, codeplay, coderec |
| BE3E | 2 | the count of openings | `SeqClose`, `SeqOpen` | `SeqClose`, `SeqOpen`, `WEP` | closed, closedplay |

## The fields of a sequence

The table of sequences has 8 places of 2107 bytes, from 7C64 to BE3B. The code reaches a field by the handle; the fields below
are the ones it names so. Offsets are from the start of a place; all 8 places are taken together.

| Offset | Size | Written from | Read from | Verdict | Note |
|---|---|---|---|---|---|
| 000 | 2 | 4 functions | 11 functions, (file chunk routines), (interrupt side) | matrix (1 state) |  |
| 002 | 2 | 8 functions, (file chunk routines), (interrupt side) | 10 functions, (file chunk routines), (interrupt side) | matrix (12 states) |  |
| 004 | 2 | 8 functions, (file chunk routines), (interrupt side) | 10 functions, (file chunk routines), (interrupt side) | suites |  |
| 006 | 2 | 5 functions, (file chunk routines) | `SeqLoadCakewalkFile`, `SeqLoadMidiFile`, `SeqSetPPQ`, (file chunk routines), (interrupt side) | suites |  |
| 008 | 2 | 5 functions, (file chunk routines) | `SeqLoadCakewalkFile`, `SeqLoadMidiFile`, `SeqSetPPQ`, (file chunk routines), (interrupt side) | suites |  |
| 00A | 2 | 4 functions, (file chunk routines) | 4 functions, (file chunk routines) | suites |  |
| 00C | 2 | 4 functions, (file chunk routines) | 4 functions, (file chunk routines) | suites |  |
| 00E | 2 | `SeqLoadCakewalkFile`, `SeqLoadMidiFile`, `SeqSetPPQ`, (file chunk routines) | 24 functions, (file chunk routines), (interrupt side) | matrix (1 state) |  |
| 010 | 1 | `SeqLoadCakewalkFile`, `SeqSelectTempoRatio` | `SeqSaveCakewalkFile`, `SeqWhichTempoRatio` | matrix (1 state) |  |
| 011 | 1 | `SeqLoadCakewalkFile`, `SeqSetTempoRatio` | 4 functions | matrix (1 state) |  |
| 014 | 2 | 4 functions, (file chunk routines), (interrupt side) | 7 functions, (file chunk routines), (interrupt side) | matrix (1 state) |  |
| 016 | 2 | 4 functions, (file chunk routines), (interrupt side) | 7 functions, (file chunk routines), (interrupt side) | suites |  |
| 018 | 2 | 4 functions, (file chunk routines) | 6 functions, (file chunk routines), (interrupt side) | matrix (1 state) |  |
| 01A | 2 | 4 functions, (file chunk routines) | 6 functions, (file chunk routines), (interrupt side) | suites |  |
| 01C | 2 | 7 functions, (file chunk routines), (interrupt side) | 11 functions, (file chunk routines), (interrupt side) | matrix (2 states) |  |
| 01D | 1 | none | 10 functions, (file chunk routines), (interrupt side) | matrix (1 state) |  |
| 01E | 1 | `SeqLoadCakewalkFile`, `SeqSetSeqParam`, (file chunk routines) | 6 functions, (file chunk routines), (interrupt side) | matrix (1 state) |  |
| 01F | 1 | `SeqLoadCakewalkFile`, `SeqSetSeqParam`, (file chunk routines) | 6 functions, (file chunk routines), (interrupt side) | suites |  |
| 020 | 1 | `SeqLoadCakewalkFile`, `SeqSetSeqParam`, (file chunk routines) | 6 functions, (file chunk routines), (interrupt side) | matrix (1 state) |  |
| 021 | 1 | `SeqLoadCakewalkFile`, `SeqSetSeqParam`, (file chunk routines) | 6 functions, (file chunk routines), (interrupt side) | suites |  |
| 022 | 1 | `SeqLoadCakewalkFile`, `SeqSetSeqParam`, (file chunk routines) | 6 functions, (file chunk routines), (interrupt side) | suites |  |
| 023 | 1 | `SeqLoadCakewalkFile`, `SeqSetSeqParam`, (file chunk routines) | 6 functions, (file chunk routines), (interrupt side) | matrix (1 state) |  |
| 024 | 1 | `SeqLoadCakewalkFile`, `SeqSetSeqParam`, (file chunk routines) | `SeqGetSeqParam`, `SeqRecordStart`, `SeqSaveCakewalkFile` | matrix (1 state) |  |
| 025 | 1 | `SeqLoadCakewalkFile`, `SeqSetSeqParam`, (file chunk routines) | 4 functions, (file chunk routines), (interrupt side) | suites |  |
| 026 | 1 | `SeqLoadCakewalkFile`, `SeqSetSeqParam`, (file chunk routines) | 4 functions, (file chunk routines), (interrupt side) | matrix (1 state) |  |
| 027 | 1 | `SeqLoadCakewalkFile`, `SeqSetSeqParam`, (file chunk routines) | 4 functions, (file chunk routines), (interrupt side) | matrix (1 state) |  |
| 028 | 1 | `SeqLoadCakewalkFile`, `SeqSetSeqParam`, (file chunk routines) | 4 functions, (file chunk routines), (interrupt side) | matrix (1 state) |  |
| 029 | 1 | `SeqLoadCakewalkFile`, `SeqSetSeqParam`, (file chunk routines) | 4 functions, (file chunk routines), (interrupt side) | matrix (1 state) |  |
| 02A | 2 | 11 functions, (file chunk routines), (interrupt side) | 32 functions, (file chunk routines), (interrupt side) | a half never needed | the offset half of the pointer to the meter map |
| 02C | 2 | 11 functions, (file chunk routines), (interrupt side) | 32 functions, (file chunk routines), (interrupt side) | matrix (5 states) |  |
| 02E | 2 | 11 functions, (file chunk routines), (interrupt side) | 37 functions, (file chunk routines), (interrupt side) | a half never needed | the offset half of the pointer to the tempo map |
| 030 | 2 | 11 functions, (file chunk routines), (interrupt side) | 32 functions, (file chunk routines), (interrupt side) | matrix (5 states) |  |
| 032 | 1 | 12 functions, (file chunk routines) | 12 functions, (file chunk routines) | matrix (7 states) |  |
| 033 | 2 | 23 functions, (a routine nothing calls), (file chunk routines) | 46 functions, (a routine nothing calls), (file chunk routines), (interrupt side) | a half never needed | the offset halves of the pointers to the streams |
| 035 | 2 | 23 functions, (a routine nothing calls), (file chunk routines) | 41 functions, (a routine nothing calls), (file chunk routines), (interrupt side) | matrix (4 states) |  |
| 433 | 2 | 11 functions, (file chunk routines) | 22 functions, (file chunk routines) | a half never needed | the offset halves of the pointers to the sysex banks |
| 435 | 2 | 11 functions, (file chunk routines) | 23 functions, (file chunk routines) | matrix (4 states) |  |
| 833 | 2 | 6 functions, (file chunk routines) | 15 functions, (a routine nothing calls), (file chunk routines) | suites |  |
| 835 | 2 | 6 functions, (file chunk routines) | 15 functions, (a routine nothing calls), (file chunk routines) | a half never needed | the upper half of the number of markers |
| 837 | 2 | 6 functions, (file chunk routines) | 14 functions, (a routine nothing calls), (file chunk routines) | a half never needed | the offset half of the pointer to the markers |
| 839 | 2 | 6 functions, (file chunk routines) | 14 functions, (a routine nothing calls), (file chunk routines) | matrix (4 states) |  |

Other bytes of a place that vary: 012 to 013, 039 to 432, 439 to 43E. The long runs are the entries of the tables of streams (from 033, 4 bytes each) and of
sysex banks (from 433, 4 bytes each), which the code reaches by an index. The bytes at 012 and 013 are the second and third tempo ratio, reached by an index from 011.

## Areas reached by an index or a pointer

Bytes that vary but that no fixed address in the code names. The code reaches them by an index or through a pointer, so the
reading cannot say which routine touches which byte. What they are is from the functions that change them [watch] and from the tables' first addresses [code].

| Bytes | Varying bytes | What | Calls that changed it | Differs in the matrix |
|---|---|---|---|---|
| 0822 to 0858 | 15 | scratch of the text conversions | `SeqHMSFStr2HMSF`, `SeqHMSFStr2MBT`, `SeqMBTStr2MBT` | 4 states |
| 0A0E to 0A1A | 3 | not identified | none | 4 states |
| 0D90 to 0D98 | 5 | scratch of the text conversions | `SeqHMSFStr2HMSF`, `SeqMBTStr2MBT` | no |
| 14A6 to 14F2 | 24 | a table a start fills | `SeqPlayStart`, `SeqRecordStart` | 6 states |
| 26C4 to 2D38 | 63 | tables of the playback: one entry for each stream that plays | `SeqIdle`, `SeqPlayStart`, `SeqRecordStart` | 15 states |
| 3EE2 to 3F2D | 3 | small tables of the playback | none | 8 states |
| 4130 to 42C2 | 21 | five records of 96 bytes that a start fills | `SeqPlayStart` | 8 states |
| 437A to 4381 | 8 | scratch of a Cakewalk load | `SeqLoadCakewalkFile` | no |
| 43BE to 43C9 | 8 | the table of sounding notes of a MIDI file save | `SeqSaveMidiFile` | no |
| 4556 to 6554 | 4100 | a buffer of 8 KB that a start, a seek and an insertion fill | 13 functions | 4 states |
| 6577 to 667D | 38 | tables of the output side, one entry for each port | 12 functions | 6 states |
| 7680 to 76C0 | 4 | tables of the input side, one entry for each port: where each port is in a message | 9 functions | 2 states |
| 76E2 to 7A3B | 61 | tables of the devices, filled by `SeqOpen` | `SeqOpen` | no |
| 7AA4 to 7B2E | 55 | the registered event kinds | 4 functions | no |
| BE40 to BE43 | 4 | the name of a chunk in a MIDI file load | `SeqLoadMidiFile` | no |

Past BE49 lie 813 more bytes that vary, up to C65F. No fixed address in the engine's code names them. The file functions change
them: they are the data of the C runtime and its file buffers, whose code (segment 7) was not read.

## By function

`access-101-functions.tsv` turns the table round: for each exported function, the words and sequence fields that the code it
reaches writes and reads. 151 functions touch at least one; 12 touch none that has a fixed address (`SeqCallEventProc`, `SeqGetMaxPPQ`, `SeqGetMaxTempo`, `SeqGetMinTempo`, `SeqGetVersion`, `SeqHMSFStr2HMSF`, `SeqHugeMemCpy`, `SeqMBTStr2MBT`, `SeqRegisterEventKind`, `SeqRescaleTime`, `SeqTempoRatio2Str`, `SeqUnregisterEventKind`).

## The limits of this table

- Where the code reaches a place of a sequence through a pointer, the reading cannot tell the field from a field of another
  record. Such uses are not counted.
- The reading finds fixed addresses. A word reached only through a pointer or an index is in the last section, without its functions.
- Memory outside the data segment (the events of a stream, the bytes of a bank, the maps) is reached through the pointers in a
  sequence's place. The suites on events, banks and maps cover its content; this table does not list it.
- A watch compares the segment before and after a call. What the timer or the input routine changes between two calls is counted
  for the next call, and what a call sets and puts back is not seen.
- 55 routines have no caller that the reading found. 20 of them are the routines a load or a save calls for each chunk, and five are the
  routines of the interrupt side. The rest are reached by nothing, or through an address the reading did not follow. Words that only
  they write count as "dead" above only where the code was read and no way to them was found.
- The C runtime (segment 7) was not read.

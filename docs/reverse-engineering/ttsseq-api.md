# TTSSEQ API: what is known

Catalogue of the Twelve Tone sequencer engine, versions 1.01, 2.10 and 3.00. Every statement
comes from one of these sources, named in brackets:

- [exp] the DLL's export table;
- [file] the DLL file's header and the text strings in its data;
- [sweep] Wine's tracer measuring how many argument words a function removes from the stack when
  `ttsprobe` calls it (the size is the callee's own, whatever the caller pushed);
- [trace] what the demo, Cakewalk Apprentice 1.04 or Cakewalk Professional 2.00 pass and get back (`traces/`);
- [probe] calls made with `ttsprobe` and their results;
- [relay] Wine's relay trace of the calls the engine itself makes into Windows (MMSYSTEM, KERNEL)
  while the probe calls it;
- [watch] the DLL watched while a probe script runs: its data before and after a call, the data
  a call reads and writes, the code it executes (`code-reading.md`, level 2; `state/`);
- [code] the DLL's code read for a logged question (`code-reading.md`, level 3).

`api-catalogue.md` lists every export with its ordinal and size per version. Sizes are in 16-bit
words; a far pointer or a 32-bit value is two words, written high word first (as the tracer
prints them). All functions are Pascal: the callee pops its arguments [sweep].

## The name

The module description in the NE header of all three DLLs (the first entry of the non-resident
names table, next to the exports) reads "Twelve Tone Systems Seqencer Engine", with the typo
[exp]. So `TTSSEQ` is Twelve Tone Systems plus SEQ for sequencer, and the library is named
`libseq` after the part that is not the company.

## The tools that built it

What the files say about how they were built, from their headers and text strings [file]:

| DLL | Linker version in the NE header | C runtime messages in the data |
|---|---|---|
| 1.01 (1992) | 5.10 | `R6000`, `R6003`, `R6009`, `M6101` and following |
| 2.10 (1993) | 5.50 (`installation-media.md`) | not looked at again |
| 3.00 | 5.50 | the same and `R6018` |

The messages are those of Microsoft's C runtime. 1.01 and 3.00 expect Windows 3.10. The header
names the linker, not the compiler, so the compiler is an inference:

- LINK 5.10 came with Microsoft C 6.0 (1990). Its successor, Microsoft C/C++ 7.0 (April 1992),
  came with LINK 5.31. So 1.01 was most likely built with Microsoft C 6.0. A newer compiler
  with the older linker cannot be ruled out. The program of Cakewalk Apprentice 1.04 has the
  same linker version.
- LINK 5.50 came with Visual C++ 1.0 (1993); it lies between C/C++ 7.0 and Visual C++ 1.5
  (LINK 5.60). The engine moved to newer tools between 1.01 and 2.10.
- Both pairings were checked on the products themselves: on 2026-11-29 the developer installed
  Microsoft C 6.0 and Visual C++ 1.0 in an emulator (86Box), and their `LINK.EXE` are versions
  5.10 and 5.50. That settles which linker came with which compiler. That the DLLs were
  compiled with those compilers remains the inference above.
- One thing from the code agrees [code]: the engine's internal routines get their arguments in
  registers. That is the `_fastcall` convention, which was new in C 6.0.

Why it matters here: Microsoft C 6.0 compiled C only and had no inline functions. Microsoft
announced inlining for C with version 7.0. Where 1.01's code repeats the same instructions in
many functions, the source had a macro or a plain expression, not an inline function (Handles
the engine does not hold).

References: a bug report of August 1990 names "Microsoft C 6.0 with its linker 5.10"
(<https://www.tuhs.org/Usenet/comp.lang.c/1990-August/033666.html>); the tools of C/C++ 7.0
(<https://www.edm2.com/index.php/Microsoft_C/C%2B%2B>); the linker banner of Visual C++ 1.5
(<https://gunkies.org/wiki/Visual_C%2B%2B_1.5>); an announcement of C/C++ 7.0 from March 1992,
which lists "full inlining capabilities for C and C++" among what is new
(<https://discmaster.textfiles.com/view/28952/ProfitPress-MegaCDROM2.B6I/MAGAZINE/MISC/NEWS0392.ZIP/MSC70WIN.TXT>).

## How the versions differ

- Exports: 163 (1.01), 169 (2.10), 183 (3.00) [exp]; see `exports/exports-compared.txt`.
- Only seven functions change their size [sweep]:

  | Function | 1.01 | 2.10 | 3.00 |
  |---|---|---|---|
  | `SeqSetSrcClock` | 1 | 2 | 2 |
  | `SeqGetSrcClock` | 0 | 1 | 1 |
  | `SeqLoadCakewalkFile` | 7 | 7 | 3 |
  | `SeqSaveCakewalkFile` | 9 | 9 | 5 |
  | `SeqIORead`, `SeqIOWrite` | 4 | 4 | 5 |
  | `SeqMergeStreams` | 7 | 7 | 9 |

  2.10 gives the clock source a sequence argument. 3.00 drops the program callback from the file
  functions (programs keep their own data in "baggage" instead, below) and widens the I/O byte
  count to 32 bits.
- 3.00 renames `SeqPlayStart`/`SeqPlayStop` to `SeqStart`/`SeqStop` and `SeqStart` takes 4 words
  (a callback and a far pointer to a 32-bit value) where `SeqPlayStart` took 2 (a callback) [exp,
  sweep, trace, probe; see "External sync"].

## Handles

- A sequence is a small number: `SeqCreateSeq(0, 0)` returns 1 for the first one [probe, trace].
  `SeqLoadCakewalkFile` creates a sequence and returns its handle in AX [probe].
- A stream handle is `sequence << 8 | id`: 0x0200 is stream 0 of sequence 2 [trace, probe]. The id
  is an allocation number, not the track: `SeqCloneStream(2, 0x0200, 1)` returned 0x0207, and
  Cakewalk Apprentice 1.04 then set stream parameter 11 to 1 to make it track 2 [trace].

## Lifecycle

| Call | Observed |
|---|---|
| `SeqGetVersion()` | AX = 0x0101, 0x020A, 0x0300 [probe] |
| `SeqWire(1)` | 2.10 opens the MIDI port only when called before `SeqOpen` (Cakewalk Apprentice 1.04 does) [probe] |
| `SeqOpen(0, 0)` | counts the call and opens the configured ports when the count becomes 1 (below); returns 1 on 1.01 and 0 on 2.10/3.00 when it works [probe] |
| `SeqIdle()` | called from the program's message loop; returns 1 once when playback has reached the end, and the engine sends its stop output then. While a playback runs it also sends the sysex events and calls the string events whose time has come (What waits for SeqIdle) [trace, probe] |
| `SeqClose()` | destroys every sequence, counts down, and closes the ports when the count becomes 0 (below). It sends nothing itself in 1.01. The All Sound Off (CC 120) and sustain off (CC 64 = 0) on every channel seen on the host's clock come from Wine's ALSA driver resetting the port (`midiOutReset`); in virtual time they are gone [probe, virtual time] |

On opening its port each engine sends Local Control Off (CC 122 = 0) on all 16 channels
[probe], channel by channel, each on every port in turn (1.01, two ports: suite `ports`), unless
`SendLocalOff` is 0. 2.10 and 3.00 skip a port whose manufacturer ID is 255; 1.01 does not
[probe].

### Open and closed (1.01)

`SeqOpen` and `SeqClose` count, and the ports follow the count [probe, virtual time, suite
`openclose`; the port and timer calls are in the raw log of the run]:

- The count starts at 0. `SeqOpen` adds 1, `SeqClose` takes 1 away, also below 0: after one
  `SeqClose` too many, the next `SeqOpen` opens nothing and the one after it does (four too many
  need four more).
- When the count becomes 1 the ports open: the MIDI output and input open, the timer starts
  unless it runs already, and Local Control Off goes out. A `SeqOpen` at any other count does
  nothing else: no message goes out and no sequence is touched.
- When the count becomes 0 the ports close: the timer stops, the input closes, the output is
  reset and closed.
- Every `SeqClose` destroys all sequences, whatever the count: the next `SeqCreateSeq` returns 1.
  By the code it destroys the sequences of the program that calls it: each sequence's place
  begins with the Windows task that created it, and `SeqClose` goes through the 8 places and
  destroys those of its caller [code]. With one program that is all of them (Handles the
  engine does not hold).
  The handle of the playing sequence stays as it was (Transport).
  It also unregisters every event kind (suite `deferred`). What waits for `SeqIdle` stays.
- While the ports are closed nothing goes out, and the engine works on as if it had. The calls
  return what they return otherwise (`SeqTxMidiMsg` 1, and 0 for a message it refuses).
  `SeqCreateSeq`, the loads, the parameters and the transport work.
- The table of notes on is kept through all of it. A note sent before the close, or "sent" while
  closed, is still on after the next opening: a second note-on for it first sends its note-off.
  A note-off while closed takes the note out of the table. `SeqClose` ends no note.
- The thru settings (MIDI thru, below) are kept too: a thru channel set before the close still
  applies after the next opening. They start as those of a new sequence when the DLL is loaded;
  `SeqOpen` does not set them.
- The timer does not depend on the ports. A load and `SeqSetPlayingSeq` start it (stop and start
  when it runs), also while the ports are closed, and then it runs on over a `SeqClose` below
  count 0; only the closing of the ports stops it. `SeqPlayStart` does not start it: a playback
  started with closed ports and no timer says it plays (`SeqExpired` 0) and does not move.
- With the timer running, a playback started while the ports are closed runs in silence, at the
  tempo of its map. When the ports open during it, it sounds from there, and its clock runs at
  100 bpm from the opening until the next tempo change in the map (ENG_TMPO from tick 360: 100 bpm up to
  the change at tick 480, then the map's 60 bpm). A stop while closed empties the table of
  notes on without a sound.
- A `SeqClose` during a playback does not stop it: the sequences are gone and `SeqExpired` still
  answers 0. When the timer runs again (the next opening) the engine crashes; so does a
  `SeqClose` at a count above 1 during a playback, at once. libseq ends the playback instead.
- The functions that need a device answer at once while the ports are closed (suite `closed`):
  `SeqGetPortName` gives "1: " with no name, for every port; `SeqSendSysxBank` returns 0 for
  every bank; `SeqReceiveSysxBank` returns -4 without calling its callback. A load, a stream's
  patch, volume and pan, and a recording with its count-in run as usual and send nothing; the
  recording takes nothing, since the input is closed too. What was set while closed is not sent
  when the ports open.
- **What the open state is, and who reads it** [code, read for question C1 of
  `code-reading.md`]. The engine keeps six things for it. Every place in the code that names
  one of them was found with a tool, and the bytes of the code were searched for their
  addresses as a second check, so the list is complete:
  - The count. Only `SeqOpen`, `SeqClose` and the routine Windows calls when the DLL is
    unloaded read it. `SeqOpen` opens when the count is exactly 0 and then adds 1; `SeqClose`
    takes 1 off and shuts down when the result is exactly 0. No other function looks at it.
  - The flag for the first `SeqOpen` call (below). Only `SeqOpen` reads it.
  - The number of output ports that are open, 0 while closed. Three places read it.
    `SeqGetPortName` gives an empty name when it is 0. Every short message of the engine
    goes out through one routine, and every sysex message through another; each refuses a
    port that is not below this number and returns 0. So while the ports are closed nothing
    can go out, whichever function asks, and no function has to know. That is why the calls
    "work on as if" (above).
  - The number of input ports that are open. The routines behind `SeqReceiveSysxBank` read
    it: with none, no buffer is handed to the driver, and the call answers -4 (suite `closed`).
  - A copy of the number of output ports for the engine's own use, at least 1, set at every
    opening and kept through a close. The routine that keeps the table of notes on reads it:
    a port not below it gets nothing and is not remembered. This is the "port that is not
    there" of Playback.
  - Whether the timer runs, and a gate in front of the timer's work. The routines that
    start and stop the timer read the first. The timer's handler reads the gate: with the
    gate closed a run takes the input and leaves the clock alone. The opening opens the
    gate and the close closes it. Three internal routines close it while they work and open
    it again; they are reached from `SeqPlayStart`, `SeqPlayStop`, `SeqRecordStart`,
    `SeqRecordStop`, `SeqIdle`, `SeqSetPlayingSeq`, `SeqSetSrcClock` and the Cakewalk load.
    In virtual time a call takes no time, so no script can see a run fall into such a
    moment.
- **An opening can fail** [code; then suite `openfail`]. The opening reads the port
  assignment from `TTSSEQ.INI` and opens each device. When one cannot be opened, the engine
  shows a message box ("Twelve Tone Systems Sequencer Engine"), closes what it had opened and
  shows its device dialog ("Select MIDI Devices"); with no output port assigned at all it
  shows the dialog at once. When the dialog is given up, `SeqOpen` returns 0 and the count
  stays 0, so the next `SeqOpen` tries again. The suite's INI names a device that does not
  exist, and the recording answers the box and gives the dialog up: `SeqOpen` returns 0, the
  engine works on with closed ports, a second `SeqOpen` returns 0 again, and after a
  `SeqClose` the next `SeqOpen` returns 1 without opening anything, as the count says. In
  libseq the platform says whether its devices opened (`Platform::opened`, the `opened`
  member of `LIBSEQPLATFORM`, `SeqPlatform.opened` in Swift), and `SeqOpen` returns 0 and
  does not count when it says no. libseq shows no box and no dialog: those are the host's.
- Before the first `SeqOpen` the engine answers calls, but it is not set up. The first
  `SeqOpen` call ever clears the table of sequences, whatever the count: sequences created before
  it are gone (their handles are given out again), with nothing freed. The thru settings, the
  number of the playing sequence and the notes on stay [probe, suite `preopen`; watch: a byte of
  the data segment that is 1 after loading and 0 after the first `SeqOpen`, and the places of
  the sequences cleared in that call]. Later `SeqOpen` calls leave the sequences alone.
- With the timer running before the ports have ever opened (a load or `SeqSetPlayingSeq` starts
  it), sequences also vanish at a timer run [watch: their places are cleared between two calls,
  while only time passes]. This does not happen once the ports have been open. libseq does not
  reproduce it.
- The engine has 8 places for sequences, one after the other in its data segment [watch]. With
  all 8 taken, `SeqCreateSeq` shows a message box and returns 0, and so do the loads, which
  leave file error 1 [code, then suite `ninthseq`]. The box has the title "SEQ Server:" and
  says "SeqCreateSeq(): out of HSEQ's". Until 2026-11-28 this line said that the engine
  crashes: the probe had been waiting for someone to answer the box. libseq returns 0 without
  a box.

## Sequences and parameters

`SeqSetSeqParam(seq, param, value32)` and `SeqGetSeqParam(seq, param)` (4 and 2 words) [sweep].
After loading, the parameters hold the file's settings (VARS). The map below comes from loading
178 copies of one song, each with one VARS byte changed (once plus one, once cleared or set to
255), and reading parameters 0 to 63 after each load [probe]. The numbering is the same in all
three versions:

| Param | Holds | Stored in | 1.01 | 2.10 | 3.00 |
|---|---|---|---|---|---|
| 1 | patch/wheel/controller search-back | VARS 20 | yes | yes | yes |
| 2 | zero continuous controllers on stop | VARS 17 | yes | yes | yes |
| 3 | "Now jumped": a flag that `SeqSetNow` and `SeqRewind` set; the search-back reads and clears it (below) | | yes | yes | yes |
| 4 | send MIDI Song Position Pointer | VARS 18 | yes | yes | yes |
| 5 | use Continue (0 = "Start, never Continue") | VARS 19 | yes | yes | yes |
| 6 | transmit MIDI sync (1 only when the byte is 255). 1.01 does not load it from a file and writes 0 for it, but it has the parameter and its sync output works (MIDI sync output, under Timing) | VARS 77 | no | yes | yes |
| 7 | MIDI thru mode: 0 none, 1 manual, 2 auto (the engine only tells 0 from the rest) | chunk 16, byte 0 | yes | yes | yes |
| 8 to 11 | thru mapping: port, channel (-1 = as received), Key+, Vel+ | chunk 16 | yes | yes | yes |
| 12 | "Local On" port (-1 = none) | | yes | yes | yes |
| 13, 14 | metronome during playback, during recording (read at the start) | VARS 31, 32 | yes | yes | yes |
| 15, 16 | metronome accent, count-in measures | VARS 33, 34 | yes | yes | yes |
| 17 to 21 | metronome port, channel, key, velocity, duration; every sequence keeps its own and reads the engine's copy (Files) | chunk 17 | yes | yes | yes |
| 22 | metronome on the PC speaker | | yes | yes | yes |
| 23, 24, 25 | auto-stop, auto-rewind, auto-restart | VARS 21, 26, 57 | yes | yes | yes |
| 26 | rewind time (32-bit) | VARS 27 to 30 | yes | yes | yes |
| 27 | stop time (32-bit) | VARS 22 to 25 | yes | yes | yes |
| 28 | record and echo filter (below) | VARS 38 | yes | yes | yes |
| 29 | SPP locate delay (16-bit, in 55 ms ticks) | VARS 15, 16 | no | yes | yes |
| 30, 31 | unknown (31 is a flag, 1 by default); no effect on playback, not set by any Professional dialog tried | chunk 28 | no | no | yes |
| 32 | record and echo channels, bit n = channel n + 1 (0xFFFF = all) | VARS 35, 36 | no | no | yes |

Sources: the VARS column from loading 178 copies of one song, each with one VARS byte changed; the
chunk columns from setting each parameter through the probe and saving (3.00); the meanings from
Cakewalk Professional 2.00's Settings dialogs, whose OK button calls `SeqSetSeqParam` [probe, trace].

Parameter 3 is a flag: any value other than 0 reads back as 1. It says that Now has jumped since
the search-back last looked [code, question C5; suites `searchflag`, `searchsync`]:

- **Set** by `SeqSetNow` (also to the value Now has) and `SeqRewind`, and so by everything in the
  engine that calls them: a new sequence and a load; a start on the internal clock with Song
  Position on (parameter 4), which rounds Now down to a MIDI beat with `SeqSetNow`; while a start
  waits, a Song Position, a MIDI Start (Now to 0) and a time code lock; the auto-shuttle's wrap;
  and the start of the standby sequence by `SeqIdle`. A start with Song Position off does not
  set it, and nothing else does: not edits, tempo changes, saves, stopping, the end of a song or
  Now moving during playback.
- **Read and cleared** at one place: where a position becomes the playback's (Playback, below).
  With the search-back on (parameter 1) the search-back goes out only when that position is not
  tick 0 and the flag is set, and then the flag is cleared, whether anything was sent or not.
  With the search-back off the flag is neither read nor cleared.

So a playback that is stopped and started again where it stood sends no search-back: nothing
has jumped, the instruments still hold what the song set. Move Now and the next start sends
it. Both programs set the parameter to 1 after a take: the next start then sends the
search-back even if Now did not move.

Earlier readings of the probes were wrong here. "Every start sets it" was true only because
the songs tried had Song Position on. "Only the program clears it" was true only because they
had the search-back off. And "with it cleared, nothing came out different" held because the
start's own rounding set it again before the search-back looked. The suite `param3` shows all
three, with the search-back off and Song Position on.

Parameter 28 has one bit per channel message type, bit (status >> 4) - 8: 0x01 Note Off, 0x02
Note On (the dialog's "Note" sets both), 0x04 Key Aftertouch, 0x08 Controller, 0x10 Patch, 0x20
Channel Aftertouch, 0x40 Pitch Wheel. Files hold 0x7F; a new sequence starts with 0xDB (Key and
Channel Aftertouch off, and 0x80, which no dialog sets) [trace, probe].

The VARS bytes for Now, From and Thru (0 to 11) and the tempo ratios (58 to 61) have their own
functions.

Cakewalk Apprentice 1.04 sets parameters 23 to 27 to 0 after every load, which switches the auto-shuttle off;
Cakewalk Professional 2.00 leaves them as loaded [trace]. Played by the probe, which does not touch them,
E3_SHTL loops from 960 back to 480 in all three versions [probe]: the auto-shuttle is a feature
of the engine, 2.10 included.

## Streams

| Call | Words | Observed |
|---|---|---|
| `SeqStreamLen(stream)` | 1 | number of events (156 for the first stream of Cakewalk's sample song `CAKEWALK.WRK`) [probe] |
| `SeqStreamDur(stream)` | 1 | length in ticks [trace] |
| `SeqMeasHasEvts(stream, measure)` | 2 | 1 or 0 [trace] |
| `SeqGetStreamName(stream, buffer, size)` | 4 | Cakewalk Apprentice 1.04 passes size 0x81 [trace] |
| `SeqGetStreamParam(stream, param)` | 2 | see the table below [probe] |
| `SeqSetStreamParam(stream, param, value32)` | 4 | [trace] |
| `SeqGetStreamAllParams(stream, buffer)` | 3 | returns 0x16 [trace]. The buffer's first word is the caller's size: with 22 or more the record is filled, with fewer only that word is set, to 22 (1.01, suite `allparams`; found by the state matrix, whose buffer was zero) |
| `SeqCloneStream(seq, stream, flags)` | 3 | returns the new stream [trace] |
| `SeqDestroyStream(stream)` | 1 | Track > Kill [trace] |
| `SeqEnumStreams(seq, callback, value32)` | 5 | calls the program's `StreamsProc` [trace] |

Stream parameters, from loading copies of one song with one track-record byte changed at a
time [probe]; the same in all three versions:

| Param | Holds | From the file |
|---|---|---|
| 0 | Key+ (signed) | chunk 1, byte 10 |
| 1 | Vel+ (signed) | chunk 1, byte 11 |
| 2 | Time+ (signed ticks) | TRKOFFS (9) and its 32-bit form NTRKOFS (27) |
| 3 | port | chunk 1, byte 12 |
| 4 | forced channel (-1 = none) | chunk 1, byte 9 |
| 5 | patch (-1 = none) | TRKPATCH (14) |
| 6 | volume (-1 = none) | TRKVOL (19) |
| 7 | muted | chunk 1, flags bit 1 |
| 8 | archived | chunk 1, flags bit 4 |
| 9 | loop count (9999 when the loop flag is set) | chunk 1, flags bit 2; TRKREPS (12) |
| 10 | pan (-1 = none) | TRKVOL (19) |
| 11 | track position | chunk 1, bytes 0 and 1 |
| 12 to 15 | used while recording (below); not saved | |

Track > Archive in Cakewalk Apprentice 1.04 calls `SeqSetStreamParam(stream, 8, 1)` and saves flag bit 4
(0x10) [trace]. An archived track does not play, like a muted one, in all three versions [probe].

## Events

- The event record is 8 bytes, the same in all three versions [probe]: 24-bit time, status byte,
  two data bytes, 16-bit duration. It is the event record of the `.WRK` file. Example, the first
  note of the sample song `CAKEWALK.WRK`: `00 00 00 91 41 72 33 00` = tick 0, note on channel 2, key 65 (F5), velocity 114,
  duration 51.
- `SeqSeek(stream, origin, offset32)`: the second word says where the offset counts from, as in
  a file seek [code, question C3; suite `seekorigin`]. 0: from the first event. 1: from the
  cursor; the sum is taken in 32 bits, so 0xFFFFFFFF is one event back. 2: back from the end.
  In all three the result stays within the stream (past the end gives the end, and from the end
  more than there is gives the start). With any other value the offset is taken as the index
  unchecked; libseq keeps it within the stream. The programs pass 0.
- The cursor is per stream: `SeqSeek(stream, 0, index32)` (4 words) positions by event index,
  `SeqTell(stream)` returns it, `SeqNxtEvt(stream)` advances and returns 1 while there are more,
  `SeqGetEvt(stream, buffer)` (3 words) copies the current event out, `SeqPutEvt` writes it back
  (Edit > Transpose does get/put per event), `SeqEvtAtTimeGE(stream, tick32)` (3 words) returns an
  index [probe, trace].

The edit primitives, from the `events`, `eventedit`, `ranges`, `merge` and `sorting` suites [probe].
The `sorting` suite builds streams event by event with each event's index in its first data byte,
so the results show where every event went. 1.01, 2.10 and 3.00 answer it alike. libseq 1.1.0
follows all of it.

- **Searching.** `SeqEvtAtTimeGE` and `SeqEvtAtTimeGT` find the first event at or after (after) a
  tick by halving, as if the stream were sorted; the length when there is none.
  `SeqDisplaceEarlier` and `SeqDisplaceLater` find their start the same way: on the unsorted
  stream 5, 0, 10, 3, 20 the first event at or after 4 is the one at 10.
- **The cursor.** `SeqSeek` past the end stops at the length. `SeqNxtEvt` returns 0 when it reaches
  the end. `SeqPutEvt` replaces the event at the cursor, `SeqInsEvt` inserts before it,
  `SeqDelEvt` removes it, and `SeqMoveEvt(stream, tick32)` gives it a new time, puts it after the
  last event at or before that time and returns its new index. `SeqGetEvtCopy` answers like
  `SeqGetEvt` and tells the event procedure of the copy (String events).
- **`SeqTemporalSort`** is Shell's sort with the gaps n/2, n/4, ..., 1, so it does not keep the
  order of events at the same time: 5, 1, 1, 1, 1 comes out as the events 2, 1, 4, 3, 0. All 36
  streams of the suite, up to 30 events with many equal times, match it event for event. It
  returns the length.
- **`SeqDeleteRange(stream, first32, end32)`** works on indices, `end` not included. An empty
  range changes nothing and leaves `first` in AX. A range that reaches the end cuts the stream at
  `first`; when `first` lies past the end the stream grows to `first` events, the new ones zero
  (19 events, range 0x78 to 0x1E0: 120 events). Cutting at the length itself changes nothing and
  returns the length; otherwise the result is 1. When events in the middle go, the cursor stays
  where it was, within the new length.
- **`SeqDisplaceEarlier(stream, from32, amount32)`** moves the events from the first one at or
  after `from` on (by index, whatever their times) earlier, in the 24 bits an event keeps: a time
  below 0 becomes 0xFFFFxx. Then it takes each moved event in turn and puts it after the last
  event at or before its new time among the events before it, again by halving. Events at the
  same time keep their order, and those that wrapped end up last. The cursor ends on the last
  event that changed its place (it stays put when none did). It returns the length.
- **`SeqDisplaceLater`** moves the same events later in 24 bits and sorts nothing: a time that
  passes 0xFFFFFF wraps to a small one and stays where it is. It returns the length.
- **`SeqMergeStreams`** makes its new stream while `a` still exists (stream 0x0201 next to 0x0200),
  takes `a`'s name and parameters, and then destroys `a`, and `b` when the flag is not 0 (3
  as well as 1).
- **String events** in a file are left out while no event kind is registered; the stream keeps its
  MIDI and sysex events only. With kinds registered they stay (see String events and their kinds).
  The edit calls (`SeqDelEvt`, `SeqPutEvt`, `SeqDeleteRange`) call no event procedure.

## Time, tempo, meter

| Call | Words | Observed |
|---|---|---|
| `SeqGetPPQ(seq)` | 1 | 120 [probe] |
| `SeqGetTempo(seq, tick32)` | 3 | bpm × 100 (default 10000) [probe] |
| `SeqGetMeter(seq, tick32)` | 3 | the key signature in DX, the meter in AX: 0x0204 = 4/4, the numerator in the low byte, the power of two of the denominator in the high byte [probe, trace] |
| `SeqMBT2Tick(seq, measure, beat, tick)` | 4 | measure 128 beat 1 = 60960 (1-based) [probe] |
| `SeqTick2Meas(seq, tick32)` | 3 | measure (1-based) [probe] |
| `SeqTick2MBT(seq, tick32, &measure, &beat, &tick)` | 9 | [sweep] |
| `SeqTick2MBTStr(seq, tick32, buffer, flag)` | 6 | returns the buffer: "2:1:039" for 519 [probe] |
| `SeqMBTStr2MBT(seq, string, &m, &b, &t)` | 9 | [sweep] |
| `SeqGetTempoRatio(seq, i)` | 2 | 0x20, 0x40, 0x80 = 0.5, 1.0, 2.0 in 64ths [trace] |
| `SeqWhichTempoRatio(seq)` | 1 | the selected one [trace] |

How 1.01 computes times, from the `tempo`, `meter` and `timecode` suites and probe runs made to
settle single points [probe]. libseq 1.1.0 follows all of it.

- **Elapsed time.** Each tempo entry caches the time elapsed up to it in microseconds times the
  ppq: the sum of ticks × microseconds per quarter note, where microseconds per quarter note is
  6,000,000,000 / tempo rounded to the nearest whole number (the MIDI file unit). With 46.60 bpm
  that is 1,287,554, not 1,287,553.6. `SeqEnumTempos` passes this time to its callback as a double
  word: (time, value) per entry, then (0, 0, 0, 0); which entries, see "Copy and paste". The 0.x
  notes left this open.
- **Stale entries.** `SeqSetTempo` and `SeqInsTempo` refresh the entries from the one they change
  on, with a slip: the changed entry gets only the time from the entry before it, without that
  entry's own elapsed time. After inserting at tick 0x200 behind an entry at 0x1E0 at 60 bpm the
  new entry holds 32,000,000 whatever came before. `SeqDelTempo` refreshes nothing, also not
  when it deletes the first entry; the next entry keeps its tick and its time.
  `SeqRecalcTempoMap` moves the first entry to tick 0, recomputes every time and returns the
  number of entries. The meter map is kinder: `SeqInsMeter` and `SeqSetMeter` recompute the ticks
  the entries start at; `SeqDelMeter` does not, and `SeqRecalcMeterMap` also moves the first entry
  to measure 1. The conversions use the cached values as they are.
- **Frames.** `SeqTick2Frame` is the elapsed time in seconds times the frame rate, rounded to the
  nearest frame (halves up), plus the frame offset. 29 fps runs at 29.97 (2997/100, not
  30000/1001) and labels its frames drop frame: frames 0 and 1 of second 0 are skipped in every
  minute but each tenth. `SeqHMSF2Frame` counts a skipped label as the one two frames on
  (00:01:00:00 is frame 1800, like 00:01:00:02, and 00:01:00:01 is 1801). Its last word, when
  not 0, keeps the answer from lying before the frame offset: a time before the offset then
  gives the offset [code, question C3; suite `hmsfclamp`]. The programs pass 0. The frame offset is a
  frame count at the current rate; changing the rate does not convert it. `SeqSetFPS` takes 24,
  25, 29 and 30 and returns 0 (keeping the rate) for anything else. `SeqFrame2HMSF` returns the
  hours.
- **Frames to ticks.** `SeqFrame2TickRndOpt` subtracts the offset, converts to elapsed time and
  walks the tempo map; option 0 rounds to the nearest tick, option 1 up. A frame before the offset
  wraps: the answer is a large tick that comes from an overflow (with the default map, 25 fps and
  offset 1, frame 0 gives 0x45FC07EB; at 30 fps 0xE4FCB144, and the step per frame drifts from the
  tempo's). It does not follow from 32-bit or 64-bit wrapping of any intermediate value that was
  tried, so libseq answers 0 there, and the suite asks only for frames from the offset on.
  `SeqHMSFStr2MBT` treats a time before the offset as tick 0.
- **Positions.** A measure is ppq × 4 / 2^denominator × numerator ticks. `SeqMBT2Tick` finds the
  entry in effect at the measure with a signed comparison and counts measures from it in 16 bits:
  measure 0 is 65,535 measures after the first entry (0x01DFFE20 in 4/4 at 120 ppq). Beats and
  ticks are not checked against the meter (beat 7 of a 3/4 measure is two beats into the next).
  `SeqTick2MBT` returns the tick within the beat and writes measure, beat and tick.
  `SeqTickNextMeas`, `SeqTickPrevMeas`, `SeqTickNextBeat` and `SeqTickPrevBeat` go through the
  position: the position of the tick, then the tick of the neighbouring position. The previous
  measure or beat is the start of the current one, or of the one before when the tick is on a
  start; at 1:1:000 it is 0. When the cached ticks are stale the two directions disagree, and the
  engine's answers are the ones this rule gives.
- **Strings.** `SeqTick2MBTStr` writes "%u:%u:%03u", or with flag 1 "%u:%02u:%03u", and returns the
  buffer. `SeqMBTStr2MBT` and `SeqHMSFStr2HMSF` read up to three or four numbers with anything
  between them (" 2 : 2 : 5", "1.2.3"); a missing or 0 measure or beat is 1, other missing numbers
  are 0. `SeqTempoRatio2Str` takes the low byte of the ratio and cuts the hundredths off: 0x41 is
  "1.01", 0x100 is "0.00".
- **Odds and ends.** `SeqGetTempo` returns the tempo in AX and leaves the tick's high word in DX.
  Results carry the key as a byte (0x00FD), not sign-extended. `SeqSetPPQ` scales event times,
  note durations, tempo entry ticks and Now, rounding down like `SeqRescaleTime`. It takes 24
  to 480 in steps of 24 and returns 0 for anything else (suite `playedit`). The DLL also takes
  0, which leaves a sequence it then divides by; libseq refuses 0. A file with a meter
  chunk and a meter/key chunk is read from the meter/key chunk; its measures count from 1.
  `SeqSwapTempoMaps` and `SeqSwapMeterMaps` return 0.
- **Room.** During a playback of its sequence a map cannot grow for the first time [probe,
  suite `mapgrow`]. The tempo map begins with room for one entry and the meter map with room
  for two. `SeqInsTempo` and `SeqInsMeter` that would need more return 0 and change nothing;
  setting an entry that is there works. `SeqTempoPaste` and `SeqMeterPaste` stop at the first
  entry there is no room for and return 0, with the entries before it pasted. A map that has
  once held more takes any number of entries during a playback (the suite adds 20; 1,200 were
  tried), also after it has shrunk again or was cleared. While stopped, and for a sequence that
  does not play, there is no limit. This looks like a first block of memory that the engine
  will not ask for while its timer plays the sequence; that reading is a guess, the rule is
  what the suite shows.
- **Not the clock's.** A sequence's tempo map, tempo ratios and ppq are what the calls above read
  and write. The engine's clock has a tempo, a ratio and a ppq of its own, and takes them from a
  sequence only at certain calls (Timing, The clock).

## Sending MIDI directly

`SeqTxMidiMsg(port, channel, status, data1, data2)` (5 words) sends one channel message at once,
outside playback. Cakewalk Apprentice 1.04's panic button makes 137 such calls, each with port
0xFFFF and channel 0xFF: note-off for all 128 keys, pitch wheel centre, modulation 0, volume 127,
pan 64, sustain, sostenuto and soft pedal 0, "reset all controllers" and "all notes off" [trace]. Through the probe, the same in all three versions
unless noted [probe]:

- The channel argument replaces the low nibble of the status. Port 0xFFFF sends to every port,
  channel 0xFF to all 16 channels.
- The engine knows which notes are on. A note-off (0x8n, or 0x9n with velocity 0) goes out only
  for a note that is on; for a note that is not on nothing is sent, but the result is still 1.
  A second note-on for a note that is on first sends a note-on with velocity 0. A note left on is
  not turned off by `SeqClose` (on the host's clock Wine's driver sends "all sound off",
  controller 120, when the port closes), and the engine still has it as on after the next
  `SeqOpen` (Open and closed, above).
- Result 1 when sent; 0, and nothing sent, for pitch wheel (0xEn, whatever the data), statuses
  below 0x80 or above 0xEF, channels above 15, and data bytes above 0x7F. So the panic's pitch
  wheel reset never goes out.
- Port 1, which does not exist with one output port: 1.01 and 2.10 send nothing (result 1), 3.00
  sends on port 0.
- The notes on are one table for the whole engine: `SeqTxMidiMsg`, the MIDI thru (below) and
  the playback all keep their notes in it. The input can end a note `SeqTxMidiMsg` started and
  the other way round, and stopping the playback also ends the notes `SeqTxMidiMsg` started
  (1.01) [probe, suite `thru`].

## MIDI thru

What comes in is echoed to the output, with the scripted input of the fake port [probe, suite
`thru`]. In 1.01:

- The engine keeps its own copy of the thru settings, sequence parameters 7 to 12. It starts with
  those of a new sequence (mode 2, port 0, channel -1, Local On port -1) when the DLL is loaded, so
  the input is echoed before any sequence exists; `SeqOpen` does not set them again (suite
  `openclose`). `SeqSetPlayingSeq(seq)` copies all of them from `seq`
  (`SeqSetPlayingSeq(0)` turns the echo off), and `SeqSetSeqParam` on the current sequence copies
  the one it sets. Nothing else changes the copy: it stays when that sequence is destroyed and
  when a new one becomes current, and a sequence that is not current has no effect.
- The current sequence is the playing sequence: the sequence at the handle the engine keeps for
  it (Transport). Its streams' patch, volume and pan go out when set; those of other sequences
  do not. They go out on the stream's channel, or, when it has none, on the channel in the low
  four bits of the status of the stream's first event, whatever kind of event that is (a
  string event of kind 5 gives C5). A stream with no channel and no event sends nothing
  (suite `firstchan`).
- Mode 0 echoes nothing; 1 (manual) and 2 (auto) echo every channel message, whether a sequence
  plays or not. Sysex and system messages are not echoed, and the record filter (parameter 28)
  does not apply.
- The engine does not tell mode 1 from mode 2 [code, question C6]. Its copy of the mode is read
  at two places, both in the input path, one for notes and one for the other channel messages,
  and both only ask whether it is 0. Nothing else reads it. So every value but 0 turns the echo
  on. The DLL agrees: 3, 127 and 255 echo as 1 and 2 do [virtual time, suite `thrumode`]. The
  mode is kept as a byte with a sign, so 255 reads back as -1. "Manual" and "auto" are the
  program's words. Cakewalk's help says that Auto echoes with the port, channel, Key+ and Vel+ of
  the track the cursor is on, and Manual with those of the dialog. The engine has no current
  track, so in Auto the program has to set parameters 8 to 11 itself when the track changes. The
  engine keeps the 1 or 2 for it and writes it to the file.
- Before the mode, the same two places test a mask of the sixteen input channels, and the take
  tests it too. It starts with all channels on, and nothing in 1.01 changes it [code]: the
  routine that would set it is never called. No suite can show that; the suites only show that
  all sixteen channels are echoed and recorded. 3.00 has a sequence parameter with that
  meaning (32, record and echo channels).
- Port: parameter 8 (a port that does not exist gets nothing). Channel: with parameter 9 at 0 or
  more it is ORed into the status's high nibble, so 16 turns a program change (C2) into channel
  pressure (D0), key pressure into a controller and pitch wheel into F0. The F0 goes to
  `midiOutShortMsg` as it is; Wine's ALSA driver drops it, and virtual time logs its status byte
  [virtual time, suite `thru`]. -1 keeps the channel.
- Key+ (10) moves the keys of notes and key pressure, folded into 0 to 127 by octaves (0x43 - 100
  gives 3). Vel+ (11) moves the velocity of note-ons and keeps it within 1 to 127; note-offs keep
  theirs.
- Nothing goes to the Local On port (parameter 12) on the channel the message came in on: that
  keyboard plays itself. With a thru channel other than the input's, the echo goes there.
- The notes go through the table of notes on, as `SeqTxMidiMsg`'s do: a note-off for a note that
  is not on is dropped (so a note held while the thru channel or Key+ changes is not ended), and a
  second note-on first sends a note-on with velocity 0.

2.10 and 3.00 differ: 2.10 echoes to the Local On port on the input's channel too, and 3.00 does
not take `SeqSetPlayingSeq(0)` (it answers 0) and goes on echoing.

## Transport

- Play in Cakewalk Apprentice 1.04: `SeqSetPlayingSeq(seq)`, `SeqSetStandbySeq(0)`, `SeqPlayStart(callback)`;
  Stop: `SeqPlayStop()` [trace]. A null callback works [probe].
- The engine does not stop by itself at the end: `SeqIdle()` notices the end, returns 1 and the
  stop output (All Notes Off) goes out [probe]. The stop output goes to every output port,
  whichever ports the streams play on (1.01, two ports: suite `ports2`).
- A playback has ended when nothing is left to play: no event ahead and no note sounding from
  it. Where its clock is does not matter. A start with nothing at or after the start position (an
  empty sequence, a start inside the last note, a start past the end) has ended at once. Until
  `SeqIdle` takes note the transport still runs: `SeqExpired` answers 0, `SeqPlayStart` 0, and
  Now moves on with the clock, in whole MIDI clocks, past the end. `SeqIdle` then sends the stop
  output and returns 1, and `SeqPlayStop` after it returns 0. A `SeqPlayStop` before it stops as
  any other. The suites that call `SeqIdle` every millisecond had made this look as if the start
  call itself ended such a playback (1.01: suite `ended`, and `ports2`).
- While the transport runs (a playback or a recording, also one that has ended and waits for
  `SeqIdle`) the engine refuses, with result 0 and no other effect: `SeqSetPlayingSeq`, for any
  sequence; `SeqSetSrcClock`; and `SeqSetStreamParam` for parameters 8 (archived), 9 (loop count)
  and 11 (position) of the playing sequence's streams. The other stream parameters and the
  streams of other sequences can be set (1.01: suite `running`; found by the state matrix).
- The start call sends the Song Position Pointer, the streams' patch, volume and pan and, when
  Now has jumped, the search-back (Playback); the events at the start position go out with the
  timer's next run, after the call has returned (a string event's play message comes later
  still, from `SeqIdle`) [probe].
- `SeqGetEnd(seq)` is the time of the last event of any stream, where it starts (1680 for
  ENG_ORDR, whose last note lasts until 1920); the playback runs on until the last note has
  ended. `SeqSetDur` and `SeqGetDur` keep a number for the program; the engine does not use it.
  `SeqSetNow` and `SeqRewind` return the new Now [probe, suite `transport`].
- `SeqRewind(seq)` sets Now to 0. With auto-rewind on (parameter 24) it sets Now to the rewind
  time (parameter 26) instead, unless Now is there already: then to 0. So two calls in a row go
  to the rewind time and then to the beginning. It sets "Now jumped" as `SeqSetNow` does. The
  engine calls it itself at the auto-shuttle's wrap and when `SeqIdle` starts the standby
  sequence, which therefore starts at its rewind time when it has auto-rewind on [code, question
  C5; suite `rewind`].
- Stream parameters go out when set: `SeqSetStreamParam` of the patch (5), volume (6) or pan (10)
  sends the program change or controller at once (the low 7 bits; -1 sends nothing), on the
  forced channel or else the channel of the stream's first message, to the stream's port. So does
  loading a `.WRK` file, for each patch and volume chunk, and a MIDI file, for a program change,
  volume or pan it takes from a track after the track's first other message. Neither happens
  for a sequence other than the current one (loaded or created while another one is), nor for a
  stream with no channel [probe, the load output of the `files` suite].
- The playing sequence is a handle the engine keeps, not a sequence [probe, virtual time, suite
  `playingseq`; before that suite `thru`]. It is 1 from the beginning, so the first sequence
  plays without a call. `SeqSetPlayingSeq` takes any value and returns 1: with 0, or with a
  handle that holds no sequence, nothing is the playing sequence, until a sequence is made in
  that place. The handle stays when its sequence is destroyed, and over `SeqClose` and
  `SeqOpen`: the next sequence made there is the playing sequence again, and one made in
  another place is not. Such a new sequence brings its first tempo to the clock: 100 bpm, also
  for a load whose file begins with another tempo. A start with no sequence at the handle
  crashes the DLL; libseq returns 0. After its sequence is destroyed the DLL also goes on
  reading what is left of it (its parameter 6 keeps the MIDI Clocks going); libseq does not.
  The playing sequence is the one whose stream parameters go out when set, whose thru settings
  `SeqSetPlayingSeq` copies, and whose parameter 6 turns the sync output on.
- `SeqGetNow(seq)` is polled constantly by all three programs [trace].
- Song Position Pointer: when playback starts, every version sends `F2` with the start position
  in MIDI beats (tick / (ppq / 4)), before Start or Continue, also when MIDI sync is off
  [probe, Wine's MIDI trace of `midiOutShortMsg`].
  It follows the file's "Send MIDI SPP" setting (VARS 18): with that byte cleared no version
  sends it [probe].
- With Song Position on (parameter 4), every start, playback or recording, first rounds the start
  position down to a MIDI beat, ppq / 4 ticks: from Now 45, playback starts at 30, `SeqGetNow`
  reads 30 as soon as the start call returns, and a take counts from 30 (at 96 ppq, 45 becomes
  24). With it off the start is exact. All three versions [probe, suite `punch`]. This explains
  why Cakewalk Apprentice 1.04 resumed 5 to 25 ticks before where it had stopped in the 86Box
  captures (`tests/data/cakewalk/engine/`): those songs send Song Position. The 86Box captures never showed an SPP because 86Box's MIDI output does not
  pass it on; midicap itself parses `F2`.
- MIDI sync output (parameter 6), in all three versions: Start or Continue, Clock also while
  stopped, Stop [probe]. The files of 1.01 do not hold the parameter, so a program has to set it;
  what 1.01 sends and when: MIDI sync output, under Timing.
- A start call while playing returns 0 [probe].
- `SeqExpired()` is 1 while the transport is stopped and 0 while it plays, from the moment the
  start call returns. At the end of the song, or after a Stop from outside, it turns 1 when
  `SeqIdle` reports the stop, not before [probe, suite `sync`]. It stays 0 for a take that
  `SeqPlayStop` has stopped (Recording, Stopping a take with `SeqPlayStop`).

## External sync

All of this is the same in 1.01, 2.10 and 3.00 unless noted [probe, suite `sync`, and single runs
of `tools/ttsprobe/sweep/syncexp.py`]. The fake MIDI input sent MIDI Clock (`F8`), Start (`FA`),
Continue (`FB`), Stop (`FC`), Song Position Pointer (`F2`) and MIDI Time Code quarter frames
(`F1`).

### The clock source

- `SeqSetSrcClock` takes 0 (the internal timer), 1 (MIDI sync) or 3 (MIDI Time Code) and returns
  1. Any other value (2, 4, 0x103, 0xFFFF) returns 0 and leaves the source as it was. Cakewalk for
  DOS also synced to FSK; 2 may have been its number. A `.WRK` file sets the source on load from
  VARS byte 13, through the same check.
- 1.01 has one source for the engine. 2.10 and 3.00 keep one per sequence, and the playing
  sequence's source is taken when `SeqSetPlayingSeq` makes it the playing sequence. A source
  changed after that only decides whether the start call waits: set to 1 after
  `SeqSetPlayingSeq`, the start waits for Start, but then neither the clock nor the timer moves
  the playback. Programs set the source first, as Cakewalk Apprentice 1.04 does.
- Cakewalk Apprentice 1.04 has no clock setting. After loading a file it calls
  `SeqSetSrcClock(seq, 0)`, so its songs always play on the internal clock [trace under Wine].
  Its strings "Follow MIDI Sync", "Follow SMPTE/MTC", "Waiting for MIDI Sync" and "Chasing to
  %02u:%02u:%02u:%02u." belong to the full program.
- On the internal clock, incoming Start, Continue, Stop and clocks are ignored [probe, Apprentice
  under Wine].
- `SeqSetSrcClock` starts the engine's timer again, as `SeqSetPlayingSeq` does [watch: the
  count of timer starts goes up and the clock's two times are 0]. With source 1 or 3 the
  engine's clock does not count the timer's ticks: no MIDI Clock goes out and the metronome
  stands still (Timing, MIDI sync output; suite `syncsrc`).

### Waiting for Start

- With source 1 the start call (`SeqPlayStart`, `SeqStart` in 3.00) returns only when Start or
  Continue comes in. Clocks, Song Position and Stop do not end the wait, and it does not time out
  (20 s tried). The call first makes tick 0 the playback's position: the streams' patch, volume
  and pan go out, no search-back, and with the search-back on the "Now jumped" flag is cleared
  (Playback; suite `searchsync`).
- Meanwhile it calls its callback (`StartProc`, as for the count-in) with (2, 0, 0) once, then
  with (5, 0, 0) over and over. The callback returns 0 to go on waiting; anything else gives up,
  and the start call returns 0. With a null callback the engine waits in a loop that calls nothing
  at all. On Windows 3.1 the MIDI input interrupt ends it; under Wine that needs a changed Wine
  (`tools/ttsprobe/wine/krnl386-irq.patch`), or the program hangs.
- A Stop that comes in while the engine waits is kept: the start call returns 1 at the Start, and
  the next `SeqIdle` ends the playback (All Notes Off, `SeqIdle` returns 1). Until `SeqIdle` is
  called the playback runs: it follows the clocks, and a take records (1.01, suite `takeclk`; a
  program that calls `SeqIdle` all the time sees the playback stop at once, which is how the
  suite `sync` first showed it). A Stop before the start call is forgotten.
- 3.00's `SeqStart(callback, p start)` writes the tick where the playback starts to the dword at
  `start` (0 from the beginning, the Song Position, the time of the time code). Cakewalk
  Professional 2.00 passes a null pointer [trace]; a pointer that is not valid crashes at the start.

### Following MIDI clock

- Start plays from tick 0. Continue plays from the last Song Position received, else from where
  the playback stopped. A Song Position while stopped does not change `SeqGetNow` until the
  Continue; while playing it does not move the playback, but it is kept for the next
  Continue. A Song Position during the wait sets Now with `SeqSetNow` and becomes the
  playback's position: the streams' patch, volume and pan, and the search-back for it. One that
  came while stopped is kept and taken the same way as soon as the start call begins to wait,
  and it is used once. A Continue after either sends nothing more. A Continue with no Song
  Position makes Now the playback's position: the streams' output again, and no search-back,
  since the call cleared the flag. A Start sets Now to 0 with `SeqSetNow` and sends nothing
  [code, then suite `searchsync`].
- While a start waits, the transport runs as far as the engine's functions can tell (1.01;
  state matrix, state "waitclock", every function called from the waiting callback; suite
  `waiting`): `SeqExpired` is 0; `SeqSetPlayingSeq`, `SeqSetSrcClock`, stream parameters 8, 9
  and 11 and the first growth of a tempo or meter map are refused as during a playback.
  `SeqPlayStop` from the callback returns 1 and sends the stop output, and the engine is
  stopped; the start call goes on asking the callback until that gives up, and then returns 0
  without more output.
- A Song Position during the wait also puts the streams at its position, and a Start after it
  does not take them back: Now is 0 and the clocks count from 0, but nothing before the Song
  Position plays, and the events from there on play when the clocks reach them. Without a Song
  Position during the wait a Start plays from 0 whatever Now was at the start call (1.01,
  suite `syncpos`). A take does the same: after Song Position and Continue it begins at the
  Song Position, after Song Position and Start at 0.
- A clock is ppq / 24 ticks (5 at 120 ppq; 20 at 480, 4 at 96, 2 at 48 tried). The first clock
  after Start plays the events of ticks 0 to 4, the next one those of 5 to 9, and so on: all
  events of a clock's span go out together when the clock comes in, a few milliseconds later
  (the timer's period), not spread over the span. Shown with events off the grid (QUANT: ticks 1,
  7, 17, 37, 53; a copy of its second track with events at ticks 10, 12, 16, 17, 19 and 20).
- The song's tempo map plays no part: the time between clocks is the tempo. When the clocks pause,
  the playback holds where it is, notes stay on, and nothing times out.
- `SeqGetNow` after a clock: the time of the last event that clock played; if it played none, the
  previous value plus ppq / 24. The first clock after Start or Continue does not add. With QUANT
  the values after clocks 0, 1, 2, ... are 1, 7, 12, 17, 22, 27, 30, 37, 42, 47, 53; with
  ENG_ORDR 0, 5, 10, 15. Continue at 177 and four clocks give 192.
- Stop ends the playback: All Notes Off on every channel, and `SeqIdle` returns 1.
- A Start or a Continue that comes while a playback or a take follows MIDI clock makes the
  engine deaf to the clocks: none after it is counted. Now stands still, the notes that sound
  stay on, `SeqExpired` stays 0 and `SeqIdle` answers 0. A take's clock stands still with it:
  notes that come in are all stamped with the same tick. Only a stop ends this: `SeqPlayStop`,
  or a MIDI Stop and the `SeqIdle` after it. The next start call waits for a Start of its
  own; the one that came during the playback is not kept (1.01, suite `syncstart`). A Song
  Position during a playback changes nothing by itself, as said above.
- A playback on MIDI clock does not end by itself: past the end of the sequence the clocks go
  on counting, and `SeqIdle` answers 0. So a standby sequence is started only after a MIDI
  Stop. The `SeqIdle` after the Stop ends the playback and starts the standby sequence
  without a callback, and that start waits for a Start or Continue as any start on MIDI clock
  does: inside `SeqIdle`, which returns 2 when it has come (suite `standbysync`). On time
  code it is the same: the playback does not end while the code runs; when the code is lost,
  `SeqIdle` ends it and starts the standby sequence, waits in the call until the code is back
  and has locked, and returns 2 (suite `standbycode`).
- A take on time code whose code stops or jumps goes on by the timer, as a playback does, and
  goes on recording. `SeqRecordStop` ends it as usual. `SeqIdle` ends it once the end is
  noted (after the flywheel, or 24 quarter frames after a jump), and what came in until then
  is the take (suite `takelost`).
- A take on time code sends at the lock what a playback sends there: the streams' patch,
  volume and pan, the search-back when parameter 1 is on and Now has jumped, and the Song
  Position (suite `takesearch`).

### Following MIDI Time Code

Tried with 30 fps quarter frames from 00:00:00:00, 00:00:01:00 and 00:00:10:00, songs at a
constant 120 bpm and no SMPTE offset:

- With source 3 the start call calls back (3, 0, 0) once and (5, 0, 0) while no code comes in.
  Once the code has been read (two frames), the engine sets Now to the start ahead with
  `SeqSetNow`, makes it the playback's position (the streams' patch, volume and pan, then the
  search-back), sends its Song Position (with parameter 4, not rounded) and calls
  back (4, seconds × 256 + frame, 0) with the incoming time, for about 2 s (from 10:04 to
  12:03 for code that began at 10:00; `ChaseDelay` in `TTSSEQ.INI`, in tenths of a second). Then
  the start call returns, and `SeqGetNow` is the time
  of the code in ticks (12.25 s: 2940 at 120 bpm and 120 ppq; 3.00's pointer gets the same).
- The playback follows the code. When the code stops, the engine runs on. Once it has run on
  for about 0.5 s (`FlywheelAmount`, in tenths of a second), `SeqIdle` stops it (All Notes
  Off, `SeqIdle` returns 1). The stop is `SeqIdle`'s: without it the playback plays on (Timing
  below; suite `codeend`). Code that starts after the song's end runs on past it.

Frame rates, SMPTE offsets and tempo maps, the same in all three versions [probe, suite `mtc`, and
single runs of `tools/ttsprobe/sweep/mtcexp.py`]:

- (The rate and the offset meant in the next two points are the engine's own: those set last,
  in whatever sequence. The probes here had one sequence, so they could not tell. See Timing,
  How the engine follows time code, and suite `codereg`.)
- The engine follows only code of the sequence's own frame rate (`SeqSetFPS`: 24, 25, 29 for 30
  drop frame, or 30; 30 after loading the test songs). Code that says another rate in its
  quarter frames is ignored: no chase, no (4, ...) callbacks, the start call keeps waiting.
- The code's time is its label: hours, minutes, seconds, and frames at the nominal rate. Drop
  frame code 00:10:00:00 is 600 s, as at 30 fps, although `SeqFrame2TickRndOpt` counts drop frame
  frames at 29.97 a second. (At a whole ten minutes the two are the same. The engine does count
  drop frame code at 29.97: Timing, How the engine follows time code, Drop frame.)
- The SMPTE offset (`SeqSetFrameOfs`, in frames of the sequence's rate) is the code time of tick
  0: with offset 00:00:05:00, code from 00:00:10:00 gives Now 1740 after the chase (7.25 s at 120
  bpm), and with offset 01:00:00:00, code from 01:00:10:00 gives 2940, as 00:00:10:00 without one.
  Rate and offset may be set before or after `SeqSetPlayingSeq`.
- Code before the offset is chased until it reaches the offset, and the start call returns with
  Now 0 (code from 00:00:17:00 with offset 00:00:20:00: three seconds of (4, ...) callbacks).
- Code far after the offset is ignored like code of another rate: code whose time at the end of
  the chase would lie 4096 quarter notes or more after the offset. At 120 bpm that is 2048 s:
  code from 00:34:05:00 locks with the usual 2 s chase, from 00:34:06:00 it does not, and with
  `ChaseDelay=5` (0.5 s) code from 00:34:07:00 still locks. At 60 bpm code from 00:34:09:00
  locks; at 240 bpm the limit falls between 00:17:00:00 and 00:17:30:00; at 480 PPQ and 120 bpm
  it stays at 34 minutes. So it counts quarter notes, not seconds, frames or ticks. Once locked,
  the playback runs on past it. The limit is the Song Position of the start, which has 14
  bits: a label is taken when the start it leads to has a Song Position of 16383 or less
  [code, then suite `codelimit`: at 100 bpm code from 00:40:55:07 is locked to, with Song
  Position 16383 and Now 491490, and code from two frames later is not].
- The callback's third word is hours * 256 + minutes of the incoming code: (4, 0x0304, 0x0102)
  for 01:02:03:04.
- Now at the lock is the code's time in ticks through the tempo map: with ENG_TMPO, 2430, between
  `SeqFrame2TickRndOpt` of frames 367 and 368.
- The chase lasts `ChaseDelay` of code time: with code running 1.5 times too fast the start call
  returns after 1.4 s, with Now 2940 as usual. Then the playback follows the code's speed (1.5,
  1.1 and 0.9 times tried). `SyncAllowRateTweak=0` changed nothing that these tries looked at;
  what it does is under Timing.
- A jump in the code while the engine follows it stops the playback within about 0.3 s (All
  Notes Off, `SeqExpired` 1, Now where it stopped), whatever `FlywheelAmount` says; the engine
  does not chase the new time. 1.01 and 2.10 stop at any jump, even of 2 frames forward or back.
  3.00 follows a jump of 2 frames (one code word skipped or repeated) and stops at 4 frames or
  more, a little later than the others (Now 3215 against 3180 for a jump at 13 s).
- The details of 1.01, to the millisecond, are under "Timing" below: how the decoder counts the
  code, when the lock output goes out, when the chase ends, Now at the start (the first MIDI
  beat at or after the target), the position while following, the flywheel and the stop after a jump. Code that
  jumps during the chase is locked to again: the lock output goes out once more, and the
  callback goes on with (4, ...). A start that gives up (the callback returns non-zero, with MIDI
  sync or time code) sends the stop output.
- Cakewalk Professional for Windows (the demo, 1.01) sets these from its Time format dialog:
  `SeqSetFPS(seq, rate)`, then `SeqHMSF2Frame(seq, h, m, s, f, 0)` and `SeqSetFrameOfs(seq,
  frames)` for the offset [trace].

### Under Wine

- The engines rely on Windows 3.1 calling the timer and MIDI input callbacks at interrupt time:
  the program stands still while a callback runs. Wine calls them only while no thread runs
  16-bit code. `krnl386-irq.patch` with `WINE_WIN16_IRQ_CALLBACKS=serial` calls them at once and
  one at a time, in the order they come, stops the program's 16-bit code while one runs, and lets
  the engine's own `cli` ... `sti` hold them off (the engines use them in pairs, at one to four
  places).
- A first version of the patch let the program run on beside the callbacks. Then a Continue after
  a Song Position left the engines deaf to the clock in about one run in five, on all three
  versions: Now stayed at the position and nothing played until Stop. It happened only while the
  start call waited without a callback, in a loop that runs on beside the callbacks; with a
  callback that yields, on unchanged Wine, 30 runs gave no failure. With the program stopped
  during callbacks, 30 runs per version with the tightest timing (Continue 200 ms after the Song
  Position, first clock 50 ms later) gave none either. So it was the emulation, not the engines.
  The same change ended a time code run that once stopped early.

## Playback through the probe compared with libseq 0.8.1

The probe plays each of the 24 engine test songs from its stored Now to the end on each version
(load, `SeqSetPlayingSeq`, `SeqPlayStart`/`SeqStart` with a null callback, `SeqIdle` loop), and
the fake port records the output. Compared with the rendering of libseq 0.8.1 (branch `archive/0.x`) for the same engine
version (from just after the SPP to the stop burst):

- Same messages in the same order for every song but E3_SHTL, on all three versions. E3_SHTL
  loops (the auto-shuttle, above), which that version's engine profiles did not do on their own.
- Times mostly within 10 to 17 ms (the timer jitter the 86Box captures showed), 3.00 mostly
  within 5 ms; the worst ordinary case is 27 ms (2.10, ENG_LOOP). Exceptions:
  - 1.01, ENG_PARM: the stop at the end comes 125 ms late. The demo did the same in 86Box, so it
    is the engine's, not the program's.
  - 2.10 and 3.00, E3_SPPD (locate delay 5): on unchanged Wine, Continue comes 275 ms after the
    SPP and the first note is shorter. This was an artefact of Wine; with interrupt-time
    callbacks, which the suite now uses, the playback matches the 86Box capture (see "Locate
    delay" below).
- Wine against 86Box for the same engine (2.10, ENG_ORDR): same order, note times within 3.3 ms.

So the probe can replace the manual 86Box captures for engine questions, on all three versions.

## Playback in libseq (1.01)

libseq's player (`src/playback.cpp`) carries over the rules of libseq 0.8.1's engine, which came
from the 86Box captures and matched the probe for every test song. The suites check it against
1.01: each `play_*` suite, `transport` and `eventkinds` must give the same MIDI messages in the same
order at the same milliseconds (Timing, below). The rules:

- Start: the Song Position Pointer (with parameter 4, after rounding the start down to a MIDI
  beat). Then the start's position becomes the playback's.
- A position becomes the playback's [code; suites `searchflag`, `searchsync`]: the patch, volume
  and pan of every stream that is not muted or archived and has events go out, in the order of
  the streams' handles (not of their tracks, parameter 11). Then, with search-back (parameter 1)
  and only when the position is not tick 0 and Now has jumped (parameter 3, above): for each
  such stream that still has events at or after the position, its last patch, pitch wheel,
  modulation (1), sustain (64) and volume (7) before it, in that order. With search-back on the
  flag is cleared after that. The engine does this in every start call (on the internal clock
  for Now; for a start that waits for MIDI sync or time code first for tick 0, so with no
  search-back), at a Song Position and at a time code lock while a start waits, at a Continue
  that no Song Position came before, and at every wrap of the auto-shuttle.
- At one tick: the ends of notes that are due first, then the streams in the order of their
  handles, each in stored order. Sysex banks and string events wait for `SeqIdle`. The note ends
  wait in a binary heap, which decides the order of ends that come together.
- The streams are read while they play, not copied at the start (Timing, Playback).
- A note-on for a key that is sounding on the same port and channel first ends it; an end for a
  key that is not sounding is dropped.
- Key+ beyond 0 to 127 folds by octaves (unlike the MIDI file writer); Vel+ keeps 1 to 127; an
  event that Time+ moves before tick 0 does not play. A looped stream repeats rounded up to whole
  measures; 9999 repeats it as long as the other streams play.
- The auto-shuttle (parameters 23 to 27): with auto-stop, auto-rewind and auto-restart the
  playback wraps from the stop time to the rewind time without a stop (the rules in full: The
  auto-stop and the auto-shuttle, read while it plays, below). At the wrap the sounding
  notes end; with "zero controllers" on (parameter 2) and the search-back off, every channel of
  every port gets pitch wheel centre, modulation 0, sustain 0 and controller 121 (with the
  search-back on they do not: it sets them again); the engine rewinds with its own `SeqRewind`;
  and the rewind time becomes the playback's position, so the streams' patch, volume and pan go
  out again at every wrap, and the search-back with them [code, then suite `searchflag`].
  With auto-stop alone the playback stops at the stop time, whose events do not play.
  Auto-rewind alone does nothing to a playback: Now stays where it was after `SeqPlayStop` and
  after the end of the song. It is `SeqRewind` that honours it (Transport), and a program that
  wants Now back calls that [suite `rewind`]. The stop time does not stop the clock:
  what lies at or after it does not play, the playback steps on with nothing to play (Now moves
  on in MIDI clocks from where it was, not from the stop time), and `SeqIdle` ends it. A start
  at or past the stop time plays nothing (1.01, suite `autostop`). Past the stop time the
  playback no longer follows the tempo map: Now steps on at the tempo it had there, through
  any tempo change, until `SeqIdle` ends it. Past the song's own end it does follow the map
  (suite `stoptempo`). libseq had followed the map in both.
- **The auto-stop and the auto-shuttle, read while it plays** (1.01) [probe, suites
  `shuttlelive`, `autoclock`, `autocode`; state matrix, state `shuttle`]. The engine does not
  note these parameters at the start. It reads them at every step of the playback, so a
  program can change them while it plays:
  - At a step at or past the stop time, with auto-stop set: with auto-rewind and auto-restart
    both set the playback wraps, otherwise it has come to its stop (above). A stop time, a
    rewind time or a flag that changes counts from the next step. A stop time moved behind
    the position wraps or stops at the next step; one moved on lets the playback go on.
  - A playback that has come to its stop time plays again when the stop time is moved past
    it or auto-stop is turned off, from its next MIDI clock. When the shuttle is turned on
    there, it wraps at that step.
  - The wrap comes at a step, so a stop time between two steps wraps at the later one (stop
    time 78 with steps at every fifth tick: at 80), and a start past the stop time wraps at
    its first step.
  - The wrap is the engine's own `SeqRewind`, with Now at the step's tick: to the rewind
    time, or to 0 when Now is the rewind time already. With the rewind time past the stop
    time the playback therefore wraps twice, to the rewind time and at once to 0, and plays
    from 0 to the stop time. With the stop time at 1 it wraps at every step, to the rewind
    time and to 0 by turns, and the note at tick 0 sounds again each time.
  - Without auto-stop nothing wraps: auto-rewind and auto-restart alone play to the end of
    the song, and `SeqIdle` ends the playback there. With auto-stop and a stop time past the
    end of the song the wrap is at the stop time; a `SeqIdle` between the end and the stop
    time ends the playback first. libseq had wrapped at the end of the song, and had not
    looped when the start lay past the stop time or the rewind time past the stop time.
  - `SeqSetPPQ` rescales the rewind time and the stop time with the events, rounding down
    (40 and 81 at 120 ppq are 80 and 162 at 240, then 32 and 64 at 96).
  - All of this is on the internal clock only. A playback on MIDI clock or on time code runs
    past the stop time, plays what lies after it, does not wrap, and `SeqIdle` does not end
    it there.
- The metronome (parameter 13): the note of parameters 17 to 21 on every beat (Timing, The
  metronome).
- Stop and the end: for each channel of each port in use the sounding notes' ends in key order and
  All Notes Off (123); with parameter 2, then pitch wheel centre, modulation 0, sustain 0 and
  controller 121 on every channel.
- A stream's events on a port past the last one go to the ports round again (with two ports,
  port 2 is the first and 255 the second; suite `playports`). The stream's patch, volume and pan
  for such a port go nowhere, and so do the metronome and `SeqTxMidiMsg`.

The engine's timer runs every 10 ms (`TimerPeriod`) and sends what has become due; when exactly
is under "Timing" below. (On the host's clock the DLL's timer came up to about 30 ms late now and
then, and the suites had to allow for that; in virtual time they do not.)

## Input, recording and sync in libseq (1.01)

The platform interface hands every message that comes in to the engine (`Engine::receive`), as
1.01's MIDI input callback gets it, and the engine waits in loops (the count-in, the waits for MIDI
sync and time code, a sysex receive, the gap between sysex packets) by calling `Platform::wait`
on every turn, where the host lets time pass and its timer and input run. The runner plays the
suite's input script from `SeqOpen` on and lets one millisecond pass per turn. The suites
`thru`, `midiout`, `record`, `punch`, `param3`, `steprec`, `sysexin`, `sync`, `mtc`, `mtcbreaks`
and `countins` pass with their MIDI.

In virtual time the input reaches the DLL at its scripted millisecond, so the ticks recorded
after a count-in and the echoes of the thru are compared exactly, counted from `SeqOpen` as the
input script counts. (On the host's clock they had been some 15 to 35 ms off, and the runner had
let the ticks differ by 8.)

## Timing (1.01, in virtual time)

Under Wine the DLL's timer and MIDI input ran on the host's clock, a few milliseconds off from
run to run, so the suites could only compare times within a margin. With Wine's 16-bit MMSYSTEM
in virtual time (`tools/ttsprobe/wine/mmsystem16-vtime.patch`, `WINE_VTIME=1`) the DLL's timer,
its clock (`timeGetTime`) and the MIDI devices run on a millisecond clock that moves only where
the probe waits (`sleep`, `idle`, and a callback that yields moves it one millisecond). A call
into the DLL takes no time. At each millisecond the timers that are due run first, then the
input that is due is delivered. Every run then gives the same output to the millisecond, and an
experiment can put a call or an input at any millisecond it likes.

The rules below are a reconstruction of the DLL's timing algorithm from such experiments. Each
reproduces the DLL in every case tried; for each rule the experiments that force it are named,
with the obvious alternatives they rule out. libseq implements them (`src/clock.hpp`,
`src/playback.cpp`, `src/sync.cpp`, `src/record.cpp`), and its runner reproduces every 1.01
suite at the exact millisecond, plus 198 experiment runs made while finding the rules (one input
per millisecond over 500 ms, event grids of 1, 7, 23 and 30 ticks, every millisecond phase of
calls and code). Ticks below are at 120 ppq; a MIDI clock (`clk`) is ppq / 24 ticks.

### The clock

- The engine keeps one tick counter, E: the playback position while playing, a free running
  clock while stopped. Its timer runs every `TimerPeriod` ms (10). At each run E moves on by the
  whole ticks since the last run and keeps the rest.
- The ticks of a run are counted one by one, and each tick does its work before the next is
  counted: the MIDI Clock of the sync output, and in a playback what is at that tick. So within
  a run everything goes out in tick order (suite `syncplay`), and a tempo change counts from the
  tick after it [watch: the tick counters and the two time accumulators at 240 bpm and ratio
  2.0, about 10 ticks a run, with a change to 30 bpm at tick 20, 23, 26 and 29].
- A tick lasts the microseconds of a quarter note at the clock's tempo, rounded as the tempo map
  rounds them, divided by ppq: exact ticks (60,000,000 / bpm / ppq) put FURELISE 10 ms off.
  A tick keeps the length it began with: a tempo set while it runs counts from the next tick
  (`SeqSetTempo` from 100 to 240 bpm while stopped: the next runs count 3, 5, 5 and 4 ticks)
  [watch].
- **The clock's tempo, tempo ratio and ppq are the engine's own**, one of each, and not those
  of a sequence [watch, with `peek`; suites `runtempo`, `clockreg`]:
  - The running tempo is 100 bpm when the ports open and when they close. A start sets it to
    the tempo at the start position, and a playback to each tempo it comes to. `SeqSetTempo`
    and `SeqClearTempoMap` on the playing sequence set it at once, whatever the tick, stopped
    or playing; a playback then keeps it until it comes to its map's next tempo. On another
    sequence they do not touch it. Nor do `SeqInsTempo`, `SeqDelTempo`, `SeqRecalcTempoMap`,
    `SeqSetPlayingSeq`, a load, a stop or the end of a playback. One case looks like an
    exception: a sequence made in the place of the playing sequence's handle, by `SeqCreateSeq`
    or a load, sets it to 100 bpm, the first tempo of every new sequence (Transport; suite
    `playingseq`). So the stopped clock runs at the tempo the last playback came to, and after
    an opening at 100 bpm whatever the song's tempo is. The count-ins and the 100 bpm after an
    opening during a playback (Open and closed) are this register.
  - The ratio is the one selected last, in whatever sequence: `SeqSelectTempoRatio`, on the
    playing sequence or another, and a Cakewalk load, which selects the ratio of its file. It is
    1.0 when the ports open and when they close. `SeqSetTempoRatio` changes a sequence's ratio
    and reaches the clock only when that ratio is selected again. A MIDI file load,
    `SeqCreateSeq`, `SeqSetPlayingSeq` and a start leave it.
    All of this holds while the internal clock is the clock source. While MIDI sync or time
    code is selected nothing sets the clock's ratio: not `SeqSelectTempoRatio`, and not the
    opening or the closing of the ports. The clock keeps the ratio it had, also after the
    internal clock is selected again. A Cakewalk load sets the clock source to the file's
    before it selects the file's ratio, so that ratio reaches the clock when the file's
    source is the internal clock, whatever was selected before [code, then suite `ratiosrc`].
  - The ppq is that of the playing sequence as `SeqSetPlayingSeq` found it, and 120 when the
    ports open. `SeqSetPPQ` after that does not reach the clock, nor does a start or a load. A
    sequence played with another ppq than the clock's runs at the clock's: at 96 ppq under a
    clock of 240, Song Position and the steps of Now go by 96, and 240 ticks make a quarter
    note.
  - A second `SeqOpen`, and the `SeqClose` that takes it back, leave all three [watch].
- When the timer starts (the opening of the ports, `SeqSetPlayingSeq` with any handle, every
  Cakewalk load that succeeds while the transport does not run) the next run counts a tick at
  once, whatever the tempo is by then, and counts on from that moment: "from one tick before".
  After a start that no run has followed, that tick is the start's tick in place, and the timer
  start adds no second one [watch: a start, a stop and `SeqSetPlayingSeq` within one
  millisecond, then a count-in; suite `countcalls`]. libseq had counted two. A playback start after it
  counts from there (a start right after a load with closed ports, suite `openclose`). A MIDI
  file load does not start the timer [watch: the byte that counts the timer's starts; suite
  `clockreg`]. Seen in the MIDI Clocks of the sync output and in every count-in.
- A Cakewalk load while the transport runs leaves the timer alone [probe, suite `loadtimer`].
  The second song was loaded at an odd millisecond in each state, and the first note of the
  next playback shows where the timer's runs lie. During a playback, a take, a count-in and a
  playback that has reached its end and waits for `SeqIdle`, the runs stay where they were and
  no tick is counted. With nothing running, and with a take that `SeqPlayStop` or
  `SeqRecordStop` has stopped, the load starts the timer again. So the test is whether the
  transport runs, not `SeqExpired`. A start that still waits for MIDI Start or for time code
  counts as running: a load from its callback leaves the timer alone [watch: the byte that
  counts the timer's starts goes up at a load while stopped and stays at a load during a
  playback and at one from either wait; no suite shows the two waits, since the only call
  that goes back to the internal clock afterwards starts the timer itself]. libseq had started
  the timer at every load.
- E starts at 0 at the first `SeqOpen` and carries over `SeqClose` and the next `SeqOpen` (a
  hundred close and open cycles at every millisecond phase; suite `countins`). Starting again at
  every `SeqOpen` puts the second cycle's first click 10 ms early.
- A playback start sets E to the start and counts from the last run. Its first run begins with
  a tick that does not move the position: what is at the start plays then, also when the run
  brings no tick of its own [watch]. A stop (playback or recording) counts on from one tick
  before the last run; when no run came since the start, the clock stays as the start set it.
  Seen through the count-ins that follow plays of 1 to 60 ms (246 count-ins, and suite
  `countins`): with the plain rule, the click after a play of 1 ms ends 10 ms early.
- Within a run: E moves on tick by tick, and with each tick what is due goes out (the MIDI
  Clock, events, the metronome); then the run's sync input is taken (MIDI clock, Start, Stop,
  Song Position, time code), the count-in and what follows the sync input go out, and then the
  run's channel messages are taken (the thru echo and the take). A click and an echo at the same
  run come in that order (recordings from Now 0, 7 and 1000).
- Input that arrives at a millisecond is taken at the next run after it; input at the same
  millisecond as a run waits for the following one.

Where the clock's state lives in the DLL's data segment, and how each byte was found:
`state/clock-101.md`.

### MIDI sync output (parameter 6)

1.01 has the sync output of the later versions. It never reads the parameter from a file, so
none of the songs turned it on, and the state matrix found it [probe, virtual time, suites
`syncout` and `syncplay`]. With parameter 6 of the playing sequence set:

- MIDI Clock (`F8`) goes to the sync port, stopped or playing. A counter of its own counts the
  clock's ticks down, whether the parameter is set or not; at 0 it starts again at the clock's
  ppq / 24 and a Clock goes out. It begins at 0, so the first tick of all sends one [watch].
- A start sets the counter to 1, and its first run begins with a tick in place (The clock): a
  Clock goes out at the first run of every playback, then every ppq / 24 ticks from there.
- At a start come the Song Position (`F2`, with parameter 4), then what the streams send at a
  start (patch, volume, pan, the search-back), then Start (`FA`) when the start tick is 0 and
  Continue (`FB`) otherwise. A recording does the same. Parameter 5 ("use Continue") changes
  nothing here. With Song Position on a start below one MIDI beat is a start at 0, so Start.
- A take with a count-in sends the Song Position and the streams' output at the call, and Start
  or Continue when the count-in is over. The counter is set to 1 there too, so the take's first
  tick sends a Clock (suite `syncrec`).
- The counter takes the timer's ticks only while the internal timer is the clock source. With
  MIDI sync or time code as the source no Clock goes out, stopped or playing; back on the
  timer they go on from where the counter stood. A playback on MIDI clock sends no Start, no
  Clock and no Stop. A playback on time code sends nothing while it waits, Start or Continue
  when the code has locked, Clocks as the code moves the position, and Stop at its end (suites
  `syncsrc`, `metrocode`).
- A stop sends Stop (`FC`) first, then ends the notes. The end of a playback sends it when
  `SeqIdle` takes note of the end.
- Setting or clearing the parameter, stopped or playing, only starts and stops the Clocks. A
  stop with it cleared sends no Stop.
- The parameter of the playing sequence counts, not that of another. With the ports closed
  nothing goes out.
- After a stop the Clocks go on at the tempo the playback came to (The clock).

### What waits for SeqIdle

The timer of 1.01 neither sends sysex banks nor calls the procedures of string events. It leaves
both to `SeqIdle` [probe, virtual time, suites `deferred` and `sysxport`]:

- When the time of a sysex bank event or of a string event comes, the timer puts a copy of the
  event into a ring. A string event gets a place only when its kind is registered and plays
  (registered without bit 0).
- `SeqIdle` takes the waiting events out, in their order, but only while a playback runs. At the
  end of a playback they go out first, then the stop output. `SeqIdle` while stopped leaves them
  in.
- Nothing else empties the ring. Events wait through a stop, through the destruction of their
  sequence, through `SeqClose` and the next `SeqOpen`, and go out at the first `SeqIdle` of
  whatever playback comes next.
- A sysex event sends the bank with its number in the sequence that plays when it goes out, to
  that bank's port (bank parameter 3), not the stream's. When that sequence has no bank of the
  number, nothing goes out.
- A string event calls the procedure of its kind as registered when it goes out, with the copy:
  changing or deleting the event in its stream after its time has no effect on the call. When no
  kind of its number is registered then, the event is taken out without a call.
- The ring has 64 places and no count. The 64th waiting event leaves it empty; of n events that
  wait, the last n mod 64 are left (66 leave 2, 64 leave none).
- There are two such rings: one for the numbers of sysex banks, one for the copies of string
  events. `SeqIdle` empties the first, then the second. So 2 sysex events and 63 string events
  can wait together and all go out, the banks first [code, then suite `idlerings`].
- With the ports closed, `SeqIdle` takes the events out and nothing sounds.

A program that calls `SeqIdle` from its message loop, as Cakewalk does, sees none of this except
that a sysex event goes out a little after its time. libseq keeps the rings as they are.

**`SeqIdle` in full** [code, read for question C2 of `code-reading.md`; each point has a suite]:

1. While the transport does not run it does nothing and returns 0.
2. It sends the sysex banks that wait, then calls the string events that wait (above).
3. While a take runs: on the internal clock, when the auto-stop parameter is set and Now has
   come to the stop time; with MIDI sync or time code, when the sync has said stop (a MIDI
   Stop; time code lost or jumped). Then it ends the take as `SeqRecordStop` does and returns
   1. A take does not end because nothing is left to play (suite `takeidle`).
4. Otherwise: on the internal clock, when no stream has anything left and no note sounds, or
   when the auto-stop parameter is set and Now has come to the stop time; with MIDI sync or
   time code, when the sync has said stop. Then it stops the playback as `SeqPlayStop` does.
5. After such a stop, when a standby sequence is set (`SeqSetStandbySeq`): that sequence
   becomes the playing sequence, the standby is cleared, the sequence is rewound (`SeqRewind`)
   and started as by `SeqPlayStart` without a callback, and `SeqIdle` returns 2. With no
   standby sequence it returns 1. A take that ends does not start the standby sequence, nor
   does `SeqPlayStop` [suite `standby`].
6. In every other case it returns 0.

### Playback

- At each run every event at a tick up to E goes out (event grids of 1, 7, 23 and 30 ticks,
  starts at every millisecond, 100 and 120 bpm). The start call itself sends no events.
- A playback goes in steps. A step comes where something plays (an event, a note's end, a tempo
  change the playback knew of), and else one MIDI clock of the sequence after the last step.
  `SeqGetNow` is the tick of the last step: the tick of the last thing played; while nothing
  plays it moves on in whole MIDI clocks, Now + clk × floor((E - Now) / clk), also past the end
  until `SeqIdle` reports the end (a one-event song played 26 ms gives Now 5). A tempo change at
  tick 483 makes Now 483, and it goes on in 5s from there [watch: the step counter starts again
  at 5, or at less when something comes sooner; suite `playtempo`].
- The playback follows the tempo map by an index, and does not look its position up in the map
  [watch: the tempo register read every 10 ms while the map was edited during playbacks; suite
  `playtempo`]. It keeps the index of the entry in force. At each step it goes on through the
  entries up to the step's tick and takes the tempo of the last one it passes; then it notes
  the tick of the entry after, to make a step there. So for a map that is edited while it
  plays:
  - A tempo inserted behind the position counts from the next step (inserted at 490 with the
    position at 505: 240 bpm from Now 510).
  - A tempo inserted ahead, but before the next step, counts from that step and not from its
    own tick (inserted at 508: from 510).
  - A tempo inserted far behind moves the entries up by one. The index then points at the entry
    before the one in force, and the next step takes the one in force again: nothing shows.
  - Deleting the entry in force moves the entries down by one. The tempo stays, the index now
    points at the next entry, and that entry's tempo is never taken: with 60 bpm from 480
    deleted at 505, the playback stays at 60 past the 240 bpm at 960 and takes 90.5 at 1500.
  - `SeqSetTempo` and `SeqClearTempoMap` set the running tempo at once (The clock) and leave
    the index: the tempo lasts until the index moves on.
  - Past the end, until `SeqIdle` reports it, the steps and the index go on (state matrix,
    "ended").
- The playback reads its streams as it goes [probe, virtual time; suites `playedit`,
  `playports`]. The start lists the sequence's streams, in the order of their handles, and
  keeps for each the index of its next event. A stream made after the start does not play.
  - An event is read when its time comes, with the stream's parameters as they are then: mute,
    Key+, Vel+, Time+, channel and port. A note's end keeps the key, channel and port it began
    with. The loop count and the loop's period are those of the start (setting the loop count,
    archived or the track is refused while the transport runs).
  - The index is a number, and edits do not move it. An event inserted before it makes the
    event before the index play again; one deleted before it makes the next one be skipped. An
    event inserted ahead plays in its place.
  - A stream plays in its stored order. In a stream that is not sorted an event with an earlier
    time than the one before it plays late, at the same step.
  - At a step every stream in turn plays all that is due. What is behind the position plays at
    the next step, whatever made it late: a Time+ set, Now set forward, an event inserted. A
    note played late ends its duration after the tick it was played at.
  - A start, and the auto-shuttle's wrap, go on in each stream from after its last event before
    the start tick, by index. A loop goes on in the pass the tick falls in. The next pass begins
    at once when the index passes the last event; when a delete leaves the index at the end,
    no further pass comes.
  - `SeqSetNow` and `SeqRewind` during a playback move the position and nothing else. No note
    ends in the call, no index moves, nothing plays again; the next step comes when it was due.
  - `SeqSetPPQ` during a playback rescales the events and Now. The clock keeps its ppq (The
    clock), the notes sounding keep their end ticks, and the steps are the new ppq / 24 from
    the next one on.
  - After the last event the playback steps on until `SeqIdle` takes note of the end. An event
    appended meanwhile plays.
- The auto-shuttle wraps at its stop: E goes back by the loop's length and one tick more, keeping
  the rest, and the events after the rewind time play in the same run (E3_SHTL). The wrap ends
  the notes the playback has sounding. A note held on the input and echoed (MIDI thru) and the
  metronome's click stay on (suite `metrorun`).
- `SeqClose` sends nothing itself. The All Sound Off and sustain off on every channel seen before
  came from Wine's ALSA driver (`midiOutReset`), which virtual time leaves out.

### The metronome

The metronome is a machine of its own. It is switched on and off by the transport calls, and in
between it counts the engine's MIDI clocks, whether anything plays or not [probe, virtual time;
watch; suites `metronome`, `metrorun`, the `play_*METR` and `play_E3_M*` suites]:

- A start turns it on when its parameter is set at that moment: 13 for `SeqPlayStart`, 14 for
  `SeqRecordStart`. A start without the parameter leaves it as it is, on or off. Setting the
  parameters during a playback changes nothing by itself, in either direction.
- A stop turns it off when its parameter is set at that moment: 13 for `SeqPlayStop` and for
  the `SeqIdle` that ends a playback, 14 for `SeqRecordStop`. So a metronome whose parameter
  was cleared during the playback is left on by the stop. It then clicks on while the engine is
  stopped, through later playbacks and takes, and after their stops, until a stop finds its
  parameter set. A playback that has reached its end clicks until `SeqIdle`.
- Turned on, it is set to the start position: the measure, and the whole MIDI clocks into it
  (the position in ticks divided by ppq / 24, rounded down). From tick 202 at 120 ppq it stands
  40 clocks into the measure, as from tick 200, and the click of tick 240 comes 8 clocks after
  the start, at tick 242.
- A clock of the metronome is a MIDI Clock of the engine's own clock (MIDI sync output, above):
  the same counter, so a start, which sets that counter to 1, brings the metronome's next clock
  at once. At each clock: when the clocks into the measure are a whole number of beats, it
  clicks; then it counts one more; at the end of the measure it takes the meter of the next
  one. A meter inserted ahead counts when the metronome comes to its measure. `SeqSetNow`,
  `SeqRewind`, `SeqSetPPQ` and the auto-shuttle's wrap do not touch it.
- It keeps the sequence it was started with: when another sequence becomes the playing
  sequence, the beats stay those of the first one's meters.
- The note, the velocity and the duration are read from the engine's copy (Files, The
  metronome's note) at each beat. Velocity 0 and duration 0 give no click; the beats go on.
- The click is a note in the table of notes on. Its end is the end of the metronome's note as
  it is set then: when the key or the channel was changed while a click sounded, that click
  stays on until the stop. A stop ends the click that sounds first, then the other notes, also
  when it leaves the metronome on.
- How long a click lasts is a place in the beat, looked for at every clock. Duration 1 ends it
  one clock before the next beat. Otherwise it ends duration - 2 clocks into the beat (duration
  2 ends the click at once); from one clock less than the beat on, the next click ends it. The
  last clock of a measure ends any click. (Durations 0 to 127 in 4/4, 3/8, 6/4 and 2/16.) Only
  the clock at that place ends the click: one that sounds when a start sets the metronome
  further into the beat lasts until the next click.
- With MIDI sync or time code as the clock source the MIDI clocks stand still (External sync,
  The clock source), and the metronome with them. A playback on MIDI clock has no metronome. One
  on time code sets it when the code has locked, and it then counts the clocks the code brings
  (suites `syncsrc`, `metrocode`).
- After `SeqClose` the DLL's metronome goes on with the sequence that `SeqClose` destroyed.
  libseq turns it off when its sequence goes.

The DLL keeps this in five words [watch, `state/clock-101.md`]: on or off, the measure, the
clocks of a beat, the beats of the measure, and the clocks into the measure.

### The count-in (parameter 16)

The count-in is the metronome. Until 2026-11-29 this section had rules of its own for the
count-in's clicks, built on the clock's position. They gave the DLL's clicks wherever the
position and the sync counter were in step, which was every case tried until then. A count-in
begun before the timer's first run, and one after a playback from a tick between two MIDI
clocks, showed that the clicks follow the sync counter (state matrix, state `countin`; suite
`countphase`).

- `SeqRecordStart` with a count-in sets the metronome to Now, with the meter there, and turns
  it on, whatever parameter 14 says (The metronome). A meter or a Now that changes after the
  call does not change the count-in's clicks.
- The metronome counts the MIDI Clocks of the sync counter, so the first click comes at the
  first MIDI Clock after the call where Now is on a beat. That counter is not the position:
  it begins at 0 when the DLL is loaded, so the very first tick is a MIDI Clock and the next
  comes four ticks later, and a playback start sets it to 1, so it is in step with the start
  and not with the clock's multiples.
- The callback's beats left are the whole beats of the ticks the count-in has left (the
  countdown, below), whatever Now does to the clicks: with Now one clock off a beat the last
  click comes at the end, and (1, 0) is still called before it.
- A second counter, P, decides the end. The first `SeqCreateSeq` sets it to -1. A count-in's
  end sets it to the clock's -1. A playback start sets it to the start's tick less what that
  tick is past a MIDI clock, so the end of a later count-in does not depend on where in a
  clock the playback started (starts from ticks 0 to 12, suite `countphase`). It carries over
  `SeqClose` and `SeqOpen` like the clock.
- At the call the target is (trunc(P / clk) + 1) × clk + the count-in's length - clk, with C's
  truncation toward zero (P = -1 gives clk, not 0).
- It ends at the first run where P reaches the target. Then the clock and P start again at
  -1, counting from one tick before that run, and the take's position is the clock plus the
  start (Now, rounded down to a MIDI beat with Song Position). Seen in the stamps of input
  after the count-in: from Now 1000 with Song Position the take begins at 990, without it at
  1000, and the stamps after the start are the same as from Now 0 (suite `countins`).
- The take begins as a start does, with a MIDI Clock at its first tick. The metronome is not
  set again. With parameter 14 it counts on from where the count-in left it, and the clock
  that comes early moves its beats: where the count-in's clocks and its end are not in step,
  the last click of the count-in comes before the take begins, or the take's first click a
  clock after its begin. Without parameter 14 the take begins by turning the metronome off,
  and the count-in's last click lasts until the stop (suite `metrorun`).
- A click that the metronome left sounding when the take was started ends in the count-in at
  its place in the beat, as any click does.

**The countdown** [watch: the word at 01E2 of the data segment, read at every millisecond of
count-ins begun in three states (the first after the DLL was loaded, one after a take that
ended at its stop time, one after a start that no run had followed), with and without a
`SeqPlayStop` in the callback; `state/clock-101.md`]. The DLL keeps the count-in as a
countdown of ticks. The call sets it to the count-in's length (480 for a measure of 4/4 at
120 ppq). Every step of the position takes its length off. The step that was pending at the
call takes its whole length when it comes, however much of it had gone by: a MIDI clock, or
nothing when the pending step is the tick in place of a start or of a count-in's end that no
tick has followed. From there every tick is a step of one. The count-in ends at the run
where the countdown has come to 0, and the callback's second word is the countdown divided by
a beat's ticks. The counter P and the target above say the same in libseq's terms; the rule
for the beats left was changed to this one, which gives the same values as the old (a beat
less at every 24th MIDI Clock) in every suite.

**Calls during the count-in** [probe, suite `countcalls`]. The count-in's callback may call the
engine. Three calls behaved in ways libseq had not known (state matrix, state `countin`):

- `SeqSetNow` and `SeqRewind` set Now as while stopped. The count-in goes on to its end, and
  the take begins at the new Now, with the tempo there; the sync output sends Continue, not
  Start. The streams keep the places the start call gave them. So an event before the new Now
  plays at the take's first step, and a note among them lasts its duration from there (Now
  set from 0 to 240: the note at tick 0 plays when the take begins, at position 240).
- The auto-stop and the auto-shuttle (parameters 23 to 27) are read as the take plays, not at
  the call (Playback, The auto-stop and the auto-shuttle). What the callback sets counts:
  auto-stop turned on, turned off, a new stop time, a shuttle set up.
- `SeqPlayStop` returns 1 and the stop output goes out; a click that sounds ends. From then on
  the engine's functions see a stopped playback of a take, as after `SeqPlayStop` in a take:
  a second `SeqPlayStop` returns 0, `SeqRecordStop`, `SeqIdle` and `SeqRecordStart` do
  nothing, `SeqExpired` is 0, and a Cakewalk load starts the timer again. But the count-in is
  not over. The callback is called on and the beats count down. The stop takes off the
  countdown what has gone by of the pending step (0 to 3 ticks; it adds 1 after a start that
  no tick has followed), and the step still takes its whole length when it comes. So a stop
  before the first step ends the count-in up to 3 ticks sooner, or 1 tick later, and the
  beats left can drop by one at the stop [watch: the countdown before and after the stop
  in seven states; then the suite: a count-in after a take that ended at its stop time ends
  one timer run sooner with the stop than without]. The clicks follow the
  metronome's stop rule (The metronome): with parameter 13 set the stop turns the metronome
  off and the rest of the count-in is silent, without it the clicks go on. When the count-in
  ends, the position starts to run as a take's does: the sync output sends Start, Now moves,
  the tempo map is followed, the metronome clicks by parameter 14. And nothing plays, however
  long it runs. The auto-stop time does not end it. The auto-shuttle takes the position back
  at its stop, by the loop's length and one tick as always, and nothing goes out. `SeqSetNow`
  moves the position. Only `SeqPlayStart` leaves this state: it starts from Now as from any
  stop, and the take goes on.
- When the callback gives up (answers 1) after `SeqPlayStop`, the start call returns 0 and the
  count-in is over, and nothing else happens: the engine's own stop finds a stopped playback.
  The take stays (`SeqExpired` 0), Now stays, and the metronome clicks on. In the DLL this
  is a dead end: a `SeqPlayStart` after it returns 1, and the `SeqRecordStop` that follows
  never returns. libseq's returns (not in the suite).
- `SeqPlayStop` and then `SeqPlayStart` in the callback start the playback at once, and the
  start call never returns: its callback is called for ever. After `SeqRecordStop` from the
  callback the DLL also counts in for ever. libseq ends the count-in in both cases and returns
  (not in the suite; the second is a listed exception of the state matrix).

### Recording

- Input is taken at the next run and stamped with the take's own clock at that run (Recording,
  The take's clock); during the count-in, and in the run that ends it, with the start (1,002 of
  1,002 inputs, one per millisecond).
- The take needs a stream of its own. With 256 streams in the sequence (256 takes without a
  cleanup) `SeqRecordStart` answers 0, sends the Song Position all the same, and records nothing.

### Following MIDI clock (source 1)

- Input is taken at runs, as above. Start or Continue: the start call returns after that run;
  the position is 0, or the last Song Position received while stopped. Clocks taken in the same
  run as the Start are held for the next clock.
- Each clock, one by one: the position moves on ppq / 24 ticks and the events before it go out at
  that run; Now becomes the last event sent, else Now + ppq / 24 (not for the first clock after
  the start). Runs without a clock send nothing.
- Stop: All Notes Off at the run that takes it (sent through `SeqIdle`); Now stays.
- `SeqSetNow` and `SeqRewind` during the playback move the position, and the next clock goes on
  from there. `SeqSetPPQ` rescales Now, and a clock still brings the ticks of the engine's
  clock (ppq / 24 of the ppq it had when `SeqSetPlayingSeq` took it), not of the new ppq (1.01;
  state matrix, states "clockplay" and "clockrec").
- 19 runs with clocks 1 to 37 ms apart at random, events every 1, 7 or 23 ticks: every event and
  every Now reading at the millisecond.

### Following MIDI Time Code (source 3, 30 fps)

The rules of this section were found with scripts, and they hold for the cases they were
found in. How the engine comes to them, and what it does with code that has gaps, is in the
next section.

- The decoder counts in groups of two frames. A quarter frame's code time, in quarter frames, is
  8 G + 4 b + its piece, where G is the group the decoder expects and b the low bit of the frames
  of the last label read (taken over at piece 1). G moves on by one at a piece 0 that follows a
  piece 7. A piece 0 inside a group (after its pieces 0 to e - 1) starts the next group at the
  nearest group start: G moves on by one when e is 4 or more, and not otherwise; that piece 0's
  own time is one quarter frame after the last one. At piece 7 the label is compared with G at
  group resolution (suite `mtcbreaks`: groups broken after 0, 1, 2, 4, 6 and 7 pieces, with the
  next label 0, 2 and 4 frames on).
- The lock: once two labels in a row were read, the run that takes the next quarter frame (the
  piece 0 after the second label) sends the patch, volume and pan of the streams and the Song
  Position of the start ahead (below, for the label's time plus `ChaseDelay`); from then on the
  callback gets (4, ...). With code 1.5 times too fast the piece 0 comes in the same run as the
  label, and so does the lock output. Locking at the label's run instead is 10 ms early for code
  at normal speed.
- The chase ends at the first run whose first quarter frame lies `ChaseDelay` of code (240
  quarter frames for 2 s) after the second label's last quarter frame, once the next quarter
  frame would lie at or after the SMPTE offset; the start call returns after that run (code from
  10:00 at 20 phases; code from 17:00 with offset 20:00). Measuring from the latest quarter frame
  of the run, or from the lock's run, misses 2 to 16 of the 20 phases.
- Now at the start is found at the lock, for the target: the frame that begins at the lock
  plus `ChaseDelay` (50 frames at 25 fps). It is the first MIDI beat (ppq / 4 ticks) at or
  after the target's tick, by the tempo map, with the target's time taken exactly; 0 for a
  target at or before the offset. A target that falls on a MIDI beat starts there: code from
  frame 6 at 100 bpm locks at frame 10, the target is frame 60, tick 480, and the start is 480.
  A target a fraction of a tick past a beat (450.08 ticks at 97 bpm) starts at the next beat
  [probe, suite `codebeat`]. The scripts of 2026-11-07 had (floor(T / beat) + 1) × beat. That
  is the same for every target that is not on a beat, and no suite had one that was. The lead
  is between 0 and one MIDI beat, whatever the code's phase. Labels that name odd frames (code
  that begins at an odd frame) lock and start by the same rule (suite `codebeat`).
- Following [watch: the clock's two accumulators, read after every run; `state/clock-101.md`,
  On time code; suite `codemove`]. The clock is the same clock as on the timer, and only its
  time comes from the code. The time that has run is the code's time since the SMPTE offset:
  every quarter frame sets it, and between quarter frames the timer moves it on by its period.
  A run counts ticks while the time of the next tick is not above it, and each tick does its
  work: the playback's step, the MIDI Clock, the metronome. At the lock the time of the next
  tick is the start's, by the tempo map. The start lies up to a MIDI beat ahead of the code,
  so the playback begins when the code has come to it, with a tick that does not move the
  position. Within a run the timer's period is added and the ticks are counted first; the
  run's quarter frames are taken after.
- This replaces the earlier rule (at each run the position is the code time of the run's
  first quarter frame, rounded to the nearest tick, and the clock goes on from the last). The
  earlier rule gave the same positions in all it was matched on: 4,868 follow runs and 17,394
  positions at 100 and 120 bpm, every arrival phase.
- Only the time comes from the code; the position is the ticks counted. So a call that moves
  the position or changes the tempo during the playback does what it does on the timer.
  After `SeqSetNow` or `SeqRewind` the playback goes on from the new position. After
  `SeqSetTempo` or `SeqClearTempoMap`, and at a tempo change the playback comes to, the ticks
  have the new length from the next tick on. `SeqSetPPQ` rescales Now and the ticks keep
  their length. `SeqSetFrameOfs` changes nothing once the playback runs: the offset counted
  once, at the lock [state matrix, states "codeplay" and "coderec"; suite `codemove`].
- The tempo ratio does not count on time code: neither the code's time nor the timer's part
  between quarter frames is scaled by it [watch; suite `codemove`].
- When the code stops, the timer moves the clock on and the playback plays on. At the first
  run where the timer has moved the clock by more than `FlywheelAmount` since the last quarter
  frame, the end is noted, and the next `SeqIdle` ends the playback: the stop output goes
  out and `SeqIdle` returns 1. With `SeqIdle` called all the time, as a program does, that is
  the stop seen before. Without `SeqIdle` the playback runs on, by the timer, for as long as
  there is something to play, and `SeqExpired` stays 0 (one second and 3.6 s tried). It is a
  matter of time and not of position: `SeqSetNow` before the code stops changes nothing
  [watch, then suite `codeend`].
- A label whose group differs from G is a jump. The decoder goes on with the group it expected.
  At the run that takes the 24th quarter frame after the jump group's piece 0 the end is noted,
  and the next `SeqIdle` ends the playback. Until then the playback goes on with the code as
  if it had not jumped: the clock's time moves on by the quarter frames counted (a jump of 10
  s forward, no `SeqIdle` for 600 ms; suite `codeend`). While following, the label of a group that began inside
  another is not read, so such a jump stops the playback one group later (jumps of -60 to +60
  frames; breaks inside a group). Comparing that label too stops it a group early; dropping the
  group altogether also drops it in the chase, where code that comes back after a pause locks a
  group late.
- During the chase a label that differs is taken as the new code, and the lock waits for two
  labels again; the lock output goes out once more.

### How the engine follows time code [code]

Read on 2026-11-28 for question C10 of `code-reading.md`: the routines that take a quarter
frame, keep the count, make the lock and set the clock's time. This is a description, not the
code. Everything in it is marked `[code]` until a suite shows it; the rules above, which came
from scripts, are what it produces for code without gaps at its own speed.

**What the engine keeps for itself.** A frame rate (24, 25 or 30, with a flag for drop
frame), the rate's code as quarter frames carry it, and an SMPTE offset in frames. `SeqSetFPS`
and `SeqSetFrameOfs` set them at every call, for whatever sequence; a Cakewalk load does too
[watch]. From the rate and the options it works out two lengths whenever the rate is set: the
chase in frames (`ChaseDelay` times the rate, divided by 10 and rounded; `ChaseDelay` is
kept between 5 and 50) and the flywheel in quarter frames ((rate times `FlywheelAmount`, plus
1) times 2, divided by 5; `FlywheelAmount` is kept between 1 and 50). When a wait begins it
works out the time of a quarter frame in the clock's units: ppq times 250,000, divided by the
rate. For drop frame that time is longer by one part in 999, and the remainder is carried.

**The decoder.** It keeps the label's four fields as the pieces fill them, the piece it
expects next, a counter of groups that began in order (0 to 2), a count of quarter frames, a
phase (4 when the label's frame number is odd), the code's time N, and how many quarter
frames were counted since the last one arrived. For every quarter frame:

1. A piece other than the one expected sets the counter of groups to 0. The piece expected
   next is this one plus one.
2. The piece's four bits go into their field. At a piece 0, when two groups began in order
   before it, the fields make a label: a frame number F, and the phase from its low bit. A
   label in the last minute before midnight counts as a negative number of frames. When
   fewer groups began in order, the counter goes up instead.

**The lock.** While the start waits, such a label is tried. The rate's code in it must be the
engine's. The target is F plus the chase's frames, and at least the offset. The start position
is found for the target, and its Song Position must not be above 16383: this is the limit of
"4096 quarter notes", the 14 bits of a Song Position. Then the count is 4 F; the count at
which the chase ends is 4 times the target, less the quarter frames a tick lasts (rounded
up); N is F less the engine's offset, in quarter frame times; and the clock's time is set to
N. The time of the clock's next tick is N as well, so a tick is due at once, and the ticks
follow at the running tempo. From here the chase runs, and the clock with it.

**The count runs with the clock.** At every tick the clock counts (at the usual tempos that
is at least once in every timer run), and before every quarter frame is looked at, the count
catches up: while N is not above the clock's time less one quarter
frame's time, N grows by a quarter frame's time and the count by one. So the engine counts
quarter frames by its own clock, with code or without. When four or more are counted with no
quarter frame between, the counter of groups is 0 again.

**A quarter frame corrects the count.** The difference between its piece and the count
(with the phase) is taken modulo 8 into the range -3 to 4. That is by how many quarter frames
the count, and N, are moved. So a quarter frame that comes late or early moves the count to
the nearest place its piece fits: the "whole groups after a gap" seen by watching. At a piece
0 that completes a label, the label is compared first: 4 times (F + 2) should be the
corrected count. The third label in a row that is not is a jump: a chase goes back to waiting,
and in a playback the end is noted for `SeqIdle`. Then the clock's time is set to N.

**The timer.** At a tick, after the catch-up: when more quarter frames than the flywheel's were counted
since the last one arrived, a chase goes back to waiting and in a playback the end is noted
for `SeqIdle`. In a chase, when the count has reached the count at which the chase ends, the
playback starts.

**Setting the clock's time, and the code's speed.** With `SyncAllowRateTweak` at 0 the time
is simply set. Otherwise the engine keeps a reference (N when it last measured) and the sum
of the corrections since (N less the clock's time, each time it is set). The code has moved
by B, N less the reference; the clock by itself has moved by A, B less the sum. Once A is 128
timer parts or more, and the sum is 8 timer parts or more either way, the timer's part is
measured again: B divided by the runs A stands for, rounded, if that lies within its bounds.
The reference is N then, and the sum 0. A sum below 8 parts changes nothing and the span runs
on. When 50 or more quarter frames were counted since the last one arrived, the time is set
without measuring and the reference starts again. The bounds are half and twice the timer's
period. `SeqSetSrcClock` sets the timer's part again: to the period for MIDI sync and time
code, where the tempo ratio does not count, and to the period times the ratio for the
internal clock. So a measured part lasts over a stop and a new start, until the clock source
is set again (suite `codespeed`, its last playback).

**What a new wait keeps.** A start sets the counter of groups to 0 and clears the flags of a
chase or a playback. The rest of the decoder stays as the last code left it: the piece
expected, the label's fields, the count. A stop makes the engine deaf to quarter frames; a
new start hears them again, also those of old code that is still running. A label that is
refused for its rate sets the counter of groups to 0, and the next two groups bring it to 1
and 2 again. This is behind the lock that came one group early after a playback on 30
fps code (Open). The 30 fps code was still coming in when the wait of the next playback, at
25 fps, began. Its labels were refused one after the other, and the counter stood at 1 when
that code ended at the end of a group, so the new code needed one group less. The reading
predicted the rest, and scripts on the DLL then showed it [probe; suite `codegap`]: with one group more of
the old code (368 quarter frames in place of 360) the next lock comes one group late, since
the counter stood at 2 and the first label tried was a stale one; with two groups more (376)
it comes on time. With old code at the same rate as the new, the old code's tail is locked
to and lost again, and the new lock is on time (296, 300 and 304 quarter frames).

**Drop frame.** The label of 30 fps drop frame code leaves out two frame numbers at every
minute but each tenth. The frame number the engine takes from it counts the frames that are
there: 17982 for each ten minutes, and within them 2 less for every minute begun after the
first. So the count goes on over a minute's start, where the labels jump by two. The offset
is in the same frames. A quarter frame lasts a 999th longer than at 30 frames a second, with
the remainder carried, so the count keeps the pace of 29.97 [code, then suite `codedrop`].

Not read, and left so when C10 was closed: how the start itself is made once the chase ends,
how the start position is found for the target (libseq has the rule of scripts: the first
MIDI beat at or after the target, suite `codebeat`), and the two handlers beyond the calls
into these routines.

**Full Frame messages.** The input routine has a path for the time code Full Frame message
(F0 7F, device 0 or 7F, 01 01, hours, minutes, seconds, frames): it would keep the four
fields, and while a start waits, the next quarter frame would lock at that time at once,
without waiting for two labels [code]. Nothing reaches this path. The driver hands over a
sysex message only while `SeqReceiveSysxBank` has given it buffers. The engine then passes the
bytes of a universal message (second byte 7E or 7F) to the input routine one by one, and the
bytes of 80 and above among them, the F0 and the F7, arrive there as bytes of a port that
does not exist. The routine never sees the message begin, and takes the rest as data bytes
without a status [code]. After a Full Frame message came in during a receive, the four
fields were still 0 [watch]. So a Full Frame message does nothing in 1.01, and libseq ignores
it. No suite: there is nothing to see. (The word that says "a Full Frame message waits" is
one of the words of `state/access-101.md` that nothing can set.)

**What the suites show of this.** libseq's count, lock and chase are built to this
description since 2026-11-28, and every suite recorded on the DLL passes: the earlier ones
(`mtc`, `mtcbreaks` with its broken groups, `metrocode`, `takecode`, `codemove`,
`codeend`) and `codegap`, which was written from the description. `codegap` has the code
pause for 50, 100 and 300 ms (the count is moved on by one, one and four groups; the labels
that follow no longer fit it, and after the third `SeqIdle` ends the playback), leaves out one
and three quarter frames (the count ran on by itself; nothing is noted), takes the code away
for 800 ms and brings it back (the count starts again; the end was noted), and lets the tail
of 30 fps code run into a wait at 25 fps (the lock one group early, one group late, on time).
`codereg` shows the rate and the offset the engine keeps for itself: a new sequence played
after one that had an offset starts at its own position and late by that offset; an offset or
a rate set on another sequence counts; and after a Cakewalk load both are the file's, so code
of the old rate is refused. `codespeed` plays code at 0.75, 1.5 and 0.9 times its speed, and
a second playback after one on slow code without `SeqSetSrcClock` between; `codespeed0` is
the same with `SyncAllowRateTweak=0`. The two recordings of the DLL differ in 120 message
times, and libseq gives each. `codelimit` shows the limit at its exact place: the last
label that is taken and the first that is not, two frames apart. `codedrop` is on 30 fps drop
frame code: over a minute's start, where the labels leave two numbers out, nothing is noted;
with a pause after it the labels no longer fit, as at 25 fps; over a tenth minute nothing is
left out. `codeslow` plays at 30 and 20 bpm, where a tick is longer than the timer's period:
the chase ends, and lost code is noted, at a tick and not at a run. `codebeat` shows where
the playback starts: targets before, on and a fraction past a MIDI beat, with labels that
name even and odd frames.

### What is still open here

- 2.10 and 3.00 in virtual time (2.10's MIDI clock output already agrees with the clock above).
- Other meters and resolutions for the count-in; 24, 25 and 29.97 fps time code at every phase.

## Locate delay

`SeqPlayStart` sends the SPP, then waits `delay × 55 ms` (VARS 15; 55 ms is the DOS clock tick)
by calling `GetCurrentTime` in a loop, then sends Continue, all before it returns [probe, Wine
relay trace: 2,719 `GetCurrentTime` calls on the program's thread between the two messages].
On Windows 3.1 the timer interrupt runs regardless; the 86Box takes show what the engine does
there: the idle Clock continues through the delay, and playback timing starts at Continue (first
note full length, the next one 2 s after Continue). On unchanged Wine only one thread runs 16-bit
code at a time, so the engine's timer callback cannot run during that loop: no Clock, no events,
and the overdue clocks come out in a burst afterwards (15 in one millisecond), which also
shortens the first note (214 ms instead of 490) and brings the next one 1.71 s after Continue.
With interrupt-time callbacks (`krnl386-irq.patch`, `#! irq`), the probe gives what 86Box gave:
Clock every 20 ms or so through the delay, no burst, the first note 5 to 9 ms after Continue and
490 to 498 ms long, the next one 2.0 s after Continue (2.10 and 3.00, two runs each). The suite
`play_E3_SPPD` runs this way. 1.01 has no locate delay and plays the same either way. The Win16
lock can also delay the timer callback whenever the program's thread is busy, so Wine's timing
without the patch is a little less exact than 86Box's.

## Sysex banks and markers

- A bank handle packs the sequence like a stream handle: 0x0100 is bank 0 of sequence 1, in all
  three versions [probe: ENG_SYSX, bank 0 "GM on", `SeqGetSysxBankLen(0x0100)` = 6].
  `SeqGetSysxBankName(bank, buffer, size)` (4 words) returns the name's length;
  `SeqSetSysxBankName(bank, name)` 3; `SeqGetSysxAscLen(bank, flag)` 2 (31 for the 6-byte bank
  with flag 1); `SeqEmptySysxBank(bank)` 1 [probe].
- `SeqGetMarkerName(seq, index32, buffer, size)` (6 words) returns the name's length ("Locked",
  6) [probe]; marker indexes are 32-bit, as in `SeqGetMarkerTime` [trace].
- **Locked markers keep a frame** [probe, suite `markers`]. The flag of `SeqGetMarkerTime`,
  `SeqSetMarkerTime` and `SeqInsMarker` is the SMPTE lock. A locked marker is kept as the frame
  of its tick (`SeqTick2Frame`, with the frame offset); `SeqGetMarkerTime` turns that frame back
  into a tick with the tempo map and the frame rate as they are then (`SeqFrame2TickRndOpt`,
  rounded). So the tick moves with a new tempo or rate: SILENT.WRK's marker at 2880 reads 2878 at
  84 bpm and 30 fps (frame 514), 1439 at 42 bpm, 1799 at 24 fps. A file stores the tick; the frame
  is taken when the file is read. `SeqMarkerForTime` and the time order of `SeqInsMarker` and
  `SeqSortMarkers` (which returns the number of markers) use the converted ticks. `SeqInsMarker`
  puts a marker after those at the same time.
- A marker's name of more than 127 characters becomes an empty name, in `SeqInsMarker` and in
  `SeqSetMarkerName`, and both answer 1. `SeqSetMarkerName` with an empty name sets it and
  answers 0 (suite `markername`).
- **Bank details** [probe, suite `sysex`]: parameter 1 is the auto-send flag, 2 the bank number
  (signed 16 bits, -1 for a bank made with `SeqCreateSysxBank`; a save writes only banks numbered 0 to 255, suite `banksave`), 3 the port the bank's events go to during a playback (signed
  16 bits, 0 as loaded; a port that is not there gets nothing; suite `sysxport`); 0, 4 and 5 read 0 and cannot be set (the set
  returns 0). `SeqGetSysxBankName` copies as much of the name as fits and returns 1 only when a
  name was there and all of it fitted. `SeqSysxBin2Asc` writes "XX " per byte with CR LF after
  every `n` bytes, nothing at all for an empty bank, and returns the number of bytes;
  `SeqGetSysxAscLen` is the length of that text plus 1. A bank file (`SeqSaveSysxBank`) holds the
  bare bytes; `SeqLoadSysxBank` replaces the bytes and keeps the name and parameters.
  `SeqCreateSysxBank` gives the lowest free id.
- `SeqConfigMidi(hwnd)` (1 word) shows the "Select MIDI Devices" dialog (Devices, above).
- `SeqSysxAsc2Bin(bank, text, &position)` turns the text of the "Edit Bytes" dialog back into the
  bank's bytes; Cakewalk Professional 2.00 calls it on OK and says "Not a number!" when it returns
  4 [trace]. Through the probe [probe]:
  - Pairs of hex digits separated by white space (including CR LF), upper or lower case; a group
    of one digit is one byte, a group of three is split after two digits ("123" is 12 03). Data
    bytes above 0x7F and F0 inside a message are accepted. Several messages may follow each
    other.
  - Results: 0 done; 1 the text does not start with F0 (also an empty text); 2 the last message
    has no F7; 4 a character that is not hex (a comma too), whose offset in the text goes to the
    32-bit value at `position`. On any error the bank keeps its old bytes.
  - `SeqSysxBin2Asc` and `SeqSysxAsc2Bin` are inverse: the banks of ENG_SYSX come back unchanged.
- The three words after the callback of `SeqReceiveSysxBank` are a far pointer to bytes and
  their number: a message to send before the receive begins, such as a dump request [code,
  question C3]. In 1.01 they never go out: the engine sends them to port 0xFFFF, which no
  machine has, and the send gives up at once. The DLL sent nothing in any case tried (suite
  `sysxcalls`). libseq does not send them either.
- `SeqReceiveSysxBank(bank, callback, 0, 0, 0)` (6 words), and in 3.00 also
  `SeqReceiveSysxBankEx(bank, callback, 0, 0, 0, 0, 0)` (8 words), which is what Cakewalk
  Professional 2.00 calls from its Sysx view [trace]:
  - The engine hands the MIDI input driver a buffer for system exclusive data
    (`midiInPrepareHeader`, `midiInAddBuffer`) [relay] and calls the callback in a loop, with
    the number of bytes received so far and the free memory (`GetFreeSpace`), both 32-bit.
    Professional shows them as "14 bytes received (space for 2109181952)" until Done.
  - The loop ends when the callback returns non-zero. The result is 1, or -2 (0xFFFE) when the
    bank is still empty; -4 when the input buffer could not be prepared (unpatched Wine;
    Professional then says "Out of memory") [probe, trace, relay]. With fewer than 2 receive
    buffers (`SysxReceiveBuffers`) a message that comes in counts in the bytes the callback sees
    but stays out of the bank, and the result is -4 when the callback ends the loop (1.01: suite
    `options2`).
  - Every complete message is appended to the bank, also to a bank that already has bytes.
    Universal messages (F0 7E and F0 7F) are left out; channel messages are ignored [probe].
  - The engine prepares `SysxReceiveBuffers` buffers of `SysxReceiveBuffersSize` bytes (128 and
    512 by default, `TTSSEQ.INI`). A longer message fills several buffers. 1.01 and 2.10 look for
    universal sysex in every buffer, not every message: a buffer whose second byte is 7E or 7F is
    left out, even in the middle of a message. 3.00 looks at messages only [probe, suite
    `options1`].
- `SeqSendSysxBank(bank, 0, 0)` sends the bank's bytes in packets of `SysxSendPacketSize` bytes
  (1024 by default), cut without regard to where messages begin and end, one `midiOutLongMsg`
  each. Between packets the engine waits in a loop that reads `GetCurrentTime`, before the call
  returns; the wait does not depend on the packet size or the timer settings [relay, probe]. In
  virtual time, with USER's tick count on the same clock (`user16-vtime.patch`), the packets go
  out exactly 60 ms apart (1.01: suites `options1`, `options2`); on the host's clock Wine's took
  about 65 ms. On Windows 3.1, whose tick count moves in steps of about 55 ms, the gap will
  vary. Wine's ALSA driver adds an F0 or F7 to a packet that does not begin or end with one,
  so the fake port logs every packet as a message of its own.
  - Its two words are a far pointer to a callback of the program [code, question C3; suite
    `sysxcalls`]. The engine calls it before each packet with the number of bytes sent so far
    (32 bits), and once more at the end with all of them. When it answers anything but 0 the
    send stops, and `SeqSendSysxBank` returns 0. The programs pass a null pointer.
  - The bank goes to its own port (bank parameter 3). libseq had sent it to the first port.
- Receiving sysex under Wine needs Wine's 16-bit MMSYSTEM to pass input buffers between 16 and
  32 bits, which Wine 9.0 does not (`tools/ttsprobe/wine/mmsystem16-midiin.patch`).

## Files

- `SeqLoadCakewalkFile(name, 0, callback, value32)` in 1.01/2.10, `(name, 0)` in 3.00; returns the
  new sequence [trace, probe]. The callback is the program's `LoadProc` (below).
- `SeqSaveCakewalkFile(seq, name, value32, callback, value32)` (9 words) in 1.01/2.10, with the
  program's `SaveProc` [trace].
- `SeqSaveMidiFile(seq, name, value32)` (5 words) [trace].
- The four file functions work on memory when the file name is a null pointer [code, question
  C3; suite `memfiles`]. The word after the name in the two loads is then a global memory
  handle, and the engine reads the block as it would the file; the block stays the caller's.
  The double word after the name in the two saves is a far pointer to a word: the engine
  writes into a new global memory block and puts its handle there (0 when the save fails or is
  cancelled). The callbacks are those of a file. With no name and no handle a load answers 0
  with file error 7, as for a file that is not there. The programs pass a name and zeros.
- The same song saved by each version through the probe (no callback) [probe]:
  - 1.01 and 2.10 write the same file except VARS byte 77 (transmit MIDI sync): 1.01 writes 0,
    also with parameter 6 set (suite `clockreg`); 2.10 writes 254 ("off"). Without the program's callback both leave
    out the program's chunks: the string event table (22) and the comments (8).
  - 3.00 writes those itself: the comments right after VARS, then a new 6-byte chunk 28, which
    the earlier versions never write. It writes chunk 22 only when event kinds are registered
    (Professional's file has "MCICmd", "Wave", "Text").
  - The MIDI files of 1.01 and 2.10 are identical; 3.00's differs.
- Chunk 28 (3.00): three 16-bit words, 6, then parameter 31, then parameter 30. Every file of
  Cakewalk Professional 2.00 holds `06 00 01 00 00 00` [probe].
- Chunk 16 holds the MIDI thru settings (parameters 7 to 11), chunk 17 the metronome note
  (parameters 17 to 21) [probe].
- `SeqGetFileError()` gives 7 for a file that is not there, for `.WRK` and MIDI files alike [probe].

### Writing `.WRK` files (1.01)

Every song of the corpus was loaded and saved again without a callback (the `files` suite), and
libseq writes the same bytes (`src/wrk_write.cpp`) [probe].

- The header is `CAKEWALK 1A 00 02`. The chunks follow in a fixed order: TIMEBASE (10), VARS (3),
  NTEMPO (15), METER (5), METERKEY (23), TIMEFMT (11), METRONOME (17), THRU (16), MARKERS (21)
  when there are markers, then for each stream in id order TRACK (1), TRKNAME (24), STREAM (2),
  TRKPATCH (14) when there is a patch, TRKREPS (12) when the loop count is neither 1 nor 9999,
  TRKOFFS (9) when time+ is not 0, TRKVOL (19) when there is a volume or a pan; then one SYSEX
  (6 or 20) per bank that has a number, and END (Which banks a save writes, below).
- VARS (89 bytes): Now at 0; 4 to 11, 14, 40 to 56 and 64 to 72 are the program's, which the
  save callback fills and which are 0 without one (The file callbacks, below); 12 is the tonic
  of the first key signature (7 semitones per sharp); then the transport, metronome and filter
  parameters; 35 and 36 are FF; 37 is 1 when MIDI thru is on (parameter 7 not 0) and 0 when it
  is off, and a load does not read it [code, then suite `varsblock`]; 58 to 61 the selected
  tempo ratio and the three ratios; 73 the end of the song (the longest stream).
- TRACK: the stream's position, its name cut into two Pascal strings of 15 characters, channel,
  key+, vel+, port and the flags (2 muted, 4 looped, 0x10 archived).

The file says which clock source the engine had when it was saved (the byte at 13 of the
VARS chunk), and a load selects that source again [probe, suite `ratiosrc`: a file saved
while time code was selected]. libseq had written 0 there.

**Which banks a save writes** [probe, suite `banksave`]. A save writes a sysex bank only when
its number (bank parameter 2) is from 0 to 255. A bank made with `SeqCreateSysxBank` has -1
until the program sets a number, so a save leaves it out: no chunk, and no progress callback
for it. Numbers -2, 256 and 0xFFFF (which reads back as -1) are left out too. The program
numbers its banks; the engine does not.

There are two bank chunks. The old one (6) holds the number in one byte, the length in two, the
auto-send flag and the name. The engine writes it when the number is below 64 and the port
(parameter 3) is 0. Otherwise it writes chunk 20: the number in two bytes, the length in four,
one byte with the auto-send flag in bit 0 and the port's low four bits in the high half, and
the name. 1.01 reads chunk 20 back: a bank saved with number 5, port 0x1F and auto-send loads
as number 5, port 0x0F, auto-send. (A bank of more than 65535 bytes was not tried. libseq
writes chunk 20 for it, since the old chunk cannot hold the length.)

A stream without events gets no events chunk (2); its other chunks are written as usual.

The percentages of the progress callback are done × 100 / parts. The parts are the streams
and all banks, also the ones a save leaves out, and they are counted before the code 3
callback. So a sequence with one stream and one bank without a number reports 50 once and
never 100; a bank made and numbered inside the code 3 callback is written and reported, and
the last percentage is over 100 (50, 100, 150).

A stream has a name only once it was given one: `SeqCreateStream` gives none, and
`SeqSetStreamName` with an empty name takes the name away and returns 0. A stream without a
name has no name chunk (24) in the file; its track chunk has an empty name [probe, suite
`nameless`: four streams, of which the one named "X" gets the chunk]. libseq had written an
empty name chunk for such streams. `SeqGetStreamName` on a stream without a name writes an
empty string and returns 0; with a name it returns 1 [probe, suite `mergekeep`].

### Writing MIDI files (1.01)

The same songs saved with `SeqSaveMidiFile` (the `files` suite) and the probes of the
`midifiles` suite give these rules; libseq writes the same bytes (`src/smf_write.cpp`) [probe].

- Format 1, one track for the maps and one per stream in id order (muted and archived streams
  too), the ppq as the division.
- Track 0: at each tick the meter (58) and the key signature (59) when they changed, the tempo (51)
  and the markers: unlocked ones as marker (06), locked ones as cue point (07), at their tick. The
  tempo in microseconds per quarter is cut, not rounded: 99.50 beats per minute gives 603015.
- A stream's track: port (21), name (03, left out when empty), then patch, volume and pan
  parameters as messages with a status byte each, on the forced channel or else the channel of
  the stream's first message. The events follow with running status.
- Forced channel, key+ and vel+ are applied, time+ and the loop count are not. The velocity stays
  within 1 to 127. A key above 127 goes to the top octave keeping its pitch class (108 + key mod
  12). A key below 0 becomes the second data byte of the stream's next event modulo 12, whatever
  that event is, and 0 after the last event: a reading of memory past the note, not a rule
  anyone meant. ENG_PARM's 5 - 12 with a next velocity of 31 gives 7.
- A note becomes a note on and a note on with velocity 0 at its end, written before the events at
  or after that time. Of notes that end together, the last one started ends first.
- Only channel messages are written: no sysex, neither the bank references nor the banks.

### Reading MIDI files (1.01)

The reader was first built from the files the engine itself writes (each MIDI file of the
`files` suite read back and saved as a `.WRK` file). Files of other programs showed that this
was far from all, and the reader was then read [code, question C11]. Every statement here was
put to the DLL with hand-made files (`tools/ttsprobe/oracles/mkmidi.py`; suites `midiother`,
`midisizes`, `midikinds`), and libseq's reader follows it step by step (`src/smf_read.cpp`).
libseq 1.1.1 departs from it in two points, the length of a meta event and the number of
tracks that are read (`CHANGELOG.md`); what follows is what the DLL does.

**The file.**

- A sequence is made first, as `SeqCreateSeq` makes it. If anything fails it is destroyed and
  the load returns 0.
- The first chunk must be `MThd` with a length of 6: otherwise file error 5. The format must
  be 0 or 1: otherwise 6. Whatever cannot be read (the file gives out) is error 2. A file
  that is not there is 7.
- The division goes to `SeqSetPPQ`. That takes a multiple of 24 up to 480, as a signed number,
  so also E728 (25 frames, 40 ticks). When it is not taken the ppq stays 120, and every time
  is multiplied by 120 and divided by the division, rounded down (a division of 100: tick 60
  becomes 72; 960: 7). A division of 0 crashes the DLL; libseq answers error 2.
- The reader counts streams, beginning at -1. While the count is below the header's number of
  tracks less one, it reads the next chunk. A chunk that is not `MTrk` is passed over by its
  length and does not count. So a header that says more tracks than there are fails (2), one
  that says fewer leaves the rest unread, and one that says 0 gives an empty sequence. Bytes
  after the last track are not looked at.
- A track is read event by event until its End of Track. Its chunk length is not used, and the
  next chunk is expected right after the End of Track. A track without one runs on into what
  follows; a last track without one fails (2).
- The first track goes into stream 0 (parameter 11 is the stream's number; the stream is made
  when the track begins). The second track goes into stream 0 too. But when the first track
  left events in stream 0, the count goes on by two: the second track is stream 1, and one
  track fewer is read. So in a format 1 file with a note in its first track the last track is
  lost, and a format 0 file gives one stream.

**Meta events.** The length of a meta event is read as one byte, not as a variable-length
number. Some events are read with a fixed size whatever the length byte says:

| Event | What is read after the type | What it does |
|---|---|---|
| 00 sequence number | two bytes, and no length byte | nothing |
| 01 to 07 texts | length, text | first track: a marker at the event's tick (07: a locked one). Later tracks: 03 is the stream's name; 01 at tick 0 is the name while the stream has none; otherwise offered to the event kinds |
| 21 port | length, one byte | the stream's port, at tick 0 only |
| 2F end of track | length, nothing | the track ends; the stream is unmuted; when all the track's channel messages were on one channel, that is the stream's channel |
| 51 tempo | length, three bytes | first track: a tempo of whole beats per minute (60,000,000 divided by the value, rounded down), inserted as `SeqInsTempo` does. Later tracks: passed over by its length |
| 54 SMPTE offset | length, that many bytes | nothing |
| 58 meter | length, four bytes | first track: a meter entry at the measure of its tick, with the key that is there. Later tracks: passed over by its length |
| 59 key | length, two bytes | first track: a meter entry with the meter that is there. Later tracks: offered to the event kinds |
| 7F | length, that many bytes | nothing |
| any other | length, that many bytes | offered to the event kinds |

- So a file that has these events in another size is read out of step from there on, and what
  comes out is whatever the bytes then say. The MIDI file standard writes a sequence number
  as FF 00 02 and two bytes, and lets a text be longer than 127 bytes (a two-byte length):
  1.01 reads both out of step. Suite `midisizes` has such files, and libseq gives what the DLL
  gives for each.
- The markers' times are the file's ticks as they are, also when the division is not the ppq;
  tempo, meter, key and the events are rescaled.
- A name or text ends at its first zero byte. An empty name takes the stream's name away. A
  second name replaces the first.

**Event kinds.** A meta event the reader does not know, and every sysex message (F0 or F7), is
offered to the procedures of the registered event kinds, lowest kind first: message 6 with
length 0, and the event is the reader's own with the type (or F0, F7) as its status and
whatever the last message left in the other bytes. The first procedure that answers non-zero
is called again with length 7, the event now with its time, its kind as the status and four
zero bytes, and reads the event's bytes from the file itself (`SeqIORead`), beginning with the
length. A meta event taken this way stays in the stream as a string event of that kind; a
sysex message does not. If the second call answers 0 the load fails. With no answer the event
is passed over by its length (one byte for a meta event, a variable-length number for sysex)
[suite `midikinds`].

**Channel messages.**

- The stream's patch, volume and pan: a program change, a volume (controller 7) or a pan (10)
  becomes the stream's, with `SeqSetStreamParam`, while the stream has none, and leaves the
  stream. Since the first two tracks share stream 0, one in the first track counts for the
  second, and the second track's own then stays an event.
- A note on gets the duration 65535. A note off (or note on with velocity 0) looks back
  through the stream for notes of its key and channel that still have 65535: the last one that
  began before this tick gets its duration; if there is none, one that began at this tick gets
  the duration 0. A note that is never ended keeps 65535. The note off itself is not kept.
- The writer and the reader work in one event that nothing clears. A message with two data
  bytes sets the second one, and a duration of 1 for notes, 0 for the others. A program change
  or channel pressure sets neither, so it keeps what the message before it left, from an
  earlier file too: E2_CHAS's program change after a note off gets 0 and a duration of 1;
  SYN_KIND's first program change gets 5A, the second data byte of the last event the writer
  took when it saved the file just before.
- Running status goes on over meta events and sysex messages. A byte that is no status and no
  FF, F0 or F7 is taken as the first data byte of a message with the running status; with no
  status yet it becomes an event with status 0. A real-time byte in a track is taken the same
  way.
- Events are appended in the order they are read.

**What a load leaves alone.** A MIDI file load changes neither the engine's own frame rate and
SMPTE offset nor the clock source (a Cakewalk load sets all three). The new sequence has 30
fps and no offset, whatever the file says [probe, watch; suite `midireg`].

### The metronome's note

Parameters 17 to 21 (metronome port, channel, key, velocity and duration) are kept by every
sequence, and the engine has a copy of them: the playing sequence's [probe, suites `metronote`,
`midifiles`]. It works like the thru settings (MIDI thru).

- `SeqGetSeqParam` reads the engine's copy, whatever sequence it is asked for. So all sequences
  seem to share one note, and a new sequence seems to find it as it was.
- `SeqSetSeqParam` stores the value in the sequence. When that is the playing sequence, the
  engine then takes the sequence's whole note. Set on another sequence, nothing shows.
- `SeqSetPlayingSeq` takes the note of the sequence it chooses. A new sequence has port 0,
  channel 9, key 42, velocity 110, duration 1.
- A sequence made at the playing sequence's handle does not change the copy until one of the
  five is set on it; the engine then has a new sequence's note but for that one.
- A `.WRK` file's chunk 17 goes into its sequence, and into the copy when the file loads into
  the playing sequence's handle. With a sequence open, loading SYN_MAPS leaves the metronome as
  it was; after that sequence is destroyed, it takes SYN_MAPS's. The `*_M.WRK` files show the
  same: a save writes the copy, so each holds the metronome of the song loaded before it.
- The metronome clicks with the copy.

### The file callbacks and `SeqIO` (1.01, 2.10)

The program's `LoadProc` and `SaveProc` are called as `callback(code, word, value32)`, the value
being the one passed to the load or save call [trace of Cakewalk Apprentice 1.04, probe; the
`fileio` suite]:

- Load: `0xFE` with the open file first (Apprentice seeks to the end and back to size its
  progress bar), then once for every chunk, with the chunk's type and the file standing at the
  chunk's 32-bit length. The callback returns 1 when it has read the chunk itself and 0 to leave
  it to the engine; returning 1 without reading leaves the engine out of step with the file.
  Apprentice takes only the comments (8): it reads the length (4 bytes), the text length (2)
  and the text. `0xFF` with the file comes at the end.
- Save: `0xFE` with a percentage (0, 14, 28, ... 100) for the progress bar, and `0xFF` with the
  open file at the end, before the engine's end marker: the program appends its own chunks there
  (Apprentice: the comments, as type byte, length, text length, text).
- A callback may call the engine, with three limits [probe: state matrix, states `loadcb` and
  `savecb`, every function called from the callback at code 3]. The engine has one open file:
  a load or a save called from inside a callback, of a Cakewalk file, a MIDI file or a sysex
  bank, takes it over, and the DLL crashes when the outer call goes on. `SeqClose` and the
  `SeqDestroySeq` of the sequence that is being saved crash it too. Everything else answers as
  it does outside a callback. In libseq the outer call ends early after a file function, and
  gives up (0) when its sequence is gone.
- Code 3 comes once in both, for the VARS chunk. Its word is a global memory handle to a block
  of 38 bytes: the program's part of VARS, which the engine carries between the file and the
  program and does not use [code, question C7; suite `varsblock`]. The program locks the handle
  (`GlobalLock`) while the callback runs; the engine frees the block when it is done with VARS.
  - Load: the engine does not report VARS as a chunk. It reads it, puts the program's bytes
    into the block and calls with code 3 (the file stands at the end of VARS).
  - Save: the block is all 0 when the callback gets it. The program fills it, and the engine
    then builds VARS with it and writes the chunk: code 3 comes before VARS is in the file,
    after the header and the timebase chunk. Without a callback the program's bytes are 0 in
    the file. 0 from code 3 cancels the save, and so does 0 from the first 0xFE.
  - The block, by offset, and the VARS byte it comes from and goes to: 0 to 3 are 4 to 7
    (Cakewalk's From), 4 to 7 are 8 to 11 (Thru), 9 is 14 (auto-save minutes), 10 is 40, 12
    to 27 are 41 to 56, 28 is 64 (punch), 30 to 33 are 65 to 68 (punch in), 34 to 37 are 69 to
    72 (punch out). Offsets 8, 11 and 29 are not stored; a load leaves them 0. The meanings are
    Cakewalk's (`installation-media.md`); the engine only moves the bytes.
- Save in full: 0xFE with 0 (0 cancels before anything is written), code 3 before VARS, then 0xFE
  with the percentage done after each stream and each sysex bank (done × 100 / count: 16, 33, 50,
  66, 83, 100 for six streams), and 0xFF with the file before the end marker. A cancelled or
  failed save leaves no file. (The count is taken before code 3 and includes banks that are not
  written: Writing `.WRK` files, above.)
- `SeqIOWrite` writes to the engine's open file whatever handle it gets; `SeqIOSeek` does use the
  handle (with 0 it reports another file's position).
- `SeqIOSeek(file, offset32, origin)` (origin 0 start, 1 current, 2 end) returns the new position;
  `SeqIORead(file, buffer, count)` and `SeqIOWrite(file, buffer, count)` return the bytes moved
  (the count is 16 bits in 1.01 and 2.10, 32 bits in 3.00).
- String events: during a load the event procedure of the kind is called with message 4 and the
  event; it reads the event's text from the file with `SeqIORead`, the 32-bit length first, using
  the file from the load callback. If it does not, the engine reads on from inside the text and
  the load fails. This is why a file with string events of a registered kind loaded only with the
  program's load callback.
- 3.00's file functions have no callback, and no program was seen calling `SeqIOSeek/Read/Write`
  in 3.00; how 3.00 reads string events is open.

### String events and their kinds

The `eventkinds` suite (1.01, 2.10, 3.00) and the probes behind it [probe]:

- `SeqRegisterEventKind(name, proc, value)` gives the lowest free number from 1; the same name may
  be registered again under a new number. `SeqUnregisterEventKind(name)` removes the first kind of
  that name.
- A string event is an ordinary 8-byte event whose status is its kind (1 to 127): the time in
  bytes 0 to 2, the kind in byte 3. The procedure gets (message, far pointer to the event in the
  stream, length) and may keep its own data in bytes 4 to 7, which stay with the event. The
  registration value is not passed.
- Messages: 4 load (length 7), 5 save to a `.WRK` file (7), 7 save to a MIDI file, 3 free (0), 2
  copied (0, and the pointer is to the copy), 1 play (0, and the pointer is to a copy of the
  event). `SeqCallEventProc(message, event, length)`
  calls the procedure of the event's kind with exactly these words and returns its result, 0 for
  a kind that is not registered.
- The registration value holds flags: with bit 0 (1) the procedure gets no message when the
  kind's events play, with bit 1 (2) none when they are freed or copied. No other bit changed anything
  tried (4 to 0x80, 0x100, 0x8000, 0x10000), nor did any bit change the load and save messages.
- A file names its kinds in chunk 22 (count, then a Pascal string and an id each). Each entry goes
  to the first registered kind of that name that has none yet; an event takes the first kind with
  its id. So id 0, which no entry has, goes to the first kind the table does not name: that is
  what happens when a procedure leaves its text unread and the engine reads an "event" from the
  text. Events of a kind that is not registered are left out, with their text.
- Saving a `.WRK` file: with any kind registered, chunk 22 follows VARS and lists all kinds. A
  stream with string events is written as chunk 18 (each event with only the bytes it needs, a
  string event as its time and kind followed by what its procedure writes with `SeqIOWrite`);
  other streams stay chunk 2. A procedure returning 0 fails the save. For a string event whose
  kind is not registered (an event with status 0 too) nothing is written, though the chunk's
  count has it; a MIDI file leaves it out as well (suite `nokind`).
- Saving a MIDI file: the procedure is called with length 0 (2.10: 0xFFFF) to ask whether it
  writes an event. If it returns non-zero, the engine writes the delta time and calls it again
  with length 7 to write the event's bytes. The running status goes on across it.
- Freeing: when a stream or a sequence is destroyed (also by `SeqClose`, and when a load fails),
  message 3 goes to every string event whose kind was registered without bit 1. The first values
  probed (0x11, 0x22, 0x33, 0x44) made this look like a rule about kind 1; values 0 to 4 showed
  the bits. `SeqDelEvt` and `SeqDeleteRange` free the string events they delete in the same way
  (1.01, suite `deferred`; the `eventkinds` suite deletes only events of kinds with bit 1 and so
  did not show it). `SeqPutEvt` over a string event frees nothing.
- Copying: a program keeps its own data behind a string event (Cakewalk a text), and a copy of
  the event needs a copy of that. So the engine tells the procedure of every string event it
  copies: message 2, with a pointer to the copy, which the procedure may change, for kinds
  registered without bit 1 [probe, suite `eventcopy`; found by the state matrix, state
  `rings`, on 2026-11-29].
  - `SeqGetEvtCopy` is `SeqGetEvt` plus this message: the copy is the caller's buffer.
    `SeqGetEvt` tells nobody.
  - `SeqCloneStream` (with either flag), `SeqInsertRange` and `SeqMergeStreams` copy events and
    tell of each string event, in the order of the new stream. A stream that a merge moves
    over itself (one stream empty, the other to be destroyed) is not copied. A merge that
    destroys its streams copies first and frees the originals after.
  - `SeqInsEvt`, `SeqPutEvt` and `SeqAdoptStream` tell nobody.
  - A procedure that answers 0 refuses the copy, and what follows differs by function.
    `SeqGetEvtCopy` returns 0; the buffer has the copy. `SeqCloneStream` frees the copies made
    before (message 3), makes no stream and returns 0. `SeqMergeStreams` frees every copy made,
    the refused one too, then destroys the streams it was to destroy, and returns 0.
    `SeqInsertRange` frees the copies made before, and frees them a second time when the
    destination had events; then the destination is gone, and its own string events are not
    freed; it returns 0. A program that frees its data at message 3 frees it twice there.
    libseq does the same in all four.
- Playing sends message 1 for every string event whose kind was registered without bit 0. In
  1.01 the message does not come when the event's time comes: it waits for `SeqIdle` (What waits
  for SeqIdle, below). The suites of 2.10 and 3.00 call `SeqIdle` every millisecond and do not
  show which way those versions go.
- `SeqClose` unregisters every kind, after the events of the sequences it destroys were freed:
  the next `SeqRegisterEventKind` returns 1 (1.01, suite `deferred`).

### Baggage (3.00)

Named blocks of program data kept with the sequence and saved as chunk 26 (one per block: the
name, zero-padded to 32 bytes, then the data) [probe]:

| Call | Words | Observed |
|---|---|---|
| `SeqSetBaggage(seq, name, data, size32)` | 7 | stores a copy [probe, trace] |
| `SeqSetBaggageString(seq, name, string)` | 5 | the same with a zero-terminated string [probe] |
| `SeqGetBaggageSize(seq, name)` | 3 | the size, or -1 when there is no such block [probe] |
| `SeqGetBaggage(seq, name, buffer, size32)` | 7 | returns the size [trace] |
| `SeqGetBaggageDataPtr(seq, name)` | 3 | a far pointer to the data [trace] |

Cakewalk Professional 2.00 keeps "FILESTATS", "Copyright" and "Author" there (File > Info) [trace]. This is
how 3.00 replaces the program callbacks of the file functions.

### TTSSEQ.INI

All three versions read `TTSSEQ.INI` (3.00 too; its file has no other INI name) [exp strings].
Sections `[MIDI Output Devices]` and `[MIDI Input Devices]` (`0=<device name>`, ...; below) and
`[Options]`. Wine's relay trace of `GetPrivateProfileInt` shows which keys each version reads,
with which default, and when; changing one key at a time showed what each does [relay, probe;
`tools/ttsprobe/sweep/options.py`, suites `options1`, `options2`, `ports`]:

| Key | Default | Read | Effect |
|---|---|---|---|
| `SyncOutputPort` | 1 | `SeqOpen` | the port for MIDI sync output; with parameter 6 off, as in every file of 1.01, only the Song Position Pointer of a start goes there (suites `ports`, `ports2`, `syncout`). A value outside the output ports (0, or more than there are) shows "An invalid Sync Output Port 'n' was specified. Please re-check the following list of devices to use..." and then the device dialog, in all three versions; Cancel there makes `SeqOpen` return 3 with no port open |
| `SendLocalOff` | 1 | `SeqOpen` | Local Control Off (CC 122 = 0) on all 16 channels when the port opens, channel by channel on every port in turn; 0 sends none, any other value counts as 1 |
| `SendLocalOn` | 0 | `SeqClose` (2.10, 3.00) | not 0: Local Control On (CC 122 = 127) on all 16 channels when the port closes, before All Sound Off. 1.01 does not read it |
| `ForceNoteOff` | 0 | `SeqOpen` (3.00) | not 0: the end of a note goes out as 8n kk 40 instead of 9n kk 00. The note-off the engine sends when a key that is sounding starts again stays 9n kk 00; `SeqTxMidiMsg` sends what it is given |
| `Timebase` | 120 | `SeqOpen` | the PPQ of new sequences (`SeqCreateSeq`) in 2.10 and 3.00. Below 24 counts as 24, above 480 as 480 (in 3.00 also -5, read unsigned); of the values in between, 24, 48, 72, 96, 168, 192, 360, 384 and 480 were kept, and 25, 47, 60, 100, 200 and 400 gave 120. 1.01 reads it, but its new sequences stay at 120 |
| `TimerPeriod`, `TimerResolution` | 10 and 5; 3.00: 2 and 1 | 1.01: `SeqOpen`, every file load and `SeqSetPlayingSeq`; 2.10: `SeqOpen` and `SeqSetPlayingSeq`; 3.00: `SeqOpen` | the engine's multimedia timer: `timeSetEvent(period, resolution, ..., periodic)` and `timeBeginPeriod(resolution)`; 0 counts as 1. They change only the timing. `SeqConfigMidi` (3.00) writes High 2 and 1, Medium 5 and 2, Low 10 and 5 |
| `SysxSendPacketSize` | 1024 | `SeqOpen` | the packet size for sending sysex (above), 60 ms apart; 0 sends one byte at a time |
| `SysxReceiveBuffers`, `SysxReceiveBuffersSize` | 128 and 512 | `SeqOpen` | the input buffers for receiving sysex (above). With fewer than 2 buffers a message that comes in stays out of the bank and the receive returns -4 when its callback ends it; a size of 0 crashed the probe |
| `RecordLengthDesired` | 16 | `SeqOpen` (2.10, 3.00) | the record buffer: n × 8 KB + 256 bytes (`GlobalReAlloc`), 1024 events per 8 KB. Events beyond it are lost: with 1, a take of 1100 notes keeps 1024 (2.10's `SeqRecCount`, 3.00's record buffer). 0 counts as 16. 1.01 does not read it and kept all 1100 |
| `ChaseDelay` | 20 | `SeqOpen` | MIDI Time Code: how long the engine locks to the code before the start call returns, in tenths of a second (5: 0.5 s, 40: 4 s). No effect on MIDI clock |
| `FlywheelAmount` | 5 | `SeqOpen` | MIDI Time Code: how long the engine runs on when the code stops, in tenths of a second (1: 0.1 s, 20: 2 s). No effect on MIDI clock |
| `SyncAllowRateTweak` | 1 | with the timer keys | on time code: the engine measures the code's speed and lets its timer move the clock by that between quarter frames; with 0 the timer moves it by its period (Timing, How the engine follows time code; suites `codespeed`, `codespeed0`). It shows only with code that runs slow or fast, and then in single timer runs, which is why the first tries found nothing |

Other names in the files: `ConfigMIDI` (the dialog). Defaults and times are the same in all three
versions except where noted. `SyncOutputPort`, `TimerPeriod` and `TimerResolution` are written by
`SeqConfigMidi` (below); the others are only read.

### Devices: `SeqConfigMidi` and the port assignment

`SeqConfigMidi(hwnd)` shows the "Select MIDI Devices" dialog (`devices/dialog-*.png`): the input
and output devices Windows offers, a button that moves the selected devices to the top of the
list, and the port for sync output; 3.00 adds the timer precision. It returns 3 for OK and 2 for
Cancel. Observed with two fake output ports and `tools/ttsprobe/sweep/configmidi.sh`, the same in
all three versions except the timer (`devices/configmidi-*.txt`) [probe]:

- OK writes `TTSSEQ.INI`: the selected output devices in list order as `[MIDI Output Devices]`
  0, 1, ..., likewise the inputs, and `SyncOutputPort`. The order is that of the list, not of
  selection; "Move selected devices to top" is how to change it. Cancel writes nothing and
  changes nothing.
- The new assignment takes effect at once, without a new `SeqOpen`: Cakewalk port n is device
  n - 1 of the list, as `SeqGetPortName` and the MIDI from `SeqTxMidiMsg` show.
- `SeqGetPortName(port, buffer)` writes "n: device"; past the assigned ports the devices come
  round again (two devices: port 3 names the first, port 4 the second; suite `ports`).
- `SyncOutputPort` decides where MIDI sync goes: with 2, Start, Clock, Stop and the Song Position
  Pointer go to port 2 (2.10, 3.00; the `ports` suite, which gives the engine such an INI file).
- 3.00's timer precision: High writes `TimerPeriod=2`, `TimerResolution=1`; Medium 5 and 2; Low
  10 and 5 (milliseconds); Custom takes both values from the dialog.

libseq does not port the dialog. The state behind it (which devices are which ports, which port
sends sync) belongs to libseq's platform interface; the application draws its own dialog and
keeps the settings.

### Devices and options in libseq (1.01)

The platform interface (`include/libseq/platform.hpp`) has what 1.01 gets from `TTSSEQ.INI` and
Windows: `outputPorts()` and `outputName(port)`, the devices in port order, and `options()`, the
`[Options]` 1.01 reads (`libseq::Options`, with 1.01's defaults). The engine reads them at
`SeqOpen` (the timer period also at `SeqSetPlayingSeq` and every load, as 1.01 reads its INI
file). `SendLocalOn`, `ForceNoteOff` and `RecordLengthDesired` are not there, because 1.01 does
not read them; `Timebase` is, because it does, though its new sequences stay at 120 ppq. A
`SyncOutputPort` that names no port makes the DLL show its dialog; libseq then uses port 1, and
it is up to the application to keep the setting valid. The runner reads the suite's INI file
(`#! ini FILE`) and names each message's port after the fake device, as the capture does. The
suites `ports`, `ports2`, `options1`, `options2` and `misc` pass with their MIDI.

## Recording

The fake sequencer now has an input port too ("Fake - MIDI In", fed from a script of timed
messages), so the probe can record without a program [probe]. Wine's input port reports
manufacturer 255 as well and needed the same patch as the output (`patch-winealsa.py`).

The calls, as the programs make them [trace] and the probe repeats them:

- 1.01 and 2.10: `SeqSetPlayingSeq(seq)`, `SeqSetStandbySeq(0)`, `SeqRecordStart(stream,
  in32, out32, callback)` (7 words; the first three are the punch, below; Cakewalk Apprentice
  1.04 passes 0, 0, 0 and its `StartProc`); recording runs; `SeqRecordStop()`; `SeqRecCount()` =
  events taken; `SeqRecordCleanup(seq, keep, 0, &stream)` (5 words). The word at the pointer is
  read as well as written (below): the demo keeps the current track's stream there, 0 for an
  empty track. Both programs ask "Keep take?" between the last two and pass the answer as `keep`.
  Cakewalk Professional for Windows (the demo, 1.01) makes the same calls, with the current
  track's stream and its Punch-in values in `SeqRecordStart` when punch-in is enabled
  (`trace-101-demo-record.txt`).
- 3.00: `SeqRecord(1)`, `SeqSetPlayingSeq(seq)`, `SeqSetStandbySeq(0)`, `SeqStart(callback,
  value32)`; `SeqGetRecordBuffer()` returns the stream that collects the take (0x0100);
  `SeqSetRecordBufferParams(0, 0, 0)`. To stop: `SeqGetRecordBuffer()`, `SeqRecord(0)`,
  `SeqStop()`. Professional then merges the buffer into a track (`SeqMergeStreams`, 9 words) and
  sets stream parameters 12 to 15 of the buffer around the take.
- Both programs set sequence parameter 3 to 1 after a take, so the next start sends the
  search-back (Sequences and parameters).

The count-in: the start call (`SeqRecordStart`, or `SeqStart` in 3.00) does not return until the
count-in is over (2.4 s for one 4/4 measure at 100 bpm). Meanwhile it calls the callback in a
tight loop with (1, beats left, 0): 4 once, then 3, 2, 1 and 0, the value changing on each beat.
This is `StartProc`; the programs show and update a count-in window from it. The callback must
return 0, or the start call gives up at once and returns 0 (2.10, with the callback returning 1).
Under Wine it must also yield (`PeekMessage`), or the timer that ends the count-in never runs
(the probe's `cbyield 1`). With no count-in the callback is not called; that is why playback never
called it [probe].

The count-in is the measures before the start position, at the tempo there, and it clicks on
the beats of the start's meter counted back from the measure the start is in, not from the
start. From Now 100 at 120 ppq the count-in runs from tick -380 and clicks at -360, -240, -120
and 0: the first click comes 100 ms after the call, the last one 500 ms before the take begins;
from Now 30 (Song Position on, Now 45 rounded down) the first click comes 450 ms after the call
[probe, suite `punch`]. A count-in click ends as a playback click does.

The take, the same in all three versions for the same input (one count-in measure, 100 bpm,
120 ppq, so 5 ms per tick) [probe]:

- Messages received during the count-in are recorded at the start tick (tick 0 from the
  beginning); a note whose note-off also came during the count-in gets duration 0.
- After the count-in, times are the arrival time in ticks; a note's duration is note-off minus
  note-on; Note On with velocity 0 ends a note like Note Off. A drum note held 10 ms got duration 2.
- A key is never held twice in a take. A note-on for a key that is held on that channel ends the
  held note there, and the next note-off ends the new one; a second note-off ends nothing. The
  same key on another channel is another note. MIDI thru need not be on for this (1.01, suite
  `repkey`).
- A note still held when recording stops ends at the take's last event: it keeps duration 0 when
  it is the last event, and ten notes played without note-offs all end where the last one starts.
  The engine sends their note-offs then, with the stop output (they are in the table of notes
  on).
- `SeqRecordStop` answers 1 when the take has events and 0 when it is empty [probe, suite
  `param3`].
- The filter (parameter 28) applies: with the new sequence's 0xDB, Key and Channel Aftertouch are
  not recorded. Controllers, wheel and patch changes are recorded with duration 0.
- Every message is echoed to the output within about 5 ms (MIDI thru), the filtered ones too.
- A sysex message from the input is neither recorded nor echoed. While recording, the engine
  gives the MIDI input driver no buffers for system exclusive data (`midiInAddBuffer`), so the
  driver has nowhere to put them; only `SeqReceiveSysxBank` does [probe, relay].

The take's clock (1.01) [probe, watch; suite `takeclock`]. The take does not read Now. It keeps
the time of the last message it recorded and a counter of the ticks since, which every tick of
the engine's clock counts down from 240. A message is recorded at that time plus the ticks
counted, and the counter starts again. When the counter runs out it starts again by itself and
the time moves on by 240 [watch: the words at 4332 and 6568; `state/clock-101.md`].

- A start sets the counter to 241, one tick before, as it does the clock's other counters. So
  does the end of a count-in. Until a tick has come, a message is recorded at the start.
- `SeqSetNow` and the auto-shuttle's wrap during a take move Now and what plays. The take's
  times go on as before: a take over a loop of 120 ticks has times past 120 (as the loop
  recording below showed from outside).
- A note-off counts as a message here: the take's time moves to it.
- `SeqRecordEvent` records its event at Now, not at the take's clock, and leaves the clock
  alone. `SeqSetRecCount` cuts the take and leaves the clock alone too.
- The take is in a buffer of the engine while it runs. Its stream exists from the start, but
  `SeqStreamLen` of it is 0 until `SeqRecordStop` puts the take there.

Stopping a take with `SeqPlayStop` (1.01) [probe, watch; suite `takestop`]. `SeqPlayStop` during
a take returns 1 and stops the playback as it stops any: the stop output goes out, Now stays.
The take is not over:

- `SeqExpired` stays 0. Input is echoed but not recorded, and the count stands.
- A second `SeqPlayStop`, `SeqRecordStop` and `SeqRecordStart` return 0 and change nothing.
  `SeqIdle` changes nothing. `SeqRecordCleanup` returns 1 and gives the take's stream, which is
  still empty.
- `SeqSetPlayingSeq` and `SeqSetStreamParam` for parameters 8, 9 and 11 are refused as while
  the transport runs. `SeqSetSrcClock` is not [state matrix, state "recpause"].
- `SeqPlayStart` returns 1 and the take goes on. The playback starts from Now as a playback
  does: no count-in, and the callback is not called. Input is recorded again. `SeqRecordStop`
  then ends the take as usual.
- The take's clock: the start sets the counter to 241 as always, so the take goes on 2 ticks
  after its last message at the first run, wherever Now is. The ticks between the last message
  and the stop are lost. The counter counts on while the take is stopped: every time it runs
  out, the take's time moves on by 240 (stopped for 3 s at 100 bpm: 480 ticks).
- The metronome follows the playback's parameter in both calls (The metronome): with 14 set
  and 13 not, the stop leaves it clicking and the start leaves it as it is; with 13 set, the
  stop turns it off and the start sets it to Now.

A take that ends by itself (1.01) [probe; suite `takeidle`]. A take plays on past the end of the
sequence, but its playback can still end by itself: at the auto-stop time, at a MIDI Stop from
outside, or when the time code ends. Until `SeqIdle` takes note, the take is not expired. After
the auto-stop time it goes on recording until then; after a Stop from outside it records
nothing more. The `SeqIdle` that ends the playback ends the take as `SeqRecordStop` does: the
take goes into its stream, and the metronome follows parameter 14. `SeqRecordStop` after that
returns 0.

A take with MIDI sync as the clock source (1.01) [probe, watch; suite `takeclk`].
`SeqRecordStart` looks at the clock source as `SeqPlayStart` does:

- It waits for Start (or Continue), and the callback gets the codes of that wait. There is no
  count-in, whatever parameter 16 says.
- Nothing is recorded during the wait, and nothing between the Start and the first clock. The
  first clock is the start for the take: its counter is 240 after it [watch]. Every clock
  after it brings the ticks of its span (5 at 120 ppq), so the take's times follow the clocks
  that came in, not the time that passed.
- With MIDI sync as the source a timer run takes its input in the order it came. A note that
  came before a clock, also in the same millisecond, is recorded before that clock moves the
  take on; one that came after it, after. (On the internal timer the order cannot show: the
  run's ticks come first.)
- A MIDI Stop from outside ends the playback at that run; the take records nothing more, and
  `SeqIdle` ends it (above). Clocks that go on after the Stop move nothing.
- `SeqPlayStop` during the take stops the playback and not the take, as on the internal timer.
  `SeqPlayStart` then waits for Start or Continue again, and the take goes on from its last
  message with the first clock after that.

A take with time code as the clock source (1.01) [probe; suite `takecode`]. `SeqRecordStart`
chases the code as `SeqPlayStart` does (the same callback codes) and returns when it has
locked. No count-in. The take begins at the position the playback starts at, and its counter
follows the ticks the code brings, from 240: the first tick counts (on the internal timer the
counter starts at 241, one tick before). When the code ends, `SeqIdle` ends the playback and
the take.

Ending a take (1.01 and 2.10; suite `punch`) [probe, trace]. `SeqRecordCleanup(seq, keep, 0,
&stream)` reads the word at the pointer before it writes it. Its third word, 0 in the
programs' calls, splits a kept take by channel [code, question C3; suite `takesplit`]. When it
is not 0 the pointer leads to 16 handles, one for each channel. Each event of the take goes
into the stream of its channel, in time order and after the events that are at its time
already. Where the handle is 0 the engine makes a new stream in `seq` and writes its handle.
The take's own stream is destroyed. Whichever way a take is kept, the streams that hold it are
not muted afterwards (stream parameter 7 is set to 0). With the third word 0:

- Keep, with 0 there: the take goes into a new stream, whose handle is written (0x0100 for the
  first). It gets the default stream parameters; the programs then set its track position, port,
  channel, Key+ and Vel+.
- Keep, with a stream there: the take and that stream are merged into a new stream, in time
  order, the stream's events first among events at the same tick; the old stream is gone, and the
  new one's handle is written. This is sound on sound: recording into a track that has events.
- Discard (keep 0), with 0 there: the take is gone, and 0 is written.
- Discard, with a stream there: the take is gone, and the word stays. After a punch, the events
  the punch cut out go back into that stream. After a punch with 0 there, the engine crashes
  (both versions): it has nowhere to put them back.

Punch-in (1.01 and 2.10; suite `punch`) [probe, trace]. The first three arguments of
`SeqRecordStart` are a target stream and a punch range, two 32-bit ticks `in` and `out`:

- Stream 0 means no punch; the range is then ignored. Any other value must be a stream: 1, or a
  pointer in those words, crashes the engine, as an invalid handle does elsewhere.
- The start call moves the target stream's events with `in` <= time < `out` out of the stream.
  They are gone at once (`SeqStreamLen` right after the start call shows it), so they do not
  play during the take. Events before the start position are cut too. The range `0` to
  `ffffffff` empties the stream. Discarding the take puts them back (above); keeping it does not.
- `SeqRecordCleanup` keeps only the take's events with `in` <= time and time + 1 < `out`. With
  the target at the pointer, as the demo passes it, the result is the target with the range
  replaced by the take's part of it.
- When the stream has no event in the range, nothing is cut and the take is kept whole, outside
  the range too. An empty range (`in` = `out`, or `out` < `in`) therefore does nothing, with one
  exception: a punch-out of 0 counts as 1, so 0 to 0 cuts the events at tick 0, and the take
  comes out empty.
- The engine keeps the cut events in a stream of its own until the take ends, so a take kept
  without merging gets the handle after the next one (0x0102 instead of 0x0101).
- The take itself is a stream of the sequence from the start on: kept with 0 at the pointer it
  keeps that handle, and sound on sound into the stream 0x0100 makes 0x0102 (the take is 0x0101
  while they merge). After a punch the stream of cut events goes first, so merging into the
  target then makes 0x0101 [probe, suite `punch`].
- Thru is not affected: input is echoed during the punch range as before.
- The engine has one place for the handle of a take's stream and never clears it [probe, suite
  `takeend`]. `SeqRecordCleanup` works on that stream whatever the take is doing. With no take
  since the engine was loaded it returns 0. During a take it returns 1 and does what it does,
  and the take goes on: kept with 0 at the pointer, the handle is written and `SeqRecordStop`
  later fills that stream. Called again after a take was kept, it gives the same handle again;
  with discard it destroys the stream that was kept, and the next stream created gets its
  handle. A step recording puts its stream in the same place, so the call gives that one.
- When the stream in that place is gone (after a discard, or after it was merged into another
  stream) the next `SeqRecordCleanup` crashes the DLL. So does a discard during a take, a
  little later. libseq returns 0 for the first and goes on without a take for the second.

Cakewalk Apprentice 1.04 has no punch-in (its help lists it among the Professional features).
The Professional demo (1.01) has, under Realtime > Punch-in values, and the trace above shows it.
3.00 has no `SeqRecordStart`; its punch is still open (`SeqSetRecordBufferParams`).

Loop recording (1.01 and 2.10) [trace, probe]. The demo records a loop with its Auto-shuttle
settings, which it sets as sequence parameters 23 to 27 before an ordinary `SeqRecordStart`.
During the take Now wraps from the stop time to the rewind time, but the take's times do not:
each pass is recorded after the previous one, past the loop's end (a loop of 0 to 240 ticks
recorded events at 320). Multi-take mode is the program's own: after a kept take it names the
take's stream ("take 1"), mutes it, makes a new stream with the same parameters, rewinds and
starts the next take at once; "Try another take?" No discards that one and destroys the stream.

Cakewalk Professional 2.00 under Wine stalls for 2 s after the count-in: it hides its count-in window
and Wine waits for a window manager that the virtual display does not run
(`wait_for_withdrawn_state`). The probe has no windows and no stall.

- `SeqRecordEvent(event)` (2 words) adds an event to the take while recording runs, at the
  current position: the time in the 8-byte event is ignored, status, data and duration are kept.
  It returns 1, and `SeqRecCount()` counts it [probe]. Cakewalk Professional 2.00 and the demo
  import it; no call was seen.

### Step recording

From Cakewalk Apprentice 1.04's Step Record dialog (Professional 2.00's makes the same calls)
[trace], repeated by the probe with a window of its own and scripted input (suite `steprec`)
[probe]:

- `SeqStepRecSetup(seq, hwnd)` starts it and returns a new, empty stream of the sequence, which
  collects the take. `hwnd` is the window the engine reports to.
- `SeqStepRecParams(position32, duration, velocity)` sets where the next step goes, the duration
  of its notes, and a velocity for them (0 keeps the played one). The dialog calls it after every
  step with the next position (and `SeqSetNow` to the same tick, which the engine does not need).
- A step is complete when the last key of it is up: a chord is one step. Its notes go in at the
  position, with the given duration (0 gives notes of length 0). Controllers, wheel and patch
  changes go in at the current position with duration 0 and make no step. The record filter
  (parameter 28) applies as in real-time recording; sysex is not taken.
- After each step the engine posts message 0x464 (WM_USER + 0x64) to the window, wParam the
  handle of the stream that collects the take (0x100 in the dialog's trace, 0x101 for a
  sequence that has a stream already), lParam the number of events so far. The dialog then moves its position on by the step size.
- `SeqSetRecCount(n32)` keeps the first n events of the take: the dialog's Delete removes the
  last step that way and moves the position back. Advance only moves the position (a rest).
- `SeqStepRecTerm()` ends it and returns the number of events. On Keep, the dialog makes the
  track with `SeqMergeStreams(seq, 0, seq, take, 1, 0)`: stream 0 as the first stream means none,
  so the new stream holds the take, which is destroyed. Then it sets sequence parameter 3 to 1,
  as after a real-time take.
- In 1.01 `SeqRecordEvent` adds nothing during step recording: it answers 0 [probe, suite
  `steprec`]. `SeqSetRecCount` answers the new count.
- 3.00 differs [probe]: `SeqRecordEvent` also adds an event during step recording (at the step
  position); `SeqStepRecTerm` sets the count back to 0; `SeqGetRecordBuffer()` returns the take's
  stream.

## Program callbacks

Cakewalk Apprentice 1.04 exports them by name, so the tracer shows the engine calling them: `LoadProc` and
`SaveProc` (4 words: a code, the file handle, a 32-bit value), `StreamsProc`, `MetersProc`,
`MarkerListProc`, `SysxBanksProc`, `StartProc` [exp of WCWLITE.EXE, trace]. Through the probe's
callback thunks [probe]:

- `SeqEnumStreams(seq, callback, value32)` and `SeqEnumSysxBanks(seq, callback, value32)` (5
  words, also in 2.10) call back with (seq, stream or bank, value32) per item, then once with
  (0, 0, value32). The callback's result is ignored.
- `SeqRegisterEventKind(name, proc, value32)` (6 words) returns the new kind (1, 2, 3, ...). The
  engine keeps the name pointer, not a copy. An event procedure takes 4 words (a message, a far
  pointer, a length): message 4 while loading (it must return 1), 1 while playing, 3 when the
  event is freed, 5 and 7 when it is saved. Loading a file with string events of a registered kind
  fails unless the program's `LoadProc` is there. `SeqCallEventProc` takes 4 words. Files, String
  events and their kinds has the details.
- `StartProc`: the count-in callback (Recording, above), and the callback of a start that waits
  for MIDI sync or time code (External sync, above): (1, beats left, 0) counting in, (2, 0, 0)
  waiting for MIDI sync, (3, 0, 0) waiting for time code, (4, seconds × 256 + frame, 0) locking
  to it, (5, 0, 0) still waiting.

## Copy and paste

From Cakewalk Apprentice 1.04 (2.10) and Cakewalk Professional 2.00 (3.00) doing Edit > Copy and Paste [trace]:

- The clipboard is a sequence of its own: sequence 1 in both traces, the song being sequence 2.
  For undo, Cakewalk Apprentice 1.04 also makes sequence 3, with an empty clone of the track
  (`SeqCloneStream(3, track, 1)`) and a copy of the whole tempo map.
- `SeqTempoCopy(src, clip, from32, thru32, 0, pointer)` (10 words);
  `SeqTempoPaste(clip, dst, at32, length32, 1, 0 or 1)` (8 words).
- `SeqMeterCopy` (8 words); `SeqMeterPaste` (6 words). Cakewalk Apprentice 1.04 refuses a meter
  paste off a measure boundary with an assertion ("Meters and non-measure boundary", edit1.c line
  806). The trace's reading of the meter calls as taking a 32-bit time was wrong: they take
  measures (below).

How the four calls work, from the `copypaste` suite: built clipboards and destinations, pasted
with every combination of the last words, 108 meter and 90 tempo cases [probe]. 1.01 and 2.10
answer it alike; 3.00 too, but its `SeqGetMeterAtIx` returns the last entry instead of
0xFFFFFFFF past the end. libseq 1.1.0 follows all of it.

- **`SeqTempoCopy(src, clip, from32, thru32, cut, closeUp, &flag)`** puts the tempo in effect at `from` at
  tick 0 of the clipboard and the entries after `from` up to `thru` (included) at their distance
  from `from`, replacing entries at the same tick; the clipboard keeps anything else it had. The
  times are then recomputed. It sets `*flag` to 1 (a word) when `src` has an entry in
  [from, thru], and returns 1. What the probes passed as one double word is two words [code,
  question C3; suite `copycut`]. With `cut` not 0 the entries in [from, thru] leave `src`, one
  by one, but never the last entry `src` has. With `closeUp` not 0 as well, the entries after
  `thru` then move earlier by thru − from. `clip` may be 0: a cut without a copy. With no
  clipboard and no cut the call does nothing and answers 1.
- **`SeqTempoPaste(clip, dst, at32, length32, reps, slide)`**: with `slide`, the entries at or
  after `at` move later by `length × reps`, all but the first. Without it, the entries from `at`
  to `at + length × reps` go, the end included (so with Apprentice's length, thru − from + 1, the
  entry just after the pasted range goes too), and with no repetitions the entry at `at` still
  goes. Then each repetition puts the clipboard's entries at `at + r × length` on: in tick order,
  replacing an entry at the same tick, but never before or instead of the first entry. A paste
  at tick 0 therefore leaves two entries at tick 0, the old first one first. The map is
  recomputed (the first entry to tick 0). It returns 1.
- **`SeqMeterCopy(src, clip, from, thru, cut, closeUp, &flag)`** works in measures counted from 1: the
  entry in effect at `from` goes to measure 1 of the clipboard, the entries after `from` up to
  `thru` follow at their distance. With `cut` not 0 the entries in [from, thru] leave `src`; the
  later ones keep their measures. It returns 0 and does nothing unless 1 <= from <= thru, else 1,
  and sets `*flag` as `SeqTempoCopy` does. The sixth word is `closeUp`, as in `SeqTempoCopy`:
  with `cut`, the entries after `thru` move earlier by thru − from measures. The last entry
  the map has is never cut, and `clip` may be 0 [code, then suite `copycut`].
- **`SeqMeterPaste(clip, dst, measure, length, reps, slide)`** is the tempo paste in measures:
  the clipboard's measure 1 lands at `measure`, repetitions `length` measures apart, the same
  removal (end included) or slide, the same placement after the first entry. When the removal
  takes the first entry, the next one becomes the first and moves to measure 1 when the map is
  recomputed, ahead of a pasted entry at measure 1.
- **The enumerations and their callbacks** (1.01, suite `enumcb`): none of the four uses what
  its callback returns (0, 1 and 0xFFFF give the same calls). Each step reads the sequence as it
  is then. `SeqEnumStreams` and `SeqEnumSysxBanks` go by stream or bank number: one that the
  callback destroys is left out, one that it creates under a higher number is visited, up to the
  256th. `SeqEnumTempos` and `SeqEnumMeters` go by index: an entry the callback deletes is left
  out, and entries it inserts further on are reported.
- **The enumerations** `SeqEnumTempos` and `SeqEnumMeters` always start at the first entry. They
  report as many entries as lie from the entry in effect at `from` to the one in effect at
  `thru` (for meters: the last entry at or before the measure, counted from 1, unsigned). So
  (0x1E1, 0xFFFFFFFF) on SYN_MAPS reports its first four entries, not the last four. The
  terminator is (0, 0, 0, 0), without the value, unlike `SeqEnumStreams`, whose terminator
  carries it. Two ranges do not fit this rule and are open: ticks 0x300 to 0x300 on SYN_MAPS
  report two entries (the rule says one), and measures 6 to 6 two (the rule says one). On a
  tempo map with two entries at tick 0 the counts and values differ again (the full range
  reports the times 0, 0 and 460,800,000 of a map that has four entries); the suite reads such
  maps by index only.
- `SeqMarkerCopy` (3.00, 10 words) has the layout of `SeqTempoCopy`.
- "Slide over existing material" moves the events later with `SeqDisplaceLater(stream, at32,
  amount32)` (5 words) in both programs; neither calls `SeqInsertRange`.
- The events go in with `SeqMergeStreams`: Cakewalk Apprentice 1.04 pastes at 0x780 with
  `SeqMergeStreams(2, 0x0200, 1, 0x0100, 0, 0x780)` and from then on uses the stream it returns
  (0x0201) as the track; Cakewalk Professional 2.00 adds the number of clipboard events,
  `(2, 0x0200, 1, 0x0100, 0, 10, 0x1E0)`, and merges a recorded take the same way,
  `(1, 0x0000, 1, 0x0100, 1, 7, 0)` [trace].
- Through the probe [probe], `SeqMergeStreams(seq, a, seq_b, b, flag, offset32)`, in 3.00
  `(seq, a, seq_b, b, flag, count32, offset32)`:
  - It makes a new stream in `seq` (the lowest free handle) and returns it. The new stream has
    the events of `a` and those of `b` moved later by `offset`; in 3.00 only the first `count`
    events of `b` (more than `b` has means all of them).
  - At equal times the events of `a` come before those of `b`.
  - The third word and the fifth are a pair [code, question C3; suite `mergekeep`]: `a` is
    destroyed when the third is not 0, `b` when the fifth is not 0 (Professional passes 1
    there for the record buffer). The programs pass the sequence of `b` as the third word,
    which is never 0, so in their calls `a` always goes. With 0 there `a` stays.
  - Either stream may be 0 for none, and one that has no events counts as none for the merge.
    Then nothing is merged: the other stream is copied into a new one, or, when it is to be
    destroyed, moves over itself with all it has. A copy of `b` made that way has no name and
    a new stream's parameters, and `a`, when it exists, then gives it its own. With neither
    stream the call answers 0.
  - The new stream keeps the stream parameters and the name of `a`.
  - There is no time-base conversion: with `seq` at 240 ppq and `b`'s sequence at 120 ppq, the
    ticks of `b` are taken as they are.
  - Stream 0 as `a` means no stream: the new stream holds only `b`'s events. The programs merge a
    take that way, `b` being the take and the flag 1 [trace, probe].

## Call layouts

`signatures.md` lists the layout and result type of every
function the oracle suites call, found by trying layouts through the probe. Notes from that work
[probe]:

- Handles are the lowest free number: after destroying sequence 1, the next one is 1 again.
- An invalid sequence, stream or bank handle crashes the engine or returns other data in most
  functions; a few test the handle (Handles the engine does not hold). Apart from the suite
  `nohandle`, the suites only use handles that exist.
- `SeqSetSeqParam` returns 1, or 0 for a parameter the version does not have.
- `SeqCreateStream(seq, ?, ?)` adds an empty stream (its last two words are never read
  [code]); `SeqAdoptStream(seq, stream)` gives it a new
  handle; `SeqCloneStream(seq, stream, flag)` copies the events and the name either way, and the
  parameters with flag 1; with flag 0 the copy has a new stream's parameters (suite `clone`; until
  2026-11-10 this line said the flag decides about the events, which the `streams` suite already
  contradicted).
- The meter map, from Cakewalk Apprentice 1.04's Meter/Key view [trace] and the probe [probe]:
  `SeqInsMeter(seq, measure, key, meter)` adds an entry (or replaces the one at that measure),
  `SeqSetMeter(seq, tick32, key, meter)` changes the entry in effect at the tick, and
  `SeqDelMeter(seq, measure)` deletes the entry in effect at the measure, also the one at measure
  1. Apprentice calls `SeqRecalcMeterMap(seq)` after each; it returns the number of entries.
  `SeqSetMeter` recalculates the positions itself.
- `SeqInsertRange(dst, index32, src)` (4 words in all three versions) inserts copies of all
  events of stream `src` into stream `dst` before the index and returns 1. The events keep their
  times and `dst` is not sorted again (`SeqTemporalSort` does that); `src` is unchanged, the
  cursor of `dst` too. No program imports it. How the layout was found: every earlier attempt
  passed a number where the source stream goes. Wine's relay trace then showed the engine asking
  to grow the stream's memory by 0xA011F000 bytes whatever the arguments, which is the length the
  engine reports for a stream that does not exist (0x74023E00) times 8 bytes per event. So one
  argument had to be a stream handle; in the last word it worked. An index past the end of `dst`
  crashes [probe, relay].
- `SeqInsMarker(seq, name, time32, flag)` keeps the markers in time order;
  `SeqGetMarkerTime(seq, index32, &time, &flag)` and `SeqSetMarkerTime(seq, index32, time32, flag)`
  carry the same flag (the "Locked" marker of the test file suggests SMPTE lock).
- `SeqGetSysxAscLen(bank, n)` and `SeqSysxBin2Asc(bank, buffer, n)` take the number of bytes per
  line; `SeqGetSysxAscLen` with 0 divides by zero.
- `SeqUnregisterEventKind(name)` takes the kind's name; a freed kind number is reused. A file with
  string events loads only when no kinds are registered, or with the program's load callback.
- `SeqSetTempo(seq, tick32, tempo)` changes the entry in effect at the tick, `SeqInsTempo` adds
  one, `SeqDelTempo(seq, tick32)` removes the entry in effect at the tick (also the one at 0).
- 3.00 does not preserve SI, DI and DS across some calls (`SeqEnumTempos`, `SeqEnumMeters`); the
  probe now saves them itself. Earlier crashes in 3.00 may have had this cause.

## The arguments the programs pass as zero (1.01)

Sixteen functions take arguments that the programs always pass as 0 and that no probe had
found an effect for. Question C3 asked the code whether they are read at all. Four are not.
The other twelve have a use, and each was then shown on the DLL [code, then the suites named]:

| Function | Argument | What it is |
|---|---|---|
| `SeqOpen` | both words | never read |
| `SeqCreateSeq` | both words | never read |
| `SeqCreateStream` | the last two words | never read |
| `SeqSortMarkers` | the double word | never read |
| `SeqSeek` | the second word | where the offset counts from: start, cursor, end (Events; suite `seekorigin`) |
| `SeqHMSF2Frame` | the last word | not 0: not before the frame offset (Time, tempo, meter; suite `hmsfclamp`) |
| `SeqMergeStreams` | the third word | not 0: the first stream is destroyed (Copy and paste; suite `mergekeep`) |
| `SeqTempoCopy` | the double word | two words: cut, and close up (Copy and paste; suite `copycut`) |
| `SeqMeterCopy` | the word before the pointer | close up (Copy and paste; suite `copycut`) |
| `SeqRecordCleanup` | the third word | not 0: the take is split by channel into 16 streams (Recording; suite `takesplit`) |
| `SeqSendSysxBank` | the two words | a far pointer to a progress callback that can stop the send (Sysex banks; suite `sysxcalls`) |
| `SeqReceiveSysxBank` | the three words | a far pointer to bytes to send first, and their number; never sent in 1.01 (suite `sysxcalls`) |
| `SeqLoadCakewalkFile`, `SeqLoadMidiFile` | the word after the name | a global memory handle to read from when the name is null (Files; suite `memfiles`) |
| `SeqSaveCakewalkFile`, `SeqSaveMidiFile` | the double word after the name | a far pointer to a word that gets the handle of the memory written when the name is null (suite `memfiles`) |

For the four that are never read no suite can say more than "no effect": that they are not
read is a finding from the code alone.

## What the functions return (1.01)

A probe reads AX and DX after a call. It cannot tell a result from what a register happened to
hold. Question C4 asked the code: where does each function set AX and DX before it returns, and
do the two belong together? `signatures.md` has the answer function by function (its last
section and the Result column). In short [code, then suite `retwidth`]:

- Every function sets AX. Fifteen never touch DX: the caller's DX comes back.
- Where a function returns 32 bits, DX and AX are set together at every return.
- Nineteen functions that looked like 32-bit results to the probes return a word. Their DX is
  a leftover. The four enumerations are among them: they return 1 in AX, and DX is whatever
  the program's last callback left there.
- `SeqSetRecCount` and `SeqStepRecTerm` return the record count, 32 bits. The probes had seen
  a word.
- About twenty functions end in an assignment or at the end of a loop, with no value loaded
  for the return. What they "return" is what that last statement left: `SeqSeek` the cursor,
  `SeqSetNow` the tick, `SeqSetDur` the duration, the sorts and the two displacements their
  loop counter, which equals the number of items. The values are stable, programs could use
  them, and libseq returns them. Whether the developers meant them as results the code does
  not say.

The suite sets DX to a sentinel before each call (`dxs`). The fifteen return the sentinel in
the high word. The enumerations return the high word of the suite's callback result. The
rest of the list above cannot be shown by a suite: a leftover that is always 0 looks like a
result that is 0. That those are leftovers is a finding from the code alone.

## Handles the engine does not hold (1.01)

Scripts had seen crashes and garbage from handles that do not exist, and one function that
stores such a handle untested (`SeqSetPlayingSeq`, suite `playingseq`). Question C8 asked the
code: how does a handle become an address, and which functions test it first? [code, then the
suites `nohandle` and `ninthseq`]

**The compiled code has no lookup routine.** Every function does the arithmetic itself, with
the same few instructions each time. The source will have had it once, as a macro or as plain
indexing into an array of structures, and the compiler put it wherever it was used. An inline
function would compile to the same, but the compiler that most likely built 1.01 had none (The
tools that built it). The tests listed further down are not part of it: each stands in the
function that makes it. This is what the repeated instructions do:

- A sequence handle is a number from 1 to 8. The sequences lie in the data segment, in 8 places
  of 2107 bytes. A function multiplies the handle by 2107 and adds the fixed address of the
  field it wants. Nothing tests that the handle is between 1 and 8, and nothing tests that the
  place is taken.
- A stream handle is two bytes: the sequence in the high byte, the stream's number in the low
  byte. Each place holds a table of 256 far pointers, one per stream. A stream is a block of
  global memory of its own. The function takes the pointer from the table and follows it.
  `SeqDestroyStream` frees the block and sets the entry to null.
- A sysex bank handle is built the same way, with a second table of 256 far pointers.
- Handle 0 is not an empty place. The first place is handle 1, and the compiler folded the
  "minus one" into the fixed address. So handle 0, multiplied, points at the 2107 bytes before
  the first place, where the engine keeps other variables. A function that takes sequence 0 without a
  test reads those as if they were a sequence.

**What marks a place as taken.** The first word of a place is the Windows task that created
the sequence; 0 means free. `SeqCreateSeq` takes the first free place and stores the calling
task there. `SeqDestroySeq` sets it to 0. Only these read it:

- the first `SeqOpen`, which clears all 8 places (Open and closed);
- `SeqClose`, which destroys the sequences of the calling task;
- `SeqPlayStop` and `SeqRecordStop`: they do nothing and return 0 unless the playing sequence
  belongs to the calling task. A second program cannot stop the first one's playback;
- `SeqEnumStreams` and `SeqEnumSysxBanks`, which pass over a free place.

No other function reads it. So the engine keeps sequences per program, but it does not
protect them: any program can read and change any sequence whose number it knows.

**Which functions test a handle.**

| Handle | Tested by | Answer for a handle not held |
|---|---|---|
| sequence | no function | |
| stream | `SeqDestroyStream` only: is the table's pointer null? | 0 |
| sysex bank | ten functions: is the table's pointer null? | `SeqGetSysxBankLen`, `SeqGetSysxBankParam`, `SeqGetSysxAscLen`, `SeqSetSysxBankParam`, `SeqSetSysxBankName`, `SeqSendSysxBank`, `SeqDestroySysxBank`: 0. `SeqGetSysxBankName`: 0 and an empty name. `SeqLoadSysxBank`, `SeqSaveSysxBank`: 0 and file error 3 |
| sysex bank | not by `SeqEmptySysxBank`, `SeqReceiveSysxBank`, `SeqSysxBin2Asc`, `SeqSysxAsc2Bin` | |

A test for a null pointer catches a stream or bank that was never created or was destroyed,
in a place from 1 to 8. A destroyed sequence's tables are all null, so the ten bank functions
and `SeqDestroyStream` answer 0 there too. It does not catch a sequence number above 8: that
reads past the places.

Every other function follows the pointer. With a null pointer Windows stops the program: that
is the crash the scripts saw. `SeqDestroySeq` tests nothing either, but it only frees what it
finds: for an empty place it returns 1 and does no harm (suite `nohandle`).

**Handle 0 has a meaning in a few functions**, which test for it before anything else:

| Function | With handle 0 |
|---|---|
| `SeqEnumStreams`, `SeqEnumSysxBanks` | sequence 0 is every sequence: the callback gets the streams (banks) of all places that are taken, then the last call. For a place that is free only the last call comes. The result is 1 |
| `SeqEnumTempos`, `SeqEnumMeters` | sequence 0, or a sequence without a map (a free place): 0, and no callback at all |
| `SeqSaveCakewalkFile`, `SeqSaveMidiFile` | sequence 0: nothing is written, file error 0, result 1 |
| `SeqMeterCopy` | source sequence 0: 0 |
| `SeqAdoptStream` | stream 0: 0 |
| `SeqMeasHasEvts` | stream 0: 0 |
| `SeqMergeStreams` | both streams 0: 0. One of them 0 means no such stream, and the merge goes on with the other (Recording, Copy and paste) |
| `SeqSysxAsc2Bin` | bank 0: 3, the result it also gives when it cannot make the bank it works in |
| `SeqReceiveSysxBank` | bank 0, or no callback: -3, before it looks at the ports |

`SeqTempoCopy` does not test its source, unlike `SeqMeterCopy`.

**The ninth sequence.** `SeqCreateSeq` with all 8 places taken shows a message box, title
"SEQ Server:", text "SeqCreateSeq(): out of HSEQ's", and returns 0. It has two more boxes,
for memory it cannot get for the tempo map and the meter map. A load with all places taken
shows the same box, returns 0 and leaves file error 1 (suite `ninthseq`; the recording
answers the boxes, see `mkoracles.sh`).

**What the suites show, and what they cannot.** `nohandle` calls every function that tests,
with a bank and a stream that were never created, with handle 0, and with the handles of a
destroyed sequence. `ninthseq` asks for a ninth sequence and loads with all places taken.
Each answer was written down from the code first, and the DLL gave it. Three things are from
the code alone. That a function does not test cannot be shown without crashing the DLL. The
task in a place's first word cannot be shown either: the probe is one program. And the box's
text is read from the DLL's data; the recording sees the box's title.

libseq is one engine in one process, so it has one "task". For a handle it does not hold it
answers 0 or does nothing, and where 1.01 tests it answers as 1.01 does. It shows no box.

## Which state each function reads and writes (1.01)

`state/access-101.md` lists every word of the DLL's data segment that its code names by a
fixed address: 284 words outside the sequences, and the fields of a sequence. For each it
says from which exported functions the code that writes it and the code that reads it is
reached [code], in which states of the state matrix it differs [watch], and which calls in
the suites change it [watch]. `state/access-101-functions.tsv` has the same by function.

- 114 words differ between states of the matrix, and 120 more are changed by calls in the
  suites.
- 50 words are varied by nothing. Each was read [code]. None is state that a function can
  meet: 16 are halves that are never needed (the upper half of a 32-bit number that stays
  below 65,536, or the offset half of a pointer); 13 are dead (written and never read, or read
  with nothing that sets them); 13 are fixed entries or parts of tables; 8 live inside one
  call or between the timer and the input routine.
- What the upper halves mean for the suites: no suite has a take of 65,536 events, a file or
  a MIDI file chunk of 65,536 bytes, or a take that starts at tick 65,536 or later. libseq
  keeps these numbers in 32 or 64 bits.
- Some dead words show what 1.01 prepared and never used: a mask of input channels that
  nothing sets, error bits of the input that nothing reads, a count of held input notes that
  nothing reads, and the Full Frame message of time code (How the engine follows time code).

## Open

- Sizes: all exports that are API are measured.
- The zero words of 3.00's `SeqReceiveSysxBankEx`: no visible effect yet. (Those of 1.01's
  `SeqReceiveSysxBank` are a message to send first, which 1.01 never sends: Sysex banks.)
- Parameters 30 and 31 (3.00): not from any dialog, no effect on playback; probably recording.
- The parameters of `SeqSetRecordBufferParams` (3.00); punch-in and loop recording in 3.00
  ("Reject Loop Take", `SeqCancelLoopRecordTake`, `SeqEnumRecordStreams`).
- Timing in virtual time: 2.10 and 3.00; other meters and resolutions for the count-in; time code
  at 24, 25 and 29.97 fps at every phase.
- How 3.00 reads string events without a load callback.
- Wine 9.0's ALSA driver passes Song Position Pointer and other system common messages to ALSA
  in a buffer that has gone out of scope, so the fake port logs them as zeros (`sysex 00 00 00`);
  Wine's `+midi` trace has the real bytes.

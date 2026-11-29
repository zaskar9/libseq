# How TTSSEQ was reverse engineered

This folder documents how the behaviour of Twelve Tone's sequencer engine was established: the
method, the order of the steps, what each step produced and where its results are. libseq is
written against these results and nothing else.

## The engine

`TTSSEQ.DLL` is the sequencer engine of Cakewalk for Windows: a 16-bit Windows DLL with a C
interface of 160 to 180 functions (`SeqOpen`, `SeqLoadCakewalkFile`, `SeqPlayStart`, ...). The
Cakewalk program on top of it does the user interface; the engine owns the data (sequences,
streams of events, tempo and meter maps, markers, sysex banks), the files, the timer and MIDI.
Three versions were studied:

| Version | File | From |
|---|---|---|
| 1.01 | `TTSSEQ.DLL` | Cakewalk Professional for Windows demo (1992), disk `CWDEMO1` |
| 2.10 | `TTSSEQ.DLL` | Cakewalk Apprentice for Windows 1.04 (1993) |
| 3.00 | `TTSSEQ30.DLL` | Cakewalk Professional for Windows 2.00, disk 1 |

## Ground rules

- **Observation first.** The engine was examined by looking at its files, by running the Cakewalk
  programs, and by calling the DLLs through their exported functions and watching what they do.
  This is what German copyright law (§ 69d (3) UrhG, from Art. 5 (3) of the EU Software
  Directive) allows the lawful user of a program: to observe, study and test how it works while
  loading, running and storing it. Through step 20 this was the only method: nothing was
  disassembled or decompiled, and the stricter route of § 69e UrhG (decompilation for
  interoperability) was considered and documented as not needed (`alternatives.md`).
- **Code only for a written question.** Since 2026-11-27 the DLL may also be watched from
  outside while it runs (its data before and after a call, which code runs), and its code may be
  read for specific questions that observation cannot settle, under the rules of
  `code-reading.md`: the question is written down first, only the functions it names are read,
  what is read becomes a description and never code in this repository, and every finding gets
  an oracle suite. That file logs each such question and what answered it (step 21).
- **No changes to Cakewalk's files.** The programs and DLLs ran as shipped. Where the environment
  needed adjusting, it was the environment: one byte of Wine's own ALSA driver (the manufacturer
  ID its MIDI ports report), a fake ALSA sequencer library that Wine loads instead of the real
  one, Wine's 16-bit MMSYSTEM, which did not pass buffers for system exclusive input between
  16-bit programs and the driver (`tools/ttsprobe/wine/mmsystem16-midiin.patch`), the same
  module's timer, clock and MIDI devices, to run them on a virtual clock
  (`tools/ttsprobe/wine/mmsystem16-vtime.patch`), with Wine's USER for the tick count
  (`tools/ttsprobe/wine/user16-vtime.patch`), and Wine's KRNL386, to call timer and MIDI
  callbacks at interrupt time as Windows 3.1 does (`tools/ttsprobe/wine/krnl386-irq.patch`).
- **No Cakewalk files in this repository.** The DLLs and programs come from the user's own disks.
  The repository holds only what the observations produced, and songs written for the purpose.

## The steps

### 1. The installation disk (2026-10-20)

Headers, export and import tables, resources and strings of the files on the Cakewalk Apprentice
1.04 disk, read with small scripts (`tools/static/`). Result: the architecture (program on top of
an engine DLL), the engine's API by name, the program's features, and most of the `.WRK` format.
`installation-media.md`; the header and import listings are in `static/`.

### 2. Running the program under Wine (2026-10-20 to 25)

Wine still runs 16-bit Windows programs. Cakewalk Apprentice 1.04 ran unmodified under Wine 9.0
on a virtual display, driven by `xdotool`. Changing one setting at a time, saving and comparing
the bytes settled the remaining file layouts (`alternatives.md`). The same set-up then produced
the file oracles: songs written for the purpose, loaded and saved by the program as `.WRK` and
`.MID`, and edited with each command of its Edit menu.

### 3. Capturing the MIDI output in an emulator (2026-10-26)

To see what the engine sends, Cakewalk Apprentice 1.04, Cakewalk Professional 2.00 and the 1992
demo ran on Windows 3.1 in the 86Box emulator (i486, Sound Blaster AWE32 with its Windows 3.1
drivers). 86Box passed the MPU-401 port to the host, where a small CoreMIDI program wrote every
message with a timestamp. Engine test songs, each aimed at one question (message order, note-off
handling, search-back, metronome, MIDI sync, loops), were played and captured.

### 4. Tracing the programs (2026-10-26 and 27)

Wine's `+snoop` channel logs every call into a 16-bit DLL with its arguments and result. With a
fake ALSA sequencer (`tools/ttsprobe/wine/fakeseq.c`), Wine sees MIDI ports and the programs
open them; the fake writes everything sent to its output port to a log. The traces show which
engine functions the programs call, with which arguments, in which order (`traces/`).

### 5. Calling the engine directly (2026-10-27 and 28)

`ttsprobe` (`tools/ttsprobe/probe/ttsprobe.c`) is a small 16-bit Windows program that loads one of
the DLLs and calls its functions from a script. It made the engine itself the object of study:

- **Sizes.** Pascal-convention functions remove their own arguments, and Wine's tracer prints how
  many words each one removed. Calling every export once gave the argument size of nearly every
  function in all three versions (`exports/argsizes-*.txt`, `api-catalogue.md`).
- **Parameters.** Loading copies of a song with one setting changed at a time and reading every
  parameter back mapped the engine's sequence and stream parameters to the file (`params/`).
- **Playback.** Playing the engine test songs through the probe, without any Cakewalk program,
  gave the same messages in the same order as the emulator captures of step 3.
- **Callbacks and recording.** Callback thunks in the probe let the engine call back into it;
  a scripted MIDI input in the fake sequencer let it record.

The findings are collected in `ttsseq-api.md`.

### 6. Oracle sets (2026-10-29)

Scripts that call the engine systematically, run on all three versions, with their outputs kept
as the reference for libseq. `signatures.md` lists the call layouts they use.

Four functions of 1.01 had no working layout when the first sets were made: `SeqMergeStreams`,
`SeqTxMidiMsg`, `SeqSysxAsc2Bin` and `SeqReceiveSysxBank`. Their layouts came from the programs
calling them: Cakewalk Apprentice 1.04 pasting (`SeqMergeStreams`) and pressing its panic button
(`SeqTxMidiMsg`), Cakewalk Professional 2.00 receiving sysex and editing a bank's bytes in its
Sysx view (`SeqReceiveSysxBankEx`, `SeqSysxAsc2Bin`); the probe then varied each argument. The
receive at first failed with -4. Wine's relay trace of the MMSYSTEM calls showed why: Wine 9.0
rejected the engine's `midiInPrepareHeader`, because it does not pass input buffers between 16
and 32 bits. With that added to Wine (`tools/ttsprobe/wine/`), sysex input works, and the suites
`merge`, `midiout`, `sysextext` and `sysexin` were added (2026-10-29).

The rest followed on 2026-10-30 and 11-01. The meter calls and `SeqInsertRange` came from a
trace of Apprentice's Meter/Key view and from Wine's relay trace of what the engine itself asks
Windows for. `SeqIOSeek`, `SeqIORead` and `SeqIOWrite` only work while the engine has a file
open, so the probe learned to run commands inside its callbacks (suite `fileio`).
`SeqConfigMidi` is a dialog: the probe called it while `xdotool` worked the dialog, with a second
fake output port, and the results are in `devices/`. Its effect, the port assignment in
`TTSSEQ.INI`, has a suite of its own (`ports`). The dialog itself is not ported.

### 7. External sync (2026-11-01)

The fake MIDI input learned to send MIDI Clock, Start, Continue, Stop, Song Position Pointer and
MIDI Time Code. The first run on 1.01 hung: with MIDI sync, `SeqPlayStart` waits for Start in a
loop that calls nothing, and only the MIDI input callback can end it. Windows 3.1 calls that
callback at interrupt time, in the middle of the loop; Wine waits until no thread runs 16-bit
code, which never happens. Wine's call trace showed the program thread holding the Win16 lock
and the callback threads waiting for it. A change to Wine's KRNL386 (`krnl386-irq.patch`) runs
such callbacks at once, one at a time, and makes the engine's own `cli` ... `sti` keep them out.
With it, the probe showed how the engines wait for Start, follow the clock and the time code,
and what the start callback is told. 2.10 and 3.00 at first ignored the clock altogether; varying
the order of the calls showed that they take the clock source when the sequence becomes the
playing one. A trace of Cakewalk Apprentice 1.04 showed that it always sets the internal clock
after loading a file. The `sync` suite records the results.

One effect looked like a flaw of the engines: a Continue after a Song Position sometimes left
them deaf to the clock. Counting runs showed that it happened only when the program kept running
beside the callbacks, which cannot happen on Windows 3.1. Once the patch also stopped the
program's 16-bit code while a callback ran, and served the callbacks in order, 90 runs gave no
failure, and the suite plays clocks after such a Continue again.

### 8. The options in TTSSEQ.INI (2026-11-01)

Wine's relay trace of `GetPrivateProfileInt` listed the `[Options]` keys each version reads,
with their defaults and the call that reads them: eleven in 1.01, thirteen in 2.10, fourteen in
3.00, more than the strings had suggested. `tools/ttsprobe/sweep/options.py` then ran small
scripts once with the usual file and once per changed key, and compared the output, the MIDI and
the engine's own Windows calls. Most keys do what their names say; a few needed a closer look.
The sysex receive buffers showed that 1.01 and 2.10 test for universal sysex in every input
buffer rather than every message, which drops part of a long message. An invalid sync port opens
a message and the device dialog from `SeqOpen`. One key, `SyncAllowRateTweak`, showed no effect.
The suites `options1` and `options2` keep the results.

### 9. Sequence parameter 3 (2026-11-02)

Reading the parameter after one call at a time showed what sets it: every call that sets Now or
makes it jump, and nothing else. Setting it to 0 before a wide range of calls changed nothing that
could be seen, and the programs never read it. It is kept as a flag with those rules (suite
`param3`).

### 10. The leading words of SeqRecordStart (2026-11-02)

Cakewalk Apprentice 1.04 passes five zero words, so the words were first found by the probe alone
(`tools/ttsprobe/sweep/recstart.py`). Setting each word to 1 in turn changed nothing, except the
first, which crashed the engine, as an invalid handle does. A stream's handle there worked, and a
stream with notes in it showed what the words are: a target stream and a punch range of two
32-bit ticks. The engine cuts the range out of the stream when the take starts and keeps only the
part of the take inside it. Narrow ranges over one note per tick then gave the edges, and moving
events before the start showed that what decides whether a punch happens is the stream's content,
not playback. On the way, start positions that were not multiples of 30 ticks came back rounded
down to a sixteenth note, but only while the sequence sends Song Position. That also explains why
Apprentice resumed 5 to 25 ticks early in the 86Box captures. The suite `punch` records the
results. One case still crashed: discarding a punch take.

### 11. The Professional demo records (2026-11-02)

Step 10 had assumed that the Professional demo cannot record, because the first trace of it never
called `SeqRecordStart`. Its strings say otherwise: only saving is disabled, and its menus have
Record, Punch-in values, Auto-shuttle, multi-take mode and SMPTE/MTC settings. So the demo is a
second program on 1.01 to trace, and the first that uses these features
(`tools/ttsprobe/record/demo.sh`, `traces/trace-101-demo-record.txt`).

Its Punch-in dialog crashed under Wine. Wine's own trace showed why: the program swaps its dialog
procedure out and back while handling `WM_SETFONT`, and Wine 9.0 handed it back a marker instead
of the procedure. A one-line change to Wine's user32 (`user32-dlgproc.patch`) fixed it, and the
dialogs work. The demo then made the same punch calls the probe had found, with the current
track's stream as the target. It also discarded a punch take without a crash, and its kept punch
take came back as one stream holding the whole track. The difference was the last argument of
`SeqRecordCleanup`: the demo passes a pointer to a word that already holds the track's stream,
and the engine reads it. With the stream there the engine merges the take into it, or puts the
cut events back; the probe had passed 0. The suite `punch` now covers both. The demo also showed
how it records loops (the auto-shuttle parameters and an ordinary take) and that multi-take mode
is its own logic, and it never reads sequence parameter 3 either.

### 12. MIDI Time Code with offsets and other frame rates (2026-11-02)

The demo's Time format dialog showed which calls set the frame rate and the SMPTE offset.
`tools/ttsprobe/sweep/mtcexp.py` then sent quarter frames at each rate, with hours and minutes,
against sequences set up with and without an offset. Code of the wrong rate was simply ignored,
which first looked like a hang. The offset moved Now as expected; code before it was chased until
it reached it. Searching for a limit on large times found that code from about 34 minutes after
the offset is ignored too, at any rate and with any offset, close to 2048 s. Drop frame code
turned out to count by its label, and a song with tempo changes gave the tick the frame
conversion gives. All three versions agree; the suite `mtc` keeps seven cases.

The limit did not stay put. A shorter chase moved it to later code, so it applies to the time at
the end of the chase. A slower tempo moved it later and a faster one earlier, while a finer PPQ
left it where it was: it is about 4096 quarter notes. The tool then learned to send code in
stretches, to jump or to run fast. A jump stops the playback at once, run-on or not, in 1.01 and
2.10 even a jump of two frames; 3.00 tolerates exactly that one. The suite now has thirteen
cases.

### 13. Files in and out (2026-11-05)

The `files` suite loads every song of the corpus, saves it as a `.WRK` file and as a MIDI file,
reads the MIDI file back and saves that as a `.WRK` file again. Comparing these 136 files with
what libseq wrote, chunk by chunk and event by event, gave most of the rules. A few needed probes
of their own, now the suite `midifiles`.

- Keys moved past 127 by key+ landed in the top octave, but keys moved below 0 came out as small
  numbers that changed with nothing in the note. Varying the velocities of the notes around
  them showed the link: the key is the next event's second data byte modulo 12.
- Some program changes read from a MIDI file had a second data byte and a duration, which a
  program change does not have. Most matched the message read before them. One did not: it
  matched the last event of the file the engine had written just before. A probe that wrote
  different files before reading the same one confirmed it. The writer and the reader share one
  event.
- The metronome note of the read back files was that of the song loaded before, not the default.
  Probes with several sequences showed that parameters 17 to 21 are one setting for all of
  them, and that a `.WRK` file sets it only when its sequence becomes the current one. (Step 30
  found what is behind this: every sequence has its own note, and all read the engine's copy.)
- SYN_MAPS's cue point came back at tick 2240 instead of 960. The tempo map read from the file
  keeps the slip of `SeqInsTempo` (found in step 2 of the library), and the frame taken at 960
  goes back to a tick through those cached times.

With these, libseq writes and reads all of them byte for byte.

### 14. String events and the file callbacks (2026-11-05)

Event kinds let a program keep its own events in the engine's streams: texts, MCI commands,
waves. The `fileio` suite already showed the load callback and an event procedure reading its
text. Libseq needed the rest, so the probe learned two commands, `dumpcb` and `fillcb`, to read and
change the bytes an event procedure gets a pointer to. That showed the pointer leads into the
stream itself, and that bytes the procedure writes there stay with the event.

Saving showed the other messages: 5 for a `.WRK` file, 7 twice for a MIDI file (asking, then
writing). Destroying the sequences was the surprise. The free message reached only some events.
First it looked like kind 1 alone, then like kind 1's name. Varying one thing at a time pointed
to the value the kind was registered with, which the procedures never see. A failed load frees by
yet another rule. Both rules now fit every case probed, which is all that can be said without
looking inside the DLL. The suite `eventkinds` keeps these cases on all three versions.

### 15. Playback (2026-11-06)

The suites had recorded what 1.01 sends to the fake MIDI port all along; the runner had ignored
it. It now keeps what libseq sends, on a clock of its own that only `sleep` and `idle` move, and
compares: the same messages in the same order, at times close to the DLL's. A few captures were
older than their suites, and recording them again fixed them.

Before any playback this already showed more than expected: the engine sends a stream's patch,
volume and pan whenever they are set, also while it loads a file, but only for the current
sequence. Marker messages sent between the calls of a probe showed which call sent what.

The player came over from libseq 0.8.1, whose rules had matched the probe before. 22 of the 25
songs played right at once. The rest were a muted stream that was not skipped, one stall of
Wine's timer in a capture (gone when recorded again), and an endless loop whose cut-off fell on a
note, now moved between two notes.

Playing string events settled the question chapter 14 left open. Only some events got the play
message, and they were the ones that did not get the free message. Registering kinds with the
values 0 to 4 showed why: the registration value is a set of flags, bit 0 for no play message,
bit 1 for no free message. The values tried before (0x11, 0x22, ...) had only made it look like
a rule about kind 1.

### 16. Input, recording and sync (2026-11-06)

The suites for recording and sync had been recorded weeks before, with scripted input on the
fake port. To use them the runner had to play that input to libseq at the same moments, counted
from `SeqOpen` as the fake port counts them, and let time pass inside the calls that wait: the
count-in, the waits for MIDI sync and time code, a sysex receive. The engine now calls
`Platform::wait` on every turn of such a loop, and the runner moves its clock on by a
millisecond there.

No suite covered the thru, so a new one does (`thru`). Its first runs seemed to show note-offs of
one key vanishing; the filter that hid the sustain-offs of `SeqClose` from the listing hid them
too. With that fixed the rules were plain. The engine keeps a copy of the thru settings, which only
`SeqSetPlayingSeq` and a parameter set on the current sequence change, and one table of the notes
on for the thru, `SeqTxMidiMsg` and the playback: a note `SeqTxMidiMsg` started ends when the
playback stops. The same runs showed that the playing sequence is the current sequence of chapter
15.

Recording passed after one surprise. The DLL's first count-in click came late whenever the start
did not sit on a beat: the count-in clicks on the beats of the start's measure counted back,
not on beats counted from the start. The ticks recorded after a count-in depend on when Wine
delivers the input, so the runner compares them with a slack of 8 ticks.

MIDI clock followed the documented rules. Time code needed two finds. Now at the lock is always a
multiple of 30 ticks at 120 ppq, a sixteenth note: with Song Position on, the start rounds down
to a MIDI beat here too, which explains values that had looked like 0.25 s past the chase. And
the DLL, like libseq, locked once to the tail of the previous case's code before its own came:
code that jumps during the chase is locked to again, which the MIDI capture shows as a second
lock output. A repeated quarter frame 0 at the join of two pieces of code is what makes a jump of
two frames visible.

### 17. Virtual time (2026-11-07)

Until now every time in the suites was compared with a margin: 40 ms for playback, 8 ticks for
recording. Under Wine the DLL's timer and the MIDI input ran on the host's clock and came a few
milliseconds early or late, differently on every run, so the DLL's own timing could not be told
from Wine's. Wine's 16-bit MMSYSTEM got a virtual clock (`mmsystem16-vtime.patch`): the DLL's
timer, `timeGetTime` and the MIDI devices run on milliseconds that pass only where the probe
waits, and a call takes no time. Every run now gives the same output to the millisecond, and an
experiment can put a call or an input at any millisecond: one input per millisecond over half a
second, a start at every phase of the timer, code that breaks off after each piece of a group.

That turned timing into a question with exact answers. A small simulator was written for each
part of the engine and tried against the logs until every case agreed, and then the rules went
into libseq, which reproduces the logs itself. The rules are a reconstruction of the DLL's
algorithm: each reproduces the DLL in every case tried, and each is kept only as far as the
experiments force it. The engine counts ticks with a remainder from one tick before its timer starts; a count-in waits
for the next MIDI clock, clicks on Now's beats and ends with the clock back at -1; time code is
decoded in groups of two frames, a group that starts inside another moves to the nearest group
start, and the chase ends 240 quarter frames after the second label. `ttsseq-api.md`, Timing,
lists every rule with the experiments behind it and the alternatives they ruled out.

The exact comparison also corrected older readings. `SeqClose` sends nothing itself: the All
Sound Off and sustain off seen at every close were Wine's driver resetting the port. The thru's
channel 16 turns a pitch wheel into an F0 status that the DLL does send, and Wine's driver
dropped. Some of the experiments became suites, `mtcbreaks` and `countins`, so the rules are
checked with the others.

One suite at first hung in virtual time: `sysexin` stopped inside `SeqReceiveSysxBank` after the
callback said stop. Tracing the MIDI input calls in both clocks showed the same calls, callbacks
and flags up to that point, but 128 buffers queued on the host's clock against 64 in virtual
time. The DLL queues 128, and the patch kept only 64 without saying so; after `midiInReset` the
DLL waited for the other 64. With room for 1024 the suite runs in virtual time and libseq
matches it to the millisecond. The same tracing brought two smaller corrections, so the patch now
behaves as a Windows driver does: a reset returns only the buffers queued when it is called, and
a buffer's done and queued flags are kept on Wine's 32-bit copy of the header too, since Wine's
unprepare copies those back.

### 18. Devices and options (2026-11-09)

The last suites of 1.01 that libseq did not run yet were about the system around the engine:
which devices are its ports (`ports`), the `[Options]` of `TTSSEQ.INI` (`options1`, `options2`)
and a few calls nobody else makes (`misc`). They were recorded again in virtual time first. The
platform interface gained the device names and the options, and the runner reads each suite's
INI file, so libseq runs them with the same settings the DLL had.

Running them showed what one port could not. With two ports, Local Control Off goes out channel
by channel, on every port in turn, and the stop output goes to every port, whichever port the
streams use. A new suite, `ports2`, also showed that 1.01 sends its Song Position to the sync
port, and that a start with nothing to play ends in the start call. Past the assigned ports,
`SeqGetPortName` does not repeat the first device, as written before, but comes round the
devices again.

One finding was about the method again. In virtual time the sysex packets went out all at once,
not 65 ms apart. The DLL waits between them on USER's `GetCurrentTime`, which the virtual clock
did not cover, so the wait cost no virtual time. A small patch to Wine's USER
(`user16-vtime.patch`) puts the tick count on the same clock; with it the packets go out exactly
60 ms apart, and libseq waits as long. Two other results are leftovers in registers rather than
results: read as a double word, `SeqMeterIxByTick` has the tick's high word in DX, and
`SeqStepRecParams`, which returns nothing, leaves the velocity in AX. The runner reproduces both,
since the suites read them.

### 19. The interface (2026-11-10)

Until now the runner held the DLL's interface: each export, as the probe calls it, mapped onto the
C++ engine. That interface is also a record of what the DLL offered, so it moved into the library
as a C header with one function per export (`include/libseq/ttsseq.h`; `DESIGN.md` maps all 163
exports). The runner now calls only that header, so the suites test the interface a program for
the DLL would use.

Writing each function's comment meant checking each claim again, and one did not hold.
`signatures.md` said that `SeqCloneStream`'s flag decides whether the events are copied. The
`streams` suite had already shown both flags copying them, and the engine copied the parameters
with flag 1, which no suite read back. A new suite, `clone`, sets a stream's patch, volume and
track position and clones it both ways: the events and the name always come along, the parameters only with
flag 1, the same in all three versions.

### 20. Open and closed (2026-11-13 and 27)

On 2026-11-10 the library was released as 1.1.0: every suite passed. Three days later the work on
2.10 came to `SeqSleep` and `SeqWake`, which close and reopen the MIDI ports, and the questions
asked of 2.10 there were put to 1.01 as well. It answered them in ways the release did not know:

- `SeqOpen` and `SeqClose` count. The ports open when the count becomes 1 and close when it
  becomes 0, and the count goes below 0: one `SeqClose` too many costs one `SeqOpen`.
- With the ports closed nothing goes out, but every call works as before, and the engine keeps
  its table of notes on. A note "sent" while closed is on when the ports open again.
- `SeqClose` did not empty that table, as libseq did.

The suites had missed this because each of them opened the engine once, did its work and closed
it. No suite had called anything in another state. So the release was withdrawn on 2026-11-27
(its tag and its GitHub release deleted, the work on 2.10 parked on the branch `draft/2.10`), and
the work went back to 1.01.

The new suite, `openclose`, walks through the states: opened twice, closed, closed once too
often, open again, and a playback across an opening. To see the ports themselves, the
virtual-time MIDI layer now writes a line to its log whenever a port opens, closes or is reset,
next to the timer lines it had. Writing the suite brought up more:

- Every `SeqClose` destroys the sequences, also the one that leaves the ports open.
- The thru settings are not set by `SeqOpen`, as the notes of step 16 said. They are there from
  the loading of the DLL and survive every close.
- The timer is not tied to the ports. A load and `SeqSetPlayingSeq` start it while the ports are
  closed, and a playback then runs without a sound. `SeqPlayStart` does not start it: without a
  timer the engine says it plays and stands still.
- When the ports open during such a playback, its clock runs at 100 bpm until the next tempo
  change in the map. 2.10 does the same after `SeqWake`, which is where it was first seen.
- A `SeqClose` during a playback leaves the engine playing sequences that are gone, and it
  crashes at the next timer run. libseq ends the playback.

Two things stayed open, and both show the limit of asking by script. Before the ports have
opened for the first time, `SeqOpen` gives the handles of existing sequences out again, but not
later; four scripts found no rule that is more than a guess. And the list above is what these
scripts happened to ask: it does not show that the open state has no other effect. Step 21 is
about that.

### 21. Watching and reading (2026-11-27)

Step 20 showed that a library which passes every suite can still be incomplete, and in a way no
suite would have shown: a suite answers the question it asks. Two kinds of question stay out of
reach. One is completeness: which states does the engine have, and which functions look at
them? The other is the negative: an argument for which no effect was found may still have one.

The developer decided to keep observation as the method and to add two tools for these
questions, in a fixed order (`code-reading.md`):

1. Probe scripts, as before.
2. Watching the DLL run: the same scripts, with the environment recording the DLL's data before
   and after each call, the data a call reads and writes, and which parts of the code the suites
   execute. This is still observation of the running program. Code that no suite runs marks
   behaviour that no suite has tested.
3. Reading the code of the functions a written question names, where the first two levels leave
   it open.

Five rules bound the third level: a written question first; only the functions it needs; a
description comes out, never code; every finding gets an oracle suite, and the DLL's recorded
behaviour stays the proof; and the weakness is stated, that the same assistant reads and writes.
The file also holds the question log. It starts with four questions for more scripts, nine for
watching or reading, and the state survey: for every exported function, which of the engine's
states it tests and which it changes. The suites are then extended until that table is covered.
At the time of this step nothing has been read and the tools for level 2 do not exist yet.

### 22. What waits for SeqIdle (2026-11-27)

The first question of the log (O3) went to more scripts. It had been seen in passing on
2026-11-13 that a sysex event of a playback did not go out when no `SeqIdle` was called. Every
suite until then had waited with the probe's `idle`, which calls `SeqIdle` every millisecond, as
Cakewalk's message loop does. Waiting with `sleep` instead showed how much the timer leaves to
`SeqIdle`:

- Sysex bank events and the play message of string events do not come from the timer. It keeps
  a copy of each event, and `SeqIdle` sends or calls them, in their order, while a playback
  runs.
- The copies wait through a stop, through the destruction of their sequence and through
  `SeqClose`. The next playback's first `SeqIdle` gets them, and a sysex event then sends the
  bank of its number in the sequence that plays by then.
- The store is a ring of 64 with no count. 255 waiting events left 63, 256 none, 257 one, 600
  left 24: always the count modulo 64. The first run with 280 events had left 24 too, which also
  fits a ring of 256; the run with 255 told the two apart.

Three more things came out on the way, each a statement of an earlier step that had been too
narrow or wrong:

- A sysex event goes to its bank's port, bank parameter 3, which the notes had as a value "with
  no visible use". libseq had sent it to the stream's port; with one port that is the same.
- `SeqDelEvt` and `SeqDeleteRange` free the string events they delete. The `eventkinds` suite
  had said that they free nothing, because the kinds it deleted were registered not to be freed.
- `SeqClose` unregisters every event kind.

The suites `deferred` and `sysxport` record all of it. What a script cannot show is whether the
ring is all that `SeqIdle` handles; that is question C2 of the log.

### 23. Three more questions for scripts (2026-11-27)

The other three script questions of the log were asked the same day.

- **Enumerations** (O1, suite `enumcb`). The four enumerations do not use what their callback
  returns. Trying that led to a callback that changes what is being enumerated: the DLL reads the
  sequence anew at each step, by stream or bank number or by map index, so a stream the callback
  destroys is left out and one it creates is visited. libseq had walked a copy.
- **A key held twice while recording** (O2, suite `repkey`). It cannot happen: a note-on for a
  held key ends the held note. libseq had kept both notes and let each note-off end the later
  one, which gave the first note the wrong length.
- **The port functions while closed** (O4, suite `closed`). Three functions answer differently
  with the ports closed: the port names are empty, a bank is not sent (result 0) and not
  received (result -4, at once). Everything else runs and is silent.

The first version of the `closed` suite had the recording's count-in end after 290 ms with
result 0. That was the suite, not the engine: a timed change of the callback's result, set for the
call before, was still armed and cancelled the count-in. A surprising result is first a question
about the script.

### 24. The first look inside (2026-11-27)

Level 2 began with its cheapest part, the state snapshots. A Windows DLL's instance handle is the
handle of its data segment, so the probe can read that segment with two ordinary Windows calls.
Its new command `watch on` copies the segment before every call and prints the bytes the call
changed. Nothing of the DLL's code is looked at.

The first use was the puzzle step 20 had left: why sequences created before the first opening
of the ports lost their handles at a `SeqOpen`. The snapshots showed two different things that
the scripts had run together:

- The first `SeqOpen` call ever clears the places of all sequences. A byte of the data segment
  is 1 after loading and 0 from that call on.
- In the scripts that had seemed to show the same at a second `SeqOpen`, a timer was running
  (from `SeqSetPlayingSeq`), and the sequence's place was cleared while the script waited, before
  the call. An engine whose ports have never been open loses its sequences at a timer run.

The first is now in libseq, with the suite `preopen`. The second is documented and not
reproduced.

The snapshots also showed where things are. The sequences lie in the data segment itself, in 8
places of equal size, which a script then confirmed in its own way: the ninth `SeqCreateSeq`
crashes the engine. libseq returns 0 there. (It does not crash. It shows a message box, and
the probe sat waiting for an answer: chapter 64.) `SeqOpen`'s count is one word, and it showed the
values 1, 2, 1, 0, -1, 0, 1 for the calls of step 20.

All 70 suites were then run under watch, 27,486 calls. `state/changes-101.md` lists for each of
the 154 functions the bytes its calls changed. 90 functions changed nothing in the data segment.
The table is the first half of the state survey, and a raw one: it says where each function
writes, not yet what the bytes mean, and nothing about what a function reads.

### 25. The state matrix (2026-11-27)

Step 20 had named the fault of the suites: each function was asked in one state. The direct cure
is to ask every function in every state. The state matrix does that mechanically. One call per
function and per parameter, 209 in all; seven states (ports open, a playback running, a recording
running, ports closed, a playback with closed ports, a playback that has ended and waits for
`SeqIdle`, step recording set up); every call in its own probe process, after the same fixture,
followed by the same few questions. That is 1,463 probe runs, about half an hour on the DLL.

Comparing the DLL with itself, state against state, shows which functions look at a state. For
the closed ports it gave exactly the three functions step 23 had found by hand, which says that
the list was complete for these calls. Comparing libseq with the DLL, section by section, shows
what libseq lacks. The first run differed in 3 of 161 sections with the ports open and in all
161 of the ended state. What it found:

- `SeqGetStreamAllParams` reads the first word of the caller's record as the caller's size. The
  matrix passed a record of zeros and got only the size back. The earlier suite had passed a
  record full of 0xEE and never noticed.
- While the transport runs the engine refuses `SeqSetPlayingSeq`, `SeqSetSrcClock`, and three
  parameters of the playing sequence's streams.
- A playback that has nothing left to play still runs until `SeqIdle` is called. The notes had
  said that a start past the end "ends in the start call"; the suites behind that called
  `SeqIdle` in the same millisecond.
- Parameter 6 of a sequence works in 1.01: with it set the engine sends MIDI Clock. MIDI sync
  output had been counted as new in 2.10 (step 26).
- Calls that change the playing sequence during a playback (tempo, meter, PPQ, Now, inserted
  events) act in ways libseq does not follow yet, and `SeqPlayStop` during a recording stops the
  clock while the engine still says it runs.

The first three are in libseq with suites of their own (`allparams`, `running`, `ended`). The
others are open: `tests/runner/matrix101.txt` lists every section in which libseq still differs
from the DLL, 53 of 1,463, each with its reason. Four calls are on that list for good, because
the DLL crashes or goes on playing sequences that are gone. The test of each state fails when a
section that is not listed differs, and also when a listed one agrees, so the list cannot go
stale.

Two false alarms came from the matrix itself and are worth keeping in mind. A state "waiting
for MIDI sync" hung every run, because the start call of 1.01 waits there. And one call showed a
word that changed from state to state: it was half of a pointer the callback was given.

### 26. The clock, seen through its own MIDI Clock (2026-11-27)

The state matrix had left a line "parameter 6: 1.01 sends MIDI Clock". Following it up gave
more than a missing feature. With the parameter set, 1.01 sends a MIDI Clock for every
twenty-fourth of a quarter note that its clock counts, stopped or playing. That made the clock
visible for the first time. Until now it had shown itself only in count-ins.

The sync output itself was soon written down: Clock all the time, Song Position and then Start
or Continue at a start, Stop at a stop (suite `syncout`). libseq sent the same messages, and
all but six at the same millisecond. Those six took the rest of the day.

Two guesses for them were wrong. "A timer start sends a Clock at its first run" and
"`SeqSetTempo` lines the Clocks up again" each fitted the cases that prompted them and nothing
else. So the probe's `peek` was pointed at the bytes that the survey of step 24 had shown to
move with the clock, and scripts read them between single timer runs. This is still watching:
no code was read. Three words turned out to be down-counters, and one of them was the MIDI
Clock: it starts at 0, every tick takes 1 off, at 0 it starts again and a Clock goes out. A
start sets it to 1. With that counter in libseq the six were right, and the two guesses were
deleted.

The same bytes then answered questions nobody had asked:

- The tempo, the tempo ratio and the ppq of the clock are the engine's own. A sequence has a
  tempo map, three ratios and a ppq; the clock copies from them only at certain calls. The tempo
  comes from a start, from the tempo changes a playback passes, and from `SeqSetTempo` on the
  playing sequence. The ratio comes from `SeqSelectTempoRatio` on any sequence and from a
  Cakewalk load. The ppq comes from `SeqSetPlayingSeq`. The "100 bpm after an opening" of step 20
  is the tempo register, set when the ports open.
- A tick that has begun keeps its length when the tempo changes.
- The clock counts its ticks one by one, and each tick does its work at once. Two time
  accumulators show it: one for the time that has passed, one for the time the counted ticks
  take, and a tick is counted while the second is not ahead. "One tick before", the rule that
  the count-ins had forced in step 17 without an explanation, is simply both being 0 after a
  timer start.
- A MIDI file load does not start the timer again. A Cakewalk load does.

One belief of mine went the other way. Early on I had written that every Cakewalk load sets
the tempo back to 100 bpm. The register showed that a load leaves the tempo alone. What I had
seen is explained in the next step.

libseq had counted the ticks of a run in one go and then played what was due. A playback of
FURELISE with the sync output on showed the difference: the DLL ended a note before the Clock of
a later tick in the same run, libseq after it. libseq's clock now counts tick by tick, with the
MIDI Clock counter and the playback's work inside each tick. Four playbacks with sync output,
2,129 messages, agree to the millisecond and in order (suite `syncplay`), and so do the two
suites for the registers (`runtempo`, `clockreg`). The state matrix lost 12 of its 53
exceptions. `state/clock-101.md` lists the bytes and how each was found.

### 27. The playing sequence is a handle (2026-11-27)

The suite for the clock's registers was written with a first line "no playing sequence yet:
nothing goes out". The DLL sent MIDI Clocks there. libseq did too, because of a rule from
chapters 13 and 16: "a sequence created while there is no current one becomes the current one".
Both agreed, and the line in my suite was wrong. That made the rule worth a second look.

A handful of scripts with the MIDI Clocks as the lamp gave a simpler rule. The engine keeps the
handle of the playing sequence as a number. It is 1 when the DLL is loaded. `SeqSetPlayingSeq`
stores whatever it is given, and returns 1 also for a handle with no sequence. Nothing ever
clears it: not the destruction of its sequence, not `SeqClose`. Whatever sequence is in that
place plays. The old rule was this one seen through the cases the suites happened to have: the
first sequence gets handle 1, and a sequence made after the playing one was destroyed usually
gets the same handle again. It was wrong where the handles differ: with handle 2 playing and
both sequences destroyed, the next sequence gets handle 1 and does not play.

The belief from the last chapter, "a Cakewalk load sets the tempo to 100 bpm", was this too. A
new sequence starts with one tempo, 100 bpm, and when it is made at the playing sequence's
handle that tempo goes to the clock, as with `SeqSetTempo`. The loads I had watched then were
all the first sequence after an opening.

Two things the DLL does here are not copied. A start with no sequence at the handle crashes
it. And it goes on reading the memory of a destroyed playing sequence: the MIDI Clocks keep
coming until something else is made there. The suite clears parameter 6 before it destroys a
sequence, so that this does not show (suite `playingseq`).

### 28. A playback does not look up the tempo (2026-11-27)

One line of the running-tempo suite did not fit. A tempo inserted behind the position during a
playback took effect in libseq at once, and in the DLL 50 ms later. libseq looked the tempo up
in the map for every tick, so it saw the new entry at the next tick. What does the DLL do?

The tempo register answered it, with scripts of one kind: start a playback of a song with
three tempo changes, edit the map while it runs, and read the register and `SeqGetNow` every
10 ms.

- A tempo inserted behind the position counted from the moment `SeqGetNow` moved next.
- A tempo inserted far behind, before all the others, changed nothing.
- Two inserted far behind changed nothing either.
- Deleting the entry in force changed nothing at once. But the playback then ran through the
  next tempo change as if it were not there, and took the one after it.

No lookup does that. An index does: the playback keeps the number of the entry in force, and at
each step it walks on from there through the entries up to its position. An insert or a delete
before the index shifts what the number points at. The walk hides most inserts, since it comes
back to the right entry; after a delete it is one entry too far for the rest of the playback.

The steps came out of the same runs. `SeqGetNow` had always moved "to the last thing played, or
else in whole MIDI clocks", and that is what a step is: the third down-counter of chapter 26
counts the ticks to the next one. It starts again at one MIDI clock, or at less when the
playback knows of something sooner. A tempo change is such a thing, which is why a tempo at
tick 483 takes effect at 483 and not at 485, and why `SeqGetNow` reads 483 then.

libseq now does the same: an index, moved at the steps. The suite `playtempo` reads Now every
10 ms through thirteen such playbacks. With this, the three exceptions of `SeqSwapTempoMaps` in
the state matrix agree too; 38 are left. The remaining ones that edit a playing sequence
(`SeqInsEvt`, `SeqSetPPQ`, `SeqSetNow`, `SeqRewind`, `SeqInsMeter`) probably have the same
cause in the streams: libseq makes a list of all events at the start, and the DLL reads its
streams as it goes.

### 29. A playback reads its streams as it goes (2026-11-27)

The last chapter ended with a guess: libseq makes a list of all events when a playback starts,
and the DLL probably reads its streams as it goes. The first probe settled it by accident. A
new stream is muted. The probe forgot to unmute it and heard nothing, so the next script
unmuted a stream in the middle of a playback. The DLL played on from there. libseq stayed
silent.

Two dozen small scripts followed, each a playback of twelve notes with one thing changed in
the middle. They need no look inside; the notes say it all:

- Mute, Key+, Vel+, Time+, the channel and the port are read when an event plays.
- The playback keeps an index into each stream. Insert an event at the front and the last one
  plays again. Delete one and the next is skipped. A stream that is not sorted plays in the
  order it is stored in.
- What is late plays at the next step: the step of chapter 28, one MIDI clock on or sooner.
- The streams play in the order of their handles. libseq had sorted them by track, as its
  forerunner did. In every file the two orders are the same.
- A start goes on in each stream after its last event before the start tick. For a sorted
  stream that is what one expects. For an unsorted one it can leave everything out.
- `SeqSetNow` during a playback moves the position and nothing else. libseq had ended the
  notes and looked up where to go on. The DLL plays everything it now finds behind it at the
  next step, and after a jump back it waits until it comes to its index again.
- A stream on a port that is not there plays on the ports round again. Its patch and volume go
  nowhere.
- `SeqSetPPQ` takes only multiples of 24, and it rescales Now too.
- A playback that has nothing left steps on until `SeqIdle` is called, and plays an event that
  is appended meanwhile.

So the list of events went, and with it most of the old player's inner loop. libseq now keeps
an index per stream and reads the stream at every step. All 81 suites passed with the new
player at the first build; the old rules had been right for playbacks nobody edits. The new suites `playedit` (1,132 messages) and `playports` hold the
rest. Eleven more exceptions left the state matrix.

### 30. The metronome counts by itself (2026-11-27)

Two lines of the state matrix were about the metronome: a click libseq sent after `SeqSetNow`
during a recording, and one after parameter 13 was set during a playback. Both looked like
details of the new player. They were not. libseq placed the clicks by looking the position up
in the meter map, and the DLL does not look anything up here either.

- Parameter 13 is read at the start. Turned off during a playback, the metronome clicks on;
  turned on, it stays silent.
- The beats count down by themselves. Set Now forward, back, or to 0: the clicks keep their
  pace. Double the ppq: a beat is still 120 ticks of the clock.
- The click is an ordinary note in the engine's table. Its end is sent for the key that is
  set when the end is due. Change the key while a click sounds and that click never ends,
  until the stop.

The last of these came with a surprise. In one script, setting the duration brought the old
key back. The metronome's note had been described since chapter 13 as "one setting for all
sequences". It is not: every sequence has its own, and the engine keeps a copy of the playing
sequence's, exactly as it does for the thru settings. Reading always gives the copy, which is
why it looked shared.

The length of a click took one more table: every duration in four meters. The old rule
("duration less 2 clocks, 1 wraps round to 23, never into the last clock of the measure") was
right in 4/4 for the durations the songs use. In general the 23 is the beat less one clock, and
a duration of the beat less one clock or more lasts until the next click.

Suites `metronome` and `metronote`. The state matrix has 24 exceptions left.

### 31. A map that may not grow (2026-11-27)

One more line of the state matrix: during a playback `SeqInsMeter` returned 0 for measure 3
and 1 for measure 1. No rule came to mind, so the scripts went through the cases: which
measure, which key, how many entries before.

The answer had nothing to do with measures. With one or two meters in the map at the start, the
map could not get a third during the playback. With three at the start it took six hundred.
The tempo map did the same one step earlier: with one tempo at the start it took none, with two
it took 1,200.

The rest followed quickly. A map that has ever been larger takes entries during a playback,
also after it has shrunk back or was cleared. A sequence that does not play has no limit. A
paste stops at the entry that does not fit and returns 0.

So each map seems to start with a little room of its own, one tempo or two meters, and to get
more the first time it needs it, except while the timer is playing its sequence. That is how
the rule is written down and how libseq does it: a flag per map, "has grown". Whether the DLL
really keeps the first entries apart was not looked at.

For a program this matters in one place. A new song has one tempo and one meter. A tempo
inserted while that song plays is refused. One inserted while it is stopped is taken, and from
then on the map takes them during a playback too.

Suite `mapgrow`. The state matrix has 20 exceptions left: 17 on purpose, and 3 that belong to
recording.

### 32. The metronome that would not stop (2026-11-28)

Recording was next, and its first open line in the state matrix was `SeqPlayStop` during a
take: the DLL returns 1 and `SeqExpired` stays 0. A script with scripted input showed more than
that. The playback stopped, the take's count stood still, and 200 ms later a click went out.
Then another, every 600 ms, as long as the script waited.

The first guess was that a take keeps its metronome when the playback under it is stopped.
Scripts with parameters 13 and 14 in all four combinations did not fit that. With 13 set, the
same stop silenced the clicks. The rule that fits all of them is simpler and has nothing to do
with recording: `SeqPlayStop` turns the metronome off when parameter 13 is set at that moment,
`SeqRecordStop` when 14 is. A start turns it on by the same test. Chapter 30 had found that
clearing 13 during a playback does not stop the clicks. It had not waited after the stop. A
playback with 13 set, 13 cleared while it runs, and a stop: the DLL clicks on, stopped, through
the next playback, after the next stop, for as long as the ports are open. A playback that
reaches its end also clicks on until `SeqIdle` takes note.

So the metronome is a machine of its own, and libseq's was not: it clicked from inside the
playback's steps, at ticks of the position. To see what the DLL counts, the probe printed the
data segment around single MIDI clocks of a playback with nothing to play (level 2 of
`code-reading.md`; no code was read). Five words changed and nothing else: one that is not 0
while the metronome is on, the clocks of a beat, the beats of the measure, the clocks into the
measure, and one beside them that did not move. The count grows by one at every MIDI Clock of
the sync output's counter, clicks at whole beats, and takes the next meter at the end of the
measure. A start sets it from the position, in whole clocks: from tick 202 the click of tick
240 comes at 242. libseq had it at 240.

libseq's metronome was written again after these words. The 93 tests passed at the first run,
and so did most of the new scripts. What did not led further:

- The auto-shuttle's wrap. libseq ended every note there and set the metronome anew. The DLL
  ends the notes the playback has sounding. The click stays, and so does a key held on the
  input and echoed.
- Time code. The clicks came 70 ms early. The DLL's counters stood still for 100 ms after the
  lock: on time code the ticks are the ones the code brings, not the timer's.
- MIDI sync output with an external source, tried because the metronome hangs on the same
  counter. With MIDI sync or time code as the clock source the DLL sends no MIDI Clock at all
  while stopped, and a playback on MIDI clock sends no Start, no Clock and no Stop. libseq sent
  all of them. `SeqSetSrcClock` also starts the timer again, which the survey of chapter 24 had
  in its table and nobody had read.

The click's length changed its wording, not its numbers. It is a place in the beat, and only
the clock at that place ends the click.

One thing is not copied. `SeqClose` destroys the sequences, and the DLL's metronome goes on
with the one that is gone. libseq turns it off.

Suites `metrorun`, `syncsrc` and `metrocode`.

### 33. Start after the count-in (2026-11-28)

A take with a count-in and MIDI sync output had never been run. The DLL sends the Song Position
and the streams' output at the call, counts in, and sends MIDI Start when the count-in is over.
libseq sent Start at the call. The take then begins as any start does, with the MIDI Clock
counter at 1, so the first tick of the take sends a Clock. The watch of chapter 32 had shown
that already: the three counters are 1 when `SeqRecordStart` returns.

Suite `syncrec`.

### 34. A take keeps its own time (2026-11-28)

Back to the take. The script that stopped a take with `SeqPlayStop` also started it again, and
the notes recorded after that had odd times: the first one at tick 192, where Now was 200. With
`SeqSetNow` to 800 before the second start, the times were the same. So the take does not read
Now at all.

The data segment showed what it reads instead (level 2; snapshots around waits with and without
input). One word holds the time of the last message recorded. Another counts down from 240 with
every tick and is set to 240 again when a message is recorded: the ticks since that message. It
is the counter of `state/clock-101.md` whose purpose was not known. A message's time is the last
time plus the ticks counted. The Roland MPU-401 handed its timing to a program in this form,
and so did Cakewalk's files of the time: a count of at most 240 before each message, and an
overflow when it runs out.

192 was then the last message before the stop, a note-off at tick 190, plus the two ticks of a
first run. Three more things fell out of the same two words:

- `SeqSetNow` during a take moves what plays and not the take's times. libseq had stamped
  messages with the playback position. The auto-shuttle is the same case: chapter 11 had seen
  from outside that a loop's passes are recorded one after the other.
- The counter runs while the take is stopped, and each time it runs out the take's time moves
  on by 240. A take stopped for 3 s goes on 480 ticks later.
- `SeqRecordEvent` writes its event at Now and does not touch either word.

The same scripts showed where the take is. Its stream exists from the start and is empty until
`SeqRecordStop`: the messages wait in a buffer of the engine.

Suite `takeclock`.

### 35. The cleanup has no state (2026-11-28)

Two of the three open lines of the state matrix were `SeqRecordCleanup`: during a take, and
with step recording set up. Both return 1. libseq had a little state machine for the take:
recording, stopped, cleaned up. The DLL has none. It keeps the handle of the last take's stream
in one word and never clears it. The cleanup takes that stream and keeps or discards it,
whenever it is called: during a take, which goes on; a second time; after a step recording,
whose stream is in the same word. Discard after keep destroys the stream the program was
given. When the stream is gone the next call crashes, which libseq does not copy.

The scripts also corrected a number that had been written down as a constant. The message a
step recording posts carries the take's stream as its first word. It had always been 0x100
because the sequences of the earlier scripts had no other stream.

Suite `takeend`.

### 36. Stopping a take without ending it (2026-11-28)

With the metronome, the take's clock and the cleanup in place, the line that began all this
was short work. `SeqPlayStop` during a take stops the playback and leaves the take: not
expired, no input recorded, `SeqRecordStop` and `SeqRecordStart` refused. `SeqPlayStart` goes
on with it, without a count-in. Both calls treat the metronome as a playback's, so with the
usual settings (click while recording, not while playing) the clicks go on through the stop.
That was the click of chapter 32.

Two states were added to the state matrix to ask every function about this: a take stopped by
`SeqPlayStop`, and a take after `SeqRecordStop` that waits for its cleanup. The second agreed
in all 209 calls. The first showed that `SeqSetPlayingSeq` and three stream parameters are
refused there as during a playback, and `SeqSetSrcClock` is not.

Suite `takestop`. The state matrix has nine states and no open line left for 1.01. Its 19
exceptions are on purpose: the DLL crashes there, or goes on with something destroyed.

### 37. What the matrix could not ask (2026-11-28)

"No open line left" was true and said less than it seemed to. Every take so far had run on
the internal timer. The state matrix has no state with MIDI sync or time code as the clock
source: a start that waits for sync blocks a run, and that state had been dropped when the
matrix was built. Nobody had asked what `SeqRecordStart` does with an external source, and
the matrix could not show that nobody had.

Two scripts answered in a minute. The DLL records with either source. libseq's
`SeqRecordStart` did not look at the source at all.

The scripts that followed found two things on the way that have nothing to do with sync.

The first is the auto-stop time. A take with auto-stop set went on past the stop time and
libseq agreed, but a playback started after that take played nothing in the DLL and two notes
in libseq. The rule: nothing at or after the stop time plays, also when the start is past it.
The playback does not stop there. It steps on with nothing to play until `SeqIdle`, and Now
moves on from where it was. libseq had stopped only starts before the stop time, and had set
Now to the stop time. Suite `autostop`.

### 38. SeqIdle ends a take (2026-11-28)

The second is what `SeqIdle` does when the playback of a take has ended by itself, at the
auto-stop time or at a MIDI Stop from outside. It ends the take: the take goes into its
stream, `SeqExpired` turns 1, and `SeqRecordStop` after it returns 0. The metronome follows
parameter 14, as at `SeqRecordStop`. libseq had left the take in the state of chapter 36, a
take stopped by `SeqPlayStop`, waiting for a `SeqPlayStart` that a program would not send.
This is the fifth thing `SeqIdle` is known to do. Suite `takeidle`.

### 39. A take on MIDI clock (2026-11-28)

`SeqRecordStart` with MIDI sync as the source waits for Start as `SeqPlayStart` does. There is
no count-in. What the take records, and when, came from one watch of the take's two words
while clocks and notes came in (level 2).

Nothing is recorded before the first clock. That clock is the take's start: its counter
stands at 240 after it. Every later clock counts five ticks, the span it plays. So the take's
clock of chapter 34 needed no new rule, only its ticks from the clocks.

One thing did need a rule. A note that arrived in the same millisecond as a clock was recorded
five ticks earlier when it had been sent before the clock than when it had been sent after.
The timer run takes its input in the order it came. On the internal timer that order had never
shown, because the run's ticks are counted before any input is looked at, and libseq had put
all sync messages first.

A MIDI Stop from outside ends the playback; the take then records nothing more, and `SeqIdle`
ends it. `SeqPlayStop` and `SeqPlayStart` work as in chapter 36, with the second waiting for
Start or Continue again. Suite `takeclk`.

### 40. A take on time code (2026-11-28)

With time code the start chases the code and returns at the lock, as a playback's does. The
take begins at the position the playback starts at and counts the ticks the code brings. Its
counter starts at 240 here, not 241: the first tick counts. That is one tick's difference in
every time of the take, and only the recorded times could show it. When the code ends,
`SeqIdle` ends the take. Suite `takecode`.

### 41. The matrix on MIDI clock (2026-11-28)

The state that had been dropped came back, in two forms: a playback and a take that follow
MIDI clock, a few clocks after Start. Each run of these states gets an input script with the
Start and the clocks, and the calls run without the watch, which costs real time and would
shift a run that waits for input. The test runner learned to give a matrix section its input.

Of the 418 calls, three answered differently in libseq, the same three in both states:
`SeqSetNow`, `SeqRewind` and `SeqSetPPQ`. On the internal timer they move the position and
nothing else, and libseq did that. On MIDI clock libseq had left the clock's own place where
it was, so the next clock went on from the old position. And a clock brought the ticks of the
sequence's new ppq, where the DLL brings those of the engine's clock, as its timer does.

One more correction came from the take's suite. The work on external sync (chapter 7) had written that a MIDI Stop
received while the start waits makes the playback "stop at once" after the Start. The script
of that time called `SeqIdle` every millisecond. Without that the playback runs, and a take
records, until the first `SeqIdle`, which ends it. The Stop is kept for `SeqIdle`, not for the
start.

The matrix has eleven states and 2,299 calls. libseq differs in 26, all on purpose. Time code
as the source and a start that still waits are not in it yet.

### 42. Song Position before Start (2026-11-28)

The list of things not yet asked had four entries. Two were quick. A take that punches into a
stream works on MIDI clock as on the timer. A take after a Song Position and Continue begins
at the Song Position.

Song Position and then Start was the surprise. The DLL sets Now to 0, counts its clocks from
0, and plays nothing: the streams stay where the Song Position put them. The note at tick 120
sounded when the clocks had counted up to 120. Without a Song Position during the wait, a
Start plays from 0 whatever Now was. So the Song Position moves the streams when it comes in,
and Start only resets the position. libseq had sent the Song Position's search-back output and
left the streams alone. Suite `syncpos`.

### 43. Asked from the callback (2026-11-28)

A start that still waits for its sync can only be reached from its own callback. The matrix
got a state for that: the callback makes the call the first time it is asked, and then gives
up.

The first run of libseq against it crashed. `SeqClose` from the callback destroys the
sequence the start is waiting with, and libseq went on using it. The DLL goes on with a
destroyed sequence too, and gets away with it; libseq now gives the start up.

Then the answers. For the DLL a waiting start is a running transport: `SeqExpired` is 0, and
the functions that are refused during a playback are refused. `SeqPlayStop` from the callback
ends the start, but the start call keeps asking the callback until that gives up. libseq had
treated the wait as "not playing yet". Suite `waiting`.

### 44. Time code in the matrix, and ten open lines (2026-11-28)

Two more states: a playback and a take that follow time code. 195 and 196 of 209 calls agree.
Ten calls do not, the same ten in both: `SeqSetNow`, `SeqRewind`, `SeqSetPPQ`, six that change
the tempo map, and `SeqSetFrameOfs`.

They have one thing in common. libseq works out where the playback stands from the code's
time, at every run. After `SeqSetNow` it jumps back to the code's place. After a tempo change
it stands still, because the code's time now belongs to an earlier tick. The DLL does neither:
it goes on from the new position, at the new tempo, and a new frame offset changes nothing
once the playback runs. That looks like an engine in which the code, after the lock, only
tells the clock how much time has passed. Chapter 32 saw the same from another side: on time
code the ticks are the ones the code brings.

That is a guess until scripts say so, and making libseq work that way touches the timing
that chapters 12 and 17 matched to the millisecond. So the ten are listed as open, in the
matrix and in the API document, and are the next piece of work.

The matrix has fourteen states and 2,926 calls. libseq differs in 56 sections: 36 on purpose,
20 open.

### 45. The clock on time code (2026-11-28)

The ten open calls had a guess behind them: after the lock the code only tells the clock how
much time has passed. The guess was tested by watching, not by more scripts of the old kind.
The clock's two accumulators were known from chapter 26: T, the time that has run, and U, the
time of the tick to be counted next. A script read both after every timer run of a playback on
time code.

The numbers were plain. At the lock U is the time of the start position, by the tempo map, and
T is the code's time since the SMPTE offset. T is the smaller one: the start lies up to a MIDI
beat ahead of the code. Then every quarter frame sets T to the code's time, 1,000,000 units a
quarter frame at 30 fps and 1,200,000 at 25, whatever the timer does. U does not move until T
has come to it. From there a run counts ticks while U is not above T, as it always does, and
each tick does its work.

So there is no second machine for time code. It is the same clock, and only its time comes
from somewhere else. That explains all ten calls at once. `SeqSetNow` and `SeqRewind` move the
position and leave T and U alone, so the ticks go on from the new place. A new tempo changes
the length of a tick, so U grows by other steps. `SeqSetPPQ` rescales Now and nothing else.
`SeqSetFrameOfs` does nothing, because the offset was used once, at the lock.

One detail took a second look. With 30 fps code a run takes one or two quarter frames, and
the ticks of a run did not fit the code's time at that run. They fit T plus one timer period:
the timer adds its 10 ms first and counts, and the quarter frames are taken after. That is
why the old rule for the position ("the run's first quarter frame, rounded") had worked. It
described the same moment from the other side.

libseq had a second machine. It worked the position out from the code at every run. It is
gone: the clock got a time that can be moved (`TickClock::shift`), a quarter frame moves it,
and the ticks do the rest. All suites still pass, the four on time code among them, and the
twenty open sections of the matrix agree. The tempo ratio turned out not to count on time
code, which libseq had wrong while the clock ran on without code. The suite `codemove` holds
the moves. 36 exceptions are left in the matrix, all on purpose.

### 46. The flywheel has no brake (2026-11-28)

A probe for chapter 45 let the code stop and waited, to watch the clock run on. It ran on, and
so did the playback: notes went on playing 600 ms after the last quarter frame, 100 ms past
the half second of `FlywheelAmount`. libseq had stopped. A longer wait showed the same after
3.6 s.

The difference between this script and every suite before it was one word. The suites wait
with `idle`, which calls `SeqIdle` every millisecond, as a program's message loop does. This
script waited with `sleep`. With `SeqIdle` back, the playback stopped where it always had. A
single `SeqIdle` 1.5 s after the code's end stopped it then.

So the engine does not stop a playback whose code is gone. At the run where the clock has run
on by more than `FlywheelAmount` it notes that, and the next `SeqIdle` ends the playback. A
jump in the code is the same: the end is noted at the 24th quarter frame after the jump, and
until `SeqIdle` comes the playback goes on with the code as if nothing had happened. Chapter
25 had found this for the end of a song, chapter 38 for a take, chapter 39 for a MIDI Stop
during the wait. It is one rule: nothing but `SeqIdle` and the stop calls ends a playback.

In libseq the two places that ended the playback now leave a note for `SeqIdle`, the same
note a MIDI Stop during the wait leaves. Suite `codeend`: the code stops, or jumps, with and
without `SeqIdle`, and after `SeqSetNow`.

### 47. What else the words showed (2026-11-28)

The scripts of chapters 45 and 46 read more words than T and U. A snapshot around one timer
run of a playback on time code listed every byte a quarter frame changes, and those were read
too, while the code stopped, paused, jumped, ran slow and ran fast. Four things showed that
nobody had asked about.

The engine keeps an SMPTE offset and a frame rate of its own: the ones set last, in whatever
sequence. A new sequence played after one with an offset starts at the right place and late
by that offset. The engine measures the code's speed during the chase, over 128 timer runs,
and lets the timer move the clock by that much instead of its period. It counts quarter
frames against the times they arrive, and after a gap it moves the count on by whole groups.
And a playback on 25 fps code that follows one on 30 fps code locks 80 ms early, for a reason
not found.

The second suite of chapter 45 met two of these before they had a name. Its sections were
playbacks in a row, and a section played nothing because the one before it had set an offset.
Another started 30 ticks early because the one before it had run at 30 fps. The suite now
sets the offset back and plays its 30 fps section last. That keeps it a suite about moves; it
does not make the two things go away.

None of the four is in libseq yet. They are in the API document's open list, and the words
are in `state/clock-101.md`, as seen and without suites. They were found by accident, in
scripts made for something else, and a suite answers only the question it asks (chapter 21).
So the question log has a new
entry, C10, for the developer to decide: whether to work these out one by one with scripts,
or to read how the engine takes a quarter frame.

### 48. The first reading (2026-11-28)

The developer approved C10, and for the first time code was read: a few hundred instructions,
the routines that take a quarter frame, make the lock and set the clock's time. The words
that chapter 47 had named were the way in. A search for their addresses led straight to the
routines, and their names from watching made the reading short.

The engine does not decode time code the way libseq does, and not the way anyone here had
pictured it. It does not read the time off the labels as they pass. It reads one label, at
the lock, and from then on it counts: by its own clock, at every timer run, with code or
without. A quarter frame that arrives only corrects the count, by the difference between its
piece and the count, taken to the nearest of eight. The labels are checked against the count,
and the third wrong one in a row is a jump.

That one picture holds everything chapter 47 could only list. A gap moves the count by whole
groups because a piece fits every eighth place. The code's speed is measured because the
clock has to count at the code's pace between quarter frames. `SyncAllowRateTweak` turns that
off; the earlier tries had looked for the option's effect in the playback's speed, where it
has none. The offset and the rate are the
engine's own because the lock uses its copies. The lock that came early has the plainest
cause of all: a new wait keeps most of the decoder, and the old code's tail was still
coming in. And the limit of "4096 quarter notes" from chapter 12 is a Song Position that
must fit its 14 bits.

The early lock was the first test of the reading, and the first guess about it was wrong. The
guess was that the old code only had to end at the end of a group. Two scripts said no. The
description then gave the real condition: labels refused for their rate leave a counter at
0, 1 or 2 by turns. That made a prediction nobody could have got from watching: one group
more of old code, and the lock comes late instead of early; two more, and it is on time. The
DLL did exactly that.

It also shows why scripts had gone so far and no further. For code without gaps, at its own
speed, one playback at a time, a count that runs with the clock and a time read off the
labels are the same thing. Every suite was of that kind.

Nothing was copied. The description is in `ttsseq-api.md`, in plain words and marked
`[code]`, and none of it counts as known until a suite on the DLL shows it. libseq will be
rebuilt to it one finding at a time.

### 49. Rebuilt in an afternoon (2026-11-28)

libseq's decoder for time code was the oldest piece of guesswork in it: groups of two frames,
a rule for groups that break, a rule for when the chase ends, all found by sending the DLL
broken code in many ways (chapter 17). It was taken out and the engine's own way was written in
from the description of chapter 48: a count that runs with the clock, a correction by the
piece, labels checked against the count, the lock from one label.

The first build passed every suite. The broken groups, the lock to the millisecond, the
chase, the takes on time code: all of it came out of a description a tenth as long as the
rules it replaced. That is the best evidence so far that the description is right, since
none of those suites was written with it in mind.

Then the suite that was: `codegap`. A pause of 50 ms moves the count one group on, and three
labels later `SeqIdle` ends the playback, because the labels no longer fit. A quarter frame
left out changes nothing, because the count had run on by itself. Old code at another rate
makes the next lock early, late or on time, by turns. libseq and the DLL agreed on all nine
sections at the first comparison.

One sentence of chapter 48's description was wrong and is corrected: a start does clear the
counter of groups. It was the old code's tail, heard again after the new start, that left
the counter where it stood.

### 50. The rate and the offset are the engine's (2026-11-28)

The lock tests the code's rate against a rate the engine keeps, and counts the clock's time
from an offset the engine keeps: the ones set last, in whatever sequence, by `SeqSetFPS`,
`SeqSetFrameOfs` or a Cakewalk load. The start position comes from the sequence's own
offset. With one sequence the two are the same, which is all any probe before chapter 47 had
tried.

In libseq the two setters now go through the engine, which keeps its copies, and a load sets
them. Suite `codereg`: a new sequence after one with an offset starts in the right place and
a second late; an offset or a rate set on another sequence counts; after a load the code of
the old rate is refused. One trap on the way: a load also sets the clock source to the file's,
so the first version of that section played on the timer and showed nothing.

### 51. The option that did nothing (2026-11-28)

`SyncAllowRateTweak` had been in the table of options since chapter 8 with "no visible
effect". It has one, and the reading said where to look. Between two quarter frames the timer
moves the clock. With the option on, it moves it by what the code moved per run when the
engine last measured: after the clock has run 128 parts by itself and the corrections add up
to 8 or more, the part is measured again, between half and twice the timer's period. With
the option off the timer adds its period.

For code at its own speed that is the same thing. For code at 0.75 times its speed an event
that falls between two quarter frames comes a run later with the option on. That is all, and
it is why the tries of chapter 12 saw nothing: they looked at the playback's speed, which
follows the code either way.

Two suites with the same playbacks, `codespeed` and `codespeed0`, differ only in the option.
The DLL's two recordings differ in 120 message times, and libseq gives each. Their last
playback shows one more thing the reading had said: the measured part outlives a stop, until
`SeqSetSrcClock` sets it again.

### 52. The limit, to the frame (2026-11-28)

Chapter 12 had found that code far past the offset is not locked to, somewhere near 4096
quarter notes, and question C9 had asked where exactly. The lock, as read, refuses a label
when the start it leads to has a Song Position above 16383. That gave the place to the frame:
at 100 bpm the start for code from 00:40:55:07 is tick 491490, Song Position 16383, and for
code from two frames later it would be 16384. Suite `codelimit` sends both. The DLL locks to
the first, sending `F2 7F 7F`, and never to the second. C9 is closed.

### 53. A file that was 7 bytes too long (2026-11-28)

The suite for the next step saved a sequence that a script had made, and libseq's file came
out 7 bytes longer than the DLL's. It had a name chunk for a stream that never got a name.
Every file suite before had saved songs that were loaded first, whose tracks all have names.

A probe with four streams settled it. A stream has no name until `SeqSetStreamName` gives it
one. An empty name takes the name away again, and the call returns 0. Only a stream with a
name gets the chunk. Suite `nameless`.

### 54. A ratio nobody hears (2026-11-28)

The routine that gives the clock its tempo ratio begins with a test: with MIDI sync or time
code as the clock source it returns at once. That was read on the way to the measured speed,
and it made a prediction that reaches past time code. Select a ratio while an external source
is set, go back to the internal clock, and the playback runs at the old ratio, though the
sequence says otherwise.

The DLL does that, and two more things that go through the same routine. The ports' closing
and opening, which set the ratio to 1.0, leave it alone under an external source. And a load
sets the clock source to the file's first and selects the file's ratio after, so whether the
ratio reaches the clock depends on the file's source, not on the one selected before. A file
saved under time code showed the last part, and one more thing: the file carries the clock
source, which libseq had not written. Suite `ratiosrc`.

### 55. Two numbers left out (2026-11-28)

Drop frame code leaves two frame numbers out at the start of most minutes, so that 30
numbers a second keep step with 29.97 frames. An engine that counts quarter frames has to
know that, or every such minute looks like a jump of two frames. The routine that makes a
frame number of a label was read: for drop frame it counts 17982 frames for each ten minutes
and takes two off for every minute begun after the first. And a quarter frame is a 999th
longer.

Chapter 12 had tried drop frame at 00:10:00:00 and found "600 s, as at 30 fps". That was
true and no help: at a whole ten minutes the two ways of counting agree. Suite `codedrop`
goes over 00:01:00:02 instead. The DLL notes nothing there, and libseq, with the conversion
written from the description, agrees. Without it libseq would have ended the playback at
every minute.

### 56. At ticks, not at runs, and C10 closed (2026-11-28)

One sentence of the description had been written too quickly: "at every timer run the count
catches up". The engine hangs that work on its clock's ticks. At 100 bpm a tick lasts 5 ms
and every run of 10 ms counts two, so nothing could tell the difference. At 30 bpm a tick
lasts 16.7 ms, some runs count none, and the DLL's start call came back 10 ms later than
libseq's. At the lock the clock's two times are both set to the code's time, so its ticks run
through the chase, and the chase ends at the first tick after the count has come far enough.
libseq now does the same. Suite `codeslow`, at 30 and 20 bpm.

That was the last point of C10. In one day the question went from proposed to closed: a few
hundred instructions read, one description, eight suites written from it, and a decoder
rebuilt that passed every older suite at its first build. What the reading gave that scripts
had not was the shape of the thing. Scripts had found a dozen rules, each true where it was
found. The reading showed they were one mechanism, and a mechanism makes predictions: the
lock a group late, the ratio nobody hears, the limit to the frame. Each was then put to the
DLL, and the DLL stayed the judge. The listings are deleted. What is left of them is the
description, in plain words, and the suites.

### 57. SeqIdle, read whole (2026-11-28)

`SeqIdle` had given up its duties one accident at a time: the end of a playback, the sysex
events, the string events, the metronome, the take, the MIDI Stop, the lost time code.
Question C2 asked for the whole list, and after C10 the developer approved reading it. The
function is short.

Most of it was known. Two things were not. What waits for `SeqIdle` is kept in two rings, not
one: the numbers of sysex banks here, the copies of string events there, the banks sent
first. And at its end `SeqIdle` looks at the standby sequence. `SeqSetStandbySeq` had been in
the tables since the first trace as "kept; no effect found", because Cakewalk always passes
0. When a playback has ended by itself and a standby sequence is set, `SeqIdle` makes it the
playing sequence, rewinds it, starts it, and returns 2. A play list, in four calls.

Both were put to the DLL. Two sysex events and 63 string events waited together and all went
out (suite `idlerings`). And a second sequence, whose Now stood at 40, began from its start
10 ms after the first one's last note ended (suite `standby`). C2 is closed, and half of C5
with it.

### 58. Manual and auto, the same to the engine (2026-11-28)

MIDI thru has three modes in Cakewalk's dialog: none, manual, auto. The engine keeps the mode
as sequence parameter 7, and no probe had ever found a difference between 1 and 2: both echo
everything. Scripts cannot close such a question. "No difference found" may only mean the
right state was never tried. That is what question C6 was for.

The reading was short. The engine's copy of the mode is read at two places, both where input
is echoed, and both only ask whether it is 0. There is nothing more to find. Manual and auto
are the program's words: in Auto, Cakewalk gives the thru the settings of the track the
cursor is on, and the engine has no cursor.

A reading that says "nothing" still makes a prediction: values no program ever sets must
echo as well. The DLL was given 3, 127 and 255, and it echoed each as it does 1 and 2 (suite
`thrumode`). libseq already tested the mode against 0, so no code changed. Beside the
question there was a mask of the sixteen input channels, tested before the echo and before
the take. All its bits are on, and nothing in 1.01 changes it.

With C2 and C6 closed, the working listings were deleted again.

### 59. The flag that looked useless (2026-11-28)

Sequence parameter 3 had a name, "Now jumped", and no use. The engine set it and, as far as
any probe could tell, never read it. The suite `param3` cleared it and tried everything it
could think of: the search-back, the sync output, saved files, thru, recording. Nothing came
out different. Question C5 asked what reads it.

One place does: where a position becomes the playback's. With the search-back on, the engine
sends it only when that position is not tick 0 and the flag is set, and then clears the flag.
That is what the flag is for. Stop a song and start it again where it stood, and nothing has
jumped: the instruments still hold their patches and controllers, and the engine does not
send them again.

The old suite could not see this, for a reason the reading also gave. Its songs had Song
Position on, and a start with Song Position on rounds Now down to a MIDI beat by calling
`SeqSetNow`, which sets the flag. So the flag the script had just cleared was set again
before the search-back looked. Three sentences in the documentation were true of those songs
and false of the engine: every start sets the flag, only the program clears it, clearing it
changes nothing.

The predictions went to the DLL first, in a scratch script: ten starts with the search-back
and Song Position on and off, the flag set and cleared. All ten came out as read. Then MIDI
sync, time code, takes and the auto-shuttle, and the two suites `searchflag` and `searchsync`.

Reading the flag's writers and its reader turned up more, each then shown on the DLL. The
streams' patch, volume and pan go out again at every wrap of the auto-shuttle, and the
search-back with them. And the wrap zeroes the controllers when the search-back is off.

### 60. Who rewinds (2026-11-28)

`SeqRewind` is one of the two functions that set the flag, so it was read with C5. It is ten
instructions long, and libseq had it wrong: "Now to 0". With auto-rewind on (parameter 24) it
goes to the rewind time instead, and to 0 only when Now is there already. Two calls in a row
go to the rewind time and then to the beginning.

The engine calls it at two places, the auto-shuttle's wrap and the start of the standby
sequence by `SeqIdle`. It does not call it when a playback ends. libseq had rewound there
since its first version: with auto-rewind on, Now went to the rewind time when the song was
over. That rule came from watching the programs, not the engine. On the DLL, Now stays at the
end, and after `SeqPlayStop` it stays where the playback was. Whoever rewinds there, it is
not `SeqIdle`.

One prediction was left to make. If the standby sequence is rewound by `SeqRewind`, then one
with auto-rewind on must start at its rewind time. On the DLL it did: the note at tick 0 did
not play (suite `rewind`).

### 61. A handle, not a number (2026-11-28)

The load and save callbacks get a word with code 3 that "is not the file". Its values in the
probes showed no pattern, so the suites mask it. Question C7 asked what it is.

It is a global memory handle. Before it calls the program for VARS, the engine allocates a
block of 38 bytes and passes its handle. A load has put the program's part of the chunk into
it: Cakewalk's From and Thru, its auto-save minutes, its punch settings. A save hands the
block over empty and writes VARS with what the program put there. That is why libseq's files
had zeros where Cakewalk's have From and Thru: "the engine does not keep them" was right, but
it does carry them.

A script could not have found this by looking at the number. It could show it once the
reading had said what to do with it. The probe got two commands that lock such a handle
inside a callback. A save whose callback wrote 01 to 26 into the block gave a file with those
bytes in VARS, at the places read. A load of that file gave them back, but for three offsets
that are not stored. And four bytes written to the file at code 3 landed before VARS, not
after it: the engine writes the chunk after the call (suite `varsblock`).

One more byte fell out of the same routine. Byte 37 of VARS was "1 in every file". It is 1
when MIDI thru is on.

### 62. Sixteen zeros (2026-11-28)

The programs call sixteen functions with arguments that are always 0. The probes had varied
them and seen nothing, and the documentation said "no effect found" sixteen times. Question
C3 asked the code: are they read at all?

Four are not. Twelve are, and behind most of them is a feature that the programs we traced
never use.

`SeqSeek` seeks like a file: from the start, from the cursor, from the end. `SeqHMSF2Frame`
can keep its answer from lying before the frame offset. `SeqMergeStreams` has two destroy
flags, one for each stream, and the programs set the first without knowing it: they pass a
sequence handle there, which is never 0. `SeqTempoCopy` and `SeqMeterCopy` can cut, and close
the gap. `SeqRecordCleanup` can split a take by channel into sixteen streams.
`SeqSendSysxBank` takes a progress callback that can stop the send. And the four file
functions work on memory when the file name is null: a save hands back a global memory
handle, a load reads from one.

Why had the probes seen nothing? Each time for a plain reason. The merge was tried with 1 and
5 in the third word, never with 0. The copy's double word was tried with 1, which is the
close-up without the cut. The last word of `SeqHMSF2Frame` was tried with a frame offset of
0. The words of the file functions are pointers and handles, and they only count when the
name is null. A script can vary a number. It does not guess that a number is a pointer.

One argument is read and still does nothing. `SeqReceiveSysxBank` takes a message to send
before it listens, a dump request. 1.01 sends it to port 0xFFFF, which no machine has. The
suite shows that nothing goes out.

Every use was written down as a prediction first and then put to the DLL, in seven suites.
All held. The suites turned up four more things on the way: `SeqGetStreamName` answers 0 for
a stream without a name, a sysex bank goes to its own port, a kept take's stream is not
muted afterwards, and a cut never takes the last entry of a map.

### 63. Result or leftover (2026-11-28)

A function on the 8086 returns in AX, or in DX and AX together. A function that returns
nothing leaves in them whatever it used them for last. From outside the two cases look the
same. The probes had sorted the functions into "word" and "double word" by looking at DX,
and for three functions we had already found that the "result" was an accident.

Question C4 asked this of every function at once, so it was not read by eye. A small tool
followed each exported function to each of its returns and noted which instruction had
written AX last, and which DX. Two moves side by side, a sign extension, a cleared DX: a
32-bit result. AX loaded and DX not touched since some arithmetic far above: a word, and DX
is a leftover. Only what the tool could not class was looked at.

Fifteen functions never touch DX at all. Nineteen that the table listed as double words
return a word. The four enumerations are the nicest case: they return 1, and their DX is
what the program's own callback returned last. The probe's callback returned 0, so the
table said "double word, 1".

Two errors went the other way. `SeqSetRecCount` and `SeqStepRecTerm` return the record
count in 32 bits. The takes in the probes had fewer than 65536 events, so DX was 0, and DX
was 0 before the call too.

And about twenty functions do not load a result at all. `SeqSeek` ends by storing the new
cursor, and the cursor is still in the registers when it returns. The sorts end when their
loop ends, and the loop's counter is the number of items. We had documented these as
"returns the cursor" and "returns the count". The values are right. That they are results
is our reading, not the code's. libseq keeps returning them, because a program could have
used them.

What can a suite show of this? Only the part where DX is not set: put a sentinel in DX,
call, look. The fifteen give the sentinel back, the enumerations give back the callback's
high word. For the others the log says plainly that the finding is from the code alone.

### 64. The crash that was a message box (2026-11-28)

Question C8 asked what the engine does with a handle it does not hold. The scripts knew two
answers, a crash and garbage, and neither says anything about the cases that happen to work.

The log named "the handle lookup that the functions share" as what may be read. The compiled
code has no such routine. Every function turns its handle into an address itself: multiply
the sequence number by the size of a place, add the address of a field; for a stream, take a
far pointer from the place's table and follow it. The same few instructions stand in about
350 places. The source will have had it once, as a macro or as plain indexing into an array,
and the compiler put it wherever it was used. An inline function would look the same, but
1.01's header names the linker that came with Microsoft C 6.0, and that compiler had no
inline functions (`ttsseq-api.md`, The tools that built it). So the reading became a search. A tool found each of those places in every exported function
and showed what comes around it, and only that was read.

The answer is short. No function tests a sequence handle. Of all the stream functions one
tests whether the stream is there, `SeqDestroyStream`. The sysex bank functions are the
careful ones: ten of fourteen test.

Three things came with it.

Handle 0 means something in a few functions. In `SeqEnumStreams` and `SeqEnumSysxBanks` it
means every sequence. A save of sequence 0 writes nothing and reports success.

A place begins with the Windows task that created the sequence. Windows 3.1 loaded the DLL
once for all programs, and here is where the engine remembers whose sequence is whose.
`SeqClose` destroys the caller's sequences, not all of them, and `SeqPlayStop` does nothing
for a program that does not own the playing sequence. The probe is one program, so every
script had seen "all".

And the ninth sequence. Chapter 24 says that the ninth `SeqCreateSeq` crashes the engine, and
libseq's header has said so since. The code says: a message box, "SeqCreateSeq(): out of
HSEQ's", and 0. The probe had not crashed. It had waited for someone to press OK, on a
display nobody looks at, until its time ran out. The recording script can now answer boxes,
and the DLL returns 0 as the code says. A load with all places taken does the same and leaves
file error 1.

Each answer was written down from the code before the DLL was asked, in two suites. All held.
What the suites cannot show is in the log as such: that a function does not test, because the
call would crash; the task, because there is one program; the text of the box, because the
recording sees only its title.

### 65. Seven more states, and a rule that was too clever (2026-11-29)

The state matrix had fourteen states and a list of six it lacked: the auto-shuttle, events
waiting for `SeqIdle`, a start waiting for time code, a count-in, a file callback, a sysex
receive. In four of them the engine is inside one of its own waiting loops, so the call has to
be made from the callback that the loop calls. The probe could do that, but a callback that
is called a thousand times made the call a thousand times, and a call that causes a callback
of the same kind called itself. It got a run-once form (`cbdo1`), and the file callback
became two states, load and save. Seven states, 1,463 calls, eleven minutes on the DLL.

libseq crashed in three of them: `SeqClose` from a load callback, and `SeqClose` or
`SeqDestroySeq` from a save callback. The DLL crashes there too, but libseq must not. It now
looks after every callback whether its sequence is still there.

The count-in state was wrong as a whole: 208 of its 209 sections differed, by 10 ms. The fixture
starts its count-in before the timer has run once, and there the DLL clicks at the first
tick. Fifteen probes with waits of 0 to 30 ms before the start gave it away: clicks at the
runs of 10, 20 and 50 ms. That is the sync counter's rhythm, first tick, then four ticks,
then five each. The count-in's clicks had their own rules in libseq, built on the clock's
position, with the remark that 3,568 count-ins reproduce at the millisecond. They did. In
every one of them the position and the sync counter were in step. A playback from tick 7
puts them out of step, and there libseq's clicks came 10 or 20 ms late.

What the DLL does is simpler than the rules were. The start call sets the metronome to Now
and turns it on. The metronome clicks at the sync counter's MIDI Clocks, as it always does.
When the count-in is over the take begins, and the metronome is not touched. libseq's
count-in lost half of its code, and 43 probes and every old suite agree. A rule that
reproduces thousands of cases can still describe the wrong machine.

One more thing was wrong before any of this. The matrix's load call is written with the
template macro `@load`, and inside a callback's commands the macro was not expanded. The
probe answered "? @load" and went on. So in the state `waitclock`, recorded two days ago,
the load had never been made, and both the DLL's output and libseq's said so in the same
words. The renderer expands it now, and the section was recorded again.

Of the 1,463 new sections libseq differed in 47. In 36 the DLL crashes or waits for ever.
Eleven were open and listed (chapters 66 to 70 close them): a message 2 that the event
procedure gets when a string event is copied, which nobody knew of; four calls during a
count-in or the auto-shuttle; where the timer's runs lie after a load; a bank created during
a save.

### 66. A message nobody had seen (2026-11-29)

The first of the eleven open sections was in the state "rings". `SeqGetEvtCopy` called the
event procedure with a message 2. Message 1 plays a string event, 3 frees it, 4 and 5 load
and save it. Message 2 had never come up in any trace or suite.

A program keeps its own data behind a string event, so a copy of the event needs a copy of
that data. Message 2 tells the procedure that a copy was made and hands it the copy. The DLL
sends it from four functions: `SeqGetEvtCopy`, `SeqCloneStream`, `SeqInsertRange` and
`SeqMergeStreams`, for every string event of a kind registered without flag 2, in the order
of the new stream. The procedure may answer 0, and then the copy is refused. What each
function does then is different, and none of it is tidy: a refused insert frees the copies
made before it twice when the destination had events, and the destination is gone without
its own string events freed. libseq does the same, since a program written for the DLL
counts on what it frees. Suite `eventcopy`.

### 67. A bank needs a number (2026-11-29)

The section in the state "savecb" said: a sysex bank created inside the save callback is not
reported as progress. It looked like a matter of when the banks are counted. It was a matter
of which banks are saved at all.

A save writes a bank only when its number is from 0 to 255. `SeqCreateSysxBank` gives a new
bank the number -1, and the program sets a number later. A bank without one is left out of
the file, with no word to the callback, though the percentages count it. libseq had written
every bank, with -1 cut to 255. The corpus could not show this: every bank in a file has a
number, or it would not be in the file.

The probes that followed found a second bank chunk. The old one holds a number below 64 on
port 0. Anything else goes into chunk 20, with a wider number and length and the port in
four bits. 1.01 writes it and reads it back. Suite `banksave`, 13 saved files compared byte
by byte.

### 68. The load that left the timer alone (2026-11-29)

1.01 starts its timer again at every Cakewalk load. Two sections disagreed: a load from a
count-in's callback, where libseq's clicks came 1 ms late, and a load during a playback with
a string event waiting, where Now was 5 ticks off. One cause was suspected for both.

It was one cause. The DLL starts the timer again only while the transport does not run. Loads
at an odd millisecond in seven states showed it in the time of the next playback's first
note. The test is not `SeqExpired`: a take that `SeqPlayStop` has stopped is not expired, and
there the load does start the timer. The byte that counts the timer's starts settled the
two states that no playback can show, a start that waits for MIDI Start or for time code.
Suite `loadtimer`.

### 69. Counting in, counting down (2026-11-29)

Three sections were calls from the callback of a count-in: `SeqSetNow`, `SeqPlayStop`, and
auto-stop turned on.

The first and the third were quick. `SeqSetNow` moves Now and the count-in goes on; the take
begins at the new Now with the streams where the start had put them. The auto-stop is read
when the take plays, not when it is started. On the way a small thing fell out: past its
auto-stop time a playback does not follow the tempo map (suite `stoptempo`).

`SeqPlayStop` was not quick. The DLL sends the stop output and then counts in to the end as
if nothing had happened. After that the position runs, the metronome clicks, and nothing
plays, for as long as one waits. The functions see a stopped take; only `SeqPlayStart` gets
out. libseq got a second word for it: `playing()` is what the functions see, `running()` is
what the timer does.

That reproduced every probe made from a freshly loaded DLL. The suite, thirty sections in
one process, did not agree: after a take that had ended at its stop time, the stopped
count-in ended one timer run sooner in the DLL. After another kind of section it ended one
run later. Nothing visible from outside said why, so the data segment was read at every
millisecond. A word at 01E2 counts the count-in's ticks down. Each step of the position takes
its length off, and the step that was pending when the count-in began takes its whole
length, however little of it was left. The stop adds what had gone by of that step, so
those ticks count twice. Five values were seen, 0, +1, -1, -2 and -3, and one rule gives all
five. The beats left that the callback gets are that countdown in whole beats, which is
simpler than the rule libseq had and gives the same numbers.

The watch found one more thing that no suite had caught. A start begins with a tick in
place. A timer start right after it does not add a second tick at once, as libseq did. It
only shows when a start, a stop and `SeqSetPlayingSeq` come within one millisecond, which a
suite of many sections does by itself. Suite `countcalls`.

### 70. Parameters that are read while it plays (2026-11-29)

The last two sections were in the auto-shuttle. Setting the stop time to 1 made the DLL play
the note at tick 0 over and over. `SeqSetPPQ` left Now where libseq did not expect it.

libseq noted the auto-stop and shuttle parameters at the start of a playback. The DLL reads
them at every step. Twenty-six probes set them during playbacks and started playbacks with
odd settings. At a step at or past the stop time the playback wraps or stops, by the flags
as they are then. The wrap is the engine's own `SeqRewind`, which goes to the rewind time,
or to 0 when Now is there already. That explains the stop time of 1: from the rewind time
the next step is past the stop again, Now is the rewind time, and the rewind goes to 0.
There the note at tick 0 plays, and the next step wraps once more.

Three things in libseq were wrong apart from the reading. It wrapped at the end of the song
when auto-stop was off; the DLL never wraps without auto-stop. It did not loop when the
start lay past the stop time. And `SeqSetPPQ` did not rescale the rewind time and the stop
time, which was the second section. Two more suites show that none of this happens on MIDI
clock or on time code. Suites `shuttlelive`, `autoclock`, `autocode`.

With that the state matrix has no open section. Of 4,389 calls in 21 states libseq differs
in 72, and in each of those the DLL crashes, waits for ever, or goes on with something that
was destroyed. The eleven sections took six steps and gave seven suites. Not one of them
was what its one-line description had said.

### 71. What "open" is, and an opening that fails (2026-11-29)

Question C1 asked what the engine keeps as its open state, and which functions test it.
Scripts had found a count, the closed ports, the timer and a tempo, each by accident. The
code was read to see whether the list was complete. It was. The open state is a count of
openings, a flag for the first opening, a flag that says the engine is up, the numbers of
open output and input ports, the engine's own copy of the output count, and the timer's flag
and gate. Only `SeqOpen`, `SeqClose` and the DLL's exit routine read the count. All short
messages go out through one routine and all sysex through another, and each refuses a port
that is not open. Nothing in libseq changed.

The reading showed one thing no script had tried: an opening can fail. A device that cannot
be opened brings up a message box, then the dialog "Select MIDI Devices". When that is given
up, `SeqOpen` returns 0 and the opening is not counted. libseq could not refuse an opening.
Now the platform's `opened` returns whether it worked, in C++, C and Swift, and
`Engine::open` returns false without counting. Suite `openfail`.

### 72. Every word of the data segment (2026-11-29)

S1 was the last open question: which state does each function read, and which does it
change? The fear behind it was the behaviour nobody had thought to ask about.

Three things were joined. The code gave, for every routine, the fixed addresses it reads and
writes, and the exported functions that lead to it. Only addresses and names were kept. The
whole data segment was read in each of the 21 states of the matrix. And all suites ran under
watch once more, 136 of them, to see which bytes each call changes.

The result is `state/access-101.md`: 284 words outside the sequences, and the fields of a
sequence. 114 words differ between states of the matrix, so every function is called with
them at another value. 120 more are changed by calls in the suites. 50 are varied by
nothing. Each of those was read. Sixteen are halves that are never needed, such as the upper
half of an event count that stays below 65,536. Thirteen are dead: written and never read,
or read with nothing that could set them. Thirteen are fixed entries or parts of tables.
Eight live only inside one call, or only between the timer and the input routine. None is
state that a function could meet and that no suite has varied.

So the table found no hidden state. It found two other things, in the next chapter.

### 73. A start on the beat, and a message that cannot arrive (2026-11-29)

One of the words nothing varied belongs to time code. It says whether the frame of the label
at the lock is odd. Every suite had code that begins at an even frame. A probe with code from
frame 1 agreed with libseq. A probe from frame 51 did not: the DLL played a note that libseq
left out.

The odd frame was not the cause. With that label the target of the chase fell exactly on a
MIDI beat, for the first time in any probe. The start position after a lock was known as
"one MIDI beat past the target, rounded down". The DLL starts at the first MIDI beat at or
after the target, and a target on a beat starts there. libseq started one beat late and
skipped what lay between. The time of the target must be taken exactly for this, so libseq
now computes it in whole numbers. Suite `codebeat`.

The other word says "a Full Frame message has come". The input routine has a path for the
time code Full Frame message: a start that waits would lock at its time with the next
quarter frame. Probes sent the message and nothing happened. The code says why. The driver
delivers sysex only during `SeqReceiveSysxBank`. The engine then feeds the bytes of a
universal message to the input routine one by one, and the F0 arrives as a byte of a port
that does not exist. The routine never sees the message begin. The path is there, and
nothing can reach it. libseq ignores the message, as it did.

### 74. The list of things not asked (2026-11-29)

Four cases had been written down over the weeks as "not asked". Each got its probes.

A take on time code whose code stops or jumps goes on by the timer and goes on recording,
until `SeqRecordStop` or the `SeqIdle` that notes the end. libseq did that. Suite `takelost`.

The standby sequence under an external clock source. A playback on MIDI clock or on time code
never ends by itself, so the standby sequence starts only after a MIDI Stop, or when the code
is lost. Its start waits for a Start, or for the code, inside `SeqIdle`. libseq did that too.
Suites `standbysync`, `standbycode`.

One probe for the standby sequence had a second MIDI Start in it, by accident of how its
input was written. The DLL stopped counting clocks at that Start. Now stood still and a note
stayed on for as long as the playback lasted. A Start or a Continue during a playback on MIDI
clock makes the engine deaf to the clocks until a stop. libseq had ignored the message and
played on. Suite `syncstart`.

A take on time code sends at the lock what a playback sends, the search-back too. libseq did
that. Suite `takesearch`. A first probe had seemed to show otherwise. Its sections ended a
take with `SeqPlayStop` and destroyed the sequence, and every section after that began with
the DLL still holding the stopped take.

A MIDI file load leaves the engine's frame rate, its offset and the clock source alone. libseq
did that. Suite `midireg`.

The last one opened a door. The probe needed a MIDI file with an SMPTE offset in it, which the
engine never writes, so one was made by hand. The DLL passes over the offset. But 48 more
hand-made files showed that libseq's reader, which was built from files the engine itself had
written, reads other programs' files differently in many places. That is the next piece of
work (`code-reading.md`, C11).

### 75. Other programs' MIDI files (2026-11-29)

The engine's MIDI reader had been rebuilt from the files the engine writes. About 130 files
made by hand, each loaded on the DLL and in libseq and saved again, showed how little that
covered. Text in the first track came out as markers. A note in the first track cost the last
track. A format 0 file gave a stream without a name. A sequence number, written as the MIDI
file standard says, turned the rest of the file into nonsense.

Probes found most of the rules. They could not show that none was left, because what the
reader does with one odd event depends on every detail of how it reads. So the developer
approved reading it (C11): two routines and four small helpers.

The reader is simple, and that explains everything. It does not know how long a track is: it
reads events until an End of Track and expects the next chunk there. It reads the length of a
meta event as one byte. It takes the events it knows with the size they usually have, without
looking at the length: a tempo is three bytes, a meter four, a sequence number two bytes with
no length byte at all. Every track's events go into the stream with the track's number, and
the first two tracks have the same number, unless the first one left events behind. And an
event it does not know is offered to the program's event procedures, which nobody had seen
because no suite had registered one before loading a MIDI file.

Eighteen things the reading said were tried on the DLL with new files before any code was
changed. All held. Then libseq's reader was written again, as the description says, byte for
byte. It gives the DLL's result for every file, also for those that are read out of step:
the nonsense is the same nonsense. The standard allows a sequence number and long texts, so
some of those files are valid, and a program that used 1.01 saw exactly this.

Three small things fell out on the way, each with its suite: a marker name of more than 127
characters becomes empty; a save writes nothing for a string event whose kind is not
registered; and a stream without a channel sends its patch on the channel in the low bits of
its first event's status, whatever that event is. Suites `midiother`, `midisizes`,
`midikinds`, `markername`, `nokind`, `firstchan`.

### 76. Released again (2026-11-29)

Release 1.1.0 was withdrawn on 2026-11-27 with four known gaps and no way to say how many more
there were. The exit agreed for releasing it again had four parts, and each is done.

The open state of the engine was read and found complete (chapter 71). The state matrix grew
from seven states to 21, and libseq answers as the DLL does in every one of its 4,389 calls in
which the DLL does not crash (chapters 65 to 70). Every word of state that the DLL's code names
has a suite or a state that varies it, or a reason why nothing can (chapter 72). And the cases
written down as "not asked" were asked (chapter 74).

What the work between the two releases found, counted roughly: the clock that everything
hangs on; the player that reads its streams as it goes; the metronome as a machine of its own;
the take's own clock; time code followed as the engine follows it; a dozen arguments that the
programs pass as zero and that do something; the result widths; what `SeqIdle` does; the
handles; and a MIDI reader that was right only for the engine's own files. 63 suites became
148. Almost none of it would have been found by running the programs, and about half of it
was found by a probe made for something else.

That last point is the honest limit of this release. libseq reproduces 1.01 in all tested
cases, and the tests are now wide. It does not say that nothing is left. What it does say is
where to look when something turns up: a suite to write, a place in `ttsseq-api.md` for the
rule, and a patch release.

## In this folder

| File | Content |
|---|---|
| `installation-media.md` | Step 1: the files on the installation disk, the API by group, the `.WRK` format |
| `alternatives.md` | Step 2: the questions left after step 1 and how running the program answered them |
| `code-reading.md` | Step 21: the protocol for watching the DLL run and for reading its code, and the log of the questions asked that way |
| `state/` | Step 24: what each function changes in the DLL's data segment, from the suites run under watch. Step 26: the clock's state there, byte by byte. Step 30: the metronome's words. Chapter 72: who reads and writes which word (`access-101.md`, full lists in `access-101.tsv`) |
| `ttsseq-api.md` | Everything known about the engine's interface and behaviour, with the source of each statement |
| `api-catalogue.md` | Every export of the three versions with its ordinal and argument size |
| `signatures.md` | Call layouts and result types, as the oracle scripts use them |
| `exports/` | The export tables, compared side by side, and the measured argument sizes |
| `traces/` | Summaries of the program traces (which functions, how often, sample arguments) |
| `params/` | Parameter read-backs per version: which file byte sets which engine parameter |
| `static/` | Step 1: the NE headers and the resolved imports of the files on the disk |
| `devices/` | `SeqConfigMidi`'s dialog per version, and what each way of working it changed |
| `first-calls/` | The first probe script and its output on each version |

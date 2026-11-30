# Watching and reading TTSSEQ.DLL: protocol and question log

Agreed on 2026-11-27. Until then the rule was observation only, and nothing was disassembled or
decompiled (`README.md`, steps 1 to 20). This document says what is allowed since, and it logs
every question for which the DLL was watched from inside or its code was read. "The developer"
below is whoever is responsible for the work at hand: the maintainer, or a contributor who
follows this protocol.

## Principle

libseq reproduces `TTSSEQ.DLL` from observation: its installation disks, the programs that use
it, and calls into the DLL from scripts. That stays the method.

Observation has a limit. It answers the questions we think of asking, and it cannot show that
nothing is left. A first release 1.1.0 passed every suite and still missed behaviours of 1.01,
because no suite had put the engine into the states that show them (`README.md`, step 20).

So from 2026-11-27 there are two more ways to ask. The DLL may be watched from outside while it
runs, which is still observation. And its code may be read, under the rules below, for specific
questions that observation cannot settle. The code is not read as a whole.

## Three levels

A question goes to the lowest level that can answer it.

1. **Probe scripts.** Calls into the DLL from a script, with what it returns and the MIDI it
   sends recorded as an oracle suite. This is how libseq has been built so far.
2. **Watching the DLL run.** The same scripts, with the environment recording what the DLL does
   inside, without turning its code into a listing:
   - **State snapshots**: the DLL's data before and after a call, compared. They show which state
     a function changes.
   - **Access records**: which of the DLL's data a call reads and writes. They show which state a
     function tests.
   - **Coverage**: which parts of the DLL's code the suites execute, as addresses, not as
     instructions. Code that never runs marks behaviour that no suite has tested yet.
   A record of the executed instructions as text would be a listing of the code. That belongs to
   level 3.
3. **Reading the code.** A disassembler or decompiler on the functions a question names. Only
   for what levels 1 and 2 leave open, for example a part of a function that never runs and whose
   trigger cannot be guessed.

Levels 1 and 2 are observation of the running program. Level 3 is decompilation, and the rules
below apply to it. What level 2 finds is marked `[watch]` in `ttsseq-api.md`, what level 3 finds
`[code]`.

### What exists of level 2

- **State snapshots: done** (2026-11-27). The probe's `watch on` copies the DLL's data segment
  before every call and prints the bytes the call changed; `snap` and `diff` do the same around
  anything else, such as a wait. `WATCH=1 mkoracles.sh VER` runs every suite that way, and
  `tools/ttsprobe/watch/survey.py` makes the table `state/changes-101.md` of it: per function,
  the bytes its calls changed. 68 of the 70 suites give the same output under watch as without;
  `punch` and `sync` depend on real time and shift.
- **Single bytes between timer runs** (2026-11-27). `peek OFFSET LEN` in a script that waits
  10 ms at a time shows what one timer run does to a byte. The clock's state was named this
  way: its tempo, ratio and ppq, its two time accumulators and three down-counters
  (`state/clock-101.md`). Each meaning was then checked from outside, by MIDI output that
  libseq has to reproduce.
- **Around single MIDI clocks** (2026-11-28). `snap`, a wait of 25 ms and `diff`, thirty times
  over, in a playback with one note: every byte the data segment changes in one MIDI clock.
  At a clock without a click only the clock's counters, the position and one more word
  changed, which is how the metronome's five words were found and how it is known that it has
  no others (`state/clock-101.md`, The metronome). The lengths of `peek` are decimal: `08`
  reads nothing.
- **Around waits with and without input** (2026-11-28). The same in a take, around waits of 10
  to 40 ms in which a scripted message did or did not arrive. Two words changed with a message
  and one of them with every tick: the take's time and its counter (`state/clock-101.md`). The
  counter had been in that table since 2026-11-27 as "what it is for is not known".
- **Limits of the snapshots.** They show the data segment only, not the memory blocks that hold
  the events. They show what a call changes, not what it reads. They cover the calls the suites
  make. And a byte that changes says where a state lives, not what it means: the meaning still
  comes from scripts.
- **The state matrix** (2026-11-27) asks the question of the state survey with scripts alone:
  every function, and every parameter, called once in each engine state we know, each call in
  a new probe process, under watch (`tools/ttsprobe/matrix`). It began with seven states and
  1,463 calls. On 2026-11-28 a take that `SeqPlayStop` has stopped and a take after
  `SeqRecordStop` were added, and then the states with an external clock source below. Where a state changes a function's answer, the
  function looks at that state. It covers the states we know and one call per function; it
  does not find a state nobody thought of.
- **What the matrix did not have** (2026-11-28). No state had MIDI sync or time code as the
  clock source: a start that waits for sync blocks every run, so that state was dropped when
  the matrix was built. It hid a whole case. A take with an external source was first tried
  on 2026-11-28 with two scripts of its own, and libseq did not do what the DLL does there. A
  state without a suite of its own is a state not asked about.
- **States on MIDI clock** (2026-11-28). The matrix now has two: a playback and a take that
  follow MIDI clock, a few clocks after Start. Their scripts name an input script with the
  Start and the clocks and run without `watch on`, since copying the data segment takes real
  time and shifts a run that waits on the watchdog.
- **States on time code and a waiting start** (2026-11-28). Three more: a playback and a take
  that follow time code, and a start that still waits for MIDI Start. In the last one the call
  is made from inside the start's callback, which then gives the wait up. That makes fourteen
  states and 2,926 calls.
- **Seven more states** (2026-11-29): a playback in the auto-shuttle after its first wrap; a
  playback with a string event waiting for `SeqIdle`; and five in which the call is made from
  inside a callback: a start that waits for time code, a count-in, a load, a save, a sysex
  receive. The probe got a run-once form of its callback commands for them (`cbdo1`). That
  makes 21 states and 4,389 calls. The DLL crashed or hung in 31 of the new 1,463; libseq had
  crashed in three of those too, where a file callback destroys the sequence being loaded or
  saved, and was fixed. One state was wrong as a whole in libseq, the count-in, which led to
  the finding that the count-in is the metronome (`ttsseq-api.md`, The count-in). Eleven
  sections were open. They were closed on the same day, each with a rule and a suite (story,
  chapters 66 to 70): a message the event procedure gets when a string event is copied; which
  sysex banks a save writes; when a load starts the timer; three calls from a count-in's
  callback; and the auto-stop and auto-shuttle parameters, which the DLL reads while it plays.
- **The count-in's countdown** (2026-11-29). A `SeqPlayStop` from a count-in's callback gave
  count-ins that ended one timer run sooner or later than libseq's, depending on what had
  played before. Probes from outside could not say why. The data segment was read at every
  millisecond of the count-in, and before and after the stop (`peek`, and `snap` and `diff`
  inside the callback): a word counts the count-in's ticks down, and the stop changes it by
  what has gone by of the pending step (`state/clock-101.md`; `ttsseq-api.md`, The count-in).
  The same watch showed that a timer start after a start that no run has followed counts no
  second tick at once.
- **The clock on time code** (2026-11-28). The matrix left ten calls open in each of the two
  states on time code. T and U were read after every run of playbacks on time code (`peek`
  between waits of 10 ms): the code sets the time that has run, and the ticks are counted as
  on the timer (`state/clock-101.md`, On time code). libseq's separate way of following the
  code went out, and the twenty sections agree. The scripts name an input script and need the
  watchdog, so `watch on` is off in them, but `peek` costs too little to shift a run.
- **More words on time code** (2026-11-28). `snap` and `diff` around single runs of such a
  playback listed every byte a quarter frame changes. Read after every run, with code that
  stopped, paused, jumped or ran at another speed, they showed four behaviours nobody had
  asked about (`ttsseq-api.md`, Open). They are written down as seen, without suites, and
  libseq does not have them yet. Question C10 below proposes how to go on.
- **Access records and coverage: not built yet.** Both need the DLL's code executed one
  instruction at a time, from outside, with only data addresses and code addresses kept.

## Rules

1. **A written question first.** Before any code is read, the question is entered in the log
   below, with the reason why levels 1 and 2 cannot answer it.
2. **Only the functions the question needs.** The log entry names the exported functions that
   may be read. Internal functions they call are read as far as the question requires, and the
   entry is updated to say which.
3. **Code produces a description, not an implementation.** What is read becomes a description
   of behaviour in plain language, in `ttsseq-api.md`, marked `[code]` like the existing marks
   `[probe]` and `[trace]`. No disassembly, no decompiled code and no transcribed code enters the
   repository or the project notes. Working listings stay on the machine that made them and are
   deleted when the question is closed.
4. **Every finding gets an oracle suite.** The code says what to test. The DLL's behaviour, as
   recorded by a suite, stays the proof. libseq is written from the description and the suite. A
   finding that no suite can show (for example, that an argument is never read) is recorded as
   `[code]` only, and says so.
5. **The weakness is stated.** A strict clean room has one party read the code and another write
   the new program. Here the same assistant does both. Rules 3 and 4 stand in for the separation.
   The repository's documentation says this openly.

## Procedure for one question

1. Log entry: number, question, why observation is not enough, functions to read.
2. The developer approves the entry (entries can be approved in groups).
3. Level 2 first, where it applies. Then reading, with a disassembler for 16-bit NE files, and
   Ghidra where its decompiler helps.
4. The description goes into `ttsseq-api.md` with `[code]`.
5. A suite is written and recorded on the DLL. If the DLL disagrees with the reading, the DLL
   wins and the reading is corrected.
6. libseq is changed, one commit per finding, with its suite.
7. The log entry is closed with the date, what was found, and the suite's name.

## Legal note

This is information, not legal advice. The EU software directive (2009/24/EC) lets a lawful user
observe, study and test how a program functions while running it (Article 5(3)); levels 1 and 2
rely on that. Its Article 6, which
Germany implements in its copyright law as well, allows decompilation without the rightholder's
permission when it is indispensable for the interoperability of an independently created
program. The conditions: the person holds a lawful copy; the information is not readily
available otherwise; the acts are confined to the parts needed; and the information is not used
for other purposes, not passed on beyond what interoperability needs, and not used to make a
program substantially similar in its expression. The rules above
follow that structure. Whether the conditions are met in a given case is for the developer to
judge, if needed with advice.

## Question log for 1.01

Status: `proposed` until the developer approves; then `open`, `closed`. A closed entry names the
level that answered it, what was found and the suite that shows it.

Until 2026-11-28 nothing had been read at level 3. On that day the developer approved C10, and
the routines it names were read: the first reading under this protocol. Every other finding is
from scripts (level 1) or from watching the data segment (level 2). C10 was closed the same
day, and the working listings were deleted. C2 and C6 were approved after it, read and closed
on the same day, and their working listings were deleted too. C5, C7 and C3 were approved for
reading on the same evening, read and closed that night, and their working listings were
deleted. C4 and C8 were approved after those, read and closed on 2026-11-28 as well, and their
working tools and listings were deleted. C1 was read and closed on 2026-11-29, and the state
survey S1 on the same day. C11, on the MIDI file reader, was approved, read and closed
on 2026-11-29 as well, and its working listing was deleted. No question is open.

### Level 1 first (no watching or reading needed yet)

These were listed as open, but a probe script can probably settle them. They come before any
reading.

| No. | Question | How |
|---|---|---|
| O1 | Do the enumerations (`SeqEnumStreams`, `SeqEnumSysxBanks`, `SeqEnumTempos`, `SeqEnumMeters`) use their callback's result, for example to stop early? | Closed 2026-11-27 at level 1: no. The result is not used, and each step reads the sequence as it is then (suite `enumcb`) |
| O2 | When the same key is held twice while recording, which note does a note-off end? | Closed 2026-11-27 at level 1: a key is never held twice. A second note-on ends the held note, the next note-off ends the new one (suite `repkey`) |
| O3 | Sysex events of a playback go out from `SeqIdle`, not from the timer. Does one that waits survive a stop, a new start, a `SeqClose`? In which order do several go out? | Closed 2026-11-27 at level 1: a ring of 64 event copies for sysex and string events, emptied by `SeqIdle` while a playback runs, kept through everything else (`ttsseq-api.md`, What waits for SeqIdle; suites `deferred`, `sysxport`) |
| O4 | Which functions send, or refuse, while the ports are closed, as far as scripts can try them one by one? | Closed 2026-11-27 at level 1, as far as scripts go: `SeqGetPortName`, `SeqSendSysxBank` and `SeqReceiveSysxBank` answer differently while closed; loads, stream parameters, playback and recording run and send nothing (suites `openclose`, `closed`). Whether other functions test the open state is C1 |

### For levels 2 and 3

Each entry starts at level 2. The column "Functions" bounds what may be read if level 3 is needed.

| No. | Question | Why observation is not enough | Functions | Status |
|---|---|---|---|---|
| C1 | What does the engine keep as its open state, and which functions test it? | We found the count and the closed ports by accident. A script can test functions one by one, but cannot show that the list is complete. Level 1 on 2026-11-27 (suite `openclose`) found the count, the ports, the timer and the 100 bpm after an opening, and left one thing without a rule: until the ports have opened for the first time, each `SeqOpen` gives the handles of existing sequences out again (their streams too), while the playing sequence, the thru settings and the notes stay; later openings do not. Level 2 on 2026-11-27 settled it: the first `SeqOpen` call ever clears the table of sequences (a flag byte in the data segment), and with a timer running before the first opening the sequences are also cleared at a timer run (`ttsseq-api.md`, Open and closed; suite `preopen`). The word that holds the count and the flags that change with the ports are known from the snapshots; which functions read them is still open | `SeqOpen`, `SeqClose`; then the functions that read the same variables | closed 2026-11-29 at level 3 (approved that day with the plan for the last steps). Read with a tool: every place in the code that names one of the words of the open state (the count, the flag of the first call, the two port counts and the engine's copy, the timer's flag and its gate), and the bytes of all code segments searched for the words' addresses as a second check. Read by eye: `SeqOpen`, `SeqClose` and the unload routine whole; the routine that opens everything and the one that shuts down; of the device opening only its calls and returns; the tests at the head of the two send routines, of `SeqGetPortName` and of the sysex receive routines; the entry of the timer's handler. Found (`ttsseq-api.md`, Open and closed, What the open state is): no exported function but `SeqOpen`, `SeqClose` and `SeqGetPortName` reads any of it. All output goes through two routines that refuse a port not below the number of open ports, which is why every function "works" while closed. So the list that suites `openclose`, `closed` and `preopen` had found by trying is complete, and nothing in libseq changed. One thing was new: an opening can fail, and then `SeqOpen` returns 0 and does not count. The prediction was put to the DLL and held (suite `openfail`), and libseq's platform can now refuse an opening. From the code alone: the timer's gate. The working tools and listings were deleted |
| C2 | What does `SeqIdle` do, in full? | We know three duties (the end of playback, sysex events, the play message of string events), each found by accident. Deferred work only shows when a script happens to trigger it. Also open: whether anything but `SeqIdle` empties the ring of waiting events, and what it holds when the DLL is loaded. Level 1 on 2026-11-28 found three more: the `SeqIdle` that ends a playback turns the metronome off when parameter 13 is set then, as `SeqPlayStop` does (suite `metrorun`); it ends a take whose playback has ended by itself (suite `takeidle`); and it ends a playback when a MIDI Stop came while the start was still waiting (suite `takeclk`). Level 2 on 2026-11-28 found one more: a playback on time code whose code has stopped or jumped is ended by `SeqIdle` and by nothing else; until `SeqIdle` is called it plays on (suite `codeend`) | `SeqIdle` | closed 2026-11-28 at level 3 (the developer approved the reading that day). `SeqIdle` was read whole, with the routine that takes a waiting sysex bank out. Its duties are listed in `ttsseq-api.md` (What waits for SeqIdle, `SeqIdle` in full). Two were new: what waits is kept in two rings, sysex banks and string events apart (suite `idlerings`), and the standby sequence, which `SeqIdle` starts when a playback has ended by itself, returning 2 (suite `standby`). The rest was known and has its suites: `ended`, `deferred`, `sysxport`, `metrorun`, `takeidle`, `takeclk`, `codeend` |
| C3 | Are the arguments with no effect found really unused? `SeqCreateStream` (last two words), `SeqTempoCopy` (the double word), `SeqMeterCopy` (the word before the flag), `SeqHMSF2Frame` (last word), `SeqSortMarkers` (the double word), `SeqMergeStreams` (the third word), `SeqRecordCleanup` (the third word), `SeqSeek` (the second word), and the zeros of `SeqOpen`, `SeqCreateSeq`, `SeqSendSysxBank`, `SeqReceiveSysxBank`, `SeqLoadMidiFile`, `SeqSaveMidiFile`, `SeqLoadCakewalkFile`, `SeqSaveCakewalkFile` | "No effect found" is all a script can say. An argument may matter only in a state we did not try | The 16 functions named, only as far as each argument is used | closed 2026-11-28 at level 3 (approved that day). Read: for each of the 16 functions, which of its stack arguments the body refers to, and then the places that use the arguments in question, with the internal routines they hand them to (the send of sysex bytes, the routine that opens and closes the file or the memory block, the split of a take by channel). Four are never read: both words of `SeqOpen` and of `SeqCreateSeq`, the last two of `SeqCreateStream`, the double word of `SeqSortMarkers`. Twelve have a use, listed in `ttsseq-api.md` (The arguments the programs pass as zero). Each use was put to the DLL as a prediction and held: suites `seekorigin`, `hmsfclamp`, `mergekeep`, `copycut`, `takesplit`, `sysxcalls`, `memfiles`. One of them does nothing in 1.01 although it is read: the message `SeqReceiveSysxBank` is to send first goes to a port that does not exist. The probe learned `gdump` and `gfree` for the memory blocks. Found beside the question, by the suites: `SeqGetStreamName` answers 0 for a stream without a name; `SeqSendSysxBank` sends to the bank's port; a kept take's stream is not muted afterwards; the last entry of a map is never cut. libseq had none of the twelve and was changed |
| C4 | Which functions return a value, and of which width? Where is a result only what a register happened to hold? | A script reads AX and DX after every call and cannot tell a result from a leftover. Three leftovers are known (`SeqGetTempo`, `SeqMeterIxByTick`, `SeqStepRecParams`) | The return paths of all exported functions | closed 2026-11-28 at level 3 (approved the same day). Read with a tool, not by eye: for every return of every exported function, which instruction wrote AX last and which wrote DX last. Only the returns the tool could not class were looked at as instructions. The answer is in `signatures.md` (What the code says about results) and `ttsseq-api.md` (What the functions return): every function sets AX; fifteen never touch DX; nineteen that the probes took for 32-bit results return a word with a leftover in DX; two that the probes took for words return 32 bits; about twenty have no value loaded for the return and give back what their last statement left. Suite `retwidth` shows the part a script can show, with a sentinel in DX. The rest is recorded as `[code]` only: a leftover that is always 0 cannot be told from a result. libseq's C header was corrected (seventeen results narrowed, two widened); no behaviour changed |
| C5 | What reads sequence parameter 3 ("Now jumped"), and what uses the standby sequence (`SeqSetStandbySeq`)? | Both are stored and read back; no effect on anything a script can see was found | `SeqSetStandbySeq`; the readers of both variables | closed 2026-11-28 at level 3 (the reading of parameter 3 was approved that day). The standby sequence was answered by the reading for C2: `SeqIdle` starts it when a playback has ended by itself (suite `standby`). Parameter 3: every place that reads or writes the sequence's flag bit was read, with the routines they are in as far as the flag goes: `SeqSetNow`, `SeqRewind`, the routine that rounds a start to a MIDI beat and sends the Song Position, the routine that makes a position the playback's (its end only), the calls of these in `SeqPlayStart`, `SeqRecordStart` and the timer's wrap, and the routine that zeroes the controllers. Found: the search-back reads the flag. It goes out only when the position is not 0 and Now has jumped, and with the search-back on the flag is cleared there (`ttsseq-api.md`, Sequences and parameters; Playback). Three statements from probes were wrong and are corrected: that every start sets the flag, that only the program clears it, and that clearing it changes nothing. Every prediction was put to the DLL and held (suites `searchflag`, `searchsync`). Found beside the question, each shown on the DLL: the streams' parameters and the search-back go out at every wrap of the auto-shuttle, and the controllers are zeroed there with the search-back off; `SeqRewind` goes to the rewind time with auto-rewind on; a playback's end does not rewind (suite `rewind`). libseq did all of these differently and was changed |
| C6 | What tells MIDI thru mode 1 (manual) from mode 2 (auto)? | Both echo everything in every probe | The input path, where it reads parameter 7 | closed 2026-11-28 at level 3 (approved that day, with C2). Read: every place that reads or writes the engine's copy of the six thru settings, and the two tests in the input path around them. Nothing tells them apart. The copy of the mode is read at two places and both only ask whether it is 0; so any other value means "on", and manual and auto are the program's to tell apart (`ttsseq-api.md`, MIDI thru). The prediction that values no program sets echo too was tried on the DLL and held (suite `thrumode`). Found beside the question: a mask of the sixteen input channels, tested before the echo and before the take, all on from the beginning and never changed in 1.01. libseq already did what the reading says, so no code changed. The working listings for C2 and C6 were deleted when this entry was closed |
| C7 | What is the word that comes with code 3 in the load and save callbacks? | Its values in the probes show no pattern | `SeqLoadCakewalkFile`, `SeqSaveCakewalkFile`, at the VARS chunk | closed 2026-11-28 at level 3 (approved that day). Read: the two calls with code 3 and what surrounds them, and the two routines that take the VARS chunk apart and put it together. The word is a global memory handle to a block of 38 bytes, the program's part of VARS: Cakewalk's From and Thru, its auto-save minutes, its punch settings and 17 bytes more. A load fills the block from the file before the call; a save hands it over empty, and writes VARS with what the callback put there, after the call (`ttsseq-api.md`, The file callbacks). The probe learned to lock such a handle inside a callback (`dumph`, `fillh`), and the DLL showed all of it: the layout byte for byte, the three offsets that are not stored, and four bytes written at code 3 that land before VARS (suite `varsblock`). Found beside the question: byte 37 of VARS says whether MIDI thru is on. libseq had no such block, wrote VARS before the call and wrote 1 at byte 37; it was changed (`Engine::programVars`, `LibSeqProgramVars`) |
| C8 | What does the engine do with a handle it does not hold: does any function check? Level 1 on 2026-11-27 answered it for one function: `SeqSetPlayingSeq` does not check, it stores the handle (suite `playingseq`) | Scripts see crashes and garbage, which says nothing about the cases that happen to work | The handle lookup that the functions share | closed 2026-11-28 at level 3 (approved the same day). The compiled code has no shared lookup routine: every function turns its handle into an address itself, with the same few instructions (in the source probably one macro or array expression, which the compiler expanded at each use). Read: those instructions in every exported function, found with a tool; the tests that come before or after them; `SeqCreateSeq`, `SeqDestroySeq`, `SeqDestroyStream` and `SeqClose` whole, because they give handles out and take them back; and the places that read the word which marks a sequence's place as taken. Found (`ttsseq-api.md`, Handles the engine does not hold): no function tests a sequence handle; of the stream functions only `SeqDestroyStream` tests; ten sysex bank functions test and four do not; a few functions give handle 0 a meaning (in `SeqEnumStreams` and `SeqEnumSysxBanks` it is every sequence); a place's first word is the Windows task that created the sequence, read only by `SeqClose`, `SeqPlayStop`, `SeqRecordStop` and the two enumerations; and with all 8 places taken `SeqCreateSeq` and the loads show a message box and return 0, where the notes had said the engine crashes. Suites `nohandle` and `ninthseq`: every answer was written down from the code first and the DLL gave it. From the code alone: which functions do not test (a call would crash), the task word (the probe is one program), the text of the box. libseq answers as 1.01 where 1.01 tests |
| C9 | Is the limit of MIDI Time Code after the offset exactly 4096 quarter notes, and where does it come from? | Scripts found a limit near that value; the exact rule needs many long runs | The time code path, at that comparison | closed 2026-11-28 at level 3, in the lock read for C10: the Song Position of the start must not be above 16383, the largest a Song Position can say (4096 quarter notes less one MIDI beat). Suite `codelimit` shows the last label taken and the first refused, two frames apart |
| C10 | How does the engine follow MIDI Time Code, in full: how it measures the code's speed, how it counts quarter frames against the times they arrive, which offset and rate it uses where, and what one playback leaves behind for the next? | Level 2 on 2026-11-28 answered the main question (the code sets the clock's time; `SeqIdle` alone ends the playback) and met four more behaviours by accident, each in a script made for something else (`ttsseq-api.md`, Open). The words were named, the rules behind them were not, and nothing said the list was complete | The MIDI input handler and the timer handler, as far as they take quarter frames; the wait for time code in `SeqPlayStart` and `SeqRecordStart`; `SeqSetFrameOfs`, `SeqSetFPS`. Read so far, of the internal routines these call: the one that takes a quarter frame; the catch-up of the count; the label's frame number; the lock; the setting of the rate, the offset, the chase's length and the flywheel; the beginning of a wait; the two routines that set the clock's time, with the measurement of the code's speed; the timer's check for the end of the chase and for lost code; the routines that set the timer's part from the ratio and the ppq, and the one behind `SeqSetSrcClock` that calls them. Of `SeqSetFPS`, `SeqSetFrameOfs`, `SeqPlayStart`, `SeqPlayStop`, `SeqRecordStart` and `SeqRecordStop`, only the calls into these. Not read: the two handlers themselves, the start once the chase ends, how the start position is found. The conversion of a drop frame label was read on 2026-11-28 | closed 2026-11-28 at level 3 (approved the same day). The description is in `ttsseq-api.md` (Timing, How the engine follows time code): the engine reads one label, at the lock, and then counts quarter frames by its own clock; a quarter frame corrects the count by its piece; labels are checked against the count; the code's speed is measured (`SyncAllowRateTweak`); the rate and the offset are the engine's own; a start keeps most of the decoder. Its first test was a prediction about the lock after old code of another rate, which the DLL confirmed. libseq's count, lock and chase were rebuilt to the description, and every suite recorded before still passed. Suites written from it: `codegap` (gaps; what a new start inherits), `codereg` (the engine's rate and offset), `codespeed` and `codespeed0` (the measured timer part), `codelimit` (C9), `ratiosrc` (no ratio reaches the clock under an external source), `codedrop` (drop frame), `codeslow` (the counting is done at ticks). Two things it turned up beside the question have their own suites: `nameless` and the clock source in a saved file. The working listings were deleted when the entry was closed |
| C11 | How does `SeqLoadMidiFile` read a file that the engine did not write: which meta events it takes in which track and with which sizes, what it does with channel messages in the first track, with formats 0 and 2, with the division, with tracks that do not end, and which file error it gives where? | Probes on 2026-11-29 with about 130 hand-made files found the rules listed in `ttsseq-api.md` (Open). They also showed that the reader takes some meta events with a fixed size, so a file that is valid but unusual is read out of step, and what comes out then depends on every detail of the reader. Probes can find such details one at a time, but cannot show that none is left | `SeqLoadMidiFile` and the routines it calls to read a track | closed 2026-11-29 at level 3 (approved that day). Read whole: `SeqLoadMidiFile`, the routine that reads a track, and their four small helpers (a byte, a variable-length number, the stream with a given number, the offer to the event kinds); of `SeqSetPPQ` its test. The description is in `ttsseq-api.md` (Reading MIDI files). The reader has no notion of a track's length, reads the length of a meta event as one byte, and takes seven kinds of meta event with a fixed size; the first two tracks share a stream; unknown meta events and sysex messages are offered to the event kinds' procedures. Eighteen predictions from the reading were put to the DLL with new files before libseq was changed, and all held. libseq's reader was written again from the description and gives the DLL's result for every one of about 150 hand-made files, also for those read out of step. Suites `midiother`, `midisizes`, `midikinds`. Found beside the question, each with a suite: a marker name of more than 127 characters is empty (`markername`); a save writes nothing for string events of unregistered kinds (`nokind`); a stream without a channel sends its patch on the channel in its first event's status (`firstchan`). Only a division of 0 is not copied: the DLL divides by it |

### The state survey (S1)

One question asked of every exported function: **which of the engine's states does it test,
and which does it change?** The result is a table, one row per function, that says in which
states each function must be tested. The suites are then extended until every row is covered.

The survey starts at level 2: state snapshots and access records for every call the suites make,
and coverage of the DLL's code by all suites together. Code is read (level 3) only where a part
of a function never runs and no script can be found that makes it run, and then only the tests
and assignments on that path, not the algorithms.

This addresses the real problem, the behaviours we did not know to ask about. It is one
question, but it touches all 158 functions, so it is wider than any other entry. C1 and C2 are
parts of it. C4 also touches every function, but only where it returns.

Status: closed 2026-11-29. The result is `state/access-101.md`, with the full lists in
`state/access-101.tsv`. It has one row for each word. `state/access-101-functions.tsv` has one
row for each function, as the question asked.

How it was done:

- Level 3, for every routine but the C runtime's: the fixed addresses of the data segment
  that its instructions read, test or write, and the exported functions from which calls
  lead to it. A tool collected these; only addresses, sizes and function names were kept.
  This is wider than the reading approved at first (paths that never run), and narrower in
  kind: no algorithm was read for it.
- Level 2: the whole data segment, read in each of the 21 states of the state matrix at the
  place where the matrix makes its calls; and all 136 suites run under watch
  (`state/changes-101.md` is the table of that run).
- Level 3 again, for the 50 words that neither the matrix nor a suite varies: the places that
  write and read each, to say what it is. For two words of the time code this led into the
  input routine's path for Full Frame messages and into the routine that takes messages from
  the driver.

What was found:

- 284 words outside the sequences. 114 differ between states of the matrix. 120 more are
  changed by calls in the suites. Of the other 50, none is state that a function can meet:
  halves that are never needed, dead words, fixed entries and parts of tables, and words that
  live inside one call or between the timer and the input routine.
- The fields of a sequence that the code names: all varied, but for the offset halves of
  pointers and the upper half of the number of markers.
- The start position after a time code lock is the first MIDI beat at or after the target
  [probe]. libseq started a beat late when the target fell on a beat. Suite `codebeat`.
- A time code Full Frame message cannot reach the path the engine has for it [code, watch;
  no suite, since nothing can be seen]. `ttsseq-api.md`, How the engine follows time code.

What the table does not say is in its last section: words reached only through a pointer or
an index, memory outside the data segment, what happens inside a call, and the C runtime.

The words that only the suites vary (120) are the candidates for further states of the
matrix. That is not needed to close S1: each has a suite that changes it.

No listing was kept. The working tools stayed on the machine until release 1.1.0, in case the
table had to be made again, and were deleted on 2026-11-30, after it.

The state matrix: the DLL's answers are in `tests/data/ttsseq/101/matrix`, and
`tests/runner/matrix101.txt` lists the sections in which libseq differs. On 2026-11-29 those
are 72 of 4,389, and in all 72 the difference is on purpose: the DLL crashes there, waits
for ever, or goes on with something destroyed.

## Later versions

2.10 and 3.00 get their own lists when their turn comes. Known candidates: what `SeqWire`'s flag
does; the 100 bpm after a wake; `SyncAllowRateTweak`; parameters 30 and 31 of 3.00;
`SeqSetRecordBufferParams`.

# The clock's state in the data segment: TTSSEQ 1.01

What the engine keeps for its clock, and where. It was watched, not read: the probe's
`peek OFFSET LEN` printed these bytes between calls and between timer runs of scripts in virtual
time (level 2 of `../code-reading.md`). The few lines marked [code], in the section on time
code, are the exception: there the reading for question C10 said what a word is. The meanings come from what the bytes
did when a script changed one thing, and each was then checked from outside: libseq does what
the meaning says and gives the DLL's MIDI output to the millisecond (suites `syncout`,
`syncplay`, `runtempo`, `clockreg`, `playtempo`).

Offsets are hexadecimal, values little-endian.

| Offset | Size | What it holds | How it shows |
|---|---|---|---|
| 02AE | word | the running tempo, bpm times 100 | 10000 after `SeqOpen`; the tempo of `SeqSetTempo` on the playing sequence; the tempo at the start after `SeqPlayStart` |
| 02B0 | word | the clock's tempo ratio, in 64ths | 0x40 after `SeqOpen`; the ratio of `SeqSelectTempoRatio`, of any sequence; unchanged by `SeqSetTempoRatio` |
| 79BC | dword | T: the time the clock has run since it last started, in units of 1 / (1000 times ppq) ms, times the ratio | grows by 1,200,000 per 10 ms run at 120 ppq and ratio 1.0, by 2,400,000 at 240 ppq, by 4,800,000 at 240 ppq and ratio 2.0; 0 after `SeqSetPlayingSeq` |
| 79C0 | dword | U: the time the ticks counted so far take | each tick counted adds the tick length; a run counts ticks while U is not above T. After a timer start both are 0, so the next run counts a tick at once: the "one tick before". A start sets T and U to the same value (below) |
| 79C4 | byte | a count of the timer's starts | one more after `SeqSetPlayingSeq` (any handle) and after a Cakewalk load that succeeds; unchanged by a MIDI file load, `SeqCreateSeq`, the saves |
| 79C6 | word | the clock's ppq | the playing sequence's ppq after `SeqSetPlayingSeq`; 120 after `SeqOpen`; unchanged by `SeqSetPPQ` |
| 79CC | dword | the length of a tick: the microseconds of a quarter note at the running tempo | 600,000 at 100 bpm, 250,000 at 240, 2,000,000 at 30; changes with 02AE |
| 6568 | word | the take's counter: the ticks since the last message a take recorded, counted down from 240 | counts down with the two below, stopped or playing; 240 again when a message is recorded and when it reaches 0; 241 after a start |
| 4332 | dword | the take's time: the tick of the last message recorded | the start tick after `SeqRecordStart`; 2, 10, 22 after a note on at 0 ms, its note off at 40 ms and a note on at 100 ms of a take at 100 bpm |
| 433E | word | the number of events of the take | what `SeqRecCount` returns |
| 432C | word | the handle of the take's stream | set by `SeqRecordStart` and `SeqStepRecSetup`; never cleared |
| 02B6 | word | the metronome: 0 when it is off | 2 after a playback or a take started it, 1 after a start on time code; 0 after the stop that turns it off |
| 02BA | word | the metronome: the MIDI clocks of a beat | 24 in 4/4, 12 in 3/8; changes when the metronome comes to a measure with another meter |
| 02BC | word | the metronome: the beats of its measure | 4 in 4/4, 3 in 3/8 |
| 02BE | word | the metronome: the MIDI clocks into its measure | a start sets it from the position (90 from tick 450 at 120 ppq); one more at every MIDI Clock of 656A; 0 again at the measure's length |
| 02E8 | dword | the time of the start position | 270,000,000 after a start at tick 450 at 100 bpm: the tick times the tick length |
| 656A | word | the ticks to the next MIDI Clock of the sync output | each tick takes 1 off; at 0 it starts again at ppq / 24 of the clock (5 at 120 ppq, 10 at 240) and, with parameter 6 set, an `F8` goes out |
| 656C | word | the ticks to the playback's next step | see below |
| 01E2 | word | a count-in's countdown: the ticks it has left | the count-in's length after `SeqRecordStart` (480 for a measure of 4/4); each step takes its length off, the first one the whole pending step, then one per tick; 0 at the count-in's end. `SeqPlayStop` during the count-in changes it by what has gone by of the pending step (seen: 0, +1, -1, -2, -3) |
| 6566 | word | the metronome's click sounds | 1 from a click to its end; 0 after the stop that ends a click; another value was seen left there before the first click of a later count-in |
| 26B6, 2CC2 | byte each | a stream plays (one byte in each of the two streams of the song watched) | 1 after a start; 0 after `SeqPlayStop`, also after one during a count-in, where nothing plays afterwards |

The counters at 656A and 656C are 1 after `SeqPlayStart`, the one at 6568 is 241. The first run after a start counts one tick more
than the position moves: that tick brings them to 0, so the playback's first step and a MIDI
Clock come at that run.

## A run, as the numbers show it

1. T grows by the time since the last run.
2. While U is not above T: a tick is counted. The three counters go down by one and do their
   work at 0. Then U grows by the tick length, which that work may just have changed.

So a tempo change counts from the tick after the one that brought it, and a tick that has begun
keeps its length. At 240 bpm and ratio 2.0 a run counts about 10 ticks; with a change to 30 bpm
at tick 23, the run that comes to it counted 4 ticks (to 23) and U grew by three short ticks
and one long one.

## A start

A start sets T and U both to the time of the start position (02E8; seen at one tempo only: the
tick times the tick length), the counters at 656A and 656C to 1 and the take's to 241. T and U are then equal, so the next
run counts a tick at once. The end of a count-in does the same for the take, and so does the
moment time code locks.

That tick is the one "in place": it brings 656C from 1 to 0, and the step it makes has no
length. A timer start before it (T and U both 0) changes nothing about that: the next run
still counts one tick at once, the same one. Watched on 2026-11-29 in a count-in begun right
after a start, a stop and `SeqSetPlayingSeq` within one millisecond: the first run counted
three ticks, of which two moved the count-in's countdown.

## The metronome

Watched clock by clock in playbacks from tick 0 and tick 450, with 3/8 from measure 2, in a take
with a count-in, and in a playback on time code. At every MIDI Clock of 656A, while 02B6 is
not 0: when 02BE is a whole number of beats (02BA), the click; then 02BE grows by one; when it
reaches the measure's length (02BA times 02BC) it is 0 again and 02BA and 02BC are those of
the next measure. From tick 450 it began at 90, reached 96 after six clocks, took 12 and 3
for the 3/8 measure, and clicked at the next clock. Nothing else in the data segment changed
at a clock without a click, so the metronome has no other counter. libseq's metronome is
written after this (suites `metronome`, `metrorun`).

With MIDI sync as the clock source 656A does not move. After a playback on MIDI clock it
stood at 1, where the start had put it.

## On time code

Watched on 2026-11-28 in playbacks on 25 and 30 fps code, on code at 1.5 times its speed, with
a SMPTE offset, and with a tempo change before and after the start: T, U, the tick length and
the running tempo, read after every timer run.

- At the lock U is the time of the start position by the tempo map (267,000,000 for tick 690
  with 100 bpm up to tick 200 and 200 bpm after it). T is the code's time since the offset, in
  the same units (258,000,000 for code at 2.15 s; 138,000,000 with an offset of one second).
  T is below U: the start lies ahead of the code.
- Every quarter frame sets T to the code's time: 1,200,000 more for each at 25 fps and 120
  ppq, 1,000,000 at 30 fps. Two quarter frames in a run move it by two.
- A run counts ticks while U is not above T plus one timer period (1,200,000 for 10 ms): the
  timer adds its period first, and the quarter frames set T after the count. With code at its
  own speed that is the code's time at the next quarter frame.
- U does not move until T has come to it. Then the first tick is counted, and U grows by a
  tick length for every tick, as on the timer.
- `SeqSetNow`, `SeqRewind` and `SeqSetPPQ` during the playback change neither T nor U.
  `SeqSetTempo` changes the tick length (79CC) and the running tempo at once. `SeqSetFrameOfs`
  changes nothing here.
- With a tempo ratio of 2.0 selected (02B0 is 0x80) T grows as without it, also while the
  timer alone moves it after the code has stopped.
- When the code stops, T grows by the timer's period at every run.

The word at 6558 holds the same value as T in all of this. The word at 76D0 holds the value T
had one run before.

More words change with the code. They were found with `snap` and `diff` around single runs of
a playback on time code, and then read after every run in scripts that made the code stop,
pause, jump, or run slow or fast. What each holds is what it showed there; none of these
meanings has a suite yet, and libseq does not use them (`../ttsseq-api.md`, Open). Where a
line says [code], the meaning comes from reading (question C10) and corrects what the numbers
alone had suggested.

| Offset | Size | What it showed |
|---|---|---|
| 02DA | dword | the SMPTE offset set last, in frames: by `SeqSetFrameOfs` on any sequence and by a Cakewalk load; unchanged by `SeqCreateSeq`, `SeqDestroySeq`, `SeqSetPlayingSeq`, `SeqClose`, `SeqOpen`. T at a lock counts from it |
| 02DE | word | the frame rate set last: 30 after loading the DLL; by `SeqSetFPS` on any sequence and by a Cakewalk load |
| 7702, 799E | words | where the MIDI input is read and written: 2 more for every quarter frame; equal when nothing waits |
| 79D2 | word | the timer's period in ms (10) |
| 79D6 | dword | a clock in ms |
| 79E8 | dword | what the timer adds to T at a run: 1,200,000 for code at its own speed, 900,000 after a chase of code at 0.75 times, 1,790,625 at 1.5 times |
| 79E4 | dword | 128 times 79E8 (153,600,000; 115,200,000; 229,200,000): the span after which the code's speed is measured again [code] |
| 79DC | dword | 8 times 79E8 [code] |
| 79B4, 79B8 | dwords | the bounds of 79E8: half and twice the timer's period in these units [code] |
| 79EC | dword | A: by how much the clock moved by itself since the last measurement; it changes only at a run that takes a quarter frame |
| 79F0 | dword | B: by how much the code moved since the last measurement. One quarter frame's time more for each; after a gap in the arrivals it jumps (9 after gaps of 50 and 100 ms, 33 after 300 ms). T is B plus a constant at every run that takes a quarter frame |
| 76DA | word | by how many quarter frames the last one moved the count: its piece less the count, modulo 8, between -3 and 4 [code] (0 and 1 in step; -2, 2 and 3 after gaps) |
| 76D6 | word | at the first quarter frame of a group, the frame number of that group; 0x8000 at the others |

After the code was gone for longer than `FlywheelAmount`, new code set A and B to one quarter
frame's time and T went on from where the timer had brought it.

At the lock both T and U are set to the code's time [code], so the clock counts ticks through
the chase. The start then sets U to the time of the start position, which is what the first
lines of this section show.

## The playback's step counter

656C counts the ticks to the playback's next step. At a step `SeqGetNow` moves to the step's
tick. The counter then starts again at the sequence's ppq / 24, or at less when something comes
sooner: with a tempo change 3 ticks ahead it starts at 3, and Now is the tick of that change
when it comes. The counter uses the sequence's ppq (4 at 96 ppq) where the MIDI Clock counter
uses the clock's.

## The tempo map during a playback

The byte that holds the playback's place in the tempo map was not looked for. That it is an
index, and when it moves, shows in the running tempo (02AE) alone: read every 10 ms while a
script inserted and deleted tempo entries behind and ahead of a playback's position
(`../ttsseq-api.md`, Timing, Playback; suite `playtempo`).

## Not in this table

The time accumulators and counters were only watched in the cases named here. What else reads
or writes these bytes is not known; the survey of what each function changes
(`changes-101.md`) lists the functions that changed them in the suites.

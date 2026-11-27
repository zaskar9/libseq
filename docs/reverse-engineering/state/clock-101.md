# The clock's state in the data segment: TTSSEQ 1.01

What the engine keeps for its clock, and where. All of it was watched, not read: the probe's
`peek OFFSET LEN` printed these bytes between calls and between timer runs of scripts in virtual
time (level 2 of `../code-reading.md`). No code was read. The meanings come from what the bytes
did when a script changed one thing, and each was then checked from outside: libseq does what
the meaning says and gives the DLL's MIDI output to the millisecond (suites `syncout`,
`syncplay`, `runtempo`, `clockreg`, `playtempo`).

Offsets are hexadecimal, values little-endian.

| Offset | Size | What it holds | How it shows |
|---|---|---|---|
| 02AE | word | the running tempo, bpm times 100 | 10000 after `SeqOpen`; the tempo of `SeqSetTempo` on the playing sequence; the tempo at the start after `SeqPlayStart` |
| 02B0 | word | the clock's tempo ratio, in 64ths | 0x40 after `SeqOpen`; the ratio of `SeqSelectTempoRatio`, of any sequence; unchanged by `SeqSetTempoRatio` |
| 79BC | dword | T: the time the clock has run since it last started, in units of 1 / (1000 times ppq) ms, times the ratio | grows by 1,200,000 per 10 ms run at 120 ppq and ratio 1.0, by 2,400,000 at 240 ppq, by 4,800,000 at 240 ppq and ratio 2.0; 0 after `SeqSetPlayingSeq` |
| 79C0 | dword | U: the time the ticks counted so far take | each tick counted adds the tick length; a run counts ticks while U is not above T. After a timer start both are 0, so the next run counts a tick at once: the "one tick before". `SeqPlayStart` makes U equal to T |
| 79C4 | byte | a count of the timer's starts | one more after `SeqSetPlayingSeq` (any handle) and after a Cakewalk load that succeeds; unchanged by a MIDI file load, `SeqCreateSeq`, the saves |
| 79C6 | word | the clock's ppq | the playing sequence's ppq after `SeqSetPlayingSeq`; 120 after `SeqOpen`; unchanged by `SeqSetPPQ` |
| 79CC | dword | the length of a tick: the microseconds of a quarter note at the running tempo | 600,000 at 100 bpm, 250,000 at 240, 2,000,000 at 30; changes with 02AE |
| 6568 | word | a tick counter that starts again at 240; what it is for is not known | counts down with the two below |
| 656A | word | the ticks to the next MIDI Clock of the sync output | each tick takes 1 off; at 0 it starts again at ppq / 24 of the clock (5 at 120 ppq, 10 at 240) and, with parameter 6 set, an `F8` goes out |
| 656C | word | the ticks to the playback's next step | see below |

All three counters are 1 after `SeqPlayStart`. The first run after a start counts one tick more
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

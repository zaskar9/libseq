# Changelog

Each release implements one version of Twelve Tone's sequencer engine (`README.md`). A release
`X.Y.0` does what its DLL did. Fixes raise the patch level. A patch release may also correct
what the DLL itself got wrong; it is made on a branch `release/X.Y`, and its entry here lists
each correction with what the DLL does instead.

## 1.1.1 (2026-11-30): the MIDI reader, corrected

Release 1.1.0 with two corrections to the reading of Standard MIDI Files. Both are things
TTSSEQ.DLL 1.01 gets wrong for valid files of other programs; the engine's own files never have
them. Everything else is 1.1.0. The branch is `release/1.1`; `main` stays as the DLL has it.

### Corrections

1. **A meta event ends where its length says.** The length is read as a variable-length
   number, as the MIDI file standard has it, and the reader goes on after that many bytes
   whatever the event is. Of the events it knows it takes the bytes it knows: the first byte
   of a port event (FF 21), the first three of a tempo (FF 51), the first two of a meter
   (FF 58), the first of a key (FF 59). One that is too short for that is passed over. A
   sequence number (FF 00) is passed over by its length.

   *The DLL* reads one byte as the length, so a text of more than 127 bytes puts it out of
   step. It reads no length for FF 00 and takes the two bytes after the type, so a file with a
   sequence number (`FF 00 02 ssss`, or `FF 00 00`) is out of step from there: stray events,
   or a load that fails. For port, End of Track, tempo, meter and key it reads the length
   byte and then the size the standard gives, whatever the length said.

2. **Every track the header counts is read.** When the first track has channel messages, or
   an event that an event procedure took, it is stream 0, and the tracks after it are streams
   1, 2 and so on.

   *The DLL* then reads one track fewer than the header counts: the file's last track is lost.
   (It compares the header's count with its stream number, which is one ahead in that case.)

### Not corrected

A name of more than 127 characters still makes a marker without a name, as `SeqSetMarkerName`
has it: the text is now read in step, and that is all. And as in 1.01: every text in the first
track is a marker; a division in SMPTE frames is read as a number of ticks; sysex messages are
passed over unless an event procedure takes them; a track is read to its End of Track whatever
its chunk's length says; the reader's event is not cleared between messages, so a program
change keeps unused bytes of the message before it. Files that are not valid MIDI files get
the errors they got, with these exceptions that follow from correction 1: `FF 00` without a
length is no longer read in step, and an End of Track or a port event with a wrong length no
longer puts the reader out of step.

### How it is tested

The DLL's recordings in `tests/data/ttsseq/101` are as they were made. For the three suites of
the MIDI reader (`midisizes`, `midiother`, `midikinds`), `tests/data/departures` holds what
libseq 1.1.1 gives, and `departures.txt` lists the sections in which that differs from the DLL,
each with its reason: 25 of 108 sections, and the MIDI output of one suite. A test per suite
(`departure_SUITE`) fails if the two differ anywhere else, or do not differ where listed. A C++
test (`tests/cpp/midi_reader.cpp`) checks each correction on its own: a file with the event
the DLL stumbles over must load exactly as the same file without it.

All other 145 suites and the state matrix pass as in 1.1.0.

## 1.1.0 (2026-11-29): TTSSEQ.DLL 1.01

The engine of the Cakewalk Professional for Windows demo (1992), rebuilt from what the DLL does.

A first release with this number, of 2026-11-10, was withdrawn on 2026-11-27. It passed its 63
suites, but they had asked each function in one state only. This release is the result of asking
again: in every state of the engine that could be named, for every word of state the DLL keeps,
and with files the engine did not write (`docs/reverse-engineering/README.md`, from step 20 on).

### What it does

- **Data**: sequences and streams with the engine's handles and parameters, the 8-byte events,
  the event cursor and its edit primitives, merging, ranges and sorting, markers (locked ones
  follow tempo and frame rate), sysex banks in binary and as text, and string events with their
  kinds and event procedures.
- **Time**: the time base, tempo and meter maps with copy and paste, positions as measure, beat
  and tick, SMPTE time code at 24, 25, 29 (drop frame) and 30 frames, and tempo ratios.
- **Files**: Cakewalk `.WRK` files read and written as 1.01 writes them, with the program's file
  callbacks and the `SeqIO` functions inside them, also to and from memory; Standard MIDI Files
  written byte for byte as 1.01 writes them, and read as 1.01 reads them, other programs' files
  too; sysex bank files.
- **The clock**: one clock that counts ticks, with its own tempo, ratio and resolution, as the
  DLL has it. Playback, the metronome, MIDI sync output, the count-in and recording all hang on
  it, to the millisecond.
- **Playback**: the playing sequence read as it plays, so that edits, tempo changes and position
  changes during a playback do what they do in the DLL; chase, loops, the auto-shuttle, the stop
  output, Song Position, MIDI sync output, the standby sequence, and what waits for `SeqIdle`.
- **Input**: MIDI thru, real-time recording with count-in and punch, step recording, sysex
  receive and send, and following MIDI clock and MIDI Time Code, for playbacks and for takes.
- **Devices and options**: what `TTSSEQ.INI` holds, the output devices and `[Options]`, comes
  from the host through a platform interface, together with the MIDI ports, the clock and the
  timer. The host can refuse an opening, as a device can under Windows.

### Interfaces

- **C**, `include/libseq/ttsseq.h`: 1.01's own interface, one function per export, with the
  DLL's names, argument order, meanings and result widths, and one engine per process.
  Functions named `LibSeq*` stand in for what Windows did.
- **C++**, `include/libseq/engine.hpp`: `libseq::Engine` and the objects it holds, with callbacks
  as `std::function` and the host as a `libseq::Platform`.
- **Swift**, `Package.swift`: the module `LibSeq` (`SeqEngine`, `SeqSequence`, `SeqStream`,
  `SeqEvent`, ...) over the C++ interface, through Swift's C++ interoperability.

`DESIGN.md` describes all three and maps the 163 exports of 1.01 to them.

### How it is known

By observation first: the installation disks, the Cakewalk programs running under Wine and in an
emulator, and calls into the original DLL from scripts. Wine runs the scripts in virtual time,
so the MIDI comes with the millisecond it left the engine. Where scripts could not settle a
question, the DLL was watched from inside while it ran, and for twelve logged questions its
code was read, under a written protocol (`docs/reverse-engineering/code-reading.md`). What was
read became descriptions in plain language, and every description was put back to the DLL as
a prediction before libseq was changed. No code of the DLL is in this repository.

The evidence is in `tests/data/ttsseq/101`:

- 148 oracle suites: what 1.01 returns for each script, the MIDI it sends, message by message
  at its millisecond, and the files it saves. Two recordings of every suite agree byte for
  byte. libseq passes all of them through its C interface.
- The state matrix: 209 calls, each made once in each of 21 states of the engine, 4,389 in all.
  libseq answers as the DLL does in all but 72, and those are listed with their reasons
  (`tests/runner/matrix101.txt`).
- A table of every word of state the DLL's code names, with the functions that read and write
  it and the suites or states that vary it (`docs/reverse-engineering/state/access-101.md`).

A C program, a C++ test and three Swift tests check the other interfaces.

### Where libseq differs from the DLL

On purpose, and each documented in `docs/reverse-engineering/ttsseq-api.md`:

- Where the DLL crashes, waits for ever, or goes on with something that was destroyed, libseq
  does not. This covers the 72 sections of the state matrix (`SeqClose`, `SeqDestroySeq` and
  `SeqDestroyStream` of what plays or records, and what follows from them), a handle that a
  function does not test, `SeqGetSysxAscLen` with 0 bytes per line, `SeqSetPPQ` with 0, and a
  MIDI file with a division of 0.
- Where the DLL shows a message box (no place left for a ninth sequence, a device that cannot
  be opened), libseq returns what the DLL returns after the box.
- Results that are only what a register happened to hold are not part of the interface where
  the code loads no result; the script runner adds them for the suites that read them.
- The device dialog `SeqConfigMidi` is not part of libseq. The host lists its devices and
  options through the platform interface.
- `SeqRegisterEventKind` keeps a copy of the name, where the DLL keeps the program's pointer.
- A sequence belongs to the Windows task that made it in the DLL. libseq has one program.

Not on purpose, but as the DLL has it: libseq also does what looks like a mistake in 1.01,
because a program written for 1.01 saw exactly that. Examples: a MIDI file with a sequence
number is read out of step; a save writes nothing for a string event of a kind that is not
registered; `SeqInsertRange` frees copies twice when a copy is refused. A patch release 1.1.1 may
correct those where a valid input is read wrongly; 1.1.0 stays the one that does what 1.01 did.

### Requirements

A C++20 compiler and CMake 3.20 or later; tested with GCC and Clang on Linux and with Apple
clang on macOS. The Swift package needs Swift 5.9 and macOS 14 or iOS 17; its tests need Swift
6.

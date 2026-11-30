# libseq

A C++20 library that does what `TTSSEQ.DLL` did: the sequencer engine of Cakewalk for Windows,
written by Twelve Tone Systems in the early 1990s. It reads and writes Cakewalk `.WRK` files and
Standard MIDI Files, holds sequences in the engine's own terms (sequences, streams, events, tempo
and meter maps, markers, sysex banks), converts between ticks, measures and SMPTE time, and plays
and records through an interface the application provides. MIT licensed, no dependencies beyond
the C++ standard library.

The name drops the company from the engine's: the DLL describes itself as "Twelve Tone Systems
Seqencer Engine" (sic), so `TTSSEQ` is TTS plus SEQ.

## One engine version per release

The library is rebuilt in the order Twelve Tone built the engine. Each release implements exactly
one engine version, and each later release starts from the one before:

| Release | Engine | Shipped with |
|---|---|---|
| 1.1.0 | `TTSSEQ.DLL` 1.01 | Cakewalk Professional for Windows demo (1992) |
| 1.1.1 | 1.1.0, corrected | (branch `release/1.1`: the MIDI reader reads other programs' files rightly) |
| 2.10.0 | `TTSSEQ.DLL` 2.10 | Cakewalk Apprentice for Windows 1.04 (1993) |
| 3.0.0 | `TTSSEQ30.DLL` 3.00 | Cakewalk Professional for Windows 2.00 |

To use a version, check out its tag. The history between the tags shows, commit by commit, how
the engine changed from one version to the next.

A release `X.Y.0` does what its DLL did, also where that looks like a mistake of the DLL. Fixes
raise the patch level. A patch release may also correct such a mistake, for programs that want
the engine without it. Those corrections are made on a branch of their own (`release/1.1` for
1.1.1), not on `main`, so that `main` keeps the engine's own history; `CHANGELOG.md` lists each
one with what the DLL does instead.

## How the engine is known

By observation: the files on the installation disks, the programs running under Wine and in an
emulator, and calls into the original DLLs through their exported interface. For specific
questions that observation cannot settle, the DLL may be watched from inside while it runs, and
its code may be read under a written protocol that logs every such question
(`docs/reverse-engineering/code-reading.md`); no code of the DLL enters this repository. The
method, the tools and every observation they produced are part of this repository, so each
statement about the engine can be traced to what is behind it.

## Repository

| Folder | Content |
|---|---|
| `CHANGELOG.md`, `DESIGN.md` | What each release implements; the interfaces and the export map |
| `include/libseq/`, `src/` | The library: `ttsseq.h`, the DLL's interface in C, over `engine.hpp`, the C++ interface (`DESIGN.md`) |
| `tests/runner/` | `ttsrun`, which runs the probe's scripts against the library's C interface, and the oracle tests built on it |
| `tests/c/` | A C program on the C interface |
| `tests/cpp/` | A C++ test of `SharedEngine`, the class the Swift package uses |
| `Package.swift`, `swift/` | The Swift package: the module `LibSeq` and its tests |
| `docs/reverse-engineering/` | How the engine was studied, step by step, and everything known about its interface |
| `tools/static/` | The scripts that read the files on the installation disk |
| `tools/ttsprobe/` | The tools that observed it: a probe that calls the DLLs from scripts, a fake MIDI driver for Wine, analysis scripts |
| `tests/data/songs/` | The songs every observation starts from |
| `tests/data/cakewalk/` | What the Cakewalk programs made of them: saved files, edits, captured MIDI output |
| `tests/data/ttsseq/` | What the engine DLLs answer when called directly, version by version |

## Building and testing

    cmake -S . -B build && cmake --build build && ctest --test-dir build

The tests are the oracle suites of `tests/data/ttsseq/101`: `ttsrun` runs each suite's script against
the library's C interface and compares what it prints, line by line, with what `TTSSEQ.DLL` 1.01 printed for the
same script, and the MIDI it sends, message by message at the same millisecond. `tests/runner/suites101.txt`
lists the suites; release 1.1.0 passes all 148 of them. Release 1.1.1 passes 145 of them and, for the
three suites of the MIDI reader, the expectations in `tests/data/departures`, which differ from the
DLL's recordings only in the sections listed there. The state matrix
(`tests/data/ttsseq/101/matrix`) is tested the same way, with its exceptions in `tests/runner/matrix101.txt`.
`build/tests/runner/ttsrun --songs tests/data/songs SCRIPT [EXPECTED]` runs one script by hand.

The Swift package builds with `swift build` (Swift 5.9 or later) and tests with `swift test` (Swift 6
or later). The tests use Swift Testing, which the Command Line Tools have; XCTest needs Xcode. An app
uses the package as `.product(name: "LibSeq", package: "libseq")`; its target needs
`swiftSettings: [.interoperabilityMode(.Cxx)]`, since the package reaches C++ through Swift's C++
interoperability.

## Status

Release 1.1.0 implements `TTSSEQ.DLL` 1.01 (`CHANGELOG.md`). It reproduces the DLL in all tested
cases: all 148 oracle suites pass, the MIDI timing included, to the millisecond, and in the state
matrix (every function in each of 21 states of the engine) libseq answers as the DLL does
wherever the DLL does not crash. All 163 of the DLL's exports are mapped (`DESIGN.md`). Of the 158
that make up its interface, 157 are functions of `ttsseq.h`; the last, the device dialog
`SeqConfigMidi`, belongs to the application. The other five are Windows plumbing.

A first release 1.1.0 of 2026-11-10 was withdrawn on 2026-11-27: it passed every suite it had,
but the suites had asked each function in one state only, and 1.01 behaves in ways they did not
show (`docs/reverse-engineering/README.md`, step 20). It was released again on 2026-11-29.

This branch, `release/1.1`, is release 1.1.1: 1.1.0 with two corrections to the reading of MIDI
files, where 1.01 reads valid files of other programs wrongly (`CHANGELOG.md`).

Next is release 2.10.0, built on top of it, one commit per change from 1.01 to 2.10. An earlier
exploration (versions 0.1.0 to 0.8.1) is kept on the branch `archive/0.x`.

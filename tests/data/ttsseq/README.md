# TTSSEQ oracle sets

What the original engine answers, version by version: the suites of `tools/ttsprobe/oracles/`
run through `ttsprobe` under Wine on `TTSSEQ.DLL` 1.01, 2.10 and `TTSSEQ30.DLL` 3.00 (step 6 in
`docs/reverse-engineering/README.md`). libseq's tests run the same scripts against the library
and compare.

| Folder or file | Content |
|---|---|
| `101/`, `210/`, `300/` | per suite: the script as run on that version (`.txt`), the probe's output (`.out`), the MIDI output in capture format (`.midi`), the files the suite saved (`SUITE/`) |
| `input/IN3.TXT`, `input/SYSX.TXT` | the scripted MIDI input of the `record` and `sysexin` suites (milliseconds after the engine opens the input, then the bytes) |
| `input/STEP.TXT` | the MIDI input of the `steprec` suite |
| `input/SYNC.TXT` | the MIDI input of the `sync` suite: MIDI Clock, Start, Continue, Stop, Song Position and MIDI Time Code |
| `input/OPTS1.INI`, `input/OPTS2.INI`, `input/OPTS1.TXT`, `input/OPTS2.TXT` | the `TTSSEQ.INI` and the MIDI input of the `options1` and `options2` suites: `[Options]` other than the usual ones (written by `gen.py`) |
| `input/MTC.TXT` | the MIDI Time Code of the `mtc` suite: quarter frames at 24 to 30 fps, one block per case (written by `gen.py`) |
| `input/PUNCH.TXT` | the MIDI input of the `punch` suite: a pair of controllers during each take's count-in (written by `gen.py`) |
| `101/matrix/` | the state matrix of 1.01: one file per engine state (`open`, `play`, `record`, `closed`, `closedplay`, `ended`, `steprec`), each with 209 sections, one per call. A section is the call's script, the DLL's output and its MIDI (`tools/ttsprobe/README.md`, The state matrix). The runner compares libseq section by section; `tests/runner/matrix101.txt` lists the sections where libseq differs, and why |
| `input/OPENCLS.TXT` | the MIDI input of the `openclose`, `closed` and `preopen` suites: a note every 50 ms, from each opening of the ports on |
| `input/REPKEY.TXT` | the MIDI input of the `repkey` suite: keys held twice and three times |
| `input/PORTS.INI` | the `TTSSEQ.INI` of the `ports` suite: two output devices in reverse order, sync to port 2 |
| `repeat-101.txt` | 1.01 run a second time and compared: whether the results repeat |
| `coverage.txt` | the exports each version's suites call and do not call |
| `diff-101-210.txt`, `diff-210-300.txt` | where two versions answer the same calls differently |

## Reading the outputs

Each line of a `.out` file is a probe command and what came back: `SEQGETTEMPO(0001,d:000001e0)
-> 00001770` is `SeqGetTempo(1, 480)` returning 6000 (60.00 bpm). Words are hexadecimal; `d:` is
a 32-bit value; `@N` a pointer to the probe's buffer N, whose contents follow in `dump` lines;
`%N` a handle the engine returned earlier; `cbN(...)` a call the engine made back into the probe.
`signatures.md` in `docs/reverse-engineering/` gives the layout of every call.

## How exact they are

- 1.01 ran in virtual time (`tools/ttsprobe/README.md`): the MIDI times are the engine's own, to
  the millisecond, and outputs, saved files and MIDI repeat byte for byte (`repeat-101.txt`: all
  73 suites, run again on 2026-11-27 on a newly built environment). The `record` suite's event
  times repeat too, since the input arrives at fixed virtual times.
- 2.10 and 3.00 still are the real-time runs of 2026-10-29 to 2026-11-09 through the fake MIDI
  port (all but `clone`, which ran in virtual time). Their MIDI repeats in content and order; in the suites that play, the times repeat within
  30 ms, and a few messages of the densest song are up to 115 ms off, when Wine's timer stalls.
  Their times outside playback only say how long the calls took. They have no `countins`,
  `mtcbreaks`, `ports2` and `openclose`.
- The `steprec` suite posts to the probe's window, so it needs an X display (Xvfb);
  `mkoracles.sh` stops without one.
- The `ports` suite runs with two fake output ports; its MIDI lines name the fake port (`@0`,
  `@2`). The `fileio` suite masks the file handle and the pointers in its callbacks.
- The `sysexin` suite receives sysex from scripted input; it needs Wine's 16-bit MMSYSTEM with
  `tools/ttsprobe/wine/mmsystem16-midiin.patch`. Its callback words with the free memory are
  masked, as they differ from run to run.
- The `options1` and `options2` suites run with their own `TTSSEQ.INI` (`#! ini`), one setting
  changed for each effect they show; `options1` also needs the KRNL386 below for time code.
- The `sync` and `play_E3_SPPD` suites need Wine's KRNL386 with
  `tools/ttsprobe/wine/krnl386-irq.patch` (`#! irq`): 1.01 waits for MIDI Start in a loop that
  only an interrupt-time callback can end, and the locate delay of 2.10 and 3.00 is a loop during
  which the timer must go on running.
  It repeats on all three versions (four runs each).
- Coverage (`coverage.txt`) counts the exports that at least one suite calls. It does not say
  whether the meaning of every argument is known. For the 158 API exports of 1.01:
  - 157 are called, and their layouts are known (`docs/reverse-engineering/signatures.md`).
    `SeqIOSeek/Read/Write` are called inside the load and save callbacks (`fileio`).
  - 1 is not called by any suite: `SeqConfigMidi`, which opens a dialog. It was observed with the
    dialog worked by `xdotool` (`docs/reverse-engineering/devices/`), and it is not ported; the
    `ports` suite covers its effect, the port assignment in `TTSSEQ.INI`.

  So `coverage.txt` reports 157 of 158 as covered.
- Of the functions new in 2.10 and 3.00 only `SeqReceiveSysxBankEx` has a suite so far.
- The `deferred` and `sysxport` suites wait with `sleep`, which does not call `SeqIdle`; the
  other suites that play wait with `idle`, which calls it every millisecond.
- The `openclose` suite's port and timer calls are not in the capture; they are in the raw log
  of the run (`port` and `timer` lines, `tools/ttsprobe/README.md`).

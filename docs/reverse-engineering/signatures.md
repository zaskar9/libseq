# TTSSEQ call layouts (as used by the oracle suites)

Found by calling each function through `ttsprobe` until a layout returned and behaved sensibly
(1.01; the same in 2.10 and 3.00 unless noted). Arguments in declaration order; `d` is a 32-bit
value (two words), `p` a far pointer (two words). Result: `w` word in AX, `d` dword in DX:AX, from
the `dxs` sentinel runs (`widths.py`), corrected on 2026-11-28 from the code (question C4; the
last section says how). "?" marks a layout that returns but whose meaning is not established.

## Sequences and parameters

| Call | Result | Notes |
|---|---|---|
| `SeqGetVersion()` | w | 0x0101, 0x020A, 0x0300 |
| `SeqOpen(0, 0)` | w | |
| `SeqClose()` | w | |
| `SeqCreateSeq(0, 0)` | w | the lowest free handle |
| `SeqDestroySeq(seq)` | w | an invalid handle crashes |
| `SeqSetSeqParam(seq, param, d value)` | w | 1, or 0 for a parameter the version does not have |
| `SeqGetSeqParam(seq, param)` | d | |

## Streams and events

| Call | Result | Notes |
|---|---|---|
| `SeqCreateStream(seq, ?, ?)` | w | a new stream in the sequence |
| `SeqAdoptStream(seq, stream)` | w | returns a new handle for the stream |
| `SeqCloneStream(seq, stream, flag)` | w | a copy with the events and the name; flag 1 also copies the parameters, 0 gives a new stream's (suite `clone`) |
| `SeqDestroyStream(stream)` | w | |
| `SeqEnumStreams(seq, p callback, d value)` | w | callback(seq, stream, d value) per stream, then (0, 0, d value) |
| `SeqStreamLen(stream)`, `SeqStreamDur(stream)` | d | |
| `SeqMeasHasEvts(stream, measure)` | w | |
| `SeqGet/SetStreamParam(stream, param[, d value])` | d / w | |
| `SeqGetStreamName(stream, p buffer, size)` | w | returns 1 |
| `SeqSetStreamName(stream, p name)` | w | |
| `SeqGetStreamAllParams(stream, p buffer)` | w | 0x16 bytes, when the buffer's first word is 0x16 or more |
| `SeqSeek(stream, 0, d index)` | d | |
| `SeqTell(stream)` | d | |
| `SeqEos(stream)` | w | |
| `SeqNxtEvt(stream)` | w | |
| `SeqGetEvt(stream, p event)`, `SeqGetEvtCopy(stream, p event)` | w | 8-byte event |
| `SeqPutEvt(stream, p event)`, `SeqInsEvt(stream, p event)` | w | at the cursor |
| `SeqDelEvt(stream)` | w | at the cursor |
| `SeqMoveEvt(stream, d tick)` | d | returns the new index; after the last event at or before the tick |
| `SeqEvtAtTimeGE/GT(stream, d tick)` | d | an index, found by halving |
| `SeqDeleteRange(stream, d first, d end)` | d | indices, `end` not included; see `ttsseq-api.md` |
| `SeqDisplaceEarlier/Later(stream, d from, d amount)` | d | the length; see `ttsseq-api.md` |
| `SeqTemporalSort(stream)` | d | Shell's sort; the length |
| `SeqInsertRange(dst, d index, src)` | w | inserts copies of all events of `src` before `index`, keeping their times, without sorting; `src` is unchanged; 1. An index past the end, or a `src` that is not a stream, crashes or fails. Not imported by any program |
| `SeqMergeStreams(seq, a, seq b, b, flag, d offset)`; 3.00: `(seq, a, seq b, b, flag, d count, d offset)` | w | a new stream in `seq`: the events of stream `a`, and those of `b` moved later by `offset` (3.00: the first `count` events of `b`); at equal times `a` comes first. `a` is destroyed, `b` too when `flag` is not 0; `a` = 0 means no stream. Returns the new stream. The third word has no visible effect (the programs pass `b`'s sequence) |
| `SeqRegisterEventKind(p name, p proc, d flags)` | w | the kind: the lowest free number from 1; a name may be registered twice. The name is kept, not copied. The procedure is called as proc(message, p event, length). Flags: 1 no message when the events play, 2 none when they are freed |
| `SeqUnregisterEventKind(p name)` | w | 1; removes the first kind of that name |
| `SeqCallEventProc(w message, p event, w length)` | w | calls the procedure of the event's kind (byte 3) with the same words and returns its result; 0 when no kind of that number is registered |
| event procedure | | proc(message, p event, length): 4 load, 5 save, 7 MIDI file, 3 free, 1 play |

## Time base, tempo and ratios

| Call | Result | Notes |
|---|---|---|
| `SeqGetMaxPPQ()`, `SeqGetMinTempo()`, `SeqGetMaxTempo()` | w | 480, 10.00, 250.00 bpm |
| `SeqGetPPQ(seq)` / `SeqSetPPQ(seq, ppq)` | w / w | |
| `SeqRescaleTime(d time, from ppq, to ppq)` | d | |
| `SeqGetTempoMapLen(seq)` | w | |
| `SeqGetTempoAtIx(seq, index, p d tick)` | w | returns the tempo, writes its tick |
| `SeqTempoIxByTick(seq, d tick)` | w | |
| `SeqGetTempo(seq, d tick)` | w | bpm × 100 in AX; DX keeps the high word of the tick |
| `SeqSetTempo(seq, d tick, tempo)` | w | changes the entry in effect at the tick |
| `SeqInsTempo(seq, d tick, tempo)` | w | |
| `SeqDelTempo(seq, d tick)` | w | deletes the entry in effect at the tick |
| `SeqClearTempoMap(seq, tempo)` | w | one entry |
| `SeqRecalcTempoMap(seq)` | w | |
| `SeqEnumTempos(seq, d from, d thru, p callback, d value)` | w | callback(d elapsed time, d value) per entry from the first on, then (0, 0, 0, 0); see `ttsseq-api.md` |
| `SeqSwapTempoMaps(seq, seq)` | w | returns 0 |
| `SeqTempoCopy(src, clip, d from, d thru, d ?, p flag)` | w | 1; sets `*flag` to 1 when `src` has an entry in the range; see `ttsseq-api.md` |
| `SeqTempoPaste(clip, dst, d at, d length, reps, slide)` | w | 1 |
| `SeqGetTempoRatio(seq, i)`, `SeqSetTempoRatio(seq, i, ratio)` | w | ratio in 64ths |
| `SeqSelectTempoRatio(seq, i)`, `SeqWhichTempoRatio(seq)` | w | |
| `SeqTempoRatio2Str(ratio, p buffer)` | d | "1.25" for 0x50; returns the buffer |

## Meter and positions

A meter entry has a key signature and a meter. `key` is the number of sharps, negative for flats
(0xFFFD = 3 flats); results carry it as a byte (0x00FD). `meter` is the power of two of the
denominator in the high byte and the numerator in the low byte: 0x0204 = 4/4, 0x0306 = 6/8. These
layouts come from Cakewalk Apprentice 1.04 editing its Meter/Key view [trace]; until 2026-10-30 the
suites passed numerator and denominator as two words, which the engine took as key and meter.

| Call | Result | Notes |
|---|---|---|
| `SeqGetMeterMapLen(seq)` | w | |
| `SeqGetMeterAtIx(seq, index, p measure)` | d | key << 16 \| meter; the entry's measure (a word) goes to the pointer |
| `SeqMeterIxByTick(seq, d tick)` | w | the index in AX; 1.01 leaves the tick's high word in DX (tick 0x10000 gives 0x00010005; suite `misc`) |
| `SeqGetMeter(seq, d tick)` | d | key << 16 \| meter in effect at the tick |
| `SeqInsMeter(seq, measure, key, meter)` | w | kept in measure order; an entry at the same measure is replaced |
| `SeqDelMeter(seq, measure)` | w | deletes the entry in effect at the measure, also the first one |
| `SeqSetMeter(seq, d tick, key, meter)` | w | changes the entry in effect at the tick; positions are recalculated |
| `SeqClearMeterMap(seq, key, meter)` | w | one entry at measure 1 |
| `SeqRecalcMeterMap(seq)` | w | the number of entries |
| `SeqEnumMeters(seq, from, thru, p callback, d value)` | w | callback(key, meter, d value) per entry from the first on, then (0, 0, 0, 0); measures from 1 |
| `SeqSwapMeterMaps(seq, seq)` | w | |
| `SeqMeterCopy(src, clip, from, thru, cut, ?, p flag)` | w | measures from 1; 0 unless 1 <= from <= thru |
| `SeqMeterPaste(clip, dst, measure, length, reps, slide)` | w | 1 |
| `SeqMBT2Tick(seq, measure, beat, tick)` | d | |
| `SeqTick2MBT(seq, d tick, p measure, p beat, p tick)` | d | |
| `SeqTick2Meas(seq, d tick)` | w | |
| `SeqTick2MBTStr(seq, d tick, p buffer, flag)` | w | "2:1:033" |
| `SeqMBTStr2MBT(seq, p string, p measure, p beat, p tick)` | w | |
| `SeqTickNext/PrevMeas/Beat(seq, d tick)` | d | |

## Timecode

| Call | Result | Notes |
|---|---|---|
| `SeqGetFps(seq)` / `SeqSetFps(seq, fps)` | w | |
| `SeqGetFrameOfs(seq)` / `SeqSetFrameOfs(seq, d frames)` | d / w | |
| `SeqTick2Frame(seq, d tick)` | d | |
| `SeqFrame2TickRndOpt(seq, d frame, option)` | d | option 0 rounds to the nearest tick, 1 rounds up |
| `SeqFrame2HMSF(seq, d frame, p h, p m, p s, p f)` | d | returns the hours |
| `SeqHMSF2Frame(seq, h, m, s, f, ?)` | d | |
| `SeqTick2HMSFStr(seq, d tick, p buffer)` | w | "00:00:02:00" |
| `SeqHMSFStr2HMSF(p string, p h, p m, p s, p f)` | w | |
| `SeqHMSFStr2MBT(seq, p string, p measure, p beat, p tick)` | w | |

## Markers

| Call | Result | Notes |
|---|---|---|
| `SeqNumMarkers(seq)` | d | |
| `SeqGetMarkerName(seq, d index, p buffer, size)` | w | the name's length |
| `SeqSetMarkerName(seq, d index, p name)` | w | |
| `SeqGetMarkerTime(seq, d index, p d time, p flag)` | w | the flag (SMPTE lock) pointer may be null |
| `SeqSetMarkerTime(seq, d index, d time, flag)` | w | |
| `SeqInsMarker(seq, p name, d time, flag)` | w | kept in time order |
| `SeqDelMarker(seq, d index)` | w | |
| `SeqSortMarkers(seq, d ?)` | w | the number of markers |
| `SeqMarkerForTime(seq, d tick)` | d | the last marker at or before the tick, 0 when none is |

## Sysex banks

| Call | Result | Notes |
|---|---|---|
| `SeqCreateSysxBank(seq)` | w | a new bank handle |
| `SeqDestroySysxBank(bank)`, `SeqEmptySysxBank(bank)` | w | |
| `SeqEnumSysxBanks(seq, p callback, d value)` | w | like `SeqEnumStreams` |
| `SeqGet/SetSysxBankParam(bank, param[, d value])` | d / w | |
| `SeqGet/SetSysxBankName(bank, p buffer, size)` / `(bank, p name)` | w | |
| `SeqGetSysxBankLen(bank)` | d | |
| `SeqGetSysxAscLen(bank, bytes per line)` | d | 0 divides by zero |
| `SeqSysxBin2Asc(bank, p buffer, bytes per line)` | d | "F0 7E ... " with CR LF |
| `SeqSaveSysxBank(bank, p file)`, `SeqLoadSysxBank(bank, p file)` | w | |
| `SeqSendSysxBank(bank, 0, 0)` | w | sends the bank |
| `SeqSysxAsc2Bin(bank, p text, p position)` | w | text to bytes: 0, or 1 (no F0 at the start), 2 (no F7 at the end), 4 (not hex; the offset of the character goes to the dword at `position`); on an error the bank keeps its bytes |
| `SeqReceiveSysxBank(bank, p callback, 0, 0, 0)` | w | adds incoming sysex to the bank until the callback returns non-zero; callback(d bytes received, d free memory). Returns 1, or -2 when the bank stayed empty, -4 when the input buffer could not be prepared. Universal messages (F0 7E, F0 7F) are left out. The last three words have no visible effect |
| `SeqReceiveSysxBankEx(bank, p callback, 0, 0, 0, 0, 0)` | w | 3.00; with zeros, as Cakewalk Professional 2.00 calls it, the same as `SeqReceiveSysxBank` |

## Files, transport, input, devices

| Call | Result | Notes |
|---|---|---|
| `SeqLoadCakewalkFile` / `SeqSaveCakewalkFile` | w | see API.md |
| `SeqLoadMidiFile(p file, 0)` | w | the new sequence, 0 when it fails (file error 7 for a missing file) |
| `SeqSaveMidiFile(seq, p file, d 0)` | w | 1; format 1, see API.md |
| `SeqGetFileError()` | w | |
| `SeqSetPlayingSeq(seq)`, `SeqSetStandbySeq(seq)` | w | |
| `SeqSetNow(seq, d tick)`, `SeqSetDur(seq, d ticks)` | d | return the value |
| `SeqGetNow`, `SeqGetEnd`, `SeqGetDur`, `SeqRewind` (seq) | d | |
| `SeqPlayStart(p callback)`, `SeqPlayStop()` | w | 1.01, 2.10. 0 when already playing, or when the callback gives up a wait for sync |
| `SeqStart(p callback, p d start)`, `SeqStop()` | w | 3.00; writes the start tick to `start` (may be null) |
| `SeqExpired()` | w | 1 while stopped, 0 while playing |
| `SeqGetSrcClock([seq])`, `SeqSetSrcClock([seq,] source)` | w | the sequence from 2.10 on; 0 internal, 1 MIDI sync, 3 MIDI Time Code; another value returns 0 and changes nothing |
| `SeqRecordStart(stream, d in, d out, p callback)` (stream 0: no punch), `SeqRecordStop()`, `SeqRecCount()`, `SeqRecordCleanup(seq, keep, 0, p stream)` (the word at `stream` is read too: a stream to merge with, or to put punched-out events back into) | w / d | 1.01, 2.10; see API.md |
| `SeqStepRecSetup(seq, hwnd)` | w | a new stream for the take; the engine posts 0x464 (wParam 0x100, lParam the event count) to `hwnd` after each step |
| `SeqStepRecParams(d position, duration, velocity)` | | the next step's position, its notes' duration, a fixed velocity (0: as played). No result; 1.01 leaves the velocity in AX (suite `misc`) |
| `SeqSetRecCount(d n)` | d | keeps the first n events of the take (Delete) |
| `SeqStepRecTerm()` | d | ends step recording; the number of events (3.00 then sets the count to 0) |
| `SeqRecordEvent(p event)` | w | adds the event to a running take at the current position; 1.01 and 2.10 not during step recording | |
| `SeqTxMidiMsg(port, channel, status, data1, data2)` | w | sends one channel message at once: the channel replaces the status's low nibble; port 0xffff is every port, channel 0xff every channel. Note-offs (0x8n, or 0x9n with velocity 0) go out only for notes that are on; a note-on for a note that is on sends its note-off first. Returns 1, or 0 for pitch wheel (0xEn), system messages, channel 16 and above or data above 0x7f, which are not sent |
| `SeqGetPortName(port, p buffer)` | w | "1: Fake - MIDI Out"; past the assigned ports the devices come round again, with that number (suite `ports`) |
| `SeqHugeMemCpy(p dst, p src, d count)` | d | copies count bytes; the count |
| `SeqIOSeek(file, d offset, origin)` | d | the new position; origin 0 start, 1 current, 2 end. Only while a file is open: in the load and save callbacks and the event procedures |
| `SeqIORead(file, p buffer, count)`, `SeqIOWrite(file, p buffer, count)` | w | the bytes moved; the count is a dword in 3.00. `SeqIOWrite` writes to the engine's file whatever handle it gets (0 works); `SeqIOSeek` uses the handle |
| load and save callback | | callback(code, word, d value): 0xFE (file, or a percentage when saving), a chunk type with the file, 3 (?), 0xFF with the file; returns 1 for a chunk it read |
| `SeqConfigMidi(hwnd)` | w | the device dialog: 3 OK, 2 Cancel; OK writes `TTSSEQ.INI` (ttsseq-api.md, Devices). Not ported, not in the suites |

## What the code says about results (1.01)

A script sees AX and DX after a call and cannot tell a result from a leftover. For question C4
the return paths of every exported function were read: which instruction writes AX last, which
writes DX last, and whether the two belong together [code]. The suite `retwidth` shows what a
script can show of it, with a sentinel in DX before every call.

- **Every function sets AX.** No exported function comes back with AX as it found it.
- **Fifteen functions never touch DX**, so the caller's DX comes back: `SeqGetVersion`,
  `SeqGetMaxPPQ`, `SeqGetPPQ`, `SeqGetMinTempo`, `SeqGetMaxTempo`, `SeqGetTempoMapLen`,
  `SeqGetFPS`, `SeqGetTempoRatio`, `SeqSetTempoRatio`, `SeqWhichTempoRatio`,
  `SeqGetMeterMapLen`, `SeqSetStandbySeq`, `SeqGetSrcClock`, `SeqExpired`, `SeqGetFileError`.
  The suite gets the sentinel back from each.
- **A 32-bit result is DX and AX set together** at every return: by two moves side by side, by
  `cwd`, or by clearing DX. That is so for the functions marked d above. Two the probes had
  taken for words return 32 bits: `SeqSetRecCount` and `SeqStepRecTerm` return the record count.
- **Nineteen functions the probes had marked d return a word.** Their DX is a leftover: the
  high word of a number they worked with, what a multiplication left, or what a Windows
  function left. It was 0 in the probes, or looked like part of a result. They are the two
  known before (`SeqGetTempo`, `SeqMeterIxByTick`) and `SeqMeasHasEvts`, `SeqNxtEvt`, `SeqInsertRange`, `SeqGetStreamAllParams`, `SeqSetPPQ`,
  `SeqTempoIxByTick`, `SeqGetTempoAtIx`, `SeqHMSFStr2HMSF`, `SeqHMSFStr2MBT`,
  `SeqMBTStr2MBT`, `SeqRecalcMeterMap`, `SeqTick2Meas`, `SeqGetPortName` and the four
  enumerations. The enumerations return 1 in AX, and their DX is whatever the program's
  callback left in DX: the suite's callback returns 7777:0001, and 7777 comes back.
- **Some functions have no return statement, or end in an assignment.** What comes back is
  what their last statement left in the registers. The code cannot tell `return x = y;` from
  an assignment at the end of a function that returns nothing, but in both cases the value is
  stable, and libseq returns it:
  - `SeqSeek`, `SeqSetNow`, `SeqSetDur` and `SeqGetEnd` end by storing a 32-bit value (the
    cursor, the tick, the duration, the end), and that value comes back.
  - `SeqSortMarkers`, `SeqTemporalSort`, `SeqDisplaceEarlier`, `SeqDisplaceLater`,
    `SeqRecalcTempoMap`, `SeqRecalcMeterMap` and `SeqSysxBin2Asc` end when a loop ends. Their
    "result" is the loop's counter as the last comparison left it, which is the number of
    markers, events or entries. That is why they seemed to return a count. When they leave
    early (nothing to do), other leftovers come back.
  - `SeqSwapTempoMaps` and `SeqSwapMeterMaps` end with the last assignment of the swap: DX:AX
    is a far pointer to a map. Its offset is 0, which is the 0 the probes saw.
  - `SeqStepRecParams` ends by storing a byte: AL is the velocity, AH is not set.
  - `SeqGetStreamAllParams` ends by storing 0x16 in the buffer: AX is 0x16.
  - `SeqFrame2HMSF`'s hours in AX are what its last division left.


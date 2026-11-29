#! secs 120
# MIDI files as other programs write them: every file is loaded, read back in a few numbers and saved as a
# .WRK file, which shows what the reader made of it.
@open
echo == BASE: a file as the engine writes them: a first track with meter, key and tempo, and a track T1
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\BASE.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 BASE.WRK
call.w SEQDESTROYSEQ %1
echo == CTEXT: texts in the first track: 01 at tick 100, 05 at 200, 06 at 240: three markers
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\CTEXT.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 CTEXT.WRK
call.w SEQDESTROYSEQ %1
echo == C02: a copyright notice (02) in the first track: a marker
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\C02.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 C02.WRK
call.w SEQDESTROYSEQ %1
echo == C03: a track name (03) in the first track: a marker
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\C03.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 C03.WRK
call.w SEQDESTROYSEQ %1
echo == C04: an instrument name (04) in the first track: a marker
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\C04.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 C04.WRK
call.w SEQDESTROYSEQ %1
echo == C07: a cue point (07): a locked marker
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\C07.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 C07.WRK
call.w SEQDESTROYSEQ %1
echo == C08: meta events 08, 09, 20, 54, 60 and 7F in the first track: passed over
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\C08.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 C08.WRK
call.w SEQDESTROYSEQ %1
echo == CLONG: a text of 40 bytes in the first track
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\CLONG.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 CLONG.WRK
call.w SEQDESTROYSEQ %1
echo == CLEN0: a text of no bytes: a marker without a name
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\CLEN0.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 CLEN0.WRK
call.w SEQDESTROYSEQ %1
echo == MKZ: a text with a zero byte: the marker's name ends there
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\MKZ.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 MKZ.WRK
call.w SEQDESTROYSEQ %1
echo == T01: texts 01, 02, 04, 05, 06, 07 after tick 0 in a later track: passed over
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\T01.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 T01.WRK
call.w SEQDESTROYSEQ %1
echo == T51: tempo, meter and key in a later track: passed over
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\T51.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 T51.WRK
call.w SEQDESTROYSEQ %1
echo == T03B: a second name in a track replaces the first
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\T03B.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 T03B.WRK
call.w SEQDESTROYSEQ %1
echo == NAME0: an empty name after a name takes the name away
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\NAME0.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 NAME0.WRK
call.w SEQDESTROYSEQ %1
echo == NAMEZ: a zero byte in a name
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\NAMEZ.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 NAMEZ.WRK
call.w SEQDESTROYSEQ %1
echo == T01NAME: a text (01) at tick 0 in a track without a name: the name
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\T01NAME.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 T01NAME.WRK
call.w SEQDESTROYSEQ %1
echo == T01LATE: the text after tick 0: not the name
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\T01LATE.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 T01LATE.WRK
call.w SEQDESTROYSEQ %1
echo == T01TWO: two texts, a name and a text, all at tick 0: the first text names, the name replaces it
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\T01TWO.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 T01TWO.WRK
call.w SEQDESTROYSEQ %1
echo == PORTS: two port events at tick 0: the second counts
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\PORTS.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 PORTS.WRK
call.w SEQDESTROYSEQ %1
echo == T21LATE: a port event after tick 0: does not count
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\T21LATE.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 T21LATE.WRK
call.w SEQDESTROYSEQ %1
echo == C21P: a port event in the first track: the first stream's port
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\C21P.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 C21P.WRK
call.w SEQDESTROYSEQ %1
echo == CPAN: a pan controller in the first track: the first stream's pan
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\CPAN.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 CPAN.WRK
call.w SEQDESTROYSEQ %1
echo == CVV: a volume in the first track and one in the second: the first is the stream's, the second stays an event
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\CVV.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 CVV.WRK
call.w SEQDESTROYSEQ %1
echo == CCH: the first track's volume on another channel: the stream's all the same
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\CCH.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 CCH.WRK
call.w SEQDESTROYSEQ %1
echo == CCHAN: the first track has a controller on channel 4, the second no message: the stream's channel is 4
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\CCHAN.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 CCHAN.WRK
call.w SEQDESTROYSEQ %1
echo == CCHAN2: the same with the second track on channel 6: the event of the first stays, the channel is the second track's
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\CCHAN2.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 CCHAN2.WRK
call.w SEQDESTROYSEQ %1
echo == CNOTE: a note in the first track of two: it is a stream of its own, and the second track is not read
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\CNOTE.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 CNOTE.WRK
call.w SEQDESTROYSEQ %1
echo == CN3: the same with three tracks: the second track is stream 1, the third is not read
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\CN3.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 CN3.WRK
call.w SEQDESTROYSEQ %1
echo == CP3: a program change in the first track of three: the first stream's patch; its own program change stays an event
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\CP3.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 CP3.WRK
call.w SEQDESTROYSEQ %1
echo == CNAMNOTE: a name and a note in the first track: a marker, and a stream without a name
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\CNAMNOTE.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 CNAMNOTE.WRK
call.w SEQDESTROYSEQ %1
echo == FMT0: format 0: one stream without a name, the track's name a marker
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\FMT0.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 FMT0.WRK
call.w SEQDESTROYSEQ %1
echo == F0PORT: format 0 with a port event
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\F0PORT.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 F0PORT.WRK
call.w SEQDESTROYSEQ %1
echo == F0MIX: format 0 with two channels: no channel for the stream
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\F0MIX.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 F0MIX.WRK
call.w SEQDESTROYSEQ %1
echo == F0TWO: format 0 with two tracks: the second is not read
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\F0TWO.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 F0TWO.WRK
call.w SEQDESTROYSEQ %1
echo == ONE: format 1 with one track that has everything
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\ONE.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 ONE.WRK
call.w SEQDESTROYSEQ %1
echo == CONLY: one track with nothing but the maps: an empty stream
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\CONLY.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 CONLY.WRK
call.w SEQDESTROYSEQ %1
echo == CONLY2: a second track with only a name
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\CONLY2.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 CONLY2.WRK
call.w SEQDESTROYSEQ %1
echo == THREE: three tracks
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\THREE.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 THREE.WRK
call.w SEQDESTROYSEQ %1
echo == EMPTY2: a track with a name and no events between two others
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\EMPTY2.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 EMPTY2.WRK
call.w SEQDESTROYSEQ %1
echo == FEWER: three tracks, and the header says two: the third is not read
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\FEWER.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 FEWER.WRK
call.w SEQDESTROYSEQ %1
echo == NTRK0: the header says no tracks: an empty sequence
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\NTRK0.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 NTRK0.WRK
call.w SEQDESTROYSEQ %1
echo == ALIEN: a chunk that is no track between the tracks: passed over
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\ALIEN.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 ALIEN.WRK
call.w SEQDESTROYSEQ %1
echo == TRAIL: bytes after the last track
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\TRAIL.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 TRAIL.WRK
call.w SEQDESTROYSEQ %1
echo == AFTEREND: events after the End of Track of the last track
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\AFTEREND.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 AFTEREND.WRK
call.w SEQDESTROYSEQ %1
echo == ENDLATE: End of Track events at later ticks
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\ENDLATE.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 ENDLATE.WRK
call.w SEQDESTROYSEQ %1
echo == NOOFF: a note that never ends: duration 65535
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\NOOFF.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 NOOFF.WRK
call.w SEQDESTROYSEQ %1
echo == OFFONLY: a note off without a note
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\OFFONLY.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 OFFONLY.WRK
call.w SEQDESTROYSEQ %1
echo == TOVER: the same key twice, then three note offs
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\TOVER.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 TOVER.WRK
call.w SEQDESTROYSEQ %1
echo == TWOON: the same key on two channels
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\TWOON.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 TWOON.WRK
call.w SEQDESTROYSEQ %1
echo == SAMETICK: a note off at the tick of a second note on: the earlier note ends; a note on and off at one tick: duration 0
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\SAMETICK.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 SAMETICK.WRK
call.w SEQDESTROYSEQ %1
echo == TVEL0: a note on with velocity 0 ends a note
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\TVEL0.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 TVEL0.WRK
call.w SEQDESTROYSEQ %1
echo == TPRESS: key pressure, channel pressure, pitch wheel, two program changes
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\TPRESS.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 TPRESS.WRK
call.w SEQDESTROYSEQ %1
echo == TMIX: a second channel only in a program change: no channel for the stream
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\TMIX.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 TMIX.WRK
call.w SEQDESTROYSEQ %1
echo == TRUN: running status
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\TRUN.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 TRUN.WRK
call.w SEQDESTROYSEQ %1
echo == RUNMETA: running status goes on after a meta event and a sysex message
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\RUNMETA.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 RUNMETA.WRK
call.w SEQDESTROYSEQ %1
echo == NOSTAT: data bytes before any status: an event with status 0
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\NOSTAT.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 NOSTAT.WRK
call.w SEQDESTROYSEQ %1
echo == TSX: sysex messages (F0 and F7) in a track: passed over
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\TSX.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 TSX.WRK
call.w SEQDESTROYSEQ %1
echo == SXBIG: a sysex message of 128 bytes (a length of two bytes)
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\SXBIG.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 SXBIG.WRK
call.w SEQDESTROYSEQ %1
echo == TEMPOS: tempos: 500968, 603031, 915, 333333 and 1000000 microseconds a quarter note
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\TEMPOS.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 TEMPOS.WRK
call.w SEQDESTROYSEQ %1
echo == LONGT: a note of 196608 ticks, and a time past 24 bits
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\LONGT.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 LONGT.WRK
call.w SEQDESTROYSEQ %1
echo == D18: a division of 24
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\D18.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 D18.WRK
call.w SEQDESTROYSEQ %1
echo == D30: a division of 48
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\D30.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 D30.WRK
call.w SEQDESTROYSEQ %1
echo == D48: a division of 72
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\D48.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 D48.WRK
call.w SEQDESTROYSEQ %1
echo == D60: a division of 96
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\D60.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 D60.WRK
call.w SEQDESTROYSEQ %1
echo == D64: a division of 100
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\D64.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 D64.WRK
call.w SEQDESTROYSEQ %1
echo == DC0: a division of 192
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\DC0.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 DC0.WRK
call.w SEQDESTROYSEQ %1
echo == D1E0: a division of 480
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\D1E0.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 D1E0.WRK
call.w SEQDESTROYSEQ %1
echo == D3C0: a division of 960
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\D3C0.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 D3C0.WRK
call.w SEQDESTROYSEQ %1
echo == D3E8: a division of 1000
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\D3E8.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 D3E8.WRK
call.w SEQDESTROYSEQ %1
echo == D7FF8: a division of 32760
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\D7FF8.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 D7FF8.WRK
call.w SEQDESTROYSEQ %1
echo == D1: a division of 1
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\D1.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 D1.WRK
call.w SEQDESTROYSEQ %1
echo == D7FFF: a division of 32767
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\D7FFF.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 D7FFF.WRK
call.w SEQDESTROYSEQ %1
echo == DE728: a division of E728 (25 frames, 40 ticks): a multiple of 24 as a signed number, so it is the ppq
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\DE728.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 DE728.WRK
call.w SEQDESTROYSEQ %1
echo == DE250: a division of E250 (30 frames, 80 ticks): not a multiple of 24
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\DE250.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 DE250.WRK
call.w SEQDESTROYSEQ %1
echo == MKDIV: a division of 100 with markers, a tempo and a meter in the first track: the markers' times are not rescaled
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\MKDIV.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 MKDIV.WRK
call.w SEQDESTROYSEQ %1
@close

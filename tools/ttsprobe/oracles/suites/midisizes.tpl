#! secs 120
# MIDI files whose meta events have other sizes than the reader takes for granted, and files it refuses. A file
# read out of step gives what the bytes happen to say; where a load fails only its file error is read.
@open
echo == SN2: a sequence number as the standard has it, FF 00 02 and two bytes: the reader takes two bytes after the 00, and is out of step from there
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\SN2.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 SN2.WRK
call.w SEQDESTROYSEQ %1
echo == SNRAW: FF 00 and two bytes with no length byte: read in step
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\SNRAW.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 SNRAW.WRK
call.w SEQDESTROYSEQ %1
echo == SN0: FF 00 00, the other form of the standard: out of step
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\SN0.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 SN0.WRK
call.w SEQDESTROYSEQ %1
echo == SNFIRST: a sequence number as the first event
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\SNFIRST.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 SNFIRST.WRK
call.w SEQDESTROYSEQ %1
echo == TSN2: a sequence number in a later track
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\TSN2.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 TSN2.WRK
call.w SEQDESTROYSEQ %1
echo == T21R: a port event with length 0 and one byte: the byte is the port
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\T21R.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 T21R.WRK
call.w SEQDESTROYSEQ %1
echo == T21Z: a port event with length 0 and no byte: out of step
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\T21Z.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 T21Z.WRK
call.w SEQDESTROYSEQ %1
echo == T21L2: a port event with two bytes: out of step
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\T21L2.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 T21L2.WRK
call.w SEQDESTROYSEQ %1
echo == E51L4: a tempo with four bytes: three are taken
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\E51L4.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 E51L4.WRK
call.w SEQDESTROYSEQ %1
echo == E51L2: a tempo with two bytes
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\E51L2.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 E51L2.WRK
call.w SEQDESTROYSEQ %1
echo == E58L2: a meter with two bytes: four are taken
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\E58L2.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 E58L2.WRK
call.w SEQDESTROYSEQ %1
echo == E58L5: a meter with five bytes
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\E58L5.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 E58L5.WRK
call.w SEQDESTROYSEQ %1
echo == E59L1: a key with one byte: two are taken
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\E59L1.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 E59L1.WRK
call.w SEQDESTROYSEQ %1
echo == E59L3: a key with three bytes
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\E59L3.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 E59L3.WRK
call.w SEQDESTROYSEQ %1
echo == E54L3: an SMPTE offset with three bytes, and a channel prefix with none: passed over by their lengths
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\E54L3.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 E54L3.WRK
call.w SEQDESTROYSEQ %1
echo == E7FBIG: a meta event 7F of 128 bytes: the length is one byte, 129, and that happens to fit
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\E7FBIG.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 E7FBIG.WRK
call.w SEQDESTROYSEQ %1
echo == TXTBIG: a text of 132 bytes: the length is taken as 129; a marker name of more than 127 characters is empty
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\TXTBIG.MID" 0000
let 1
call.w SEQGETFILEERROR
call.w SEQGETPPQ %1
call.w SEQGETTEMPOMAPLEN %1
call.w SEQGETMETERMAPLEN %1
call.d SEQNUMMARKERS %1
@save %1 TXTBIG.WRK
call.w SEQDESTROYSEQ %1
echo == TSYS: a real-time byte (F8) in a track: taken for a data byte; the file gives out
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\TSYS.MID" 0000
let 1
call.w SEQGETFILEERROR
echo == E2F1: an End of Track with a data byte: the byte is taken for the next chunk
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\E2F1.MID" 0000
let 1
call.w SEQGETFILEERROR
echo == C2F: an End of Track before the end of the first track's chunk: a chunk is expected there
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\C2F.MID" 0000
let 1
call.w SEQGETFILEERROR
echo == TNOEND: a last track without End of Track
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\TNOEND.MID" 0000
let 1
call.w SEQGETFILEERROR
echo == MORE: the header says three tracks, and there are two
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\MORE.MID" 0000
let 1
call.w SEQGETFILEERROR
echo == ALIEN3: three tracks by the header, of which one is no track chunk
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\ALIEN3.MID" 0000
let 1
call.w SEQGETFILEERROR
echo == SHORT: a file that ends in the first track
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\SHORT.MID" 0000
let 1
call.w SEQGETFILEERROR
echo == HDR8: a header chunk of 8 bytes
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\HDR8.MID" 0000
let 1
call.w SEQGETFILEERROR
echo == NOTMIDI: a file that does not begin with MThd
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\NOTMIDI.MID" 0000
let 1
call.w SEQGETFILEERROR
echo == FMT2: format 2
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\FMT2.MID" 0000
let 1
call.w SEQGETFILEERROR
echo == FMT3: format 3
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\FMT3.MID" 0000
let 1
call.w SEQGETFILEERROR
echo == FMT100: format 256
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\FMT100.MID" 0000
let 1
call.w SEQGETFILEERROR
@close

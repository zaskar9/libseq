# What comes back in DX. The probe puts 5A5A into DX before every call and prints DX:AX after it.
@open
buf 0 16
buf 2 64
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 00 00 00 90 3c 40 0a 00
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQINSEVT 0100 @2
fill 2 0 0a 00 00 90 3d 40 0a 00
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQINSEVT 0100 @2
dxs 5a5a
echo == functions that never touch DX: it comes back as it went in, so their result is the word in AX
call.d SEQGETVERSION
call.d SEQGETMAXPPQ
call.d SEQGETPPQ 0001
call.d SEQGETMINTEMPO
call.d SEQGETMAXTEMPO
call.d SEQGETTEMPOMAPLEN 0001
call.d SEQGETFPS 0001
call.d SEQGETTEMPORATIO 0001 0001
call.d SEQSETTEMPORATIO 0001 0001 0080
call.d SEQWHICHTEMPORATIO 0001
call.d SEQGETMETERMAPLEN 0001
call.d SEQSETSTANDBYSEQ 0000
call.d SEQGETSRCCLOCK
call.d SEQEXPIRED
call.d SEQGETFILEERROR
echo == functions that set DX with AX: a 32-bit result
call.d SEQSTREAMLEN 0100
call.d SEQGETNOW 0001
call.d SEQGETSEQPARAM 0001 0001
call.d SEQGETSTREAMPARAM 0100 0005
call.d SEQTELL 0100
call.d SEQGETFRAMEOFS 0001
call.d SEQRECCOUNT
echo == SeqSetRecCount returns the count as 32 bits (the probes had taken it for a word)
call.d SEQSETRECCOUNT d:00012345
call.d SEQRECCOUNT
call.d SEQSETRECCOUNT d:00000000
echo == functions without a return statement: DX:AX is what their last statement left. SeqSeek, SeqSetNow and SeqSetDur store a 32-bit value last, and that is what comes back
call.d SEQSEEK 0100 0000 d:00000001
call.d SEQSETNOW 0001 d:00012345
call.d SEQSETDUR 0001 d:00023456
call.d SEQSETNOW 0001 d:00000000
echo == the enumerations return 1 in AX; DX is what the program's callback left there (the probe's callback returns 7777:0001 here)
cbret 77770001
call.d SEQENUMSTREAMS 0001 cb4 d:00000000
call.d SEQENUMTEMPOS 0001 d:00000000 d:ffffffff cb4 d:00000000
call.d SEQENUMMETERS 0001 0000 ffff cb4 d:00000000
echo == past the end: SeqGetTempoAtIx, a word function, answers FFFF and leaves DX alone; SeqGetMeterAtIx, whose result is 32 bits, answers FFFFFFFF
call.d SEQGETTEMPOATIX 0001 0005 @0
call.d SEQGETMETERATIX 0001 0005 @0
@close

#! secs 60
# A start that waits for its sync, asked from its own callback.
@open
buf 2 64
cbyield 1
echo == a start that waits for MIDI Start: for the engine's functions the transport runs. Asked from the callback: SeqExpired 0, SeqSetPlayingSeq and SeqSetSrcClock refused; then the callback gives up
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 00 00 00 90 10 40 0a 00
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQINSEVT 0100 @2
fill 2 0 28 00 00 90 11 40 0a 00
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQINSEVT 0100 @2
fill 2 0 50 00 00 90 12 40 0a 00
call.d SEQSEEK 0100 0000 d:00000002
call.w SEQINSEVT 0100 @2
fill 2 0 78 00 00 90 13 40 0a 00
call.d SEQSEEK 0100 0000 d:00000003
call.w SEQINSEVT 0100 @2
call.w SEQSETSTREAMPARAM 0100 0007 d:00000000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
call.w SEQSETSRCCLOCK 0001
sleep 200
cbdo cb3 0002 call.w SEQEXPIRED
cbdo cb3 0002 call.w SEQSETPLAYINGSEQ 0001
cbdo cb3 0002 call.w SEQSETSRCCLOCK 0000
cbdo cb3 0002 ret 0001
call.w SEQPLAYSTART cb3
cbdo -
call.w SEQEXPIRED
call.d SEQGETNOW 0001
sleep 100
call.w SEQSETSRCCLOCK 0000
call.w SEQDESTROYSEQ 0001
echo == SeqPlayStop from the callback: it answers 1, the stop output goes out, and the engine is stopped; the start call goes on asking the callback (which answers 0 for 300 ms more) and then returns 0, with no more output
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 00 00 00 90 10 40 0a 00
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQINSEVT 0100 @2
fill 2 0 28 00 00 90 11 40 0a 00
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQINSEVT 0100 @2
fill 2 0 50 00 00 90 12 40 0a 00
call.d SEQSEEK 0100 0000 d:00000002
call.w SEQINSEVT 0100 @2
fill 2 0 78 00 00 90 13 40 0a 00
call.d SEQSEEK 0100 0000 d:00000003
call.w SEQINSEVT 0100 @2
call.w SEQSETSTREAMPARAM 0100 0007 d:00000000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
call.w SEQSETSRCCLOCK 0001
cbret 0
cbmask 6 merge
cbdo cb3 0002 call.w SEQPLAYSTOP
cbdo cb3 0002 call.w SEQEXPIRED
cbretafter 300 1
call.w SEQPLAYSTART cb3
cbdo -
cbret 1
call.w SEQEXPIRED
call.d SEQGETNOW 0001
sleep 100
call.w SEQSETSRCCLOCK 0000
call.w SEQDESTROYSEQ 0001
@close

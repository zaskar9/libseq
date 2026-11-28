#! input TAKE.TXT
#! secs 60
# SeqIdle ends a take whose playback has ended by itself.
@open
buf 0 16
buf 1 16
buf 2 64
echo == a take with the auto-stop at tick 100 (500 ms): the take records on; SeqIdle at 1000 ms ends the playback and the take: its stream is filled, SeqRecordStop answers 0, and the metronome is off (parameter 14)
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
fill 2 0 a0 00 00 90 14 40 0a 00
call.d SEQSEEK 0100 0000 d:00000004
call.w SEQINSEVT 0100 @2
fill 2 0 c8 00 00 90 15 40 0a 00
call.d SEQSEEK 0100 0000 d:00000005
call.w SEQINSEVT 0100 @2
fill 2 0 f0 00 00 90 16 40 0a 00
call.d SEQSEEK 0100 0000 d:00000006
call.w SEQINSEVT 0100 @2
fill 2 0 18 01 00 90 17 40 0a 00
call.d SEQSEEK 0100 0000 d:00000007
call.w SEQINSEVT 0100 @2
call.w SEQSETSTREAMPARAM 0100 0007 d:00000000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
call.w SEQSETSEQPARAM 0001 0017 d:00000001
call.w SEQSETSEQPARAM 0001 001b d:00000064
sleep 200
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 1000
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
call.d SEQSTREAMLEN 0101
call.w SEQIDLE
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
call.d SEQSTREAMLEN 0101
sleep 800
call.w SEQRECORDSTOP
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
fill 1 0 00 00
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
dump 1 0 2
call.d SEQSTREAMLEN 0101
call.d SEQSEEK 0101 0000 d:00000000
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @0
dump 0 0 8
call.w SEQNXTEVT 0101
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @0
dump 0 0 8
call.w SEQNXTEVT 0101
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @0
dump 0 0 8
call.w SEQNXTEVT 0101
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @0
dump 0 0 8
call.w SEQNXTEVT 0101
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @0
dump 0 0 8
call.w SEQNXTEVT 0101
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @0
dump 0 0 8
call.w SEQNXTEVT 0101
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @0
dump 0 0 8
call.w SEQNXTEVT 0101
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @0
dump 0 0 8
call.w SEQNXTEVT 0101
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @0
dump 0 0 8
call.w SEQNXTEVT 0101
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @0
dump 0 0 8
call.w SEQNXTEVT 0101
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @0
dump 0 0 8
call.w SEQNXTEVT 0101
sleep 100
call.w SEQDESTROYSEQ 0001
echo == the same, then a playback from where the take stopped: an ordinary playback past the stop time, nothing recorded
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
fill 2 0 a0 00 00 90 14 40 0a 00
call.d SEQSEEK 0100 0000 d:00000004
call.w SEQINSEVT 0100 @2
fill 2 0 c8 00 00 90 15 40 0a 00
call.d SEQSEEK 0100 0000 d:00000005
call.w SEQINSEVT 0100 @2
fill 2 0 f0 00 00 90 16 40 0a 00
call.d SEQSEEK 0100 0000 d:00000006
call.w SEQINSEVT 0100 @2
fill 2 0 18 01 00 90 17 40 0a 00
call.d SEQSEEK 0100 0000 d:00000007
call.w SEQINSEVT 0100 @2
call.w SEQSETSTREAMPARAM 0100 0007 d:00000000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
call.w SEQSETSEQPARAM 0001 0017 d:00000001
call.w SEQSETSEQPARAM 0001 001b d:00000064
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 1000
call.w SEQIDLE
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
@play
sleep 300
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
@stop
fill 1 0 00 00
call.w SEQRECORDCLEANUP 0001 0000 0000 @1
dump 1 0 2
sleep 100
call.w SEQDESTROYSEQ 0001
@close

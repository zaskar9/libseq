#! input SYNCPOS.TXT
#! secs 60
#! irq
# MIDI sync: where a playback and a take begin after a Song Position.
@open
buf 0 16
buf 1 16
buf 2 64
echo == a playback, Now 200 at the start call; Song Position 4 while the start waits, then Start: Now is 0 and the clocks count from 0, but the streams stay at the Song Position: the notes at 0, 40 and 80 do not play, the one at 120 plays when the clocks come there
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
call.w SEQSETSRCCLOCK 0001
call.d SEQSETNOW 0001 d:000000c8
sleep 300
@play
call.w SEQEXPIRED
call.d SEQGETNOW 0001
sleep 1800
call.w SEQEXPIRED
call.d SEQGETNOW 0001
@stop
sleep 100
call.w SEQDESTROYSEQ 0001
echo == a take; Song Position 4, then Continue: the take begins at tick 120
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
call.w SEQSETSRCCLOCK 0001
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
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
sleep 100
call.w SEQDESTROYSEQ 0001
echo == a take; Song Position 4, then Start: the take begins at tick 0, with the streams at 120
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
call.w SEQSETSRCCLOCK 0001
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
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
sleep 100
call.w SEQDESTROYSEQ 0001
echo == a take that punches into the stream from tick 40 up to 100, on MIDI clock: as on the internal timer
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
call.w SEQSETSRCCLOCK 0001
call.w SEQRECORDSTART 0100 d:00000028 d:00000064 null
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
sleep 1500
call.w SEQRECORDSTOP
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
fill 1 0 00 00
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
dump 1 0 2
call.d SEQSTREAMLEN 0102
call.d SEQSEEK 0102 0000 d:00000000
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @0
dump 0 0 8
call.w SEQNXTEVT 0102
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @0
dump 0 0 8
call.w SEQNXTEVT 0102
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @0
dump 0 0 8
call.w SEQNXTEVT 0102
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @0
dump 0 0 8
call.w SEQNXTEVT 0102
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @0
dump 0 0 8
call.w SEQNXTEVT 0102
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @0
dump 0 0 8
call.w SEQNXTEVT 0102
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @0
dump 0 0 8
call.w SEQNXTEVT 0102
call.d SEQSTREAMLEN 0100
call.d SEQSEEK 0100 0000 d:00000000
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.w SEQNXTEVT 0100
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.w SEQNXTEVT 0100
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.w SEQNXTEVT 0100
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.w SEQNXTEVT 0100
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.w SEQNXTEVT 0100
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.w SEQNXTEVT 0100
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.w SEQNXTEVT 0100
sleep 100
call.w SEQSETSRCCLOCK 0000
call.w SEQDESTROYSEQ 0001
@close

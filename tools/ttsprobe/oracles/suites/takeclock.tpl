#! input TAKE.TXT
#! secs 120
# A take keeps time by itself and is in a buffer until SeqRecordStop.
@open
buf 0 16
buf 1 16
buf 2 64
cbret 0
cbyield 1
echo == the take is not in its stream before SeqRecordStop: the count grows, the stream's length is 0
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 00 00 00 90 10 40 0a 00
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQINSEVT 0100 @2
fill 2 0 3c 00 00 90 11 40 0a 00
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQINSEVT 0100 @2
fill 2 0 78 00 00 90 12 40 0a 00
call.d SEQSEEK 0100 0000 d:00000002
call.w SEQINSEVT 0100 @2
fill 2 0 b4 00 00 90 13 40 0a 00
call.d SEQSEEK 0100 0000 d:00000003
call.w SEQINSEVT 0100 @2
fill 2 0 f0 00 00 90 14 40 0a 00
call.d SEQSEEK 0100 0000 d:00000004
call.w SEQINSEVT 0100 @2
fill 2 0 2c 01 00 90 15 40 0a 00
call.d SEQSEEK 0100 0000 d:00000005
call.w SEQINSEVT 0100 @2
fill 2 0 68 01 00 90 16 40 0a 00
call.d SEQSEEK 0100 0000 d:00000006
call.w SEQINSEVT 0100 @2
fill 2 0 a4 01 00 90 17 40 0a 00
call.d SEQSEEK 0100 0000 d:00000007
call.w SEQINSEVT 0100 @2
call.w SEQSETSTREAMPARAM 0100 0007 d:00000000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
sleep 300
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 500
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
call.d SEQSTREAMLEN 0100
call.d SEQSTREAMLEN 0101
call.w SEQRECORDSTOP
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
call.d SEQSTREAMLEN 0100
call.d SEQSTREAMLEN 0101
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
sleep 100
call.w SEQDESTROYSEQ 0001
echo ==== the take has a clock of its own: the time of the last message recorded, and the ticks since
echo == SeqSetNow to 800 after 500 ms: Now moves, the take's times go on as before
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 00 00 00 90 10 40 0a 00
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQINSEVT 0100 @2
fill 2 0 3c 00 00 90 11 40 0a 00
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQINSEVT 0100 @2
fill 2 0 78 00 00 90 12 40 0a 00
call.d SEQSEEK 0100 0000 d:00000002
call.w SEQINSEVT 0100 @2
fill 2 0 b4 00 00 90 13 40 0a 00
call.d SEQSEEK 0100 0000 d:00000003
call.w SEQINSEVT 0100 @2
fill 2 0 f0 00 00 90 14 40 0a 00
call.d SEQSEEK 0100 0000 d:00000004
call.w SEQINSEVT 0100 @2
fill 2 0 2c 01 00 90 15 40 0a 00
call.d SEQSEEK 0100 0000 d:00000005
call.w SEQINSEVT 0100 @2
fill 2 0 68 01 00 90 16 40 0a 00
call.d SEQSEEK 0100 0000 d:00000006
call.w SEQINSEVT 0100 @2
fill 2 0 a4 01 00 90 17 40 0a 00
call.d SEQSEEK 0100 0000 d:00000007
call.w SEQINSEVT 0100 @2
call.w SEQSETSTREAMPARAM 0100 0007 d:00000000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 500
call.d SEQSETNOW 0001 d:00000320
sleep 500
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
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
echo == the auto-shuttle from 0 to 120: Now wraps, the take's times do not
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 00 00 00 90 10 40 0a 00
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQINSEVT 0100 @2
fill 2 0 3c 00 00 90 11 40 0a 00
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQINSEVT 0100 @2
fill 2 0 78 00 00 90 12 40 0a 00
call.d SEQSEEK 0100 0000 d:00000002
call.w SEQINSEVT 0100 @2
fill 2 0 b4 00 00 90 13 40 0a 00
call.d SEQSEEK 0100 0000 d:00000003
call.w SEQINSEVT 0100 @2
fill 2 0 f0 00 00 90 14 40 0a 00
call.d SEQSEEK 0100 0000 d:00000004
call.w SEQINSEVT 0100 @2
fill 2 0 2c 01 00 90 15 40 0a 00
call.d SEQSEEK 0100 0000 d:00000005
call.w SEQINSEVT 0100 @2
fill 2 0 68 01 00 90 16 40 0a 00
call.d SEQSEEK 0100 0000 d:00000006
call.w SEQINSEVT 0100 @2
fill 2 0 a4 01 00 90 17 40 0a 00
call.d SEQSEEK 0100 0000 d:00000007
call.w SEQINSEVT 0100 @2
call.w SEQSETSTREAMPARAM 0100 0007 d:00000000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
call.w SEQSETSEQPARAM 0001 0018 d:00000001
call.w SEQSETSEQPARAM 0001 0019 d:00000001
call.w SEQSETSEQPARAM 0001 001a d:00000000
call.w SEQSETSEQPARAM 0001 0017 d:00000001
call.w SEQSETSEQPARAM 0001 001b d:00000078
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 1500
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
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
echo == a tempo change in the take (60 bpm from tick 100)
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 00 00 00 90 10 40 0a 00
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQINSEVT 0100 @2
fill 2 0 3c 00 00 90 11 40 0a 00
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQINSEVT 0100 @2
fill 2 0 78 00 00 90 12 40 0a 00
call.d SEQSEEK 0100 0000 d:00000002
call.w SEQINSEVT 0100 @2
fill 2 0 b4 00 00 90 13 40 0a 00
call.d SEQSEEK 0100 0000 d:00000003
call.w SEQINSEVT 0100 @2
fill 2 0 f0 00 00 90 14 40 0a 00
call.d SEQSEEK 0100 0000 d:00000004
call.w SEQINSEVT 0100 @2
fill 2 0 2c 01 00 90 15 40 0a 00
call.d SEQSEEK 0100 0000 d:00000005
call.w SEQINSEVT 0100 @2
fill 2 0 68 01 00 90 16 40 0a 00
call.d SEQSEEK 0100 0000 d:00000006
call.w SEQINSEVT 0100 @2
fill 2 0 a4 01 00 90 17 40 0a 00
call.d SEQSEEK 0100 0000 d:00000007
call.w SEQINSEVT 0100 @2
call.w SEQSETSTREAMPARAM 0100 0007 d:00000000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
call.w SEQINSTEMPO 0001 d:00000064 1770
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 1500
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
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
echo == SeqRecordEvent 25 ms after SeqSetNow to 800: the event is recorded at Now, and the take's clock is as before; SeqSetRecCount keeps the first 8
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 00 00 00 90 10 40 0a 00
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQINSEVT 0100 @2
fill 2 0 3c 00 00 90 11 40 0a 00
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQINSEVT 0100 @2
fill 2 0 78 00 00 90 12 40 0a 00
call.d SEQSEEK 0100 0000 d:00000002
call.w SEQINSEVT 0100 @2
fill 2 0 b4 00 00 90 13 40 0a 00
call.d SEQSEEK 0100 0000 d:00000003
call.w SEQINSEVT 0100 @2
fill 2 0 f0 00 00 90 14 40 0a 00
call.d SEQSEEK 0100 0000 d:00000004
call.w SEQINSEVT 0100 @2
fill 2 0 2c 01 00 90 15 40 0a 00
call.d SEQSEEK 0100 0000 d:00000005
call.w SEQINSEVT 0100 @2
fill 2 0 68 01 00 90 16 40 0a 00
call.d SEQSEEK 0100 0000 d:00000006
call.w SEQINSEVT 0100 @2
fill 2 0 a4 01 00 90 17 40 0a 00
call.d SEQSEEK 0100 0000 d:00000007
call.w SEQINSEVT 0100 @2
call.w SEQSETSTREAMPARAM 0100 0007 d:00000000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 500
call.d SEQSETNOW 0001 d:00000320
sleep 25
fill 2 0 11 22 33 b0 07 55 00 00
call.w SEQRECORDEVENT @2
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
sleep 475
call.w SEQSETRECCOUNT d:00000008
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
sleep 300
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
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @0
dump 0 0 8
call.w SEQNXTEVT 0101
sleep 100
call.w SEQDESTROYSEQ 0001
@close

#! input TAKE.TXT
#! secs 120
# SeqPlayStop during a take stops the playback and not the take; SeqPlayStart goes on with it.
@open
buf 0 16
buf 1 16
buf 2 64
cbret 0
cbyield 1
echo == SeqPlayStop after 1 s of a take: the playback stops, the take stays (not expired) and takes no input; a second SeqPlayStop, SeqRecordStop and SeqRecordStart answer 0; SeqIdle changes nothing; the cleanup gives the take's stream, still empty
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
sleep 200
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 1000
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
@stop
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
sleep 500
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
@stop
call.w SEQRECORDSTOP
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
call.w SEQIDLE
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
fill 1 0 00 00
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
dump 1 0 2
call.d SEQSTREAMLEN 0100
call.d SEQSTREAMLEN 0101
sleep 300
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
@play
call.w SEQRECORDSTOP
fill 1 0 00 00
call.w SEQRECORDCLEANUP 0001 0000 0000 @1
dump 1 0 2
sleep 100
call.w SEQDESTROYSEQ 0001
echo == SeqPlayStart after 500 ms: the playback starts again from Now and the take goes on, 2 ticks after its last message; what came in between is not in it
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
sleep 1000
@stop
sleep 500
@play
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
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
echo == the same with SeqSetNow to 800 before the start: the playback goes on from there, the take's times are the same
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
sleep 1000
@stop
sleep 500
call.d SEQSETNOW 0001 d:00000320
@play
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
echo == stopped for 3 s: the take's counter runs out twice, and the take goes on 480 ticks later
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
sleep 1000
@stop
sleep 3000
@play
sleep 500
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
echo == a take with a count-in: the start after the stop has none, and its callback is not called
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
call.w SEQSETSEQPARAM 0001 0010 d:00000001
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 cb3
sleep 500
@stop
sleep 500
call.w SEQPLAYSTART cb3
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
sleep 500
call.w SEQRECORDSTOP
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
fill 1 0 00 00
call.w SEQRECORDCLEANUP 0001 0000 0000 @1
dump 1 0 2
sleep 100
call.w SEQDESTROYSEQ 0001
echo == the cleanup (keep) while the take is stopped, then SeqPlayStart and SeqRecordStop: the stream that was given is filled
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
@stop
fill 1 0 00 00
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
dump 1 0 2
call.d SEQSTREAMLEN 0100
call.d SEQSTREAMLEN 0101
sleep 300
@play
sleep 500
call.w SEQRECORDSTOP
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
call.d SEQSTREAMLEN 0100
call.d SEQSTREAMLEN 0101
fill 1 0 00 00
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
dump 1 0 2
call.d SEQSTREAMLEN 0100
call.d SEQSTREAMLEN 0101
call.w SEQCREATESTREAM 0001 0000 0000
sleep 100
call.w SEQDESTROYSEQ 0001
echo ==== the metronome: the stop and the start are a playback's (parameter 13)
echo == 14 set, 13 not: the stop leaves the metronome on, and the start leaves it as it is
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
call.w SEQSETSEQPARAM 0001 000d d:00000000
call.w SEQSETSEQPARAM 0001 000e d:00000001
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 1000
@stop
sleep 1500
@play
sleep 1500
call.w SEQRECORDSTOP
fill 1 0 00 00
call.w SEQRECORDCLEANUP 0001 0000 0000 @1
dump 1 0 2
sleep 700
call.w SEQDESTROYSEQ 0001
echo == both set: the stop turns it off, the start sets it to Now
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
call.w SEQSETSEQPARAM 0001 000d d:00000001
call.w SEQSETSEQPARAM 0001 000e d:00000001
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 1000
@stop
sleep 1500
@play
sleep 1500
call.w SEQRECORDSTOP
fill 1 0 00 00
call.w SEQRECORDCLEANUP 0001 0000 0000 @1
dump 1 0 2
sleep 700
call.w SEQDESTROYSEQ 0001
echo == 13 set, 14 not: the start turns it on, and SeqRecordStop leaves it on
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
call.w SEQSETSEQPARAM 0001 000d d:00000001
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 1000
@stop
sleep 1500
@play
sleep 1500
call.w SEQRECORDSTOP
fill 1 0 00 00
call.w SEQRECORDCLEANUP 0001 0000 0000 @1
dump 1 0 2
sleep 1300
@play
@stop
call.w SEQDESTROYSEQ 0001
@close

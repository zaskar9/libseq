#! input TAKESPLT.TXT
#! secs 60
# SeqRecordCleanup's third word: when it is not 0, the pointer is a table of 16 stream handles, and the take is split by channel.
@open
buf 1 32
buf 2 64
cbret 1
echo == third word 1, an empty table: a stream for every channel that has events (channels 1, 2 and 10), in the order they first appear; the take's stream is gone
call.w SEQCREATESEQ 0000 0000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 000d d:00000000
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
sleep 200
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 600
call.w SEQRECORDSTOP
fill 1 0 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
call.w SEQRECORDCLEANUP 0001 0001 0001 @1
dump 1 0 32
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
call.d SEQSTREAMLEN 0101
call.d SEQGETSTREAMPARAM 0101 0007
call.d SEQSEEK 0101 0000 d:00000000
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @2
dump 2 0 8
call.d SEQSEEK 0101 0000 d:00000001
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @2
dump 2 0 8
call.d SEQSEEK 0101 0000 d:00000002
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0101 @2
dump 2 0 8
call.d SEQSTREAMLEN 0102
call.d SEQGETSTREAMPARAM 0102 0007
call.d SEQSEEK 0102 0000 d:00000000
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSEEK 0102 0000 d:00000001
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSEEK 0102 0000 d:00000002
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSEEK 0102 0000 d:00000003
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSEEK 0102 0000 d:00000004
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSEEK 0102 0000 d:00000005
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSTREAMLEN 0103
call.d SEQGETSTREAMPARAM 0103 0007
call.d SEQSEEK 0103 0000 d:00000000
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0103 @2
dump 2 0 8
call.d SEQSEEK 0103 0000 d:00000001
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0103 @2
dump 2 0 8
call.d SEQSEEK 0103 0000 d:00000002
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0103 @2
dump 2 0 8
call.w SEQDESTROYSEQ 0001
sleep 250
echo == third word 1, channel 2 has a stream already (0x0100, muted, with two events): the take's events of channel 2 go into it in time order, after events at the same time, and it is not muted any more
call.w SEQCREATESEQ 0000 0000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 000d d:00000000
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 05 00 00 91 30 40 0a 00
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQINSEVT 0100 @2
fill 2 0 3c 00 00 91 31 40 0a 00
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQINSEVT 0100 @2
call.w SEQSETSTREAMPARAM 0100 0007 d:00000001
sleep 150
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 600
call.w SEQRECORDSTOP
fill 1 0 00 00 00 01 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
call.w SEQRECORDCLEANUP 0001 0001 0001 @1
dump 1 0 32
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
call.d SEQSTREAMLEN 0100
call.d SEQGETSTREAMPARAM 0100 0007
call.d SEQSEEK 0100 0000 d:00000000
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.d SEQSEEK 0100 0000 d:00000001
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.d SEQSEEK 0100 0000 d:00000002
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.d SEQSEEK 0100 0000 d:00000003
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.d SEQSEEK 0100 0000 d:00000004
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.d SEQSEEK 0100 0000 d:00000005
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.d SEQSEEK 0100 0000 d:00000006
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.d SEQSEEK 0100 0000 d:00000007
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.d SEQSTREAMLEN 0102
call.d SEQGETSTREAMPARAM 0102 0007
call.d SEQSEEK 0102 0000 d:00000000
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSEEK 0102 0000 d:00000001
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSEEK 0102 0000 d:00000002
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSTREAMLEN 0103
call.d SEQGETSTREAMPARAM 0103 0007
call.d SEQSEEK 0103 0000 d:00000000
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0103 @2
dump 2 0 8
call.d SEQSEEK 0103 0000 d:00000001
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0103 @2
dump 2 0 8
call.d SEQSEEK 0103 0000 d:00000002
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0103 @2
dump 2 0 8
call.w SEQDESTROYSEQ 0001
sleep 250
echo == third word 0: the pointer is one handle (0x0100, muted, with one event); the whole take is merged into it, and the new stream is not muted
call.w SEQCREATESEQ 0000 0000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 000d d:00000000
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 05 00 00 91 30 40 0a 00
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQINSEVT 0100 @2
call.w SEQSETSTREAMPARAM 0100 0007 d:00000001
sleep 150
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 600
call.w SEQRECORDSTOP
fill 1 0 00 01 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
dump 1 0 32
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
call.d SEQSTREAMLEN 0102
call.d SEQGETSTREAMPARAM 0102 0007
call.d SEQSEEK 0102 0000 d:00000000
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSEEK 0102 0000 d:00000001
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSEEK 0102 0000 d:00000002
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSEEK 0102 0000 d:00000003
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSEEK 0102 0000 d:00000004
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSEEK 0102 0000 d:00000005
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSEEK 0102 0000 d:00000006
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.d SEQSEEK 0102 0000 d:00000007
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0102 @2
dump 2 0 8
call.w SEQDESTROYSEQ 0001
sleep 250
echo == third word 0, the handle is 0: the take's stream is the answer
call.w SEQCREATESEQ 0000 0000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 000d d:00000000
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
sleep 150
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 600
call.w SEQRECORDSTOP
fill 1 0 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
dump 1 0 32
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
call.d SEQSTREAMLEN 0100
call.d SEQGETSTREAMPARAM 0100 0007
call.d SEQSEEK 0100 0000 d:00000000
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.d SEQSEEK 0100 0000 d:00000001
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.d SEQSEEK 0100 0000 d:00000002
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.d SEQSEEK 0100 0000 d:00000003
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.d SEQSEEK 0100 0000 d:00000004
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.d SEQSEEK 0100 0000 d:00000005
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.d SEQSEEK 0100 0000 d:00000006
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
call.w SEQDESTROYSEQ 0001
sleep 250
echo == keep 0, third word 1: the take is discarded, the table is not touched
call.w SEQCREATESEQ 0000 0000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 000d d:00000000
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
sleep 150
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
sleep 600
call.w SEQRECORDSTOP
fill 1 0 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
call.w SEQRECORDCLEANUP 0001 0000 0001 @1
dump 1 0 32
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
call.w SEQDESTROYSEQ 0001
sleep 250
@close

#! input TAKEMTC.TXT
#! secs 40
#! irq
# A take with MIDI Time Code as the clock source.
@open
buf 0 16
buf 1 16
cbyield 1
cbret 0
cbmask 2 merge
echo == a take with time code as the source, parameter 16 set: the start chases the code as a playback's does and returns when it has locked; no count-in; the take begins at the start position and follows the code's ticks; when the code ends, SeqIdle ends the playback and the take
@load ENG_ORDR.WRK
call.w SEQSETSRCCLOCK 0003
call.w SEQSETFPS 0001 0019
call.w SEQSETSEQPARAM 0001 0010 d:00000001
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
call.d SEQSTREAMLEN 0100
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 cb3
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
idle 300
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQRECCOUNT
call.d SEQSTREAMLEN 0101
idle 1200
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
call.w SEQSETSRCCLOCK 0000
call.w SEQDESTROYSEQ 0001
@close

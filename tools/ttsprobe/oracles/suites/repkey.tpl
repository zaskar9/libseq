#! input REPKEY.TXT
#! secs 40
# Recording a key that is held more than once: which note a note-off ends.
@open
call.w SEQCREATESEQ 0000 0000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
sleep 800
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
cbret 0
cbyield 1
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
idle 2800
call.w SEQRECORDSTOP
call.d SEQRECCOUNT
buf 1 16
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
dump 1 0 2
call.d SEQSTREAMLEN 0100
buf 0 16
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
@close

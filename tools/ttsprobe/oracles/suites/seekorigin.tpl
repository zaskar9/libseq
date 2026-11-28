# SeqSeek's second word is where the offset counts from: 0 the start, 1 the cursor, 2 the end.
@open
buf 2 64
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 00 00 00 90 30 40 0a 00
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQINSEVT 0100 @2
fill 2 0 0a 00 00 90 31 40 0a 00
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQINSEVT 0100 @2
fill 2 0 14 00 00 90 32 40 0a 00
call.d SEQSEEK 0100 0000 d:00000002
call.w SEQINSEVT 0100 @2
fill 2 0 1e 00 00 90 33 40 0a 00
call.d SEQSEEK 0100 0000 d:00000003
call.w SEQINSEVT 0100 @2
fill 2 0 28 00 00 90 34 40 0a 00
call.d SEQSEEK 0100 0000 d:00000004
call.w SEQINSEVT 0100 @2
echo == 0: from the start; past the end gives the end (5 events)
call.d SEQSEEK 0100 0000 d:00000002
call.d SEQTELL 0100
call.d SEQSEEK 0100 0000 d:00000009
call.d SEQTELL 0100
call.d SEQSEEK 0100 0000 d:00000005
call.d SEQTELL 0100
echo == 1: from the cursor, forward; past the end gives the end
call.d SEQSEEK 0100 0000 d:00000001
call.d SEQSEEK 0100 0001 d:00000002
call.d SEQTELL 0100
call.d SEQSEEK 0100 0001 d:00000000
call.d SEQTELL 0100
call.d SEQSEEK 0100 0001 d:00000009
call.d SEQTELL 0100
echo == 1: back by one (the offset is added as 32 bits and wraps); from index 0 that is past the end
call.d SEQSEEK 0100 0000 d:00000003
call.d SEQSEEK 0100 0001 d:ffffffff
call.d SEQTELL 0100
call.d SEQSEEK 0100 0001 d:fffffffe
call.d SEQTELL 0100
call.d SEQSEEK 0100 0001 d:ffffffff
call.d SEQTELL 0100
call.d SEQSEEK 0100 0001 d:ffffffff
call.d SEQTELL 0100
echo == 2: back from the end; more than there is gives the start
call.d SEQSEEK 0100 0002 d:00000000
call.d SEQTELL 0100
call.d SEQSEEK 0100 0002 d:00000001
call.d SEQTELL 0100
call.d SEQSEEK 0100 0002 d:00000005
call.d SEQTELL 0100
call.d SEQSEEK 0100 0002 d:00000009
call.d SEQTELL 0100
echo == the event at the cursor after a seek from the end
call.d SEQSEEK 0100 0002 d:00000002
fill 2 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVT 0100 @2
dump 2 0 8
echo == any other value: the offset is the index, as it is
call.d SEQSEEK 0100 0003 d:00000002
call.d SEQTELL 0100
call.d SEQSEEK 0100 7fff d:00000004
call.d SEQTELL 0100
call.d SEQSEEK 0100 ffff d:00000001
call.d SEQTELL 0100
@close

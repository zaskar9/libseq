# A string event that is copied: the program's event procedure gets message 2 with the copy, for kinds registered
# without flag 2. SeqGetEvtCopy, SeqCloneStream, SeqInsertRange and SeqMergeStreams copy; what a refused copy (answer 0)
# leaves behind differs from function to function.
@open
buf 0 32
buf 1 32
buf 2 16
cbret 1
cbmask 6
call.w SEQCREATESEQ 0000 0000
call.w SEQREGISTEREVENTKIND "K0" cb4 d:00000000
call.w SEQREGISTEREVENTKIND "K1" cb4 d:00000001
call.w SEQREGISTEREVENTKIND "K2" cb4 d:00000002
cbdo cb4 0002 dumpcb 1 0 8
cbdo cb4 0003 dumpcb 1 0 8
echo == SeqInsEvt of string events tells nobody
call.w SEQCREATESTREAM 0001 0000 0000
let 1
fill 2 0 01 00 00 01 11 11 11 11
call.d SEQSEEK %1 0000 d:00000000
call.w SEQINSEVT %1 @2
fill 2 0 02 00 00 02 22 22 22 22
call.d SEQSEEK %1 0000 d:00000001
call.w SEQINSEVT %1 @2
fill 2 0 03 00 00 03 33 33 33 33
call.d SEQSEEK %1 0000 d:00000002
call.w SEQINSEVT %1 @2
fill 2 0 04 00 00 90 3c 40 78 00
call.d SEQSEEK %1 0000 d:00000003
call.w SEQINSEVT %1 @2
echo == SeqGetEvtCopy: kinds 1 (value 0) and 2 (value 1) are told, kind 3 (value 2) and a note are not
call.d SEQSEEK %1 0000 d:00000000
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVTCOPY %1 @0
dump 0 0 8
call.d SEQSEEK %1 0000 d:00000001
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVTCOPY %1 @0
dump 0 0 8
call.d SEQSEEK %1 0000 d:00000002
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVTCOPY %1 @0
dump 0 0 8
call.d SEQSEEK %1 0000 d:00000003
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVTCOPY %1 @0
dump 0 0 8
echo == SeqGetEvt tells nobody
call.d SEQSEEK %1 0000 d:00000000
call.w SEQGETEVT %1 @0
echo == the procedure gets the copy: what it changes there is in the copy and not in the stream
cbdo cb4 0002 fillcb 1 4 aa bb cc dd
call.w SEQGETEVTCOPY %1 @0
dump 0 0 8
call.w SEQGETEVT %1 @1
dump 1 0 8
cbdo -
cbret 1
cbdo cb4 0002 dumpcb 1 0 8
cbdo cb4 0003 dumpcb 1 0 8
echo == the procedure answers 0: SeqGetEvtCopy returns 0, the buffer has the copy
cbret 0
fill 0 0 ee ee ee ee ee ee ee ee
call.w SEQGETEVTCOPY %1 @0
dump 0 0 8
cbret 1
echo == SeqCloneStream copies the events with either flag; SeqDestroyStream frees the copies
call.w SEQCLONESTREAM 0001 %1 0001
let 2
call.d SEQSTREAMLEN %2
call.w SEQDESTROYSTREAM %2
call.w SEQCLONESTREAM 0001 %1 0000
let 2
call.d SEQSTREAMLEN %2
call.w SEQDESTROYSTREAM %2
echo == SeqInsertRange copies the source's events
call.w SEQCREATESTREAM 0001 0000 0000
let 2
fill 2 0 05 00 00 90 3c 40 78 00
call.d SEQSEEK %2 0000 d:00000000
call.w SEQINSEVT %2 @2
call.w SEQINSERTRANGE %2 d:00000000 %1
call.d SEQSTREAMLEN %2
call.d SEQSTREAMLEN %1
echo == SeqPutEvt over a string event tells nobody; SeqDelEvt and SeqDeleteRange free
call.d SEQSEEK %2 0000 d:00000000
fill 2 0 01 00 00 01 55 55 55 55
call.w SEQPUTEVT %2 @2
call.w SEQDELEVT %2
call.d SEQDELETERANGE %2 d:00000000 d:00000002
call.d SEQSTREAMLEN %2
echo == SeqAdoptStream moves a stream: nothing is copied
call.w SEQCREATESEQ 0000 0000
call.w SEQADOPTSTREAM 0002 %2
let 2
call.d SEQSTREAMLEN %2
call.w SEQADOPTSTREAM 0001 %2
let 2
echo == SeqMergeStreams copies both streams' events in the order of the new stream; streams to be destroyed are freed after that
call.w SEQCREATESTREAM 0001 0000 0000
let 3
fill 2 0 01 00 00 01 41 41 41 41
call.d SEQSEEK %3 0000 d:00000000
call.w SEQINSEVT %3 @2
fill 2 0 03 00 00 01 43 43 43 43
call.d SEQSEEK %3 0000 d:00000001
call.w SEQINSEVT %3 @2
call.w SEQCREATESTREAM 0001 0000 0000
let 4
fill 2 0 02 00 00 01 42 42 42 42
call.d SEQSEEK %4 0000 d:00000000
call.w SEQINSEVT %4 @2
fill 2 0 04 00 00 01 44 44 44 44
call.d SEQSEEK %4 0000 d:00000001
call.w SEQINSEVT %4 @2
call.w SEQMERGESTREAMS 0001 %3 0000 %4 0000 d:00000000
let 5
call.d SEQSTREAMLEN %5
call.w SEQMERGESTREAMS 0001 %3 0001 %4 0001 d:00000000
let 6
call.d SEQSTREAMLEN %6
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
echo == SeqMergeStreams, a alone, kept: copied
call.w SEQCREATESTREAM 0001 0000 0000
let 3
fill 2 0 01 00 00 01 61 61 61 61
call.d SEQSEEK %3 0000 d:00000000
call.w SEQINSEVT %3 @2
call.w SEQMERGESTREAMS 0001 %3 0000 0000 0000 d:00000000
let 5
call.d SEQSTREAMLEN %5
echo == SeqMergeStreams, a alone, to be destroyed: it moves over
call.w SEQCREATESTREAM 0001 0000 0000
let 3
fill 2 0 01 00 00 01 61 61 61 61
call.d SEQSEEK %3 0000 d:00000000
call.w SEQINSEVT %3 @2
call.w SEQMERGESTREAMS 0001 %3 0001 0000 0000 d:00000000
let 5
call.d SEQSTREAMLEN %5
echo == SeqMergeStreams, b alone, kept: copied
call.w SEQCREATESTREAM 0001 0000 0000
let 4
fill 2 0 02 00 00 01 62 62 62 62
call.d SEQSEEK %4 0000 d:00000000
call.w SEQINSEVT %4 @2
call.w SEQMERGESTREAMS 0001 0000 0000 %4 0000 d:00000000
let 5
call.d SEQSTREAMLEN %5
echo == SeqMergeStreams, b alone, to be destroyed: it moves over
call.w SEQCREATESTREAM 0001 0000 0000
let 4
fill 2 0 02 00 00 01 62 62 62 62
call.d SEQSEEK %4 0000 d:00000000
call.w SEQINSEVT %4 @2
call.w SEQMERGESTREAMS 0001 0000 0000 %4 0001 d:00000000
let 5
call.d SEQSTREAMLEN %5
echo == SeqMergeStreams, a with an empty b, both kept
call.w SEQCREATESTREAM 0001 0000 0000
let 3
fill 2 0 01 00 00 01 61 61 61 61
call.d SEQSEEK %3 0000 d:00000000
call.w SEQINSEVT %3 @2
call.w SEQCREATESTREAM 0001 0000 0000
let 4
call.w SEQMERGESTREAMS 0001 %3 0000 %4 0000 d:00000000
let 5
call.d SEQSTREAMLEN %5
echo == SeqMergeStreams, a with an empty b, both to be destroyed
call.w SEQCREATESTREAM 0001 0000 0000
let 3
fill 2 0 01 00 00 01 61 61 61 61
call.d SEQSEEK %3 0000 d:00000000
call.w SEQINSEVT %3 @2
call.w SEQCREATESTREAM 0001 0000 0000
let 4
call.w SEQMERGESTREAMS 0001 %3 0001 %4 0001 d:00000000
let 5
call.d SEQSTREAMLEN %5
echo == SeqMergeStreams, an empty a with b, both kept
call.w SEQCREATESTREAM 0001 0000 0000
let 3
call.w SEQCREATESTREAM 0001 0000 0000
let 4
fill 2 0 02 00 00 01 62 62 62 62
call.d SEQSEEK %4 0000 d:00000000
call.w SEQINSEVT %4 @2
call.w SEQMERGESTREAMS 0001 %3 0000 %4 0000 d:00000000
let 5
call.d SEQSTREAMLEN %5
echo == SeqMergeStreams, an empty a with b, both to be destroyed
call.w SEQCREATESTREAM 0001 0000 0000
let 3
call.w SEQCREATESTREAM 0001 0000 0000
let 4
fill 2 0 02 00 00 01 62 62 62 62
call.d SEQSEEK %4 0000 d:00000000
call.w SEQINSEVT %4 @2
call.w SEQMERGESTREAMS 0001 %3 0001 %4 0001 d:00000000
let 5
call.d SEQSTREAMLEN %5
echo == the streams so far
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
echo == SeqCloneStream, the third copy refused: the two before it are freed, there is no new stream
call.w SEQCREATESTREAM 0001 0000 0000
let 3
fill 2 0 01 00 00 01 71 71 71 71
call.d SEQSEEK %3 0000 d:00000000
call.w SEQINSEVT %3 @2
fill 2 0 03 00 00 01 73 73 73 73
call.d SEQSEEK %3 0000 d:00000001
call.w SEQINSEVT %3 @2
fill 2 0 05 00 00 01 75 75 75 75
call.d SEQSEEK %3 0000 d:00000002
call.w SEQINSEVT %3 @2
call.w SEQCREATESTREAM 0001 0000 0000
let 4
fill 2 0 02 00 00 01 72 72 72 72
call.d SEQSEEK %4 0000 d:00000000
call.w SEQINSEVT %4 @2
fill 2 0 04 00 00 01 74 74 74 74
call.d SEQSEEK %4 0000 d:00000001
call.w SEQINSEVT %4 @2
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
cbret 0
cbdo1 cb4 0002 ret 0001
cbdo1 cb4 0002 cbdo1 cb4 0002 ret 0001
call.w SEQCLONESTREAM 0001 %3 0000
cbdo -
cbret 1
cbdo cb4 0002 dumpcb 1 0 8
cbdo cb4 0003 dumpcb 1 0 8
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
echo == SeqMergeStreams, both kept, the third copy refused: all three copies are freed, the streams stay
cbret 0
cbdo1 cb4 0002 ret 0001
cbdo1 cb4 0002 cbdo1 cb4 0002 ret 0001
call.w SEQMERGESTREAMS 0001 %3 0000 %4 0000 d:00000000
cbdo -
cbret 1
cbdo cb4 0002 dumpcb 1 0 8
cbdo cb4 0003 dumpcb 1 0 8
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
call.d SEQSTREAMLEN %3
call.d SEQSTREAMLEN %4
echo == SeqInsertRange into a stream with events, the third copy refused: the two copies are freed twice, and the destination is gone, its own string event not freed
call.w SEQCREATESTREAM 0001 0000 0000
let 5
fill 2 0 06 00 00 01 76 76 76 76
call.d SEQSEEK %5 0000 d:00000000
call.w SEQINSEVT %5 @2
fill 2 0 07 00 00 90 3c 40 78 00
call.d SEQSEEK %5 0000 d:00000001
call.w SEQINSEVT %5 @2
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
cbret 0
cbdo1 cb4 0002 ret 0001
cbdo1 cb4 0002 cbdo1 cb4 0002 ret 0001
call.w SEQINSERTRANGE %5 d:00000000 %3
cbdo -
cbret 1
cbdo cb4 0002 dumpcb 1 0 8
cbdo cb4 0003 dumpcb 1 0 8
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
call.d SEQSTREAMLEN %3
echo == SeqInsertRange into an empty stream, the second copy refused: the copy is freed once, and the destination is gone
call.w SEQCREATESTREAM 0001 0000 0000
let 5
cbret 0
cbdo1 cb4 0002 ret 0001
call.w SEQINSERTRANGE %5 d:00000000 %3
cbdo -
cbret 1
cbdo cb4 0002 dumpcb 1 0 8
cbdo cb4 0003 dumpcb 1 0 8
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
echo == SeqMergeStreams, both to be destroyed, the second copy refused: the copies are freed, and then both streams go all the same
cbret 0
cbdo1 cb4 0002 ret 0001
call.w SEQMERGESTREAMS 0001 %3 0001 %4 0001 d:00000000
cbdo -
cbret 1
cbdo cb4 0002 dumpcb 1 0 8
cbdo cb4 0003 dumpcb 1 0 8
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
@close

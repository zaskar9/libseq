#! secs 20
# A stream's name: none until it is given one, and none again after an empty one.
@open
buf 2 64
echo == four streams: no name set; an empty name set (SeqSetStreamName answers 0); the name X; the name Y and then an empty name. The file that is saved has a name chunk for the third stream only
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
call.w SEQSETSTREAMNAME 0101 ""
call.w SEQSETSTREAMNAME 0102 "X"
call.w SEQSETSTREAMNAME 0103 "Y"
call.w SEQSETSTREAMNAME 0103 ""
fill 2 0 00 00 00 90 3c 40 0a 00
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQINSEVT 0100 @2
call.d SEQSEEK 0101 0000 d:00000000
call.w SEQINSEVT 0101 @2
call.d SEQSEEK 0102 0000 d:00000000
call.w SEQINSEVT 0102 @2
call.d SEQSEEK 0103 0000 d:00000000
call.w SEQINSEVT 0103 @2
@save 0001 NAMELESS.WRK
@close

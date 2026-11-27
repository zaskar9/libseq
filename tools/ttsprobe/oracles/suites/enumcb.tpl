#! secs 30
# The enumerations and their callbacks: the callback's result is not used, and each step reads the streams, banks or map
# as they are then, so what a callback destroys is left out and what it creates is visited.
@open
@load ENG_SYSX.WRK
call.w SEQCREATESTREAM 0001 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
@load ENG_TMPO.WRK
echo == the callback returns 0
cbret 0
call.w SEQENUMSTREAMS 0001 cb4 d:00050007
call.w SEQENUMSYSXBANKS 0001 cb4 d:00050007
call.w SEQENUMTEMPOS 0002 d:00000000 d:ffffffff cb4 d:00050007
call.w SEQENUMMETERS 0002 0000 ffff cb4 d:00050007
echo == the callback returns ffff
cbret ffff
call.w SEQENUMSTREAMS 0001 cb4 d:00050007
call.w SEQENUMSYSXBANKS 0001 cb4 d:00050007
call.w SEQENUMTEMPOS 0002 d:00000000 d:ffffffff cb4 d:00050007
call.w SEQENUMMETERS 0002 0000 ffff cb4 d:00050007
cbret 1
echo == streams: the first callback destroys 0101 and creates one
cbdo cb4 0001 call.w SEQDESTROYSTREAM 0101
cbdo cb4 0001 call.w SEQCREATESTREAM 0001 0000 0000
cbdo cb4 0001 call.w SEQCREATESTREAM 0001 0000 0000
cbdo cb4 0001 cbdo -
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
cbdo -
call.w SEQENUMSTREAMS 0001 cb4 d:00000000
echo == banks: the first callback destroys 0101 and creates two
cbdo cb4 0001 call.w SEQDESTROYSYSXBANK 0101
cbdo cb4 0001 call.w SEQCREATESYSXBANK 0001
cbdo cb4 0001 call.w SEQCREATESYSXBANK 0001
cbdo cb4 0001 cbdo -
call.w SEQENUMSYSXBANKS 0001 cb4 d:00000000
cbdo -
call.w SEQENUMSYSXBANKS 0001 cb4 d:00000000
echo == tempos: the first callback deletes the entry at 960 and inserts one at 2000
cbdo cb4 0000 call.w SEQDELTEMPO 0002 d:000003c0
cbdo cb4 0000 call.w SEQINSTEMPO 0002 d:000007d0 1388
cbdo cb4 0000 cbdo -
call.w SEQENUMTEMPOS 0002 d:00000000 d:ffffffff cb4 d:00050007
cbdo -
call.w SEQENUMTEMPOS 0002 d:00000000 d:ffffffff cb4 d:00050007
echo == meters: the first callback inserts one at measure 3
cbdo cb4 0000 call.w SEQINSMETER 0002 0003 0003 0205
cbdo cb4 0000 cbdo -
call.w SEQENUMMETERS 0002 0000 ffff cb4 d:00050007
cbdo -
call.w SEQENUMMETERS 0002 0000 ffff cb4 d:00050007
@close

#! secs 30
# The file functions with no file name work on memory: a save writes into a global memory block and gives its handle back, a load reads the block whose handle it gets.
@open
buf 1 16
buf 3 16
cbmask 6
cbret 1
@load ENG_ORDR.WRK
echo == save to a file, for comparison (429 bytes)
call.w SEQSAVECAKEWALKFILE 0001 "C:\PROBE\ORC\OUT\MEM.WRK" d:00000000 null d:00000000
echo == save with no file name: into memory. The pointer, which the programs leave null, gets the block's handle; the block holds the file, byte for byte
fill 1 0 00 00
call.w SEQSAVECAKEWALKFILE 0001 null @1 null d:00000000
gdump 1 0 429
echo == load with no file name: from the block whose handle is the second argument
call.w SEQLOADCAKEWALKFILE null %b1+0 null d:00000000
call.d SEQGETEND 0002
call.w SEQGETPPQ 0002
call.w SEQENUMSTREAMS 0002 cb4 d:00000000
echo == load again: the block is still there
call.w SEQLOADCAKEWALKFILE null %b1+0 null d:00000000
call.d SEQGETEND 0003
echo == the callbacks of a load from memory and of a save into memory are those of a file
cbret 0
call.w SEQLOADCAKEWALKFILE null %b1+0 cb4 d:00001234
cbret 1
buf 4 16
fill 4 0 00 00
call.w SEQSAVECAKEWALKFILE 0004 null @4 cb4 d:00005678
gdump 4 0 32
echo == a save into memory that the callback cancels: the handle is 0
cbret 0
fill 4 0 ee ee
call.w SEQSAVECAKEWALKFILE 0004 null @4 cb4 d:00005678
dump 4 0 2
cbret 1
echo == a MIDI file into memory, and back
fill 3 0 00 00
call.w SEQSAVEMIDIFILE 0001 null @3
gdump 3 0 64
call.w SEQLOADMIDIFILE null %b3+0
call.d SEQGETEND 0005
echo == no name and handle 0: error 7, as for a file that is not there
call.w SEQLOADCAKEWALKFILE null 0000 null d:00000000
call.w SEQGETFILEERROR
call.w SEQLOADMIDIFILE null 0000
call.w SEQGETFILEERROR
gfree 1
gfree 3
@close

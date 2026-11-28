#! secs 30
# The word that comes with code 3 in the load and save callbacks: a handle to a block of 38 bytes, the program's part of the VARS chunk.
@open
buf 2 16
cbmask 6
cbret 0
echo == load ENG_LOOP.WRK, which Cakewalk saved with From 480 and Thru 960: the block at code 3 holds them (bytes 0 to 7)
cbdo cb4 03 dumph 1 0 38
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_LOOP.WRK" 0000 cb4 d:00001234
cbdo -
echo == save: the block is empty at code 3, and the callback fills it with 01 to 26
cbret 1
cbdo cb4 03 dumph 1 0 38
cbdo cb4 03 fillh 1 0 01 02 03 04 05 06 07 08 09 0a 0b 0c 0d 0e 0f 10 11 12 13 14 15 16 17 18 19 1a 1b 1c 1d 1e 1f 20 21 22 23 24 25 26
call.w SEQSAVECAKEWALKFILE 0001 "C:\PROBE\ORC\OUT\VARSP.WRK" d:00000000 cb4 d:00001234
cbdo -
echo == save: the callback writes four bytes to the file at code 3. They lie before the VARS chunk: the engine writes VARS after the call
fill 2 0 aa bb cc dd
cbdo cb4 03 call.w SEQIOWRITE 0000 @2 0004
call.w SEQSAVECAKEWALKFILE 0001 "C:\PROBE\ORC\OUT\IOMARK.WRK" d:00000000 cb4 d:00001234
cbdo -
echo == save without a callback: the program's bytes are 0 in the file
call.w SEQSAVECAKEWALKFILE 0001 "C:\PROBE\ORC\OUT\NOPROG.WRK" d:00000000 null d:00000000
echo == save with MIDI thru off (parameter 7 = 0): byte 37 of VARS is 0, not 1
call.w SEQSETSEQPARAM 0001 0007 d:00000000
call.w SEQSAVECAKEWALKFILE 0001 "C:\PROBE\ORC\OUT\THRU0.WRK" d:00000000 null d:00000000
call.w SEQDESTROYSEQ 0001
echo == load the first saved file: the block at code 3 holds what the callback wrote, but for offsets 8, 11 and 29, which are not stored
cbret 0
cbdo cb4 03 dumph 1 0 38
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\OUT\VARSP.WRK" 0000 cb4 d:00001234
cbdo -
call.d SEQGETNOW 0001
call.d SEQGETSEQPARAM 0001 0007
call.w SEQDESTROYSEQ 0001
echo == load the file saved with thru off: thru stays off (it comes from the thru chunk)
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\OUT\THRU0.WRK" 0000 null d:00000000
call.d SEQGETSEQPARAM 0001 0007
@close

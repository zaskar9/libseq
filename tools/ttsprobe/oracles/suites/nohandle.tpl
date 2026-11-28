# Handles the engine does not hold (question C8). Only calls whose code tests the handle: every
# other function follows the handle into the tables and crashes or reads other data.
@open
buf 0 64
buf 1 64
put 1 0 "F0 7E 7F 09 01 F7"
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
call.w SEQCREATESYSXBANK 0001
call.w SEQSYSXASC2BIN 0100 @1 @0
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0002 0000 0000
call.w SEQCREATESTREAM 0002 0000 0000
call.w SEQCREATESYSXBANK 0002
echo == ten bank functions test the bank: one that was never created gets 0 from each, an empty name, file error 3
call.d SEQGETSYSXBANKLEN 0105
call.d SEQGETSYSXBANKPARAM 0105 0001
call.d SEQGETSYSXASCLEN 0105 0010
fill 0 0 ee ee ee ee
call.w SEQGETSYSXBANKNAME 0105 @0 0020
dump 0 0 4
call.w SEQSETSYSXBANKPARAM 0105 0000 d:00000001
call.w SEQSETSYSXBANKNAME 0105 "x"
call.w SEQSENDSYSXBANK 0105 0000 0000
call.w SEQDESTROYSYSXBANK 0105
call.w SEQLOADSYSXBANK 0105 "C:\PROBE\ORC\OUT\NONE.SYX"
call.w SEQGETFILEERROR
call.w SEQSAVESYSXBANK 0105 "C:\PROBE\ORC\OUT\NOBANK.SYX"
call.w SEQGETFILEERROR
echo == for comparison a bank that is there: file error 0, and 7 for a file that is not
call.w SEQSAVESYSXBANK 0100 "C:\PROBE\ORC\OUT\B.SYX"
call.w SEQGETFILEERROR
call.w SEQLOADSYSXBANK 0105 "C:\PROBE\ORC\OUT\B.SYX"
call.w SEQGETFILEERROR
call.w SEQLOADSYSXBANK 0100 "C:\PROBE\ORC\OUT\NONE.SYX"
call.w SEQGETFILEERROR
call.d SEQGETSYSXBANKLEN 0100
call.w SEQLOADSYSXBANK 0100 "C:\PROBE\ORC\OUT\B.SYX"
call.w SEQGETFILEERROR
echo == of the stream functions only SeqDestroyStream tests the stream; SeqAdoptStream tests for stream 0
call.w SEQDESTROYSTREAM 0105
call.w SEQADOPTSTREAM 0001 0000
echo == sequence 0 in the two enumerations is every sequence
call.w SEQENUMSTREAMS 0000 cb4 d:00001234
call.w SEQENUMSYSXBANKS 0000 cb4 d:00001234
echo == sequence 0 elsewhere, where a function tests for it: no callback from the map enumerations, a save that writes nothing and returns 1
call.w SEQENUMTEMPOS 0000 d:00000000 d:ffffffff cb4 d:00001234
call.w SEQENUMMETERS 0000 0000 ffff cb4 d:00001234
call.w SEQSAVECAKEWALKFILE 0000 "C:\PROBE\ORC\OUT\SEQ0.WRK" d:00000000 null d:00000000
call.w SEQGETFILEERROR
call.w SEQSAVEMIDIFILE 0000 "C:\PROBE\ORC\OUT\SEQ0.MID" d:00000000
call.w SEQGETFILEERROR
call.w SEQMETERCOPY 0000 0002 0001 0002 0000 0000 @1
echo == handle 0 as a stream or a bank, where a function tests for it
call.w SEQMEASHASEVTS 0000 0001
call.w SEQSYSXASC2BIN 0000 @1 @0
call.w SEQRECEIVESYSXBANK 0000 cb4 0000 0000 0000
call.w SEQRECEIVESYSXBANK 0100 null 0000 0000 0000
echo == a destroyed sequence: its place is empty, and what tests finds nothing there
call.w SEQDESTROYSEQ 0002
call.w SEQENUMTEMPOS 0002 d:00000000 d:ffffffff cb4 d:00001234
call.w SEQENUMMETERS 0002 0000 ffff cb4 d:00001234
call.w SEQENUMSTREAMS 0002 cb4 d:00001234
call.w SEQENUMSYSXBANKS 0002 cb4 d:00001234
call.d SEQGETSYSXBANKLEN 0200
call.w SEQDESTROYSYSXBANK 0200
call.w SEQDESTROYSTREAM 0200
call.w SEQENUMSTREAMS 0000 cb4 d:00001234
echo == SeqDestroySeq does not test: an empty place is destroyed once more, with result 1
call.w SEQDESTROYSEQ 0002
call.w SEQENUMSTREAMS 0000 cb4 d:00001234
call.w SEQCREATESEQ 0000 0000
@close
echo == SeqReceiveSysxBank tests for bank 0 and for no callback before it looks at the ports
call.w SEQRECEIVESYSXBANK 0000 cb4 0000 0000 0000
call.w SEQRECEIVESYSXBANK 0100 null 0000 0000 0000

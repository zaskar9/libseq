#! input MIDIREG.TXT
#! secs 60
#! irq
# A MIDI file load and the engine's own frame rate and SMPTE offset: the load changes neither, nor the clock source.
@open
cbyield 1
cbret 0
cbmask 2 merge
echo == sequence 1 has 25 fps and an offset of one second, and is saved as a MIDI file. The file has no rate and no offset. Loaded as sequence 2 it has 30 fps and no offset, and the engine's own rate and offset stay as they were: with sequence 2 playing, 25 fps time code is locked to, and the playback starts late by the offset (as in suite codereg)
@load ENG_ORDR.WRK
call.w SEQSETFPS 0001 0019
call.w SEQSETFRAMEOFS 0001 d:00000019
@savemid 0001 MIDIREG.MID
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\OUT\MIDIREG.MID" 0000
call.w SEQGETFPS 0002
call.d SEQGETFRAMEOFS 0002
call.w SEQGETSRCCLOCK
call.w SEQSETSEQPARAM 0002 0010 d:00000000
call.w SEQSETSEQPARAM 0002 0004 d:00000000
call.w SEQSETPLAYINGSEQ 0002
call.w SEQSETSRCCLOCK 0003
call.w SEQPLAYSTART cb3
call.w SEQEXPIRED
call.d SEQGETNOW 0002
sleep 100
call.d SEQGETNOW 0002
sleep 100
call.d SEQGETNOW 0002
sleep 100
call.d SEQGETNOW 0002
sleep 100
call.d SEQGETNOW 0002
sleep 100
call.d SEQGETNOW 0002
sleep 100
call.d SEQGETNOW 0002
sleep 100
call.d SEQGETNOW 0002
sleep 100
call.d SEQGETNOW 0002
sleep 100
call.d SEQGETNOW 0002
sleep 100
call.d SEQGETNOW 0002
call.w SEQPLAYSTOP
call.w SEQSETSRCCLOCK 0000
@close

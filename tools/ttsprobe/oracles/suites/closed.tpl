#! input OPENCLS.TXT
#! secs 40
# What the functions that use the MIDI ports do while the ports are closed (after the SeqClose that matches the first
# SeqOpen). The openclose suite has SeqTxMidiMsg and the playback.
@open
buf 0 64
fill 0 0 ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee
call.w SEQGETPORTNAME 0000 @0
dump 0 0 24
call.w SEQCLOSE
sleep 10
echo == closed: the ports have no names
fill 0 0 ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee
call.w SEQGETPORTNAME 0000 @0
dump 0 0 24
fill 0 0 ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee
call.w SEQGETPORTNAME 0001 @0
dump 0 0 24
echo == closed: a load and stream parameters send nothing
@load ENG_PARM.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTREAMPARAM 0100 0005 d:00000011
call.w SEQSETSTREAMPARAM 0100 0006 d:00000022
call.w SEQSETSTREAMPARAM 0100 000a d:00000033
sleep 10
echo == closed: sysex banks are neither sent nor received
@load ENG_SYSX.WRK
call.w SEQCREATESYSXBANK 0002
let 1
call.w SEQSENDSYSXBANK 0200 0000 0000
call.w SEQSENDSYSXBANK %1 0000 0000
cbmask 6
cbret 0
call.w SEQRECEIVESYSXBANK %1 cb4 0000 0000 0000
call.d SEQGETSYSXBANKLEN %1
cbret 1
sleep 10
echo == closed: a recording with a count-in of one measure runs, and takes nothing
call.w SEQCREATESEQ 0000 0000
call.w SEQSETPLAYINGSEQ 0003
call.w SEQSETSEQPARAM 0003 0010 d:00000001
cbret 0
cbyield 1
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
call.d SEQGETNOW 0003
sleep 300
call.d SEQGETNOW 0003
call.w SEQRECORDSTOP
call.d SEQRECCOUNT
cbyield 0
cbret 1
echo == open: what was set while closed is not sent later; the next set goes out
call.w SEQSETPLAYINGSEQ 0001
call.w SEQOPEN 0000 0000
sleep 60
call.w SEQSETSTREAMPARAM 0100 0005 d:00000012
call.w SEQSENDSYSXBANK 0200 0000 0000
sleep 100
@close

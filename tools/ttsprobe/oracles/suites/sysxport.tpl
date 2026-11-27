#! outputs 2
#! ini PORTS2.INI
#! secs 40
# The port of a sysex event: the bank's (bank parameter 3), not the stream's. Port 0 is the fake's second output (@2).
@open
@load ENG_SYSX.WRK
call.w SEQSETPLAYINGSEQ 0001
call.d SEQGETSTREAMPARAM 0100 0003
call.d SEQGETSYSXBANKPARAM 0100 0003
call.d SEQGETSYSXBANKPARAM 0101 0003
echo == as loaded: port 0
@play
sleep 100
call.w SEQIDLE
@stop
sleep 50
echo == the stream on port 1: its notes go there, its sysex event does not
call.w SEQSETSTREAMPARAM 0100 0003 d:00000001
call.d SEQSETNOW 0001 d:00000000
@play
sleep 100
call.w SEQIDLE
@stop
sleep 50
echo == the stream on port 0, the banks on port 1
call.w SEQSETSTREAMPARAM 0100 0003 d:00000000
call.w SEQSETSYSXBANKPARAM 0100 0003 d:00000001
call.w SEQSETSYSXBANKPARAM 0101 0003 d:00000001
call.d SEQSETNOW 0001 d:00000000
@play
sleep 100
call.w SEQIDLE
@stop
sleep 50
echo == the bank's port when the event goes out counts: set to 0 while it waits
call.d SEQSETNOW 0001 d:00000000
@play
sleep 100
call.w SEQSETSYSXBANKPARAM 0100 0003 d:00000000
call.w SEQSETSYSXBANKPARAM 0101 0003 d:00000000
call.w SEQIDLE
@stop
sleep 50
echo == a port that is not there: nothing
call.w SEQSETSYSXBANKPARAM 0100 0003 d:00000002
call.w SEQSETSYSXBANKPARAM 0101 0003 d:00000002
call.d SEQSETNOW 0001 d:00000000
@play
sleep 100
call.w SEQIDLE
@stop
@close

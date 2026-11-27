#! secs 30
# The end of a playback, without SeqIdle. A playback has ended when nothing is left to play, wherever its clock is; a
# start past the last event has ended at once. It still runs: SeqExpired says 0 and Now moves on, until SeqIdle takes
# note, sends the stop output and returns 1. ENG_SYSX.WRK: the last event starts at tick 480 and lasts to 600.
@open
@load ENG_SYSX.WRK
call.w SEQSETPLAYINGSEQ 0001
call.d SEQGETEND 0001
echo == from the last event: it plays, the end comes with its note-off
call.d SEQSETNOW 0001 d:000001e0
@play
sleep 400
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.w SEQIDLE
sleep 200
call.w SEQEXPIRED
call.d SEQGETNOW 0001
sleep 200
call.d SEQGETNOW 0001
call.w SEQIDLE
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.w SEQIDLE
@stop
sleep 50
echo == from inside the last note: nothing is left
call.d SEQSETNOW 0001 d:00000257
@play
call.w SEQEXPIRED
sleep 100
call.d SEQGETNOW 0001
call.w SEQIDLE
call.w SEQEXPIRED
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
call.w SEQIDLE
@stop
sleep 50
echo == from past the end
call.d SEQSETNOW 0001 d:000003e8
@play
call.w SEQEXPIRED
sleep 300
call.w SEQEXPIRED
call.d SEQGETNOW 0001
@stop
call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.w SEQIDLE
sleep 50
echo == SeqIdle in the start's millisecond
call.d SEQSETNOW 0001 d:000003e8
@play
call.w SEQIDLE
call.w SEQEXPIRED
call.d SEQGETNOW 0001
@close

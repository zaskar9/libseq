#! secs 60
# MIDI sync output in 1.01: with parameter 6 of the playing sequence set, the engine sends MIDI Clock (F8) at every
# ppq / 24 ticks of its clock, stopped or playing; MIDI Start (FA) at a start from tick 0 and Continue (FB) from
# anywhere else, after the Song Position; MIDI Stop (FC) at a stop, before the notes end.
@open
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.d SEQGETSEQPARAM 0001 0004
call.d SEQGETSEQPARAM 0001 0005
call.d SEQGETSEQPARAM 0001 0006
echo == set while stopped: Clock at 100 bpm, the running tempo after a load
sleep 95
call.w SEQSETSEQPARAM 0001 0006 d:00000001
sleep 205
echo == SeqSetTempo for a tick far away sets the running tempo: 150 bpm
call.w SEQSETTEMPO 0001 d:00000f00 3a98
sleep 200
echo == a start at tick 300: Song Position, Continue; the map has 120 bpm, 60 bpm from tick 480
call.d SEQSETNOW 0001 d:0000012c
@play
sleep 1500
call.d SEQGETNOW 0001
@stop
echo == stopped: Clock goes on at the tempo the playback had
sleep 300
echo == a start at 0: Start
call.d SEQSETNOW 0001 d:00000000
@play
sleep 200
@stop
sleep 100
echo == parameter 5 off: still Continue
call.w SEQSETSEQPARAM 0001 0005 d:00000000
@play
sleep 100
@stop
sleep 100
echo == Song Position off: Continue alone
call.w SEQSETSEQPARAM 0001 0004 d:00000000
@play
sleep 100
@stop
sleep 100
echo == the playing sequence counts: another one without the parameter, then with it
call.w SEQCREATESEQ 0000 0000
call.w SEQSETPLAYINGSEQ 0002
sleep 200
call.w SEQSETSEQPARAM 0002 0006 d:00000001
sleep 200
call.w SEQSETSEQPARAM 0001 0006 d:00000000
sleep 100
call.w SEQSETSEQPARAM 0002 0006 d:00000000
sleep 100
echo == a start below one MIDI beat: with Song Position it is tick 0 and Start, without it Continue
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0006 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000001
call.d SEQSETNOW 0001 d:00000003
@play
sleep 100
@stop
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:00000003
@play
sleep 100
@stop
echo == a recording from 0: Start
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.d SEQSETNOW 0001 d:00000000
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 null
sleep 100
call.w SEQRECORDSTOP
echo == the parameter off and on during a playback: Clock only; a stop with it off sends no Stop
call.d SEQSETNOW 0001 d:00000000
@play
sleep 100
call.w SEQSETSEQPARAM 0001 0006 d:00000000
sleep 100
call.w SEQSETSEQPARAM 0001 0006 d:00000001
sleep 100
call.w SEQSETSEQPARAM 0001 0006 d:00000000
@stop
sleep 50
echo == the end of a playback: Stop when SeqIdle takes note
call.w SEQSETSEQPARAM 0001 0006 d:00000001
call.d SEQSETNOW 0001 d:00002710
@play
sleep 100
call.w SEQIDLE
sleep 100
echo == closed ports: nothing
call.w SEQCLOSE
sleep 10
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0006 d:00000001
sleep 100
call.w SEQOPEN 0000 0000
sleep 100
@close

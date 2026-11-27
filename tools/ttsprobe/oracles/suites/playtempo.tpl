#! secs 90
# How a playback of 1.01 follows the tempo map. It keeps the index of the entry in force and goes on from there at
# its steps: where something plays, where a tempo change it knew of comes, and else every MIDI clock. It does not
# look its position up in the map. So an edit of the map during a playback counts from the next step, and by index.
# ENG_TMPO has 120 bpm, 60 from 480, 240 from 960, 90.5 from 1500, and a note every 60 ticks. Song Position is off.
# Now is read every 10 ms: it steps by the tempo's tick where a tempo comes, and its pace shows the tempo.
@open
echo == a tempo off the MIDI clock, at 483: it is a step of its own, Now is 483 and goes on in 5s from there
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQINSTEMPO 0001 d:000001e3 5dc0
call.d SEQSETNOW 0001 d:000001c2
@play
sleep 90
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
@stop
call.w SEQDESTROYSEQ 0001
echo == at 487
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQINSTEMPO 0001 d:000001e7 5dc0
call.d SEQSETNOW 0001 d:000001c2
@play
sleep 90
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
@stop
call.w SEQDESTROYSEQ 0001
echo == inserted behind the position (490, at 505): from the next step
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000001f4
@play
sleep 60
call.d SEQGETNOW 0001
call.w SEQINSTEMPO 0001 d:000001ea 5dc0
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
@stop
call.w SEQDESTROYSEQ 0001
echo == the same a run later, and two
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000001f4
@play
sleep 70
call.d SEQGETNOW 0001
call.w SEQINSTEMPO 0001 d:000001ea 5dc0
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
@stop
call.w SEQDESTROYSEQ 0001
echo == (two)
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000001f4
@play
sleep 80
call.d SEQGETNOW 0001
call.w SEQINSTEMPO 0001 d:000001ea 5dc0
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
@stop
call.w SEQDESTROYSEQ 0001
echo == inserted 3 ticks ahead (508, at 505): from the next step, 510
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000001f4
@play
sleep 60
call.d SEQGETNOW 0001
call.w SEQINSTEMPO 0001 d:000001fc 5dc0
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
@stop
call.w SEQDESTROYSEQ 0001
echo == inserted far behind (16, at 505): the index now points at the entry before, the next step takes 60 again
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000001f4
@play
sleep 60
call.d SEQGETNOW 0001
call.w SEQINSTEMPO 0001 d:00000010 0bb8
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 300
call.d SEQGETNOW 0001
@stop
call.w SEQDESTROYSEQ 0001
echo == two inserted far behind (16 and 32, at 1005): on through all up to the position, 240 again
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000003de
@play
sleep 40
call.d SEQGETNOW 0001
call.w SEQINSTEMPO 0001 d:00000010 0bb8
call.w SEQINSTEMPO 0001 d:00000020 0bb8
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 600
call.d SEQGETNOW 0001
@stop
call.w SEQDESTROYSEQ 0001
echo == 16, then 490 behind (at 505): 240
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000001f4
@play
sleep 60
call.d SEQGETNOW 0001
call.w SEQINSTEMPO 0001 d:00000010 0bb8
call.w SEQINSTEMPO 0001 d:000001ea 5dc0
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
@stop
call.w SEQDESTROYSEQ 0001
echo == the entry in force deleted (480, at 505): 60 stays, the index is at 960 now, 240 is never taken, 90.5 from 1500
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000001f4
@play
sleep 60
call.d SEQGETNOW 0001
call.w SEQDELTEMPO 0001 d:000001e0
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
@stop
call.w SEQDESTROYSEQ 0001
echo == inserted behind and deleted again (490, at 505 and 525): 240 stays until 1500
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000001f4
@play
sleep 60
call.d SEQGETNOW 0001
call.w SEQINSTEMPO 0001 d:000001ea 5dc0
sleep 60
call.w SEQDELTEMPO 0001 d:000001ea
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
@stop
call.w SEQDESTROYSEQ 0001
echo == SeqSetTempo for tick 0 (at 505): 30 bpm at once, until 960
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000001f4
@play
sleep 60
call.d SEQGETNOW 0001
call.w SEQSETTEMPO 0001 d:00000000 0bb8
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 2000
call.d SEQGETNOW 0001
sleep 2000
call.d SEQGETNOW 0001
sleep 2000
call.d SEQGETNOW 0001
sleep 2000
call.d SEQGETNOW 0001
sleep 2000
call.d SEQGETNOW 0001
sleep 2000
call.d SEQGETNOW 0001
@stop
call.w SEQDESTROYSEQ 0001
echo == SeqClearTempoMap (at 505): 150 bpm at once and for good
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000001f4
@play
sleep 60
call.d SEQGETNOW 0001
call.w SEQCLEARTEMPOMAP 0001 3a98
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 10
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
sleep 500
call.d SEQGETNOW 0001
@stop
call.w SEQDESTROYSEQ 0001
@close

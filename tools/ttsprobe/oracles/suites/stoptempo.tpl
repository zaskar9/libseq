#! secs 40
# Past the auto-stop time a playback steps on with nothing to play until SeqIdle ends it. It does not follow the tempo map
# there: a tempo of 100 at tick 240 is not taken, and Now goes on at 120. Past the song's own end the map is followed.
# Now is read every 100 ms; SeqIdle is not called.
@open
cbmask 6
cbret 1
buf 1 256
echo == auto-stop at 50
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2710
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 001b d:00000032
call.w SEQSETSEQPARAM 0001 0017 d:00000001
@play
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
call.w SEQEXPIRED
@stop
call.w SEQDESTROYSEQ 0001
echo == auto-stop at 0: nothing plays
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2710
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 001b d:00000000
call.w SEQSETSEQPARAM 0001 0017 d:00000001
@play
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
call.w SEQEXPIRED
@stop
call.w SEQDESTROYSEQ 0001
echo == a start past the stop time (Now 120, the stop at 100)
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2710
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 001b d:00000064
call.w SEQSETSEQPARAM 0001 0017 d:00000001
call.d SEQSETNOW 0001 d:00000078
@play
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
call.w SEQEXPIRED
@stop
call.w SEQDESTROYSEQ 0001
echo == a take, auto-stop at 50
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2710
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 001b d:00000032
call.w SEQSETSEQPARAM 0001 0017 d:00000001
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 null
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
call.w SEQEXPIRED
call.w SEQRECORDSTOP
call.w SEQRECORDCLEANUP 0001 0000 0000 @1
call.w SEQDESTROYSEQ 0001
echo == no auto-stop, for comparison: the tempo at 240 is taken
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2710
call.w SEQSETPLAYINGSEQ 0001
@play
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
call.w SEQEXPIRED
@stop
call.w SEQDESTROYSEQ 0001
echo == past the end of the song (600), a tempo of 100 at tick 660: it is taken
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQINSTEMPO 0001 d:00000294 2710
call.w SEQSETPLAYINGSEQ 0001
call.d SEQSETNOW 0001 d:00000258
@play
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
sleep 100
call.d SEQGETNOW 0001
call.w SEQEXPIRED
@stop
call.w SEQDESTROYSEQ 0001
@close

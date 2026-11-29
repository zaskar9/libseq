#! secs 60
# A Cakewalk load starts the engine's timer again only while the transport does not run. Each section loads a second
# song at an odd millisecond and then plays the first from tick 0: the time of its first note shows where the timer's
# runs lie. The last sections show the tick a timer start counts: a load during a playback counts none.
@open
cbmask 6
cbret 1
buf 1 256
buf 2 64
echo == stopped: the load starts the timer again
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQSETPLAYINGSEQ 0001
sleep 153
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\E2_OVLP.WRK" 0000 null 0000 0000
sleep 4
call.w SEQEXPIRED
call.d SEQSETNOW 0001 d:00000000
@play
sleep 60
@stop
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == a playback: the timer runs on
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQSETPLAYINGSEQ 0001
@play
sleep 153
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\E2_OVLP.WRK" 0000 null 0000 0000
sleep 4
@stop
call.w SEQEXPIRED
call.d SEQSETNOW 0001 d:00000000
@play
sleep 60
@stop
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == a take: the timer runs on
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 null
sleep 153
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\E2_OVLP.WRK" 0000 null 0000 0000
sleep 4
call.w SEQRECORDSTOP
call.w SEQRECORDCLEANUP 0001 0000 0000 @1
call.w SEQEXPIRED
call.d SEQSETNOW 0001 d:00000000
@play
sleep 60
@stop
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == a playback that has reached its end and waits for SeqIdle: the timer runs on
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQSETPLAYINGSEQ 0001
call.d SEQSETNOW 0001 d:00000258
@play
sleep 303
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\E2_OVLP.WRK" 0000 null 0000 0000
sleep 4
@stop
call.w SEQEXPIRED
call.d SEQSETNOW 0001 d:00000000
@play
sleep 60
@stop
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == a take that SeqPlayStop has stopped: the load starts the timer again
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 null
sleep 150
@stop
sleep 53
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\E2_OVLP.WRK" 0000 null 0000 0000
sleep 4
@play
call.w SEQRECORDSTOP
call.w SEQRECORDCLEANUP 0001 0000 0000 @1
call.w SEQEXPIRED
call.d SEQSETNOW 0001 d:00000000
@play
sleep 60
@stop
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == a take that SeqRecordStop has stopped: the load starts the timer again
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 null
sleep 150
call.w SEQRECORDSTOP
sleep 3
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\E2_OVLP.WRK" 0000 null 0000 0000
sleep 4
call.w SEQRECORDCLEANUP 0001 0000 0000 @1
call.w SEQEXPIRED
call.d SEQSETNOW 0001 d:00000000
@play
sleep 60
@stop
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == a count-in, the load in the fifth wait callback (5 ms in): the clicks stay on the old runs
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0010 d:00000001
sleep 153
cbyield 1
cbret 0
cbdo1 cb3 0001 cbdo1 cb3 0001 cbdo1 cb3 0001 cbdo1 cb3 0001 cbdo1 cb3 0001 call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\E2_OVLP.WRK" 0000 null 0000 0000
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
cbdo -
cbyield 0
cbret 1
sleep 50
sleep 4
call.w SEQRECORDSTOP
call.w SEQRECORDCLEANUP 0001 0000 0000 @1
call.w SEQEXPIRED
call.d SEQSETNOW 0001 d:00000000
@play
sleep 60
@stop
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == the tick: a load 150 ms into a playback counts none (Now every 10 ms)
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQSETPLAYINGSEQ 0001
@play
sleep 150
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\E2_OVLP.WRK" 0000 null 0000 0000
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
@stop
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
@close

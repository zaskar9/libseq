#! input MXCLOCK.TXT
#! secs 20
#! irq
# The auto-stop and the auto-shuttle act on the internal clock only. Here a playback follows MIDI clock, with auto-stop,
# auto-rewind and auto-restart on, the stop time at 30 and the rewind time at 0, and a note put at tick 60. The playback
# runs past the stop time, the note plays, there is no wrap, and SeqIdle does nothing.
@open
buf 2 64
cbmask 6
cbret 1
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\ENG_SYSX.WRK" 0000 null 0000 0000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETSRCCLOCK 0001
fill 2 0 3c 00 00 90 45 40 1e 00
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQINSEVT 0100 @2
call.w SEQSETSEQPARAM 0001 001b d:0000001e
call.w SEQSETSEQPARAM 0001 0017 d:00000001
call.w SEQSETSEQPARAM 0001 0018 d:00000001
call.w SEQSETSEQPARAM 0001 0019 d:00000001
call.w SEQSETSEQPARAM 0001 001a d:00000000
@play
sleep 150
call.d SEQGETNOW 0001
call.w SEQIDLE
call.w SEQEXPIRED
sleep 100
call.d SEQGETNOW 0001
call.w SEQIDLE
call.w SEQEXPIRED
sleep 100
call.d SEQGETNOW 0001
call.w SEQIDLE
call.w SEQEXPIRED
sleep 100
call.d SEQGETNOW 0001
call.w SEQIDLE
call.w SEQEXPIRED
sleep 100
call.d SEQGETNOW 0001
call.w SEQIDLE
call.w SEQEXPIRED
sleep 100
call.d SEQGETNOW 0001
call.w SEQIDLE
call.w SEQEXPIRED
sleep 100
call.d SEQGETNOW 0001
call.w SEQIDLE
call.w SEQEXPIRED
sleep 100
@stop
@close

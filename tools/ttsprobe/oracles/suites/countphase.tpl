#! secs 200
# The count-in is the metronome: the start call sets it to Now and turns it on, and it clicks from the next MIDI Clock of the
# sync counter. After a playback from a tick between two MIDI clocks that counter is out of step with the position, and the
# count-in's clicks follow the counter. Its end does not depend on where in the clock the playback started.
@open
cbmask 6
buf 1 16
buf 2 16
call.w SEQCREATESEQ 0000 0000
call.w SEQSETTEMPO 0001 d:00000000 2710
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 d0 07 00 90 3c 40 78 00
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQINSEVT 0100 @2
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000001
call.w SEQSETPLAYINGSEQ 0001
sleep 300
echo == a playback of 100 ms from tick 0, then a take with a count-in; the record metronome off
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.d SEQSETNOW 0001 d:00000000
@play
sleep 100
@stop
call.d SEQGETNOW 0001
sleep 43
cbyield 1
cbret 0
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
cbyield 0
call.w SEQRECORDSTOP
call.d SEQGETNOW 0001
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
sleep 200
echo == a playback of 100 ms from tick 1, then a take with a count-in; the record metronome off
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.d SEQSETNOW 0001 d:00000001
@play
sleep 100
@stop
call.d SEQGETNOW 0001
sleep 43
cbyield 1
cbret 0
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
cbyield 0
call.w SEQRECORDSTOP
call.d SEQGETNOW 0001
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
sleep 200
echo == a playback of 100 ms from tick 2, then a take with a count-in; the record metronome off
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.d SEQSETNOW 0001 d:00000002
@play
sleep 100
@stop
call.d SEQGETNOW 0001
sleep 43
cbyield 1
cbret 0
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
cbyield 0
call.w SEQRECORDSTOP
call.d SEQGETNOW 0001
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
sleep 200
echo == a playback of 100 ms from tick 3, then a take with a count-in; the record metronome off
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.d SEQSETNOW 0001 d:00000003
@play
sleep 100
@stop
call.d SEQGETNOW 0001
sleep 43
cbyield 1
cbret 0
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
cbyield 0
call.w SEQRECORDSTOP
call.d SEQGETNOW 0001
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
sleep 200
echo == a playback of 100 ms from tick 4, then a take with a count-in; the record metronome off
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.d SEQSETNOW 0001 d:00000004
@play
sleep 100
@stop
call.d SEQGETNOW 0001
sleep 43
cbyield 1
cbret 0
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
cbyield 0
call.w SEQRECORDSTOP
call.d SEQGETNOW 0001
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
sleep 200
echo == a playback of 100 ms from tick 7, then a take with a count-in; the record metronome off
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.d SEQSETNOW 0001 d:00000007
@play
sleep 100
@stop
call.d SEQGETNOW 0001
sleep 43
cbyield 1
cbret 0
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
cbyield 0
call.w SEQRECORDSTOP
call.d SEQGETNOW 0001
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
sleep 200
echo == a playback of 104 ms from tick 9, then a take with a count-in; the record metronome off
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.d SEQSETNOW 0001 d:00000009
@play
sleep 104
@stop
call.d SEQGETNOW 0001
sleep 43
cbyield 1
cbret 0
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
cbyield 0
call.w SEQRECORDSTOP
call.d SEQGETNOW 0001
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
sleep 200
echo == a playback of 100 ms from tick 12, then a take with a count-in; the record metronome off
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.d SEQSETNOW 0001 d:0000000c
@play
sleep 100
@stop
call.d SEQGETNOW 0001
sleep 43
cbyield 1
cbret 0
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
cbyield 0
call.w SEQRECORDSTOP
call.d SEQGETNOW 0001
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
sleep 200
echo == a playback of 100 ms from tick 7, then a take with a count-in; the record metronome on
call.w SEQSETSEQPARAM 0001 000e d:00000001
call.d SEQSETNOW 0001 d:00000007
@play
sleep 100
@stop
call.d SEQGETNOW 0001
sleep 43
cbyield 1
cbret 0
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
cbyield 0
sleep 700
call.w SEQRECORDSTOP
call.d SEQGETNOW 0001
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
sleep 200
echo == a playback of 104 ms from tick 3, then a take with a count-in; the record metronome on
call.w SEQSETSEQPARAM 0001 000e d:00000001
call.d SEQSETNOW 0001 d:00000003
@play
sleep 104
@stop
call.d SEQGETNOW 0001
sleep 43
cbyield 1
cbret 0
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
cbyield 0
sleep 700
call.w SEQRECORDSTOP
call.d SEQGETNOW 0001
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
sleep 200
echo == a playback of 100 ms from tick 5, then a take with a count-in; the record metronome on
call.w SEQSETSEQPARAM 0001 000e d:00000001
call.d SEQSETNOW 0001 d:00000005
@play
sleep 100
@stop
call.d SEQGETNOW 0001
sleep 43
cbyield 1
cbret 0
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
cbyield 0
sleep 700
call.w SEQRECORDSTOP
call.d SEQGETNOW 0001
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
sleep 200
echo == a playback of 97 ms from tick 8, then a take with a count-in; the record metronome off
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.d SEQSETNOW 0001 d:00000008
@play
sleep 97
@stop
call.d SEQGETNOW 0001
sleep 43
cbyield 1
cbret 0
call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3
cbyield 0
sleep 300
call.w SEQRECORDSTOP
call.d SEQGETNOW 0001
call.w SEQRECORDCLEANUP 0001 0001 0000 @1
sleep 200
@close

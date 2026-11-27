#! secs 60
#! input OPENCLS.TXT
# SeqOpen and SeqClose count: the ports open when the count becomes 1 and close when it becomes 0, and the count also
# goes below 0. Every SeqClose destroys the sequences. While the ports are closed nothing goes out, but the engine keeps
# its notes, its thru settings and its clock. The input plays a note on channel 3 every 50 ms, from each opening on.
@open
echo == open twice: the first SeqClose destroys the sequences, the second also closes the ports
call.w SEQCREATESEQ 0000 0000
call.w SEQSETSEQPARAM 0001 0009 d:00000005
sleep 50
call.w SEQOPEN 0000 0000
call.w SEQCREATESEQ 0000 0000
sleep 50
call.w SEQCLOSE
call.w SEQCREATESEQ 0000 0000
call.w SEQTXMIDIMSG 0000 0000 0090 003c 0040
sleep 50
call.w SEQCLOSE
echo == closed: nothing goes out
call.w SEQCREATESEQ 0000 0000
call.w SEQTXMIDIMSG 0000 0000 0090 003d 0040
call.w SEQTXMIDIMSG 0000 0000 0090 003e 0040
call.w SEQTXMIDIMSG 0000 0000 0080 003e 0000
call.w SEQTXMIDIMSG 0000 0000 00e0 0000 0040
sleep 50
echo == one SeqClose more counts too: the next SeqOpen opens nothing, the one after does
call.w SEQCLOSE
call.w SEQCREATESEQ 0000 0000
sleep 10
call.w SEQOPEN 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQTXMIDIMSG 0000 0000 0090 003f 0040
sleep 40
call.w SEQOPEN 0000 0000
call.w SEQCREATESEQ 0000 0000
echo == open again: the thru channel is still 5, and the notes from before are still on
sleep 50
call.w SEQTXMIDIMSG 0000 0000 0090 003c 0041
call.w SEQTXMIDIMSG 0000 0000 0090 003d 0041
call.w SEQTXMIDIMSG 0000 0000 0090 003e 0041
call.w SEQTXMIDIMSG 0000 0000 0090 003f 0041
sleep 10
call.w SEQCLOSE
echo == closed: without the timer a playback does not move
sleep 10
call.w SEQCREATESEQ 0000 0000
@play
call.w SEQEXPIRED
sleep 100
call.d SEQGETNOW 0001
@stop
echo == closed: a load starts the timer, and the playback runs without a sound
sleep 10
@load E3_DENS.WRK
let 1
call.w SEQSETPLAYINGSEQ %1
@play
call.w SEQEXPIRED
sleep 200
call.d SEQGETNOW %1
echo == the ports open while it plays
call.w SEQOPEN 0000 0000
sleep 200
call.d SEQGETNOW %1
@stop
call.d SEQGETNOW %1
sleep 10
call.w SEQCLOSE
echo == after such an opening the clock runs at 100 bpm until the next tempo change (at tick 480)
sleep 10
@load ENG_TMPO.WRK
let 2
call.w SEQSETPLAYINGSEQ %2
call.d SEQSETNOW %2 d:00000168
@play
sleep 100
call.d SEQGETNOW %2
call.w SEQOPEN 0000 0000
sleep 300
call.d SEQGETNOW %2
sleep 300
call.d SEQGETNOW %2
sleep 400
call.d SEQGETNOW %2
@stop
sleep 10
@close

#! input MTC.TXT
#! secs 40
#! irq
# A playback on MIDI Time Code: the MIDI Clock counter and the metronome follow the code.
@open
buf 0 16
cbyield 1
cbret 0
cbmask 2 merge
echo == 25 fps code from 2000 (MTC.TXT), 6 and 13 set: nothing while the start waits; MIDI Continue when the code has locked; then clocks and clicks as the code moves the position; MIDI Stop at the end; no clock after it
@load ENG_ORDR.WRK
call.w SEQSETSRCCLOCK 0003
call.w SEQSETFPS 0001 0019
call.w SEQSETSEQPARAM 0001 000d d:00000001
call.w SEQSETSEQPARAM 0001 0006 d:00000001
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
call.w SEQPLAYSTART cb3
call.d SEQGETNOW 0001
idle 3000
call.d SEQGETNOW 0001
@stop
sleep 1000
call.w SEQSETSRCCLOCK 0000
call.w SEQSETSEQPARAM 0001 0006 d:00000000
call.w SEQDESTROYSEQ 0001
@close

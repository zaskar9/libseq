#! input THRUMODE.TXT
#! secs 30
# MIDI thru's mode (sequence parameter 7): the engine tells 0 from anything else, and nothing more.
@open
call.w SEQCREATESEQ 0000 0000
call.w SEQSETPLAYINGSEQ 0001
sleep 200
echo == as a new sequence has it
call.d SEQGETSEQPARAM 0001 0007
sleep 500
echo == mode 0: no echo
call.w SEQSETSEQPARAM 0001 0007 d:00000000
call.d SEQGETSEQPARAM 0001 0007
sleep 500
echo == mode 1 (manual)
call.w SEQSETSEQPARAM 0001 0007 d:00000001
call.d SEQGETSEQPARAM 0001 0007
sleep 500
echo == mode 2 (auto)
call.w SEQSETSEQPARAM 0001 0007 d:00000002
call.d SEQGETSEQPARAM 0001 0007
sleep 500
echo == mode 3, which no program sets: an echo, as for 1 and 2
call.w SEQSETSEQPARAM 0001 0007 d:00000003
call.d SEQGETSEQPARAM 0001 0007
sleep 500
echo == mode 127
call.w SEQSETSEQPARAM 0001 0007 d:0000007f
call.d SEQGETSEQPARAM 0001 0007
sleep 500
echo == mode 255
call.w SEQSETSEQPARAM 0001 0007 d:000000ff
call.d SEQGETSEQPARAM 0001 0007
sleep 500
echo == mode 0 again
call.w SEQSETSEQPARAM 0001 0007 d:00000000
call.d SEQGETSEQPARAM 0001 0007
sleep 500
@close

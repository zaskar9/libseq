#! secs 60
# The playing sequence of 1.01 is a handle the engine keeps: 1 from the beginning, then whatever SeqSetPlayingSeq
# was given. Whether a sequence is there does not matter to it. Seen through the MIDI Clocks of the sync output,
# which go out when parameter 6 of the playing sequence is set (the parameter is cleared before a sequence is
# destroyed here: the DLL goes on reading what is left of a destroyed sequence).
@open
@load ENG_TMPO.WRK
call.w SEQSETSEQPARAM 0001 0006 d:00000001
echo == handle 1 plays from the beginning, without SeqSetPlayingSeq
sleep 100
echo == SeqSetPlayingSeq with 0 and with a handle of no sequence: 1, and nothing plays
call.w SEQSETPLAYINGSEQ 0000
sleep 100
call.w SEQSETPLAYINGSEQ 0003
sleep 100
echo == until a sequence is made in that place: 2 does not play, 3 does
call.w SEQCREATESEQ 0000 0000
call.w SEQSETSEQPARAM 0002 0006 d:00000001
sleep 100
call.w SEQSETSEQPARAM 0002 0006 d:00000000
call.w SEQCREATESEQ 0000 0000
call.w SEQSETSEQPARAM 0003 0006 d:00000001
sleep 100
echo == the handle stays when its sequence is destroyed: a load into 2 does not play, a new sequence in 3 does
call.w SEQSETTEMPO 0003 d:00000000 3a98
sleep 100
call.w SEQSETSEQPARAM 0003 0006 d:00000000
call.w SEQDESTROYSEQ 0003
call.w SEQDESTROYSEQ 0002
@load ENG_TMPO.WRK
call.w SEQSETSEQPARAM 0002 0006 d:00000001
sleep 100
call.w SEQSETSEQPARAM 0002 0006 d:00000000
echo == and the clock's tempo is the new sequence's 100 bpm, not the 150 set before
call.w SEQCREATESEQ 0000 0000
call.w SEQSETSEQPARAM 0003 0006 d:00000001
sleep 100
echo == a load into the handle: 100 bpm too, though the file begins with 120
call.w SEQSETTEMPO 0003 d:00000000 3a98
sleep 100
call.w SEQSETSEQPARAM 0003 0006 d:00000000
call.w SEQDESTROYSEQ 0003
@load ENG_TMPO.WRK
call.w SEQSETSEQPARAM 0003 0006 d:00000001
sleep 100
echo == SeqClose and SeqOpen keep the handle: a load into 1 does not play, a new sequence in 2 and one in 3 does
call.w SEQSETSEQPARAM 0003 0006 d:00000000
@close
call.w SEQOPEN 0000 0000
@load ENG_TMPO.WRK
call.w SEQSETSEQPARAM 0001 0006 d:00000001
sleep 100
call.w SEQSETSEQPARAM 0001 0006 d:00000000
call.w SEQCREATESEQ 0000 0000
call.w SEQSETSEQPARAM 0002 0006 d:00000001
sleep 100
call.w SEQSETSEQPARAM 0002 0006 d:00000000
call.w SEQCREATESEQ 0000 0000
call.w SEQSETSEQPARAM 0003 0006 d:00000001
sleep 100
echo == a playback of it
@play
sleep 50
call.w SEQEXPIRED
@stop
@close

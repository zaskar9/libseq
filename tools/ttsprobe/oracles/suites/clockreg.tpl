#! secs 90
# The clock of 1.01 has a tempo ratio and a ppq of its own, as it has a running tempo (suite runtempo). Seen here
# through the MIDI Clocks of the sync output: one per ppq / 24 ticks of the clock, when parameter 6 of the playing
# sequence is set.
@open
@load ENG_TMPO.WRK
call.w SEQSETSEQPARAM 0001 0006 d:00000001
echo == the first sequence plays: 100 bpm at 120 ppq, a MIDI Clock every 5 ticks
sleep 150
call.w SEQCREATESEQ 0000 0000
call.d SEQSETPPQ 0002 00f0
call.w SEQSETSEQPARAM 0002 0006 d:00000001
echo == the ratio selected in it: 2.0, then 0.5
call.w SEQSELECTTEMPORATIO 0001 0002
sleep 100
call.w SEQSELECTTEMPORATIO 0001 0000
sleep 150
echo == a ratio changed in place does not count until it is selected again: 1.25
call.w SEQSETTEMPORATIO 0001 0000 0050
sleep 100
call.w SEQSELECTTEMPORATIO 0001 0000
sleep 100
echo == the ratio selected in another sequence counts too: 2.0, 1.0
call.w SEQSELECTTEMPORATIO 0002 0002
sleep 100
call.w SEQSELECTTEMPORATIO 0002 0001
sleep 100
echo == SeqSetPlayingSeq takes the sequence's ppq, 240, and not its ratio (sequence 1 has 1.25 selected)
call.w SEQSETPLAYINGSEQ 0002
sleep 100
call.w SEQSETPLAYINGSEQ 0001
sleep 100
call.w SEQSETPLAYINGSEQ 0002
sleep 150
echo == a ppq set after that does not reach the clock
call.d SEQSETPPQ 0002 0060
sleep 150
echo == a playback then: Song Position and the steps of Now by the sequence's 96, the clock by 240
call.d SEQSETNOW 0002 d:00000060
@play
sleep 100
call.d SEQGETNOW 0002
@stop
sleep 50
echo == chosen again: 96 ppq
call.w SEQSETPLAYINGSEQ 0002
sleep 150
echo == a Cakewalk load takes the ratio selected in the file: 2.0
call.w SEQSELECTTEMPORATIO 0001 0002
@save 0001 R2.WRK
call.w SEQSELECTTEMPORATIO 0001 0001
sleep 100
call.w SEQLOADCAKEWALKFILE "C:\PROBE\ORC\OUT\R2.WRK" 0000 null 0000 0000
sleep 100
echo == a MIDI file load does not, and it does not start the timer again
call.w SEQSELECTTEMPORATIO 0001 0000
sleep 55
@savemid 0001 R.MID
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\OUT\R.MID" 0000
sleep 105
call.w SEQSELECTTEMPORATIO 0001 0001
echo == SeqOpen sets ratio 1.0 and 120 ppq, whatever the playing sequence has
call.w SEQSETSEQPARAM 0002 0006 d:00000000
@close
call.w SEQCREATESEQ 0000 0000
call.d SEQSETPPQ 0001 00f0
call.w SEQSETSEQPARAM 0001 0006 d:00000001
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSELECTTEMPORATIO 0001 0002
call.w SEQSETTEMPO 0001 d:00000000 3a98
sleep 50
call.w SEQOPEN 0000 0000
sleep 100
call.w SEQSETPLAYINGSEQ 0001
sleep 100
@close

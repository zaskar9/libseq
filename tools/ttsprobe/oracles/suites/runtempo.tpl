#! secs 90
# The running tempo of 1.01: the tempo the engine's clock runs at, stopped or playing. The engine has one; it is
# not the tempo map of a sequence. Seen here through the MIDI Clocks of the sync output (one per 5 ticks at 120 ppq)
# and through Now.
@open
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0006 d:00000001
echo == stopped after SeqOpen: 100 bpm, though the map of the playing sequence begins with 120
sleep 150
echo == SeqSetTempo on the playing sequence sets it, whatever the tick: 240 bpm, 30 bpm, 250 bpm
call.w SEQSETTEMPO 0001 d:00000f00 5dc0
sleep 100
call.w SEQSETTEMPO 0001 d:00000f00 0bb8
sleep 300
call.w SEQSETTEMPO 0001 d:00000f00 61a8
sleep 100
echo == SeqInsTempo, SeqDelTempo and SeqRecalcTempoMap do not
call.w SEQINSTEMPO 0001 d:00000f10 2710
sleep 100
call.w SEQDELTEMPO 0001 d:00000f10
sleep 100
call.w SEQRECALCTEMPOMAP 0001
sleep 100
echo == SeqClearTempoMap does: 80 bpm
call.w SEQCLEARTEMPOMAP 0001 1f40
sleep 150
echo == another sequence: neither
call.w SEQCREATESEQ 0000 0000
call.w SEQSETTEMPO 0002 d:00000000 61a8
sleep 100
call.w SEQCLEARTEMPOMAP 0002 2ee0
sleep 100
echo == SeqSetPlayingSeq keeps it
call.w SEQSETSEQPARAM 0002 0006 d:00000001
call.w SEQSETPLAYINGSEQ 0002
sleep 100
echo == a Cakewalk load keeps it
@load ENG_TMPO.WRK
sleep 100
echo == a MIDI file load keeps it
call.w SEQSETTEMPO 0002 d:00000000 3a98
sleep 100
@savemid 0003 RT.MID
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\OUT\RT.MID" 0000
sleep 100
echo == a start sets it to the tempo at the start position: sequence 3 from tick 240, 120 bpm
call.w SEQSETPLAYINGSEQ 0003
call.w SEQSETSEQPARAM 0003 0006 d:00000001
call.d SEQSETNOW 0003 d:000000f0
@play
sleep 200
call.d SEQGETNOW 0003
echo == SeqSetTempo on another sequence during the playback: nothing
call.w SEQSETTEMPO 0001 d:00000000 0bb8
sleep 100
call.d SEQGETNOW 0003
echo == on the one that plays, for a tick far away: 30 bpm at once
call.w SEQSETTEMPO 0003 d:00000f00 0bb8
sleep 400
call.d SEQGETNOW 0003
echo == 250 bpm, until the playback comes to the map's next tempo (60 bpm at 480), then on through the map
call.w SEQSETTEMPO 0003 d:00000f00 61a8
sleep 2000
call.d SEQGETNOW 0003
sleep 4000
call.d SEQGETNOW 0003
@stop
echo == stopped: the tempo the playback came to
sleep 200
echo == a playback to its end: the same
call.d SEQSETNOW 0003 d:00000618
@play
idle 3000
sleep 200
echo == SeqClose: 100 bpm; SeqOpen when the ports open: 100 bpm; a second SeqOpen: nothing
call.w SEQSETTEMPO 0003 d:00000000 3a98
sleep 100
@close
@load ENG_TMPO.WRK
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0006 d:00000001
call.w SEQSETTEMPO 0001 d:00000000 3a98
call.w SEQOPEN 0000 0000
sleep 200
call.w SEQSETTEMPO 0001 d:00000000 3a98
call.w SEQOPEN 0000 0000
sleep 100
@close
@close

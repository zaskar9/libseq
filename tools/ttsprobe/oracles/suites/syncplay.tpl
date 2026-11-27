#! secs 90
# Playbacks with the MIDI sync output on: the MIDI Clocks and what plays go out in tick order within a timer run;
# MIDI Start or Continue comes after what the streams send at a start; after the end the clock runs at the tempo
# the playback came to.
@open
@load FURELISE.WRK
@load ENG_TMPO.WRK
@load ENG_CHAS.WRK
call.w SEQSETSTANDBYSEQ 0000
call.w SEQSETSEQPARAM 0001 0006 d:00000001
call.w SEQSETSEQPARAM 0002 0006 d:00000001
call.w SEQSETSEQPARAM 0003 0006 d:00000001
echo == FURELISE
call.w SEQSETPLAYINGSEQ 0001
sleep 100
@play
idle 30000
echo == ENG_TMPO
call.w SEQSETPLAYINGSEQ 0002
call.d SEQGETNOW 0002
sleep 100
@play
idle 12000
echo == ENG_CHAS
call.w SEQSETPLAYINGSEQ 0003
call.d SEQGETNOW 0003
sleep 100
@play
idle 12000
@close

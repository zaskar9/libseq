#! ini OPENFAIL.INI
#! box Twelve Tone Systems Sequencer Engine
#! esc Select MIDI Devices
#! secs 90
# An opening can fail. TTSSEQ.INI assigns an output device that does not exist. The engine shows a message box, then its
# device dialog; the recording answers the box and gives the dialog up (see mkoracles.sh, "#! box" and "#! esc"). SeqOpen
# then returns 0 and does not count: the next SeqOpen tries again. The engine works on, with its ports closed.
@open
buf 0 64
call.w SEQGETPORTNAME 0000 @0
dump 0 0 16
call.w SEQCREATESEQ 0000 0000
call.w SEQTXMIDIMSG 0000 0000 0090 003c 0040
echo == the count is still 0: SeqOpen tries again
call.w SEQOPEN 0000 0000
echo == SeqClose makes the count -1; the next SeqOpen only counts and returns 1; the one after it tries again
call.w SEQCLOSE
call.w SEQOPEN 0000 0000
call.w SEQOPEN 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQCLOSE

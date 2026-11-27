#! input OPENCLS.TXT
#! secs 30
# Before the first SeqOpen. The engine answers calls, but the first SeqOpen call clears its table of sequences: what was
# created before is gone. The thru settings, the playing sequence and the notes on stay. (No timer runs here: with one
# running before the ports have ever opened, the engine loses sequences at a timer run.)
load TTSSEQ.DLL
echo == before the first SeqOpen
call.w SEQGETVERSION
call.w SEQEXPIRED
call.w SEQIDLE
call.w SEQTXMIDIMSG 0000 0000 0090 003c 0040
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0002 0000 0000
call.w SEQSETSEQPARAM 0001 0009 d:00000005
call.d SEQGETSEQPARAM 0001 0009
call.w SEQSETSEQPARAM 0002 0000 d:00000001
echo == a SeqClose first: the count is -1, and the sequences go as at every SeqClose
call.w SEQCLOSE
call.w SEQCREATESEQ 0000 0000
call.w SEQSETSEQPARAM 0001 0009 d:00000006
echo == the first SeqOpen call (the count becomes 0, nothing opens): the sequence is gone
call.w SEQOPEN 0000 0000
call.w SEQCREATESEQ 0000 0000
call.d SEQGETSEQPARAM 0001 0009
call.w SEQCREATESEQ 0000 0000
echo == the second (the ports open): the sequences stay
call.w SEQOPEN 0000 0000
call.w SEQCREATESEQ 0000 0000
echo == the thru channel is the 6 set before, and the note sent before is on
sleep 50
call.w SEQTXMIDIMSG 0000 0000 0090 003c 0041
sleep 10
@close

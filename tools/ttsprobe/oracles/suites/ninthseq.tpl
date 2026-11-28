# The engine has eight places for sequences. With all taken, SeqCreateSeq and the loads show a
# message box ("SEQ Server:", "SeqCreateSeq(): out of HSEQ's") and return 0; the loads leave file
# error 1. The recording answers the boxes (see mkoracles.sh, "#! box").
#! box SEQ Server
@open
call.w SEQCREATESEQ 0000 0000
call.w SEQSAVEMIDIFILE 0001 "C:\PROBE\ORC\OUT\ONE.MID" d:00000000
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
echo == the ninth
call.w SEQCREATESEQ 0000 0000
call.w SEQGETFILEERROR
echo == loads with all places taken
@load ENG_TMPO.WRK
call.w SEQGETFILEERROR
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\OUT\ONE.MID" 0000
call.w SEQGETFILEERROR
echo == with a place free again
call.w SEQDESTROYSEQ 0005
call.w SEQCREATESEQ 0000 0000
call.w SEQDESTROYSEQ 0003
@load ENG_TMPO.WRK
call.w SEQGETFILEERROR
@close

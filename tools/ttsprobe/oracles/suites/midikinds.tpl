#! secs 60
# A MIDI file load offers every meta event it does not know, and every sysex message, to the procedures of the
# registered event kinds: message 6 with length 0 asks, and the first procedure that answers is called again with
# length 7 to read the event from the file (here: seven bytes, the length byte and six more). A meta event that was
# taken stays in the stream as a string event of that kind; a sysex message does not. Meta events 7F and 51 are not
# offered. The event at the question is the reader's own, with whatever the last message left in it.
@open
buf 0 16
buf 1 64
cbmask 6
call.w SEQREGISTEREVENTKIND "A" cb4 d:00000000
call.w SEQREGISTEREVENTKIND "B" cb4 d:00000000
echo == both procedures answer 0: every event is offered to both and passed over
cbdo cb4 06 dumpcb 1 0 8
cbdo cb4 06 ret 0
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\KTRACK.MID" 0000
cbdo -
call.w SEQGETFILEERROR
call.d SEQSTREAMLEN 0100
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.d SEQSEEK 0100 0000 d:00000002
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.d SEQSEEK 0100 0000 d:00000003
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.w SEQDESTROYSEQ 0001
echo == the procedures answer 1 and read: kind A takes each
cbdo cb4 06 dumpcb 1 0 8
cbdo cb4 06 fill 1 0 ee ee ee ee ee ee ee ee
cbdo cb4 06 call.w SEQIOREAD 0000 @1 %w3
cbdo cb4 06 dump 1 0 8
cbdo cb4 06 fillcb 1 4 a1 a2 a3
cbdo cb4 06 ret 1
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\KTRACK.MID" 0000
cbdo -
call.w SEQGETFILEERROR
call.d SEQSTREAMLEN 0100
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.d SEQSEEK 0100 0000 d:00000002
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.d SEQSEEK 0100 0000 d:00000003
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.w SEQDESTROYSEQ 0001
echo == an unknown meta event in the first track: taken, it is an event of stream 0, and the second track is not read
cbdo cb4 06 dumpcb 1 0 8
cbdo cb4 06 fill 1 0 ee ee ee ee ee ee ee ee
cbdo cb4 06 call.w SEQIOREAD 0000 @1 %w3
cbdo cb4 06 dump 1 0 8
cbdo cb4 06 fillcb 1 4 a1 a2 a3
cbdo cb4 06 ret 1
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\KFIRST.MID" 0000
cbdo -
call.w SEQGETFILEERROR
call.d SEQSTREAMLEN 0100
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.d SEQSEEK 0100 0000 d:00000002
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.d SEQSEEK 0100 0000 d:00000003
call.w SEQGETEVT 0100 @0
dump 0 0 8
call.w SEQDESTROYSEQ 0001
echo == a procedure that answers 1 to the question and 0 to the reading: the load fails
cbdo cb4 06 dumpcb 1 0 8
cbdo cb4 06 ret 0
cbdo1 cb4 06 ret 1
call.w SEQLOADMIDIFILE "C:\PROBE\ORC\KTRACK.MID" 0000
cbdo -
call.w SEQGETFILEERROR
@close

#! secs 30
# The channel on which a stream's patch, volume and pan go out when the stream has no channel of its own: the low
# four bits of the status of its first event, whatever kind of event that is. With no event nothing goes out.
@open
buf 2 16
call.w SEQCREATESEQ 0000 0000
call.w SEQSETPLAYINGSEQ 0001
echo == a stream whose first event is a string event of kind 5, then a note on channel 4: the patch goes out on channel 6 (C5), not before there is an event
call.w SEQCREATESTREAM 0001 0000 0000
call.w SEQSETSTREAMPARAM 0100 0005 d:00000011
fill 2 0 00 00 00 05 55 66 77 88
call.w SEQINSEVT 0100 @2
call.w SEQSETSTREAMPARAM 0100 0005 d:00000012
fill 2 0 10 00 00 93 3c 40 05 00
call.d SEQSEEK 0100 0002 d:00000000
call.w SEQINSEVT 0100 @2
call.w SEQSETSTREAMPARAM 0100 0005 d:00000013
echo == a first event with status F6: channel 7
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 00 00 00 f6 55 66 77 88
call.w SEQINSEVT 0101 @2
call.w SEQSETSTREAMPARAM 0101 0005 d:00000021
fill 2 0 10 00 00 93 3c 40 05 00
call.d SEQSEEK 0101 0002 d:00000000
call.w SEQINSEVT 0101 @2
call.w SEQSETSTREAMPARAM 0101 0005 d:00000022
echo == notes on channel 4 and, inserted before it, on channel 8: the first event's channel, 8, for patch, volume and pan
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 10 00 00 93 3c 40 05 00
call.w SEQINSEVT 0102 @2
fill 2 0 00 00 00 97 3c 40 05 00
call.d SEQSEEK 0102 0000 d:00000000
call.w SEQINSEVT 0102 @2
call.w SEQSETSTREAMPARAM 0102 0005 d:00000031
call.w SEQSETSTREAMPARAM 0102 0006 d:00000032
call.w SEQSETSTREAMPARAM 0102 000a d:00000033
@close

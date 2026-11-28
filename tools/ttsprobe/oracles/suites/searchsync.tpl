#! input SRCHSYNC.TXT
#! secs 90
#! irq
# Sequence parameter 3 ("Now jumped") and the search-back while a start waits for MIDI sync or time code.
@open
buf 1 16
buf 2 64
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 00 00 00 c0 05 00 00 00
call.d SEQSEEK 0100 0000 d:00000000
call.w SEQINSEVT 0100 @2
fill 2 0 00 00 00 e0 00 50 00 00
call.d SEQSEEK 0100 0000 d:00000001
call.w SEQINSEVT 0100 @2
fill 2 0 00 00 00 b0 01 30 00 00
call.d SEQSEEK 0100 0000 d:00000002
call.w SEQINSEVT 0100 @2
fill 2 0 00 00 00 b0 40 7f 00 00
call.d SEQSEEK 0100 0000 d:00000003
call.w SEQINSEVT 0100 @2
fill 2 0 00 00 00 b0 07 55 00 00
call.d SEQSEEK 0100 0000 d:00000004
call.w SEQINSEVT 0100 @2
fill 2 0 58 02 00 90 3c 40 0a 00
call.d SEQSEEK 0100 0000 d:00000005
call.w SEQINSEVT 0100 @2
fill 2 0 d0 02 00 90 3e 40 0a 00
call.d SEQSEEK 0100 0000 d:00000006
call.w SEQINSEVT 0100 @2
call.w SEQSETSTREAMPARAM 0100 0007 d:00000000
call.w SEQSETSTREAMPARAM 0100 0005 d:00000009
call.w SEQSETSEQPARAM 0001 000d d:00000000
call.w SEQSETSEQPARAM 0001 000e d:00000000
call.w SEQSETSEQPARAM 0001 0010 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSTANDBYSEQ 0000
call.w SEQSETSRCCLOCK 0001
echo == MIDI sync, playback: search-back on; Start. The start call makes tick 0 the playback's position first (no search-back there, flag cleared); the Start sets Now to 0 (flag set)
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.d SEQGETSEQPARAM 0001 0003
sleep 200
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, playback: search-back on; Continue. No search-back: the flag was cleared when the wait began
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, playback: search-back on; Song Position 4, then Continue. The Song Position sets Now (flag set), the search-back for it goes out, the flag is cleared
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, playback: search-back on; the same with the flag cleared by hand before the start
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.w SEQSETSEQPARAM 0001 0003 d:00000000
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, playback: search-back on; Song Position 4, then Start
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, playback: search-back on; Song Position 0, then Continue: no search-back for tick 0
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, playback: search-back off; flag cleared by hand, Start
call.w SEQSETSEQPARAM 0001 0001 d:00000000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.w SEQSETSEQPARAM 0001 0003 d:00000000
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, playback: search-back off; flag cleared by hand, Continue: nothing sets it
call.w SEQSETSEQPARAM 0001 0001 d:00000000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.w SEQSETSEQPARAM 0001 0003 d:00000000
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, playback: search-back off; flag cleared by hand, Song Position 4, then Continue
call.w SEQSETSEQPARAM 0001 0001 d:00000000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.w SEQSETSEQPARAM 0001 0003 d:00000000
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, playback: search-back on; Song Position 4 before the start call, then Continue. Now stays until the call; the call takes the position at once (Now, flag, search-back), the Continue sends nothing
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, playback: search-back on; Song Position 4 before the start call, then Start
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, playback: search-back on; Continue with no Song Position since: the old one is not used again
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, playback: search-back off; flag cleared by hand, Song Position 4 before the start call, then Continue
call.w SEQSETSEQPARAM 0001 0001 d:00000000
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.w SEQSETSEQPARAM 0001 0003 d:00000000
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, playback: search-back on; Song Position 0 before the start call, then Continue
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, take: search-back on; Continue
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
call.w SEQRECORDSTOP
fill 1 0 00 00
call.w SEQRECORDCLEANUP 0001 0000 0000 @1
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, take: search-back on; Song Position 4, then Continue
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
call.w SEQRECORDSTOP
fill 1 0 00 00
call.w SEQRECORDCLEANUP 0001 0000 0000 @1
call.d SEQGETSEQPARAM 0001 0003
sleep 100
echo == MIDI sync, take: search-back on; Start
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.d SEQGETSEQPARAM 0001 0003
sleep 150
call.w SEQRECORDSTART 0000 d:00000000 d:00000000 null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 50
call.w SEQRECORDSTOP
fill 1 0 00 00
call.w SEQRECORDCLEANUP 0001 0000 0000 @1
call.d SEQGETSEQPARAM 0001 0003
sleep 100
call.w SEQSETSRCCLOCK 0003
call.w SEQSETFPS 0001 0019
echo == time code: search-back on, Song Position on; flag cleared by hand. The lock sets Now (flag set); the search-back goes out, then the Song Position, and the flag is cleared
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000001
call.d SEQSETNOW 0001 d:000000f0
call.w SEQSETSEQPARAM 0001 0003 d:00000000
call.d SEQGETSEQPARAM 0001 0003
sleep 700
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 300
call.d SEQGETSEQPARAM 0001 0003
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 1500
echo == time code: search-back off, Song Position on; flag cleared by hand. The lock sets it and nothing clears it
call.w SEQSETSEQPARAM 0001 0001 d:00000000
call.w SEQSETSEQPARAM 0001 0004 d:00000001
call.d SEQSETNOW 0001 d:000000f0
call.w SEQSETSEQPARAM 0001 0003 d:00000000
call.d SEQGETSEQPARAM 0001 0003
sleep 300
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 300
call.d SEQGETSEQPARAM 0001 0003
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 1500
echo == time code: search-back on, Song Position off; flag set
call.w SEQSETSEQPARAM 0001 0001 d:00000001
call.w SEQSETSEQPARAM 0001 0004 d:00000000
call.d SEQSETNOW 0001 d:000000f0
call.d SEQGETSEQPARAM 0001 0003
sleep 300
call.w SEQPLAYSTART null
call.d SEQGETSEQPARAM 0001 0003
call.d SEQGETNOW 0001
sleep 300
call.d SEQGETSEQPARAM 0001 0003
@stop
call.d SEQGETSEQPARAM 0001 0003
sleep 1500
@close

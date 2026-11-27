#! secs 60
# What a playback leaves for SeqIdle: sysex bank events and the play message of string events. The timer keeps a copy of
# each in a ring of 64, and SeqIdle takes them out while a playback runs.
@open
buf 1 128
buf 2 16
cbmask 6
cbret 0
echo == sysex events wait for SeqIdle, in their order
@load ENG_SYSX.WRK
call.w SEQSETPLAYINGSEQ 0001
@play
sleep 2300
call.w SEQIDLE
sleep 50
call.w SEQIDLE
@stop
sleep 50
echo == a stop keeps them, SeqIdle does nothing while stopped, the next playback's SeqIdle sends them
call.d SEQSETNOW 0001 d:00000000
@play
sleep 300
@stop
sleep 50
call.w SEQIDLE
sleep 50
call.d SEQSETNOW 0001 d:000000f0
@play
sleep 50
call.w SEQIDLE
@stop
sleep 50
echo == at the end of a playback: the waiting events, then the stop output
call.d SEQSETNOW 0001 d:000001a4
@play
sleep 1000
call.w SEQEXPIRED
call.w SEQIDLE
call.w SEQEXPIRED
sleep 50
echo == the bank is looked up when the event goes out, in the sequence that plays then
@load E2_KORD.WRK
call.d SEQSETNOW 0001 d:00000000
@play
sleep 100
@stop
call.w SEQSETPLAYINGSEQ 0002
@play
sleep 100
call.w SEQIDLE
@stop
sleep 50
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == string events: the play message (1) comes from SeqIdle, with the event as it was when its time came
call.w SEQREGISTEREVENTKIND "V0" cb4 d:00000000
call.w SEQREGISTEREVENTKIND "V1" cb4 d:00000001
cbdo cb4 * dumpcb 1 0 8
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
let 1
fill 2 0 01 00 00 01 a0 00 00 00
call.d SEQSEEK %1 0000 d:00000000
call.w SEQINSEVT %1 @2
fill 2 0 02 00 00 01 a1 00 00 00
call.d SEQSEEK %1 0000 d:00000001
call.w SEQINSEVT %1 @2
fill 2 0 f0 00 00 90 3c 40 08 00
call.d SEQSEEK %1 0000 d:00000002
call.w SEQINSEVT %1 @2
call.w SEQSETSTREAMPARAM %1 0007 d:00000000
call.w SEQSETPLAYINGSEQ 0001
@play
sleep 100
fill 2 0 01 00 00 01 b0 11 22 33
call.d SEQSEEK %1 0000 d:00000000
call.w SEQPUTEVT %1 @2
call.d SEQSEEK %1 0000 d:00000001
call.w SEQDELEVT %1
call.w SEQIDLE
@stop
echo == they outlive their sequence
call.d SEQSETNOW 0001 d:00000000
@play
sleep 100
@stop
call.w SEQDESTROYSEQ 0001
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 f0 00 00 90 3c 40 08 00
call.d SEQSEEK %1 0000 d:00000000
call.w SEQINSEVT %1 @2
call.w SEQSETPLAYINGSEQ 0001
@play
sleep 50
call.w SEQIDLE
@stop
call.w SEQDESTROYSEQ 0001
echo == the ring: of 66 waiting events the last 2 are left; kinds that do not play (V1) and unknown kinds (5) take no place
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 01 00 00 02 00 00 00 00
call.d SEQSEEK %1 0000 d:00000000
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 02 01 00 00 00
call.d SEQSEEK %1 0000 d:00000001
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 02 02 00 00 00
call.d SEQSEEK %1 0000 d:00000002
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 05 03 00 00 00
call.d SEQSEEK %1 0000 d:00000003
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 05 04 00 00 00
call.d SEQSEEK %1 0000 d:00000004
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 05 05 00 00 00
call.d SEQSEEK %1 0000 d:00000005
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 06 00 00 00
call.d SEQSEEK %1 0000 d:00000006
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 07 00 00 00
call.d SEQSEEK %1 0000 d:00000007
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 08 00 00 00
call.d SEQSEEK %1 0000 d:00000008
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 09 00 00 00
call.d SEQSEEK %1 0000 d:00000009
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 0a 00 00 00
call.d SEQSEEK %1 0000 d:0000000a
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 0b 00 00 00
call.d SEQSEEK %1 0000 d:0000000b
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 0c 00 00 00
call.d SEQSEEK %1 0000 d:0000000c
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 0d 00 00 00
call.d SEQSEEK %1 0000 d:0000000d
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 0e 00 00 00
call.d SEQSEEK %1 0000 d:0000000e
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 0f 00 00 00
call.d SEQSEEK %1 0000 d:0000000f
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 10 00 00 00
call.d SEQSEEK %1 0000 d:00000010
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 11 00 00 00
call.d SEQSEEK %1 0000 d:00000011
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 12 00 00 00
call.d SEQSEEK %1 0000 d:00000012
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 13 00 00 00
call.d SEQSEEK %1 0000 d:00000013
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 14 00 00 00
call.d SEQSEEK %1 0000 d:00000014
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 15 00 00 00
call.d SEQSEEK %1 0000 d:00000015
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 16 00 00 00
call.d SEQSEEK %1 0000 d:00000016
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 17 00 00 00
call.d SEQSEEK %1 0000 d:00000017
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 18 00 00 00
call.d SEQSEEK %1 0000 d:00000018
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 19 00 00 00
call.d SEQSEEK %1 0000 d:00000019
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 1a 00 00 00
call.d SEQSEEK %1 0000 d:0000001a
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 1b 00 00 00
call.d SEQSEEK %1 0000 d:0000001b
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 1c 00 00 00
call.d SEQSEEK %1 0000 d:0000001c
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 1d 00 00 00
call.d SEQSEEK %1 0000 d:0000001d
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 1e 00 00 00
call.d SEQSEEK %1 0000 d:0000001e
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 1f 00 00 00
call.d SEQSEEK %1 0000 d:0000001f
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 20 00 00 00
call.d SEQSEEK %1 0000 d:00000020
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 21 00 00 00
call.d SEQSEEK %1 0000 d:00000021
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 22 00 00 00
call.d SEQSEEK %1 0000 d:00000022
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 23 00 00 00
call.d SEQSEEK %1 0000 d:00000023
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 24 00 00 00
call.d SEQSEEK %1 0000 d:00000024
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 25 00 00 00
call.d SEQSEEK %1 0000 d:00000025
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 26 00 00 00
call.d SEQSEEK %1 0000 d:00000026
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 27 00 00 00
call.d SEQSEEK %1 0000 d:00000027
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 28 00 00 00
call.d SEQSEEK %1 0000 d:00000028
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 29 00 00 00
call.d SEQSEEK %1 0000 d:00000029
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 2a 00 00 00
call.d SEQSEEK %1 0000 d:0000002a
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 2b 00 00 00
call.d SEQSEEK %1 0000 d:0000002b
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 2c 00 00 00
call.d SEQSEEK %1 0000 d:0000002c
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 2d 00 00 00
call.d SEQSEEK %1 0000 d:0000002d
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 2e 00 00 00
call.d SEQSEEK %1 0000 d:0000002e
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 2f 00 00 00
call.d SEQSEEK %1 0000 d:0000002f
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 30 00 00 00
call.d SEQSEEK %1 0000 d:00000030
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 31 00 00 00
call.d SEQSEEK %1 0000 d:00000031
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 32 00 00 00
call.d SEQSEEK %1 0000 d:00000032
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 33 00 00 00
call.d SEQSEEK %1 0000 d:00000033
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 34 00 00 00
call.d SEQSEEK %1 0000 d:00000034
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 35 00 00 00
call.d SEQSEEK %1 0000 d:00000035
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 36 00 00 00
call.d SEQSEEK %1 0000 d:00000036
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 37 00 00 00
call.d SEQSEEK %1 0000 d:00000037
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 38 00 00 00
call.d SEQSEEK %1 0000 d:00000038
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 39 00 00 00
call.d SEQSEEK %1 0000 d:00000039
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 3a 00 00 00
call.d SEQSEEK %1 0000 d:0000003a
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 3b 00 00 00
call.d SEQSEEK %1 0000 d:0000003b
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 3c 00 00 00
call.d SEQSEEK %1 0000 d:0000003c
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 3d 00 00 00
call.d SEQSEEK %1 0000 d:0000003d
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 3e 00 00 00
call.d SEQSEEK %1 0000 d:0000003e
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 3f 00 00 00
call.d SEQSEEK %1 0000 d:0000003f
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 40 00 00 00
call.d SEQSEEK %1 0000 d:00000040
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 41 00 00 00
call.d SEQSEEK %1 0000 d:00000041
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 42 00 00 00
call.d SEQSEEK %1 0000 d:00000042
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 43 00 00 00
call.d SEQSEEK %1 0000 d:00000043
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 44 00 00 00
call.d SEQSEEK %1 0000 d:00000044
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 45 00 00 00
call.d SEQSEEK %1 0000 d:00000045
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 46 00 00 00
call.d SEQSEEK %1 0000 d:00000046
call.w SEQINSEVT %1 @2
fill 2 0 01 00 00 01 47 00 00 00
call.d SEQSEEK %1 0000 d:00000047
call.w SEQINSEVT %1 @2
fill 2 0 f0 00 00 90 3c 40 08 00
call.d SEQSEEK %1 0000 d:00000048
call.w SEQINSEVT %1 @2
call.w SEQSETSTREAMPARAM %1 0007 d:00000000
call.w SEQSETPLAYINGSEQ 0001
@play
sleep 100
call.w SEQIDLE
@stop
echo == exactly 64 more: none is left
call.w SEQDELETERANGE %1 d:00000000 d:00000008
call.d SEQSTREAMLEN %1
call.d SEQSETNOW 0001 d:00000000
@play
sleep 100
call.w SEQIDLE
@stop
cbdo -
call.w SEQUNREGISTEREVENTKIND "V0"
call.w SEQUNREGISTEREVENTKIND "V1"
call.w SEQDESTROYSEQ 0001
echo == SeqClose: the waiting events stay, the event kinds go
call.w SEQREGISTEREVENTKIND "V0" cb4 d:00000000
cbdo cb4 * dumpcb 1 0 8
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
let 1
fill 2 0 01 00 00 01 c0 00 00 00
call.d SEQSEEK %1 0000 d:00000000
call.w SEQINSEVT %1 @2
fill 2 0 02 00 00 01 c1 00 00 00
call.d SEQSEEK %1 0000 d:00000001
call.w SEQINSEVT %1 @2
fill 2 0 f0 00 00 90 3c 40 08 00
call.d SEQSEEK %1 0000 d:00000002
call.w SEQINSEVT %1 @2
call.w SEQSETSTREAMPARAM %1 0007 d:00000000
call.w SEQSETPLAYINGSEQ 0001
@play
sleep 100
@stop
call.w SEQOPEN 0000 0000
call.w SEQCLOSE
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
let 1
fill 2 0 01 00 00 01 c2 00 00 00
call.d SEQSEEK %1 0000 d:00000000
call.w SEQINSEVT %1 @2
fill 2 0 f0 00 00 90 3c 40 08 00
call.d SEQSEEK %1 0000 d:00000001
call.w SEQINSEVT %1 @2
call.w SEQSETSTREAMPARAM %1 0007 d:00000000
call.w SEQSETPLAYINGSEQ 0001
echo no kind 1 now: SeqIdle calls nothing
call.d SEQSETNOW 0001 d:00000064
@play
sleep 50
call.w SEQIDLE
@stop
echo a kind 1 again
call.w SEQREGISTEREVENTKIND "W" cb4 d:00000000
call.d SEQSETNOW 0001 d:00000064
@play
sleep 50
call.w SEQIDLE
@stop
call.d SEQSETNOW 0001 d:00000000
@play
sleep 50
@stop
call.w SEQCLOSE
echo == closed and open again, with a kind 1 again: the one that waited
call.w SEQOPEN 0000 0000
call.w SEQREGISTEREVENTKIND "X" cb4 d:00000000
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
let 1
fill 2 0 f0 00 00 90 3c 40 08 00
call.d SEQSEEK %1 0000 d:00000000
call.w SEQINSEVT %1 @2
call.w SEQSETSTREAMPARAM %1 0007 d:00000000
call.w SEQSETPLAYINGSEQ 0001
@play
sleep 50
call.w SEQIDLE
@stop
cbdo -
@close

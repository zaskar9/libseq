#! secs 30
# A stream with string events whose kind is not registered, and one with status 0: a save writes nothing for them.
# The .WRK file's stream chunk still counts them; the MIDI file leaves them out.
@open
buf 2 16
echo == four events: a note, an event with status 0, one with status 5 (no kind is registered), a channel pressure
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0001 0000 0000
fill 2 0 00 00 00 90 3c 40 05 00
call.w SEQINSEVT 0100 @2
fill 2 0 10 00 00 00 11 22 33 44
call.d SEQSEEK 0100 0002 d:00000000
call.w SEQINSEVT 0100 @2
fill 2 0 20 00 00 05 55 66 77 88
call.d SEQSEEK 0100 0002 d:00000000
call.w SEQINSEVT 0100 @2
fill 2 0 30 00 00 d0 3e 40 05 00
call.d SEQSEEK 0100 0002 d:00000000
call.w SEQINSEVT 0100 @2
call.d SEQSTREAMLEN 0100
@save 0001 NOKIND.WRK
@savemid 0001 NOKIND.MID
call.w SEQGETFILEERROR
@close

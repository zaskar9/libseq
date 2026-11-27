#! secs 20
# SeqGetStreamAllParams: the first word of the caller's record says how many bytes it has. With 22 or more the record
# is filled; with fewer only that word is set, to 22. The result is 22 either way.
@open
buf 0 64
@load ENG_ORDR.WRK
call.w SEQSETSTREAMPARAM 0100 0005 d:00000007
fill 0 0 00 00 ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee
call.w SEQGETSTREAMALLPARAMS 0100 @0
dump 0 0 26
fill 0 0 02 00 ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee
call.w SEQGETSTREAMALLPARAMS 0100 @0
dump 0 0 26
fill 0 0 15 00 ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee
call.w SEQGETSTREAMALLPARAMS 0100 @0
dump 0 0 26
fill 0 0 16 00 ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee
call.w SEQGETSTREAMALLPARAMS 0100 @0
dump 0 0 26
fill 0 0 17 00 ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee
call.w SEQGETSTREAMALLPARAMS 0100 @0
dump 0 0 26
fill 0 0 00 01 ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee
call.w SEQGETSTREAMALLPARAMS 0100 @0
dump 0 0 26
fill 0 0 ff ff ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee ee
call.w SEQGETSTREAMALLPARAMS 0100 @0
dump 0 0 26
@close

#! secs 60
# SeqTempoCopy and SeqMeterCopy: the two words before the pointer are "cut" and "close up".
@open
buf 0 16
buf 1 16
echo == tempo, 480 to 720, neither word: a copy, the map stays
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2af8
call.w SEQINSTEMPO 0001 d:000001e0 2ee0
call.w SEQINSTEMPO 0001 d:000002d0 32c8
call.w SEQINSTEMPO 0001 d:000003c0 36b0
call.w SEQINSTEMPO 0001 d:000004b0 3a98
fill 1 0 ee ee
call.w SEQTEMPOCOPY 0001 0002 d:000001e0 d:000002d0 d:00000000 @1
dump 1 0 2
call.w SEQGETTEMPOMAPLEN 0001
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0003 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0004 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0005 @0
dump 0 0 4
call.w SEQGETTEMPOMAPLEN 0002
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0003 @0
dump 0 0 4
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == tempo, 480 to 720, cut: the entries in the range leave the map, the later ones stay where they are
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2af8
call.w SEQINSTEMPO 0001 d:000001e0 2ee0
call.w SEQINSTEMPO 0001 d:000002d0 32c8
call.w SEQINSTEMPO 0001 d:000003c0 36b0
call.w SEQINSTEMPO 0001 d:000004b0 3a98
fill 1 0 ee ee
call.w SEQTEMPOCOPY 0001 0002 d:000001e0 d:000002d0 d:00010000 @1
dump 1 0 2
call.w SEQGETTEMPOMAPLEN 0001
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0003 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0004 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0005 @0
dump 0 0 4
call.w SEQGETTEMPOMAPLEN 0002
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0003 @0
dump 0 0 4
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == tempo, 480 to 720, cut and close up: the later entries move earlier by 240 (thru - from)
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2af8
call.w SEQINSTEMPO 0001 d:000001e0 2ee0
call.w SEQINSTEMPO 0001 d:000002d0 32c8
call.w SEQINSTEMPO 0001 d:000003c0 36b0
call.w SEQINSTEMPO 0001 d:000004b0 3a98
fill 1 0 ee ee
call.w SEQTEMPOCOPY 0001 0002 d:000001e0 d:000002d0 d:00010001 @1
dump 1 0 2
call.w SEQGETTEMPOMAPLEN 0001
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0003 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0004 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0005 @0
dump 0 0 4
call.w SEQGETTEMPOMAPLEN 0002
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0003 @0
dump 0 0 4
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == tempo, 480 to 720, close up without cut: nothing more than a copy
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2af8
call.w SEQINSTEMPO 0001 d:000001e0 2ee0
call.w SEQINSTEMPO 0001 d:000002d0 32c8
call.w SEQINSTEMPO 0001 d:000003c0 36b0
call.w SEQINSTEMPO 0001 d:000004b0 3a98
fill 1 0 ee ee
call.w SEQTEMPOCOPY 0001 0002 d:000001e0 d:000002d0 d:00000001 @1
dump 1 0 2
call.w SEQGETTEMPOMAPLEN 0001
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0003 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0004 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0005 @0
dump 0 0 4
call.w SEQGETTEMPOMAPLEN 0002
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0003 @0
dump 0 0 4
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == tempo, 480 to 720, cut and close up with no clipboard (sequence 0)
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2af8
call.w SEQINSTEMPO 0001 d:000001e0 2ee0
call.w SEQINSTEMPO 0001 d:000002d0 32c8
call.w SEQINSTEMPO 0001 d:000003c0 36b0
call.w SEQINSTEMPO 0001 d:000004b0 3a98
fill 1 0 ee ee
call.w SEQTEMPOCOPY 0001 0000 d:000001e0 d:000002d0 d:00010001 @1
dump 1 0 2
call.w SEQGETTEMPOMAPLEN 0001
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0003 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0004 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0005 @0
dump 0 0 4
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == tempo, 480 to 720, no clipboard and no cut: nothing, and the call answers 1
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2af8
call.w SEQINSTEMPO 0001 d:000001e0 2ee0
call.w SEQINSTEMPO 0001 d:000002d0 32c8
call.w SEQINSTEMPO 0001 d:000003c0 36b0
call.w SEQINSTEMPO 0001 d:000004b0 3a98
fill 1 0 ee ee
call.w SEQTEMPOCOPY 0001 0000 d:000001e0 d:000002d0 d:00000000 @1
dump 1 0 2
call.w SEQGETTEMPOMAPLEN 0001
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0003 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0004 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0005 @0
dump 0 0 4
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == tempo, 0 to 240, cut and close up: the first entry
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2af8
call.w SEQINSTEMPO 0001 d:000001e0 2ee0
call.w SEQINSTEMPO 0001 d:000002d0 32c8
call.w SEQINSTEMPO 0001 d:000003c0 36b0
call.w SEQINSTEMPO 0001 d:000004b0 3a98
fill 1 0 ee ee
call.w SEQTEMPOCOPY 0001 0002 d:00000000 d:000000f0 d:00010001 @1
dump 1 0 2
call.w SEQGETTEMPOMAPLEN 0001
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0003 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0004 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0005 @0
dump 0 0 4
call.w SEQGETTEMPOMAPLEN 0002
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0003 @0
dump 0 0 4
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == tempo, 300 to 500, cut and close up: the entry in effect at 300 lies before it and stays
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2af8
call.w SEQINSTEMPO 0001 d:000001e0 2ee0
call.w SEQINSTEMPO 0001 d:000002d0 32c8
call.w SEQINSTEMPO 0001 d:000003c0 36b0
call.w SEQINSTEMPO 0001 d:000004b0 3a98
fill 1 0 ee ee
call.w SEQTEMPOCOPY 0001 0002 d:0000012c d:000001f4 d:00010001 @1
dump 1 0 2
call.w SEQGETTEMPOMAPLEN 0001
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0003 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0004 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0005 @0
dump 0 0 4
call.w SEQGETTEMPOMAPLEN 0002
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0003 @0
dump 0 0 4
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == tempo, 480 to 5000, cut: to the end
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2af8
call.w SEQINSTEMPO 0001 d:000001e0 2ee0
call.w SEQINSTEMPO 0001 d:000002d0 32c8
call.w SEQINSTEMPO 0001 d:000003c0 36b0
call.w SEQINSTEMPO 0001 d:000004b0 3a98
fill 1 0 ee ee
call.w SEQTEMPOCOPY 0001 0002 d:000001e0 d:00001388 d:00010001 @1
dump 1 0 2
call.w SEQGETTEMPOMAPLEN 0001
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0003 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0004 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0005 @0
dump 0 0 4
call.w SEQGETTEMPOMAPLEN 0002
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0003 @0
dump 0 0 4
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == tempo, 480 to 720, the words 0x8000 and 0x0100: any value but 0 counts
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2af8
call.w SEQINSTEMPO 0001 d:000001e0 2ee0
call.w SEQINSTEMPO 0001 d:000002d0 32c8
call.w SEQINSTEMPO 0001 d:000003c0 36b0
call.w SEQINSTEMPO 0001 d:000004b0 3a98
fill 1 0 ee ee
call.w SEQTEMPOCOPY 0001 0002 d:000001e0 d:000002d0 d:80000100 @1
dump 1 0 2
call.w SEQGETTEMPOMAPLEN 0001
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0003 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0004 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0005 @0
dump 0 0 4
call.w SEQGETTEMPOMAPLEN 0002
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0003 @0
dump 0 0 4
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == tempo, 0 to 5000, cut and close up: every entry is in the range
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2af8
call.w SEQINSTEMPO 0001 d:000001e0 2ee0
call.w SEQINSTEMPO 0001 d:000002d0 32c8
call.w SEQINSTEMPO 0001 d:000003c0 36b0
call.w SEQINSTEMPO 0001 d:000004b0 3a98
fill 1 0 ee ee
call.w SEQTEMPOCOPY 0001 0002 d:00000000 d:00001388 d:00010001 @1
dump 1 0 2
call.w SEQGETTEMPOMAPLEN 0001
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0003 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0004 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0005 @0
dump 0 0 4
call.w SEQGETTEMPOMAPLEN 0002
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0003 @0
dump 0 0 4
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == tempo, 0 to 5000, cut: every entry is in the range
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSTEMPO 0001 d:000000f0 2af8
call.w SEQINSTEMPO 0001 d:000001e0 2ee0
call.w SEQINSTEMPO 0001 d:000002d0 32c8
call.w SEQINSTEMPO 0001 d:000003c0 36b0
call.w SEQINSTEMPO 0001 d:000004b0 3a98
fill 1 0 ee ee
call.w SEQTEMPOCOPY 0001 0002 d:00000000 d:00001388 d:00010000 @1
dump 1 0 2
call.w SEQGETTEMPOMAPLEN 0001
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0003 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0004 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0001 0005 @0
dump 0 0 4
call.w SEQGETTEMPOMAPLEN 0002
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0000 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0001 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0002 @0
dump 0 0 4
fill 0 0 ee ee ee ee
call.w SEQGETTEMPOATIX 0002 0003 @0
dump 0 0 4
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == meter, measures 3 to 5, neither word
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSMETER 0001 0003 0000 0203
call.w SEQINSMETER 0001 0005 0000 0306
call.w SEQINSMETER 0001 0007 0000 0202
call.w SEQINSMETER 0001 0009 0000 0205
fill 1 0 ee ee
call.w SEQMETERCOPY 0001 0002 0003 0005 0000 0000 @1
dump 1 0 2
call.w SEQGETMETERMAPLEN 0001
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0002 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0003 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0004 @0
dump 0 0 2
call.w SEQGETMETERMAPLEN 0002
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0002 @0
dump 0 0 2
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == meter, measures 3 to 5, cut
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSMETER 0001 0003 0000 0203
call.w SEQINSMETER 0001 0005 0000 0306
call.w SEQINSMETER 0001 0007 0000 0202
call.w SEQINSMETER 0001 0009 0000 0205
fill 1 0 ee ee
call.w SEQMETERCOPY 0001 0002 0003 0005 0001 0000 @1
dump 1 0 2
call.w SEQGETMETERMAPLEN 0001
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0002 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0003 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0004 @0
dump 0 0 2
call.w SEQGETMETERMAPLEN 0002
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0002 @0
dump 0 0 2
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == meter, measures 3 to 5, cut and close up: the later entries move earlier by 2 measures (thru - from)
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSMETER 0001 0003 0000 0203
call.w SEQINSMETER 0001 0005 0000 0306
call.w SEQINSMETER 0001 0007 0000 0202
call.w SEQINSMETER 0001 0009 0000 0205
fill 1 0 ee ee
call.w SEQMETERCOPY 0001 0002 0003 0005 0001 0001 @1
dump 1 0 2
call.w SEQGETMETERMAPLEN 0001
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0002 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0003 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0004 @0
dump 0 0 2
call.w SEQGETMETERMAPLEN 0002
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0002 @0
dump 0 0 2
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == meter, measures 3 to 5, close up without cut
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSMETER 0001 0003 0000 0203
call.w SEQINSMETER 0001 0005 0000 0306
call.w SEQINSMETER 0001 0007 0000 0202
call.w SEQINSMETER 0001 0009 0000 0205
fill 1 0 ee ee
call.w SEQMETERCOPY 0001 0002 0003 0005 0000 0001 @1
dump 1 0 2
call.w SEQGETMETERMAPLEN 0001
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0002 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0003 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0004 @0
dump 0 0 2
call.w SEQGETMETERMAPLEN 0002
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0002 @0
dump 0 0 2
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == meter, measures 3 to 5, cut and close up with no clipboard
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSMETER 0001 0003 0000 0203
call.w SEQINSMETER 0001 0005 0000 0306
call.w SEQINSMETER 0001 0007 0000 0202
call.w SEQINSMETER 0001 0009 0000 0205
fill 1 0 ee ee
call.w SEQMETERCOPY 0001 0000 0003 0005 0001 0001 @1
dump 1 0 2
call.w SEQGETMETERMAPLEN 0001
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0002 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0003 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0004 @0
dump 0 0 2
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == meter, measures 3 to 5, no clipboard and no cut
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSMETER 0001 0003 0000 0203
call.w SEQINSMETER 0001 0005 0000 0306
call.w SEQINSMETER 0001 0007 0000 0202
call.w SEQINSMETER 0001 0009 0000 0205
fill 1 0 ee ee
call.w SEQMETERCOPY 0001 0000 0003 0005 0000 0000 @1
dump 1 0 2
call.w SEQGETMETERMAPLEN 0001
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0002 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0003 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0004 @0
dump 0 0 2
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == meter, measures 1 to 3, cut and close up: the first entry
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSMETER 0001 0003 0000 0203
call.w SEQINSMETER 0001 0005 0000 0306
call.w SEQINSMETER 0001 0007 0000 0202
call.w SEQINSMETER 0001 0009 0000 0205
fill 1 0 ee ee
call.w SEQMETERCOPY 0001 0002 0001 0003 0001 0001 @1
dump 1 0 2
call.w SEQGETMETERMAPLEN 0001
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0002 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0003 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0004 @0
dump 0 0 2
call.w SEQGETMETERMAPLEN 0002
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0002 @0
dump 0 0 2
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == meter, measures 4 to 6, cut and close up
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSMETER 0001 0003 0000 0203
call.w SEQINSMETER 0001 0005 0000 0306
call.w SEQINSMETER 0001 0007 0000 0202
call.w SEQINSMETER 0001 0009 0000 0205
fill 1 0 ee ee
call.w SEQMETERCOPY 0001 0002 0004 0006 0001 0001 @1
dump 1 0 2
call.w SEQGETMETERMAPLEN 0001
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0002 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0003 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0004 @0
dump 0 0 2
call.w SEQGETMETERMAPLEN 0002
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0002 @0
dump 0 0 2
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == meter, measures 1 to 20, cut and close up: every entry is in the range
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSMETER 0001 0003 0000 0203
call.w SEQINSMETER 0001 0005 0000 0306
call.w SEQINSMETER 0001 0007 0000 0202
call.w SEQINSMETER 0001 0009 0000 0205
fill 1 0 ee ee
call.w SEQMETERCOPY 0001 0002 0001 0014 0001 0001 @1
dump 1 0 2
call.w SEQGETMETERMAPLEN 0001
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0002 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0003 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0004 @0
dump 0 0 2
call.w SEQGETMETERMAPLEN 0002
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0002 @0
dump 0 0 2
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
echo == meter, measures 1 to 20, cut: every entry is in the range
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQINSMETER 0001 0003 0000 0203
call.w SEQINSMETER 0001 0005 0000 0306
call.w SEQINSMETER 0001 0007 0000 0202
call.w SEQINSMETER 0001 0009 0000 0205
fill 1 0 ee ee
call.w SEQMETERCOPY 0001 0002 0001 0014 0001 0000 @1
dump 1 0 2
call.w SEQGETMETERMAPLEN 0001
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0002 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0003 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0001 0004 @0
dump 0 0 2
call.w SEQGETMETERMAPLEN 0002
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0000 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0001 @0
dump 0 0 2
fill 0 0 ee ee
call.d SEQGETMETERATIX 0002 0002 @0
dump 0 0 2
call.w SEQDESTROYSEQ 0002
call.w SEQDESTROYSEQ 0001
@close

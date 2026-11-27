# What each function changes in the data segment: TTSSEQ 1.01

154 functions, 27486 calls, from the suites run under watch (`tools/ttsprobe/watch/survey.py`).
Offsets are hexadecimal; a span covers bytes at most 4 apart. "In a sequence" is relative to
the sequence's place in the table of sequences.

| Function | Calls | Calls without a change | Outside the sequences | In a sequence |
|---|---|---|---|---|
| `SEQADOPTSTREAM` | 1 | 0 | none | 0039-003e |
| `SEQCALLEVENTPROC` | 6 | 6 | none | none |
| `SEQCLEARMETERMAP` | 1 | 0 | 02bc | none |
| `SEQCLEARTEMPOMAP` | 1 | 0 | 02ae-02af 79cc-79ce | none |
| `SEQCLONESTREAM` | 16 | 0 | bea8-beb1 bef0-bef9 | 0032-0042 |
| `SEQCLOSE` | 85 | 0 | 02ae-02b0 02ba-02bc 0812-0814 7708 799c 79cc-79ce 79da-79df 79e5-79ea 7aa4-7aa6 7abb-7abe be3e-be3f | 0000-0001 002c-043e 0833 0839-083a |
| `SEQCREATESEQ` | 495 | 0 | 02bc 79cc-79ce | 0000-0003 000e-0013 001c-0031 |
| `SEQCREATESTREAM` | 87 | 0 | none | 0032-004e 0071-0072 |
| `SEQCREATESYSXBANK` | 8 | 0 | none | 0435-043e |
| `SEQDELETERANGE` | 26 | 26 | none | none |
| `SEQDELEVT` | 4 | 4 | none | none |
| `SEQDELMARKER` | 1 | 0 | none | 0833 |
| `SEQDELMETER` | 4 | 4 | none | none |
| `SEQDELTEMPO` | 2 | 2 | none | none |
| `SEQDESTROYSEQ` | 788 | 6 | none | 0000-0001 002c-0056 0435-043a 0833 0839-083a |
| `SEQDESTROYSTREAM` | 73 | 0 | 6568-656c 79bc-79c2 79d6 | 0032-003e |
| `SEQDESTROYSYSXBANK` | 1 | 0 | none | 043d-043e |
| `SEQDISPLACEEARLIER` | 9 | 9 | none | none |
| `SEQDISPLACELATER` | 5 | 5 | none | none |
| `SEQEMPTYSYSXBANK` | 1 | 1 | none | none |
| `SEQENUMMETERS` | 168 | 168 | none | none |
| `SEQENUMSTREAMS` | 88 | 88 | none | none |
| `SEQENUMSYSXBANKS` | 9 | 9 | none | none |
| `SEQENUMTEMPOS` | 113 | 113 | none | none |
| `SEQEOS` | 2228 | 2161 | 0294 6568-656c 79bc-79c3 79d6-79d7 | none |
| `SEQEVTATTIMEGE` | 225 | 225 | none | none |
| `SEQEVTATTIMEGT` | 225 | 225 | none | none |
| `SEQEXPIRED` | 27 | 27 | none | none |
| `SEQFRAME2HMSF` | 150 | 150 | none | none |
| `SEQFRAME2TICKRNDOPT` | 302 | 302 | none | none |
| `SEQGETDUR` | 2 | 2 | none | none |
| `SEQGETEND` | 1 | 0 | none | 0006-0007 |
| `SEQGETEVT` | 2253 | 2192 | 6568-656c 799e 79bc-79c3 79d6 | none |
| `SEQGETEVTCOPY` | 1 | 1 | none | none |
| `SEQGETFILEERROR` | 184 | 184 | none | none |
| `SEQGETFPS` | 27 | 27 | none | none |
| `SEQGETFRAMEOFS` | 26 | 26 | none | none |
| `SEQGETMARKERNAME` | 72 | 72 | none | none |
| `SEQGETMARKERTIME` | 165 | 165 | none | none |
| `SEQGETMAXPPQ` | 1 | 1 | none | none |
| `SEQGETMAXTEMPO` | 1 | 1 | none | none |
| `SEQGETMETER` | 180 | 180 | none | none |
| `SEQGETMETERATIX` | 1994 | 1994 | none | none |
| `SEQGETMETERMAPLEN` | 157 | 157 | none | none |
| `SEQGETMINTEMPO` | 1 | 1 | none | none |
| `SEQGETNOW` | 136 | 129 | 6558-655b 6572 76d0-76dc 7702 79aa-79ac 79bc-79bf 79d6 79ec-79f2 | none |
| `SEQGETPORTNAME` | 8 | 8 | none | none |
| `SEQGETPPQ` | 8 | 8 | none | none |
| `SEQGETSEQPARAM` | 870 | 870 | none | none |
| `SEQGETSRCCLOCK` | 11 | 11 | none | none |
| `SEQGETSTREAMALLPARAMS` | 25 | 25 | none | none |
| `SEQGETSTREAMNAME` | 27 | 27 | none | none |
| `SEQGETSTREAMPARAM` | 625 | 625 | none | none |
| `SEQGETSYSXASCLEN` | 28 | 28 | none | none |
| `SEQGETSYSXBANKLEN` | 33 | 33 | none | none |
| `SEQGETSYSXBANKNAME` | 12 | 12 | none | none |
| `SEQGETSYSXBANKPARAM` | 62 | 62 | none | none |
| `SEQGETTEMPO` | 75 | 75 | none | none |
| `SEQGETTEMPOATIX` | 1598 | 1598 | none | none |
| `SEQGETTEMPOMAPLEN` | 121 | 121 | none | none |
| `SEQGETTEMPORATIO` | 4 | 4 | none | none |
| `SEQGETVERSION` | 2 | 2 | none | none |
| `SEQHMSF2FRAME` | 92 | 92 | none | none |
| `SEQHMSFSTR2HMSF` | 105 | 0 | 0822-0825 0d90-0d91 | none |
| `SEQHMSFSTR2MBT` | 105 | 0 | 0824-0825 | none |
| `SEQHUGEMEMCPY` | 1 | 1 | none | none |
| `SEQIDLE` | 63 | 49 | 0298 26b6 2cc2 3ee0 3f28 79b0-79b3 79bc-79c3 | none |
| `SEQINSERTRANGE` | 5 | 5 | none | none |
| `SEQINSEVT` | 866 | 866 | none | none |
| `SEQINSMARKER` | 3 | 0 | none | 0833 |
| `SEQINSMETER` | 415 | 415 | none | none |
| `SEQINSTEMPO` | 303 | 303 | none | none |
| `SEQLOADCAKEWALKFILE` | 336 | 0 | 01da 01f6-01f7 029c-029e 02ae-02af 02c2-02cf 02da-02e6 0814 4358-435c 4366-4375 437a-4381 4386-438f 4396-4397 43a4-43a7 43ac-43b0 655c-6567 79ae-79af 79bc-79c4 79cc-79ce 79d4-79ea 7abf 7adb 7af7 be68-be69 be74 be7a-be7b be96-be97 be9c-becd beda-bedd bee9-beea bef0-bf05 bf20-bf51 bf5e-bf61 bf80-bf89 bfa4-bfd5 c028-c059 c0ac-c0dd c130-c161 c1b4-c1e5 c238-c269 c2bc-c2ed c340-c371 c3c4-c3f5 c448-c479 c4cc-c4fd c550-c581 c5d4-c5e9 c654-c65f | 0000-0008 000e-0056 0435-043a 0833 0839-083a |
| `SEQLOADMIDIFILE` | 49 | 1 | 4358-435c 4366-436c 4386-438d 4535-453c be40-be45 bea8-bebd bf2c-bf3d bfb0-bfb9 c032-c04d c0b8-c0e9 | 0000-0008 0014-0056 0833 0839-083a |
| `SEQLOADSYSXBANK` | 1 | 0 | 435c 4366-4369 | none |
| `SEQMARKERFORTIME` | 156 | 156 | none | none |
| `SEQMBT2TICK` | 114 | 114 | none | none |
| `SEQMBTSTR2MBT` | 132 | 0 | 0822-0825 0d96-0d98 | none |
| `SEQMEASHASEVTS` | 275 | 275 | none | none |
| `SEQMERGESTREAMS` | 12 | 0 | bea6-beb1 bef0-bef9 | 0032-003a |
| `SEQMETERCOPY` | 13 | 13 | none | none |
| `SEQMETERIXBYTICK` | 15 | 15 | none | none |
| `SEQMETERPASTE` | 109 | 109 | none | none |
| `SEQMOVEEVT` | 3 | 3 | none | none |
| `SEQNUMMARKERS` | 54 | 54 | none | none |
| `SEQNXTEVT` | 2238 | 2193 | 6568-656c 79bc-79c3 79d6 | none |
| `SEQOPEN` | 85 | 0 | 0056 01d4-01d7 01e4-01e6 02aa-02af 02d0-02d2 02e4-02e6 0362-0366 0814 14a0-14a1 655e-6567 757a 76df-76e3 7702-7708 777d-777f 779c-77ac 77bc-77ca 799c-799f 79ae-79da 79e0-79e3 79e8-79ea 7a22-7a3b be3c-be3f be48-be49 | 0000-0001 002c-0031 |
| `SEQPLAYSTART` | 102 | 0 | 01d8 01e0 0294-0298 02a2 02ae-02bc 02e8-02eb 14a6-14b0 14b5-14bc 14c7-14ce 14d9-14e0 14eb-14f2 26b6 26bc-26d9 2ac2-2acd 2cc2-2cd2 2cd7-2cde 2ce9-2cf0 2cfb-2d02 2d0d-2d14 2d23-2d26 2d2b-2d2c 2d35-2d38 3ed8-3ede 413c-4141 419c-41a1 41fc-4201 425c-4261 42bc-42c2 453e-655b 6566-6574 7680 76d0-76dc 7702-7703 799e-799f 79aa-79b3 79bc-79c3 79cc-79ce 79d6-79de 79e4-79f3 | 0002-0004 001c |
| `SEQPLAYSTOP` | 62 | 10 | 0296-0298 02a2 26b6 2cc2 4542 4554 6556 6566-6567 657d-657e 6585 658e 666d 667d 79aa-79b3 79bc-79c3 | none |
| `SEQPUTEVT` | 5 | 5 | none | none |
| `SEQRECALCMETERMAP` | 229 | 229 | none | none |
| `SEQRECALCTEMPOMAP` | 181 | 181 | none | none |
| `SEQRECCOUNT` | 28 | 28 | none | none |
| `SEQRECEIVESYSXBANK` | 6 | 0 | 0294 4556-4594 6568-656c 657d 7680 76a0 76b0 7702 799e-79a9 79bd-79c3 79d6-79d7 | none |
| `SEQRECORDCLEANUP` | 16 | 8 | 4352-4353 | 0032-003e |
| `SEQRECORDEVENT` | 2 | 2 | none | none |
| `SEQRECORDSTART` | 306 | 2 | 01d8 01e0 01ea-01ec 0294-029a 02b6 02be 02e8-02eb 035c 0d9e 26b6 26bc-26c5 2ac3 2cc2-2cd2 2cd7-2cde 3eda-3edb 432c-433e 4346-4357 4556-4578 45a6-45cc 6566-656c 660b 7680 76a0 76b0 7702 799e 79b0-79b3 79bc-79c3 79d6-79d8 | 0002 001c 0032-0432 |
| `SEQRECORDSTOP` | 306 | 3 | 01ea-01ec 0298-029a 02b6 02be 0d9e 26b6 2cc2 432e 6566-6567 658e 660b 79b0-79b3 79bc-79c3 | none |
| `SEQREGISTEREVENTKIND` | 47 | 0 | 7aa4-7aab 7ab7-7ac7 7ad3-7ae1 7aef-7afd 7b0b-7b17 7b27-7b2e | none |
| `SEQRESCALETIME` | 5 | 5 | none | none |
| `SEQREWIND` | 2 | 0 | none | 0002-0003 001c |
| `SEQSAVECAKEWALKFILE` | 106 | 0 | 01f6-01f7 4358-435c 4366-4371 4376-4379 438e-438f 4396-4397 43a4-43a7 43ac-43b0 bea6-bec6 beda-bedd bee9-beea bef0-bf05 bf2c-bf3d bf44-bf4a bf5e-bf61 bf80-bf89 bfb0-bfb9 c034-c04d c07c-c085 c0b6-c0ed c10c-c115 | 0006-0008 |
| `SEQSAVEMIDIFILE` | 51 | 0 | 4358-435c 4366-4371 4376-4379 43b8-43c9 bea6-beb1 bef0-bef9 c032-c049 c07c-c085 | none |
| `SEQSAVESYSXBANK` | 1 | 0 | 4358-435c 4366-4369 | none |
| `SEQSEEK` | 1050 | 1045 | 6568-656c 79bc-79c2 79d6 | none |
| `SEQSELECTTEMPORATIO` | 1 | 0 | 02b0 0812 79dd-79df 79e5-79ea | 0010 |
| `SEQSENDSYSXBANK` | 7 | 5 | 0294 6568-656c 79bd-79c3 79d6-79d7 | none |
| `SEQSETDUR` | 2 | 0 | none | 000b |
| `SEQSETFPS` | 41 | 25 | 02de-02e6 | none |
| `SEQSETFRAMEOFS` | 11 | 2 | 02da-02dc | none |
| `SEQSETMARKERNAME` | 1 | 1 | none | none |
| `SEQSETMARKERTIME` | 4 | 4 | none | none |
| `SEQSETMETER` | 7 | 0 | 02ba-02bc | none |
| `SEQSETNOW` | 55 | 16 | 6568-656c 79bc-79c2 79d6 | 0002-0003 001c |
| `SEQSETPLAYINGSEQ` | 90 | 0 | 01dc 02aa-02ac 02c2-02c6 02cc-02ce 655e-6567 79b4-79c6 79dd-79de 79e5-79ea | none |
| `SEQSETPPQ` | 2 | 0 | none | 000e |
| `SEQSETRECCOUNT` | 2 | 1 | 433e | none |
| `SEQSETSEQPARAM` | 322 | 196 | 02b8 02c0-02cf 655c-6567 | 0014-0029 |
| `SEQSETSRCCLOCK` | 35 | 4 | 01da 029c-029e 79ae-79af 79bd-79c4 79d4 79da-79e7 | none |
| `SEQSETSTANDBYSEQ` | 60 | 59 | 01de | none |
| `SEQSETSTREAMNAME` | 3 | 3 | none | none |
| `SEQSETSTREAMPARAM` | 128 | 128 | none | none |
| `SEQSETSYSXBANKNAME` | 1 | 1 | none | none |
| `SEQSETSYSXBANKPARAM` | 24 | 24 | none | none |
| `SEQSETTEMPO` | 8 | 1 | 02ae-02af 79cc-79ce | none |
| `SEQSETTEMPORATIO` | 1 | 0 | none | 0012 |
| `SEQSORTMARKERS` | 1 | 1 | none | none |
| `SEQSTEPRECPARAMS` | 4 | 1 | 4332-4334 4342-4344 | none |
| `SEQSTEPRECSETUP` | 2 | 0 | 01ec-01ee 02a0 432c-4331 4337-433d | 0032-003a |
| `SEQSTEPRECTERM` | 2 | 0 | 01ec-01ee 02a0 4330-4331 | none |
| `SEQSTREAMDUR` | 50 | 50 | none | none |
| `SEQSTREAMLEN` | 134 | 129 | 6568-656c 79bc-79c2 79d6 | none |
| `SEQSWAPMETERMAPS` | 1 | 0 | none | 002c-002d |
| `SEQSWAPTEMPOMAPS` | 1 | 0 | none | 0030 |
| `SEQSYSXASC2BIN` | 21 | 7 | none | 0435 043d |
| `SEQSYSXBIN2ASC` | 53 | 53 | none | none |
| `SEQTELL` | 2253 | 2190 | 6568-656c 7680 76a0 7702 79bc-79c3 79d6-79d7 | none |
| `SEQTEMPOCOPY` | 8 | 8 | none | none |
| `SEQTEMPOIXBYTICK` | 75 | 75 | none | none |
| `SEQTEMPOPASTE` | 91 | 91 | none | none |
| `SEQTEMPORALSORT` | 38 | 38 | none | none |
| `SEQTEMPORATIO2STR` | 11 | 11 | none | none |
| `SEQTICK2FRAME` | 234 | 234 | none | none |
| `SEQTICK2HMSFSTR` | 234 | 234 | none | none |
| `SEQTICK2MBT` | 180 | 180 | none | none |
| `SEQTICK2MBTSTR` | 360 | 360 | none | none |
| `SEQTICK2MEAS` | 180 | 180 | none | none |
| `SEQTICKNEXTBEAT` | 180 | 180 | none | none |
| `SEQTICKNEXTMEAS` | 180 | 180 | none | none |
| `SEQTICKPREVBEAT` | 180 | 180 | none | none |
| `SEQTICKPREVMEAS` | 180 | 180 | none | none |
| `SEQTXMIDIMSG` | 66 | 38 | 657c-657e 6585 658c 659c 65ac 65bc 65cc-65ce 65dc 65ec 65fc 660c 661c 662c 663c 664c 665c 666c-666d 667d | none |
| `SEQUNREGISTEREVENTKIND` | 46 | 2 | 7aa4-7aa6 7abb-7ac2 7ad7-7ade 7af3-7afa 7b0f-7b16 7b2b-7b2e | none |
| `SEQWHICHTEMPORATIO` | 2 | 2 | none | none |

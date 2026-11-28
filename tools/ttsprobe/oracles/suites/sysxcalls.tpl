#! outputs 2
#! ini SYSXCB.INI
#! secs 40
# SeqSendSysxBank's two words are a far pointer to a callback; SeqReceiveSysxBank's three are a far pointer to bytes it sends first, and their number.
@open
buf 0 16
buf 1 256
buf 2 16
cbmask c
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESYSXBANK 0001
let 1
fill 1 0 46 30 20 37 44 20 30 31 20 30 32 20 30 33 20 30 34 20 30 35 20 30 36 20 30 37 20 30 38 20 30 39 20 30 41 20 30 42 20 30
fill 1 40 43 20 30 44 20 30 45 20 30 46 20 31 30 20 31 31 20 31 32 20 31 33 20 31 34 20 31 35 20 31 36 20 31 37 20 31 38 20 31 39
fill 1 80 20 31 41 20 31 42 20 31 43 20 31 44 20 31 45 20 31 46 20 32 30 20 32 31 20 32 32 20 32 33 20 32 34 20 32 35 20 32 36 20
fill 1 120 32 37 20 32 38 20 32 39 20 32 41 20 32 42 20 32 43 20 32 44 20 46 37 00
call.w SEQSYSXASC2BIN %1 @1 @0
call.d SEQGETSYSXBANKLEN %1
echo == send with no callback: three packets of 16 bytes, 60 ms apart (SysxSendPacketSize=16)
call.w SEQSENDSYSXBANK %1 0000 0000
sleep 200
echo == send with a callback that answers 0: it is called before each packet with the bytes sent so far, and once more at the end with all of them
cbret 0
call.w SEQSENDSYSXBANK %1 cb2
sleep 200
echo == the callback answers 1 from its second call on: the send stops after the first packet and answers 0
cbret 0
cbretafter 30 1
call.w SEQSENDSYSXBANK %1 cb2
sleep 200
echo == the callback answers 1 at once: nothing is sent
cbret 1
call.w SEQSENDSYSXBANK %1 cb2
sleep 200
echo == the bank on the second port (bank parameter 3 = 1)
call.w SEQSETSYSXBANKPARAM %1 0003 d:00000001
cbret 0
call.w SEQSENDSYSXBANK %1 cb2
sleep 200
echo == receive, with six bytes to send first (a dump request); the callback stops the receive at once
call.w SEQCREATESYSXBANK 0001
let 2
fill 2 0 f0 7e 00 06 01 f7
cbret 1
call.w SEQRECEIVESYSXBANK %2 cb4 @2 0006
sleep 200
echo == the same into a bank on the second port
call.w SEQSETSYSXBANKPARAM %2 0003 d:00000001
call.w SEQRECEIVESYSXBANK %2 cb4 @2 0006
sleep 200
echo == twenty bytes to send first, more than a packet
fill 0 0 f0 7d 01 02 03 04 05 06 07 08 09 0a 0b 0c 0d 0e
buf 3 32
fill 3 0 f0 7d 01 02 03 04 05 06 07 08 09 0a 0b 0c 0d 0e 0f 10 11 f7
call.w SEQRECEIVESYSXBANK %2 cb4 @3 0014
sleep 300
echo == a pointer and length 0: nothing is sent
call.w SEQRECEIVESYSXBANK %2 cb4 @2 0000
sleep 100
echo == no pointer and a length: nothing is sent
call.w SEQRECEIVESYSXBANK %2 cb4 0000 0000 0006
sleep 100
@close

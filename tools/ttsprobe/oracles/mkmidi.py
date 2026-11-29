#!/usr/bin/env python3
"""Hand-made MIDI files for the reader, and the suites that load them.

The engine's own MIDI files never have what these have: text in the first track, channel
messages there, format 0, other divisions, meta events of other sizes. Writes the files to
tests/data/songs/midi and the suites midiother, midisizes and midikinds to suites/.

    python3 tools/ttsprobe/oracles/mkmidi.py
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
SONGS = os.path.join(HERE, '..', '..', '..', 'tests', 'data', 'songs', 'midi')
SUITES = os.path.join(HERE, 'suites')


def vlq(n):
    b = [n & 127]
    n >>= 7
    while n:
        b.append((n & 127) | 128)
        n >>= 7
    return bytes(reversed(b))


def trk(items, end=True):
    d = b''.join(vlq(dt) + bytes.fromhex(h) for dt, h in items + (END if end else []))
    return b'MTrk' + len(d).to_bytes(4, 'big') + d


def smf(tracks, fmt=1, div=120, count=None):
    n = len(tracks) if count is None else count
    return b'MThd' + (6).to_bytes(4, 'big') + fmt.to_bytes(2, 'big') + n.to_bytes(2, 'big') + div.to_bytes(2, 'big') + b''.join(tracks)


END = [(0, 'ff 2f 00')]
C = [(0, 'ff 58 04 04 02 18 08'), (0, 'ff 59 02 00 00'), (0, 'ff 51 03 07 a1 20')]            # the first track: meter, key, tempo
T = [(0, 'ff 21 01 00'), (0, 'ff 03 02 54 31'), (0, 'c0 05'), (0, '90 3c 64'), (60, '80 3c 40'), (60, '90 3e 64'),
     (60, '80 3e 40'), (0, 'b0 40 7f'), (120, 'e0 00 50')]                                    # a track "T1"
T2 = [(0, 'ff 03 02 54 32'), (0, '91 40 64'), (120, '81 40 40')]                              # a track "T2"
TP = [(0, 'ff 03 02 54 31'), (0, '90 3c 64'), (60, '80 3c 40'), (60, 'b0 40 7f')]            # a track without port, patch, volume
N1 = [(0, 'ff 03 02 54 31')]
LETTERS = ' '.join('%02x' % (0x41 + k % 26) for k in range(132))


def cins(h, at=2):
    return C[:at] + [(0, h)] + C[at:]


def tins(h, at=4, dt=0):
    return T[:at] + [(dt, h)] + T[at:]


def two(c=None, t=None, **kw):
    return smf([trk(C if c is None else c), trk(T if t is None else t)], **kw)


def three(c, t, u, **kw):
    return smf([trk(c), trk(t), trk(u)], **kw)


BASE = two()
K = BASE.index(b'MTrk', 20)

# name, what it is, the file, whether the load fails
OTHER = [
    ('BASE', 'a file as the engine writes them: a first track with meter, key and tempo, and a track T1', BASE),
    ('CTEXT', 'texts in the first track: 01 at tick 100, 05 at 200, 06 at 240: three markers', two(C + [(100, 'ff 01 03 61 62 63'), (100, 'ff 05 02 78 79'), (40, 'ff 06 01 4d')])),
    ('C02', 'a copyright notice (02) in the first track: a marker', two(cins('ff 02 02 41 42'))),
    ('C03', 'a track name (03) in the first track: a marker', two(cins('ff 03 02 43 43'))),
    ('C04', 'an instrument name (04) in the first track: a marker', two(cins('ff 04 02 41 42'))),
    ('C07', 'a cue point (07): a locked marker', two(C + [(240, 'ff 07 02 43 55'), (240, 'ff 06 02 4d 4b')])),
    ('C08', 'meta events 08, 09, 20, 54, 60 and 7F in the first track: passed over', two(cins('ff 08 02 41 42') + [(0, 'ff 09 02 41 42'), (0, 'ff 20 01 03'), (0, 'ff 54 05 20 00 02 00 00'), (0, 'ff 60 02 41 42'), (0, 'ff 7f 03 00 00 41')])),
    ('CLONG', 'a text of 40 bytes in the first track', two(cins('ff 01 28 ' + LETTERS[:119]))),
    ('CLEN0', 'a text of no bytes: a marker without a name', two(cins('ff 01 00'))),
    ('MKZ', 'a text with a zero byte: the marker\'s name ends there', two(cins('ff 06 05 41 42 00 43 44'))),
    ('T01', 'texts 01, 02, 04, 05, 06, 07 after tick 0 in a later track: passed over', two(t=T + [(10, 'ff 01 02 41 42'), (0, 'ff 02 02 41 42'), (0, 'ff 04 02 41 42'), (0, 'ff 05 02 41 42'), (0, 'ff 06 02 4d 4b'), (0, 'ff 07 02 43 55')])),
    ('T51', 'tempo, meter and key in a later track: passed over', two(t=T + [(30, 'ff 51 03 09 27 c0'), (0, 'ff 58 04 03 02 18 08'), (0, 'ff 59 02 02 00')])),
    ('T03B', 'a second name in a track replaces the first', two(t=tins('ff 03 02 5a 5a'))),
    ('NAME0', 'an empty name after a name takes the name away', two(t=[(0, 'ff 03 02 54 31'), (0, 'ff 03 00'), (0, '90 3c 64'), (60, '80 3c 40')])),
    ('NAMEZ', 'a zero byte in a name', two(t=[(0, 'ff 03 05 41 42 00 43 44'), (0, '90 3c 64'), (60, '80 3c 40')])),
    ('T01NAME', 'a text (01) at tick 0 in a track without a name: the name', two(t=[(0, 'ff 01 02 4e 31'), (0, '90 3c 64'), (60, '80 3c 40')])),
    ('T01LATE', 'the text after tick 0: not the name', two(t=[(0, '90 3c 64'), (60, 'ff 01 02 4e 31'), (0, '80 3c 40')])),
    ('T01TWO', 'two texts, a name and a text, all at tick 0: the first text names, the name replaces it', two(t=[(0, 'ff 01 02 4e 31'), (0, 'ff 01 02 4e 32'), (0, 'ff 03 02 4e 33'), (0, 'ff 01 02 4e 34'), (0, '90 3c 64'), (60, '80 3c 40')])),
    ('PORTS', 'two port events at tick 0: the second counts', two(t=[(0, 'ff 21 01 03'), (0, 'ff 21 01 04'), (0, 'ff 03 02 54 31'), (0, '90 3c 64'), (60, '80 3c 40')])),
    ('T21LATE', 'a port event after tick 0: does not count', two(t=TP + [(10, 'ff 21 01 06')])),
    ('C21P', 'a port event in the first track: the first stream\'s port', two(cins('ff 21 01 03'), TP)),
    ('CPAN', 'a pan controller in the first track: the first stream\'s pan', two(cins('b0 0a 22'), TP)),
    ('CVV', 'a volume in the first track and one in the second: the first is the stream\'s, the second stays an event', two(cins('b0 07 50'), TP[:1] + [(0, 'b0 07 30')] + TP[1:])),
    ('CCH', 'the first track\'s volume on another channel: the stream\'s all the same', two(cins('b3 07 50'), TP)),
    ('CCHAN', 'the first track has a controller on channel 4, the second no message: the stream\'s channel is 4', two(cins('b3 01 40'), N1)),
    ('CCHAN2', 'the same with the second track on channel 6: the event of the first stays, the channel is the second track\'s', two(cins('b3 01 40'), N1 + [(0, '95 3c 64'), (60, '85 3c 40')])),
    ('CNOTE', 'a note in the first track of two: it is a stream of its own, and the second track is not read', two(cins('90 30 64') + [(60, '80 30 40')])),
    ('CN3', 'the same with three tracks: the second track is stream 1, the third is not read', three(cins('90 30 64') + [(60, '80 30 40')], T, T2)),
    ('CP3', 'a program change in the first track of three: the first stream\'s patch; its own program change stays an event', three(cins('c0 09'), T, T2)),
    ('CNAMNOTE', 'a name and a note in the first track: a marker, and a stream without a name', two([(0, 'ff 03 02 43 4e'), (0, '90 30 64'), (60, '80 30 40')] + C)),
    ('FMT0', 'format 0: one stream without a name, the track\'s name a marker', smf([trk(C + T)], fmt=0)),
    ('F0PORT', 'format 0 with a port event', smf([trk(C + [(0, 'ff 21 01 01'), (0, 'ff 03 02 54 31'), (0, '90 3c 64'), (60, '80 3c 40')])], fmt=0)),
    ('F0MIX', 'format 0 with two channels: no channel for the stream', smf([trk(C + [(0, '90 3c 64'), (0, '91 40 64'), (60, '80 3c 40'), (0, '81 40 40')])], fmt=0)),
    ('F0TWO', 'format 0 with two tracks: the second is not read', smf([trk(C + T), trk(T2)], fmt=0)),
    ('ONE', 'format 1 with one track that has everything', smf([trk(C + T)])),
    ('CONLY', 'one track with nothing but the maps: an empty stream', smf([trk(C)])),
    ('CONLY2', 'a second track with only a name', smf([trk(C), trk(N1)])),
    ('THREE', 'three tracks', three(C, T, T2)),
    ('EMPTY2', 'a track with a name and no events between two others', three(C, [(0, 'ff 03 02 45 4d')], T2)),
    ('FEWER', 'three tracks, and the header says two: the third is not read', smf([trk(C), trk(T), trk(T2)], count=2)),
    ('NTRK0', 'the header says no tracks: an empty sequence', smf([trk(C), trk(T)], count=0)),
    ('ALIEN', 'a chunk that is no track between the tracks: passed over', BASE[:K] + b'XFIH' + (4).to_bytes(4, 'big') + b'abcd' + BASE[K:]),
    ('TRAIL', 'bytes after the last track', BASE + b'garbage'),
    ('AFTEREND', 'events after the End of Track of the last track', smf([trk(C), trk(T + END + [(0, '90 30 64')], end=False)])),
    ('ENDLATE', 'End of Track events at later ticks', smf([trk(C + [(960, 'ff 2f 00')], end=False), trk(T + [(480, 'ff 2f 00')], end=False)])),
    ('NOOFF', 'a note that never ends: duration 65535', two(t=N1 + [(0, '90 3c 64'), (60, '90 3e 64'), (60, '80 3e 40')])),
    ('OFFONLY', 'a note off without a note', two(t=N1 + [(0, '80 3c 40'), (60, '90 3e 64'), (60, '80 3e 40')])),
    ('TOVER', 'the same key twice, then three note offs', two(t=N1 + [(0, '90 3c 64'), (30, '90 3c 50'), (30, '80 3c 40'), (30, '80 3c 40'), (30, '80 3c 40')])),
    ('TWOON', 'the same key on two channels', two(t=N1 + [(0, '90 3c 64'), (30, '90 3c 50'), (30, '91 3c 50'), (30, '80 3c 40'), (30, '81 3c 40'), (30, '80 3c 40')])),
    ('SAMETICK', 'a note off at the tick of a second note on: the earlier note ends; a note on and off at one tick: duration 0', two(t=N1 + [(0, '90 3c 64'), (60, '90 3c 50'), (0, '80 3c 40'), (60, '80 3c 40'), (10, '90 3e 64'), (0, '80 3e 40')])),
    ('TVEL0', 'a note on with velocity 0 ends a note', two(t=N1 + [(0, '90 3c 64'), (60, '90 3c 00'), (60, '90 3e 64'), (60, '80 3e 40')])),
    ('TPRESS', 'key pressure, channel pressure, pitch wheel, two program changes', two(t=N1 + [(0, 'a0 3c 64'), (60, 'd0 22'), (60, 'e0 00 40'), (0, 'c0 07'), (0, 'c0 08')])),
    ('TMIX', 'a second channel only in a program change: no channel for the stream', two(t=N1 + [(0, '90 3c 64'), (60, '80 3c 40'), (0, 'c1 05')])),
    ('TRUN', 'running status', two(t=N1 + [(0, '90 3c 64'), (60, '3c 00'), (60, '3e 64'), (60, '3e 00')])),
    ('RUNMETA', 'running status goes on after a meta event and a sysex message', two(t=N1 + [(0, '90 3c 64'), (0, 'ff 01 01 41'), (60, '3c 00'), (60, '3e 64'), (0, 'f0 01 f7'), (60, '3e 00')])),
    ('NOSTAT', 'data bytes before any status: an event with status 0', two(t=N1 + [(0, '3c 64'), (60, '90 3e 64'), (60, '80 3e 40')])),
    ('TSX', 'sysex messages (F0 and F7) in a track: passed over', two(t=tins('f0 03 43 12 f7') + [(0, 'f7 02 43 12')])),
    ('SXBIG', 'a sysex message of 128 bytes (a length of two bytes)', two(t=tins('f0 81 00 ' + ' '.join(['41'] * 127) + ' f7'))),
    ('TEMPOS', 'tempos: 500968, 603031, 915, 333333 and 1000000 microseconds a quarter note', two(C + [(120, 'ff 51 03 07 a4 e8'), (120, 'ff 51 03 09 33 97'), (120, 'ff 51 03 00 03 93'), (120, 'ff 51 03 05 16 15'), (120, 'ff 51 03 0f 42 40')])),
    ('LONGT', 'a note of 196608 ticks, and a time past 24 bits', two(t=N1 + [(0, '90 3c 64'), (0x30000, '80 3c 40'), (0x1000000, '90 3e 64'), (10, '80 3e 40')])),
] + [('D%X' % d, 'a division of %d' % d, two(div=d)) for d in (24, 48, 72, 96, 100, 192, 480, 960, 1000, 0x7ff8)] + [
    ('D1', 'a division of 1', two(div=1)),
    ('D7FFF', 'a division of 32767', two(div=0x7fff)),
    ('DE728', 'a division of E728 (25 frames, 40 ticks): a multiple of 24 as a signed number, so it is the ppq', two(div=0xE728)),
    ('DE250', 'a division of E250 (30 frames, 80 ticks): not a multiple of 24', two(div=0xE250)),
    ('MKDIV', 'a division of 100 with markers, a tempo and a meter in the first track: the markers\' times are not rescaled', smf([trk(C + [(100, 'ff 06 02 4d 31'), (100, 'ff 07 02 43 31'), (0, 'ff 51 03 09 27 c0'), (40, 'ff 58 04 03 02 18 08')]), trk(T)], div=100)),
]

SIZES = [
    ('SN2', 'a sequence number as the standard has it, FF 00 02 and two bytes: the reader takes two bytes after the 00, and is out of step from there', two(cins('ff 00 02 00 01'))),
    ('SNRAW', 'FF 00 and two bytes with no length byte: read in step', two(cins('ff 00 00 01'))),
    ('SN0', 'FF 00 00, the other form of the standard: out of step', two(cins('ff 00 00'))),
    ('SNFIRST', 'a sequence number as the first event', two([(0, 'ff 00 02 00 00')] + C)),
    ('TSN2', 'a sequence number in a later track', two(t=tins('ff 00 02 00 00', at=0))),
    ('T21R', 'a port event with length 0 and one byte: the byte is the port', two(t=[(0, 'ff 21 00 05')] + TP)),
    ('T21Z', 'a port event with length 0 and no byte: out of step', two(t=tins('ff 21 00', at=0))),
    ('T21L2', 'a port event with two bytes: out of step', two(t=[(0, 'ff 21 02 01 07')] + TP)),
    ('E51L4', 'a tempo with four bytes: three are taken', two(C[:2] + [(0, 'ff 51 04 07 a1 20 00')])),
    ('E51L2', 'a tempo with two bytes', two(C[:2] + [(0, 'ff 51 02 07 a1')])),
    ('E58L2', 'a meter with two bytes: four are taken', two([(0, 'ff 58 02 03 02')] + C[1:])),
    ('E58L5', 'a meter with five bytes', two([(0, 'ff 58 05 03 02 18 08 00')] + C[1:])),
    ('E59L1', 'a key with one byte: two are taken', two([C[0], (0, 'ff 59 01 02'), C[2]])),
    ('E59L3', 'a key with three bytes', two([C[0], (0, 'ff 59 03 02 00 00'), C[2]])),
    ('E54L3', 'an SMPTE offset with three bytes, and a channel prefix with none: passed over by their lengths', two(cins('ff 54 03 20 00 02') + [(0, 'ff 20 00')])),
    ('E7FBIG', 'a meta event 7F of 128 bytes: the length is one byte, 129, and that happens to fit', two(cins('ff 7f 81 00 ' + ' '.join(['41'] * 128)))),
    ('TXTBIG', 'a text of 132 bytes: the length is taken as 129; a marker name of more than 127 characters is empty', two(cins('ff 01 81 04 ' + LETTERS))),
    ('TSYS', 'a real-time byte (F8) in a track: taken for a data byte; the file gives out', two(t=N1 + [(0, '90 3c 64'), (60, 'f8'), (0, '80 3c 40')]), 2),
    ('E2F1', 'an End of Track with a data byte: the byte is taken for the next chunk', smf([trk(C + [(0, 'ff 2f 01 00')], end=False), trk(T)]), 2),
    ('C2F', 'an End of Track before the end of the first track\'s chunk: a chunk is expected there', smf([trk(C[:2] + END + C[2:])]) + trk(T), 2),
    ('TNOEND', 'a last track without End of Track', smf([trk(C), trk(T, end=False)]), 2),
    ('MORE', 'the header says three tracks, and there are two', smf([trk(C), trk(T)], count=3), 2),
    ('ALIEN3', 'three tracks by the header, of which one is no track chunk', BASE[:10] + (3).to_bytes(2, 'big') + BASE[12:K] + b'XFIH' + (4).to_bytes(4, 'big') + b'abcd' + BASE[K:], 2),
    ('SHORT', 'a file that ends in the first track', BASE[:30], 2),
    ('HDR8', 'a header chunk of 8 bytes', BASE[:4] + (8).to_bytes(4, 'big') + BASE[8:14] + b'\0\0' + BASE[14:], 5),
    ('NOTMIDI', 'a file that does not begin with MThd', b'RIFF' + BASE[4:], 5),
    ('FMT2', 'format 2', two(fmt=2), 6),
    ('FMT3', 'format 3', two(fmt=3), 6),
    ('FMT100', 'format 256', two(fmt=0x100), 6),
]

KT = N1 + [(0, '90 3c 64'), (30, 'ff 61 06 41 42 43 44 45 46'), (30, '80 3c 40'), (10, 'f0 06 51 52 53 54 55 f7'),
           (10, 'ff 05 06 61 62 63 64 65 66'), (10, 'e0 00 50'), (10, 'ff 7f 06 71 72 73 74 75 76'), (10, 'ff 51 06 71 72 73 74 75 76')]
KINDS = [('KTRACK', two(t=KT)), ('KFIRST', two(cins('ff 60 06 31 32 33 34 35 36'), KT))]


def load(name):
    return 'call.w SEQLOADMIDIFILE "C:\\PROBE\\ORC\\%s.MID" 0000' % name


def suite(name, head, files):
    L = ['#! secs 120'] + ['# ' + h for h in head] + ['@open']
    for f in files:
        L += ['echo == %s: %s' % (f[0], f[1]), load(f[0]), 'let 1', 'call.w SEQGETFILEERROR']
        if len(f) == 3:
            L += ['call.w SEQGETPPQ %1', 'call.w SEQGETTEMPOMAPLEN %1', 'call.w SEQGETMETERMAPLEN %1', 'call.d SEQNUMMARKERS %1',
                  '@save %%1 %s.WRK' % f[0], 'call.w SEQDESTROYSEQ %1']
    open(os.path.join(SUITES, name + '.tpl'), 'w').write('\n'.join(L + ['@close']) + '\n')


def kinds():
    dump = ['call.w SEQGETFILEERROR', 'call.d SEQSTREAMLEN 0100']
    for i in range(4):
        dump += ['call.d SEQSEEK 0100 0000 d:%08x' % i, 'call.w SEQGETEVT 0100 @0', 'dump 0 0 8']
    no = ['cbdo cb4 06 dumpcb 1 0 8', 'cbdo cb4 06 ret 0']
    yes = ['cbdo cb4 06 dumpcb 1 0 8', 'cbdo cb4 06 fill 1 0 ee ee ee ee ee ee ee ee', 'cbdo cb4 06 call.w SEQIOREAD 0000 @1 %w3',
           'cbdo cb4 06 dump 1 0 8', 'cbdo cb4 06 fillcb 1 4 a1 a2 a3', 'cbdo cb4 06 ret 1']
    L = ['#! secs 60',
         '# A MIDI file load offers every meta event it does not know, and every sysex message, to the procedures of the',
         '# registered event kinds: message 6 with length 0 asks, and the first procedure that answers is called again with',
         '# length 7 to read the event from the file (here: seven bytes, the length byte and six more). A meta event that was',
         '# taken stays in the stream as a string event of that kind; a sysex message does not. Meta events 7F and 51 are not',
         '# offered. The event at the question is the reader\'s own, with whatever the last message left in it.',
         '@open', 'buf 0 16', 'buf 1 64', 'cbmask 6', 'call.w SEQREGISTEREVENTKIND "A" cb4 d:00000000',
         'call.w SEQREGISTEREVENTKIND "B" cb4 d:00000000']
    for title, cb, f, tail in (
            ('both procedures answer 0: every event is offered to both and passed over', no, 'KTRACK', dump),
            ('the procedures answer 1 and read: kind A takes each', yes, 'KTRACK', dump),
            ('an unknown meta event in the first track: taken, it is an event of stream 0, and the second track is not read', yes, 'KFIRST', dump),
            ('a procedure that answers 1 to the question and 0 to the reading: the load fails', ['cbdo cb4 06 dumpcb 1 0 8', 'cbdo cb4 06 ret 0', 'cbdo1 cb4 06 ret 1'],
             'KTRACK', ['call.w SEQGETFILEERROR'])):
        L += ['echo == ' + title] + cb + [load(f), 'cbdo -'] + tail + (['call.w SEQDESTROYSEQ 0001'] if len(tail) > 1 else [])
    open(os.path.join(SUITES, 'midikinds.tpl'), 'w').write('\n'.join(L + ['@close']) + '\n')


if __name__ == '__main__':
    os.makedirs(SONGS, exist_ok=True)
    names = set()
    for f in OTHER + SIZES:
        assert len(f[0]) <= 8 and f[0] not in names, f[0]
        names.add(f[0])
        open(os.path.join(SONGS, f[0] + '.MID'), 'wb').write(f[2])
    for n, b in KINDS:
        open(os.path.join(SONGS, n + '.MID'), 'wb').write(b)
    suite('midiother', ['MIDI files as other programs write them: every file is loaded, read back in a few numbers and saved as a',
                        '.WRK file, which shows what the reader made of it.'], OTHER)
    suite('midisizes', ['MIDI files whose meta events have other sizes than the reader takes for granted, and files it refuses. A file',
                        'read out of step gives what the bytes happen to say; where a load fails only its file error is read.'], SIZES)
    kinds()
    print(len(OTHER), len(SIZES), len(KINDS))

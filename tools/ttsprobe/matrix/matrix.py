#!/usr/bin/env python3
"""The state matrix: every function called once in each of a number of engine states, each call in
a new probe process, so that no call sees what another left behind.

  matrix.py gen DIR [STATE...]   writes one suite template per state and call into DIR
  matrix.py pack OUT DIR [STATE...]  one file per state (DIR/STATE.mtx) for the script runner
  matrix.py compare OUT [STATE...]   reads the outputs (OUT/state__NNN.out) and prints, per call,
                                 how each state's answer differs from the state "open"

Run the templates with
  SUITES=DIR TTSSEQ_DATA=OUTROOT ../oracles/mkoracles.sh VER $(cd DIR && ls | sed 's/\\.tpl$//')
The calls are in calls.txt. Each call runs under the probe's "watch on", so the output also has the
bytes of the DLL's data segment that the call changed (level 2 of
docs/reverse-engineering/code-reading.md).

A difference in this matrix is a lead, not a finding: it says that a function looks at a state.
What it does there is then asked by a suite of its own."""
import collections, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))

FIXTURE = '''buf 0 256
buf 1 256
buf 2 64
buf 3 64
cbmask 6
cbret 1
@load ENG_SYSX.WRK
call.w SEQINSTEMPO 0001 d:000000f0 2710
call.w SEQINSMETER 0001 0002 0000 0203
call.w SEQINSMARKER 0001 "One" d:00000078 0000
call.w SEQINSMARKER 0001 "Two" d:000001e0 0000
call.w SEQCREATESEQ 0000 0000
call.w SEQCREATESTREAM 0002 0000 0000
fill 2 0 00 00 00 90 3c 40 78 00
call.d SEQSEEK 0200 0000 d:00000000
call.w SEQINSEVT 0200 @2
fill 2 0 78 00 00 90 3e 40 78 00
call.d SEQSEEK 0200 0000 d:00000001
call.w SEQINSEVT 0200 @2
fill 2 0 f0 00 00 90 40 40 78 00
call.d SEQSEEK 0200 0000 d:00000002
call.w SEQINSEVT 0200 @2
call.w SEQREGISTEREVENTKIND "V0" cb4 d:00000000
call.w SEQSETPLAYINGSEQ 0001
call.w SEQSETSEQPARAM 0001 0010 d:00000000
'''

AFTER = '''call.w SEQEXPIRED
call.d SEQGETNOW 0001
call.d SEQSTREAMLEN 0100
call.w SEQGETTEMPOMAPLEN 0001
call.w SEQGETMETERMAPLEN 0001
call.d SEQNUMMARKERS 0001
call.w SEQGETFILEERROR
sleep 100
call.w SEQEXPIRED
call.d SEQGETNOW 0001
'''

# state: (lines before the fixture, lines after it), what it is
STATES = collections.OrderedDict([
    ('open', ('@open\n', '', 'the ports open, nothing running')),
    ('play', ('@open\n', '@play\nsleep 150\n', 'a playback running for 150 ms')),
    ('record', ('@open\n', 'call.w SEQRECORDSTART 0000 0000 0000 0000 0000 null\nsleep 150\n',
                'a recording running for 150 ms')),
    ('closed', ('@open\ncall.w SEQCLOSE\nsleep 10\n', '', 'the ports closed again; the fixture made after that')),
    ('closedplay', ('@open\ncall.w SEQCLOSE\nsleep 10\n', '@play\nsleep 150\n', 'a playback running, the ports closed')),
    ('ended', ('@open\n', 'call.d SEQSETNOW 0001 d:00000258\n@play\nsleep 300\n',
               'a playback that has reached its end and waits for SeqIdle')),
    ('steprec', ('@open\n', 'call.w SEQSTEPRECSETUP 0001 hwnd\n', 'step recording set up')),
    ('recpause', ('@open\n', 'call.w SEQRECORDSTART 0000 0000 0000 0000 0000 null\nsleep 150\ncall.w SEQPLAYSTOP\nsleep 50\n',
                  'a recording that SeqPlayStop has stopped')),
    ('recstop', ('@open\n', 'call.w SEQRECORDSTART 0000 0000 0000 0000 0000 null\nsleep 150\ncall.w SEQRECORDSTOP\n',
                 'a take that was stopped and waits for SeqRecordCleanup')),
    ('clockplay', ('@open\n', 'call.w SEQSETSRCCLOCK 0001\n@play\nsleep 150\n',
                   'a playback on MIDI clock, a few clocks after Start')),
    ('clockrec', ('@open\n', 'call.w SEQSETSRCCLOCK 0001\ncall.w SEQRECORDSTART 0000 0000 0000 0000 0000 null\nsleep 150\n',
                  'a take on MIDI clock, a few clocks after Start')),
    ('codeplay', ('@open\n', 'call.w SEQSETSRCCLOCK 0003\ncall.w SEQSETFPS 0001 0019\ncbyield 1\ncbret 0\ncbmask 2 merge\n'
                              'call.w SEQPLAYSTART cb3\ncbret 1\ncbmask 6\nsleep 150\n',
                  'a playback on time code, 150 ms after the start call returned')),
    ('coderec', ('@open\n', 'call.w SEQSETSRCCLOCK 0003\ncall.w SEQSETFPS 0001 0019\ncbyield 1\ncbret 0\ncbmask 2 merge\n'
                             'call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3\ncbret 1\ncbmask 6\nsleep 150\n',
                 'a take on time code, 150 ms after the start call returned')),
    ('waitclock', ('@open\n', 'call.w SEQSETSRCCLOCK 0001\n',
                   'inside the callback of a start that waits for MIDI Start')),
    ('shuttle', ('@open\n', 'call.w SEQSETSEQPARAM 0001 0017 d:00000001\ncall.w SEQSETSEQPARAM 0001 0018 d:00000001\n'
                            'call.w SEQSETSEQPARAM 0001 0019 d:00000001\ncall.w SEQSETSEQPARAM 0001 001a d:00000028\n'
                            'call.w SEQSETSEQPARAM 0001 001b d:00000050\ncall.d SEQSETNOW 0001 d:00000028\n@play\nsleep 250\n',
                 'a playback in the auto-shuttle (ticks 40 to 80), after its first wrap')),
    ('rings', ('@open\n', 'call.d SEQSEEK 0100 0000 d:00000002\nfill 2 0 01 00 00 01 00 00 00 00\ncall.w SEQINSEVT 0100 @2\n'
                          'fill 2 0 f0 00 00 90 40 40 78 00\n@play\nsleep 150\n',
               'a playback with a sysex bank and a string event waiting for SeqIdle')),
    ('waitcode', ('@open\n', 'call.w SEQSETSRCCLOCK 0003\n',
                  'inside the callback of a start that waits for time code')),
    ('countin', ('@open\n', 'call.w SEQSETSEQPARAM 0001 0010 d:00000001\n',
                 'inside the callback of a take that counts in; the count-in then goes on')),
    ('loadcb', ('@open\n', '', 'inside the callback of a load, at the VARS chunk; the load then goes on')),
    ('savecb', ('@open\n', '', 'inside the callback of a save of the playing sequence, before VARS; the save then goes on')),
    ('sysxrecv', ('@open\n', '', 'inside the callback of a sysex receive, which then ends')),
])

# States that need MIDI sync from outside: the suite header lines of their scripts (the input
# script is in tests/data/ttsseq/input). Their calls run without "watch on": copying the data
# segment takes real time, which shifts a run that waits on the watchdog.
SYNCED = {
    'clockplay': '#! irq\n#! input MXCLOCK.TXT\n',
    'clockrec': '#! irq\n#! input MXCLOCK.TXT\n',
    'codeplay': '#! irq\n#! input MXCODE.TXT\n',
    'coderec': '#! irq\n#! input MXCODE.TXT\n',
}

# States in which the call is made from inside a callback: the start call whose callback makes it.
# The callback runs the call when it first hears of the wait (word 0 = 2), then answers 1, which
# gives the wait up; so the call is made once, while the start waits.
WAITING = {
    'waitclock': 'call.w SEQPLAYSTART cb3',
}

# The same for other calls that call back, with the run-once form (cbdo1): the callback makes the
# call the first time it is called with the first word given. STATE: (callback, first word, lines
# before the waiting call, the waiting call, what the callback answers, lines after it). While
# the matrix call runs, the callbacks answer 1, do not yield and mask words 1 and 2, as in every
# other state; the waiting call gets the same mask unless it sets its own.
INSIDE = {
    'waitcode': ('cb3', '0003', '', 'call.w SEQPLAYSTART cb3', '0001', ''),
    'countin': ('cb3', '0001', 'cbyield 1\ncbret 0\n', 'call.w SEQRECORDSTART 0000 0000 0000 0000 0000 cb3', '0000',
                'cbyield 0\ncbret 1\n'),
    'loadcb': ('cb4', '0003', 'cbret 0\n', 'call.w SEQLOADCAKEWALKFILE "C:\\PROBE\\ORC\\ENG_LOOP.WRK" 0000 cb4 d:00001234',
               '0000', 'cbret 1\n'),
    'savecb': ('cb4', '0003', '', 'call.w SEQSAVECAKEWALKFILE 0001 "C:\\PROBE\\ORC\\OUT\\MX.WRK" d:00000000 cb4 d:00001234',
               '0001', ''),
    'sysxrecv': ('cb4', '0000', 'cbmask c\ncbyield 1\ncbret 0\n', 'call.w SEQRECEIVESYSXBANK 0101 cb4 0000 0000 0000', '0001',
                 'cbyield 0\ncbret 1\ncbmask 6\n'),
}


def calls():
    out = []
    for line in open(os.path.join(HERE, 'calls.txt')):
        if line.startswith('#') or not line.strip():
            continue
        parts = [p.strip() for p in line.rstrip('\n').split('|')]
        out.append((parts[0], parts[1], parts[2].split(';') if len(parts) > 2 and parts[2] else []))
    return out


def gen(d, states):
    os.makedirs(d, exist_ok=True)
    for st in states:
        before, after, _ = STATES[st]
        for i, (label, call, setup) in enumerate(calls()):
            with open(os.path.join(d, f'{st}__{i:03d}.tpl'), 'w') as f:
                f.write('#! secs 20\n' + SYNCED.get(st, ''))
                f.write(f'# state matrix: {label} in state "{st}"\n')
                f.write(before + FIXTURE)
                for s in setup:
                    f.write(s.strip() + '\n')
                f.write(after)
                if 'cbmask' in after:
                    # the state set the callbacks up for its start: the call's own settings again
                    for s in setup:
                        if s.strip().startswith('cb'):
                            f.write(s.strip() + '\n')
                if st in WAITING:
                    f.write('echo == call\n')
                    for line in call.splitlines():
                        f.write('cbdo cb3 0002 ' + line + '\n')
                    f.write('cbdo cb3 0002 ret 0001\n' + WAITING[st] + '\ncbdo -\n')
                elif st in INSIDE:
                    cb, word, pre, wait, answer, post = INSIDE[st]
                    do = f'cbdo1 {cb} {word} '
                    f.write('echo == call\n' + do + 'cbyield 0\n' + do + 'cbret 1\n' + do + 'cbmask 6\n')
                    for s in setup:
                        if s.strip().startswith('cb'):
                            f.write(do + s.strip() + '\n')
                    for line in call.splitlines():
                        f.write(do + line + '\n')
                    for line in pre.splitlines():   # the wait's own settings again
                        f.write(do + line + '\n')
                    f.write(do + 'ret ' + answer + '\ncbmask 6\n' + pre + wait + '\ncbdo -\n' + post)
                elif st in SYNCED:
                    f.write('echo == call\n' + call + '\n')
                else:
                    f.write('echo == call\nwatch on\n' + call + '\nwatch off\n')
                # after a call that destroys sequence 0001 or its stream, questions about them
                # only read what is left in memory
                gone = any(k in label for k in ('SEQCLOSE', 'SEQDESTROYSEQ playing', 'SEQDESTROYSTREAM playing'))
                probes = ''.join(l + '\n' for l in AFTER.splitlines()
                                 if not gone or not re.search(r' 0[01]0[01]( |$)', l))
                f.write('dump 0 0 32\ndump 1 0 32\ndump 3 0 16\necho == after\n' + probes)


def read(path):
    """the call part (result, callbacks, dumps), the changed data offsets, the part after"""
    try:
        text = open(path, errors='replace').read()
    except OSError:
        return None
    if '== call\n' not in text:
        return ('(the fixture did not finish)', frozenset(), '')
    part = text.split('== call\n', 1)[1]
    call, _, after = part.partition('== after\n')
    data = set()
    lines = []
    for l in call.splitlines():
        m = re.match(r'^  data ([0-9a-f]{4}):((?: [0-9a-f]{2})+) ->((?: [0-9a-f]{2})+)$', l)
        if m:
            at = int(m.group(1), 16)
            for k, (a, b) in enumerate(zip(m.group(2).split(), m.group(3).split())):
                if a != b:
                    data.add(at + k)
        elif not l.startswith('watch'):
            lines.append(l)
    return ('\n'.join(lines), frozenset(data), after)


def pack(d, out, states):
    """one file per state for the script runner (ttsrun --matrix): per call the script, the DLL's
    output without the watch lines, and its MIDI"""
    os.makedirs(out, exist_ok=True)
    for st in states:
        with open(os.path.join(out, f'{st}.mtx'), 'w') as f:
            for i, (label, _, _) in enumerate(calls()):
                base = os.path.join(d, f'{st}__{i:03d}')
                if not os.path.exists(base + '.out'):
                    continue
                f.write(f'#### {i:03d} {label}\n')
                f.write(open(base + '.txt').read())
                f.write('---- out\n')
                for l in open(base + '.out', errors='replace'):
                    if not (l.startswith('watch:') or l.startswith('  data ') or l.startswith('peek ')):
                        f.write(l)
                f.write('---- midi\n')
                if os.path.exists(base + '.midi'):
                    f.write(open(base + '.midi').read())


def spans(offsets):
    out, start, prev = [], None, None
    for o in sorted(offsets):
        if start is None:
            start = prev = o
        elif o <= prev + 4:
            prev = o
        else:
            out.append((start, prev)); start = prev = o
    if start is not None:
        out.append((start, prev))
    return ' '.join(f'{a:04x}' if a == b else f'{a:04x}-{b:04x}' for a, b in out)


def effect(after, neutral):
    """the lines of the part after the call that differ from the same state's lines after a call
    that does nothing (SeqGetVersion): what the call did, as far as the questions show it"""
    a, n = after.splitlines(), neutral.splitlines()
    return tuple(x for k, x in enumerate(a) if k >= len(n) or x != n[k]) if len(a) == len(n) else tuple(a)


def compare(d, states):
    cs = calls()
    neutral = {}
    for st in states:
        r = read(os.path.join(d, f'{st}__000.out'))
        neutral[st] = r[2] if r else ''
    print('Each cell says how the call differs from the same call in the state "open": in its answer')
    print('(result, callbacks, buffers), in the bytes of the data segment it changed, in its effect (what')
    print('the questions after the call show, against the same questions after `SeqGetVersion`).\n')
    print('| Call | ' + ' | '.join(s for s in states if s != 'open') + ' |')
    print('|---|' + '---|' * (len(states) - 1))
    detail = []
    for i, (label, call, _) in enumerate(cs):
        base = read(os.path.join(d, f'open__{i:03d}.out'))
        cells = []
        for st in states:
            if st == 'open':
                continue
            r = read(os.path.join(d, f'{st}__{i:03d}.out'))
            if r is None or base is None:
                cells.append('?'); continue
            marks = []
            if r[0] != base[0]:
                marks.append('answer')
                detail.append((label, st, 'answer', base[0], r[0]))
            if r[1] != base[1]:
                marks.append('data')
                detail.append((label, st, 'data', spans(base[1] - r[1]), spans(r[1] - base[1])))
            e0, e1 = effect(base[2], neutral['open']), effect(r[2], neutral[st])
            if e0 != e1:
                marks.append('effect')
                detail.append((label, st, 'effect', '\n'.join(e0), '\n'.join(e1)))
            cells.append(', '.join(marks) or 'same')
        print(f'| {label} | ' + ' | '.join(cells) + ' |')
    print()
    for label, st, what, a, b in detail:
        if what == 'data':
            print(f'### {label}, {st}: data\n\nonly in open: {a or "none"}\n\nonly in {st}: {b or "none"}\n')
        else:
            al, bl = a.splitlines(), b.splitlines()
            n = max(len(al), len(bl))
            diff = [(x, y) for x, y in zip(al + [''] * (n - len(al)), bl + [''] * (n - len(bl))) if x != y][:8]
            print(f'### {label}, {st}: {what}\n')
            for x, y in diff:
                print(f'    open: {x}\n    {st}: {y}')
            print()


def main():
    cmd, d = sys.argv[1], sys.argv[2]
    rest = sys.argv[3:]
    if cmd == 'pack':
        pack(d, rest[0], rest[1:] or list(STATES))
        return
    states = rest or list(STATES)
    if 'open' not in states and cmd == 'compare':
        states = ['open'] + states
    (gen if cmd == 'gen' else compare)(d, states)


main()

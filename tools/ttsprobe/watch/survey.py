#!/usr/bin/env python3
"""survey.py DIR [VER] [--regions]: reads the outputs of suites run with the probe's "watch on"
(WATCH=1 oracles/mkoracles.sh VER; DIR is $TTSPROBE_WORK/watch/VER) and prints, per exported
function, which bytes of the DLL's data segment its calls changed, and per region of the data
segment, which functions change it.

This is level 2 of docs/reverse-engineering/code-reading.md: the data of the running DLL before and
after each call. It shows what a function changes, not what it reads, and only for the calls the
suites make. Changes between calls (the timer, input) are not in it.

Offsets inside the table of sequences are given relative to a sequence's slot ("seq+0x1c"), since
every sequence has the same layout. The table's place and the slot size are those of 1.01, found by
creating sequences under watch."""
import collections, glob, os, re, sys

LAYOUT = {'101': (0x7c64, 0x83b, 8)}  # first slot, slot size, slots


def region(off, ver):
    base, size, slots = LAYOUT.get(ver, (None, 0, 0))
    if base is not None and base <= off < base + size * slots:
        return 'seq', (off - base) % size
    return 'data', off


def ranges(offsets, gap=1):
    """runs of offsets; a run goes on over up to gap - 1 offsets that are not in the set"""
    out, start, prev = [], None, None
    for o in sorted(offsets):
        if start is None:
            start = prev = o
        elif o <= prev + gap:
            prev = o
        else:
            out.append((start, prev)); start = prev = o
    if start is not None:
        out.append((start, prev))
    return out


def fmt(rs):
    return ' '.join(f'{a:04x}' if a == b else f'{a:04x}-{b:04x}' for a, b in rs)


def main():
    d = sys.argv[1]
    args = [a for a in sys.argv[2:] if not a.startswith('--')]
    ver = args[0] if args else os.path.basename(d.rstrip('/'))
    changed = collections.defaultdict(lambda: collections.defaultdict(set))  # fn -> kind -> offsets
    calls = collections.Counter()
    quiet = collections.Counter()  # calls that changed nothing
    suites = collections.defaultdict(set)
    for path in sorted(glob.glob(os.path.join(d, '*.out'))):
        suite = os.path.basename(path)[:-4]
        fn, got = None, False
        for line in open(path, errors='replace'):
            m = re.match(r'^([A-Z_0-9]+)\(.*\)(?: -> \S+)?$', line.rstrip('\n'))
            if m and not line.rstrip().endswith('...'):
                if fn is not None and not got:
                    quiet[fn] += 1
                fn, got = m.group(1), False
                calls[fn] += 1
                suites[fn].add(suite)
                continue
            m = re.match(r'^  data ([0-9a-f]{4}):((?: [0-9a-f]{2})+) ->((?: [0-9a-f]{2})+)$', line.rstrip('\n'))
            if m and fn is not None:
                got = True
                at = int(m.group(1), 16)
                old, new = m.group(2).split(), m.group(3).split()
                for i, (a, b) in enumerate(zip(old, new)):
                    if a != b:
                        kind, off = region(at + i, ver)
                        changed[fn][kind].add(off)
            elif not line.startswith('  ') and not line.startswith('callback') and not line.startswith('}'):
                if fn is not None and not got:
                    quiet[fn] += 1
                fn = None
        if fn is not None and not got:
            quiet[fn] += 1
    regions = '--regions' in sys.argv
    print(f'# What each function changes in the data segment: TTSSEQ {ver[0]}.{ver[1:]}\n')
    print(f'{len(calls)} functions, {sum(calls.values())} calls, from the suites run under watch '
          '(`tools/ttsprobe/watch/survey.py`).')
    print('Offsets are hexadecimal; a span covers bytes at most 4 apart. "In a sequence" is relative to')
    print('the sequence\'s place in the table of sequences.\n')
    print('| Function | Calls | Calls without a change | Outside the sequences | In a sequence |')
    print('|---|---|---|---|---|')
    for fn in sorted(calls):
        print(f"| `{fn}` | {calls[fn]} | {quiet[fn]} | {fmt(ranges(changed[fn]['data'], 4)) or 'none'} | "
              f"{fmt(ranges(changed[fn]['seq'], 4)) or 'none'} |")
    if not regions:
        return
    print('\n## Per region of the data segment (outside the sequences)\n')
    where = collections.defaultdict(set)
    for fn in changed:
        for a, b in ranges(changed[fn]['data']):
            for o in range(a, b + 1):
                where[o].add(fn)
    groups, cur = [], None
    for o in sorted(where):
        fns = frozenset(where[o])
        if cur and cur[1] + 1 == o and cur[2] == fns:
            cur[1] = o
        else:
            cur = [o, o, fns]; groups.append(cur)
    print('| Bytes | Changed by |')
    print('|---|---|')
    for a, b, fns in groups:
        names = ', '.join(f'`{f}`' for f in sorted(fns))
        print(f"| {a:04x}{'' if a == b else f'-{b:04x}'} | {names} |")


main()

#!/usr/bin/env python3
"""bytes.py DIR OFFSET [LEN]: from the outputs of suites run under watch (see survey.py), every
change of the LEN bytes (default 2) of the DLL's data segment at OFFSET (hex): which function made
it, from which value to which, how often. For giving a state a name."""
import collections, glob, os, re, sys


def main():
    d, at = sys.argv[1], int(sys.argv[2], 16)
    n = int(sys.argv[3]) if len(sys.argv) > 3 else 2
    seen = collections.Counter()
    for path in sorted(glob.glob(os.path.join(d, '*.out'))):
        fn = None
        for line in open(path, errors='replace'):
            m = re.match(r'^([A-Z_0-9]+)\(.*\)(?: -> \S+)?$', line.rstrip('\n'))
            if m and not line.rstrip().endswith('...'):
                fn = m.group(1)
                continue
            m = re.match(r'^  data ([0-9a-f]{4}):((?: [0-9a-f]{2})+) ->((?: [0-9a-f]{2})+)$', line.rstrip('\n'))
            if not m or fn is None:
                continue
            start = int(m.group(1), 16)
            old, new = m.group(2).split(), m.group(3).split()
            if start <= at + n - 1 and at <= start + len(old) - 1:
                def cut(v):
                    return ' '.join(v[k - start] if start <= k < start + len(v) else '..' for k in range(at, at + n))
                seen[(fn, cut(old), cut(new))] += 1
    for (fn, a, b), c in sorted(seen.items(), key=lambda x: (x[0][0], -x[1])):
        print(f'{fn:24} {a} -> {b}   x{c}')


main()

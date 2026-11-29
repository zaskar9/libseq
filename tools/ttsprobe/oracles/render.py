#!/usr/bin/env python3
"""render.py VER SUITE.tpl > script: turns a version-independent oracle suite into a ttsprobe script
for one TTSSEQ version (101, 210, 300).

Template lines are ttsprobe commands, plus:
  ?VERS line      the line only for the listed versions (comma-separated, e.g. ?210,300)
  ?!VERS line     the line for all versions except the listed ones
  @open           load the DLL, SeqWire(1) where needed, SeqOpen(0, 0)
  @load FILE      SeqLoadCakewalkFile("C:\\PROBE\\ORC\\FILE") in the version's layout; result word
  @save SEQ FILE  SeqSaveCakewalkFile(SEQ, "C:\\PROBE\\ORC\\OUT\\FILE") without a program callback
  @savemid SEQ FILE   SeqSaveMidiFile(SEQ, "C:\\PROBE\\ORC\\OUT\\FILE", 0)
  @play           start playback (SeqPlayStart(null), or SeqStart(null, 0) in 3.00)
  @stop           stop playback
  @close          SeqClose()
Every script starts with "mode oracle"."""
import sys

ver = sys.argv[1]
dll = 'TTSSEQ30.DLL' if ver == '300' else 'TTSSEQ.DLL'
import os
out = [] if os.environ.get('RAW') else ['mode oracle']


def path(f, sub=''):
    return '"C:\\PROBE\\ORC\\' + sub + f + '"'


def emit(text):
    out.append(pre + text)


pre = ''
for raw in open(sys.argv[2]):
    line = raw.rstrip('\n')
    if line.startswith('?'):
        cond, _, line = line[1:].partition(' ')
        neg = cond.startswith('!')
        vers = cond.lstrip('!').split(',')
        if (ver in vers) == neg:
            continue
    words = line.split()
    if not words:
        out.append(line); continue
    # a macro inside a callback's commands ("cbdo cb3 0002 @load X") is expanded there
    pre = ''
    if words[0] in ('cbdo', 'cbdo1') and len(words) > 3 and words[3].startswith('@'):
        pre = ' '.join(words[:3]) + ' '
        words = words[3:]
    cmd = words[0]
    if cmd == '@open':
        emit(f'load {dll}')
        if ver != '101':
            emit('call.w SEQWIRE 0001')
        emit('call.w SEQOPEN 0000 0000')
    elif cmd == '@load':
        if ver == '300':
            emit(f'call.w SEQLOADCAKEWALKFILE {path(words[1])} 0000')
        else:
            emit(f'call.w SEQLOADCAKEWALKFILE {path(words[1])} 0000 null 0000 0000')
    elif cmd == '@save':
        if ver == '300':
            emit(f'call.w SEQSAVECAKEWALKFILE {words[1]} {path(words[2], "OUT\\")} d:00000000')
        else:
            emit(f'call.w SEQSAVECAKEWALKFILE {words[1]} {path(words[2], "OUT\\")} d:00000000 null d:00000000')
    elif cmd == '@savemid':
        emit(f'call.w SEQSAVEMIDIFILE {words[1]} {path(words[2], "OUT\\")} d:00000000')
    elif cmd == '@play':
        emit('call.w SEQSTART null 0000 0000' if ver == '300' else 'call.w SEQPLAYSTART null')
    elif cmd == '@stop':
        emit('call.w SEQSTOP' if ver == '300' else 'call.w SEQPLAYSTOP')
    elif cmd == '@close':
        emit('call.w SEQCLOSE')
    else:
        emit(line)
print('\n'.join(out))

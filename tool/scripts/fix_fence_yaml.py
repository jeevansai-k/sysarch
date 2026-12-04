#!/usr/bin/env python3
"""Make YAML inside lesson fences safe: a plain value that contains ': '
(or starts with a quote it does not close) becomes a block scalar.

    python3 tool/scripts/fix_fence_yaml.py content/
"""
import re, sys, pathlib

KEY = re.compile(r'^(\s*)(- )?(q|a|why|caption|alt|title|label|summary|problem|prompt|model|definition): (.+)$')
FENCES = ('```check', '```diagram', '```cards')

def unsafe(v: str) -> bool:
    v = v.strip()
    if v in ('|', '>') or v.startswith(('|', '>')):
        return False
    if v.startswith('{') or v.startswith('['):
        return False
    if v[0] in '"\'':
        q = v[0]
        return not (v.endswith(q) and len(v) > 1 and v.count(q) == 2)
    return ': ' in v or ' #' in v or v.startswith(('*', '&', '!', '%', '@', '`'))

def fix(text: str) -> str:
    out, inside = [], False
    for line in text.split('\n'):
        s = line.strip()
        if s.startswith('```'):
            inside = s.startswith(FENCES) if not inside else False
            out.append(line); continue
        m = KEY.match(line) if inside else None
        if m and unsafe(m.group(4)):
            ind, dash, key, val = m.groups()
            pad = ind + ('  ' if dash else '') + '  '
            out.append(f"{ind}{dash or ''}{key}: |")
            out.append(pad + val.strip())
            continue
        out.append(line)
    return '\n'.join(out)

for root in sys.argv[1:]:
    for p in pathlib.Path(root).rglob('*.md'):
        t = p.read_text()
        f = fix(t)
        if f != t:
            p.write_text(f)
            print('fixed', p)

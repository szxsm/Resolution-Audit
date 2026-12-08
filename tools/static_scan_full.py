#!/usr/bin/env python3
"""Lexical scan of the original Lean tree.

This is a triage aid, not a proof of absence.  It strips nested block comments,
line comments and string literals before matching whole-word tokens.
"""
from pathlib import Path
import json
import re

ROOT = Path('<repo>')
SRC = ROOT / 'source/Resolution'
TOKENS = ['sorry', 'admit', 'sorryAx', 'axiom', 'unsafe', 'native_decide',
          'bv_decide', 'Lean.trustCompiler', 'addDecl', 'modifyEnv']
PAT = re.compile(r'(?<![\w.])(' + '|'.join(re.escape(t) for t in TOKENS) + r')(?![\w])')


def strip_comments_and_strings(text):
    out = []
    i = 0
    depth = 0
    n = len(text)
    while i < n:
        c = text[i]
        if depth:
            if text.startswith('/-', i):
                depth += 1
                i += 2
            elif text.startswith('-/', i):
                depth -= 1
                i += 2
            else:
                if c == '\n':
                    out.append('\n')
                i += 1
            continue
        if text.startswith('/-', i):
            depth = 1
            i += 2
            continue
        if text.startswith('--', i):
            j = text.find('\n', i)
            if j < 0:
                break
            out.append('\n')
            i = j + 1
            continue
        if c == '"':
            i += 1
            while i < n:
                if text[i] == '\\':
                    i += 2
                elif text[i] == '"':
                    i += 1
                    break
                else:
                    if text[i] == '\n':
                        out.append('\n')
                    i += 1
            continue
        out.append(c)
        i += 1
    return ''.join(out)


def main():
    hits = {}
    total = 0
    files = 0
    for p in SRC.rglob('*.lean'):
        files += 1
        text = p.read_text(encoding='utf-8', errors='replace')
        code = strip_comments_and_strings(text)
        for m in PAT.finditer(code):
            tok = m.group(1)
            line = code.count('\n', 0, m.start()) + 1
            hits.setdefault(tok, []).append(
                {'file': str(p.relative_to(ROOT)), 'line': line})
            total += 1
    summary = {
        'files_scanned': files,
        'hits_total': total,
        'tokens': {k: len(v) for k, v in sorted(hits.items())},
        'locations': {k: v[:200] for k, v in sorted(hits.items())},
        'note': 'lexical only; comments and string literals stripped; identifiers may match',
    }
    out = ROOT / 'audit/static_full.json'
    out.write_text(json.dumps(summary, indent=1, ensure_ascii=False) + '\n')
    print(json.dumps({k: summary[k] for k in ('files_scanned', 'hits_total', 'tokens')}, indent=1))
    print('out=', out)


if __name__ == '__main__':
    main()

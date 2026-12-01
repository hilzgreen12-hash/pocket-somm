#!/usr/bin/env python3
"""Claude Code PreToolUse guard for Vinster's scan / upload / search code.

The owner's rule: label and wine-list scanning, uploading and searching must
never change as a side effect of other work. Before Claude edits a protected
file (scripts/protected-scan-paths.txt), runs a shell command that writes to
one, or deploys one of their edge functions, this asks the owner to approve
it — the prompt names the files, so nothing reaches them unnoticed.

Reads the hook payload on stdin; prints a decision only when protection
applies (silent otherwise, so every other edit runs as normal).
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIST = os.path.join(ROOT, 'scripts', 'protected-scan-paths.txt')


def patterns():
    try:
        with open(LIST, encoding='utf-8') as f:
            return [l.strip() for l in f if l.strip() and not l.lstrip().startswith('#')]
    except OSError:
        # The list itself is missing: treat that as a protected change.
        return None


def rel(path):
    p = os.path.abspath(os.path.join(ROOT, path)) if not os.path.isabs(path) else os.path.abspath(path)
    return os.path.relpath(p, ROOT).replace(os.sep, '/')


def protected_file(path, pats):
    r = rel(path)
    for pat in pats:
        if pat.endswith('/**'):
            if r == pat[:-3] or r.startswith(pat[:-2]):
                return pat
        elif r == pat:
            return pat
    return None


def ask(reason):
    print(json.dumps({
        'hookSpecificOutput': {
            'hookEventName': 'PreToolUse',
            'permissionDecision': 'ask',
            'permissionDecisionReason': reason,
        },
        'systemMessage': reason,
    }))
    sys.exit(0)


HEADER = 'PROTECTED SCAN CODE — label/wine-list scanning, uploading and searching. '

# Shell words that change files. Reading a protected file is fine.
WRITES = re.compile(
    r"(sed\s+-i|perl\s+-[a-z]*i|\btee\b|(^|[^0-9&])>{1,2}\s*[^&\s]|\bmv\s|\bcp\s|\brm\s|"
    r"git\s+(checkout|restore|rm|mv|apply|stash\s+pop|reset)\b|open\([^)]*['\"][wa]|"
    r"\.write(_text)?\(|writeFileSync|truncate\b)"
)


def check_bash(cmd, pats):
    # Harmless redirects (discarding output) aren't writes.
    scan = re.sub(r'\d?>\s*/dev/null|2>&1|&>\s*/dev/null', ' ', cmd)
    # Deploying a protected edge function.
    m = re.findall(r'functions\s+deploy\s+([a-z0-9-]+)', scan)
    fns = [f for f in m if any(p == f'supabase/functions/{f}/**' for p in pats)]
    if fns:
        ask(HEADER + f"About to DEPLOY {', '.join(fns)}. Only approve if you asked for this change.")
    if not WRITES.search(scan):
        return
    hits = []
    for pat in pats:
        needle = pat[:-2] if pat.endswith('/**') else pat
        if needle in scan:
            hits.append(pat)
    if hits:
        ask(HEADER + 'This shell command may change: ' + ', '.join(hits) + '. Only approve if you asked for this change.')


def main():
    try:
        data = json.load(sys.stdin)
    except ValueError:
        return
    pats = patterns()
    tool = data.get('tool_name', '')
    inp = data.get('tool_input') or {}
    if pats is None:
        ask(HEADER + 'The protected-path list is missing, so every change is being checked.')
    if tool in ('Edit', 'Write', 'NotebookEdit', 'MultiEdit'):
        path = inp.get('file_path') or inp.get('notebook_path') or ''
        hit = protected_file(path, pats) if path else None
        if hit:
            ask(HEADER + f'About to change {rel(path)} (protected by "{hit}"). Only approve if you asked for this change.')
    elif tool == 'Bash':
        check_bash(inp.get('command') or '', pats)


if __name__ == '__main__':
    main()

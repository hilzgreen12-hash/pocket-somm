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
            return [l.strip() for l in f if l.strip() and not l.lstrip().startswith('#') and not l.strip().startswith('sql:')]
    except OSError:
        # The list itself is missing: treat that as a protected change.
        return None


def sql_names():
    """Protected database objects ("sql:" lines in the list)."""
    try:
        with open(LIST, encoding='utf-8') as f:
            return [l.strip()[4:] for l in f if l.strip().startswith('sql:')]
    except OSError:
        return []


# SQL that changes a database object (reading / calling one is fine).
DDL = re.compile(r'\b(create|drop|alter|replace|reindex|rename|comment\s+on)\b', re.I)


def sql_hits(text):
    """Protected objects a piece of SQL would change."""
    if not text or not DDL.search(text):
        return []
    return [n for n in sql_names() if re.search(r'\b' + re.escape(n) + r'\b', text)]


DB_HEADER = 'PROTECTED DATABASE LOOKUPS — the fast catalogue / cellar lookup functions and indexes (owner lock 2026-12-10). '


def ask_sql(hits):
    ask(DB_HEADER + 'This would change: ' + ', '.join(hits) + '. Only approve if you asked for this change.')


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


MIGRATIONS = 'supabase/migrations'


def _git(*args):
    import subprocess
    try:
        return subprocess.run(['git', '-C', ROOT, *args], capture_output=True, text=True, timeout=10).stdout
    except (OSError, subprocess.SubprocessError):
        return ''


def _num(name):
    m = re.match(r'(\d+)', os.path.basename(name))
    return int(m.group(1)) if m else -1


def pending_migrations():
    """Migration files a db push could apply: untracked or modified in git, plus
    any numbered above the highest committed one. If git can't be read, every
    migration file is checked (safe side)."""
    try:
        on_disk = sorted(f'{MIGRATIONS}/{n}' for n in os.listdir(os.path.join(ROOT, MIGRATIONS)) if n.endswith('.sql'))
    except OSError:
        return []
    committed = [l.strip() for l in _git('ls-files', '--', MIGRATIONS).splitlines() if l.strip().endswith('.sql')]
    if not committed:
        return on_disk
    out = set()
    for line in _git('status', '--porcelain', '--untracked-files=all', '--', MIGRATIONS).splitlines():
        path = line[3:].strip().strip('"')
        if ' -> ' in path:
            path = path.split(' -> ', 1)[1]
        if path.endswith('.sql'):
            out.add(path)
    top = max(_num(c) for c in committed)
    out.update(f for f in on_disk if _num(f) > top)
    return sorted(out)


def check_bash(cmd, pats):
    # Harmless redirects (discarding output) aren't writes.
    scan = re.sub(r'\d?>\s*/dev/null|2>&1|&>\s*/dev/null', ' ', cmd)
    # SQL run against the database, inline or from a file (-f x.sql / --file x.sql /
    # --file=x.sql / < x.sql). db push / migration up apply migration files, so
    # read every pending one too (owner bug sweep 2026-12-11).
    if re.search(r'\b(db\s+query|psql|db\s+push|migration\s+up)\b', scan):
        text = scan
        files = re.findall(r'(?:(?<![\w-])-f\s+|--file(?:=|\s+)|<\s*)([^\s;|&]+\.sql)', scan)
        if re.search(r'\b(db\s+push|migration\s+up)\b', scan):
            files += pending_migrations()
        for f in files:
            try:
                with open(os.path.join(ROOT, f) if not os.path.isabs(f) else f, encoding='utf-8') as fh:
                    text += '\n' + fh.read()
            except OSError:
                pass
        hits = sql_hits(text)
        if hits:
            ask_sql(hits)
    # Writing SQL into a file from the shell.
    if WRITES.search(scan):
        hits = sql_hits(scan)
        if hits:
            ask_sql(hits)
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
        if path.endswith('.sql'):
            text = inp.get('content') or inp.get('new_string') or ''
            for e in inp.get('edits') or []:
                text += '\n' + (e.get('new_string') or '')
            hits = sql_hits(text)
            if hits:
                ask_sql(hits)
    elif tool.startswith('mcp__') and ('execute_sql' in tool or 'apply_migration' in tool):
        hits = sql_hits(inp.get('query') or '')
        if hits:
            ask_sql(hits)
    elif tool == 'Bash':
        check_bash(inp.get('command') or '', pats)


if __name__ == '__main__':
    main()

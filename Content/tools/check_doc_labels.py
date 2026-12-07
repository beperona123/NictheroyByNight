# Offline: lists `backticked` names in Architecture/**/*.md that are not an exact actor label in the scene dump.
# Usage: python tools/check_doc_labels.py [file.md ...]   (no args = all architecture docs)
import json, os, re, sys, glob, difflib

sys.stdout.reconfigure(encoding='utf-8')
ROOT = os.path.join(os.path.dirname(__file__), '..')
labels = {a['label'] for a in json.load(open(os.path.join(ROOT, '_Local', 'architecture', 'actors.json'), encoding='utf-8'))}
low = {l.lower(): l for l in labels}
# Identifiers defined in Verse code (classes, fields, functions) are not labels.
code = set()
for f in glob.glob(os.path.join(ROOT, '*.verse')):
    code |= {w.lower() for w in re.findall(r'[A-Za-z_]\w*', open(f, encoding='utf-8').read())}
# Device functions/events written in backticks are not labels.
ACTIONS = {'Increment Progress', 'Disable Matchmaking', 'Hide Props', 'Show Props', 'Assign to All', 'Register Player', 'When Complete'}
ACTIONS |= {'PlayerAdded', 'PlayerRemoved', 'EnableMatchmaking', 'DisableMatchmaking', 'ToggleMatchmaking'}
SKIP = re.compile(r'^_|[()=<>\\:\[\]{}#"]|\.verse$|\.md$|\.py$|\.json$|\.txt$|^LS_|^\W|^\d|^[A-Z_]+$')

def base(tok):
    tok = tok.split(' → ')[0].strip()
    # "Label.Function" or "Label.Event" -> Label
    m = re.match(r'^(.*?)\.(?:[A-Z][A-Za-z]*(?: [A-Za-z]+)*)$', tok)
    return m.group(1) if m and m.group(1) in labels else tok

files = sys.argv[1:] or glob.glob(os.path.join(ROOT, 'Architecture', '**', '*.md'), recursive=True)
bad = 0
for f in sorted(files):
    rel = os.path.relpath(f, os.path.join(ROOT, 'Architecture'))
    for n, line in enumerate(open(f, encoding='utf-8'), 1):
        for tok in re.findall(r'`([^`\n]+)`', line):
            b = base(tok)
            if b in labels or b.lower() in code or b in ACTIONS or SKIP.search(b):
                continue
            if ' ' not in b and not re.search(r'[A-Z].*\d|\d.*[A-Z]|[A-Z][a-z]+[A-Z]', b):
                continue  # plain words / field names
            hint = low.get(b.lower()) or next(iter(difflib.get_close_matches(b, labels, 1, 0.8)), '')
            print(f'{rel}:{n}: `{b}`' + (f'  ->  `{hint}`' if hint else ''))
            bad += 1
print(f'-- {bad} unknown names')

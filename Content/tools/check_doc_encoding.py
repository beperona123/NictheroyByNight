# Offline guard against lost accents (mojibake) in the documentation.
# Fails (exit 1) when a .md file has "??", U+FFFD, "?" glued inside a word ("Navega?ao") or
# double-encoded UTF-8 ("Ã§").
# Usage: python tools/check_doc_encoding.py [file.md ...]   (no args = every .md under Architecture/)
import glob
import os
import re
import sys

sys.stdout.reconfigure(encoding='utf-8')
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')

# "??" or "?" between letters; URLs and inline code are ignored (a query string is not mojibake).
PATTERN = re.compile(r'\?\?|�|[A-Za-zÀ-ÿ]\?[A-Za-zÀ-ÿ]|Ã[£§©³¡ª]')
IGNORE = re.compile(r'https?://\S+|`[^`\n]*`')

files = sys.argv[1:] or glob.glob(os.path.join(ROOT, 'Architecture', '**', '*.md'), recursive=True)
bad = 0
for f in sorted(files):
    with open(f, encoding='utf-8') as fh:
        for n, line in enumerate(fh, 1):
            if PATTERN.search(IGNORE.sub('', line)):
                print(f'{os.path.relpath(f, ROOT)}:{n}: {line.strip()[:120]}')
                bad += 1
print(f'-- {bad} suspicious line(s)')
sys.exit(1 if bad else 0)

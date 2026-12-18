# Offline: protege a documentação contra perda de acentos (mojibake)
# Falha (exit 1) quando um .md tem "??", U+FFFD, "?" colado dentro de palavra ("Navega?ao") ou
# UTF-8 codificado duas vezes ("Ã§")
# Uso: python tools/check_doc_encoding.py [arquivo.md ...]  (sem argumentos = todo .md em Architecture/)
import glob
import os
import re
import sys

sys.stdout.reconfigure(encoding='utf-8')
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')

# "??" ou "?" entre letras; URLs e código inline são ignorados (query string não é mojibake)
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

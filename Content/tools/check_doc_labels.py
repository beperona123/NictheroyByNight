# Lista os nomes entre crases em Architecture/**/*.md que não são label exato de ator na cena
# Uso: python tools/check_doc_labels.py [--live] [arquivo.md ...]  (sem arquivos = todos os docs de arquitetura)
# --live lê os labels do level aberto no UEFN pelo MCP; sem ele, usa o dump local _Local/architecture/actors.json
import json, os, re, sys, glob, difflib

sys.stdout.reconfigure(encoding='utf-8')
ROOT = os.path.join(os.path.dirname(__file__), '..')
LIVE_SCRIPT = ("sub = unreal.get_editor_subsystem(unreal.EditorActorSubsystem)\n"
               "sorted({a.get_actor_label() for a in sub.get_all_level_actors()})")

args = sys.argv[1:]
if '--live' in args:
    args.remove('--live')
    sys.path.insert(0, os.path.dirname(__file__))
    from uefn_client import call_tool
    res = call_tool('editor_toolset.toolsets.python_scripting.PythonScriptingTools', 'execute_python',
                    {'script': {'content': LIVE_SCRIPT, 'language': 'Python'}})
    if not isinstance(res, dict):
        sys.exit(f'MCP: {res}')
    value = res['returnValue']
    labels = set(json.loads(value) if isinstance(value, str) else value)
else:
    labels = {a['label'] for a in json.load(open(os.path.join(ROOT, '_Local', 'architecture', 'actors.json'), encoding='utf-8'))}
low = {l.lower(): l for l in labels}
# Identificadores definidos no código Verse (classes, campos, funções) não são labels
code = set()
for f in glob.glob(os.path.join(ROOT, '*.verse')):
    code |= {w.lower() for w in re.findall(r'[A-Za-z_]\w*', open(f, encoding='utf-8').read())}
# Funções/eventos de device entre crases não são labels
ACTIONS = {'Increment Progress', 'Disable Matchmaking', 'Hide Props', 'Show Props', 'Assign to All', 'Register Player', 'When Complete'}
ACTIONS |= {'PlayerAdded', 'PlayerRemoved', 'EnableMatchmaking', 'DisableMatchmaking', 'ToggleMatchmaking'}
SKIP = re.compile(r'^_|[()=<>\\:\[\]{}#"]|\.verse$|\.md$|\.py$|\.json$|\.txt$|^LS_|^\W|^\d|^[A-Z_]+$')

def base(tok):
    tok = tok.split(' → ')[0].strip()
    m = re.match(r'^(.*?)\.(?:[A-Z][A-Za-z]*(?: [A-Za-z]+)*)$', tok)
    return m.group(1) if m and m.group(1) in labels else tok

files = args or glob.glob(os.path.join(ROOT, 'Architecture', '**', '*.md'), recursive=True)
bad = 0
for f in sorted(files):
    rel = os.path.relpath(f, os.path.join(ROOT, 'Architecture'))
    for n, line in enumerate(open(f, encoding='utf-8'), 1):
        for tok in re.findall(r'`([^`\n]+)`', line):
            b = base(tok)
            if b in labels or b.lower() in code or b in ACTIONS or SKIP.search(b):
                continue
            if ' ' not in b and not re.search(r'[A-Z].*\d|\d.*[A-Z]|[A-Z][a-z]+[A-Z]', b):
                continue
            hint = low.get(b.lower()) or next(iter(difflib.get_close_matches(b, labels, 1, 0.8)), '')
            print(f'{rel}:{n}: `{b}`' + (f'  ->  `{hint}`' if hint else ''))
            bad += 1
print(f'-- {bad} unknown names')

# Offline: cartão compacto (opções-chave, bindings de entrada/saída, props Verse) de devices por label
# Uso: python tools/show_devices.py "Label A" "Label B" ...
import json, os, re, sys, collections

sys.stdout.reconfigure(encoding='utf-8')
D = os.path.join(os.path.dirname(__file__), '..', '_Local', 'architecture')
J = lambda n: json.load(open(os.path.join(D, n), encoding='utf-8'))
A = {r['path']: r for r in J('actors.json')}
O = J('options.json')
B = {k: v for k, v in J('bindings_in.json').items() if isinstance(v, list)}
V = J('verse_props_final.json')
out = {}
for t, l in B.items():
    for s, e, f in l:
        out.setdefault(s, []).append((A.get(t, {}).get('label'), e, f))
# ConfiguredItems do inventory_manager: caminho do device -> ["collect <item>", "use <item>"]
INV = collections.defaultdict(list)
_inv = os.path.join(D, 'inventory_items.json')
if os.path.exists(_inv):
    for it in json.load(open(_inv, encoding='utf-8'))['items']:
        for f, verb in (('CollectTriggers', 'collect'), ('CollectButtons', 'collect'), ('UseTriggers', 'use'), ('UseButtons', 'use')):
            for p in it.get(f) or []:
                INV[p].append(f"{verb} item[{it['index']}] Id={it['Id']}")
lab = {}
for p, a in A.items():
    lab.setdefault(a['label'], []).append(p)
KEY = re.compile(r'Interaction Text|Interact Time|Times Can|Enabled at|Enabled on|Sequence$|Visible|Text$|Target Value|Duration|Item|Granted|Grant|Hide|Affect', re.I)
L = lambda p: A.get(p, {}).get('label', p[-20:] if isinstance(p, str) else p)

def refs(v):
    if isinstance(v, dict):
        if 'refPath' in v: return L(v['refPath'])
        if 'nested' in v: return refs(v['fields']) if isinstance(v['fields'], dict) else v['fields']
        return {k: refs(x) for k, x in v.items()}
    if isinstance(v, list): return [refs(x) for x in v]
    return v

for n in sys.argv[1:]:
    for p in lab.get(n, []) or [None]:
        if p is None:
            print('??', n); continue
        print(f"## {n} [{A[p]['class']}]")
        if p in V:
            print('   verse:', json.dumps(refs(V[p].get('props', {})), ensure_ascii=False)[:900])
        o = O.get(p)
        if isinstance(o, dict):
            print('   opts:', json.dumps({k: v for k, v in o.items() if KEY.search(k)}, ensure_ascii=False)[:400])
        if INV.get(p): print('   inv:', INV[p])
        print('   in :', [(L(s), e, f) for s, e, f in B.get(p, [])])
        print('   out:', out.get(p))

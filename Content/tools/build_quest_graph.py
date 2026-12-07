# Offline: builds per-quest backward device chains from the architecture dump.
# Input: _Local/architecture/{actors,bindings_in,verse_props_final,options}.json
# Output: _Local/architecture/quest_chains.txt, orphans.txt
import json, os, re, collections

D = os.path.join(os.path.dirname(__file__), '..', '_Local', 'architecture')
J = lambda n: json.load(open(os.path.join(D, n), encoding='utf-8'))
actors = {r['path']: r for r in J('actors.json')}
bind_in = {k: v for k, v in J('bindings_in.json').items() if isinstance(v, list)}
verse = J('verse_props_final.json')
opts = J('options.json')

labels = collections.Counter(a['label'] for a in actors.values())
def L(p):
    a = actors.get(p)
    if not a: return '?' + p.split('.')[-1][-12:]
    lab = a['label']
    return lab if labels[lab] == 1 else f"{lab}#{p[-4:]}"
def C(p):
    a = actors.get(p, {})
    c = a.get('class', '?')
    return re.sub(r'^(Device_|BP_Device_|Creative_Device_)|(_V2)?(_Placed)?_C$|_UEFN', '', c)

# outgoing index
bind_out = collections.defaultdict(list)
for tgt, lst in bind_in.items():
    for src, ev, fn in lst:
        bind_out[src].append((tgt, ev, fn))

# verse refs: device -> [(verse device, field)]
vref = collections.defaultdict(list)
def walk(v, field, owner):
    if isinstance(v, dict):
        if 'refPath' in v and isinstance(v['refPath'], str) and v['refPath'] in actors:
            vref[v['refPath']].append((owner, field)); return
        for k, x in v.items():
            walk(x, field if k in ('fields', 'nested') else (field + '.' + k if field else k), owner)
    elif isinstance(v, list):
        for i, x in enumerate(v): walk(x, f"{field}[{i}]", owner)
for vp, e in verse.items():
    walk(e.get('props', {}), '', vp)

KEY = re.compile(r'enabled|target|visible|activat|interact time|times can|team|start|delay|duration|value|loop|mode|zone|trigger', re.I)
SKIP = re.compile(r'color|sound|vfx|icon|class|message text|description', re.I)
def O(p):
    o = opts.get(p)
    if not isinstance(o, dict): return ''
    kv = [f"{k}={v}" for k, v in o.items() if KEY.search(k) and not SKIP.search(k)][:7]
    return ' {' + '; '.join(kv) + '}' if kv else ''

trackers = set(p for p, a in actors.items() if 'Tracker' in a['class'])
qh = next(e for e in verse.values() if e['label'] == 'quest hud device')['props']
main = [t['refPath'] for t in qh['questTrackers'] if t.get('refPath') in actors]
side = [t['refPath'] for t in qh['sideQuestTrackers'] if t.get('refPath') in actors]
texts = qh['questTexts']; stexts = qh['sideQuestTexts']

seen_any = set()
def back(p, depth, visited, out, indent):
    seen_any.add(p)
    for src, ev, fn in bind_in.get(p, []):
        tag = ''
        if src in trackers: tag = '  <<TRACKER>>'
        out.append(f"{'  '*indent}<- {L(src)} [{C(src)}] {ev} -> {fn}{tag}")
        if src in trackers or src in visited or depth >= 7:
            if src in visited and src not in trackers: out[-1] += '  (seen)'
            continue
        visited.add(src)
        out.append(f"{'  '*indent}   {O(src).strip()}") if O(src) else None
        for vd, f in vref.get(src, []):
            out.append(f"{'  '*indent}   ~ verse {L(vd)}.{f}")
        back(src, depth + 1, visited, out, indent + 1)
    for vd, f in vref.get(p, []) if indent == 1 else []:
        out.append(f"{'  '*indent}~ verse {L(vd)}.{f}")

lines = []
def quest(i, t, txt, kind):
    lines.append(f"\n=== {kind}{i}: {L(t)} — \"{txt}\"{O(t)}")
    out = []; back(t, 0, {t}, out, 1); lines.extend(out)
    for tgt, ev, fn in bind_out.get(t, []):
        lines.append(f"  -> {ev} -> {L(tgt)} [{C(tgt)}].{fn}")
        seen_any.add(tgt)
for i, t in enumerate(main): quest(i, t, texts[i] if i < len(texts) else '', 'M')
for i, t in enumerate(side): quest(i + 1, t, stexts[i] if i < len(stexts) else '', 'S')
open(os.path.join(D, 'quest_chains.txt'), 'w', encoding='utf-8').write('\n'.join(lines))

# devices not reached by any chain
dev = [p for p, a in actors.items() if a['class'].startswith(('Device_', 'VerseDevice', 'BP_Device', 'Creative_Device'))
       and 'PointLight' not in a['class']]
orph = collections.defaultdict(list)
for p in dev:
    if p in seen_any: continue
    nb = len(bind_in.get(p, [])) + len(bind_out.get(p, []))
    orph[C(p)].append(f"{L(p)} (binds={nb}, verse={','.join(L(v) for v, _ in vref.get(p, []))[:80]})")
with open(os.path.join(D, 'orphans.txt'), 'w', encoding='utf-8') as f:
    for c, l in sorted(orph.items()):
        f.write(f"\n## {c} ({len(l)})\n" + '\n'.join('  ' + x for x in sorted(l)))
print(len(main), len(side), 'lines', len(lines), 'orphans', sum(len(v) for v in orph.values()))

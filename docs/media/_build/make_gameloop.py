#!/usr/bin/env python3
"""Gera os SVGs animados do game loop (PT/EN, tema escuro/claro).

Cada SVG é autocontido (CSS + SMIL, sem scripts), então o GitHub os anima
dentro de <img>. O ponto percorre o ciclo e acende a etapa em que está.

Uso (a partir da raiz do repositório):
    python docs/media/_build/make_gameloop.py
Saída: docs/media/gameloop-{pt,en}-{dark,light}.svg
"""
import math
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent

W, H = 1200, 500
R = 110                      # raio das pontas do circuito
X0, X1 = 250, 950            # trecho reto (esquerda, direita)
YT, YB = 130, 350            # linha de cima e de baixo
NODE_R = 27
NODE_X = [330, 600, 870]     # etapas na linha de cima (1,2,3) e de baixo (4,5,6 ao contrário)

DWELL = 1.7                  # segundos parado em cada etapa
SPEED = 170.0                # px/s entre etapas

THEMES = {
    "dark": dict(
        title="#f4ecee", sub="#c6bbbf", track="#5d3f44", node="#1b0c0e",
        red="#fe171d", num="#f4ecee", num_on="#ffffff", dot_stroke="#f4ecee",
        box="#1b0c0e", box_text="#f4ecee", box_sub="#c6bbbf",
    ),
    "light": dict(
        title="#2a1316", sub="#5c4a4e", track="#cdb9bd", node="#ffffff",
        red="#c9141a", num="#2a1316", num_on="#ffffff", dot_stroke="#2a1316",
        box="#fff5f5", box_text="#2a1316", box_sub="#5c4a4e",
    ),
}

TEXT = {
    "pt": dict(
        title="Game loop de Nictheroy By Night",
        desc="Ciclo do jogo: entender o contexto, receber a missão, ir atrás do objetivo, "
             "resolver puzzles, fugir dos inimigos e concluir a missão. Se os inimigos "
             "pegam o time, ele volta ao checkpoint e tenta de novo.",
        steps=[
            ("Entender o contexto", ["cutscenes e falas dos", "personagens mostram o que houve"]),
            ("Nova missão", ["ela aparece no HUD", "com o próximo objetivo"]),
            ("Ir atrás do objetivo", ["coletar um item, avançar", "ou interagir com algo"]),
            ("Resolver puzzles", ["terminais, cofres, teclados", "numéricos e minigames"]),
            ("Fugir dos inimigos", ["guardas e vampiros;", "a tocha atordoa"]),
            ("Concluir a missão", ["o HUD atualiza e", "a história avança"]),
        ],
        box=("Pego pelo inimigo", ["volta ao checkpoint com os itens", "e a missão de antes"]),
        retry="tenta de novo",
    ),
    "en": dict(
        title="Nictheroy By Night game loop",
        desc="Game loop: understand the context, get the mission, chase the goal, solve "
             "puzzles, escape the enemies and complete the mission. If enemies catch the "
             "team, it returns to the checkpoint and tries again.",
        steps=[
            ("Understand the context", ["cutscenes and character", "lines show what happened"]),
            ("New mission", ["it shows up on the HUD", "with the next goal"]),
            ("Chase the goal", ["collect an item, move on", "or interact with something"]),
            ("Solve puzzles", ["terminals, safes, keypads", "and minigames"]),
            ("Escape the enemies", ["guards and vampires;", "the torch stuns them"]),
            ("Complete the mission", ["the HUD updates and", "the story moves on"]),
        ],
        box=("Caught by an enemy", ["back to the checkpoint with", "the earlier items and mission"]),
        retry="try again",
    ),
}


def node_positions():
    xs = NODE_X
    return [(xs[0], YT), (xs[1], YT), (xs[2], YT), (xs[2], YB), (xs[1], YB), (xs[0], YB)]


def track_path():
    """Circuito horizontal fechado, sentido horário, começando na etapa 1."""
    x_start = NODE_X[0]
    return (
        f"M{x_start} {YT} L{X1} {YT} "
        f"A{R} {R} 0 0 1 {X1} {YB} L{X0} {YB} "
        f"A{R} {R} 0 0 1 {X0} {YT} Z"
    )


def node_distances():
    """Distância percorrida (px) até cada etapa e comprimento total."""
    straight_top = X1 - NODE_X[0]
    half_turn = math.pi * R
    d = [0.0]
    d.append(NODE_X[1] - NODE_X[0])
    d.append(NODE_X[2] - NODE_X[0])
    d.append(straight_top + half_turn + (X1 - NODE_X[2]))      # etapa 4
    d.append(d[3] + (NODE_X[2] - NODE_X[1]))                    # etapa 5
    d.append(d[3] + (NODE_X[2] - NODE_X[0]))                    # etapa 6
    total = 2 * (X1 - X0) + 2 * half_turn
    # o trecho inicial até a etapa 1 já está contado: começa em NODE_X[0]
    total_from_start = total
    return d, total_from_start


def timeline():
    d, total = node_distances()
    keypoints, keytimes, windows = [0.0], [0.0], []
    t = 0.0
    pos = 0.0
    seq = d + [total]
    for i in range(6):
        # parada na etapa i
        windows.append((t, t + DWELL))
        t += DWELL
        keypoints.append(pos / total)
        keytimes.append(t)
        # viagem até a próxima etapa (ou de volta à 1)
        nxt = seq[i + 1]
        t += (nxt - pos) / SPEED
        pos = nxt
        keypoints.append(pos / total)
        keytimes.append(t)
    return keypoints, [k / t for k in keytimes], windows, t


def build(lang, theme):
    c, tx = THEMES[theme], TEXT[lang]
    kp, kt, windows, T = timeline()
    nodes = node_positions()
    path = track_path()

    css = [
        "text{font-family:-apple-system,BlinkMacSystemFont,'Segoe UI','Noto Sans',Helvetica,Arial,sans-serif;text-anchor:middle}",
        f".t{{font-size:22px;font-weight:700;fill:{c['title']}}}",
        f".s{{font-size:15px;fill:{c['sub']}}}",
        f".n{{font-size:20px;font-weight:700;fill:{c['num']}}}",
        f".bt{{font-size:19px;font-weight:700;fill:{c['box_text']}}}",
        f".bs{{font-size:14px;fill:{c['box_sub']}}}",
        f".rt{{font-size:15px;font-style:italic;text-anchor:start;fill:{c['red']}}}",
        ".track{stroke-dasharray:3 10;animation:march 1.6s linear infinite}",
        ".retry{stroke-dasharray:6 7;animation:march 1.2s linear infinite}",
        "@keyframes march{to{stroke-dashoffset:-13}}",
    ]
    for i, (a, b) in enumerate(windows, start=1):
        pa, pb = a / T * 100, b / T * 100
        fade = 0.9
        frames = []
        if pa > 0:
            frames.append(f"0%,{max(pa - fade, 0):.2f}%{{fill:{c['node']}}}")
            frames.append(f"{pa:.2f}%,{pb:.2f}%{{fill:{c['red']}}}")
        else:
            frames.append(f"0%,{pb:.2f}%{{fill:{c['red']}}}")
        frames.append(f"{min(pb + fade, 100):.2f}%,100%{{fill:{c['node']}}}")
        css.append(f"@keyframes on{i}{{{''.join(frames)}}}")
        css.append(f".c{i}{{fill:{c['node']};animation:on{i} {T:.2f}s linear infinite}}")
        # número acende junto com o círculo
        nframes = []
        if pa > 0:
            nframes.append(f"0%,{max(pa - fade, 0):.2f}%{{fill:{c['num']}}}")
            nframes.append(f"{pa:.2f}%,{pb:.2f}%{{fill:{c['num_on']}}}")
        else:
            nframes.append(f"0%,{pb:.2f}%{{fill:{c['num_on']}}}")
        nframes.append(f"{min(pb + fade, 100):.2f}%,100%{{fill:{c['num']}}}")
        css.append(f"@keyframes nn{i}{{{''.join(nframes)}}}")
        css.append(f".m{i}{{animation:nn{i} {T:.2f}s linear infinite}}")
    css.append("@media (prefers-reduced-motion:reduce){.track,.retry,.c1,.c2,.c3,.c4,.c5,.c6,.m1,.m2,.m3,.m4,.m5,.m6{animation:none!important}}")

    out = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" role="img" aria-labelledby="ttl desc">',
        f'<title id="ttl">{tx["title"]}</title><desc id="desc">{tx["desc"]}</desc>',
        f"<style>{''.join(css)}</style>",
        "<defs>"
        f'<marker id="ar" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">'
        f'<path d="M0 0L10 5L0 10z" fill="{c["red"]}"/></marker></defs>',
        f'<path d="{path}" fill="none" stroke="{c["track"]}" stroke-width="3" stroke-linecap="round" class="track"/>',
    ]

    # desvio: pego pelo inimigo -> checkpoint -> tenta de novo
    bx, by, bw, bh = 600, 232, 290, 84
    box_title, box_lines = tx["box"]
    out.append(
        f'<line x1="600" y1="{YB - NODE_R - 4}" x2="600" y2="{by + bh // 2 + 6}" stroke="{c["red"]}" stroke-width="2.5" '
        f'stroke-linecap="round" class="retry" marker-end="url(#ar)"/>'
    )
    out.append(
        f'<rect x="{bx - bw // 2}" y="{by - bh // 2}" width="{bw}" height="{bh}" rx="14" fill="{c["box"]}" '
        f'stroke="{c["red"]}" stroke-width="2.5"/>'
    )
    out.append(f'<text x="{bx}" y="{by - 12}" class="bt">{box_title}</text>')
    out.append(f'<text x="{bx}" y="{by + 10}" class="bs">{box_lines[0]}</text>')
    out.append(f'<text x="{bx}" y="{by + 28}" class="bs">{box_lines[1]}</text>')
    out.append(
        f'<path d="M{bx + bw // 2} {by - 8} C 820 {by - 8}, 850 {YT + 62}, 866 {YT + NODE_R + 4}" fill="none" '
        f'stroke="{c["red"]}" stroke-width="2.5" stroke-linecap="round" class="retry" marker-end="url(#ar)"/>'
    )
    out.append(f'<text x="764" y="{by + 26}" class="rt">{tx["retry"]}</text>')

    # etapas
    for i, ((x, y), (title, lines)) in enumerate(zip(nodes, tx["steps"]), start=1):
        out.append(
            f'<circle cx="{x}" cy="{y}" r="{NODE_R}" class="c{i}" stroke="{c["red"]}" stroke-width="3"/>'
            f'<text x="{x}" y="{y + 7}" class="n m{i}">{i}</text>'
        )
        if y == YT:
            ty = y - NODE_R - 52
            out.append(f'<text x="{x}" y="{ty}" class="t">{title}</text>')
            out.append(f'<text x="{x}" y="{ty + 22}" class="s">{lines[0]}</text>')
            out.append(f'<text x="{x}" y="{ty + 40}" class="s">{lines[1]}</text>')
        else:
            ty = y + NODE_R + 34
            out.append(f'<text x="{x}" y="{ty}" class="t">{title}</text>')
            out.append(f'<text x="{x}" y="{ty + 22}" class="s">{lines[0]}</text>')
            out.append(f'<text x="{x}" y="{ty + 40}" class="s">{lines[1]}</text>')

    # ponto que percorre o ciclo (por cima das etapas)
    out.append(
        f'<circle r="8" fill="{c["red"]}" stroke="{c["dot_stroke"]}" stroke-width="2.5">'
        f'<animateMotion dur="{T:.2f}s" repeatCount="indefinite" path="{path}" calcMode="linear" '
        f'keyPoints="{";".join(f"{k:.5f}" for k in kp)}" keyTimes="{";".join(f"{k:.5f}" for k in kt)}"/></circle>'
    )
    out.append("</svg>")
    return "\n".join(out)


def main():
    for lang in TEXT:
        for theme in THEMES:
            p = OUT / f"gameloop-{lang}-{theme}.svg"
            p.write_text(build(lang, theme), encoding="utf-8")
            print(p.relative_to(OUT.parent.parent), p.stat().st_size, "bytes")


if __name__ == "__main__":
    main()

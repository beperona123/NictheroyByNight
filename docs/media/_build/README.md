# Como a mídia do README é gerada

Tudo em `docs/media/` sai de scripts reproduzíveis. Nenhum arquivo do UEFN (`.uasset`) é usado ou versionado: a mídia vem do trailer público da ilha (`2241-1219-7937`) e da key art oficial.

| Arquivo | Origem | Script |
| --- | --- | --- |
| `banner.jpg` (1200×340) | Key art da ilha + `logo-nictheroy.png` reposicionado à direita, na altura dos olhos do monstro | `make_banner.py` |
| `01-…jpg` a `04-…jpg` (1280×704) | Frames do trailer (720p, o máximo que o stream oferece) | `extract_media.py` |
| `gameplay-mac.gif` (560 px, 10 fps, ~2 MB) | Trecho de 5 s do trailer (63,3 s a 68,3 s) | `extract_media.py` |
| `gameloop-pt-dark.svg`, `gameloop-pt-light.svg`, `gameloop-en-dark.svg`, `gameloop-en-light.svg` (~6 KB cada) | Game loop animado (CSS + SMIL, sem scripts); o README escolhe escuro ou claro por `prefers-color-scheme` | `make_gameloop.py` |
| `_build/palette.json` | Cores extraídas do banner, usadas nos badges do README | `make_banner.py` |
| `logo-nictheroy.svg` / `.png` | Logotipo do grupo recolorido no padrão da arte oficial (branco e vermelho `#fe171d`), com margem no `viewBox` | ver abaixo |

## Gerar de novo

Requisitos: Python 3 com Pillow e `ffmpeg` no `PATH`. Rode a partir da raiz do repositório.

```bash
# banner (baixa a key art sozinho)
python docs/media/_build/make_banner.py

# game loop animado (SVG, sem dependências)
python docs/media/_build/make_gameloop.py

# prints e GIF; o trailer é um stream HLS público, o ffmpeg lê direto
python docs/media/_build/extract_media.py --trailer https://cdn-0001.qstv.on.epicgames.com/iMEYROlPaumlfycwlG/variant_1.m3u8
```

## Cuidados

- **Overlay do cliente:** todo frame do trailer traz, no canto superior esquerdo, o nome do jogador e um ID de sessão. As 16 primeiras linhas de cada captura são cortadas (`CROP_TOP` em `extract_media.py`) para esse texto não ser publicado.
- **Sem frames repetidos:** os 4 prints, o GIF e o banner usam momentos diferentes (o banner vem da key art, não do trailer).
- **Orçamento de peso:** prints até ~250 KB; GIF até ~2,5 MB; pasta inteira abaixo de 5 MB.

## Logotipo

O vetor original (`Logo Nitcheroy v2.svg`) vem do material do grupo Nictheroy By Night, com "Nictheroy" e "NIGHT" em preto e só o "BY" em vermelho. Para ficar igual à arte oficial, cada caminho recebeu `fill` explícito: os caminhos 0, 1, 2 e 6 (a palavra "NIGHT") e os que já eram vermelhos ficam `#fe171d`; os demais ficam `#fefffb`. O PNG foi renderizado em 1200 px de largura, com fundo transparente, a partir do SVG recolorido (por exemplo com `resvg`).

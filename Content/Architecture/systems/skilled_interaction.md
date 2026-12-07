# Sistema · Skilled Interaction (minigames)
Referência que funciona no controle: **`SI_M39_HackServerTerminal`**, com *Interaction Type NORMAL* (apertar na hora certa) e *UI CIRCULAR*. **Não use CHARGE AND RELEASE**: no controle o círculo não enche.

| SI | Quest | Padrão | Dificuldade |
|---|---|---|---|
| `SI_M39_HackServerTerminal` | M41 | referência | 1 acerto, perfeito = sucesso instantâneo |
| `SI_M08_PowerGenerator` | M08 | servidor | 3 acertos, perfeito vale 2, 2 erros, acelera e encolhe 10 |
| `SI_M38_SawWoodBarricade` | M40 | servidor | 2 acertos, perfeito vale 2, 2 erros, acelera 10 |
| `SI_M43_SyncRadioTransmitter` | M43 | servidor | 1 acerto, sincroniza o transmissor de rádio |
| `SI_M06_SiphonFuel` | M06 | NORMAL / BAR | 4 acertos, 2 erros, 60 s |

Para criar uma SI nova, copie as opções do `SI_M39_HackServerTerminal` (`_Local/architecture/si_options.json`) e ajuste só a dificuldade. A fiação do botão está no AGENTS.md ("One-Shot Interactions").

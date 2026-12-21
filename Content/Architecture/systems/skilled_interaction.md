# Sistema · Skilled Interaction (minigames)
Referência que funciona no controle: **`SI_M39_HackServerTerminal`**, com *Interaction Type NORMAL* (apertar na hora certa) e *UI CIRCULAR*. **Não use CHARGE AND RELEASE**: no controle o círculo não enche.

| SI | Quest | Padrão | Dificuldade |
|---|---|---|---|
| `SI_M39_HackServerTerminal` | M43 | referência | 1 acerto, perfeito = sucesso instantâneo |
| `SI_M08_PowerGenerator` | M08 | servidor | 3 acertos, perfeito vale 2, 2 erros, acelera e encolhe 10 |
| `SI_M38_SawWoodBarricade` | M42 | servidor | 2 acertos, perfeito vale 2, 2 erros, acelera 10 |
| `SI_M43_SyncRadioTransmitter` | M45 | servidor | 1 acerto, sincroniza o transmissor de rádio |
| `SI_M06_SiphonFuel` | M06 | NORMAL / BAR | 4 acertos, 2 erros, 60 s |

Para criar uma SI nova, duplique o `SI_M39_HackServerTerminal` no Outliner e ajuste só a dificuldade. O botão que abre a SI não se desliga ao ser apertado, porque o jogador pode sair da SI. Ele é desligado no `OnInteractStarted` da SI, religado no `OnInteractFail`/`OnInteractInterrupted`, e botão e SI são desligados no `OnInteractSuccess`.

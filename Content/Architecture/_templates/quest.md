# M<NN> · "<texto exato do HUD>"
Tracker: `Tracker - Mission<N>` · QuestTrackers[<N>] (· Counter: `<trigger em UpdateQuestCounterTrigger[N]>`)
Prev: [M<NN-1>_<slug>](M<NN-1>_<slug>.md) · Next: [M<NN+1>_<slug>](M<NN+1>_<slug>.md)

**Como conclui:** `<Label exato>`.<Evento> → `Tracker - Mission<N>`.Complete

**Passos do jogador:** 1. … 2. …

| # | Device (label exato) | Papel (evento → alvo.ação) |
|---|---|---|
| 1 | `<anterior>` When Complete → `<botão>`.Enable | o que libera o início |

**Como os itens somem:** Prop Manipulator `<label>` / CSD `<label>` / Verse. Use "não há item" quando for o caso.
**Ao concluir:** `Tracker - Mission<N+1>`.Assign to All · …
**Scripts:** [<stem>](../scripts/<stem>.md), só quando houver Verse envolvido.
⚠ Riscos / dúvidas abertas.

# cross_ritual_device.verse
Classe: `cross_ritual_device` · Instância: `—`
Usado em: M52, M53

## Faz
- `GrimoireButtonCell` / `GrimoireButtonAltar` → `GrimoireQuestTrigger` (M52).
- Cinco cruzes (`Cross1_Button`…`Cross5_Button` + props): cada interação gira a cruz e toca `TurnSound`. O progresso vai no `ProgressTracker` (o device faz `AssignToAll` nele na primeira atualização, para funcionar mesmo se a M52 for pulada) via `SetValue(certas)`, com `CounterUpdateTrigger` (= `Trig_M53_UpdateCounterHUD`).
- Resolvido: toca `SolvedSound` e dispara `SolvedTrigger`, que leva o `Ending Villain Chase Manager` a StopRitualChase. A `CSD RitualComplete` é tocada **só** pelo ritual_chase_manager.
- **Reset (`ResetCrosses`, chamado no game over pelo `Ending Villain Chase Manager`):** se ainda não resolvido, teleporta cada cruz de volta ao transform inicial (`*_InitialPosition` sobre a rotação do editor), recoloca `ProgressTracker` na contagem real de cruzes corretas e dispara `CounterUpdateTrigger`. Botões voltam habilitados se o puzzle já estava liberado. Giro em andamento durante o reset é descartado.

# M08 · "Power up the generator"
Tracker: `Tracker_M08_PowerUpGenerator` · QuestTrackers[8]
Prev: [M07_transfer_fuel_generator](M07_transfer_fuel_generator.md) · Next: [M09_open_garage_door](M09_open_garage_door.md)

**Como conclui:** `SI_M08_PowerGenerator.OnInteractSuccess → Tracker_M08_PowerUpGenerator.Complete`.

**Passos do jogador:** depois da cutscene do abastecimento, "Turn Generator On ⚡" (1 s) → minigame "⚡ Turn On Generator": **apertar na hora certa** (NORMAL/CIRCULAR, no padrão do `SI_M39_HackServerTerminal`), 3 acertos (o perfeito vale 2), até 2 erros, ponteiro acelera e zona encolhe 10 a cada acerto, sem limite de tempo.

| # | Device | Papel |
|---|---|---|
| 1 | `CSD FillGenerator` OnStopped → `Btn_M08_TurnGeneratorOn.Enable` | O botão só aparece depois da cutscene da M7. |
| 2 | `Btn_M08_TurnGeneratorOn` — On Interact | `SI_M08_PowerGenerator.BeginInteractionForInstigator` · `Accolades_Sys_XPRewards.Award`. |
| 3 | `SI_M08_PowerGenerator` (padrão SI) | **Started/Fail/Interrupted** → desliga/religa o botão · **Success** → **completa M8**, desliga botão e SI, `Audio_SFX_GeneratorRunning.Play`, liga `Light_M08_GarageCeiling1`, `Light_M08_GarageCeiling2`, `Light_M08_GarageCeiling3` e `Light_M08_GarageDeskLamp`, `Accolades_Sys_XPRewards.Award`. |

**Como os itens somem:** não há item. As luzes da garagem, desligadas no Round Start, acendem aqui.
**Ao concluir:** `Tracker_M09_OpenPoweredGarageDoor.Assign to All` · `Btn_M09_OpenGarageDoorPowered.Enable`.

SI no padrão do `SI_M39_HackServerTerminal` (funciona no controle).


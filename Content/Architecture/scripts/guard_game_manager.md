# guard_game_manager.verse
Classe: `guard_game_manager` · Instância: `—`
Usado em: M46–M51, systems/checkpoints_guards

## Faz
- Um por mapa: áreas (`Areas`), esconderijos (`HidingProps`; o guarda não vê quem está escondido), troca de música e game over.
- A `Audio_BGM_ChaseMusic` para 3 s depois que nenhum guarda está perseguindo. Depois volta a `Audio_BGM_AmbienceMusic`.
- Esconde o HUD na perseguição (`Trig_Sys_EnterCutsceneHideHUD` / `Trig_Sys_ExitCutsceneShowHUD`) e suprime a tocha e as UIs (`TorchManager`, `Coordinator`).

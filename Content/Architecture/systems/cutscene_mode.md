# Sistema · Cutscenes e modo cutscene
Scripts: [global_cutscene_manager](../scripts/global_cutscene_manager.md) · [modal_ui_coordinator](../scripts/modal_ui_coordinator.md) · [cinematic_message_manager](../scripts/cinematic_message_manager.md)

- **Padrão:** quem dispara toca `Trig_Sys_EnterCutsceneHideHUD` + `CSD <x>`.Play. O `OnStopped` da CSD toca `Trig_Sys_ExitCutsceneShowHUD` e conclui ou libera o próximo passo.
- As animações "no mundo" (abastecer, macaco, cabana) **não** escondem o HUD.
- `Trig_Sys_EnterCutsceneHideHUD` / `Trig_Sys_ExitCutsceneShowHUD` são o modo cutscene global. Quem escuta: `Verse_Sys_QuestHUDManager` (esconde o HUD de missões), `modal_ui_coordinator` (esconde o inventário via `SuppressForModal`, esconde a barra da tocha e trava os inputs) e `Verse_Dev_GlobalCutsceneSkipManager` (habilita o botão de pular).
- **Visibilidade de CSD em multiplayer:** uma CSD *Instigator Only* tocada em loop com `Play(agente)` só aparece para 1 jogador. Para todos verem, use **Everyone + `Play()`**. Quando a CSD precisa de instigador (ex.: o susto da loja), use Everyone + `Play(jogador)` para cada um.
- Os nomes seguem o par `CSD <Nome>` (device) / `LS_<Nome>` (Level Sequence).

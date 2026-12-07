# modal_ui_coordinator.verse
Classe: `modal_ui_coordinator` · Instância: `—`
Usado em: systems/cutscene_mode

## Faz
- Garante **uma UI modal por jogador** (terminal, documento, pinpad, cofre, crafting, loja).
- Enquanto houver UI modal ou cutscene, esconde o inventário, o quest HUD e a barra da tocha, e trava os inputs (inventário, loja, tocha).
- No susto (`BeginScareForAll`), fecha tudo à força.
## Refs
`InventoryManager` → `Verse_Sys_InventoryManager` · `QuestHud` → `Verse_Sys_QuestHUDManager` · `TorchManager` → `Verse_Sys_TorchManager` · `StoreDevice` → `VBucksShop Device` · `CutsceneStart/EndTrigger` → `Trig_Sys_EnterCutsceneHideHUD` / `Trig_Sys_ExitCutsceneShowHUD`. `FlashlightManager` fica vazio (legado).
## Chamado por (campo `Coordinator`)
document_inspector_Device · pinpad_device · safe_dial_lock_device · security_terminal_device · guard_game_manager · ritual_chase_manager

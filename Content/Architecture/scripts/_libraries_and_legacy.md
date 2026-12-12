# Bibliotecas, legado e sem instância
Nenhum destes tem cartão próprio.

| Arquivo | Situação |
|---|---|
| `npc_safety.verse` | Biblioteca: `npc_fall_tracker`, recuperação de quedas; npc_motion_tracker detecta movimento confinado; RunNpcRouteTest executa provas de rota sem recuperação. Usada por guard_device e pelos behaviors. |
| `nbn_ui_buttons.verse` | Biblioteca: botões de UI. |
| `dog_behavior.verse`, `vampire_behavior.verse`, `guard_npc_behavior.verse`, `ritual_vampire_behavior.verse` | `npc_behavior` dos spawners (cachorros da M12 são só ambientação). |
| `radio_audio_manager.verse` | Só os tipos `audio_entry` / `subtitle_entry` são usados. A classe de device não tem instância. |
| `folder_access.verse` | Utilitário. |
| `flashlight_manager_device.verse` | **Legado**: foi o protótipo da tocha (o jogo começou com lanterna e depois passou para a tocha do `torch_manager`, que seguiu o mesmo padrão). Fica porque o `modal_ui_coordinator` o referencia (campo `FlashlightManager` e 2 chamadas) e o mapa guarda uma instância embutida nele. Para remover: editar o coordenador, apagar a instância e compilar no UEFN. |

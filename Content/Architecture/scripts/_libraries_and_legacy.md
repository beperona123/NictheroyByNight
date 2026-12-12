# Bibliotecas, legado e sem instância
Nenhum destes tem cartão próprio.

| Arquivo | Situação |
|---|---|
| `npc_safety.verse` | Biblioteca: `npc_fall_tracker`, recuperação de quedas; npc_motion_tracker detecta movimento confinado; RunNpcRouteTest executa provas de rota sem recuperação. Usada por guard_device e pelos behaviors. |
| `nbn_ui_buttons.verse` | Biblioteca: botões de UI. |
| `dog_behavior.verse`, `vampire_behavior.verse`, `guard_npc_behavior.verse`, `ritual_vampire_behavior.verse` | `npc_behavior` dos spawners (cachorros da M12 são só ambientação). |
| `radio_audio_manager.verse` | Só os tipos `audio_entry` / `subtitle_entry` são usados. A classe de device não tem instância. |
| `folder_access.verse` | Utilitário. |
| `flashlight_manager_device.verse` | **Legado** (o jogo não tem lanterna). Sem instância; o arquivo fica porque o `modal_ui_coordinator` referencia o tipo. |
| `inspection_manager.verse` (`inspectItem`) | **Fora de uso**: todos os itens são coletados direto (botão + Prop Manipulator). Sem instância. O arquivo fica. |

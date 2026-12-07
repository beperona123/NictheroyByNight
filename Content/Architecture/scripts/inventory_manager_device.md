# inventory_manager_device.verse
Classe: `inventory_manager_device` · Instância: `Verse_Sys_InventoryManager`
Usado em: quase todas as quests com item

## Faz
- Inventário **compartilhado pelo time**, com 25 slots em `ConfiguredItems` (19 itens + 5 "Fallback" vazios).
- Cada item tem `CollectButtons`/`CollectTriggers` e `UseButtons`/`UseTriggers`. Triggers **sem instigador são ignorados**. `UseItem` remove a **pilha inteira**.
- O input `Input_Sys_ToggleInventory` abre o inventário. Tem Snapshot/Restore para checkpoints, usados pelo guard_area_device.
- Os ícones vêm de `ItemTextures`, indexado pela **posição** em `ConfiguredItems`, não pelo `Id`.
- Mapa item → botões em `_Local/architecture/inventory_summary.txt`, ou rode `python tools/show_devices.py "<label>"`.
## Usado por
crafting_station_device · radio_puzzle_manager · guard_game_manager · guard_area_device

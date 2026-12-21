# crafting_station_device.verse
Classe: `crafting_station_device` · Instância: `Verse_M34_CraftingStationVineElixir`
Usado em: M38 (elixir), M49 (portão)

## Faz
- No `CraftButton`: se o inventário tem os ingredientes, consome-os e dispara `SuccessTriggers` **uma vez** (`HasCrafted`).
## Expõe
`ResetCraft()`: chamado pelo guard_area_device no reset do MAC.

# crafting_station_device.verse
Classe: `crafting_station_device` · Instância: `Verse_M34_CraftingStationVineElixir`
Usado em: M34 (elixir), M43 (portão)

## Faz
- No `CraftButton`: se o inventário tem os ingredientes, consome-os e dispara `SuccessTriggers` **uma vez** (`HasCrafted`).
## Expõe
`ResetCraft()`: chamado pelo guard_area_device no reset do MAC.

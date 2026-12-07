# player_speed_manager_device.verse
Classe: `player_speed_manager_device` · Instância: `—`
Usado em: M23–M24, M45–M47, loja

## Faz
Fonte única da velocidade: os Movement Modulators não somam, o último ligado substitui os outros. A zona base (`City Base Mutator Zone` / `Pier Base Movement Mutator Zone`) dá 50%.

| Situação | Modulador | Velocidade |
|---|---|---|
| Normal, sem compra | nenhum | 0,5 |
| Normal, com compra | `ShopBoostSpeedModulator` 2.0 | 1,0 |
| Perseguição, sem compra | `RunQuestsSpeedModulator` 2.0 | 1,0 |
| Perseguição, com compra | `ChaseBoostSpeedModulator` 3.0 | 1,5 |
## Expõe
| Função | Chamada por |
|---|---|
| `SetChaseActive(bool)` | vampire_chase_manager, ritual_chase_manager |
| `GrantBoost` / `RevokeBoost` | vbucks_shop |

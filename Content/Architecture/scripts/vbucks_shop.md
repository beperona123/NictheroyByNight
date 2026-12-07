# vbucks_shop.verse
Classe: `MyTransactionsDevice` · Instância: `—`
Usado em: systems/shop_accolades_analytics

## Faz
- Abre pelo `StoreInput` (`Input_Sys_OpenVBucksShop`) ou pelo `StoreButton`.
- **Susto:** `ScareManager.PlayRandomScare()` (sem ScareManager, usa `ScareCinematic` tocado para cada jogador).
- **Velocidade permanente:** `SpeedManager.GrantBoost`.
- **Tochas** sagrada, incendiária e contenção (consumíveis): `TorchManager.Grant*Torch`.
- ⚠ Confirmar se as compras são reaplicadas quando o jogador volta à partida.
## Chama
scare_cinematic_manager · player_speed_manager_device · torch_manager

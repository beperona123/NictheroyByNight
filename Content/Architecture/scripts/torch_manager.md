# torch_manager.verse
Classe: `torch_manager_device` · Instância: `Verse_Sys_TorchManager`
Usado em: M00 + global

## Faz
- **M00:** o target de `Tracker_M00_LightTheWay` é o nº de jogadores (mín. 1), recalculado em PlayerAdded/Removed. Os pickups são `Btn_M00_PickUpTorch1`, `Btn_M00_PickUpTorch2`, `Btn_M00_PickUpTorch3`, `Btn_M00_PickUpTorch4` e os props `Torch1`, `Torch5`, `Torch6`, `Torch7`, escondidos via `Prop.Hide`. Cada jogador conta uma vez. Quando todos pegam, chama `Complete`.
- Cada jogador tem **uma** tocha. O input `Input_Sys_ToggleTorch` liga e desliga, e as luzes `torch`…`torch4` seguem o jogador. Ao morrer, a tocha apaga e o rastreio (`TrackPlayerLife`) espera o respawn e volta a seguir o jogador. Ele só termina quando o jogador sai da partida.
- **Combustível:** normal 180 s · contenção/sagrada 240 s · incendiária 180 s · better 300 s. Quando acaba, mostra `HUDMsg_Sys_TorchFuelDrained`.
- **Stun:** o inimigo dentro da luz fica atordoado (normal: 400 uu / 5 s), com cooldown de 4 s. Depois do stun, a tocha normal apaga e recarrega em 10 s. Toca `Audio_SFX_TorchStunScream1` ou `Audio_SFX_TorchStunScream2`. Ordem: a tocha brilha (`UndimLight`) por `StunFlashDuration` e volta ao dim/apaga; só então o inimigo entra em stasis e o grito toca (`DelayedTorchStun`). `CancelStun` durante o brilho cancela stun e grito.
- Tochas especiais (vendidas na loja): sagrada cura 3/s, incendiária causa 30/s de dano, contenção.
## Expõe
| Função | Chamada por |
|---|---|
| `GrantHolyTorch` / `GrantIncendiaryTorch` / `GrantContainmentTorch` | vbucks_shop |
| `SuppressForModal` / `RestoreAfterModal`, `Enable/DisableTorchInput` | modal_ui_coordinator, guard_game_manager, ritual_chase_manager (preserva o estado pré-câmera em `WasOnBeforeModal` e restaura a tocha acesa/apagada após cutscenes/câmeras) |
| `CancelStun` | vampire_chase_manager, ritual_chase_manager (ao despawnar o vilão) |
| `GrantNormalTorch`, `GrantBetterTorch`, `UpgradeToBetterTorch`, `HasTorchEquipped` | — |
## Chama
`Verse_Sys_QuestHUDManager`.RefreshMainQuest(0)

# M44 · "Head to the MAC"
Tracker: `Tracker_M44_HeadToMAC` · QuestTrackers[44]
Prev: [M43_sync_radio_transmitter](M43_sync_radio_transmitter.md) · Next: [M45_get_upstairs_gallery](M45_get_upstairs_gallery.md)

**Como conclui:** `Zone_M40_EnterMACTerritory.On Player Entering Zone → Tracker_M44_HeadToMAC.Complete`.

**Passos do jogador:** sair do prédio B2 pelas ruas de Niterói e ir até a entrada do MAC.

| # | Device | Papel |
|---|---|---|
| 1 | `Zone_M40_EnterMACTerritory` (*Enabled on Phase NONE*, começa desligada) | Ligada pela M43. Ao entrar: **completa M44** e se desliga. |
| 2 | **[V]** `Verse_M40_MACGuardAreaController` | Usa a mesma zona como `activationZone`: ativa a área dos guardas do MAC (M45+). |

**Como os itens somem:** não há item.
**Ao concluir:** `Tracker_M45_GetUpstairsToGallery.Assign to All`.

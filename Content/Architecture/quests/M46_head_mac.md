# M46 · "Head to the MAC"
Tracker: `Tracker_M46_HeadToMAC` · QuestTrackers[46]
Prev: [M45_sync_radio_transmitter](M45_sync_radio_transmitter.md) · Next: [M47_get_upstairs_gallery](M47_get_upstairs_gallery.md)

**Como conclui:** `Zone_M40_EnterMACTerritory.On Player Entering Zone → Tracker_M46_HeadToMAC.Complete`.

**Passos do jogador:** sair do prédio B2 pelas ruas de Niterói e ir até a entrada do MAC.

| # | Device | Papel |
|---|---|---|
| 1 | `Zone_M40_EnterMACTerritory` (*Enabled on Phase NONE*, começa desligada) | Ligada pela M45. Ao entrar: **completa M46** e se desliga. |
| 2 | **[V]** `Verse_M40_MACGuardAreaController` | Usa a mesma zona como `activationZone`: ativa a área dos guardas do MAC (M47+). |

**Como os itens somem:** não há item.
**Ao concluir:** `Tracker_M47_GetUpstairsToGallery.Assign to All`.

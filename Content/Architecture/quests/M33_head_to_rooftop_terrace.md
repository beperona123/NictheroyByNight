# M33 · "Head to the Rooftop Terrace"
Tracker: `Tracker_M33_HeadToRooftopTerrace` · QuestTrackers[33]
Prev: [M32_place_cursed_artifact](M32_place_cursed_artifact.md) · Next: [M34_search_recipe_create_substance](M34_search_recipe_create_substance.md)

**Como conclui:** `Btn_M33_ExamineToughVines.On Interact → Tracker_M33_HeadToRooftopTerrace.Complete`.
Interação no botão "Examine Vines" (0,5 s) na porta do terraço bloqueada pelas vinhas espessas → mensagem do HUD: *"This plant is strange... it looks really tough. I don't think I can get through here."*

**Passos do jogador:** subir as escadas liberadas pelo ritual até o terraço e examinar a porta bloqueada por vinhas espessas.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M33_ExamineToughVines` ("Examine Vines") — On Interact | **Completa M33** · `HUD Message Device VinesBlocked.Show`. |

**Ao concluir:** `Tracker_M34_FindWayToClearVines.Assign to All`.

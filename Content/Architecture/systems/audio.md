# Sistema · Áudio
Script: [ambience_audio_manager](../scripts/ambience_audio_manager.md)

- São 54 Audio Players. A `Audio_BGM_AmbienceMusic` (ambiente) e a `Audio_BGM_ChaseMusic` (perseguições) são trocadas pelos chase managers e pelo `guard game manager`.
- A `Audio_AMB_MuffledSea` (som do mar) para no Round Start e volta no fim da `CSD Intro`.
- Sons de interação são ligados por binding (`Audio_SFX_PickUpItem`, `Audio_SFX_SwitchOrButton` etc.).
- **Import de áudio é manual** (o MCP não importa áudio).

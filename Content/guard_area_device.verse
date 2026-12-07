using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }

# Uma área = checkpoint + guardas + o que volta ao estado do momento da ativação.
# Ativa quando um jogador entra na ActivationZone (ou no início, com ActivateOnBegin).
# O Checkpoint é só o ponto de respawn; todos são registrados nele na ativação.
guard_area_device := class(creative_device):

    @editable ActivationZone : mutator_zone_device = mutator_zone_device{}
    @editable Checkpoint : player_checkpoint_device = player_checkpoint_device{}
    @editable Guards : []guard_device = array{}
    @editable ActivateOnBegin : logic = false
    # Desligado: a área ativa (checkpoint, snapshot) mas os guardas não spawnam.
    @editable GuardsEnabled : logic = true
    # Quando disparado (ex: ao libertar o pai), despawna os guardas e eles não voltam mais.
    @editable StandDownTrigger : trigger_device = trigger_device{}

    # --- Reset no game over ---
    @editable ButtonsToReEnable : []button_device = array{}
    @editable PropsToShow : []prop_manipulator_device = array{}
    @editable PropsToHide : []prop_manipulator_device = array{}
    # CSDs com Keep State que mudaram o mundo nesta área. Validar o rewind na fase 4.
    @editable SequencesToRewind : []cinematic_sequence_device = array{}
    # Para qualquer outra coisa: bind direto no editor.
    @editable ResetTriggers : []trigger_device = array{}
    @editable ButtonsToDisable : []button_device = array{}
    @editable BarriersToReEnable : []barrier_device = array{}
    @editable CraftingStationsToReset : []crafting_station_device = array{}

    # --- Reset das quests ---
    # Trackers que podem ter avançado dentro da área: voltam a zero e saem de todos os jogadores.
    @editable TrackersToReset : []tracker_device = array{}
    # Quest principal que fica ativa após o reset (índice em quest_hud_device.QuestTrackers); -1 = não mexe.
    @editable RestoreMainQuestIndex : int = -1
    @editable QuestHud : ?quest_hud_device = false

    var Manager : ?guard_game_manager = false
    var AreaIndex : int = 0
    var Snapshot : ?inventory_snapshot = false
    var StoodDown : logic = false

    Init(InManager : guard_game_manager, Index : int):void =
        set Manager = option{InManager}
        set AreaIndex = Index
        for (Guard : Guards):
            Guard.Init(InManager)
        ActivationZone.AgentEntersEvent.Subscribe(OnZoneEntered)
        StandDownTrigger.TriggeredEvent.Subscribe(OnStandDown)

    OnStandDown(MaybeAgent : ?agent):void =
        set StoodDown = true
        for (Guard : Guards):
            Guard.Despawn()

    OnZoneEntered(Agent : agent):void =
        if (player[Agent], M := Manager?):
            ActivationZone.Disable()
            M.RequestActivateArea(AreaIndex)

    # Chamado pelo manager quando a área é ativada por qualquer caminho.
    OnActivated():void =
        ActivationZone.Disable()

    TakeSnapshot(Inventory : inventory_manager_device):void =
        set Snapshot = option{Inventory.CaptureSnapshot()}

    SpawnGuards():void =
        for (Guard : Guards):
            if (GuardsEnabled?, not StoodDown?):
                spawn{Guard.Activate()}
            else:
                Guard.Despawn()

    ResetArea(Inventory : inventory_manager_device):void =
        for (Guard : Guards):
            Guard.Despawn()
        if (S := Snapshot?):
            Inventory.RestoreSnapshot(S)
        for (Station : CraftingStationsToReset):
            Station.ResetCraft()
        for (Button : ButtonsToReEnable):
            Button.Enable()
        for (Button : ButtonsToDisable):
            Button.Disable()
        for (Barrier : BarriersToReEnable):
            Barrier.Enable()
        for (Prop : PropsToShow):
            Prop.ShowProps()
        for (Prop : PropsToHide):
            Prop.HideProps()
        for (Sequence : SequencesToRewind):
            Sequence.SetPlaybackFrame(0)
            Sequence.Stop()
        for (Trigger : ResetTriggers):
            Trigger.Trigger()
        RestoreQuests()

    RestoreQuests():void =
        Players := GetPlayspace().GetPlayers()
        for (Tracker : TrackersToReset, Player : Players):
            Tracker.Reset(Player)
            Tracker.Remove(Player)
        if (RestoreMainQuestIndex >= 0, QH := QuestHud?):
            if (Tracker := QH.QuestTrackers[RestoreMainQuestIndex]):
                Tracker.AssignToAll()
            QH.RestoreMainQuest(RestoreMainQuestIndex)

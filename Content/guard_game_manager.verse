using { /Fortnite.com/Characters }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Game }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/Diagnostics }

guard_hiding_handler := class:
    Manager : guard_game_manager
    Index : int

    OnHide(Player : player):void =
        Manager.SetHidden(Player, Index)

    OnUnhide(Player : player):void =
        Manager.ClearHidden(Player)

# 1 por mapa: áreas, esconderijos, música de perseguição e o fluxo de game over.
guard_game_manager := class(creative_device):

    @editable Areas : []guard_area_device = array{}
    @editable Inventory : inventory_manager_device = inventory_manager_device{}
    @editable HidingProps : []hiding_prop_device = array{}
    @editable ChaseMusic : audio_player_device = audio_player_device{}
    @editable AmbientMusic : audio_player_device = audio_player_device{}
    @editable HideHUDTrigger : trigger_device = trigger_device{}
    @editable ShowHUDTrigger : trigger_device = trigger_device{}
    @editable CheckpointUpOffset : float = 100.0
    @editable ChaseMusicGrace : float = 3.0
    @editable DebugLogs : logic = true
    # Tocha: guarda atordoado não persegue, não captura e não conta como travado.
    @editable TorchManager : torch_manager_device = torch_manager_device{}
    # Fecha qualquer UI aberta (inventário, documento, terminal...) antes do susto.
    @editable Coordinator : ?modal_ui_coordinator = false

    var ActiveAreaIndex : int = -1
    var GameOverRunning : logic = false
    var ChasingGuards : int = 0
    var ChaseMusicOn : logic = false
    var MusicToken : int = 0
    var HiddenPlayers : [player]int = map{}

    Log(Msg : string):void =
        if (DebugLogs?):
            Print("[GuardManager] {Msg}")

    OnBegin<override>()<suspends>:void =
        for (Index -> Area : Areas):
            Area.Init(Self, Index)
        for (Index -> Prop : HidingProps):
            Handler := guard_hiding_handler{Manager := Self, Index := Index}
            Prop.BeginPlayerHideEvent.Subscribe(Handler.OnHide)
            Prop.EndPlayerHideEvent.Subscribe(Handler.OnUnhide)
        GetPlayspace().PlayerAddedEvent().Subscribe(OnPlayerAdded)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerRemoved)
        ChaseMusic.Stop()
        AmbientMusic.Play()
        Log("pronto: {Areas.Length} área(s)")
        for (Index -> Area : Areas, Area.ActivateOnBegin?):
            RequestActivateArea(Index)

    # --- ÁREAS / CHECKPOINT ---

    RequestActivateArea(Index : int):void =
        if (Index > ActiveAreaIndex, not GameOverRunning?, Area := Areas[Index]):
            set ActiveAreaIndex = Index
            Area.OnActivated()
            for (Player : GetPlayspace().GetPlayers()):
                Area.Checkpoint.Register(Player)
            Area.TakeSnapshot(Inventory)
            Area.SpawnGuards()
            Log("área {Index} ativada")

    OnPlayerAdded(Player : player):void =
        if (Area := Areas[ActiveAreaIndex]):
            Area.Checkpoint.Register(Player)

    OnPlayerRemoved(Player : player):void =
        ClearHidden(Player)

    AllGuards()<transacts>:[]guard_device =
        var Result : []guard_device = array{}
        for (Area : Areas):
            set Result += Area.Guards
        return Result

    # --- ESCONDERIJOS ---

    SetHidden(Player : player, Index : int):void =
        if (set HiddenPlayers[Player] = Index) {}

    ClearHidden(Player : player):void =
        var NewMap : [player]int = map{}
        for (Key -> Value : HiddenPlayers, Key <> Player):
            if (set NewMap[Key] = Value) {}
        set HiddenPlayers = NewMap

    IsPlayerHidden(Player : player)<transacts><decides>:void =
        HiddenPlayers[Player]

    # --- TOCHA ---

    IsGuardStunned(GuardAgent : agent)<transacts><decides>:void =
        TorchManager.IsEnemyStunned[GuardAgent]

    CancelGuardStun(GuardAgent : agent):void =
        TorchManager.CancelStun(GuardAgent)

    EjectPlayer(Player : player):void =
        if (Index := HiddenPlayers[Player], Prop := HidingProps[Index]):
            Prop.EjectAllHiddenPlayers()

    # --- MÚSICA ---

    # A música de perseguição só para depois de ChaseMusicGrace s sem nenhum guarda perseguindo,
    # e não reinicia se uma perseguição recomeçar dentro desse tempo.
    ChaseStarted():void =
        set ChasingGuards += 1
        set MusicToken += 1
        if (not ChaseMusicOn?, not GameOverRunning?):
            set ChaseMusicOn = true
            AmbientMusic.Stop()
            ChaseMusic.Play()

    ChaseEnded():void =
        if (ChasingGuards > 0):
            set ChasingGuards -= 1
        if (ChasingGuards = 0, not GameOverRunning?):
            set MusicToken += 1
            Token := MusicToken
            spawn{StopChaseMusicLater(Token)}

    StopChaseMusicLater(Token : int)<suspends>:void =
        Sleep(ChaseMusicGrace)
        if (Token = MusicToken, ChasingGuards = 0, not GameOverRunning?):
            set ChaseMusicOn = false
            ChaseMusic.Stop()
            AmbientMusic.Play()

    # --- GAME OVER ---

    ReportCatch(Guard : guard_device):void =
        if (not GameOverRunning?):
            set GameOverRunning = true
            spawn{RunGameOver(Guard)}

    RunGameOver(Guard : guard_device)<suspends>:void =
        Log("GAME OVER ({Guard.GuardName})")
        for (G : AllGuards()):
            G.Freeze()
        set ChasingGuards = 0
        set MusicToken += 1
        set ChaseMusicOn = false
        ChaseMusic.Stop()

        if (C := Coordinator?):
            C.BeginScareForAll()
        for (Player : GetPlayspace().GetPlayers()):
            Inventory.LockInventoryFor(Player)
            if (Char := Player.GetFortCharacter[]):
                Char.PutInStasis(stasis_args{AllowTurning := false, AllowFalling := false, AllowEmotes := false})
                Char.Hide()
        HideHUDTrigger.Trigger()

        # Cutscene de susto (sem CSD ligado, só espera ScareDuration).
        # CSD em Visibility = Everyone: um único Play() toca para todos da sessão.
        # (Play(Agent) em loop com "Instigator Only" só aparecia para um jogador.)
        Guard.ScareSequence.Play()
        Finished := race:
            block:
                Guard.ScareSequence.StoppedEvent.Await()
                true
            block:
                Sleep(Guard.ScareDuration)
                false
        if (not Finished?):
            Guard.ScareSequence.Stop()

        var SpawnPos : vector3 = vector3{}
        var SpawnRot : rotation = IdentityRotation()
        var HasArea : logic = false
        if (Area := Areas[ActiveAreaIndex]):
            Area.ResetArea(Inventory)
            T := Area.Checkpoint.GetTransform()
            set SpawnPos = T.Translation + vector3{X := 0.0, Y := 0.0, Z := CheckpointUpOffset}
            set SpawnRot = T.Rotation
            set HasArea = true
        else:
            Log("ERRO: nenhuma área ativa; jogadores ficam onde estão")

        Sleep(0.2)
        for (Player : GetPlayspace().GetPlayers()):
            if (Char := Player.GetFortCharacter[]):
                if (HasArea?, Char.TeleportTo[SpawnPos, SpawnRot]) {}
                Char.Heal(999.0)
                Char.Show()
                Char.ReleaseFromStasis()
            Inventory.UnlockInventoryFor(Player)
        ShowHUDTrigger.Trigger()
        if (C := Coordinator?):
            C.EndScareForAll()
        AmbientMusic.Play()

        # Guardas já ativados voltam ao início das rotinas.
        for (Index -> Area : Areas, Index <= ActiveAreaIndex):
            Area.SpawnGuards()
        set GameOverRunning = false
        Log("reset concluído")

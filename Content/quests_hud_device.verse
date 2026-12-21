using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using {/Fortnite.com/Characters}
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/SpatialMath}
using { /Verse.org }
using{UserInterfaces}
main_tracker_handler := class:
    Device : quest_hud_device
    NextQuestIndex : int
    var Tracker : tracker_device
    var UpdateQuestCounterTrigger : ?trigger_device

    OnTrackerCompleted(Agent : agent):void=
        Print("[QUEST_LOG] [COMPLETED] QuestIndex={NextQuestIndex - 1} -> NextQuestIndex={NextQuestIndex}")
        Device.UpdateGlobalMainQuest(NextQuestIndex)

    OnTrackerUpdated(Agent : ?agent):void=
        CurrentValue := Tracker.GetValue()
        TargetValue := Tracker.GetTarget()
        Print("[QUEST_LOG] [UPDATED] QuestIndex={NextQuestIndex - 1} | Progress={CurrentValue}/{TargetValue}")
        if(CurrentValue < TargetValue):
            Device.UpdateGlobalMainQuest(NextQuestIndex - 1)

side_tracker_handler := class:
    Device : quest_hud_device
    NextQuestIndex : int
    var Tracker : tracker_device
    var UpdateQuestCounterTrigger : ?trigger_device

    OnTrackerCompleted(Agent : agent):void=
        Device.UpdateGlobalSideQuest(NextQuestIndex)

    OnTrackerUpdated(Agent : ?agent):void=
        CurrentValue := Tracker.GetValue()
        TargetValue := Tracker.GetTarget()
        if(CurrentValue < TargetValue):
            Device.UpdateGlobalSideQuest(NextQuestIndex - 1)

quest_hud := class:
    Player : player
    var RemoveHUD : logic = false
    var IsMainVisible : logic = false
    var IsSideVisible : logic = false
    # Estado do contador já aplicado no widget (false = ainda desconhecido)
    var MainCountShown : ?logic = false
    var SideCountShown : ?logic = false

    QuestsWidgetSlot : QuestsWidget = QuestsWidget{}

    InitializeHUD(InitialQuestText : string, InitialCount : int, TargetCount : int):void=
        if(PlayerUI := GetPlayerUI[Player]):
            PlayerUI.AddWidget(QuestsWidgetSlot, player_ui_slot{InputMode:=ui_input_mode.None})
            spawn{UpdateMainQuestText(InitialQuestText, InitialCount, TargetCount)}

    # Funções <suspends> são necessárias para o Sleep() dar tempo da UI registrar o 1.0 antes de zerar
    UpdateMainQuestText(QuestText : string, CurrentCount: int, TargetCount : int)<suspends>:void=
        set QuestsWidgetSlot.SetMainDescription = StringToMessage(QuestText)
        set QuestsWidgetSlot.CurrentMainCountVar = CurrentCount
        # O widget só mostra/esconde o contador quando TargetMainCountVar MUDA (>1 mostra, =1 esconde).
        # Se o estado desejado mudou, passa por 0 (nenhuma condição) para a condição certa sempre disparar.
        ShowCount : logic = if (TargetCount > 1) then true else false
        if (MainCountShown <> option{ShowCount}):
            set QuestsWidgetSlot.TargetMainCountVar = 0
            Sleep(0.0)
            set MainCountShown = option{ShowCount}
        set QuestsWidgetSlot.TargetMainCountVar = if (TargetCount > 1) then TargetCount else 1
        set QuestsWidgetSlot.SetMainCurrentCount = StringToMessage("{CurrentCount}")
        set QuestsWidgetSlot.SetMainTargetCount = StringToMessage("{TargetCount}")
        set QuestsWidgetSlot.ActivateMainChangeText = 1.0
        Sleep(0.1)
        set QuestsWidgetSlot.ActivateMainChangeText = 0.0

    ShowMainHUD()<suspends>:void=
        if (IsMainVisible = false):
            set QuestsWidgetSlot.ActivateMainShow = 1.0
            Sleep(0.1)
            set QuestsWidgetSlot.ActivateMainShow = 0.0
            set IsMainVisible = true

    HideMainHUD()<suspends>:void=
        if (IsMainVisible = true):
            set QuestsWidgetSlot.ActivateMainHide = 1.0
            Sleep(0.1)
            set QuestsWidgetSlot.ActivateMainHide = 0.0
            set IsMainVisible = false

    UpdateSideQuestText(QuestText : string, CurrentCount: int, TargetCount : int)<suspends>:void=
        set QuestsWidgetSlot.SetSideDescription = StringToMessage(QuestText)
        set QuestsWidgetSlot.CurrentSideCountVar = CurrentCount
        ShowCount : logic = if (TargetCount > 1) then true else false
        if (SideCountShown <> option{ShowCount}):
            set QuestsWidgetSlot.TargetSideCountVar = 0
            Sleep(0.0)
            set SideCountShown = option{ShowCount}
        set QuestsWidgetSlot.TargetSideCountVar = if (TargetCount > 1) then TargetCount else 1
        set QuestsWidgetSlot.SetSideCurrentCount = StringToMessage("{CurrentCount}")
        set QuestsWidgetSlot.SetSideTargetCount = StringToMessage("{TargetCount}")
        set QuestsWidgetSlot.ActivateSideChangeText = 1.0
        Sleep(0.1)
        set QuestsWidgetSlot.ActivateSideChangeText = 0.0

    ShowSideHUD()<suspends>:void=
        if (IsSideVisible = false):
            set QuestsWidgetSlot.ActivateSideShow = 1.0
            Sleep(0.1)
            set QuestsWidgetSlot.ActivateSideShow = 0.0
            set IsSideVisible = true

    HideSideHUD()<suspends>:void=
        if (IsSideVisible = true):
            set QuestsWidgetSlot.ActivateSideHide = 1.0
            Sleep(0.1)
            set QuestsWidgetSlot.ActivateSideHide = 0.0
            set IsSideVisible = false

    DestroyHUD():void=
        if(PlayerUI := GetPlayerUI[Player]):
            set RemoveHUD = true
            PlayerUI.RemoveWidget(QuestsWidgetSlot)


quest_hud_device := class(creative_device):

    @editable QuestTexts : []string = array{}
    @editable QuestTrackers : []tracker_device = array{}
    @editable UpdateQuestCounterTrigger : []trigger_device = array{}

    @editable SkipToQuestButton : button_device = button_device{}
    @editable QuestToSkipTo : int = 0;
    @editable TeleportLocationToSkipTo: SpatialMath.vector3  = SpatialMath.vector3{}
    @editable TorchManager : ?torch_manager_device = false
    # DIAGNÓSTICO (playtest automático pelo MCP): faz o mesmo que o SkipToQuestButton, sem apertar o botão
    @editable DiagAutoSkip : logic = false
    @editable DiagAutoSkipDelay : float = 5.0
    # Zero = usa TeleportLocationToSkipTo
    @editable DiagAutoSkipLocation : SpatialMath.vector3 = SpatialMath.vector3{Forward := 11731.0, Left := 199940.0, Up := 2970.0}

    # DIAGNÓSTICO / TESTE AUTOMATIZADO END-TO-END (Padrão: SEMPRE false)
    @editable DiagAutoTestQuests : logic = false
    @editable DiagAutoTestDelay : float = 45.0
    @editable DiagAutoTestStepDelay : float = 2.5
    @editable DiagAutoTestStartQuest : int = 0
    @editable DiagAutoTestEndQuest : int = 53


    @editable SideQuestTexts : []string = array{}
    @editable SideQuestTrackers : []tracker_device = array{}
    @editable UpdateSideQuestCounterTrigger : []trigger_device = array{}
    
    # RoundBeginEvent é estável entre reinícios na mesma sessão; os eventos dos trackers não, então as assinaturas são refeitas a cada rodada
    @editable RoundSettings : round_settings_device = round_settings_device{}
    @editable ShowHudTrigger : trigger_device = trigger_device{}
    @editable HideHudTrigger : trigger_device = trigger_device{}

    var CurrentMainQuestIndex : int = 0
    # Quando > -1, o sistema ignora progressão automática até que este índice seja completado
    var JumpTargetQuestIndex : int = -1

    var CurrentSideQuestIndex : int = 0

    var PlayerHuds : [player]quest_hud = map{}

    # Visibilidade (main, side) de cada jogador antes de uma UI modal esconder o HUD
    var ModalSavedVisibility : [player]tuple(logic, logic) = map{}

    # Aqui só ficam as assinaturas de tracker/contador; eventos persistentes do device são assinados uma vez no OnBegin
    var TrackerSubscriptions : []cancelable = array{}

    var DiagRunGeneration : int = 0
    var Started : logic = false

    OnBegin<override>()<suspends>:void=
        EnsureStarted()

    # No servidor da sessão o OnBegin deste device não é chamado (os dos outros devices são).
    # Por isso a inicialização também parte das chamadas que os outros devices fazem no começo da partida
    EnsureStarted():void=
        if (Started?):
            return
        set Started = true
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerRemoved)
        GetPlayspace().PlayerAddedEvent().Subscribe(OnPlayerJoined)

        RoundSettings.RoundBeginEvent.Subscribe(OnRoundBegin)
        ShowHudTrigger.TriggeredEvent.Subscribe(OnShowHudTriggered)
        HideHudTrigger.TriggeredEvent.Subscribe(OnHideHudTriggered)

        RearmTrackerSubscriptions()
        SkipToQuestButton.InteractedWithEvent.Subscribe(OnSkipToQuestButtonPressed)

        InitializeHUDForAll()
        StartDiagRuns()

    # A partida pode reiniciar sem recriar o device; o RoundBegin dispara a cada partida.
    # A geração descarta a execução anterior quando duas disparam na mesma partida
    StartDiagRuns():void=
        set DiagRunGeneration += 1
        if (DiagAutoSkip?):
            spawn{RunDiagAutoSkip(DiagRunGeneration)}
        if (DiagAutoTestQuests?):
            spawn{RunDiagAutoTestQuests(DiagRunGeneration)}

    # Assinaturas dos trackers podem ficar velhas quando uma partida nova começa na mesma sessão do UEFN. Cancela o conjunto antigo antes para não duplicar callbacks
    RearmTrackerSubscriptions():void=
        PreviousCount := TrackerSubscriptions.Length
        for (Subscription : TrackerSubscriptions):
            Subscription.Cancel()
        set TrackerSubscriptions = array{}

        for (Index -> Tracker : QuestTrackers):
            NextIndex := Index + 1 
            var Handler : main_tracker_handler = main_tracker_handler{Device := Self, Tracker := Tracker, UpdateQuestCounterTrigger := false, NextQuestIndex := NextIndex}

            if(CurrentUpdateQuestCounterTrigger := UpdateQuestCounterTrigger[Index]):
                set Handler.UpdateQuestCounterTrigger = option{CurrentUpdateQuestCounterTrigger}
                CounterSubscription := CurrentUpdateQuestCounterTrigger.TriggeredEvent.Subscribe(Handler.OnTrackerUpdated)
                set TrackerSubscriptions += array{CounterSubscription}

            CompleteSubscription := Tracker.CompleteEvent.Subscribe(Handler.OnTrackerCompleted)
            set TrackerSubscriptions += array{CompleteSubscription}

        for (Index -> Tracker : SideQuestTrackers):
            NextIndex := Index + 1 
            var Handler : side_tracker_handler = side_tracker_handler{Device := Self, Tracker := Tracker, UpdateQuestCounterTrigger := false, NextQuestIndex := NextIndex}

            if(CurrentUpdateSideQuestCounterTrigger := UpdateSideQuestCounterTrigger[Index]):
                set Handler.UpdateQuestCounterTrigger = option{CurrentUpdateSideQuestCounterTrigger}
                CounterSubscription := CurrentUpdateSideQuestCounterTrigger.TriggeredEvent.Subscribe(Handler.OnTrackerUpdated)
                set TrackerSubscriptions += array{CounterSubscription}

            CompleteSubscription := Tracker.CompleteEvent.Subscribe(Handler.OnTrackerCompleted)
            set TrackerSubscriptions += array{CompleteSubscription}

    OnRoundBegin():void=
        RearmTrackerSubscriptions()

        # Um jogador pode sobreviver a um reinício da partida, mas o widget antigo não. Remove widgets retidos antes de refazer o mapa do HUD
        for (Player -> TaskHUD : PlayerHuds):
            TaskHUD.DestroyHUD()
        set PlayerHuds = map{}
        set ModalSavedVisibility = map{}

        set CurrentMainQuestIndex = 0
        set JumpTargetQuestIndex = -1
        set CurrentSideQuestIndex = 0
        InitializeHUDForAll()
        StartDiagRuns()

    UpdateGlobalMainQuest(NewIndex : int):void=
        # Em modo Jump: ignora updates de quests anteriores. Volta ao modo normal quando atinge ou passa da target
        if (JumpTargetQuestIndex >= 0):
            if (NewIndex < JumpTargetQuestIndex):
                return
            else:
                set JumpTargetQuestIndex = -1
        
        if (NewIndex <> CurrentMainQuestIndex):
            set CurrentMainQuestIndex = NewIndex

        var LogTitle : string = ""
        if (Txt := QuestTexts[CurrentMainQuestIndex]):
            set LogTitle = Txt

        var CurrentTrackerCount : int = 0
        var TargetTrackerCount : int = 0
        if (QT := QuestTrackers[CurrentMainQuestIndex]):
            set CurrentTrackerCount = QT.GetValue()
            set TargetTrackerCount = QT.GetTarget()
        Print("[QUEST_LOG] [STARTED] QuestIndex={CurrentMainQuestIndex} | Title=\"{LogTitle}\" | Value={CurrentTrackerCount}/{TargetTrackerCount}")

        if (QuestText := QuestTexts[CurrentMainQuestIndex]):
            AllPlayers := GetPlayspace().GetPlayers()
            for(Player : AllPlayers):
                if (TaskHUD := PlayerHuds[Player], QuestTracker := QuestTrackers[CurrentMainQuestIndex]):
                    spawn{TaskHUD.UpdateMainQuestText(QuestText, CurrentTrackerCount, TargetTrackerCount)}

    # Relê valor/alvo do tracker em todos os HUDs, só se Index ainda é a quest atual (ex: torch_manager muda o alvo/valor da Mission0 por código)
    RefreshMainQuest<public>(Index : int):void=
        EnsureStarted()
        if (CurrentMainQuestIndex = Index):
            UpdateGlobalMainQuest(Index)

    # Checkpoint/reset: volta a quest principal para Index (mesmo para uma anterior) e redesenha todos os HUDs.
    # Quem chama reseta/atribui os trackers; aqui só move o ponteiro do HUD.
    RestoreMainQuest<public>(Index : int):void=
        EnsureStarted()
        set JumpTargetQuestIndex = -1
        set CurrentMainQuestIndex = Index
        UpdateGlobalMainQuest(Index)

    UpdateGlobalSideQuest(NewIndex : int):void=
        var JustReceivedFirstSideQuest : logic = false
        
        if (CurrentSideQuestIndex = 0 and NewIndex > 0):
            set JustReceivedFirstSideQuest = true

        if (NewIndex <> CurrentSideQuestIndex):
            set CurrentSideQuestIndex = NewIndex

        # Última side quest concluída: o HUD lateral some de vez
        if (CurrentSideQuestIndex >= SideQuestTrackers.Length):
            for (TaskHUD : PlayerHuds):
                spawn{TaskHUD.HideSideHUD()}
            for (Player -> Saved : ModalSavedVisibility):
                if (set ModalSavedVisibility[Player] = (Saved(0), false)) {}
            return

        if (NewText := SideQuestTexts[CurrentSideQuestIndex]):
            AllPlayers := GetPlayspace().GetPlayers()
            for(Player : AllPlayers):
                if (TaskHUD := PlayerHuds[Player], QuestTracker := SideQuestTrackers[CurrentSideQuestIndex]):
                    CurrentTrackerCount := QuestTracker.GetValue()
                    TargetTrackerCount := QuestTracker.GetTarget()
                    spawn{TaskHUD.UpdateSideQuestText(NewText, CurrentTrackerCount, TargetTrackerCount)}
                    
                    if (JustReceivedFirstSideQuest?):
                        spawn{TaskHUD.ShowSideHUD()}

    # Side quest só aparece entre receber a primeira e concluir a última
    IsSideQuestActive()<transacts>:logic=
        if (CurrentSideQuestIndex > 0, CurrentSideQuestIndex < SideQuestTrackers.Length):
            return true
        return false

    # Pula direto para uma quest específica sem completar as anteriores.
    # Ativa "jump mode": progressão automática é ignorada até que a quest alvo seja completada naturalmente.
    JumpToMainQuest(TargetQuestIndex : int):void=
        if (TargetQuestIndex >= 0):
            set JumpTargetQuestIndex = TargetQuestIndex
            set CurrentMainQuestIndex = TargetQuestIndex
            UpdateGlobalMainQuest(TargetQuestIndex)

    OnShowHudTriggered(Agent : ?agent):void=
        if(PlayerAgent := Agent?, Player := player[PlayerAgent], TaskHUD := PlayerHuds[Player]):
            ShowHUDForPlayer(Player, TaskHUD)
        else:
            ShowHUDForAll()

    ShowHUDForPlayer(Player : player, TaskHUD : quest_hud):void=
        # Durante modal só guarda o pedido; RestoreAfterModal aplica ao fechar
        if (ModalSavedVisibility[Player]):
            SideVisible : logic = IsSideQuestActive()
            if (set ModalSavedVisibility[Player] = (true, SideVisible)) {}
            return
        spawn{TaskHUD.ShowMainHUD()}
        if (IsSideQuestActive()?):
            spawn{TaskHUD.ShowSideHUD()}


    HideForModal(Player : player):void=
        # Roda na cutscene inicial de toda partida; o rearme é idempotente
        RearmTrackerSubscriptions()
        # Ao reiniciar só a partida o device pode continuar ativo sem novo OnBegin/PlayerAddedEvent: recria o HUD na primeira cutscene e registra que ele aparece quando ela termina
        var RecreatedHUD : logic = false
        if (not PlayerHuds[Player]):
            InitializePlayerHUD(Player)
            set RecreatedHUD = true
        if (TaskHUD := PlayerHuds[Player]):
            MainVisibleAfterModal : logic = if (RecreatedHUD?) then true else TaskHUD.IsMainVisible
            SideVisibleAfterModal : logic = if (RecreatedHUD?) then IsSideQuestActive() else TaskHUD.IsSideVisible
            if (set ModalSavedVisibility[Player] = (MainVisibleAfterModal, SideVisibleAfterModal)) {}
            spawn{TaskHUD.HideMainHUD()}
            spawn{TaskHUD.HideSideHUD()}
        EnsureStarted()

    RestoreAfterModal(Player : player):void=
        if (Saved := ModalSavedVisibility[Player]):
            var NewSaved : [player]tuple(logic, logic) = map{}
            for (Key -> Value : ModalSavedVisibility, Key <> Player):
                if (set NewSaved[Key] = Value) {}
            set ModalSavedVisibility = NewSaved

            if (TaskHUD := PlayerHuds[Player]):
                if (Saved(0)?):
                    spawn{TaskHUD.ShowMainHUD()}
                if (Saved(1)?):
                    spawn{TaskHUD.ShowSideHUD()}

    OnHideHudTriggered(Agent : ?agent):void=
        if(PlayerAgent := Agent?, Player := player[PlayerAgent], TaskHUD := PlayerHuds[Player]):
            spawn{TaskHUD.HideMainHUD()}
            if (IsSideQuestActive()?):
                spawn{TaskHUD.HideSideHUD()}
        else:
            HideHUDForAll()

    InitializeHUDForAll():void=
        AllPlayers := GetPlayspace().GetPlayers()
        for(Player : AllPlayers):
            InitializePlayerHUD(Player)

    InitializePlayerHUD(Player : player):void=
        if (not PlayerHuds[Player]):
            TaskHUD := quest_hud{Player := Player}
            if (set PlayerHuds[Player] = TaskHUD):
                var InitialText : string = ""
                if (Text := QuestTexts[CurrentMainQuestIndex]):
                    set InitialText = Text

                var CurrentTrackerCount : int = 0
                var TargetTrackerCount : int = 0

                if(InitialQuestTracker := QuestTrackers[CurrentMainQuestIndex]):
                    set CurrentTrackerCount = InitialQuestTracker.GetValue()
                    set TargetTrackerCount = InitialQuestTracker.GetTarget()
                    
                TaskHUD.InitializeHUD(InitialText, CurrentTrackerCount, TargetTrackerCount)

                if (IsSideQuestActive()?):
                    if(InitialSideText := SideQuestTexts[CurrentSideQuestIndex], InitialSideTracker := SideQuestTrackers[CurrentSideQuestIndex]):
                        SideTrackerCount := InitialSideTracker.GetValue()
                        SideTargetCount := InitialSideTracker.GetTarget()
                        spawn{TaskHUD.UpdateSideQuestText(InitialSideText, SideTrackerCount, SideTargetCount)}

    ShowHUDForAll():void=
        AllPlayers := GetPlayspace().GetPlayers()
        for(Player : AllPlayers):
            if (not PlayerHuds[Player]):
                InitializePlayerHUD(Player)
            if (TaskHUD := PlayerHuds[Player]):
                ShowHUDForPlayer(Player, TaskHUD)

    HideHUDForAll():void=
        AllPlayers := GetPlayspace().GetPlayers()
        for(Player : AllPlayers):
            if (TaskHUD := PlayerHuds[Player]):
                spawn{TaskHUD.HideMainHUD()}
                if (IsSideQuestActive()?):
                    spawn{TaskHUD.HideSideHUD()}

    OnPlayerRemoved(RemovedPlayer : player):void=
        if (TaskHUD := PlayerHuds[RemovedPlayer]):
            TaskHUD.DestroyHUD()
        var NewPlayerHuds : [player]quest_hud = map{}
        for (Player -> HUD : PlayerHuds):
            if (Player <> RemovedPlayer):
                if (set NewPlayerHuds[Player] = HUD):

        set PlayerHuds = NewPlayerHuds

    OnPlayerJoined(JoiningPlayer : player):void=
        InitializePlayerHUD(JoiningPlayer)


    OnSkipToQuestButtonPressed(Agent : agent):void=
        if(Player := player[Agent], TaskHUD := PlayerHuds[Player]):
            set CurrentMainQuestIndex = QuestToSkipTo
            TargetLoc := FromVector3(TeleportLocationToSkipTo)
            spawn{SkipThenTeleport(CurrentMainQuestIndex, TargetLoc)}

    RunDiagAutoSkip(Generation : int)<suspends>:void=
        loop:
            Players := GetPlayspace().GetPlayers()
            if (Player := Players[0]):
                if (not PlayerHuds[Player]):
                    InitializePlayerHUD(Player)
                if (PlayerHuds[Player]):
                    break
            Sleep(0.5)
        Sleep(DiagAutoSkipDelay)
        if (Generation <> DiagRunGeneration):
            return
        RawLoc := if (DiagAutoSkipLocation.Forward = 0.0, DiagAutoSkipLocation.Left = 0.0) then TeleportLocationToSkipTo else DiagAutoSkipLocation
        TargetPos := FromVector3(RawLoc)
        set CurrentMainQuestIndex = QuestToSkipTo
        SkipThenTeleport(CurrentMainQuestIndex, TargetPos)

    # Teleporta só depois de completar os trackers: se o jogador chegar antes,
    # entra em mutator zones que ainda não foram habilitadas pela quest anterior.
    SkipThenTeleport(QuestIndex : int, Location : vector3)<suspends>:void=
        SkipTrackersToQuest(QuestIndex)
        TeleportAllPlayers(Location)

    SkipTrackersToQuest(QuestIndex : int)<suspends>:void=
        AllPlayers := GetPlayspace().GetPlayers()

        if (TM := TorchManager?):
            for(Player : AllPlayers, PlayerAgent := agent[Player]):
                TM.RestoreAfterModal(PlayerAgent)
                TM.GrantNormalTorch(PlayerAgent)

        # Completa os trackers ANTERIORES à quest alvo, deixando a quest alvo ativa.
        # AssignToAll antes do Complete: alguns trackers só são atribuídos por cutscenes
        # (ex: Mission17 pelo CSD RepairBoatAndLeave), e Complete é ignorado em tracker não atribuído.
        for(Index -> Tracker : QuestTrackers, Index < QuestIndex):
            Tracker.AssignToAll()
            for(Player : AllPlayers, PlayerAgent := agent[Player]):
                Tracker.Complete(PlayerAgent)
            Sleep(0.1)

        if (TargetTracker := QuestTrackers[QuestIndex]):
            TargetTracker.AssignToAll()
        UpdateGlobalMainQuest(QuestIndex)

    TeleportAllPlayers(Location : vector3)<suspends>:void=
        AllPlayers := GetPlayspace().GetPlayers()
        for(Player : AllPlayers, PlayerAgent := agent[Player]):
            RestoreAfterModal(Player)
            ShowHUDForAll()
            if (TM := TorchManager?):
                TM.RestoreAfterModal(PlayerAgent)
            if(AgentChar := PlayerAgent.GetFortCharacter[]):
                PrePos := AgentChar.GetTransform().Translation
                TryTeleportUpward(AgentChar, Location)
                Sleep(0.3)
                PostPos := AgentChar.GetTransform().Translation

        Sleep(1.5)
        for(Player : AllPlayers, PlayerAgent := agent[Player]):
            RestoreAfterModal(Player)
            ShowHUDForAll()
            if (TM := TorchManager?):
                TM.RestoreAfterModal(PlayerAgent)
            if(AgentChar := PlayerAgent.GetFortCharacter[]):
                CurPos := AgentChar.GetTransform().Translation
                Dx := CurPos.X - Location.X
                Dy := CurPos.Y - Location.Y
                Dz := CurPos.Z - Location.Z
                Dist := Sqrt(Dx * Dx + Dy * Dy + Dz * Dz)
                if (Dist > 1000.0):
                    TryTeleportUpward(AgentChar, Location)
                    Sleep(0.3)
                    FinalPos := AgentChar.GetTransform().Translation

    # Tenta o teleporte; se algo colidir no destino, sobe 10 unidades e tenta de novo
    TryTeleportUpward(AgentChar : fort_character, Location : vector3):void=
        Rotation := AgentChar.GetTransform().Rotation
        StepUp := 10.0
        MaxAttempts := 200
        var Offset : float = 0.0
        var Attempt : int = 0
        loop:
            TryPos := vector3{X := Location.X, Y := Location.Y, Z := Location.Z + Offset}
            if(AgentChar.TeleportTo[TryPos, Rotation]):
                break
            set Attempt += 1
            if(Attempt >= MaxAttempts):
                break
            set Offset += StepUp
            
            

    RunDiagAutoTestQuests(Generation : int)<suspends>:void=
        loop:
            InitialPlayers := GetPlayspace().GetPlayers()
            if (Player := InitialPlayers[0], PlayerHuds[Player]):
                break
            Sleep(0.5)

        if (not DiagAutoTestQuests? or Generation <> DiagRunGeneration):
            return

        AllPlayers := GetPlayspace().GetPlayers()
        if (AllPlayers.Length <> 1):
            Print("[TEST_RUNNER] [ABORT] Teste cancelado: requer exatamente 1 jogador!")
            return

        Print("[TEST_RUNNER] [INIT] Iniciando teste automatizado de ponta a ponta...")
        Sleep(DiagAutoTestDelay)

        for (Step := DiagAutoTestStartQuest..DiagAutoTestEndQuest):
            if (Generation <> DiagRunGeneration):
                return
            if (not DiagAutoTestQuests?):
                Print("[TEST_RUNNER] [STOPPED] Teste interrompido.")
                return

            Print("[TEST_RUNNER] [STEP_START] Quest={Step}")
            ExecuteQuestTestStep(Step)

        Print("[TEST_RUNNER] [FINISHED] Todos os passos de teste foram concluidos!")

    ExecuteQuestTestStep(Step : int)<suspends>:void=
        AllPlayers := GetPlayspace().GetPlayers()
        if (Player := AllPlayers[0], PlayerAgent := agent[Player]):
            RestoreAfterModal(Player)
            ShowHUDForAll()
            Loc := GetQuestTestLocation(Step)
            TeleportAllPlayers(Loc)
            Sleep(1.0)
            Print("[TEST_RUNNER] [STEP_READY_CAPTURE] Quest={Step} | CurrentQuest={CurrentMainQuestIndex}")
            Sleep(DiagAutoTestStepDelay)
            if (Step = 44):
                # Baterias: contador X/2 precisa de dois incrementos visíveis no HUD
                if (Tracker := QuestTrackers[44]):
                    Tracker.Assign(PlayerAgent)
                    Tracker.Increment(PlayerAgent)
                    if (Trig := UpdateQuestCounterTrigger[44]):
                        Trig.Trigger(PlayerAgent)
                    Sleep(1.0)
                    Print("[TEST_RUNNER] [STEP_READY_CAPTURE] Quest=44_BATTERY_1 | Progress=1/2")
                    Sleep(DiagAutoTestStepDelay)
                    Tracker.Increment(PlayerAgent)
                    if (Trig := UpdateQuestCounterTrigger[44]):
                        Trig.Trigger(PlayerAgent)
                    Sleep(1.0)
                    Print("[TEST_RUNNER] [STEP_READY_CAPTURE] Quest=44_BATTERY_2 | Progress=2/2")
                    Sleep(DiagAutoTestStepDelay)
                    Tracker.Complete(PlayerAgent)
            else:
                if (Tracker := QuestTrackers[Step]):
                    Tracker.Assign(PlayerAgent)
                    Tracker.Complete(PlayerAgent)
            Sleep(1.0)

    GetQuestTestLocation(Step : int):vector3=
        case(Step):
            0 => vector3{X := -9123.0, Y := -4702.0, Z := 96.0}
            1 => vector3{X := -9200.0, Y := -4700.0, Z := 96.0}
            2 => vector3{X := -9954.0, Y := -3265.0, Z := 124.0}
            3 => vector3{X := -8008.0, Y := -2913.0, Z := 465.0}
            4 => vector3{X := -7716.0, Y := -3279.0, Z := 128.0}
            5 => vector3{X := -7716.0, Y := -3407.0, Z := 128.0}
            6 => vector3{X := -7716.0, Y := -3535.0, Z := 128.0}
            7 => vector3{X := -7716.0, Y := -3663.0, Z := 128.0}
            8 => vector3{X := -7716.0, Y := -3791.0, Z := 128.0}
            9 => vector3{X := -7716.0, Y := -3919.0, Z := 128.0}
            10 => vector3{X := -7716.0, Y := -3983.0, Z := 128.0}
            11 => vector3{X := -7716.0, Y := -4047.0, Z := 128.0}
            12 => vector3{X := -7716.0, Y := -4111.0, Z := 128.0}
            13 => vector3{X := -7716.0, Y := -4175.0, Z := 128.0}
            14 => vector3{X := -7716.0, Y := -4303.0, Z := 128.0}
            15 => vector3{X := -7716.0, Y := -4431.0, Z := 128.0}
            16 => vector3{X := -15648.0, Y := -3534.0, Z := 83.0}
            17 => vector3{X := 35000.0, Y := -210000.0, Z := 500.0}
            18 => vector3{X := 35500.0, Y := -210500.0, Z := 500.0}
            19 => vector3{X := 35600.0, Y := -211000.0, Z := 550.0}
            20 => vector3{X := 35649.0, Y := -211140.0, Z := 596.0}
            21 => vector3{X := 35650.0, Y := -211150.0, Z := 600.0}
            22 => vector3{X := 35500.0, Y := -210500.0, Z := 500.0}
            23 => vector3{X := 32000.0, Y := -205000.0, Z := 700.0}
            24 => vector3{X := 31000.0, Y := -204000.0, Z := 700.0}
            25 => vector3{X := 26000.0, Y := -193000.0, Z := 2300.0}
            26 => vector3{X := 26103.0, Y := -192960.0, Z := 2336.0}
            27 => vector3{X := 26273.0, Y := -192022.0, Z := 2444.0}
            28 => vector3{X := 26000.0, Y := -192000.0, Z := 2444.0}
            29 => vector3{X := 26000.0, Y := -192000.0, Z := 2444.0}
            30 => vector3{X := 26100.0, Y := -191800.0, Z := 2444.0}
            31 => vector3{X := 26150.0, Y := -191850.0, Z := 2444.0}
            32 => vector3{X := 26200.0, Y := -191900.0, Z := 2444.0}
            33 => vector3{X := 26000.0, Y := -191000.0, Z := 3000.0}
            34 => vector3{X := 26050.0, Y := -191050.0, Z := 3000.0}
            35 => vector3{X := 26100.0, Y := -191100.0, Z := 3000.0}
            36 => vector3{X := 26100.0, Y := -191100.0, Z := 3000.0}
            37 => vector3{X := 26100.0, Y := -191100.0, Z := 3000.0}
            38 => vector3{X := 26100.0, Y := -191100.0, Z := 3000.0}
            39 => vector3{X := 26050.0, Y := -191050.0, Z := 3000.0}
            40 => vector3{X := 25000.0, Y := -191000.0, Z := 3000.0}
            41 => vector3{X := 22473.0, Y := -192341.0, Z := 2726.0}
            42 => vector3{X := 22500.0, Y := -192350.0, Z := 2726.0}
            43 => vector3{X := 22539.0, Y := -192354.0, Z := 2725.0}
            44 => vector3{X := 21976.0, Y := -192858.0, Z := 2220.0}
            45 => vector3{X := 22674.0, Y := -192202.0, Z := 2294.0}
            46 => vector3{X := 11731.0, Y := -199940.0, Z := 2883.0}
            47 => vector3{X := 12000.0, Y := -200500.0, Z := 2900.0}
            48 => vector3{X := 12950.0, Y := -201150.0, Z := 2971.0}
            49 => vector3{X := 12900.0, Y := -201100.0, Z := 2971.0}
            50 => vector3{X := 13000.0, Y := -201200.0, Z := 2971.0}
            51 => vector3{X := 13200.0, Y := -201300.0, Z := 2971.0}
            52 => vector3{X := 13300.0, Y := -201400.0, Z := 2971.0}
            53 => vector3{X := 13400.0, Y := -201500.0, Z := 2971.0}
            _ => vector3{X := 0.0, Y := 0.0, Z := 0.0}

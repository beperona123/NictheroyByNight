using { /Fortnite.com/AI }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Game }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Colors }

villain_facing_debug_channel := class(debug_draw_channel){}

# Gerenciador do fluxo da perseguição do vilão (Missão 23 -> Missão 24 -> Missão 25).
# Baseado na arquitetura de navegação e watchdog do guard_device e no gerenciamento de checkpoints do guard_game_manager.
vampire_chase_manager := class(creative_device):

    @editable DiagNavigationChase : logic = false
    @editable DiagNavigationRoutes : logic = false
    @editable DiagRoutePoints : []vector3 = array{}
    @editable DiagRouteRepeats : int = 1
    @editable DiagRouteWalk : logic = false
    @editable DiagRouteSpeed : float = 1.0

    # --- GATILHO E CUTSCENE INICIAL ---
    @editable StartChaseMutator : mutator_zone_device = mutator_zone_device{}
    @editable PreChaseCutscene : cinematic_sequence_device = cinematic_sequence_device{}
    @editable PreChaseDuration : float = 12.0
    @editable MonsterSpawnLeadTime : float = 1.5
    # O vilão spawna escondido e só aparece este tempo antes do fim da PreChaseCutscene.
    @editable MonsterShowLeadTime : float = 0.2

    # --- VILÃO NPC ---
    # O vilão nasce na posição e rotação do próprio spawner (onde ele termina a caminhada na cutscene).
    @editable MonsterSpawner : npc_spawner_device = npc_spawner_device{}
    # Fora da cutscene o spawner fica estacionado aqui (longe da câmera). A posição dele no editor
    # é guardada no início e ele só volta para lá na hora de spawnar o vilão.
    @editable MonsterSpawnerParkPosition : vector3 = vector3{X := 0.0, Y := 0.0, Z := 0.0}
    @editable MonsterRunSpeedMultiplier : float = 1.25
    # Intervalo mínimo entre ordens de navegação para o mesmo alvo.
    @editable NavRefreshInterval : float = 0.5
    @editable CatchDistance : float = 180.0
    @editable RecoveryPoints : []vector3 = array{}
    @editable StuckTime : float = 4.0
    @editable StuckMoveThreshold : float = 60.0
    # Queda pelo piso/terreno (ver npc_safety.verse): mais que isto em cm abaixo do último chão = caiu; ele volta
    # na hora para onde pisou ~1 s antes. Na rua pode haver degraus e muretas, por isso o limite é maior que no MAC.
    @editable FallMaxDrop : float = 250.0
    @editable FallMaxAirTime : float = 1.5
    # Rede extra: centro do monstro abaixo deste Z = caiu, mesmo sem referência de chão. 0 = desligado
    # (na rua o terreno varia; fica só o rastreador de queda).
    @editable FallMinZ : float = 0.0
    # 3 quedas em 20 s (jogador parado num lugar sem caminho): fica sem novas ordens por este tempo.
    @editable FallLoopHoldTime : float = 4.0

    # --- CHECKPOINT & SUSTO (GAME OVER) ---
    @editable StartCheckpointDevice : player_checkpoint_device = player_checkpoint_device{}
    @editable SuccessCheckpointDevice : player_checkpoint_device = player_checkpoint_device{}
    @editable CheckpointUpOffset : float = 100.0
    @editable JumpscareSequence : cinematic_sequence_device = cinematic_sequence_device{}
    @editable JumpscareDuration : float = 3.0
    # Quantos segundos antes do fim do susto o jogador é teleportado ao checkpoint.
    @editable JumpscareTeleportLead : float = 0.5
    @editable ScreamAudioPlayer : audio_player_device = audio_player_device{}

    # --- DESTINO (END CHASE MUTATOR ZONE) ---
    @editable EndChaseMutator : mutator_zone_device = mutator_zone_device{}
    @editable EndChaseCutscene : cinematic_sequence_device = cinematic_sequence_device{}
    @editable EndChaseDuration : float = 6.0

    # --- MISSÕES & QUEST HUD DEVICE ---
    @editable QuestHUDDevice : quest_hud_device = quest_hud_device{}
    @editable Mission23Tracker : tracker_device = tracker_device{}
    @editable Mission24Tracker : tracker_device = tracker_device{}
    @editable Mission23Index : int = 23
    @editable Mission24Index : int = 24

    # --- ÁUDIO E HUD TRIGGERS ---
    @editable ChaseAudioPlayer : audio_player_device = audio_player_device{}
    @editable AmbientAudioPlayer : audio_player_device = audio_player_device{}
    @editable HideHUDTrigger : trigger_device = trigger_device{}
    @editable ShowHUDTrigger : trigger_device = trigger_device{}
    @editable DiagnosticLogs : logic = true
    # Teste de rotação do vilão (ver logs [VillainChase][FACING]):
    #   0 = normal (só navegação)
    #   1 = navegação + MaintainFocus no jogador alvo
    #   2 = vilão parado, só MaintainFocus no jogador (testa se o pawn consegue girar)
    @editable FacingTestMode : int = 0
    @editable FacingLogInterval : float = 1.0
    # Desenha no mundo (só em sessão de editor), saindo do peito do vilão:
    #   vermelho = frente real do ator (GetLocalForward)
    #   azul     = frente reconstruída pelo yaw do log (valida o cálculo)
    #   verde    = linha até o jogador alvo
    @editable FacingDebugDraw : logic = true

    FacingDraw : debug_draw = debug_draw{Channel := villain_facing_debug_channel}

    # --- VELOCIDADE DOS JOGADORES (corrida da quest + boost da loja) ---
    @editable SpeedManager : player_speed_manager_device = player_speed_manager_device{}

    # --- TOCHA: vilão atordoado não persegue nem captura ---
    @editable TorchManager : torch_manager_device = torch_manager_device{}
    # Fecha qualquer UI aberta (inventário, documento, terminal...) antes do susto.
    @editable Coordinator : ?modal_ui_coordinator = false


    # --- ESTADO INTERNO ---
    var MonsterAgent : ?agent = false
    var MonsterGeneration : int = 0
    var ChaseActive : logic = false
    var GameOverRunning : logic = false
    var VictoryAchieved : logic = false
    var NavigationRecovering : logic = false
    var NavigationPending : logic = false
    var NavigationOrdersIssued : int = 0
    var NavigationResultsReceived : int = 0
    var LastNavigationSummaryTime : float = 0.0
    var LastMissingMonsterLogTime : float = 0.0
    var LastNoTargetLogTime : float = 0.0
    var LastNavTarget : ?agent = false
    var LastNavOrderTime : float = 0.0
    FallTracker : npc_fall_tracker = npc_fall_tracker{}
    var FallRecoveries : int = 0
    var FallWindowStart : float = -100.0
    var FallsInWindow : int = 0
    var NavHoldUntil : float = 0.0

    var SavedPlayersInEndZone : [player]logic = map{}
    var StartCheckpointPosition : vector3 = vector3{}
    var StartCheckpointRotation : rotation = IdentityRotation()
    var SuccessCheckpointPosition : vector3 = vector3{}
    var SuccessCheckpointRotation : rotation = IdentityRotation()
    var MonsterSpawnPosition : vector3 = vector3{}
    var MonsterSpawnRotation : rotation = IdentityRotation()

    StopChaseEvent : event() = event(){}

    Log(Msg : string):void =
        Print("[VillainChase] {Msg}")

    Diag(Msg : string):void =
        if (DiagnosticLogs?):
            Print("[VillainChase][DIAG t={GetSimulationElapsedTime()}] {Msg}", ?Duration := 0.0)

    VectorText(V : vector3):string = "({V.X}, {V.Y}, {V.Z})"
    LogicText(Value : logic)<transacts>:string = if (Value?) then "sim" else "não"

    NavResultName(Result : navigation_result):string =
        case (Result):
            navigation_result.Reached => "Reached"
            navigation_result.PartiallyReached => "PartiallyReached"
            navigation_result.Interrupted => "Interrupted"
            navigation_result.Blocked => "Blocked"
            navigation_result.Unreachable => "Unreachable"

    RunLoggedNavigation(Nav : navigatable, Target : agent, OrderId : int)<suspends>:void =
        if (not ChaseActive? or OrderId <> NavigationOrdersIssued):
            return
        Generation := MonsterGeneration
        set NavigationPending = true
        race:
            block:
                loop:
                    Sleep(0.05)
                    if (not ChaseActive? or Generation <> MonsterGeneration or OrderId <> NavigationOrdersIssued):
                        break
            block:
                Result := Nav.NavigateTo(MakeNavigationTarget(Target), ?MovementType := movement_types.Running)
                Diag("NAV resultado ordem={OrderId}: {NavResultName(Result)}")
        if (OrderId = NavigationOrdersIssued, Generation = MonsterGeneration):
            set NavigationPending = false
            set NavigationResultsReceived += 1


    OnBegin<override>()<suspends>:void =
        Diag("INIT início; destino de spawn={VectorText(MonsterSpawner.GetTransform().Translation)}; duração pré-cutscene={PreChaseDuration}s; antecedência do spawn={MonsterSpawnLeadTime}s")
        GetPlayspace().PlayerAddedEvent().Subscribe(OnPlayerAdded)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerRemoved)

        # Cache do checkpoint de teleporte (com deslocamento vertical seguro)
        CPTransform := StartCheckpointDevice.GetTransform()
        set StartCheckpointPosition = CPTransform.Translation + vector3{X := 0.0, Y := 0.0, Z := CheckpointUpOffset}
        set StartCheckpointRotation = CPTransform.Rotation
        set SuccessCheckpointPosition = SuccessCheckpointDevice.GetTransform().Translation + vector3{X := 0.0, Y := 0.0, Z := CheckpointUpOffset}
        set SuccessCheckpointRotation = SuccessCheckpointDevice.GetTransform().Rotation
        Diag("INIT checkpoints lidos; início={VectorText(StartCheckpointPosition)}; sucesso={VectorText(SuccessCheckpointPosition)}")

        # Guarda o ponto real de spawn (posição do spawner no editor) e estaciona o spawner longe da cutscene
        SpawnerTransform := MonsterSpawner.GetTransform()
        set MonsterSpawnPosition = SpawnerTransform.Translation
        set MonsterSpawnRotation = SpawnerTransform.Rotation
        MonsterSpawner.Disable()
        MonsterSpawner.DespawnAll(false)
        ParkMonsterSpawner()

        if (DiagNavigationRoutes? or DiagNavigationChase?):
            Sleep(10.0)
            for (P : GetPlayspace().GetPlayers(), C := P.GetFortCharacter[]):
                PlayerOffset := TeleportCharUp(C, StartCheckpointPosition, C.GetTransform().Rotation, 100.0)
            Sleep(5.0)
            SpawnMonster()
            if (DiagNavigationChase?):
                for (P : GetPlayspace().GetPlayers(), C := P.GetFortCharacter[]):
                    C.ReleaseFromStasis()
                set ChaseActive = true
                SpeedManager.SetChaseActive(true)
                ShowMonster()
                spawn{RunRelentlessChaseLoop()}
                return
            if (A := MonsterAgent?, C := A.GetFortCharacter[]):
                RunNpcRouteTest(C, "vampire_chase_manager", DiagRoutePoints, DiagRouteRepeats, DiagRouteWalk, DiagRouteSpeed)
            MonsterSpawner.DespawnAll(false)
            MonsterSpawner.Disable()
            return

        StartChaseMutator.AgentEntersEvent.Subscribe(OnPlayerEnteredStartZone)
        EndChaseMutator.AgentEntersEvent.Subscribe(OnPlayerEnteredEndZone)
        Diag("INIT eventos das zonas inscritos; spawner desativado")

        ChaseAudioPlayer.Stop()
        AmbientAudioPlayer.Play()
        Log("Pronto para iniciar perseguição na Missão 23.")

    # --- INÍCIO DO FLUXO (PISOU NA START ZONE) ---

    OnPlayerEnteredStartZone(Agent : agent):void =
        if (not player[Agent]):
            Diag("START ignorado: agente não é jogador")
            return
        if (ChaseActive? or GameOverRunning? or VictoryAchieved?):
            Diag("START ignorado: chase={LogicText(ChaseActive)}, game over={LogicText(GameOverRunning)}, vitória={LogicText(VictoryAchieved)}")
            return

        Log("Jogador pisou na Start Zone! Iniciando agrupamento e cutscene...")
        StartChaseMutator.Disable()

        # 1. Registra todos os jogadores no Checkpoint da sessão e teleporta todos juntos
        AllPlayers := GetPlayspace().GetPlayers()
        Diag("START jogadores={AllPlayers.Length}; registrando checkpoint e teleportando")
        for (Player : AllPlayers, PlayerAgent := agent[Player]):
            StartCheckpointDevice.Register(PlayerAgent)

        for (Player : AllPlayers):
            if (Char := Player.GetFortCharacter[]):
                if (Char.TeleportTo[StartCheckpointPosition, StartCheckpointRotation]):
                    Diag("START teleporte ao checkpoint OK")
                else:
                    Diag("ERRO START teleporte ao checkpoint falhou")
                Char.PutInStasis(stasis_args{AllowTurning := false, AllowFalling := false, AllowEmotes := false})
            else:
                Diag("ERRO START jogador sem fort_character")

        HideHUDTrigger.Trigger()
        spawn{ RunStartCutsceneAndChase() }

    RunStartCutsceneAndChase()<suspends>:void =
        Diag("CUTSCENE inicial: chamando Play()")
        PreChaseCutscene.Play()

        # Spawna o vilão pouco antes do término da cutscene
        PreSpawnDelay := if (PreChaseDuration > MonsterSpawnLeadTime) then PreChaseDuration - MonsterSpawnLeadTime else 0.5
        Diag("CUTSCENE aguardando {PreSpawnDelay}s até tentar spawn")
        Sleep(PreSpawnDelay)

        Log("Spawnando o monstro vilão...")
        SpawnMonster()
        if (MonsterAgent?):
            Diag("SPAWN agente registrado antes do início da perseguição")
        else:
            Diag("ERRO SPAWN nenhum agente registrado; ChaseWorker não terá NPC")

        # Música de perseguição e velocidade de corrida começam junto com o spawn do vilão
        AmbientAudioPlayer.Stop()
        ChaseAudioPlayer.Play()
        SpeedManager.SetChaseActive(true)
        Diag("SPAWN música de perseguição iniciada; velocidade de corrida aplicada")

        RemainingDelay := if (MonsterSpawnLeadTime > 0.1) then MonsterSpawnLeadTime else 0.5
        ShowLead := Clamp(MonsterShowLeadTime, 0.0, RemainingDelay)
        Sleep(RemainingDelay - ShowLead)
        ShowMonster()
        Sleep(ShowLead)
        # Transição de Quests: Conclui Tracker 23 para todos e inicia Tracker 24
        AllPlayers := GetPlayspace().GetPlayers()
        Diag("QUEST concluindo tracker 23 para {AllPlayers.Length} jogadores")
        for (Player : AllPlayers, PlayerAgent := agent[Player]):
            Mission23Tracker.Complete(PlayerAgent)

        Diag("QUEST tracker 23 processado; atribuindo tracker 24")
        Mission24Tracker.AssignToAll()
        Diag("QUEST tracker 24 atribuído; chamando QuestHUDDevice.UpdateGlobalMainQuest({Mission24Index})")
        QuestHUDDevice.UpdateGlobalMainQuest(Mission24Index)
        Diag("QUEST HUD atualizado; liberando jogadores da stasis")

        # Libera controles e mostra HUD
        for (Player : AllPlayers):
            if (Char := Player.GetFortCharacter[]):
                Char.ReleaseFromStasis()

        ShowHUDTrigger.Trigger()

        set ChaseActive = true
        set NavigationOrdersIssued = 0
        set NavigationResultsReceived = 0
        set LastNavigationSummaryTime = GetSimulationElapsedTime()
        Log("Perseguição irrestrita iniciada!")
        spawn{ RunRelentlessChaseLoop() }

    ShowMonster():void =
        if (Agent := MonsterAgent?, Char := Agent.GetFortCharacter[]):
            Char.Show()
            Diag("SPAWN NPC visível ({MonsterShowLeadTime}s antes do fim da cutscene)")

    # --- DIAGNÓSTICO DE ROTAÇÃO ---

    YawOf(Rot : rotation)<reads>:float =
        if (Y := Rot.GetYawPitchRollDegrees()[0]) then Y else 0.0

    DirYaw(From : vector3, To : vector3)<reads>:float =
        ArcTan(To.Y - From.Y, To.X - From.X) * 180.0 / PiFloat

    # Diferença angular normalizada para [-180, 180]
    AngleDiff(A : float, B : float)<transacts>:float =
        var D : float = A - B
        loop:
            if (D > 180.0):
                set D -= 360.0
            else if (D < -180.0):
                set D += 360.0
            else:
                break
        D

    FacingDiagLoop()<suspends>:void =
        var LastPos : vector3 = vector3{}
        var HasLast : logic = false
        loop:
            Sleep(FacingLogInterval)
            if (Agent := MonsterAgent?, Char := Agent.GetFortCharacter[], Char.IsActive[]):
                Xf := Char.GetTransform()
                Pos := Xf.Translation
                ActorYaw := YawOf(Xf.Rotation)
                Moved := if (HasLast?) then Distance(Pos, LastPos) else 0.0
                MoveYaw := if (Moved > 20.0) then DirYaw(LastPos, Pos) else ActorYaw
                var Msg : string = "modo={FacingTestMode}; yawAtor={ActorYaw}; moveu={Moved}cm; yawMovimento={MoveYaw}; ator-movimento={AngleDiff(ActorYaw, MoveYaw)}"
                if (Target := FindClosestPlayerOutsideSafeZone(Pos)?, TChar := Target.GetFortCharacter[]):
                    ToPlayer := DirYaw(Pos, TChar.GetTransform().Translation)
                    set Msg = "{Msg}; yawParaJogador={ToPlayer}; ator-jogador={AngleDiff(ActorYaw, ToPlayer)}"
                Print("[VillainChase][FACING t={GetSimulationElapsedTime()}] {Msg}", ?Duration := 0.0)
                set LastPos = Pos
                set HasLast = true

    FacingDrawLoop()<suspends>:void =
        # Fica bloqueado quando desligado, para não encerrar o race da perseguição.
        if (not FacingDebugDraw?):
            Sleep(Inf)
        loop:
            if (Agent := MonsterAgent?, Char := Agent.GetFortCharacter[], Char.IsActive[]):
                Xf := Char.GetTransform()
                Chest := Xf.Translation + vector3{X := 0.0, Y := 0.0, Z := 60.0}
                RealFwd := Xf.Rotation.GetLocalForward()
                YawRad := YawOf(Xf.Rotation) * PiFloat / 180.0
                LogFwd := vector3{X := Cos(YawRad), Y := Sin(YawRad), Z := 0.0}
                FacingDraw.DrawArrow(Chest, Chest + RealFwd * 300.0, ?ArrowSize := 40.0, ?Color := NamedColors.Red, ?Thickness := 6.0, ?Duration := 0.15)
                FacingDraw.DrawArrow(Chest + vector3{X := 0.0, Y := 0.0, Z := 25.0}, Chest + vector3{X := 0.0, Y := 0.0, Z := 25.0} + LogFwd * 250.0, ?ArrowSize := 30.0, ?Color := NamedColors.Blue, ?Thickness := 4.0, ?Duration := 0.15)
                if (Target := FindClosestPlayerOutsideSafeZone(Xf.Translation)?, TChar := Target.GetFortCharacter[]):
                    FacingDraw.DrawLine(Chest, TChar.GetTransform().Translation + vector3{X := 0.0, Y := 0.0, Z := 60.0}, ?Color := NamedColors.Lime, ?Thickness := 3.0, ?Duration := 0.15)
            Sleep(0.1)

    FocusLoop()<suspends>:void =
        loop:
            if (Agent := MonsterAgent?, Char := Agent.GetFortCharacter[], Focus := Char.GetFocusInterface[], Target := FindClosestPlayerOutsideSafeZone(Char.GetTransform().Translation)?):
                race:
                    Focus.MaintainFocus(Target)
                    Sleep(2.0)
            else:
                Sleep(0.5)

    RunChaseByTestMode()<suspends>:void =
        if (FacingTestMode = 2):
            Diag("FACING modo 2: vilão parado, só MaintainFocus")
            FocusLoop()
        else if (FacingTestMode = 1):
            Diag("FACING modo 1: navegação + MaintainFocus")
            race:
                StuckWatchdog()
                ChaseWorker()
                FocusLoop()
        else:
            race:
                StuckWatchdog()
                ChaseWorker()

    # --- SPAWN DO VILÃO ---

    ParkMonsterSpawner():void =
        if (MonsterSpawner.TeleportTo[MonsterSpawnerParkPosition, MonsterSpawnRotation]):
            Diag("SPAWNER estacionado em {VectorText(MonsterSpawnerParkPosition)}")
        else:
            Diag("ERRO SPAWNER falhou ao estacionar em {VectorText(MonsterSpawnerParkPosition)}")

    SpawnMonster()<suspends>:void =
        set NavigationOrdersIssued += 1
        set NavigationPending = false
        set NavigationRecovering = false
        set LastNavTarget = false
        set MonsterGeneration += 1
        set MonsterAgent = false
        set NavHoldUntil = 0.0
        set FallsInWindow = 0
        # Move o spawner do estacionamento para o ponto real de spawn só agora
        if (MonsterSpawner.TeleportTo[MonsterSpawnPosition, MonsterSpawnRotation]):
            Diag("SPAWNER movido para o ponto de spawn {VectorText(MonsterSpawnPosition)}")
        else:
            Diag("ERRO SPAWNER falhou ao mover para o ponto de spawn {VectorText(MonsterSpawnPosition)}")
        Diag("SPAWN geração={MonsterGeneration}; habilitando e resetando spawner; posição={VectorText(MonsterSpawnPosition)}")
        MonsterSpawner.Enable()
        MonsterSpawner.Reset()

        MaybeAgent := MonsterSpawner.SpawnAt(FromVector3(MonsterSpawnPosition), ?Rotation := option{FromRotation(MonsterSpawnRotation)})
        if (SpawnAgent := MaybeAgent?):
            set MonsterAgent = option{SpawnAgent}
            Log("Vilão spawnado com sucesso!")
            Diag("SPAWN SpawnAt retornou agente na geração {MonsterGeneration}")
            if (SpawnChar := SpawnAgent.GetFortCharacter[]):
                # O SpawnAt pode pôr o NPC num piso de cima (provado no MAC em 2026-11-02); o TeleportTo corrige.
                MaybeOffset := TeleportCharUp(SpawnChar, MonsterSpawnPosition, MonsterSpawnRotation, 150.0)
                if (not MaybeOffset?):
                    Log("ERRO SPAWN TeleportTo para o ponto de spawn falhou")
                # Fica invisível até a quest virar: a cutscene usa outro vampiro
                SpawnChar.Hide()
                Diag("SPAWN posição real do NPC={VectorText(SpawnChar.GetTransform().Translation)}; yaw real={YawOf(SpawnChar.GetTransform().Rotation)}; yaw do spawner={YawOf(MonsterSpawnRotation)}; NPC escondido")
            else:
                Diag("ERRO SPAWN agente sem fort_character após SpawnAt")
        else:
            Log("AVISO: SpawnAt retornou vazio; tentando Spawn() padrão do spawner")
            MonsterSpawner.Spawn()
            Agents := MonsterSpawner.GetAgents()
            Diag("SPAWN fallback Spawn() chamado; GetAgents imediato retornou {Agents.Length} agentes")
            if (FirstAgent := Agents[0]):
                set MonsterAgent = option{FirstAgent}
                if (FirstChar := FirstAgent.GetFortCharacter[]):
                    FirstChar.Hide()
                Diag("SPAWN fallback registrou o primeiro agente")
            else:
                Diag("ERRO SPAWN fallback não encontrou agente; verificar CD, limite e timing do spawner")

    # --- LOOP DE PERSEGUIÇÃO IRRESTRITA (FULL CHASE) ---

    RunRelentlessChaseLoop()<suspends>:void =
        Diag("CHASE loop e watchdog iniciados")
        set LastNavTarget = false
        set LastNavOrderTime = 0.0
        race:
            StopChaseEvent.Await()
            FacingDiagLoop()
            FacingDrawLoop()
            RunChaseByTestMode()
        Diag("CHASE loop encerrado; ordens={NavigationOrdersIssued}, resultados={NavigationResultsReceived}")

    FindClosestPlayerOutsideSafeZone(MonsterPos : vector3)<transacts>:?agent =
        var BestPlayer : ?agent = false
        var BestDist : float = 100000000.0

        for (Player : GetPlayspace().GetPlayers()):
            # Se o jogador já entrou na EndZone de segurança, o vilão ignora ele e caça os outros
            if (not SavedPlayersInEndZone[Player]?):
                if (Char := Player.GetFortCharacter[], Char.IsActive[]):
                    Dist := Distance(MonsterPos, Char.GetTransform().Translation)
                    if (Dist < BestDist):
                        set BestDist = Dist
                        set BestPlayer = option{agent[Player]}
        return BestPlayer

    ChaseWorker()<suspends>:void =
        loop:
            Sleep(0.15)
            if (not ChaseActive?):
                break

            if:
                Agent := MonsterAgent?
                MonsterChar := Agent.GetFortCharacter[]
                MonsterChar.IsActive[]
                Nav := MonsterChar.GetNavigatable[]
            then:
                MonsterPos := MonsterChar.GetTransform().Translation

                if (TorchManager.IsEnemyStunned[Agent]):
                    # Vilão atordoado pela tocha: não captura e não persegue; reemite a ordem quando acabar
                    set LastNavTarget = false
                else if (TargetAgent := FindClosestPlayerOutsideSafeZone(MonsterPos)?):
                    if (TargetChar := TargetAgent.GetFortCharacter[], TargetChar.IsActive[]):
                        Dist := Distance(MonsterPos, TargetChar.GetTransform().Translation)

                        # Verificação de captura por proximidade
                        if (Dist <= CatchDistance):
                            Diag("CAPTURA distância={Dist}, limite={CatchDistance}; NPC={VectorText(MonsterPos)}; jogador={VectorText(TargetChar.GetTransform().Translation)}")
                            Log("VILÃO PEGOU UM JOGADOR! Disparando Game Over...")
                            Nav.StopNavigation()
                            spawn{ RunGameOver() }
                            break

                        # Navegação irrestrita atrás do alvo. A ordem segue o agente em movimento,
                        # então só é reemitida se o alvo mudar ou após NavRefreshInterval.
                        # Na pausa depois de quedas seguidas não sai ordem nova.
                        Now := GetSimulationElapsedTime()
                        SameTarget := if (PrevTarget := LastNavTarget?, PrevTarget = TargetAgent) then true else false
                        if (not NavigationRecovering?, Now >= NavHoldUntil, not SameTarget? or (not NavigationPending? and Now - LastNavOrderTime >= Max(0.5, NavRefreshInterval))):
                            set LastNavTarget = option{TargetAgent}
                            set LastNavOrderTime = Now
                            Nav.SetMovementSpeedMultiplier(MonsterRunSpeedMultiplier)
                            set NavigationOrdersIssued += 1
                            OrderId := NavigationOrdersIssued
                            if (OrderId <= 5 or Mod[OrderId, 25] = 0):
                                Diag("NAV ordem {OrderId} emitida; NPC={VectorText(MonsterPos)}; jogador={VectorText(TargetChar.GetTransform().Translation)}; distância={Dist}; velocidade={MonsterRunSpeedMultiplier}")
                            set NavigationPending = true
                            spawn{ RunLoggedNavigation(Nav, TargetAgent, OrderId) }
                        if (Now - LastNavigationSummaryTime >= 1.0):
                            Diag("NAV resumo: NPC={VectorText(MonsterPos)} alvo={VectorText(TargetChar.GetTransform().Translation)} ordens={NavigationOrdersIssued}, resultados={NavigationResultsReceived}, distância={Dist}")
                            set LastNavigationSummaryTime = Now
                    else:
                        Now := GetSimulationElapsedTime()
                        if (Now - LastNoTargetLogTime >= 5.0):
                            Diag("NAV alvo escolhido, mas fort_character está indisponível")
                            set LastNoTargetLogTime = Now
                else:
                    # Todos os jogadores estão na Safe Zone ou indisponíveis
                    Now := GetSimulationElapsedTime()
                    if (Now - LastNoTargetLogTime >= 5.0):
                        Diag("NAV nenhum jogador elegível fora da zona final")
                        set LastNoTargetLogTime = Now
                    Sleep(0.2)
            else:
                Now := GetSimulationElapsedTime()
                if (Now - LastMissingMonsterLogTime >= 5.0):
                    if (MonsterAgent?):
                        Diag("ERRO NAV NPC registrado, mas fort_character inativo ou sem navigatable")
                    else:
                        Diag("ERRO NAV MonsterAgent vazio; spawn não foi confirmado")
                    set LastMissingMonsterLogTime = Now
                Sleep(0.5)

    # --- WATCHDOG DE DESTRAVAMENTO (UNSTUCK) ---

    # Roda em paralelo com a perseguição: a cada 0,2 s vê se ele caiu pelo piso/terreno (volta na hora) e se
    # ficou parado StuckTime s (renova a ordem de navegação).
    StuckWatchdog()<suspends>:void =
        var Anchor : vector3 = vector3{}
        var StuckFor : float = 0.0
        var Replanned : logic = false
        Motion := npc_motion_tracker{}
        FallTracker.Reset()

        loop:
            Sleep(0.2)
            if (not ChaseActive?):
                break

            if (Agent := MonsterAgent?, Char := Agent.GetFortCharacter[], Char.IsActive[]):
                Pos := Char.GetTransform().Translation
                DistFromAnchor := Distance(Pos, Anchor)

                if (TorchManager.IsEnemyStunned[Agent]):
                    Motion.Reset()
                    set Anchor = Pos
                    set StuckFor = 0.0
                    FallTracker.Reset()
                else:
                    var Confined : logic = false
                    if (FindClosestPlayerOutsideSafeZone(Pos)?):
                        set Confined = Motion.Update(Pos, 0.2)
                    else:
                        Motion.Reset()
                        set StuckFor = 0.0
                        set Replanned = false
                        set Anchor = Pos
                    if (Confined?):
                        set StuckFor = StuckTime
                        Log("RECOVERY movimento confinado por 6 s")
                    # Fora do if: dentro da condição, um Update que responde "não caiu" seria desfeito (rollback do
                    # Verse) e o rastreador nunca guardaria o chão.
                    Fell := FallTracker.Update(Char, 0.2, FallMaxDrop, FallMaxAirTime, ?MinZ := FallMinZ)
                    if (Fell?):
                        RecoverFromFall(Char, Pos)
                        set StuckFor = 0.0
                        set Anchor = Char.GetTransform().Translation
                    else:
                        if (DistFromAnchor >= StuckMoveThreshold and not Confined?):
                            set Anchor = Pos
                            set StuckFor = 0.0
                            set Replanned = false
                        else:
                            set StuckFor += 0.2
                            if (Replanned?, StuckFor >= Max(6.0, StuckTime + 2.0)):
                                EmergencyRecover(Char)
                                set StuckFor = 0.0
                                set Replanned = false
                                Motion.Reset()
                                set Anchor = Char.GetTransform().Translation
                            else if (not Replanned?, StuckFor >= 2.0):
                                set Replanned = true
                                Log("Vilão travado por {StuckTime}s! Reiniciando ordem de navegação...")
                                if (Nav := Char.GetNavigatable[]):
                                    Nav.StopNavigation()
                                if (Target := FindClosestPlayerOutsideSafeZone(Pos)?):
                                    if (Nav := Char.GetNavigatable[]):
                                        Nav.SetMovementSpeedMultiplier(MonsterRunSpeedMultiplier)
                                        set NavigationOrdersIssued += 1
                                        set LastNavTarget = option{Target}
                                        set LastNavOrderTime = GetSimulationElapsedTime()
                                        Diag("WATCHDOG emitindo nova ordem NAV {NavigationOrdersIssued}")
                                        set NavigationPending = true
                                        set LastNavTarget = option{Target}
                                        set LastNavOrderTime = GetSimulationElapsedTime()
                                        spawn{ RunLoggedNavigation(Nav, Target, NavigationOrdersIssued) }

    # Caiu pelo piso/terreno: volta na hora para onde pisou ~1 s antes (longe da borda do navmesh onde caiu).
    # Sem ponto seguro, volta ao ponto de spawn. 3 quedas em 20 s = o jogador está num lugar sem caminho;
    # ele espera FallLoopHoldTime s antes de voltar a receber ordens.
    RecoverFromFall(Char : fort_character, FallPos : vector3)<suspends>:void =
        set FallRecoveries += 1
        Drop := FallTracker.LastDrop
        Dest := if (Safe := FallTracker.SafePosition[]) then Safe else MonsterSpawnPosition
        if (Nav := Char.GetNavigatable[]):
            Nav.StopNavigation()
        MaybeOffset := TeleportCharUp(Char, Dest, Char.GetTransform().Rotation, 150.0)
        if (MaybeOffset?):
            Log("Vilão CAIU em {VectorText(FallPos)} ({Drop} cm abaixo do chão; queda {FallRecoveries}); voltou para {VectorText(Dest)}")
        else:
            Log("ERRO vilão caiu em {VectorText(FallPos)} e a volta para {VectorText(Dest)} falhou")
        FallTracker.Seed(Char.GetTransform().Translation)
        set LastNavTarget = false
        Now := GetSimulationElapsedTime()
        if (Now - FallWindowStart > 20.0):
            set FallWindowStart = Now
            set FallsInWindow = 0
        set FallsInWindow += 1
        if (FallsInWindow >= 3):
            set NavHoldUntil = Now + FallLoopHoldTime
            set FallWindowStart = -100.0
            Log("Vilão caiu 3 vezes em 20 s; sem novas ordens por {FallLoopHoldTime}s")

    # ?ltimo recurso: somente pontos aprovados, sem mudar alvo nem encerrar a fase.
    EmergencyRecover(Char : fort_character)<suspends>:void =
        Pos := Char.GetTransform().Translation
        if (Dest := FindNpcRecoveryPoint(RecoveryPoints, GetPlayspace().GetPlayers(), Pos, Max(600.0, CatchDistance * 3.0))?):
            set NavigationRecovering = true
            set NavigationOrdersIssued += 1
            set NavigationPending = false
            if (Nav := Char.GetNavigatable[]):
                Nav.StopNavigation()
            Offset := TeleportCharUp(Char, Dest, Char.GetTransform().Rotation, 30.0)
            Sleep(0.3)
            Actual := Char.GetTransform().Translation
            if (Offset?, Abs(Actual.Z - Dest.Z) <= 60.0, Distance(Actual, Dest) <= 100.0):
                FallTracker.Seed(Actual)
                Log("RECOVERY emergency validated; continuing chase")
            else:
                Log("RECOVERY_FAIL destination refused or invalid final position")
            set LastNavTarget = false
            set NavHoldUntil = 0.0
            set NavigationRecovering = false
        else:
            Log("RECOVERY_FAIL no approved point away from players; route needs correction")

    # --- GAME OVER / CHECKPOINT RESET ---

    RunGameOver()<suspends>:void =
        if (GameOverRunning? or VictoryAchieved?):
            return
        set GameOverRunning = true
        set ChaseActive = false
        StopChaseEvent.Signal()

        Log("Executando sequência de Game Over...")
        Diag("GAMEOVER parando áudio, navegação e iniciando jumpscare")
        ChaseAudioPlayer.Stop()
        SpeedManager.SetChaseActive(false)

        # Congela e oculta o vilão imediatamente para não permanecer visível
        if (Agent := MonsterAgent?):
            TorchManager.CancelStun(Agent)
        if (Agent := MonsterAgent?, Char := Agent.GetFortCharacter[]):
            if (Nav := Char.GetNavigatable[]):
                Nav.StopNavigation()
            Char.PutInStasis(stasis_args{AllowTurning := false, AllowFalling := false, AllowEmotes := false})
            Char.Hide()

        # Despawna o monstro imediatamente
        MonsterSpawner.DespawnAll(false)
        MonsterSpawner.Disable()
        ParkMonsterSpawner()
        set MonsterAgent = false

        # Susto nos jogadores
        AllPlayers := GetPlayspace().GetPlayers()
        if (C := Coordinator?):
            C.BeginScareForAll()
        HideHUDTrigger.Trigger()
        # CSD em Visibility = Everyone: um único Play() toca para todos da sessão.
        # (Play(Agent) em loop com "Instigator Only" só aparecia para um jogador.)
        # Sem Stop/SetPlaybackFrame: a CSD termina com Completion State None, então Play() já começa do frame 0.
        JumpscareSequence.Play()
        Diag("GAMEOVER jumpscare enviado para {AllPlayers.Length} jogadores; despawnando NPC")

        for (Player : AllPlayers):
            if (Char := Player.GetFortCharacter[]):
                Char.PutInStasis(stasis_args{AllowTurning := false, AllowFalling := false, AllowEmotes := false})
                Char.Hide()

        # Teleporta ainda durante o susto (escondido e em stasis) para a câmera já voltar no checkpoint.
        Lead := Clamp(JumpscareTeleportLead, 0.0, JumpscareDuration)
        Sleep(JumpscareDuration - Lead)
        Diag("GAMEOVER teleportando {AllPlayers.Length} jogadores {Lead}s antes do fim do susto")

        # Teleporta todos de volta para o Checkpoint da sessão
        for (Player : AllPlayers):
            if (Char := Player.GetFortCharacter[]):
                if (Char.TeleportTo[StartCheckpointPosition, StartCheckpointRotation]):
                    Diag("GAMEOVER teleporte de retorno OK")
                else:
                    Diag("ERRO GAMEOVER teleporte de retorno falhou")

        Sleep(Lead)
        for (Player : AllPlayers):
            if (Char := Player.GetFortCharacter[]):
                Char.Heal(999.0)
                Char.Show()
                Char.ReleaseFromStasis()

        Diag("GAMEOVER chamando QuestHUDDevice.JumpToMainQuest(23)")
        QuestHUDDevice.JumpToMainQuest(23)
        Diag("GAMEOVER quest voltou à missão 23; reativando zona inicial")


        # Limpa jogadores da zona final e reativa a Start Zone para nova tentativa
        set SavedPlayersInEndZone = map{}
        ShowHUDTrigger.Trigger()
        if (C := Coordinator?):
            C.EndScareForAll()
        AmbientAudioPlayer.Play()

        StartChaseMutator.Enable()
        set GameOverRunning = false
        Log("Reset concluído. Jogadores prontos no checkpoint para nova tentativa.")

    # --- END CHASE MUTATOR ZONE & VITÓRIA ---

    OnPlayerEnteredEndZone(Agent : agent):void =
        if (not player[Agent]):
            return
        if (not ChaseActive? or VictoryAchieved?):
            return

        if (Player := player[Agent]):
            if (set SavedPlayersInEndZone[Player] = true) {}
            Log("Jogador entrou na End Chase Mutator Zone! Checando se todos chegaram...")

            # Verifica se todos os jogadores conectados na sessão estão na EndZone
            AllPlayers := GetPlayspace().GetPlayers()
            var AllArrived : logic = true
            for (P : AllPlayers):
                if (not SavedPlayersInEndZone[P]?):
                    set AllArrived = false

            if (AllArrived?):
                Log("TODOS OS JOGADORES CHEGARAM NA SAFE ZONE! Concluindo perseguição com vitória!")
                spawn{ ConcludeChaseVictory() }
            else:
                Diag("FIM aguardando outros jogadores na zona final")


    ConcludeChaseVictory()<suspends>:void =
        Diag("VITÓRIA iniciando despawn, cutscene final, teleporte e tracker 24")
        set VictoryAchieved = true
        set ChaseActive = false
        StopChaseEvent.Signal()

        # 1. Elimina/despawna o vilão
        if (Agent := MonsterAgent?):
            TorchManager.CancelStun(Agent)
        MonsterSpawner.DespawnAll(false)
        MonsterSpawner.Disable()
        ParkMonsterSpawner()
        set MonsterAgent = false

        # 2. Para a música de perseguição, retoma ambiente e volta à velocidade normal
        ChaseAudioPlayer.Stop()
        AmbientAudioPlayer.Play()
        SpeedManager.SetChaseActive(false)

        # 3. Teleporta todos ao checkpoint final ANTES da cutscene e congela durante ela
        HideHUDTrigger.Trigger()
        AllPlayers := GetPlayspace().GetPlayers()
        for (Player : AllPlayers, PlayerAgent := agent[Player]):
            SuccessCheckpointDevice.Register(PlayerAgent)
            if (Char := Player.GetFortCharacter[]):
                if (Char.TeleportTo[SuccessCheckpointPosition, SuccessCheckpointRotation]):
                    Diag("VITÓRIA teleporte ao checkpoint final OK")
                else:
                    Diag("ERRO VITÓRIA teleporte ao checkpoint final falhou")
                Char.PutInStasis(stasis_args{AllowTurning := false, AllowFalling := false, AllowEmotes := false})

        # 4. Cutscene de encerramento (Completion State = None, para a câmera voltar ao jogador)
        EndChaseCutscene.Play()
        Diag("VITÓRIA cutscene final Play() chamado; aguardando {EndChaseDuration}s")
        Sleep(EndChaseDuration)

        # 5. Devolve o controle sem depender do OnStopped da CSD
        for (Player : GetPlayspace().GetPlayers()):
            if (Char := Player.GetFortCharacter[]):
                Char.ReleaseFromStasis()
        ShowHUDTrigger.Trigger()
        Diag("VITÓRIA jogadores liberados e HUD restaurado")

        # 6. Conclui a Missão 24 ("Run!!!") para todos os jogadores
        for (Player : GetPlayspace().GetPlayers(), PlayerAgent := agent[Player]):
            Mission24Tracker.Complete(PlayerAgent)

        Log("Vitória na perseguição! Tracker da Missão 24 concluído e Missão 25 iniciada.")

    # --- GERENCIAMENTO DE CONEXÃO DE JOGADORES ---

    OnPlayerAdded(Player : player):void =
        Diag("SESSÃO jogador entrou; chase={LogicText(ChaseActive)}")
        if (ChaseActive?, PlayerAgent := agent[Player]):
            # Se entrar durante a perseguição, registra no checkpoint e inclui na perseguição
            Mission24Tracker.Assign(PlayerAgent)

    OnPlayerRemoved(Player : player):void =
        Diag("SESSÃO jogador saiu; removendo estado da zona final")
        var NewMap : [player]logic = map{}
        for (Key -> Value : SavedPlayersInEndZone, Key <> Player):
            if (set NewMap[Key] = Value) {}
        set SavedPlayersInEndZone = NewMap

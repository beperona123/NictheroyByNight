using { /Fortnite.com/AI }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Game }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/Diagnostics }

# Gerenciador da perseguição do Nocturne no ritual do MAC (Ato Final).
# Baseado na arquitetura do vampire_chase_manager, adaptado para controle por gatilhos do ritual.
ritual_chase_manager := class(creative_device):

    @editable DiagNavigationChase : logic = false
    @editable DiagNavigationRoutes : logic = false
    @editable DiagRoutePoints : []vector3 = array{}
    @editable DiagRouteRepeats : int = 1
    @editable DiagRouteWalk : logic = false
    @editable DiagRouteSpeed : float = 1.0

    # --- CONTROLE POR GATILHO ---
    @editable StartChaseTrigger : trigger_device = trigger_device{}
    @editable StopChaseTrigger : trigger_device = trigger_device{}

    # --- VILÃO NPC ---
    @editable MonsterSpawner : npc_spawner_device = npc_spawner_device{}
    @editable MonsterSpawnTransform : vector3 = vector3{}
    @editable MonsterRunSpeedMultiplier : float = 0.7
    @editable CatchDistance : float = 180.0
    @editable RecoveryPoints : []vector3 = array{}
    @editable StuckTime : float = 4.0
    @editable StuckMoveThreshold : float = 60.0
    # Queda pelo piso (ver npc_safety.verse): mais que isto em cm abaixo do último chão = caiu; ele volta na
    # hora para onde pisou ~1 s antes.
    @editable FallMaxDrop : float = 100.0
    @editable FallMaxAirTime : float = 1.0
    # Rede extra: centro do monstro abaixo deste Z = caiu, mesmo sem referência de chão. 0 = desligado.
    # MAC 2º andar: piso 3226, centro em pé ~3316 -> 3250.
    @editable FallMinZ : float = 0.0
    # 3 quedas em 20 s (jogador parado num lugar sem caminho): fica sem novas ordens por este tempo.
    @editable FallLoopHoldTime : float = 4.0

    # --- CHECKPOINT & SUSTO (GAME OVER) ---
    @editable CheckpointDevice : player_checkpoint_device = player_checkpoint_device{}
    @editable CheckpointUpOffset : float = 100.0
    # Limites verticais (Z) aceitáveis para o 2º andar do MAC. Se 0.0, a validação de faixa é desativada.
    # Exemplo: MinZ = 3200.0, MaxZ = 3500.0 para garantir que o jogador nunca suba para o 3º andar.
    @editable TeleportMinZ : float = 0.0
    @editable TeleportMaxZ : float = 0.0
    # Deslocamento horizontal em círculo para cada jogador adicional não colidir no mesmo ponto
    @editable PlayerSpawnSpreadRadius : float = 120.0
    @editable JumpscareSequence : cinematic_sequence_device = cinematic_sequence_device{}
    @editable JumpscareDuration : float = 3.0
    # Quantos segundos antes do fim do susto o jogador é teleportado ao checkpoint.
    @editable JumpscareTeleportLead : float = 0.5
    # Quantos segundos antes do fim do susto o vilão volta a spawnar (ainda escondido pelo susto).
    @editable GameOverSpawnLeadTime : float = 0.5
    @editable ScreamAudioPlayer : audio_player_device = audio_player_device{}

    # --- ÁUDIO E HUD TRIGGERS ---
    @editable ChaseAudioPlayer : audio_player_device = audio_player_device{}
    @editable AmbientAudioPlayer : audio_player_device = audio_player_device{}
    @editable HideHUDTrigger : trigger_device = trigger_device{}
    @editable ShowHUDTrigger : trigger_device = trigger_device{}
    @editable DiagnosticLogs : logic = true

    # --- VELOCIDADE DOS JOGADORES (corrida da quest + boost da loja) ---
    @editable SpeedManager : player_speed_manager_device = player_speed_manager_device{}

    # --- FLUXO DE CUTSCENES E FINAL (ATO FINAL) ---
    @editable RescueCutscene : cinematic_sequence_device = cinematic_sequence_device{}
    @editable RescueCutsceneDuration : float = 9.1
    @editable TeleportLeadTime : float = 1.0
    # Quantos segundos antes do fim da LS_FreeFather o vilão spawna e a perseguição começa.
    @editable MonsterSpawnLeadTime : float = 1.0
    @editable FinalCutscene : cinematic_sequence_device = cinematic_sequence_device{}
    @editable FinalCutsceneDuration : float = 38.8
    @editable FinalAreaCheckpoint : player_checkpoint_device = player_checkpoint_device{}
    @editable FinalAreaHoldTime : float = 20.0
    @editable EndGameDevice : end_game_device = end_game_device{}
    @editable EndPlayerRef : ?player_reference_device = false
    @editable TorchManager : torch_manager_device = torch_manager_device{}
    # Fecha qualquer UI aberta (inventário, documento, terminal...) antes do susto.
    @editable Coordinator : ?modal_ui_coordinator = false
    # Puzzle das cruzes: volta às posições iniciais no game over.
    @editable CrossRitual : ?cross_ritual_device = false

    # --- ESTADO INTERNO ---
    var MonsterAgent : ?agent = false
    var MonsterGeneration : int = 0
    var StartChaseStarted : logic = false
    var ChaseActive : logic = false
    var GameOverRunning : logic = false
    var VictoryAchieved : logic = false
    var FinalFlowStarted : logic = false
    var NavigationRecovering : logic = false
    var NavigationPending : logic = false
    var NavigationOrdersIssued : int = 0
    var NavigationResultsReceived : int = 0
    var LastNavigationSummaryTime : float = 0.0
    var LastMissingMonsterLogTime : float = 0.0
    var LastNoTargetLogTime : float = 0.0
    var LastNavTarget : ?agent = false
    var LastNavOrderTime : float = -100.0
    FallTracker : npc_fall_tracker = npc_fall_tracker{}
    var FallRecoveries : int = 0
    var FallWindowStart : float = -100.0
    var FallsInWindow : int = 0
    var NavHoldUntil : float = 0.0

    var CheckpointPosition : vector3 = vector3{}
    var CheckpointRotation : rotation = IdentityRotation()
    var MonsterActualSpawnPosition : vector3 = vector3{}
    var MonsterActualSpawnRotation : rotation = IdentityRotation()

    StopChaseEvent : event() = event(){}

    Log(Msg : string):void =
        Print("[RitualChase] {Msg}")

    Diag(Msg : string):void =
        if (DiagnosticLogs?):
            Print("[RitualChase][DIAG t={GetSimulationElapsedTime()}] {Msg}", ?Duration := 0.0)

    VectorText(V : vector3):string = "({V.X}, {V.Y}, {V.Z})"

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
        # Cache do checkpoint de teleporte (com deslocamento vertical seguro)
        CPTransform := CheckpointDevice.GetTransform()
        set CheckpointPosition = CPTransform.Translation + vector3{X := 0.0, Y := 0.0, Z := CheckpointUpOffset}
        set CheckpointRotation = CPTransform.Rotation

        # Posição e rotação reais do spawner na ilha (se MonsterSpawnTransform não tiver sido setado manualmente)
        SpawnerTransform := MonsterSpawner.GetTransform()
        set MonsterActualSpawnPosition = if (MonsterSpawnTransform.X = 0.0 and MonsterSpawnTransform.Y = 0.0 and MonsterSpawnTransform.Z = 0.0) then SpawnerTransform.Translation else MonsterSpawnTransform
        set MonsterActualSpawnRotation = SpawnerTransform.Rotation

        MonsterSpawner.Disable()

        if (DiagNavigationRoutes? or DiagNavigationChase?):
            Sleep(10.0)
            for (P : GetPlayspace().GetPlayers(), C := P.GetFortCharacter[]):
                PlayerOffset := TeleportCharUp(C, CheckpointPosition, C.GetTransform().Rotation, 100.0)
            Sleep(5.0)
            SpawnMonster()
            if (DiagNavigationChase?):
                for (P : GetPlayspace().GetPlayers(), C := P.GetFortCharacter[]):
                    C.ReleaseFromStasis()
                StartChase()
                return
            if (A := MonsterAgent?, C := A.GetFortCharacter[]):
                RunNpcRouteTest(C, "ritual_chase_manager", DiagRoutePoints, DiagRouteRepeats, DiagRouteWalk, DiagRouteSpeed)
            MonsterSpawner.DespawnAll(false)
            MonsterSpawner.Disable()
            return

        StartChaseTrigger.TriggeredEvent.Subscribe(OnStartChaseTriggered)
        StopChaseTrigger.TriggeredEvent.Subscribe(OnStopChaseTriggered)

        ChaseAudioPlayer.Stop()
        AmbientAudioPlayer.Play()
        Log("Ritual Chase Manager inicializado e pronto.")

    # Teleporte robusto: tenta pequenas variações de Z (até MaxStep unidades) e verifica se o jogador
    # aterrissou dentro da faixa de Z esperada do 2º andar (TeleportMinZ e TeleportMaxZ).
    # Se falhar ou subir demais (indo pro 3º andar), tenta com pequenos offsets horizontais em leque.
    RobustTeleportPlayer(Char : fort_character, TargetPos : vector3, Rot : rotation)<suspends>:logic =
        AngleOffsets : []float = array{0.0, 45.0, -45.0, 90.0, -90.0, 135.0, -135.0, 180.0}
        Radii : []float = array{0.0, 60.0, 120.0, 180.0}

        for (Radius : Radii):
            for (Deg : AngleOffsets):
                AngleRad := DegreesToRadians(Deg)
                CandidatePos := TargetPos + vector3{
                    X := Radius * Cos(AngleRad),
                    Y := Radius * Sin(AngleRad),
                    Z := 0.0
                }

                # Tenta subir de 10 em 10 cm até no máximo 100 cm (evita empurrar o jogador para o teto/3º andar)
                var OffsetZ : float = 0.0
                loop:
                    if (OffsetZ > 100.0):
                        break

                    TryLocation := CandidatePos + vector3{X := 0.0, Y := 0.0, Z := OffsetZ}
                    if (Char.TeleportTo[TryLocation, Rot]):
                        ActualZ := Char.GetTransform().Translation.Z
                        # Se configurados MinZ/MaxZ, valida se o jogador não foi jogado para o 3º andar
                        if (TeleportMinZ > 0.0 and ActualZ < TeleportMinZ):
                            Diag("Teleporte atingiu Z={ActualZ} abaixo do minimo {TeleportMinZ}, tentando nova posicao...")
                        else if (TeleportMaxZ > 0.0 and ActualZ > TeleportMaxZ):
                            Diag("Teleporte atingiu Z={ActualZ} acima do maximo (3º andar) {TeleportMaxZ}, tentando nova posicao...")
                        else:
                            Diag("RobustTeleport OK em {VectorText(Char.GetTransform().Translation)} (OffsetZ: {OffsetZ}, Radius: {Radius})")
                            return true

                    set OffsetZ += 10.0

        # Fallback de emergência caso nenhum raio encontre espaço: tenta no ponto base direto
        Diag("AVISO: RobustTeleport esgotou candidatos; tentando subida direta no ponto base...")
        var FallbackOffset : float = 0.0
        loop:
            if (FallbackOffset > 150.0):
                return false
            if (Char.TeleportTo[TargetPos + vector3{X := 0.0, Y := 0.0, Z := FallbackOffset}, Rot]):
                return true
            set FallbackOffset += 10.0

    # Calcula uma posição base espalhada para cada jogador para evitar colisão mútua na chegada
    GetPlayerSlotPosition(BasePos : vector3, PlayerIndex : int, TotalPlayers : int):vector3 =
        if (PlayerIndex = 0 or TotalPlayers <= 1):
            return BasePos
        AngleDeg := (360.0 / (TotalPlayers * 1.0)) * (PlayerIndex * 1.0)
        AngleRad := DegreesToRadians(AngleDeg)
        return BasePos + vector3{
            X := PlayerSpawnSpreadRadius * Cos(AngleRad),
            Y := PlayerSpawnSpreadRadius * Sin(AngleRad),
            Z := 0.0
        }

    # --- INÍCIO DO CHASE ---

    OnStartChaseTriggered(MaybeAgent : ?agent):void =
        if (StartChaseStarted? or ChaseActive? or GameOverRunning? or VictoryAchieved?):
            return
        set StartChaseStarted = true
        Log("Gatilho de início do chase recebido. Iniciando sequência...")
        spawn{ RunStartChaseFlow() }

    RunStartChaseFlow()<suspends>:void =
        if (PlayerRef := EndPlayerRef?):
            for (Player : GetPlayspace().GetPlayers()):
                PlayerRef.Register(Player)
            PlayerRef.Activate()

        Sleep(0.2)

        # 1. Toca a cutscene de resgate do pai
        Log("Iniciando cutscene de resgate (LS_FreeFather, {RescueCutsceneDuration}s)...")
        RescueCutscene.Play()

        # Durante a cutscene todos ficam invisíveis e em stasis; só voltam depois do teleporte.
        for (Player : GetPlayspace().GetPlayers()):
            if (Char := Player.GetFortCharacter[]):
                Char.PutInStasis(stasis_args{AllowTurning := false, AllowFalling := false, AllowEmotes := false})
                Char.Hide()

        # Teleporte e spawn correm em paralelo, cada um com sua antecedência em relação ao fim da cutscene.
        sync:
            if (CR := CrossRitual?):
                CR.ResetCrosses()
            TeleportPlayersAfterRescue()
            SpawnMonsterAfterRescue()
            

    TeleportPlayersAfterRescue()<suspends>:void =
        Lead := Clamp(TeleportLeadTime, 0.0, RescueCutsceneDuration)
        Sleep(RescueCutsceneDuration - Lead)
        if (VictoryAchieved?):
            return

        # Registra e teleporta todos os jogadores para a entrada do 2º andar do MAC
        AllPlayers := GetPlayspace().GetPlayers()
        Log("Teleportando {AllPlayers.Length} jogador(es) para a entrada do 2º andar do MAC...")
        for (Idx -> Player : AllPlayers):
            TargetSlot := GetPlayerSlotPosition(CheckpointPosition, Idx, AllPlayers.Length)
            if (Char := Player.GetFortCharacter[]):
                Teleported := RobustTeleportPlayer(Char, TargetSlot, CheckpointRotation)
                if (Teleported?):
                    Diag("START teleporte ao checkpoint OK para jogador {Idx + 1}")
                else:
                    Log("ERRO START teleporte ao checkpoint falhou para jogador {Idx + 1}")
                Char.Show()
                Char.ReleaseFromStasis()
            if (PlayerAgent := agent[Player]):
                CheckpointDevice.Register(PlayerAgent)

    SpawnMonsterAfterRescue()<suspends>:void =
        Lead := Clamp(MonsterSpawnLeadTime, 0.0, RescueCutsceneDuration)
        Sleep(RescueCutsceneDuration - Lead)
        if (VictoryAchieved?):
            return
        Log("Spawnando Nocturne na arena do ritual ({Lead}s antes do fim da LS_FreeFather)...")
        SpawnMonster()
        StartChase()

    # Música, velocidade dos jogadores e loop de perseguição (logo após cada spawn do vilão).
    StartChase():void =
        AmbientAudioPlayer.Stop()
        ChaseAudioPlayer.Play()
        SpeedManager.SetChaseActive(true)
        set ChaseActive = true
        set NavigationOrdersIssued = 0
        set NavigationResultsReceived = 0
        set LastNavigationSummaryTime = GetSimulationElapsedTime()
        Log("Perseguição do ritual iniciada!")
        spawn{ RunRelentlessChaseLoop() }

    # --- PARADA DO CHASE (RITUAL COMPLETO) ---

    OnStopChaseTriggered(MaybeAgent : ?agent):void =
        set VictoryAchieved = true
        set ChaseActive = false
        StopChaseEvent.Signal()

        Log("Ritual resolvido! Encerrando perseguição...")
        # Despawna o vilão
        if (Agent := MonsterAgent?):
            TorchManager.CancelStun(Agent)
        MonsterSpawner.DespawnAll(false)
        MonsterSpawner.Disable()
        set MonsterAgent = false

        # Restaura áudio e velocidade normal
        ChaseAudioPlayer.Stop()
        AmbientAudioPlayer.Play()
        SpeedManager.SetChaseActive(false)
        Log("Vilão despawnado com sucesso.")

        if (not FinalFlowStarted?):
            set FinalFlowStarted = true
            spawn{ RunFinalFlow() }

    # --- FLUXO FINAL (CUTSCENE -> ÁREA FINAL -> END GAME) ---

    RunFinalFlow()<suspends>:void =
        Log("Iniciando fluxo final (Cutscene -> Área Final -> End Game)...")
        HideHUDTrigger.Trigger()

        if (PlayerRef := EndPlayerRef?):
            for (Player : GetPlayspace().GetPlayers()):
                PlayerRef.Register(Player)
            PlayerRef.Activate()

        Sleep(0.2)

        FinalCutscene.Play()

        # Durante a cutscene final todos ficam invisíveis e em stasis; só voltam depois do teleporte.
        for (Player : GetPlayspace().GetPlayers()):
            if (Char := Player.GetFortCharacter[]):
                Char.PutInStasis(stasis_args{AllowTurning := false, AllowFalling := false, AllowEmotes := false})
                Char.Hide()

        CutsceneWait := if (FinalCutsceneDuration > TeleportLeadTime) then FinalCutsceneDuration - TeleportLeadTime else 0.0
        if (CutsceneWait > 0.0):
            Sleep(CutsceneWait)

        FACenter := FinalAreaCheckpoint.GetTransform()
        FinalPos := FACenter.Translation + vector3{X := 0.0, Y := 0.0, Z := CheckpointUpOffset}
        FinalRot := FACenter.Rotation

        AllPlayers := GetPlayspace().GetPlayers()
        Log("Teleportando {AllPlayers.Length} jogador(es) para a área final...")
        for (Player : AllPlayers):
            if (Char := Player.GetFortCharacter[]):
                Teleported := RobustTeleportPlayer(Char, FinalPos, FinalRot)
                if (Teleported?):
                    Diag("FINAL teleporte para a área final OK")
                else:
                    Log("ERRO FINAL teleporte para a área final falhou")
                Char.Show()
                Char.ReleaseFromStasis()
            if (PlayerAgent := agent[Player]):
                FinalAreaCheckpoint.Register(PlayerAgent)

        LeadDelay := if (TeleportLeadTime > 0.0) then TeleportLeadTime else 0.0
        if (LeadDelay > 0.0):
            Sleep(LeadDelay)

        ShowHUDTrigger.Trigger()
        # Sem End Game: a partida não termina, os jogadores ficam na área final.
        Log("Jogadores na área final. Fim do fluxo final.")

    # --- SPAWN DO VILÃO ---

    SpawnMonster()<suspends>:void =
        set NavigationOrdersIssued += 1
        set NavigationPending = false
        set NavigationRecovering = false
        set LastNavTarget = false
        set MonsterGeneration += 1
        set MonsterAgent = false
        set NavHoldUntil = 0.0
        set FallsInWindow = 0
        Diag("SPAWN geração={MonsterGeneration}; posição={VectorText(MonsterSpawnTransform)}")
        MonsterSpawner.Enable()
        MonsterSpawner.Reset()

        SpawnPos := MonsterActualSpawnPosition
        SpawnRot := MonsterActualSpawnRotation
        MaybeAgent := MonsterSpawner.SpawnAt(FromVector3(SpawnPos), ?Rotation := option{FromRotation(SpawnRot)})
        if (SpawnAgent := MaybeAgent?):
            set MonsterAgent = option{SpawnAgent}
            Log("Vilão spawnado na posição configurada!")
            # O SpawnAt põe o NPC no piso de cima quando há outro andar acima do alvo (provado no MAC em
            # 2026-11-02); o TeleportTo põe no lugar certo.
            if (SpawnChar := SpawnAgent.GetFortCharacter[]):
                Before := SpawnChar.GetTransform().Translation
                MaybeOffset := TeleportCharUp(SpawnChar, SpawnPos, SpawnRot, 150.0)
                if (MaybeOffset?):
                    Diag("SPAWN teleportado para o ponto de spawn; SpawnAt tinha posto em {VectorText(Before)}; agora {VectorText(SpawnChar.GetTransform().Translation)}")
                else:
                    Log("ERRO SPAWN TeleportTo para o ponto de spawn falhou; ficou em {VectorText(Before)}")
        else:
            Log("AVISO: SpawnAt retornou vazio; tentando Spawn() padrão do spawner")
            MonsterSpawner.Spawn()
            Agents := MonsterSpawner.GetAgents()
            if (FirstAgent := Agents[0]):
                set MonsterAgent = option{FirstAgent}
                if (FirstChar := FirstAgent.GetFortCharacter[]):
                    MaybeOffset := TeleportCharUp(FirstChar, SpawnPos, SpawnRot, 150.0)
                    if (not MaybeOffset?):
                        Log("ERRO SPAWN fallback: TeleportTo para o ponto de spawn falhou")
            else:
                Diag("ERRO SPAWN fallback não encontrou agente")

    # --- LOOP DE PERSEGUIÇÃO ---

    RunRelentlessChaseLoop()<suspends>:void =
        Diag("CHASE loop e watchdog iniciados")
        race:
            StopChaseEvent.Await()
            StuckWatchdog()
            ChaseWorker()
        Diag("CHASE loop encerrado; ordens={NavigationOrdersIssued}, resultados={NavigationResultsReceived}")

    FindClosestPlayer(MonsterPos : vector3)<transacts>:?agent =
        var BestPlayer : ?agent = false
        var BestDist : float = 100000000.0

        for (Player : GetPlayspace().GetPlayers()):
            if (Char := Player.GetFortCharacter[], Char.IsActive[]):
                Dist := Distance(MonsterPos, Char.GetTransform().Translation)
                if (Dist < BestDist):
                    set BestDist = Dist
                    set BestPlayer = option{agent[Player]}
        return BestPlayer

    ChaseWorker()<suspends>:void =
        loop:
            Sleep(0.15)
            if (not ChaseActive? or VictoryAchieved?):
                break

            if:
                Agent := MonsterAgent?
                MonsterChar := Agent.GetFortCharacter[]
                MonsterChar.IsActive[]
                Nav := MonsterChar.GetNavigatable[]
            then:
                MonsterPos := MonsterChar.GetTransform().Translation

                if (TorchManager.IsEnemyStunned[Agent]):
                    # Vilão atordoado pela tocha: não captura e não persegue
                    Sleep(0.15)
                else if (TargetAgent := FindClosestPlayer(MonsterPos)?):
                    if (TargetChar := TargetAgent.GetFortCharacter[], TargetChar.IsActive[]):
                        Dist := Distance(MonsterPos, TargetChar.GetTransform().Translation)

                        # Captura por proximidade
                        if (Dist <= CatchDistance):
                            Diag("CAPTURA distância={Dist}, limite={CatchDistance}; NPC={VectorText(MonsterPos)}; jogador={VectorText(TargetChar.GetTransform().Translation)}")
                            Log("Nocturne capturou um jogador! Disparando Game Over...")
                            Nav.StopNavigation()
                            spawn{ RunGameOver() }
                            break

                        # Mesmo ritmo e mesma navegação do chase pós-praia (exceto na pausa depois de quedas seguidas)
                        Now := GetSimulationElapsedTime()
                        SameTarget := if (Prev := LastNavTarget?, Prev = TargetAgent) then true else false
                        if (not NavigationRecovering?, Now >= NavHoldUntil, not SameTarget? or (not NavigationPending? and Now - LastNavOrderTime >= 0.5)):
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
                    Now := GetSimulationElapsedTime()
                    if (Now - LastNoTargetLogTime >= 5.0):
                        Diag("NAV nenhum jogador elegível")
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

    # Roda em paralelo com a perseguição: a cada 0,2 s vê se ele caiu pelo piso (volta na hora) e se ficou
    # parado StuckTime s (renova a ordem de navegação).
    StuckWatchdog()<suspends>:void =
        var Anchor : vector3 = vector3{}
        var StuckFor : float = 0.0
        var Replanned : logic = false
        Motion := npc_motion_tracker{}
        FallTracker.Reset()

        loop:
            Sleep(0.2)
            if (not ChaseActive? or VictoryAchieved?):
                break

            if (Agent := MonsterAgent?, Char := Agent.GetFortCharacter[], Char.IsActive[]):
                Pos := Char.GetTransform().Translation
                if (TorchManager.IsEnemyStunned[Agent]):
                    Motion.Reset()
                    set StuckFor = 0.0
                    set Replanned = false
                    set Anchor = Pos
                    FallTracker.Reset()
                else:
                    var Confined : logic = false
                    if (FindClosestPlayer(Pos)?):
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
                        DistFromAnchor := Distance(Pos, Anchor)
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
                                Log("RECOVERY replan after 2s without movement")
                                if (Nav := Char.GetNavigatable[]):
                                    Nav.StopNavigation()
                                if (Target := FindClosestPlayer(Pos)?):
                                    if (Nav := Char.GetNavigatable[]):
                                        Nav.SetMovementSpeedMultiplier(MonsterRunSpeedMultiplier)
                                        set NavigationOrdersIssued += 1
                                        Diag("WATCHDOG emitindo nova ordem NAV {NavigationOrdersIssued}")
                                        set NavigationPending = true
                                        set LastNavTarget = option{Target}
                                        set LastNavOrderTime = GetSimulationElapsedTime()
                                        spawn{ RunLoggedNavigation(Nav, Target, NavigationOrdersIssued) }

    # Caiu pelo piso: volta na hora para onde pisou ~1 s antes (longe da borda do navmesh onde caiu). Sem
    # ponto seguro, volta ao ponto de spawn da arena. 3 quedas em 20 s = o jogador está num lugar sem
    # caminho; ele espera FallLoopHoldTime s antes de voltar a receber ordens.
    RecoverFromFall(Char : fort_character, FallPos : vector3)<suspends>:void =
        set FallRecoveries += 1
        Drop := FallTracker.LastDrop
        Dest := if (Safe := FallTracker.SafePosition[]) then Safe else MonsterActualSpawnPosition
        if (Nav := Char.GetNavigatable[]):
            Nav.StopNavigation()
        MaybeOffset := TeleportCharUp(Char, Dest, Char.GetTransform().Rotation, 150.0)
        if (MaybeOffset?):
            Log("Nocturne CAIU pelo piso em {VectorText(FallPos)} ({Drop} cm abaixo do chão; queda {FallRecoveries}); voltou para {VectorText(Dest)}")
        else:
            Log("ERRO Nocturne caiu em {VectorText(FallPos)} e a volta para {VectorText(Dest)} falhou")
        FallTracker.Seed(Char.GetTransform().Translation)
        Now := GetSimulationElapsedTime()
        if (Now - FallWindowStart > 20.0):
            set FallWindowStart = Now
            set FallsInWindow = 0
        set FallsInWindow += 1
        if (FallsInWindow >= 3):
            set NavHoldUntil = Now + FallLoopHoldTime
            set FallWindowStart = -100.0
            Log("Nocturne caiu 3 vezes em 20 s; sem novas ordens por {FallLoopHoldTime}s")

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

    # --- GAME OVER / RESPAWN NO CHECKPOINT ---

    RunGameOver()<suspends>:void =
        if (GameOverRunning? or VictoryAchieved?):
            return
        set GameOverRunning = true
        set ChaseActive = false
        StopChaseEvent.Signal()

        Log("Executando sequência de Game Over no ritual...")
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
        set MonsterAgent = false

        # Susto nos jogadores: fecha qualquer UI aberta antes da cutscene.
        AllPlayers := GetPlayspace().GetPlayers()
        if (C := Coordinator?):
            C.BeginScareForAll()
        HideHUDTrigger.Trigger()
        # CSD em Visibility = Everyone: um único Play() toca para todos da sessão.
        # (Play(Agent) em loop com "Instigator Only" só aparecia para um jogador.)
        JumpscareSequence.Play()
        ScreamAudioPlayer.Play()

        for (Player : AllPlayers):
            if (Char := Player.GetFortCharacter[]):
                Char.PutInStasis(stasis_args{AllowTurning := false, AllowFalling := false, AllowEmotes := false})
                Char.Hide()

        # Vilão e teleporte acontecem ainda durante o susto, cada um com sua antecedência.
        sync:
            TeleportPlayersAfterJumpscare(AllPlayers)
            RespawnMonsterAfterJumpscare()

        set GameOverRunning = false

    TeleportPlayersAfterJumpscare(AllPlayers : []player)<suspends>:void =
        Lead := Clamp(JumpscareTeleportLead, 0.0, JumpscareDuration)
        Sleep(JumpscareDuration - Lead)

        # Cruzes voltam ao estado inicial enquanto a tela ainda está no susto.
        if (CR := CrossRitual?):
            CR.ResetCrosses()

        # Teleporta todos de volta para o Checkpoint da arena
        for (Idx -> Player : AllPlayers):
            TargetSlot := GetPlayerSlotPosition(CheckpointPosition, Idx, AllPlayers.Length)
            if (Char := Player.GetFortCharacter[]):
                Teleported := RobustTeleportPlayer(Char, TargetSlot, CheckpointRotation)
                if (not Teleported?):
                    Log("ERRO GAME OVER teleporte ao checkpoint falhou para jogador {Idx + 1}")
                Char.Heal(999.0)
                Char.Show()
                Char.ReleaseFromStasis()

        ShowHUDTrigger.Trigger()
        if (C := Coordinator?):
            C.EndScareForAll()
        Log("Jogadores respawnados no Sanctum Checkpoint.")

    RespawnMonsterAfterJumpscare()<suspends>:void =
        Lead := Clamp(GameOverSpawnLeadTime, 0.0, JumpscareDuration)
        Sleep(JumpscareDuration - Lead)
        # Se o ritual ainda não foi resolvido, Nocturne volta a perseguir
        if (VictoryAchieved?):
            AmbientAudioPlayer.Play()
            return
        Log("Nocturne reaparece para continuar a caçada ({Lead}s antes do fim do susto)!")
        SpawnMonster()
        StartChase()

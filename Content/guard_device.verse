using { /Fortnite.com/AI }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Game }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /Verse.org/Assets }
using { /Verse.org }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/Diagnostics }

# Uma rotina = sequência de AI Patrol Path Nodes percorrida em ordem.
guard_routine := class<concrete>:
    @editable Waypoints : []ai_patrol_path_device = array{}

# Um guarda: spawna 1 NPC pelo Spawner e controla navegação e visão.
# Animação: só o Anim Preset do personagem (idle/walk). Anim do Verse (PlayAnimationController)
# NÃO pode tocar enquanto ele navega: ela aborta o NavigateTo (volta Unreachable) e vice-versa.
# Quem ativa/reseta é o guard_area_device; o game over é do guard_game_manager.
guard_device := class(creative_device):

    @editable DiagNavigationRoutes : logic = false
    @editable DiagRoutePoints : []vector3 = array{}
    @editable DiagRouteRepeats : int = 1
    @editable DiagRouteWalk : logic = false
    @editable DiagRouteSpeed : float = 1.0

    @editable GuardName : string = "Guard 01"
    @editable Spawner : npc_spawner_device = npc_spawner_device{}
    @editable Vision : perception_trigger_device = perception_trigger_device{}
    @editable Routines : []guard_routine = array{}
    @editable ScareSequence : cinematic_sequence_device = cinematic_sequence_device{}
    @editable ScareDuration : float = 4.0
    @editable TeleportVFXOut : vfx_spawner_device = vfx_spawner_device{}
    @editable TeleportVFXIn : vfx_spawner_device = vfx_spawner_device{}

    @editable IdleMin : float = 2.0
    @editable IdleMax : float = 5.0
    @editable WalkSpeedMultiplier : float = 0.85
    @editable RunSpeedMultiplier : float = 1.25
    @editable ReachRadius : float = 100.0
    @editable ViewDistance : float = 2500.0
    @editable ViewHalfAngle : float = 50.0
    @editable LoseDistance : float = 4000.0
    @editable LoseSightTime : float = 10.0
    @editable CatchDistance : float = 180.0
    @editable HidingEjectDistance : float = 400.0
    # Olho (perception trigger) a partir do centro da cápsula. Precisa ficar FORA do corpo: com 30 cm à frente
    # ele ficava dentro da cápsula e não via ninguém (0/10); com 60 cm ou mais, 10/10 (teste de 2026-11-02).
    @editable VisionUpOffset : float = 75.0
    @editable VisionForwardOffset : float = 80.0
    @editable StuckTime : float = 5.0
    @editable StuckMoveThreshold : float = 50.0
    # Queda pelo piso (ver npc_safety.verse): mais que isto em cm abaixo do último chão = caiu; ele volta para
    # onde pisou ~1 s antes e pula o waypoint atual.
    @editable FallMaxDrop : float = 100.0
    @editable FallMaxAirTime : float = 1.0
    # Rede extra: centro do guarda abaixo deste Z = caiu, mesmo sem referência de chão. 0 = desligado.
    # MAC 1º andar: piso 2963, centro em pé ~3053 -> 2990.
    @editable FallMinZ : float = 0.0
    # Segundos sem voltar a perseguir depois do teleporte de destravamento.
    @editable ChaseCooldownAfterTeleport : float = 4.0
    @editable DebugLogs : logic = true
    # DIAGNÓSTICO da perseguição (só no Output Log, não na tela): ordens de navegação, resumo e watchdog.
    @editable DiagChase : logic = false
    # DIAGNÓSTICO de spawn/navegação (só no Output Log, prefixo [PROBE]): no lugar da rotina normal roda
    # P0..P5 (spawn, navegação no 2º andar, teleporte e navegação no 1º, respawn com alvo mais alto).
    @editable DiagNavProbe : logic = false
    # Ponto de controle no 2º andar (nível do piso) para P1 e P4. Zero = pula esses passos.
    @editable DiagFloor2Target : SpatialMath.vector3 = SpatialMath.vector3{}
    # DIAGNÓSTICO: leva o jogador a pontos de observação (screenshots do debug de navegação, prefixo [TOUR]).
    @editable DiagTour : logic = false
    # Segundos depois do spawn antes do tour (para os tours de dois guardas não se sobreporem).
    @editable DiagTourDelay : float = 5.0
    @editable DiagTourStopTime : float = 12.0
    # Inclinação da visão do jogador em cada parada (negativo = olha para o chão).
    @editable DiagTourPitch : float = -30.0
    # DIAGNÓSTICO da visão (prefixo [VISION]): guarda parado no WP0, jogador 6 m à frente, e o perception
    # trigger testado em várias posições relativas ao centro do guarda. Sem patrulha nem perseguição.
    @editable DiagVisionProbe : logic = false
    @editable DiagVisionDelay : float = 0.0
    # DIAGNÓSTICO de queda (prefixo [FALL]): amostra a cada 0,1 s; quando o guarda começa a cair, registra o
    # último 1 s e o 1,5 s seguinte (posição, chão, olho).
    @editable DiagFall : logic = false
    # DIAGNÓSTICO: 3 s depois do spawn, leva o jogador para este ponto (fora da vista dos guardas). Zero = não leva.
    @editable DiagParkPlayer : SpatialMath.vector3 = SpatialMath.vector3{}
    # DIAGNÓSTICO de alcance (prefixo [REACH]): no lugar da rotina, o guarda sai da âncora e anda em zigue-zague
    # por uma grade (Min/Max, Up do Min = altura do piso dos pontos), registrando por ponto se chegou, se não tem
    # caminho, se foi lento ou se caiu. Sem patrulha, visão nem perseguição.
    @editable DiagReachMap : logic = false
    @editable DiagReachAnchor : SpatialMath.vector3 = SpatialMath.vector3{}
    @editable DiagReachMin : SpatialMath.vector3 = SpatialMath.vector3{}
    @editable DiagReachMax : SpatialMath.vector3 = SpatialMath.vector3{}
    @editable DiagReachStep : float = 100.0
    # false = só os testes de soltura/de pé, sem a grade.
    @editable DiagReachGrid : logic = true
    # Pontos (nível do piso) onde o guarda é posto de pé, parado e sem navegação, antes da grade.
    @editable DiagStandPoints : []SpatialMath.vector3 = array{}
    # DIAGNÓSTICO de móvel (prefixo [PROP]): para cada alvo (centro do móvel, nível do piso) o guarda tenta ir
    # ao centro e depois anda em linha reta no eixo X de um lado ao outro, passando pelo móvel. Registra se
    # contornou, subiu, atravessou ou caiu. Depois, se DiagReachMap estiver ligado, roda a varredura.
    @editable DiagPropTest : logic = false
    @editable DiagPropTargets : []SpatialMath.vector3 = array{}
    @editable DiagPropLabels : []string = array{}
    @editable DiagPropHalfLine : float = 350.0
    # DIAGNÓSTICO: com 2+ pontos (nível do piso), o guarda nasce no primeiro e patrulha indo e voltando entre
    # eles no lugar das rotinas (visão e perseguição normais).
    @editable DiagPatrolLine : []SpatialMath.vector3 = array{}

    var Manager : ?guard_game_manager = false
    var GuardAgent : ?agent = false
    var Generation : int = 0
    var Frozen : logic = false
    var Chasing : logic = false
    var Moving : logic = false
    var Teleporting : logic = false
    var GiveUpChase : logic = false
    var LastFallTime : float = -100.0
    var RoutineIndex : int = 0
    var WaypointIndex : int = 0
    var ChaseTarget : ?agent = false
    var ChaseNavId : int = 0
    var ChaseNavDone : logic = true
    var NextChaseOrderTime : float = 0.0
    var LastNavFailed : logic = false
    var LastNavResultName : string = ""
    var ChaseCooldownUntil : float = 0.0
    # Na perseguição: true enquanto ele deveria estar se movendo (para o watchdog de travamento).
    var ChaseWantsMove : logic = false
    var VisionFailLogged : logic = false
    FallTracker : npc_fall_tracker = npc_fall_tracker{}
    var FallRecoveries : int = 0
    StopEvent : event() = event(){}

    # --- estado só do diagnóstico ---
    OnBegin<override>()<suspends>:void =
        if (DiagNavigationRoutes?):
            Sleep(17.0)
            if (not GuardAgent?):
                Activate()

    var ChaseStartTime : float = 0.0
    var NavIssued : int = 0
    var NavOk : int = 0
    var NavFail : int = 0
    var ConsecutiveFails : int = 0
    # Diagnóstico: onde o NPC ficou depois do SpawnAt normal (P0), para o tour.
    var DiagSpawnPos : vector3 = vector3{}

    Log(Msg : string):void =
        if (DebugLogs?):
            Print("[{GuardName}] {Msg}")

    # Diagnóstico: vai só para o Output Log (Duration 0), com tempo desde o início da perseguição.
    DLog(Msg : string):void =
        if (DiagChase?):
            Print("[{GuardName}][DIAG t={F2(GetSimulationElapsedTime() - ChaseStartTime)}] {Msg}", ?Duration := 0.0)

    F0(X : float)<transacts>:string =
        if (I := Round[X]):
            return "{I}"
        return "?"

    F2(X : float)<transacts>:string =
        if (I := Round[Abs(X) * 100.0], W := Quotient[I, 100], D := Mod[I, 100]):
            Sign := if (X < 0.0) then "-" else ""
            Pad := if (D < 10) then "0" else ""
            return "{Sign}{W}.{Pad}{D}"
        return "?"

    V0(V : vector3)<transacts>:string = "({F0(V.X)}, {F0(V.Y)}, {F0(V.Z)})"

    B(L : logic)<transacts>:string = if (L?) then "S" else "n"

    # Estado físico de um personagem (para saber se ele está fora do chão/navmesh).
    CharState(C : fort_character)<transacts>:string =
        Ground := logic{C.IsOnGround[]}
        Air := logic{C.IsInAir[]}
        Falling := logic{C.IsFalling[]}
        Vel := FromVector3(C.GetLinearVelocity())
        "pos {V0(C.GetTransform().Translation)} chão {B(Ground)} ar {B(Air)} caindo {B(Falling)} vel motor {F0(Vel.Length())}"

    ShouldLogNav(Id : int)<transacts>:logic =
        logic{NavIssued <= 20 or Mod[Id, 10] = 0}

    NavResultName(Result : navigation_result):string =
        case (Result):
            navigation_result.Reached => "Reached"
            navigation_result.PartiallyReached => "PartiallyReached"
            navigation_result.Interrupted => "Interrupted"
            navigation_result.Blocked => "Blocked"
            navigation_result.Unreachable => "Unreachable"

    # Chamado pelo guard_area_device no início do jogo.
    Init(InManager : guard_game_manager):void =
        set Manager = option{InManager}

    # Atordoado pela tocha (stasis do torch_manager_device).
    IsStunned(Agent : agent)<transacts>:logic =
        if (M := Manager?, M.IsGuardStunned[Agent]):
            return true
        return false

    # Antes de pôr em stasis por conta própria: o fim do stun não pode soltar o guarda.
    CancelStun(Agent : agent):void =
        if (M := Manager?):
            M.CancelGuardStun(Agent)

    # --- CICLO DE VIDA ---

    # Teleporta para Base + Z, subindo de 10 em 10 cm até MaxUp. Retorna o deslocamento que funcionou.
    TryTeleportUp(Char : fort_character, Base : vector3, Rot : rotation, MaxUp : float):?float =
        TeleportCharUp(Char, Base, Rot, MaxUp)

    # O SpawnAt põe o NPC no piso de cima quando há um andar acima do alvo (provado no MAC em 2026-11-02);
    # o TeleportTo põe no lugar certo. Por isso todo guarda é levado ao ponto de spawn logo depois de nascer.
    PlaceAtSpawn(Agent : agent, SpawnT : transform):void =
        if (Char := Agent.GetFortCharacter[]):
            Before := Char.GetTransform().Translation
            MaybeOffset := TryTeleportUp(Char, SpawnT.Translation, SpawnT.Rotation, 150.0)
            if (Offset := MaybeOffset?):
                Log("teleportado para o ponto de spawn (+{F0(Offset)}) | o SpawnAt tinha posto em {V0(Before)}")
            else:
                Log("ERRO: TeleportTo para o ponto de spawn falhou; ficou em {V0(Before)}")

    Activate()<suspends>:void =
        Despawn()
        set Generation += 1
        MyGen := Generation
        set Frozen = false
        set RoutineIndex = PickRoutine()
        set WaypointIndex = 0

        var SpawnTransform : transform = Spawner.GetTransform()
        if (FirstWP := GetWaypoint[RoutineIndex, 0]):
            set SpawnTransform = FirstWP.GetTransform()
        if (DiagPatrolLine.Length >= 2, P0 := DiagPatrolLine[0]):
            set SpawnTransform = transform{Translation := FromVector3(P0) + vector3{X := 0.0, Y := 0.0, Z := 5.0}, Rotation := SpawnTransform.Rotation, Scale := SpawnTransform.Scale}

        Spawner.Enable()
        Spawner.Reset()
        MaybeAgent := Spawner.SpawnAt(FromVector3(SpawnTransform.Translation), ?Rotation := option{FromRotation(SpawnTransform.Rotation)})
        if (MyGen <> Generation):
            return
        if (Agent := MaybeAgent?):
            set GuardAgent = option{Agent}
            PlaceAtSpawn(Agent, SpawnTransform)
            Log("spawnado (rotina {RoutineIndex}) | alvo do spawn {V0(SpawnTransform.Translation)} | spawner em {V0(Spawner.GetTransform().Translation)}")
            if (DiagNavigationRoutes?):
                spawn{RunGuardRouteTest(Agent)}
            else if (DiagPropTest?):
                spawn{PropThenReach(Agent, MyGen)}
            else if (DiagReachMap?):
                spawn{ReachMap(Agent, MyGen)}
            else if (DiagVisionProbe?):
                spawn{VisionProbe(Agent, SpawnTransform, MyGen)}
            else if (DiagNavProbe?):
                spawn{ProbeSequence(Agent, SpawnTransform, MyGen)}
            else:
                spawn{SpawnDiag(Agent, SpawnTransform.Translation, MyGen)}
                spawn{RunGuard(Agent, MyGen)}
            if (DiagFall?):
                spawn{FallMonitor(Agent, MyGen)}
        else:
            Log("ERRO: SpawnAt falhou (spawner sem CD ou no limite)")

    # Diagnóstico do spawn: onde o NPC realmente está logo depois de nascer, e um "batimento"
    # periódico de posição enquanto esta geração do guarda estiver viva.
    SpawnDiag(Agent : agent, Target : vector3, Gen : int)<suspends>:void =
        var Elapsed : float = 0.0
        for (Delay : array{0.5, 2.5}):
            Sleep(Delay)
            set Elapsed += Delay
            if (Gen <> Generation):
                return
            if (Char := Agent.GetFortCharacter[]):
                Log("SPAWN+{F2(Elapsed)}s | {CharState(Char)} | ativo {B(logic{Char.IsActive[]})} | dist do alvo {F0(Distance(Char.GetTransform().Translation, Target))} | visão em {V0(Vision.GetTransform().Translation)}")
            else:
                Log("SPAWN+{F2(Elapsed)}s | ERRO: agente sem fort_character (NPC sumiu/despawnado)")
        loop:
            Sleep(5.0)
            if (Gen <> Generation):
                return
            if (Char := Agent.GetFortCharacter[]):
                Log("POS | {CharState(Char)} | ativo {B(logic{Char.IsActive[]})} | movendo {B(Moving)} | perseguindo {B(Chasing)} | visão em {V0(Vision.GetTransform().Translation)}")
            else:
                Log("POS | ERRO: agente sem fort_character (NPC sumiu/despawnado) mas o cérebro segue rodando")

    # Mantém o olho móvel real durante a prova, sem captura nem recuperação automática.
    RunGuardRouteTest(Agent : agent)<suspends>:void =
        if (C := Agent.GetFortCharacter[]):
            race:
                StopEvent.Await()
                VisionFollowLoop(Agent)
                RunNpcRouteTest(C, GuardName, DiagRoutePoints, DiagRouteRepeats, DiagRouteWalk, DiagRouteSpeed)

    Despawn():void =
        Log("Despawn: DespawnAll no spawner em {V0(Spawner.GetTransform().Translation)} (mata QUALQUER NPC desse spawner)")
        set Generation += 1
        StopEvent.Signal()
        EndChase()
        set Moving = false
        set Teleporting = false
        set GuardAgent = false
        Spawner.DespawnAll(false)

    # Game over: para tudo e congela no lugar até o reset.
    Freeze():void =
        set Frozen = true
        StopEvent.Signal()
        EndChase()
        set Moving = false
        if (Agent := GuardAgent?, Char := Agent.GetFortCharacter[]):
            CancelStun(Agent)
            if (Nav := Char.GetNavigatable[]):
                Nav.StopNavigation()
            Char.PutInStasis(stasis_args{AllowTurning := false, AllowFalling := false, AllowEmotes := false})

    RunGuard(Agent : agent, Gen : int)<suspends>:void =
        race:
            StopEvent.Await()
            VisionFollowLoop(Agent)
            StuckWatchdog(Agent)
            BrainLoop(Agent)
        # Saiu sem Stop/Freeze: o NPC morreu ou sumiu.
        if (Gen = Generation, not Frozen?):
            Log("NPC inativo; respawnando em 2 s")
            Sleep(2.0)
            if (Gen = Generation, not Frozen?):
                Activate()

    BrainLoop(Agent : agent)<suspends>:void =
        loop:
            race:
                WatchForPlayer(Agent)
                PatrolRoutine(Agent)
            set Moving = false
            Chase(Agent)

    # --- PATRULHA ---

    GetWaypoint(R : int, W : int)<transacts><decides>:ai_patrol_path_device =
        Routines[R].Waypoints[W]

    PickRoutine():int =
        var Valid : []int = array{}
        for (I -> R : Routines, R.Waypoints.Length > 0):
            set Valid += array{I}
        if (Valid.Length > 0, Pick := Valid[GetRandomInt(0, Valid.Length - 1)]):
            return Pick
        return 0

    PatrolRoutine(Agent : agent)<suspends>:void =
        if (DiagPatrolLine.Length >= 2):
            DiagLinePatrol(Agent)
        loop:
            if (Routine := Routines[RoutineIndex], WP := Routine.Waypoints[WaypointIndex]):
                MoveToWaypoint(Agent, WP)
                IdleAtWaypoint(Agent, WP)
                set WaypointIndex += 1
                if (WaypointIndex >= Routine.Waypoints.Length):
                    set RoutineIndex = PickRoutine()
                    set WaypointIndex = 0
                    Log("nova rotina: {RoutineIndex}")
            else:
                Log("ERRO: sem waypoints válidos; parado")
                set RoutineIndex = PickRoutine()
                set WaypointIndex = 0
                Sleep(3.0)

    # Patrulha de teste: vai e volta entre os pontos de DiagPatrolLine, sem as rotinas.
    DiagLinePatrol(Agent : agent)<suspends>:void =
        loop:
            if (P := DiagPatrolLine[WaypointIndex]):
                Target := FromVector3(P)
                Log("linha de teste: indo para o ponto {WaypointIndex} {V0(Target)}")
                MoveToPoint(Agent, Target)
                Sleep(1.5)
            set WaypointIndex = if (WaypointIndex + 1 >= DiagPatrolLine.Length) then 0 else WaypointIndex + 1

    MoveToWaypoint(Agent : agent, WP : ai_patrol_path_device)<suspends>:void =
        MoveToPoint(Agent, WP.GetTransform().Translation)

    MoveToPoint(Agent : agent, Target : vector3)<suspends>:void =
        var Attempt : int = 0
        FallsAtStart := FallRecoveries
        loop:
            # Atordoado pela tocha: espera passar antes de tentar andar.
            loop:
                if (not IsStunned(Agent)?):
                    break
                Sleep(0.1)
            # Caiu pelo piso indo para este waypoint: tentar de novo repetiria a mesma borda.
            if (FallRecoveries <> FallsAtStart):
                Log("pulando waypoint {WaypointIndex} (caiu pelo piso indo para ele)")
                break
            if (Char := Agent.GetFortCharacter[], Nav := Char.GetNavigatable[]):
                Here := Char.GetTransform().Translation
                if (DistanceXY(Here, Target) <= ReachRadius):
                    break
                Nav.SetMovementSpeedMultiplier(WalkSpeedMultiplier)
                set Moving = true
                Timeout := Distance(Here, Target) / 150.0 + 3.0
                var ResultName : string = "timeout"
                var Reached : logic = false
                var GotStunned : logic = false
                race:
                    block:
                        Result := Nav.NavigateTo(MakeNavigationTarget(Target), ?MovementType := movement_types.Walking, ?ReachRadius := ReachRadius * 0.5)
                        set ResultName = NavResultName(Result)
                        set Reached = logic{Result = navigation_result.Reached}
                    Sleep(Timeout)
                    loop:
                        Sleep(0.1)
                        if (IsStunned(Agent)?):
                            set GotStunned = true
                            break
                set Moving = false
                if (Reached?):
                    break
                Nav.StopNavigation()
                # Stun não conta como tentativa falha (não pula waypoint por causa da tocha).
                if (not GotStunned?):
                    set Attempt += 1
                    Log("waypoint {WaypointIndex}: tentativa {Attempt} falhou ({ResultName}), dist {F0(DistanceXY(Char.GetTransform().Translation, Target))} | guarda {CharState(Char)} | alvo {V0(Target)}")
                    if (Attempt >= 3):
                        Log("pulando waypoint {WaypointIndex} ({ResultName})")
                        break
                    # Espera a detecção de queda (0,2 s por amostra) antes da próxima tentativa.
                    Sleep(0.8)
            else:
                break

    IdleAtWaypoint(Agent : agent, WP : ai_patrol_path_device)<suspends>:void =
        T := WP.GetTransform()
        LookAt := T.Translation + T.Rotation.GetLocalForward() * 500.0
        WaitTime := GetRandomFloat(IdleMin, IdleMax)
        if (Char := Agent.GetFortCharacter[], Focus := Char.GetFocusInterface[]):
            race:
                Focus.MaintainFocus(LookAt)
                Sleep(WaitTime)
        else:
            Sleep(WaitTime)

    # --- VISÃO ---

    VisionFollowLoop(Agent : agent)<suspends>:void =
        loop:
            if (Char := Agent.GetFortCharacter[]):
                T := Char.GetTransform()
                Pos := T.Translation + T.Rotation.GetLocalUp() * VisionUpOffset + T.Rotation.GetLocalForward() * VisionForwardOffset
                if (Vision.TeleportTo[Pos, T.Rotation]):
                    set VisionFailLogged = false
                else if (not VisionFailLogged?):
                    set VisionFailLogged = true
                    Log("ERRO: Vision.TeleportTo falhou em {V0(Pos)} (teto baixo? VisionUpOffset {F0(VisionUpOffset)})")
            Sleep(0.1)

    TargetIsHidden(Target : agent)<transacts>:logic =
        if (M := Manager?, P := player[Target], M.IsPlayerHidden[P]):
            return true
        return false

    # Visto = linha de visão do perception trigger + cone em código + não escondido.
    CanSee(GuardChar : fort_character, Target : agent)<transacts>:logic =
        if:
            TargetChar := Target.GetFortCharacter[]
            TargetChar.IsActive[]
            Vision.IsPerceived[Target]
            not TargetIsHidden(Target)?
        then:
            GT := GuardChar.GetTransform()
            ToTarget := TargetChar.GetTransform().Translation - GT.Translation
            if (Distance(GT.Translation, TargetChar.GetTransform().Translation) > ViewDistance):
                return false
            Fwd := GT.Rotation.GetLocalForward()
            if:
                Dir := vector3{X := ToTarget.X, Y := ToTarget.Y, Z := 0.0}.MakeUnitVector[]
                Look := vector3{X := Fwd.X, Y := Fwd.Y, Z := 0.0}.MakeUnitVector[]
            then:
                return logic{DotProduct(Dir, Look) >= Cos(DegreesToRadians(ViewHalfAngle))}
            return true
        return false

    # Jogador visto mais próximo, ou false.
    FindVisiblePlayer(GuardChar : fort_character)<transacts>:?agent =
        var Best : ?agent = false
        var BestDist : float = 1000000000.0
        GuardPos := GuardChar.GetTransform().Translation
        for (Player : GetPlayspace().GetPlayers(), TargetChar := Player.GetFortCharacter[]):
            if (CanSee(GuardChar, Player)?):
                D := Distance(GuardPos, TargetChar.GetTransform().Translation)
                if (D < BestDist):
                    set BestDist = D
                    set Best = option{Player}
        return Best

    WatchForPlayer(Agent : agent)<suspends>:void =
        loop:
            Sleep(0.1)
            if (not Frozen?, not IsStunned(Agent)?, GetSimulationElapsedTime() >= ChaseCooldownUntil, Char := Agent.GetFortCharacter[], Target := FindVisiblePlayer(Char)?):
                set ChaseTarget = option{Target}
                return

    # --- PERSEGUIÇÃO ---

    BeginChase():void =
        if (not Chasing?):
            set Chasing = true
            if (M := Manager?):
                M.ChaseStarted()

    EndChase():void =
        set ChaseWantsMove = false
        if (Chasing?):
            set Chasing = false
            if (M := Manager?):
                M.ChaseEnded()

    # Kind e IssueDist são só para o log de diagnóstico.
    IssueChaseNav(Char : fort_character, Nav : navigatable, Target : navigation_target, Kind : string, IssueDist : float):void =
        if (Teleporting? or GetSimulationElapsedTime() < NextChaseOrderTime):
            return
        set NextChaseOrderTime = GetSimulationElapsedTime() + 0.5
        set ChaseNavId += 1
        set ChaseNavDone = false
        set LastNavFailed = false
        set NavIssued += 1
        Id := ChaseNavId
        if (ShouldLogNav(Id)?):
            DLog("NAV#{Id} emitida: {Kind} | distJog {F0(IssueDist)} | guarda {CharState(Char)}")
        spawn{RunChaseNav(Char, Nav, Target, Id, Kind, IssueDist)}

    # Igual ao vampiro: NavigateTo sem raio nem caminho parcial. O resultado não faz desistir;
    # a ordem só é renovada.
    RunChaseNav(Char : fort_character, Nav : navigatable, Target : navigation_target, Id : int, Kind : string, IssueDist : float)<suspends>:void =
        Nav.SetMovementSpeedMultiplier(RunSpeedMultiplier)
        T0 := GetSimulationElapsedTime()
        StartPos := Char.GetTransform().Translation
        MyGeneration := Generation
        var R : navigation_result = navigation_result.Interrupted
        race:
            block:
                loop:
                    Sleep(0.05)
                    if (Id <> ChaseNavId or MyGeneration <> Generation or Frozen? or Teleporting?):
                        break
            block:
                Result := Nav.NavigateTo(Target, ?MovementType := movement_types.Running)
                set R = Result
        Name := NavResultName(R)
        Failed := logic{R = navigation_result.Blocked or R = navigation_result.Unreachable}
        IsCurrent := logic{Id = ChaseNavId}
        if (ShouldLogNav(Id)? or Name <> LastNavResultName):
            Replaced := if (IsCurrent?) then "" else " (já substituída)"
            DLog("NAV#{Id} {Kind} -> {Name} em {F2(GetSimulationElapsedTime() - T0)}s | andou {F0(DistanceXY(StartPos, Char.GetTransform().Translation))}cm{Replaced}")
        if (IsCurrent?):
            set ChaseNavDone = true
            set LastNavFailed = Failed
            if (Failed?):
                set NavFail += 1
                set ConsecutiveFails += 1
            else:
                set NavOk += 1
                set ConsecutiveFails = 0
            if (Failed?, Name <> LastNavResultName):
                Log("chase nav ({Kind}): {Name}; dist ao emitir {IssueDist} (renovando)")
            set LastNavResultName = Name

    Chase(Agent : agent)<suspends>:void =
        if (Initial := ChaseTarget?):
            BeginChase()
            Log("perseguindo")
            set GiveUpChase = false
            set ChaseNavDone = true
            var Target : agent = Initial
            var LastSeen : float = GetSimulationElapsedTime()
            var LastSeenPos : vector3 = vector3{}
            if (TC := Target.GetFortCharacter[]):
                set LastSeenPos = TC.GetTransform().Translation
            var Following : logic = false
            var WasHidden : logic = false
            var HidWhileSeen : logic = false
            set ChaseWantsMove = true

            set ChaseStartTime = GetSimulationElapsedTime()
            set NavIssued = 0
            set NavOk = 0
            set NavFail = 0
            set ConsecutiveFails = 0
            set LastNavResultName = ""
            var LastChaseDiag : float = -10.0
            if (C0 := Agent.GetFortCharacter[], TC0 := Target.GetFortCharacter[]):
                var Dest0 : string = "nenhum"
                if (N0 := C0.GetNavigatable[], D0 := N0.GetCurrentDestination[]):
                    set Dest0 = V0(D0)
                DLog("INÍCIO perseguição | guarda {CharState(C0)} | destino nav herdado da patrulha {Dest0}")
                DLog("INÍCIO alvo | {CharState(TC0)} | dist {F0(Distance(C0.GetTransform().Translation, TC0.GetTransform().Translation))}")

            loop:
                if (GiveUpChase?):
                    Log("desistiu (teleporte de destravamento); pausa de {ChaseCooldownAfterTeleport} s")
                    set ChaseCooldownUntil = GetSimulationElapsedTime() + ChaseCooldownAfterTeleport
                    break
                if:
                    not IsStunned(Agent)?
                    not Teleporting?
                    Char := Agent.GetFortCharacter[]
                    Char.IsActive[]
                    Nav := Char.GetNavigatable[]
                    TargetChar := Target.GetFortCharacter[]
                    TargetChar.IsActive[]
                then:
                    Now := GetSimulationElapsedTime()
                    GuardPos := Char.GetTransform().Translation
                    TargetPos := TargetChar.GetTransform().Translation
                    Dist := Distance(GuardPos, TargetPos)
                    Seen := CanSee(Char, Target)
                    if (Seen?):
                        set LastSeen = Now
                        set LastSeenPos = TargetPos

                    # Esconderijo: só ejeta se ele se escondeu enquanto era visto.
                    IsHidden := TargetIsHidden(Target)
                    if (IsHidden?, not WasHidden?):
                        set HidWhileSeen = logic{Now - LastSeen <= 0.5}
                    set WasHidden = IsHidden
                    if (IsHidden?, HidWhileSeen?, Dist <= HidingEjectDistance, M := Manager?, P := player[Target]):
                        Log("ejetando do esconderijo")
                        M.EjectPlayer(P)
                        set HidWhileSeen = false
                        set LastSeen = Now

                    # Pegou: encostado e visto há pouco. De muito perto o cone pode falhar (jogador ao lado).
                    if (Dist <= CatchDistance, Now - LastSeen <= 1.0, not IsHidden?, M := Manager?):
                        Log("PEGOU o jogador")
                        Nav.StopNavigation()
                        M.ReportCatch(Self)
                        StopEvent.Await()

                    # Desistir: longe demais ou sem ver por LoseSightTime.
                    if (Dist > LoseDistance or Now - LastSeen > LoseSightTime):
                        Log("perdeu o alvo")
                        break

                    # Ordens de navegação (Blocked/Unreachable nunca fazem desistir; só renova a ordem).
                    # Vendo: segue o jogador. Sem ver: vai até onde o viu por último e espera lá.
                    if (Seen?):
                        set ChaseWantsMove = true
                        if (not Following? or ChaseNavDone?):
                            IssueChaseNav(Char, Nav, MakeNavigationTarget(Target), "jogador", Dist)
                            set Following = true
                    else:
                        if (DistanceXY(GuardPos, LastSeenPos) <= ReachRadius * 1.5):
                            set ChaseWantsMove = false
                        else:
                            set ChaseWantsMove = true
                            if (Following? or ChaseNavDone?):
                                IssueChaseNav(Char, Nav, MakeNavigationTarget(LastSeenPos), "última posição vista", Dist)
                        set Following = false

                    # Resumo a cada 1 s.
                    if (Now - LastChaseDiag >= 1.0):
                        set LastChaseDiag = Now
                        DLog("CHASE visto {B(Seen)} dist {F0(Dist)} semVer {F2(Now - LastSeen)}s seguindo {B(Following)} navDone {B(ChaseNavDone)} querAndar {B(ChaseWantsMove)} | ordens {NavIssued} ok {NavOk} falhas {NavFail} seguidas {ConsecutiveFails} último {LastNavResultName}")
                        DLog("CHASE alvo {CharState(TargetChar)} | dZ {F0(TargetPos.Z - GuardPos.Z)}")

                    # Troca para outro jogador visto mais perto.
                    if (Other := FindVisiblePlayer(Char)?, Other <> Target, OtherChar := Other.GetFortCharacter[]):
                        if (Distance(GuardPos, OtherChar.GetTransform().Translation) < Dist):
                            Log("trocou de alvo")
                            set Target = Other
                            set ChaseTarget = option{Other}
                            set LastSeen = Now
                            set Following = false
                            set WasHidden = false
                            set HidWhileSeen = false
                else if (IsStunned(Agent)? or Teleporting?):
                    # Atordoado pela tocha: não captura, não navega e não perde o alvo; nova ordem quando passar.
                    set ChaseWantsMove = false
                    set Following = false
                    set LastSeen = GetSimulationElapsedTime()
                else:
                    Log("alvo saiu/inativo")
                    break
                Sleep(0.15)

            DLog("FIM perseguição | ordens {NavIssued} ok {NavOk} falhas {NavFail}")
            set ChaseWantsMove = false
            EndChase()
            set ChaseTarget = false
            set ChaseNavId += 1
            set ChaseNavDone = true
            if (Char := Agent.GetFortCharacter[], Nav := Char.GetNavigatable[]):
                Nav.StopNavigation()

    # --- DESTRAVAMENTO (teleporte com fumaça) ---

    # Tempo parado que dispara o teleporte: nunca menor que a maior parada planejada (pausa no waypoint,
    # espera onde viu o jogador por último) + 3 s, para essas paradas não dispararem o teleporte.
    StuckLimit()<transacts>:float =
        if (Chasing? and ChaseWantsMove?) then 6.0 else Max(StuckTime, Max(IdleMax, LoseSightTime) + 3.0)

    # Roda em paralelo e olha só a posição: andou menos que StuckMoveThreshold por StuckLimit() segundos =
    # travado, com ou sem ordem de navegação. Só não conta quando outro sistema o segura de propósito:
    # tocha (stun), game over (Frozen) ou o próprio teleporte. A cada amostra também vê se ele caiu pelo piso.
    StuckWatchdog(Agent : agent)<suspends>:void =
        var Anchor : vector3 = vector3{}
        var StuckFor : float = 0.0
        Motion := npc_motion_tracker{}
        FallTracker.Reset()
        loop:
            Sleep(0.2)
            if (Char := Agent.GetFortCharacter[]):
                Pos := Char.GetTransform().Translation
                DAnchor := Distance(Pos, Anchor)
                Held := logic{IsStunned(Agent)? or Teleporting? or Frozen?}
                if (Held?):
                    Motion.Reset()
                    set Anchor = Pos
                    set StuckFor = 0.0
                    FallTracker.Reset()
                else:
                    # Fora do if: dentro da condição, um Update que responde "não caiu" seria desfeito (rollback do
                    # Verse) e o rastreador nunca guardaria o chão.
                    Fell := FallTracker.Update(Char, 0.2, FallMaxDrop, FallMaxAirTime, ?MinZ := FallMinZ)
                    if (Fell?):
                        RecoverFromFall(Agent, Pos)
                        set StuckFor = 0.0
                        if (C2 := Agent.GetFortCharacter[]):
                            set Anchor = C2.GetTransform().Translation
                    else:
                        if (Chasing?):
                            Reason :=
                                if (DAnchor >= StuckMoveThreshold) then "andou >= {F0(StuckMoveThreshold)} -> zera"
                                else "contando"
                            DLog("STUCK | dist da âncora {F0(DAnchor)}cm | parado há {F2(StuckFor)}s de {F2(StuckLimit())} | {Reason}")

                        var Confined : logic = false
                        if (Chasing? and ChaseWantsMove?):
                            set Confined = Motion.Update(Pos, 0.2)
                        else:
                            Motion.Reset()
                        if (Confined?):
                            set StuckFor = 6.0
                            Log("RECOVERY movimento confinado por 6 s")
                        if (Chasing? and not ChaseWantsMove?):
                            set Anchor = Pos
                            set StuckFor = 0.0
                        else if (DAnchor >= StuckMoveThreshold and not Confined?):
                            set Anchor = Pos
                            set StuckFor = 0.0
                        else:
                            Before := StuckFor
                            set StuckFor += 0.2
                            if (Chasing?, Before < 2.0, StuckFor >= 2.0):
                                set ChaseNavId += 1
                                set ChaseNavDone = true
                                if (Nav := Char.GetNavigatable[]):
                                    Nav.StopNavigation()
                                Log("RECOVERY replan after 2s without movement")
                            if (StuckFor >= StuckLimit()):
                                Log("parado há {F2(StuckFor)}s (andou menos de {F0(StuckMoveThreshold)} cm) em {V0(Pos)}")
                                set StuckFor = 0.0
                                TeleportUnstuck(Agent)
                                if (C3 := Agent.GetFortCharacter[]):
                                    FallTracker.Seed(C3.GetTransform().Translation)
                                if (C2 := Agent.GetFortCharacter[]):
                                    set Anchor = C2.GetTransform().Translation

    # Caiu pelo piso: volta na hora para onde pisou ~1 s antes (longe da borda), sem passar pelo terreno de
    # baixo. Sem ponto seguro (acabou de nascer/teleportar), usa o teleporte de destravamento.
    RecoverFromFall(Agent : agent, FallPos : vector3)<suspends>:void =
        set FallRecoveries += 1
        if (Char := Agent.GetFortCharacter[]):
            Drop := FallTracker.LastDrop
            if (Safe := FallTracker.SafePosition[]):
                set Teleporting = true
                if (Nav := Char.GetNavigatable[]):
                    Nav.StopNavigation()
                MaybeOffset := TryTeleportUp(Char, Safe, Char.GetTransform().Rotation, 150.0)
                set Teleporting = false
                if (MaybeOffset?):
                    Log("CAIU pelo piso em {V0(FallPos)} ({F0(Drop)} cm abaixo do chão; queda {FallRecoveries}); voltou para {V0(Safe)}")
                else:
                    Log("CAIU pelo piso em {V0(FallPos)} (queda {FallRecoveries}); volta para {V0(Safe)} falhou, usando waypoint")
                    TeleportUnstuck(Agent)
            else:
                Log("CAIU pelo piso em {V0(FallPos)} (queda {FallRecoveries}); sem ponto seguro, usando waypoint")
                TeleportUnstuck(Agent)
            # Repeated falls request a waypoint recovery without abandoning the chase.
            Now := GetSimulationElapsedTime()
            if (Chasing?, Now - LastFallTime < 10.0):
                TeleportUnstuck(Agent)
            set LastFallTime = Now
        if (C3 := Agent.GetFortCharacter[]):
            FallTracker.Seed(C3.GetTransform().Translation)
        else:
            FallTracker.Reset()

    IsNearAnyPlayer(Pos : vector3)<transacts>:logic =
        for (Player : GetPlayspace().GetPlayers(), PC := Player.GetFortCharacter[]):
            if (Distance(Pos, PC.GetTransform().Translation) < CatchDistance * 3.0):
                return true
        return false

    # Próximo ponto da rotina atual que esteja longe do NPC e de jogadores.
    FindUnstuckWaypoint(From : vector3)<transacts>:?ai_patrol_path_device =
        if (Routine := Routines[RoutineIndex]):
            Count := Routine.Waypoints.Length
            for (Offset := 0..Count - 1, Index := Mod[WaypointIndex + Offset, Count], WP := Routine.Waypoints[Index]):
                WPPos := WP.GetTransform().Translation
                if (Distance(WPPos, From) > 200.0, not IsNearAnyPlayer(WPPos)?):
                    set WaypointIndex = Index
                    return option{WP}
        return false

    FireVFX(VFX : vfx_spawner_device, Pos : vector3)<suspends>:void =
        if (VFX.TeleportTo[Pos, IdentityRotation()]):
            VFX.Restart()
            Sleep(2.0)
            VFX.Disable()

    TeleportUnstuck(Agent : agent)<suspends>:void =
        if (Char := Agent.GetFortCharacter[]):
            From := Char.GetTransform().Translation
            if (WP := FindUnstuckWaypoint(From)?):
                Log("travado; teleportando para o waypoint {WaypointIndex}")
                Dest := WP.GetTransform()
                set Teleporting = true
                set ChaseNavId += 1
                set ChaseNavDone = true
                CancelStun(Agent)
                if (Nav := Char.GetNavigatable[]):
                    Nav.StopNavigation()
                Char.PutInStasis(stasis_args{AllowTurning := false, AllowFalling := false, AllowEmotes := false})
                spawn{FireVFX(TeleportVFXOut, From)}
                Sleep(0.3)
                Char.Hide()
                MaybeOffset := TryTeleportUp(Char, Dest.Translation, Dest.Rotation, 150.0)
                if (MaybeOffset?):
                    spawn{FireVFX(TeleportVFXIn, Dest.Translation)}
                else:
                    Log("ERRO: TeleportTo falhou")
                Sleep(0.3)
                Char.Show()
                Char.ReleaseFromStasis()
                set Teleporting = false
                if (Chasing?):
                    set ChaseNavDone = true
                    Log("RECOVERY completed; continuing chase")
            else:
                Log("travado, mas sem waypoint livre para teleporte")

    # --- DIAGNÓSTICO DE SPAWN/NAVEGAÇÃO (DiagNavProbe / DiagTour) ---
    # Só coleta evidência: não patrulha, não vê, não persegue e não captura.

    PLog(Msg : string):void =
        Print("[PROBE][{GuardName}] {Msg}", ?Duration := 0.0)

    TLog(Msg : string):void =
        Print("[TOUR][{GuardName}] {Msg}", ?Duration := 0.0)

    VLog(Msg : string):void =
        Print("[VISION][{GuardName}] {Msg}", ?Duration := 0.0)

    FLog(Msg : string):void =
        Print("[FALL][{GuardName}] {Msg}", ?Duration := 0.0)

    ParkPlayer(Where : vector3)<suspends>:void =
        Sleep(3.0)
        Players := GetPlayspace().GetPlayers()
        if (Player := Players[0], Char := Player.GetFortCharacter[]):
            MaybeOffset := TryTeleportUp(Char, Where, IdentityRotation(), 150.0)
            FLog("jogador estacionado em {V0(Char.GetTransform().Translation)} (teleporte {B(logic{MaybeOffset?})})")

    FallMonitor(Agent : agent, Gen : int)<suspends>:void =
        var Ring : []string = array{"", "", "", "", "", "", "", "", "", ""}
        var Idx : int = 0
        var After : int = 0
        var WasFalling : logic = false
        var Falls : int = 0
        loop:
            Sleep(0.1)
            if (Gen <> Generation):
                break
            if (Char := Agent.GetFortCharacter[]):
                P := Char.GetTransform().Translation
                Falling := logic{Char.IsFalling[]}
                Line := "t {F2(GetSimulationElapsedTime())} pos {V0(P)} chão {B(logic{Char.IsOnGround[]})} caindo {B(Falling)} olho {V0(Vision.GetTransform().Translation)} movendo {B(Moving)} perseguindo {B(Chasing)} teleportando {B(Teleporting)}"
                if (After > 0):
                    FLog("depois | {Line}")
                    set After -= 1
                else if (Falling?, not WasFalling?):
                    set Falls += 1
                    FLog("QUEDA {Falls} começou em {V0(P)} | último 1 s:")
                    for (K := 1..10, H := Ring[Mod[Idx + K - 1, 10]], H <> ""):
                        FLog("antes | {H}")
                    FLog("agora | {Line}")
                    set After = 15
                if (set Ring[Idx] = Line) {}
                if (NextIdx := Mod[Idx + 1, 10]):
                    set Idx = NextIdx
                set WasFalling = Falling

    VisionProbe(Agent : agent, SpawnT : transform, Gen : int)<suspends>:void =
        Sleep(DiagVisionDelay)
        WP0 := SpawnT.Translation
        var Dir : vector3 = SpawnT.Rotation.GetLocalForward()
        if (WP1 := GetWaypoint[RoutineIndex, 1], D := vector3{X := WP1.GetTransform().Translation.X - WP0.X, Y := WP1.GetTransform().Translation.Y - WP0.Y, Z := 0.0}.MakeUnitVector[]):
            set Dir = D
        Players := GetPlayspace().GetPlayers()
        if (Gen = Generation, Player := Players[0], PChar := Player.GetFortCharacter[], GChar := Agent.GetFortCharacter[]):
            MaybePOffset := TryTeleportUp(PChar, WP0 + Dir * 600.0, SpawnT.Rotation, 150.0)
            PlayerPos := PChar.GetTransform().Translation
            VLog("INÍCIO | guarda {V0(GChar.GetTransform().Translation)} | jogador {V0(PlayerPos)} (teleporte {B(logic{MaybePOffset?})})")
            race:
                if (Focus := GChar.GetFocusInterface[]):
                    Focus.MaintainFocus(PlayerPos)
                else:
                    Sleep(1000.0)
                block:
                    Sleep(1.5)
                    # (frente, cima) em cm a partir do centro da cápsula. O 1º é o padrão atual; o último repete o 1º.
                    for (Cfg : array{array{30.0, 60.0}, array{60.0, 60.0}, array{80.0, 75.0}, array{100.0, 75.0}, array{150.0, 75.0}, array{80.0, 120.0}, array{30.0, 60.0}}, Fwd := Cfg[0], Up := Cfg[1], Gen = Generation):
                        T0 := GChar.GetTransform()
                        Pos := T0.Translation + T0.Rotation.GetLocalUp() * Up + T0.Rotation.GetLocalForward() * Fwd
                        Placed := logic{Vision.TeleportTo[Pos, T0.Rotation]}
                        Sleep(1.0)
                        var Perceived : int = 0
                        var Seen : int = 0
                        var MaxDZ : float = 0.0
                        var MaxDXY : float = 0.0
                        var InAir : int = 0
                        for (I := 1..10):
                            Sleep(0.2)
                            if (Vision.IsPerceived[Player]):
                                set Perceived += 1
                            if (CanSee(GChar, Player)?):
                                set Seen += 1
                            GP := GChar.GetTransform().Translation
                            set MaxDZ = Max(MaxDZ, Abs(GP.Z - T0.Translation.Z))
                            set MaxDXY = Max(MaxDXY, DistanceXY(GP, T0.Translation))
                            if (not GChar.IsOnGround[]):
                                set InAir += 1
                        VLog("olho frente {F0(Fwd)} cima {F0(Up)} | IsPerceived {Perceived}/10 | CanSee {Seen}/10 | olho em {V0(Vision.GetTransform().Translation)} (teleporte {B(Placed)}) | guarda mexeu XY {F0(MaxDXY)} Z {F0(MaxDZ)} no ar {InAir}/10 | dist {F0(Distance(GChar.GetTransform().Translation, PChar.GetTransform().Translation))}")
            VLog("FIM")
        else:
            VLog("ERRO: sem jogador/guarda")

    # Estado do NPC em +0,5 s e +2 s depois de um passo, relativo a um ponto de referência.
    ProbeReport(Agent : agent, Step : string, Ref : vector3, Gen : int)<suspends>:void =
        var Elapsed : float = 0.0
        for (Delay : array{0.5, 1.5}):
            Sleep(Delay)
            set Elapsed += Delay
            if (Gen = Generation):
                if (Char := Agent.GetFortCharacter[]):
                    Pos := Char.GetTransform().Translation
                    PLog("{Step} +{F2(Elapsed)}s | {CharState(Char)} | dZ do ref {F0(Pos.Z - Ref.Z)} | distXY do ref {F0(DistanceXY(Pos, Ref))}")
                else:
                    PLog("{Step} +{F2(Elapsed)}s | ERRO: sem fort_character")

    ProbeNav(Agent : agent, Step : string, Target : vector3)<suspends>:void =
        if (Char := Agent.GetFortCharacter[], Nav := Char.GetNavigatable[]):
            Nav.SetMovementSpeedMultiplier(WalkSpeedMultiplier)
            Start := Char.GetTransform().Translation
            T0 := GetSimulationElapsedTime()
            var ResultName : string = "timeout"
            race:
                block:
                    Result := Nav.NavigateTo(MakeNavigationTarget(Target), ?MovementType := movement_types.Walking, ?ReachRadius := ReachRadius * 0.5)
                    set ResultName = NavResultName(Result)
                Sleep(Distance(Start, Target) / 150.0 + 5.0)
            Nav.StopNavigation()
            End := Char.GetTransform().Translation
            PLog("{Step} NavigateTo {V0(Target)} -> {ResultName} em {F2(GetSimulationElapsedTime() - T0)}s | de {V0(Start)} até {V0(End)} | andou {F0(DistanceXY(Start, End))}cm | faltam {F0(DistanceXY(End, Target))}cm | {CharState(Char)}")
        else:
            PLog("{Step} ERRO: sem fort_character/navigatable")

    ProbeSequence(Agent : agent, SpawnT : transform, Gen : int)<suspends>:void =
        WP0 := SpawnT.Translation
        Rot := SpawnT.Rotation
        Floor2 := FromVector3(DiagFloor2Target)
        HasFloor2 := logic{Floor2.X <> 0.0 or Floor2.Y <> 0.0}
        PLog("INÍCIO | WP0 (alvo do spawn) {V0(WP0)} | rotina {RoutineIndex} | controle 2º andar {V0(Floor2)}")

        # P0: onde o SpawnAt de sempre (alvo = WP0) pôs o NPC.
        ProbeReport(Agent, "P0 spawn em WP0", WP0, Gen)
        if (Char := Agent.GetFortCharacter[]):
            set DiagSpawnPos = Char.GetTransform().Translation

        # P1: controle. O NPC navega no andar onde nasceu?
        if (Gen = Generation):
            if (HasFloor2?):
                ProbeNav(Agent, "P1 controle no 2º andar", Floor2)
            else:
                PLog("P1 pulado: DiagFloor2Target vazio")

        # P2: o NPC cabe e fica de pé no 1º andar? Teleporte sobre o WP0, de +0 a +150 (nunca alcança o 2º andar).
        var OnFloor1 : logic = false
        if (Gen = Generation, Char := Agent.GetFortCharacter[]):
            MaybeOffset := TryTeleportUp(Char, WP0, Rot, 150.0)
            if (Offset := MaybeOffset?):
                PLog("P2 TeleportTo OK com +{F0(Offset)} sobre o WP0 | GetTransform logo depois {V0(Char.GetTransform().Translation)}")
                ProbeReport(Agent, "P2 depois do teleporte", WP0, Gen)
                if (Char.GetTransform().Translation.Z < WP0.Z + 200.0):
                    set OnFloor1 = true
            else:
                PLog("P2 TeleportTo recusado em todas as alturas de +0 a +150 sobre o WP0")
        PLog("P2 resultado: no 1º andar {B(OnFloor1)}")

        # P3: navegação entre waypoints do 1º andar (roda mesmo se o P2 falhou).
        for (W := 1..2, WP := GetWaypoint[RoutineIndex, W], Gen = Generation):
            ProbeNav(Agent, "P3 1º andar WP{W}", WP.GetTransform().Translation)

        # P4: do 1º para o 2º andar (informa a perseguição, não o spawn).
        if (Gen = Generation):
            if (HasFloor2?):
                ProbeNav(Agent, "P4 1º -> 2º andar", Floor2)
            else:
                PLog("P4 pulado: DiagFloor2Target vazio")

        # P5: respawn com o alvo 90 cm acima do WP0. Separa "alvo enterrado na laje" de "spawn escolhe o andar de cima".
        if (Gen = Generation):
            Spawner.DespawnAll(false)
            Sleep(1.0)
        if (Gen = Generation):
            High := WP0 + vector3{X := 0.0, Y := 0.0, Z := 90.0}
            Spawner.Enable()
            Spawner.Reset()
            MaybeNew := Spawner.SpawnAt(FromVector3(High), ?Rotation := option{FromRotation(Rot)})
            if (Gen = Generation):
                if (NewAgent := MaybeNew?):
                    set GuardAgent = option{NewAgent}
                    PLog("P5 SpawnAt com alvo {V0(High)}")
                    ProbeReport(NewAgent, "P5 spawn em WP0+90", WP0, Gen)
                else:
                    PLog("P5 ERRO: SpawnAt falhou (spawner no limite?)")
        PLog("FIM")

    # --- DIAGNÓSTICO DE ALCANCE (DiagReachMap) ---

    ReachLog(Msg : string):void =
        Print("[REACH][{GuardName}] {Msg}", ?Duration := 0.0)

    # o = chegou, p = parcial, ? = interrompido, b = bloqueado, x = sem caminho.
    ReachChar(R : navigation_result):string =
        case (R):
            navigation_result.Reached => "o"
            navigation_result.PartiallyReached => "p"
            navigation_result.Interrupted => "?"
            navigation_result.Blocked => "b"
            navigation_result.Unreachable => "x"

    # NavigateTo sem caminho parcial: sem caminho volta Unreachable na hora; ainda andando depois de Wait = "o".
    ReachProbe(Nav : navigatable, Target : vector3, Wait : float)<suspends>:string =
        var Res : string = "o"
        race:
            block:
                R := Nav.NavigateTo(MakeNavigationTarget(Target), ?MovementType := movement_types.Walking, ?AllowPartialPath := false)
                set Res = ReachChar(R)
            Sleep(Wait)
        Nav.StopNavigation()
        Res

    # Stand = centro da cápsula em pé no ponto. Solta 150 cm acima e vê onde ele para depois de 2,5 s.
    ReachDrop(Char : fort_character, Label : string, Stand : vector3)<suspends>:void =
        Start := Stand + vector3{X := 0.0, Y := 0.0, Z := 150.0}
        MaybeOffset := TryTeleportUp(Char, Start, Char.GetTransform().Rotation, 100.0)
        if (Offset := MaybeOffset?):
            Sleep(2.5)
            P := Char.GetTransform().Translation
            Verdict := if (P.Z < Stand.Z - 100.0) then "ATRAVESSOU o piso" else if (P.Z > Stand.Z + 40.0) then "ficou acima (em algo)" else "pousou no piso"
            ReachLog("SOLTURA {Label}: solto em Z {F0(Start.Z + Offset)}, piso em pé {F0(Stand.Z)} -> {Verdict} | {CharState(Char)}")
        else:
            ReachLog("SOLTURA {Label}: teleporte para {V0(Start)} falhou")

    # Põe de pé no ponto (teleporte, no máximo 30 cm acima), sem navegação, e vê se ele fica ou atravessa o piso.
    ReachStand(Char : fort_character, Label : string, Stand : vector3)<suspends>:void =
        if (Nav := Char.GetNavigatable[]):
            Nav.StopNavigation()
        MaybeOffset := TryTeleportUp(Char, Stand, Char.GetTransform().Rotation, 30.0)
        if (Offset := MaybeOffset?):
            var MinZ : float = Stand.Z + Offset
            for (I := 1..15):
                Sleep(0.2)
                set MinZ = Min(MinZ, Char.GetTransform().Translation.Z)
            P := Char.GetTransform().Translation
            Verdict := if (MinZ < Stand.Z - 100.0) then "ATRAVESSOU o piso" else "ficou de pé"
            ReachLog("DE PÉ {Label} {V0(Stand)} (+{F0(Offset)}): {Verdict} | Z mínimo {F0(MinZ)} | {CharState(Char)}")
        else:
            ReachLog("DE PÉ {Label}: teleporte para {V0(Stand)} falhou (ponto ocupado)")

    ReachGoHome(Char : fort_character, Home : vector3)<suspends>:void =
        P := Char.GetTransform().Translation
        if (DistanceXY(P, Home) > 30.0 or Abs(P.Z - Home.Z) > 40.0):
            MaybeOffset := TryTeleportUp(Char, Home, Char.GetTransform().Rotation, 150.0)
            if (not MaybeOffset?):
                ReachLog("ERRO: volta para a âncora falhou")
            Sleep(0.15)

    ReachMap(Agent : agent, Gen : int)<suspends>:void =
        A := FromVector3(DiagReachAnchor)
        P1 := FromVector3(DiagReachMin)
        P2 := FromVector3(DiagReachMax)
        Lo := vector3{X := Min(P1.X, P2.X), Y := Min(P1.Y, P2.Y), Z := P1.Z}
        Hi := vector3{X := Max(P1.X, P2.X), Y := Max(P1.Y, P2.Y), Z := P1.Z}
        Step := Max(DiagReachStep, 25.0)
        Sleep(2.0)
        if (Gen = Generation, Char := Agent.GetFortCharacter[], Nav := Char.GetNavigatable[]):
            MaybeOffset := TryTeleportUp(Char, A, IdentityRotation(), 150.0)
            if (not MaybeOffset?):
                ReachLog("ERRO: teleporte para a âncora {V0(A)} falhou")
                return
            Sleep(1.0)
            Home := Char.GetTransform().Translation
            ReachLog("INÍCIO âncora {V0(Home)} | x {F0(Lo.X)} a {F0(Hi.X)}, y {F0(Hi.Y)} a {F0(Lo.Y)}, z {F0(Lo.Z)}, passo {F0(Step)} | {CharState(Char)}")
            # Soltura: 1,5 m acima do ponto em pé, sem navegação. Pousou no piso ou atravessou?
            ReachDrop(Char, "âncora", Home)
            for (R -> Routine : Routines, W -> WP : Routine.Waypoints, Gen = Generation):
                ReachDrop(Char, "rotina {R} WP{W}", WP.GetTransform().Translation + vector3{X := 0.0, Y := 0.0, Z := 85.0})
            # De pé, parado e sem navegação em cada ponto (piso + 85 = centro da cápsula em pé).
            for (I -> SP : DiagStandPoints, Gen = Generation):
                ReachStand(Char, "ponto {I}", FromVector3(SP) + vector3{X := 0.0, Y := 0.0, Z := 85.0})
            ReachStand(Char, "âncora (controle)", Home)
            ReachGoHome(Char, Home)
            Sleep(0.5)
            if (not DiagReachGrid?):
                ReachLog("FIM (sem grade)")
                return
            # Varredura em zigue-zague: anda de verdade de ponto em ponto (1 passo de distância). O alvo fora do
            # navmesh ligado é projetado na borda mais próxima: ele anda até lá e volta "x". Assim ele nunca sai
            # da área principal; só depois de cair volta ao último ponto alcançado.
            if (NCols := Floor[(Hi.X - Lo.X) / Step] + 1, NCols > 0):
                var LastGood : vector3 = Home
                var Row : int = 0
                var Y : float = Hi.Y
                var XRight : float = Lo.X
                for (I := 1..NCols - 1):
                    set XRight += Step
                loop:
                    if (Y < Lo.Y or Gen <> Generation):
                        break
                    var Cells : []string = for (I := 0..NCols - 1) { "." }
                    LeftToRight := logic{Mod[Row, 2] = 0}
                    var C : int = if (LeftToRight?) then 0 else NCols - 1
                    var X : float = if (LeftToRight?) then Lo.X else XRight
                    loop:
                        if (C < 0 or C >= NCols or Gen <> Generation):
                            break
                        Target := vector3{X := X, Y := Y, Z := Lo.Z}
                        From := Char.GetTransform().Translation
                        D := DistanceXY(From, Target)
                        T0 := GetSimulationElapsedTime()
                        var Res : string = "t"
                        race:
                            block:
                                R := Nav.NavigateTo(MakeNavigationTarget(Target), ?MovementType := movement_types.Walking, ?ReachRadius := 50.0, ?AllowPartialPath := false)
                                set Res = ReachChar(R)
                            Sleep(Max(4.0, D / 100.0))
                        Nav.StopNavigation()
                        Took := GetSimulationElapsedTime() - T0
                        Here := Char.GetTransform().Translation
                        # Só vale terminar na altura do andar: abaixo = caiu; acima = subiu num móvel ou trocou de andar.
                        if (Here.Z < Home.Z - 100.0):
                            set Res = "F"
                            ReachLog("QUEDA indo de {V0(From)} para {V0(Target)}; parou em {V0(Here)}")
                            ReachGoHome(Char, LastGood)
                        else if (Here.Z > Home.Z + 40.0):
                            set Res = "u"
                            ReachLog("SUBIU indo de {V0(From)} para {V0(Target)}; parou em {V0(Here)}")
                            ReachGoHome(Char, LastGood)
                        else if (Res = "o"):
                            if (Took > Max(3.0, 3.0 * D / 300.0)):
                                set Res = "s"
                                ReachLog("LENTO {F2(Took)}s para {F0(D)}cm até {V0(Target)}")
                            set LastGood = Here
                        if (set Cells[C] = Res) {}
                        set C += if (LeftToRight?) then 1 else -1
                        set X += if (LeftToRight?) then Step else -Step
                    var Line : string = ""
                    for (Cell : Cells):
                        set Line += Cell
                    ReachLog("y {F0(Y)} | {Line}")
                    set Row += 1
                    set Y -= Step
            ReachLog("FIM")
        else:
            ReachLog("ERRO: sem fort_character/navigatable")

    # --- DIAGNÓSTICO DE MÓVEL (DiagPropTest) ---

    PropLog(Msg : string):void =
        Print("[PROP][{GuardName}] {Msg}", ?Duration := 0.0)

    PropThenReach(Agent : agent, Gen : int)<suspends>:void =
        PropTest(Agent, Gen)
        if (DiagReachMap?, Gen = Generation):
            ReachMap(Agent, Gen)

    PropTest(Agent : agent, Gen : int)<suspends>:void =
        Sleep(2.0)
        if (Gen = Generation, Char := Agent.GetFortCharacter[], Nav := Char.GetNavigatable[]):
            PropLog("INÍCIO {DiagPropTargets.Length} móveis, linha de ±{F0(DiagPropHalfLine)} cm no eixo X | {CharState(Char)}")
            for (I -> SP : DiagPropTargets, Gen = Generation):
                Center := FromVector3(SP)
                Label := if (L := DiagPropLabels[I]) then L else "móvel {I}"
                PA := Center + vector3{X := -DiagPropHalfLine, Y := 0.0, Z := 0.0}
                PB := Center + vector3{X := DiagPropHalfLine, Y := 0.0, Z := 0.0}
                PropRun(Char, Nav, Label, "centro", PA, Center, Center, Gen)
                PropRun(Char, Nav, Label, "linha A->B", PA, PB, Center, Gen)
                PropRun(Char, Nav, Label, "linha B->A", PB, PA, Center, Gen)
            PropLog("FIM")
        else:
            PropLog("ERRO: sem fort_character/navigatable")

    # Start/Goal/Center no nível do piso. O guarda é posto de pé em Start e anda até Goal; a trilha é medida
    # em relação ao centro do móvel (dx, dy em cm; dz = altura do centro da cápsula menos a de pé no início).
    PropRun(Char : fort_character, Nav : navigatable, Label : string, Kind : string, Start : vector3, Goal : vector3, Center : vector3, Gen : int)<suspends>:void =
        if (Gen <> Generation):
            return
        Nav.StopNavigation()
        StandAt := Start + vector3{X := 0.0, Y := 0.0, Z := 85.0}
        MaybeOffset := TryTeleportUp(Char, StandAt, Char.GetTransform().Rotation, 60.0)
        if (not MaybeOffset?):
            PropLog("{Label} {Kind}: teleporte para {V0(StandAt)} falhou")
            return
        Sleep(1.5)
        S := Char.GetTransform().Translation
        var MinD : float = DistanceXY(S, Center)
        var MaxDev : float = 0.0
        var MinZ : float = S.Z
        var MaxZ : float = S.Z
        var Track : string = ""
        var Tick : int = 0
        var Res : string = "tempo"
        T0 := GetSimulationElapsedTime()
        race:
            block:
                R := Nav.NavigateTo(MakeNavigationTarget(Goal), ?MovementType := movement_types.Walking, ?ReachRadius := 30.0)
                set Res = NavResultName(R)
            loop:
                Sleep(0.1)
                P := Char.GetTransform().Translation
                set MinD = Min(MinD, DistanceXY(P, Center))
                set MaxDev = Max(MaxDev, Abs(P.Y - Center.Y))
                set MinZ = Min(MinZ, P.Z)
                set MaxZ = Max(MaxZ, P.Z)
                if (Mod[Tick, 3] = 0):
                    set Track += " ({F0(P.X - Center.X)},{F0(P.Y - Center.Y)},{F0(P.Z - S.Z)})"
                set Tick += 1
            Sleep(12.0)
        Nav.StopNavigation()
        Took := GetSimulationElapsedTime() - T0
        E := Char.GetTransform().Translation
        Verdict := if (MinZ < S.Z - 100.0) then "CAIU" else if (MaxZ > S.Z + 25.0) then "SUBIU" else "no piso"
        PropLog("{Label} {Kind}: {Res} em {F2(Took)}s | {Verdict} | fim dx {F0(E.X - Center.X)} dy {F0(E.Y - Center.Y)} dz {F0(E.Z - S.Z)} | menor dist ao centro {F0(MinD)} | desvio lateral máx {F0(MaxDev)} | dz {F0(MinZ - S.Z)}..{F0(MaxZ - S.Z)}")
        PropLog("{Label} {Kind} trilha:{Track}")

    # Leva o jogador para trás de cada waypoint (virado para ele) e, por último, para onde o guarda nasceu.
    RunDiagTour(Gen : int)<suspends>:void =
        Sleep(DiagTourDelay)
        var Stop : int = 0
        for (R -> Routine : Routines, W -> WP : Routine.Waypoints, Gen = Generation):
            T := WP.GetTransform()
            set Stop += 1
            TourStop(Stop, "rotina {R} WP{W}", T.Translation, T.Rotation)
        if (Gen = Generation, DiagSpawnPos.Z <> 0.0):
            set Stop += 1
            TourStop(Stop, "onde o guarda nasceu (P0)", DiagSpawnPos - vector3{X := 0.0, Y := 0.0, Z := 85.0}, IdentityRotation())
        TLog("FIM")

    TourStop(N : int, Label : string, Target : vector3, Rot : rotation)<suspends>:void =
        Fwd := Rot.GetLocalForward()
        var ViewRot : rotation = Rot
        if (Yaw := Rot.GetYawPitchRollDegrees()[0]):
            set ViewRot = MakeRotationFromYawPitchRollDegrees(Yaw, DiagTourPitch, 0.0)
        Players := GetPlayspace().GetPlayers()
        if (Player := Players[0], Char := Player.GetFortCharacter[]):
            var Done : logic = false
            for (Back : array{300.0, 150.0, 0.0}, not Done?):
                MaybeOffset := TryTeleportUp(Char, Target - Fwd * Back, ViewRot, 150.0)
                if (Offset := MaybeOffset?):
                    set Done = true
                    TLog("parada {N} ({Label}) | alvo {V0(Target)} | jogador em {V0(Char.GetTransform().Translation)} | recuo {F0(Back)} +Z {F0(Offset)}")
            if (not Done?):
                TLog("parada {N} ({Label}) | ERRO: teleporte do jogador falhou perto de {V0(Target)}")
        else:
            TLog("parada {N} ({Label}) | ERRO: sem jogador")
        Sleep(DiagTourStopTime)

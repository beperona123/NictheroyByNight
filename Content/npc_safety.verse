using { /Fortnite.com/Characters }
using { /Fortnite.com/AI }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/SpatialMath }

# NavigateTo novo devolve result(sucesso, erro); o enum guarda um valor só para comparar e logar.
# Erro desconhecido conta como Unreachable e sucesso desconhecido como Reached (os enums são abertos)
npc_nav_result<public> := enum:
    Reached
    PartiallyReached
    Interrupted
    Blocked
    Unreachable

(Char : fort_character).GetNpcActions<public>()<transacts><decides>:npc_actions_component =
    Char.GetEntity[].GetComponent[npc_actions_component]

ToNpcNavResult<public>(Result : result(navigation_action_success_type, navigation_action_error_type)):npc_nav_result =
    if (Success := Result.GetSuccess[]):
        case (Success):
            navigation_action_success_type.PartiallyReached => npc_nav_result.PartiallyReached
            _ => npc_nav_result.Reached
    else if (Error := Result.GetError[]):
        case (Error):
            navigation_action_error_type.Interrupted => npc_nav_result.Interrupted
            navigation_action_error_type.Blocked => npc_nav_result.Blocked
            _ => npc_nav_result.Unreachable
    else:
        npc_nav_result.Unreachable

# Rotas de diagnóstico: teleporte somente na preparação; cada trecho é percorrido de verdade.
# Sem recuperação automática: queda, timeout e erro reprovam o trecho.
RunNpcRouteTest(Char : fort_character, Label : string, Points : []vector3, Repeats : int, Walk : logic, Speed : float)<suspends>:void =
    if (Start := Points[0], Nav := Char.GetNpcActions[]):
        Offset := TeleportCharUp(Char, Start, Char.GetTransform().Rotation, 30.0)
        if (not Offset?):
            Print("[NPC_TEST] SETUP_FAIL npc={Label}", ?Duration := 0.0)
            return
        Sleep(1.0)
        var Failures : int = 0
        Print("[NPC_TEST] START npc={Label}", ?Duration := 0.0)
        SafeSpeed := Max(0.5, Min(2.0, Speed))
        set Nav.MovementSpeedMultiplier = SafeSpeed
        Mode := if (Walk?) then movement_type.Walking else movement_type.Running
        for (Lap := 1..Max(1, Repeats)):
            for (Step -> Goal : Points):
                From := Char.GetTransform().Translation
                Started := GetSimulationElapsedTime()
                var Outcome : string = "TIMEOUT"
                race:
                    block:
                        Result := ToNpcNavResult(Nav.NavigateTo(MakeNavigationTarget(Goal), ?MovementType := Mode, ?ReachRadius := 60.0, ?AllowPartialPath := false))
                        set Outcome = case (Result):
                            npc_nav_result.Reached => "REACHED"
                            npc_nav_result.PartiallyReached => "PARTIAL"
                            npc_nav_result.Interrupted => "INTERRUPTED"
                            npc_nav_result.Blocked => "BLOCKED"
                            npc_nav_result.Unreachable => "UNREACHABLE"
                    Sleep(Min(60.0, Max(12.0, Distance(From, Goal) / (50.0 * SafeSpeed) + 8.0)))
                    block:
                        loop:
                            Sleep(0.1)
                            if (Char.GetTransform().Translation.Z < Min(From.Z, Goal.Z) - 120.0):
                                set Outcome = "FELL"
                                break
                Nav.StopNavigation()
                Here := Char.GetTransform().Translation
                if (Outcome <> "REACHED" or Distance(Here, Goal) > 150.0):
                    set Failures += 1
                Print("[NPC_TEST] STEP npc={Label} lap={Lap} step={Step} result={Outcome} seconds={GetSimulationElapsedTime() - Started} from=({From.X},{From.Y},{From.Z}) goal=({Goal.X},{Goal.Y},{Goal.Z}) actual=({Here.X},{Here.Y},{Here.Z}) failures={Failures}", ?Duration := 0.0)
                Sleep(0.2)
        Print("[NPC_TEST] END npc={Label} failures={Failures}", ?Duration := 0.0)

# Complementa a imobilidade: passos curtos alternados numa quina também são travamento.
# Só alimentar enquanto existe intenção de deslocamento; Reset em pausas legítimas.
npc_motion_tracker := class:
    var Anchor : vector3 = vector3{}
    var Initialized : logic = false
    var ConfinedTime : float = 0.0

    Reset()<transacts>:void =
        set Initialized = false
        set ConfinedTime = 0.0

    Update(Pos : vector3, Dt : float)<transacts>:logic =
        if (not Initialized? or Distance(Pos, Anchor) > 200.0):
            set Initialized = true
            set Anchor = Pos
            set ConfinedTime = 0.0
            return false
        set ConfinedTime += Dt
        if (ConfinedTime >= 6.0):
            set ConfinedTime = 0.0
            return true
        return false

# Candidatos devem ser previamente aprovados na arena e no estado da quest.
# Sem candidato distante de todos os jogadores, não faz teleporte surpresa.
FindNpcRecoveryPoint(Points : []vector3, Players : []player, From : vector3, MinPlayerDistance : float)<transacts>:?vector3 =
    var Best : ?vector3 = false
    var BestDistance : float = 100000000.0
    for (Point : Points):
        D := Distance(Point, From)
        var Clear : logic = true
        for (P : Players, C := P.GetFortCharacter[], C.IsActive[]):
            if (Distance(Point, C.GetTransform().Translation) < MinPlayerDistance):
                set Clear = false
        if (Clear?, D > 200.0, D < BestDistance):
            set BestDistance = D
            set Best = option{Point}
    Best

# Proteções comuns dos NPCs (guard_device, vampire_chase_manager, ritual_chase_manager).
#
# Queda pelo piso, provada no MAC em 2026-11-02 (89 quedas, todas iguais): quando uma ordem de navegação
# termina na borda do navmesh encostada num móvel (alvo inalcançável), o NPC do Fortnite atravessa o piso
# e cai no terreno embaixo do prédio. O piso existe (o jogador anda nele). Por isso o NPC precisa de um
# rastreador que saiba onde ele pisou por último e perceba a queda logo no começo.

# Teleporta para Base + Z, subindo de 10 em 10 cm até MaxUp (se algo ocupa o ponto). Retorna o deslocamento
# que funcionou. MaxUp pequeno (150) para nunca parar no andar de cima nem no telhado.
TeleportCharUp(Char : fort_character, Base : vector3, Rot : rotation, MaxUp : float):?float =
    var Offset : float = 0.0
    loop:
        if (Offset > MaxUp):
            return false
        if (Char.TeleportTo[Base + vector3{X := 0.0, Y := 0.0, Z := Offset}, Rot]):
            return option{Offset}
        set Offset += 10.0

# Chamar Update a cada Dt segundos enquanto o NPC estiver livre (fora de stun, teleporte e game over) e
# Reset sempre que outro sistema mover o NPC de propósito.
npc_fall_tracker := class:
    # Posições no chão das últimas amostras (6 x 0,2 s = ~1,2 s)
    var Ring : []vector3 = array{vector3{}, vector3{}, vector3{}, vector3{}, vector3{}, vector3{}}
    var Next : int = 0
    var Count : int = 0
    var GroundZ : float = 0.0
    var HasGround : logic = false
    var AirTime : float = 0.0
    var LastDrop : float = 0.0

    Reset()<transacts>:void =
        set Next = 0
        set Count = 0
        set HasGround = false
        set AirTime = 0.0

    # Depois de um teleporte: já começa sabendo o chão do ponto de destino (centro da cápsula em pé). Sem isso,
    # uma queda logo após o teleporte (antes da primeira amostra no chão) não teria referência e passaria.
    Seed(Pos : vector3)<transacts>:void =
        Reset()
        set GroundZ = Pos.Z
        set HasGround = true
        if (set Ring[0] = Pos) {}
        set Next = 1
        set Count = 1

    # true = caiu pelo piso: está MaxDrop cm abaixo do último chão (no ar ou já no terreno de baixo),
    # ou no ar há mais de MaxAirTime s (queda no vazio). Escada e rampa descem aos poucos, então o
    # último chão acompanha e não dispara.
    # MinZ > 0: centro da cápsula abaixo disso = caiu, mesmo sem referência de chão (andando no terreno de baixo).
    Update(Char : fort_character, Dt : float, MaxDrop : float, MaxAirTime : float, ?MinZ : float = 0.0)<transacts>:logic =
        Pos := Char.GetTransform().Translation
        if (MinZ > 0.0, Pos.Z < MinZ):
            set LastDrop = GroundZ - Pos.Z
            return true
        Grounded := logic{Char.IsOnGround[]}
        if (HasGround?):
            set LastDrop = GroundZ - Pos.Z
            if (LastDrop > MaxDrop):
                return true
        if (Grounded?):
            set AirTime = 0.0
            set GroundZ = Pos.Z
            set HasGround = true
            if (set Ring[Next] = Pos) {}
            if (N := Mod[Next + 1, Ring.Length]):
                set Next = N
            set Count = Min(Count + 1, Ring.Length)
            return false
        set AirTime += Dt
        return logic{HasGround?, AirTime > MaxAirTime}

    # Onde ele pisou ~1 s antes da queda (longe da borda onde caiu). Centro da cápsula, pronto para TeleportTo
    SafePosition()<transacts><decides>:vector3 =
        Count > 0
        Index := if (Count < Ring.Length) then 0 else Next
        Ring[Index]

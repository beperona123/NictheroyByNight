using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/Diagnostics }

# Fonte única da velocidade dos jogadores.
# Movement modulators não somam: a última ativação substitui a anterior.
# Por isso cada combinação tem seu próprio modulador e o código escolhe qual aplicar.
# A zona base (City/Pier, Movement Multiplier 50%) multiplica por cima. Teto do Speed do modulador = 3.0.
#   fora da perseguição sem compra  -> nenhum               (efetivo 0.5)
#   fora da perseguição com compra  -> BoostModulator 2.0   (efetivo 1.0)
#   perseguição sem compra          -> ChaseModulator 2.0   (efetivo 1.0)
#   perseguição com compra          -> ChaseBoostModulator 3.0 (efetivo 1.5)
# A perseguição é por jogador: quem entra/reentra na sessão começa sempre no base (+ boost da loja).
player_speed_manager_device := class(creative_device):

    @editable ChaseModulator : movement_modulator_device = movement_modulator_device{}
    @editable ChaseBoostModulator : movement_modulator_device = movement_modulator_device{}
    # Os moduladores usam duração Infinite: o efeito só é ativado e desativado, nunca reaplicado.
    @editable BoostModulator : movement_modulator_device = movement_modulator_device{}

    # Diagnóstico: loga a velocidade real de um jogador sorteado, com estado e zona base.
    @editable DiagSpeedLog : logic = true
    @editable DiagSampleInterval : float = 0.25
    @editable CityBaseZone : mutator_zone_device = mutator_zone_device{}
    @editable PierBaseZone : mutator_zone_device = mutator_zone_device{}

    var Boosted : [player]logic = map{}
    var Chasing : [player]logic = map{}

    Log(Msg : string):void =
        Print("[PlayerSpeed] {Msg}", ?Duration := 0.0)

    OnBegin<override>()<suspends>:void =
        GetPlayspace().PlayerAddedEvent().Subscribe(OnPlayerAdded)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerRemoved)
        ChaseModulator.Enable()
        ChaseBoostModulator.Enable()
        BoostModulator.Enable()
        for (Player : GetPlayspace().GetPlayers()):
            OnPlayerAdded(Player)
        if (DiagSpeedLog?):
            spawn{ RunSpeedDiag() }

    # Chamado pelos managers de perseguição (pós-praia e ritual).
    # Liga a corrida para os jogadores presentes agora; desliga para todos.
    SetChaseActive<public>(Active : logic):void =
        var NewMap : [player]logic = map{}
        if (Active?):
            for (Player : GetPlayspace().GetPlayers()):
                if (set NewMap[Player] = true) {}
        set Chasing = NewMap
        Log("perseguição ativa={if (Active?) then "sim" else "não"}")
        for (Player : GetPlayspace().GetPlayers()):
            ApplyFor(Player)

    # Chamado pela loja quando o jogador compra ou já possui o boost.
    GrantBoost<public>(Player : player):void =
        if (set Boosted[Player] = true) {}
        Log("boost concedido a um jogador")
        ApplyFor(Player)

    # Chamado pela loja em caso de reembolso.
    RevokeBoost<public>(Player : player):void =
        if (set Boosted[Player] = false) {}
        ApplyFor(Player)

    ApplyFor(Player : player):void =
        HasBoost := if (Boosted[Player]?) then true else false
        IsChasing := if (Chasing[Player]?) then true else false
        ClearAll(Player)
        if (IsChasing?):
            if (HasBoost?):
                ChaseBoostModulator.Activate(Player)
            else:
                ChaseModulator.Activate(Player)
        else if (HasBoost?):
            BoostModulator.Activate(Player)
        Log("aplicado: corrida={if (IsChasing?) then "sim" else "não"} boost={if (HasBoost?) then "sim" else "não"}")

    ClearAll(Player : player):void =
        ChaseModulator.Deactivate(Player)
        ChaseBoostModulator.Deactivate(Player)
        BoostModulator.Deactivate(Player)

    OnPlayerAdded(Player : player):void =
        # Quem (re)entra nunca herda a corrida de uma perseguição em andamento.
        if (set Chasing[Player] = false) {}
        ApplyFor(Player)
        spawn{ WatchRespawns(Player) }

    # Ao renascer o personagem perde os efeitos; reaplica o estado atual do jogador.
    WatchRespawns(Player : player)<suspends>:void =
        loop:
            if (not Player.IsActive[]):
                break
            if (Char := Player.GetFortCharacter[]):
                Char.EliminatedEvent().Await()
                loop:
                    Sleep(0.5)
                    if (not Player.IsActive[]):
                        break
                    if (C := Player.GetFortCharacter[], C.IsActive[]):
                        break
                if (Player.IsActive[]):
                    ApplyFor(Player)
            else:
                Sleep(1.0)

    OnPlayerRemoved(Player : player):void =
        var NewBoosted : [player]logic = map{}
        for (Key -> Value : Boosted, Key <> Player):
            if (set NewBoosted[Key] = Value) {}
        set Boosted = NewBoosted
        var NewChasing : [player]logic = map{}
        for (Key -> Value : Chasing, Key <> Player):
            if (set NewChasing[Key] = Value) {}
        set Chasing = NewChasing

    # --- DIAGNÓSTICO DE VELOCIDADE ---

    ActiveModulatorName(Player : player):string =
        HasBoost := if (Boosted[Player]?) then true else false
        IsChasing := if (Chasing[Player]?) then true else false
        if (IsChasing?):
            if (HasBoost?) then "ChaseBoost" else "Chase"
        else:
            if (HasBoost?) then "ShopBoost" else "nenhum"

    ZoneName(Player : player):string =
        if (CityBaseZone.IsInVolume[Player]) then "City50"
        else if (PierBaseZone.IsInVolume[Player]) then "Pier50"
        else "fora"

    F0(V : float):string =
        if (I := Round[V]) then "{I}" else "?"

    HorizontalSpeed(A : vector3, B : vector3, Dt : float):float =
        DX := B.X - A.X
        DY := B.Y - A.Y
        if (Dt > 0.0) then Sqrt(DX * DX + DY * DY) / Dt else 0.0

    PickPlayer():?player =
        Players := GetPlayspace().GetPlayers()
        if (Players.Length > 0, P := Players[GetRandomInt(0, Players.Length - 1)]):
            option{P}
        else:
            false

    # A cada amostra loga a velocidade horizontal (cm/s) medida pela posição e pela GetLinearVelocity.
    # A cada 5 s loga o pico por combinação zona+modulador (andando reto, sem pular, o pico é a velocidade máxima).
    RunSpeedDiag()<suspends>:void =
        Interval := Max(DiagSampleInterval, 0.1)
        var Target : ?player = false
        var LastPos : vector3 = vector3{}
        var HasLast : logic = false
        var Peaks : [string]float = map{}
        var NextSummary : float = GetSimulationElapsedTime() + 5.0
        loop:
            Sleep(Interval)
            if (not (Target? and (P0 := Target?, P0.IsActive[]))):
                set Target = PickPlayer()
                set HasLast = false
                if (Target?):
                    Log("DIAG jogador sorteado para medir velocidade")
            if (Player := Target?, Char := Player.GetFortCharacter[], Char.IsActive[]):
                Pos := Char.GetTransform().Translation
                Vel := FromVector3(Char.GetLinearVelocity())
                VelH := Sqrt(Vel.X * Vel.X + Vel.Y * Vel.Y)
                Key := "{ZoneName(Player)}+{ActiveModulatorName(Player)}"
                Ground := if (Char.IsOnGround[]) then "chão" else "ar"
                Crouch := if (Char.IsCrouching[]) then " agachado" else ""
                if (HasLast?):
                    PosH := HorizontalSpeed(LastPos, Pos, Interval)
                    if (VelH > 1.0 or PosH > 1.0):
                        Log("DIAG t {F0(GetSimulationElapsedTime())} {Key} vel {F0(VelH)} pos {F0(PosH)} cm/s {Ground}{Crouch}")
                    if (Ground = "chão", Crouch = ""):
                        Prev := if (Old := Peaks[Key]) then Old else 0.0
                        if (VelH > Prev, set Peaks[Key] = VelH) {}
                set LastPos = Pos
                set HasLast = true
            Now := GetSimulationElapsedTime()
            if (Now >= NextSummary):
                set NextSummary = Now + 5.0
                for (K -> V : Peaks):
                    Log("DIAG PICO {K} = {F0(V)} cm/s")

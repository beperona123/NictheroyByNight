using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/SpatialMath }

# Estrutura interna de estado de cada uma das 5 cruzes
cross_data := class:
    Prop : creative_prop
    Button : button_device
    ExpectedPosition : int
    InitialPosition : int
    var CurrentPosition : int = 0
    var BaseRotation : rotation = IdentityRotation()
    var WorldPosition : vector3 = vector3{}

# Handler para clique no botão de cada cruz
cross_turn_button_handler := class:
    Device : cross_ritual_device
    CrossIndex : int

    OnInteracted(Agent : agent) : void =
        Device.HandleTurn(CrossIndex, Agent)

# Dispositivo principal que gerencia o puzzle das cruzes
cross_ritual_device := class(creative_device):

    # --- CRUZ 1 ---
    @editable Cross1_Prop : creative_prop = creative_prop{}
    @editable Cross1_Button : button_device = button_device{}
    @editable Cross1_ExpectedPosition : int = 0    # 0 = Cima, 1 = 45° CW, 2 = Direita (90°), etc. (0..7)
    @editable Cross1_InitialPosition : int = 0     # Posição de início (0..7)

    # --- CRUZ 2 ---
    @editable Cross2_Prop : creative_prop = creative_prop{}
    @editable Cross2_Button : button_device = button_device{}
    @editable Cross2_ExpectedPosition : int = 0
    @editable Cross2_InitialPosition : int = 0

    # --- CRUZ 3 ---
    @editable Cross3_Prop : creative_prop = creative_prop{}
    @editable Cross3_Button : button_device = button_device{}
    @editable Cross3_ExpectedPosition : int = 0
    @editable Cross3_InitialPosition : int = 0

    # --- CRUZ 4 ---
    @editable Cross4_Prop : creative_prop = creative_prop{}
    @editable Cross4_Button : button_device = button_device{}
    @editable Cross4_ExpectedPosition : int = 0
    @editable Cross4_InitialPosition : int = 0

    # --- CRUZ 5 ---
    @editable Cross5_Prop : creative_prop = creative_prop{}
    @editable Cross5_Button : button_device = button_device{}
    @editable Cross5_ExpectedPosition : int = 0
    @editable Cross5_InitialPosition : int = 0

    # Configurações de giro
    @editable StepDegrees : float = 45.0
    @editable TurnTime : float = 0.35
    @editable ClockwiseSign : float = 1.0     # Mudar para -1.0 se o giro visual da parede for invertido
    @editable RotationAxis : string = "Y"     # Eixo local de rotação ("X", "Y" ou "Z") no plano da parede

    # Gatilhos, Sons e Cutscene
    @editable TurnSound : audio_player_device = audio_player_device{}
    @editable SolvedSound : audio_player_device = audio_player_device{}
    @editable SolvedTrigger : trigger_device = trigger_device{}                 # Disparado quando as 5 estão na posição correta
    @editable ProgressTracker : tracker_device = tracker_device{}   
    @editable GrimoireTracker : tracker_device = tracker_device{}   
    @editable GrimoireTrackerIndex : int = 0           # Atualiza o Tracker de progresso
    @editable CounterUpdateTrigger : trigger_device = trigger_device{} 
    @editable ReadGrimoireTrigger : trigger_device = trigger_device{} 
    
    @editable QuestHDevice : quest_hud_device = quest_hud_device{}

    # Integração com grimório / quests
    @editable UnlockTrigger : trigger_device = trigger_device{}                 # Disparado ao libertar o pai para liberar as cruzes
    @editable GrimoireButtonCell : button_device = button_device{}              # Leitura opcional na cela
    @editable GrimoireButtonAltar : button_device = button_device{}             # Leitura opcional no altar        # Dispara para completar quest do grimório

    # Estado interno
    var Crosses : []cross_data = array{}
    var IsTurningMap : [int]logic = map{}
    var IsSolved : logic = false
    var GrimoireRead : logic = false
    # Incrementado a cada reset; um giro em andamento iniciado antes do reset é descartado ao terminar.
    var ResetGeneration : int = 0
    # O tracker só é atribuído pela conclusão da M50 (grimório); se o jogador pular o grimório,
    # SetValue não tem jogador atribuído e o HUD fica em 0/5. Atribuímos nós mesmos uma vez.
    var TrackerAssigned : logic = false

    Log(Msg : string) : void =
        Print("[CrossRitual] {Msg}")

    ApplyRotation(BaseRot : rotation, AngleRad : float) : rotation =
        case (RotationAxis):
            "X" => BaseRot.ApplyRoll(AngleRad)
            "Z" => BaseRot.ApplyLocalRotationZ(AngleRad)
            _ => BaseRot.ApplyLocalRotationY(AngleRad)

    OnBegin<override>()<suspends> : void =
        Log("Inicializando novo sistema de cruzes em steps de 45 graus...")

        # Conecta botões do grimório (opcionais, leitura livre)
        UnlockTrigger.TriggeredEvent.Subscribe(OnUnlockTriggered)
        ReadGrimoireTrigger.TriggeredEvent.Subscribe(OnUnlockTriggered)

        # Monta a lista das 5 cruzes
        set Crosses = array{
            cross_data{ Prop := Cross1_Prop, Button := Cross1_Button, ExpectedPosition := Cross1_ExpectedPosition, InitialPosition := Cross1_InitialPosition },
            cross_data{ Prop := Cross2_Prop, Button := Cross2_Button, ExpectedPosition := Cross2_ExpectedPosition, InitialPosition := Cross2_InitialPosition },
            cross_data{ Prop := Cross3_Prop, Button := Cross3_Button, ExpectedPosition := Cross3_ExpectedPosition, InitialPosition := Cross3_InitialPosition },
            cross_data{ Prop := Cross4_Prop, Button := Cross4_Button, ExpectedPosition := Cross4_ExpectedPosition, InitialPosition := Cross4_InitialPosition },
            cross_data{ Prop := Cross5_Prop, Button := Cross5_Button, ExpectedPosition := Cross5_ExpectedPosition, InitialPosition := Cross5_InitialPosition }
        }

        # Inicializa cada cruz na sua posição e conecta o botão correspondente
        for (Idx -> Cross : Crosses):
            InitCross(Idx, Cross)

        Log("Todas as 5 cruzes estão prontas para interação!")

    InitCross(Idx : int, Cross : cross_data) : void =
        Transform := Cross.Prop.GetTransform()
        set Cross.BaseRotation = Transform.Rotation
        set Cross.WorldPosition = Transform.Translation
        set Cross.CurrentPosition = Cross.InitialPosition

        # Aplica a rotação inicial (InitialPosition * 45°)
        if (Cross.CurrentPosition > 0):
            AngleRad := DegreesToRadians(Cross.CurrentPosition * StepDegrees * ClockwiseSign)
            InitRot := ApplyRotation(Cross.BaseRotation, AngleRad)
            if (Cross.Prop.TeleportTo[Cross.WorldPosition, InitRot]) {}

        # Botão começa desabilitado até a quest de libertar o pai ser concluída
        Cross.Button.Disable()
        Cross.Button.InteractedWithEvent.Subscribe(cross_turn_button_handler{Device := Self, CrossIndex := Idx}.OnInteracted)

        Log("Cruz {Idx + 1} iniciada na Posicao {Cross.CurrentPosition} (Esperada: {Cross.ExpectedPosition}).")

    RestoreGrimoireQuest():void =
        Players := GetPlayspace().GetPlayers()
        for ( Player : Players):
            GrimoireTracker.Reset(Player)
            GrimoireTracker.Remove(Player)
        GrimoireTracker.AssignToAll()
        QuestHDevice.RestoreMainQuest(GrimoireTrackerIndex)

    
    OnUnlockTriggered(MaybeAgent : ?agent) : void =
        for (Cross : Crosses):
            Cross.Button.Enable()

    HandleTurn(Idx : int, Agent : agent) : void =
        if (IsSolved?):
            return

        if (Cross := Crosses[Idx]):
            if (IsTurningMap[Idx]?):
                return
            spawn{ ExecuteTurn(Idx, Cross, Agent) }

    # Game over: volta todas as cruzes à posição/transform inicial e recalcula o contador.
    ResetCrosses<public>() : void =
        if (IsSolved?):
            return

        set ResetGeneration += 1
        for (Idx -> Cross : Crosses):
            set Cross.CurrentPosition = Cross.InitialPosition
            AngleRad := DegreesToRadians(Cross.CurrentPosition * StepDegrees * ClockwiseSign)
            InitRot := ApplyRotation(Cross.BaseRotation, AngleRad)
            if (Cross.Prop.TeleportTo[Cross.WorldPosition, InitRot]) {}
            if (set IsTurningMap[Idx] = false) {}
            Cross.Button.Disable()

        var CorrectCount : int = 0
        for (Cross : Crosses, Cross.CurrentPosition = Cross.ExpectedPosition):
            set CorrectCount += 1
        Players := GetPlayspace().GetPlayers()
        for ( Player : Players):
            ProgressTracker.Reset(Player)
            ProgressTracker.Remove(Player)
        RestoreGrimoireQuest()
        Log("Reset das cruzes: posições iniciais restauradas ({CorrectCount}/5 corretas).")

    ExecuteTurn(Idx : int, Cross : cross_data, Agent : agent)<suspends> : void =
        if (set IsTurningMap[Idx] = true) {}
        Generation := ResetGeneration

        # Avança 1 passo no sentido horário (0 -> 1 -> 2 -> ... -> 7 -> 0)
        NumSteps := 8
        var NextPos : int = 0
        if (M := Mod[Cross.CurrentPosition + 1, NumSteps]):
            set NextPos = M
        set Cross.CurrentPosition = NextPos

        Log("Girando Cruz {Idx + 1} para a Posicao {Cross.CurrentPosition} (Esperada: {Cross.ExpectedPosition})...")

        # Calcula a rotação alvo com base na BaseRotation (Posição 0 = BaseRotation)
        AngleRad := DegreesToRadians(Cross.CurrentPosition * StepDegrees * ClockwiseSign)
        TargetRot := ApplyRotation(Cross.BaseRotation, AngleRad)

        # Botão desabilitado enquanto a cruz gira; só volta quando ela chega na próxima posição.
        Cross.Button.Disable()
        TurnSound.Play()
        MoveResult := Cross.Prop.MoveTo(Cross.WorldPosition, TargetRot, TurnTime)
        case (MoveResult):
            move_to_result.DestinationReached =>
                Log("Cruz {Idx + 1} alcançou a rotação da Posicao {Cross.CurrentPosition} com sucesso!")
            move_to_result.WillNotReachDestination =>
                Log("AVISO: Cruz {Idx + 1} MoveTo retornou WillNotReachDestination (verifique mobilidade/colisão). Tentando TeleportTo...")
                if (Cross.Prop.TeleportTo[Cross.WorldPosition, TargetRot]) {}

        # Um reset aconteceu durante o giro: reaplica o transform inicial e não conta este giro.
        if (Generation <> ResetGeneration):
            InitAngle := DegreesToRadians(Cross.CurrentPosition * StepDegrees * ClockwiseSign)
            InitRot := ApplyRotation(Cross.BaseRotation, InitAngle)
            if (Cross.Prop.TeleportTo[Cross.WorldPosition, InitRot]) {}
            return

        if (set IsTurningMap[Idx] = false) {}
        if (not IsSolved?):
            Cross.Button.Enable()

        # Verifica se todas as cruzes atingiram a posição esperada
        spawn{CheckPuzzleSolved(Agent)}

    CheckPuzzleSolved(Agent : agent)<suspends> : void =
        if (IsSolved?):
            return

        var CorrectCount : int = 0
        for (Cross : Crosses):
            if (Cross.CurrentPosition = Cross.ExpectedPosition):
                set CorrectCount += 1
                ProgressTracker.SetValue(CorrectCount)
                Sleep(0.5)
                CounterUpdateTrigger.Trigger()
        Log("Status do Puzzle: {CorrectCount}/5 cruzes corretas.")

        if (CorrectCount >= 5):
            set IsSolved = true
            Log("PUZZLE RESOLVIDO! Todas as 5 cruzes estao na posicao esperada!")
            
            # Toca som de vitória
            SolvedSound.Play()

            # Desativa os botões para não mexer mais
            for (Cross : Crosses):
                Cross.Button.Disable()

            # A cutscene final (CSD RitualComplete) é tocada só pelo ritual_chase_manager via SolvedTrigger -> StopRitualChase.
            SolvedTrigger.Trigger(Agent)

using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/SpatialMath }

cross_data := class:
    Prop : creative_prop
    Button : button_device
    ExpectedPosition : int
    InitialPosition : int
    var CurrentPosition : int = 0
    var BaseRotation : rotation = IdentityRotation()
    var WorldPosition : vector3 = vector3{}

cross_turn_button_handler := class:
    Device : cross_ritual_device
    CrossIndex : int

    OnInteracted(Agent : agent) : void =
        Device.HandleTurn(CrossIndex, Agent)

cross_ritual_device := class(creative_device):

    @editable Cross1_Prop : creative_prop = creative_prop{}
    @editable Cross1_Button : button_device = button_device{}
    @editable Cross1_ExpectedPosition : int = 0  # 0 = cima, 1 = 45° horário, 2 = 90° (0..7)
    @editable Cross1_InitialPosition : int = 0

    @editable Cross2_Prop : creative_prop = creative_prop{}
    @editable Cross2_Button : button_device = button_device{}
    @editable Cross2_ExpectedPosition : int = 0
    @editable Cross2_InitialPosition : int = 0

    @editable Cross3_Prop : creative_prop = creative_prop{}
    @editable Cross3_Button : button_device = button_device{}
    @editable Cross3_ExpectedPosition : int = 0
    @editable Cross3_InitialPosition : int = 0

    @editable Cross4_Prop : creative_prop = creative_prop{}
    @editable Cross4_Button : button_device = button_device{}
    @editable Cross4_ExpectedPosition : int = 0
    @editable Cross4_InitialPosition : int = 0

    @editable Cross5_Prop : creative_prop = creative_prop{}
    @editable Cross5_Button : button_device = button_device{}
    @editable Cross5_ExpectedPosition : int = 0
    @editable Cross5_InitialPosition : int = 0

    @editable StepDegrees : float = 45.0
    @editable TurnTime : float = 0.35
    @editable ClockwiseSign : float = 1.0  # -1.0 inverte o sentido visual do giro
    @editable RotationAxis : string = "Y"  # Eixo local no plano da parede (X, Y ou Z)

    @editable TurnSound : audio_player_device = audio_player_device{}
    @editable SolvedSound : audio_player_device = audio_player_device{}
    @editable SolvedTrigger : trigger_device = trigger_device{}
    @editable ProgressTracker : tracker_device = tracker_device{}   
    @editable GrimoireTracker : tracker_device = tracker_device{}   
    @editable GrimoireTrackerIndex : int = 0
    @editable CounterUpdateTrigger : trigger_device = trigger_device{} 
    @editable ReadGrimoireTrigger : trigger_device = trigger_device{} 
    
    @editable QuestHDevice : quest_hud_device = quest_hud_device{}

    @editable UnlockTrigger : trigger_device = trigger_device{}
    @editable GrimoireButtonCell : button_device = button_device{}
    @editable GrimoireButtonAltar : button_device = button_device{}

    var Crosses : []cross_data = array{}
    var IsTurningMap : [int]logic = map{}
    var IsSolved : logic = false
    var GrimoireRead : logic = false
    # Incrementado a cada reset; giro iniciado antes do reset é descartado ao terminar
    var ResetGeneration : int = 0
    # O tracker só recebe jogador pela conclusão da M50 (grimório); se o jogador pular o grimório,
    # SetValue fica sem jogador e o HUD em 0/5. Atribuímos uma vez aqui
    var TrackerAssigned : logic = false

    ApplyRotation(BaseRot : rotation, AngleRad : float) : rotation =
        case (RotationAxis):
            "X" => BaseRot.ApplyRoll(AngleRad)
            "Z" => BaseRot.ApplyLocalRotationZ(AngleRad)
            _ => BaseRot.ApplyLocalRotationY(AngleRad)

    OnBegin<override>()<suspends> : void =

        UnlockTrigger.TriggeredEvent.Subscribe(OnUnlockTriggered)
        ReadGrimoireTrigger.TriggeredEvent.Subscribe(OnUnlockTriggered)

        set Crosses = array{
            cross_data{ Prop := Cross1_Prop, Button := Cross1_Button, ExpectedPosition := Cross1_ExpectedPosition, InitialPosition := Cross1_InitialPosition },
            cross_data{ Prop := Cross2_Prop, Button := Cross2_Button, ExpectedPosition := Cross2_ExpectedPosition, InitialPosition := Cross2_InitialPosition },
            cross_data{ Prop := Cross3_Prop, Button := Cross3_Button, ExpectedPosition := Cross3_ExpectedPosition, InitialPosition := Cross3_InitialPosition },
            cross_data{ Prop := Cross4_Prop, Button := Cross4_Button, ExpectedPosition := Cross4_ExpectedPosition, InitialPosition := Cross4_InitialPosition },
            cross_data{ Prop := Cross5_Prop, Button := Cross5_Button, ExpectedPosition := Cross5_ExpectedPosition, InitialPosition := Cross5_InitialPosition }
        }

        for (Idx -> Cross : Crosses):
            InitCross(Idx, Cross)

    InitCross(Idx : int, Cross : cross_data) : void =
        Transform := Cross.Prop.GetTransform()
        set Cross.BaseRotation = Transform.Rotation
        set Cross.WorldPosition = Transform.Translation
        set Cross.CurrentPosition = Cross.InitialPosition

        if (Cross.CurrentPosition > 0):
            AngleRad := DegreesToRadians(Cross.CurrentPosition * StepDegrees * ClockwiseSign)
            InitRot := ApplyRotation(Cross.BaseRotation, AngleRad)
            if (Cross.Prop.TeleportTo[Cross.WorldPosition, InitRot]) {}

        # Desabilitado até a quest de libertar o pai
        Cross.Button.Disable()
        Cross.Button.InteractedWithEvent.Subscribe(cross_turn_button_handler{Device := Self, CrossIndex := Idx}.OnInteracted)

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

    ExecuteTurn(Idx : int, Cross : cross_data, Agent : agent)<suspends> : void =
        if (set IsTurningMap[Idx] = true) {}
        Generation := ResetGeneration

        NumSteps := 8
        var NextPos : int = 0
        if (M := Mod[Cross.CurrentPosition + 1, NumSteps]):
            set NextPos = M
        set Cross.CurrentPosition = NextPos

        AngleRad := DegreesToRadians(Cross.CurrentPosition * StepDegrees * ClockwiseSign)
        TargetRot := ApplyRotation(Cross.BaseRotation, AngleRad)

        # Desabilitado durante o giro; volta só na próxima posição
        Cross.Button.Disable()
        TurnSound.Play()
        MoveResult := Cross.Prop.MoveTo(Cross.WorldPosition, TargetRot, TurnTime)
        case (MoveResult):
            move_to_result.DestinationReached =>
            move_to_result.WillNotReachDestination =>
                if (Cross.Prop.TeleportTo[Cross.WorldPosition, TargetRot]) {}

        # Reset durante o giro: reaplica o transform inicial e não conta este giro
        if (Generation <> ResetGeneration):
            InitAngle := DegreesToRadians(Cross.CurrentPosition * StepDegrees * ClockwiseSign)
            InitRot := ApplyRotation(Cross.BaseRotation, InitAngle)
            if (Cross.Prop.TeleportTo[Cross.WorldPosition, InitRot]) {}
            return

        if (set IsTurningMap[Idx] = false) {}
        if (not IsSolved?):
            Cross.Button.Enable()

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

        if (CorrectCount >= 5):
            set IsSolved = true
            
            SolvedSound.Play()

            for (Cross : Crosses):
                Cross.Button.Disable()

            # A cutscene final (CSD RitualComplete) é tocada só pelo ritual_chase_manager via SolvedTrigger -> StopRitualChase
            SolvedTrigger.Trigger(Agent)

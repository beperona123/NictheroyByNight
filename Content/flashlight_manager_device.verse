using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Playspaces }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/Simulation/Tags }
using { /Verse.org/Colors }              
using { /Verse.org/SceneGraph } # Obrigatório para API de Sweeps e volumes virtuais
using { /Verse.org/Random }     # Obrigatório para fundação de ruído estocástico
using { /UnrealEngine.com/Temporary/UI }

flashlight_target_tag := class(tag){}
my_debug_channel := class(debug_draw_channel){}



pickable_flashlight := class<concrete>:
    @editable Prop : creative_prop = creative_prop{}
    @editable Button : button_device = button_device{}

flashlight_button_handler := class:
    Manager : flashlight_manager_device
    Pickable : pickable_flashlight

    OnInteracted(Agent: agent):void =
        Manager.OnFlashlightButtonInteracted(Agent, Pickable)

# -----------------------------------------------------
# CLASSES DE ESTADO 
# -----------------------------------------------------
enemy_light_state := class:
    var IsActive : logic = true
    var CooldownExpiry : float = 0.0
    var NextRaycastTime : float = 0.0 # Controla o delay de 0.5s se a luz não bater no NPC
    var IsStunned : logic = false

player_flashlight_state := class:
    var HasFlashlight : logic = false
    var IsLightTurnedOn : logic = false
    var IsInFocusMode : logic = false
    var FocusTimeout : float = 0.0
    var IsDetectionRunning : logic = false
# -----------------------------------------------------

flashlight_manager_device := class(creative_device):

    var BatteryBars : [agent]color_block = map{}
    var BatteryCanvases : [agent]canvas = map{}


    @editable PickupFlashlightTracker : tracker_device = tracker_device{}
    @editable PickupFlashlightCounterTrigger : trigger_device = trigger_device{} 
    @editable BatteryBarWidth : float = 200.0
    @editable BatteryBarHeight : float = 12.0

    @editable FlashlightOffset : vector3 = vector3{X:= 0.0, Y:= 0.0, Z:= 30.0}
    
    @editable FlashlightRange : float = 2500.0
    @editable FlashlightAngle : float = 30.0
    @editable AngleTolerance : float = 10.0
    @editable DebugSphereRadius : float = 10.0

    # Configurações do Raycast Shotgun
    @editable RaycastCount : int = 30
    @editable SphereRaycastRadius : float = 3.0 # Emula a espessura real do feixe

    @editable DelayBetweenRaycastChecks : float = 0.5

    @editable EnemySpawners : []npc_spawner_device = array{}
    @editable FocusDuration : float = 1.0

    
    var EnemyStates : [agent]enemy_light_state = map{}
    var PlayerStates : [agent]player_flashlight_state = map{}
    var ModalSuppressed : [agent]logic = map{}

    var DebugDraw : debug_draw = debug_draw{Channel := my_debug_channel}
    var HitSphereTimeout : [agent]float = map{}
    var LastHitPos : [agent]vector3 = map{}
    var ConeDebugTimeout : [agent]float = map{} 

    @editable PickableFlashlights : []pickable_flashlight = array{}
    @editable FlashlightLights : []customizable_light_device = array{}
    
    @editable FlashlightSound : audio_player_device = audio_player_device{}
    @editable FlashlightVFX : visual_effect_powerup_device = visual_effect_powerup_device{}
    @editable InventoryMessageHUD : hud_message_device = hud_message_device{}
    @editable FirstPersonCam : gameplay_camera_first_person_device = gameplay_camera_first_person_device{}
    @editable OrbitCam : gameplay_camera_orbit_device = gameplay_camera_orbit_device{}
    
    @editable Input_Trigger : input_trigger_device = input_trigger_device{}
    @editable HideInputTrigger : trigger_device = trigger_device{}
    @editable ShowInputTrigger : trigger_device = trigger_device{}


    @editable DrawLightCone :  logic = false
    @editable DrawRaycastDirections :  logic = false
    @editable EnableOrbitalDebugCamera :  logic = false

    
    var PlayerFlashlight : [agent]customizable_light_device = map{}
    var UnusedFlashlights : []customizable_light_device = array{}
    
    var LastSmartPrintMessage : string = ""
    var RepeatedSmartPrintCount : int = 0

    SmartPrint(Message : string) : void =
        if (Message = LastSmartPrintMessage):
            set RepeatedSmartPrintCount += 1
            if (RepeatedSmartPrintCount >= 10):
                Print(Message)
                set RepeatedSmartPrintCount = 0
        else:
            Print(Message)
            set LastSmartPrintMessage = Message
            set RepeatedSmartPrintCount = 0

    OnBegin<override>()<suspends> : void =
        set UnusedFlashlights = FlashlightLights
        
        for(Light : FlashlightLights):
            Light.DimLight()
            Light.TurnOff()

        for(Pickable : PickableFlashlights):
            Handler := flashlight_button_handler{Manager := Self, Pickable := Pickable}
            Pickable.Button.InteractedWithEvent.Subscribe(Handler.OnInteracted)
        
        for(Spawner : EnemySpawners):
            Spawner.SpawnedEvent.Subscribe(OnEnemySpawned)
        
        GetPlayspace().PlayerAddedEvent().Subscribe(InitPlayer)

        Sleep(1.0)
        for(Player : GetPlayspace().GetPlayers(), Agent := agent[Player]):
            InitPlayer(Agent)

        Input_Trigger.PressedEvent.Subscribe(FlashlightToggle)
        HideInputTrigger.TriggeredEvent.Subscribe(OnHideInputTriggered)
        ShowInputTrigger.TriggeredEvent.Subscribe(OnShowInputTriggered)

    
    OnEnemySpawned(SpawnedAgent : agent) : void =
        if (set EnemyStates[SpawnedAgent] = enemy_light_state{}):
            spawn{MonitorEnemyDeath(SpawnedAgent)}

    MonitorEnemyDeath(EnemyAgent : agent)<suspends> : void =
        if (Char := EnemyAgent.GetFortCharacter[]):
            Char.EliminatedEvent().Await()
            if (EnemyState := EnemyStates[EnemyAgent]):
                set EnemyState.IsActive = false

    InitPlayer(Agent: agent) : void =
        #SmartPrint("Registering Player in the game")
        if (not PlayerStates[Agent]):
            if (set PlayerStates[Agent] = player_flashlight_state{}):

        var InitialPlayersCount: int = 0
        for(Player : GetPlayspace().GetPlayers()):
            set InitialPlayersCount += 1
        #SmartPrint("{InitialPlayersCount} players started the game")
        PickupFlashlightTracker.SetTarget(InitialPlayersCount)
        FlashlightsTotal := PickupFlashlightTracker.GetTarget()

    OnFlashlightButtonInteracted(Agent: agent, Pickable : pickable_flashlight):void =
        
        if (PlayerState := PlayerStates[Agent]):
            if (PlayerState.HasFlashlight = true):
                AlreadyHasMessage := StringToMessage("You already collected a flashlight")
                InventoryMessageHUD.Show(Agent, AlreadyHasMessage)
            else:
                CollectedMessage := StringToMessage("You picked up a flashlight")
                InventoryMessageHUD.Show(Agent, CollectedMessage)
                CollectedFlashlightsCount := PickupFlashlightTracker.GetValue() + 1
                PickupFlashlightTracker.SetValue(CollectedFlashlightsCount)
                PickupFlashlightCounterTrigger.Trigger()
               # SmartPrint("{ CollectedFlashlightsCount} flashlights collected.")

                
                Pickable.Prop.Hide()
                Pickable.Button.Disable()
                
                set PlayerState.HasFlashlight = true
                set PlayerState.IsLightTurnedOn = true
                
                if (set ConeDebugTimeout[Agent] = GetSimulationElapsedTime() + 4.0){} 
                
                if (UnusedFlashlights.Length > 0, Light := UnusedFlashlights[0]):
                    if (set PlayerFlashlight[Agent] = Light){}
                    
                    var NewArray : []customizable_light_device = array{}
                    for (Index -> Item : UnusedFlashlights, Index <> 0):
                        set NewArray += array{Item}
                    set UnusedFlashlights = NewArray

                    Light.TurnOn()
                    FlashlightVFX.Pickup(Agent)
                    
                    if(EnableOrbitalDebugCamera = true):
                        FirstPersonCam.RemoveFrom(Agent)
                        OrbitCam.AddTo(Agent)
                    if (not IsModalSuppressed(Agent)?):
                        Input_Trigger.Register(Agent)

                    spawn{TrackPlayerLife(Agent)}
                    spawn{DetectFlashlightTargets(Agent)}

    TrackPlayerLife(Agent : agent)<suspends> : void =
        loop:
            Sleep(0.0)

            if (
                FortCharacter := Agent.GetFortCharacter[],
                FortCharacter.IsActive[]
            ):
                race:

                    # ==========================================
                    # ACOMPANHA O PLAYER SOMENTE QUANDO LIGADA
                    # ==========================================
                    loop:
                        Sleep(0.0)

                        if (
                            PlayerLight := PlayerFlashlight[Agent],
                            PlayerState := PlayerStates[Agent],
                            PlayerState.IsLightTurnedOn = true
                        ):
                            Transform := FortCharacter.GetTransform()
                            Rot := FortCharacter.GetViewRotation()

                            Forward := Transform.Rotation.GetLocalForward()
                            Right := Transform.Rotation.GetLocalRight()
                            Up := Transform.Rotation.GetLocalUp()

                            Pos :=
                                Transform.Translation +
                                (Forward * FlashlightOffset.X) +
                                (Right * FlashlightOffset.Y) +
                                (Up * FlashlightOffset.Z)

                            PlayerLight.MoveTo(Pos, Rot, 0.01)

                            CurrentTime := GetSimulationElapsedTime()

                            if (
                                Timeout := ConeDebugTimeout[Agent],
                                CurrentTime < Timeout,
                                DrawLightCone?
                            ):
                                LightTransform := PlayerLight.GetTransform()
                                LightPos := LightTransform.Translation
                                ForwardDir :=
                                    LightTransform.Rotation.GetLocalForward()

                                ConeAngle := DegreesToRadians(FlashlightAngle + AngleTolerance)

                                DebugDraw.DrawCone(
                                    Origin := LightPos,
                                    Direction := ForwardDir,
                                    ?AngleWidthRadians := ConeAngle,
                                    ?AngleHeightRadians := ConeAngle,
                                    ?Height := FlashlightRange,
                                    ?Color := NamedColors.Yellow,
                                    ?Duration := 0.05
                                )


                    # ==========================================
                    # MORTE DO PLAYER
                    # ==========================================
                    block:
                        FortCharacter.EliminatedEvent().Await()


                        if (
                            PlayerLight := PlayerFlashlight[Agent],
                            PlayerState := PlayerStates[Agent]
                        ):
                            PlayerLight.TurnOff()
                            PlayerLight.DimLight()

                            set PlayerState.IsLightTurnedOn = false
                            set PlayerState.IsInFocusMode = false
                            set PlayerState.FocusTimeout = 0.0
                            set PlayerState.IsDetectionRunning = false
                            
    FlashlightToggle(Agent : agent) : void =
       # SmartPrint("Apertou botão de Toggle da Lanterna")

        if (
            PlayerState := PlayerStates[Agent],
            PlayerState.HasFlashlight = true
        ):
            if (PlayerLight := PlayerFlashlight[Agent]):

                FlashlightSound.Play(Agent)

                if (PlayerState.IsLightTurnedOn = true):

                    PlayerLight.TurnOff()
                    PlayerLight.DimLight()

                    set PlayerState.IsLightTurnedOn = false
                    set PlayerState.IsInFocusMode = false
                    set PlayerState.FocusTimeout = 0.0

                else:

                    PlayerLight.TurnOn()

                    set PlayerState.IsLightTurnedOn = true

                    spawn{DetectFlashlightTargets(Agent)}

                    if (
                        set ConeDebugTimeout[Agent] =
                            GetSimulationElapsedTime() + 4.0
                    ){}
    HideInputForPlayerAgent(PlayerAgent : agent) : void =
        Input_Trigger.Unregister(PlayerAgent)
        if (PlayerState := PlayerStates[PlayerAgent], PlayerState.IsLightTurnedOn = true, PlayerLight := PlayerFlashlight[PlayerAgent]):
            PlayerLight.TurnOff()
    
    ShowInputForPlayerAgent(PlayerAgent : agent) : void =
        # Never re-show the flashlight key while a modal UI is open (e.g. a cutscene's
        # ShowInputTrigger firing while a document is being read).
        if (IsModalSuppressed(PlayerAgent)?):
            return
        if (PlayerState := PlayerStates[PlayerAgent], PlayerState.HasFlashlight = true):
            Input_Trigger.Register(PlayerAgent)
            
            if (PlayerState.IsLightTurnedOn = true, PlayerLight := PlayerFlashlight[PlayerAgent]):
                PlayerLight.TurnOn()

    # --- Modal UI coordination (see modal_ui_coordinator.verse) ---

    IsModalSuppressed(PlayerAgent : agent)<transacts> : logic =
        if (Suppressed := ModalSuppressed[PlayerAgent], Suppressed?):
            return true
        return false

    SuppressForModal(PlayerAgent : agent) : void =
        if (set ModalSuppressed[PlayerAgent] = true) {}
        HideInputForPlayerAgent(PlayerAgent)

    RestoreAfterModal(PlayerAgent : agent) : void =
        if (set ModalSuppressed[PlayerAgent] = false) {}
        ShowInputForPlayerAgent(PlayerAgent)

    HideInputForAll() : void =
        for(Player : GetPlayspace().GetPlayers(), PlayerAgent := agent[Player]):
            HideInputForPlayerAgent(PlayerAgent)

    ShowInputForAll() : void =
        for(Player : GetPlayspace().GetPlayers(), PlayerAgent := agent[Player]):
            ShowInputForPlayerAgent(PlayerAgent)

    OnHideInputTriggered(MaybePlayerAgent : ?agent): void =
        if(PlayerAgent := MaybePlayerAgent?):
            HideInputForPlayerAgent(PlayerAgent)
        else:
            HideInputForAll()
        
    OnShowInputTriggered(MaybePlayerAgent : ?agent): void =
        if(PlayerAgent := MaybePlayerAgent?):
            ShowInputForPlayerAgent(PlayerAgent)
        else:
            ShowInputForAll()

    
    DetectFlashlightTargets(Agent : agent)<suspends> : void =
         if (InitialState := PlayerStates[Agent]):
            if (InitialState.IsDetectionRunning = true):
                return

            set InitialState.IsDetectionRunning = true
        else:
            return
        loop:
            if (PlayerState := PlayerStates[Agent], PlayerState.IsLightTurnedOn = true, PlayerLight := PlayerFlashlight[Agent], Char:= Agent.GetFortCharacter[]):
                var FinalMessage : string = "1. Lanterna Ligada (Procurando...)"
                
                LightPos := PlayerLight.GetTransform().Translation
                LookRot := Char.GetViewRotation()
                LookDir := LookRot.GetLocalForward()
                
                CurrentTime := GetSimulationElapsedTime()

                CosAngleLimit := Cos(DegreesToRadians(FlashlightAngle + AngleTolerance))


                # --- VERIFICAÇÃO PRINCIPAL: INIMIGOS ---
                for (
                    EnemyAgent -> EnemyState : EnemyStates,
                    EnemyState.IsActive = true,
                    EnemyChar := EnemyAgent.GetFortCharacter[]
                ):

                    var HitThisEnemy : logic = false

                    EnemyPos := EnemyChar.GetTransform().Translation
                    DistToEnemy := Distance(LightPos, EnemyPos)

                    if (DistToEnemy > 0.0 and DistToEnemy < FlashlightRange):
                        DirToEnemy := (EnemyPos - LightPos) / DistToEnemy
                        DotEnemy := DotProduct(LookDir, DirToEnemy)

                        if (DotEnemy > CosAngleLimit):

                            if (
                                CurrentTime >= EnemyState.CooldownExpiry and
                                CurrentTime >= EnemyState.NextRaycastTime
                            ):
                                set FinalMessage = "Disparando Shotgun Raycast..."

                                HitConfirmed :=
                                    ValidateLineOfSight(
                                        LightPos,
                                        LookRot,
                                        EnemyAgent
                                    )

                                if (HitConfirmed?):
                                    set HitThisEnemy = true
                                else:
                                    set EnemyState.NextRaycastTime =
                                        CurrentTime + DelayBetweenRaycastChecks


                    # FOCO/STUN EXCLUSIVO DESTE INIMIGO
                    # FOCO DA LANTERNA
                    if (HitThisEnemy = true):

                        if (PlayerState.IsInFocusMode = false):

                            set PlayerState.FocusTimeout =
                                CurrentTime + FocusDuration

                            PlayerLight.UndimLight()

                            set PlayerState.IsInFocusMode = true

                          #  SmartPrint("Foco visual ativado.")

                if (CurrentTime >= PlayerState.FocusTimeout):
                    if (PlayerState.IsInFocusMode = true):
                        PlayerLight.DimLight()
                        set PlayerState.IsInFocusMode = false
                       

               # SmartPrint(FinalMessage)
            
                 
            else:
                if (PlayerState := PlayerStates[Agent]):
                    set PlayerState.IsDetectionRunning = false
                return
            

            Sleep(0.1)

    # -----------------------------------------------------
    # CÁLCULO ESTOCÁSTICO E CONSULTAS ESPACIAIS (SCENE GRAPH)
    # -----------------------------------------------------
    ValidateLineOfSight(LightPos: vector3, LookRot: rotation, TargetNPC: agent)<suspends> : logic =
        var HitConfirmed : logic = false
        
        # Recupera a Entidade de Simulação (Contexto do Universo)
        if (SimEntity := Self.GetSimulationEntity[]):

            Volume : collision_volume = collision_sphere{Radius := SphereRaycastRadius}
            StartTransform := transform{Translation := LightPos, Rotation := IdentityRotation(), Scale := vector3{X:=1.0, Y:=1.0, Z:=1.0}}
            
            HalfAngle : float = FlashlightAngle / 2.0

            ForwardDir := LookRot.GetLocalForward()
            RightDir :=  LookRot.GetLocalRight()
            UpDir := LookRot.GetLocalUp()

            BaseRadius : float = FlashlightRange * Tan(DegreesToRadians(HalfAngle))
            BaseCenter : vector3 = LightPos + (ForwardDir * FlashlightRange)


            GoldenAngle : float = 2.399963 # Ângulo de Ouro em Radianos
            FloatCount : float = RaycastCount * 1.0
            
            for (i := 1..RaycastCount, not HitConfirmed?):
                # O Break condicional: Para de processar os próximos raios se já atingiu o inimigo

                    
                Fraction : float = (i * 1.0) / FloatCount
                CurrentRadius : float = BaseRadius * Sqrt(Fraction)
                Theta : float = (i * 1.0) * GoldenAngle
            
                # 3. Conversão de coordenadas polares para plano 2D Cartesiano
                XOffset : float = CurrentRadius * Cos(Theta)
                YOffset : float = CurrentRadius * Sin(Theta)
            

                PointOnBase : vector3 = BaseCenter + (RightDir * XOffset) + (UpDir * YOffset)

                DirectionVector : vector3 = PointOnBase - LightPos
                
                # Normalização Espacial Crítica
                if (UnitVector := DirectionVector.MakeUnitVector[]):
                    Displacement := UnitVector * FlashlightRange
                    VerseDisplacement := FromVector3(Displacement)
                    VerseStartTransform := FromTransform(StartTransform)

                    if(DrawRaycastDirections?):
                        DrawDebugShotgun(LightPos, UnitVector)

                    SweepHits := SimEntity.FindSweepHits((VerseDisplacement, VerseStartTransform, Volume))
                    
                    for (Hit : SweepHits):
                        if (not HitConfirmed?):
                            HitEntity := Hit.TargetComponent.Entity

                            var TargetPos : vector3 = vector3{}
                            if (TargetChar := TargetNPC.GetFortCharacter[]):
                                set TargetPos = TargetChar.GetTransform().Translation

                            if (HitTransform := HitEntity.GetComponent[transform_component]):
                                HitPos := FromVector3(HitTransform.GlobalTransform.Translation)
                            
                                # 3. COMPARAÇÃO ESPACIAL (Se a distância for < 100cm, é o nosso cara!)
                                if (Distance(HitPos, TargetPos) < 50.0):
                                    set HitConfirmed = true
                                    return HitConfirmed
                                        
        return HitConfirmed

    DrawDebugShotgun(Origin : vector3, Direction : vector3) : void =
        # Cor vermelha se acertou o alvo (HitConfirmed), Verde se passou no vácuo
        Color := NamedColors.Green
        
        # Desenha a linha de trajetória do raio
        EndPoint := Origin + (Direction * FlashlightRange)
        DebugDraw.DrawLine(Origin, EndPoint, ?Color := Color, ?Duration := 1.0)

    ApplyStun(EnemyAgent : agent)<suspends> : void =
        if(
            EnemyState := EnemyStates[EnemyAgent],
            EnemyChar := EnemyAgent.GetFortCharacter[]
        ):
            if(EnemyState.IsStunned = true):
                return

            set EnemyState.IsStunned = true

            EnemyChar.PutInStasis(stasis_args{
                AllowTurning := false
                AllowFalling := true
            })

            EnemyChar.ReleaseFromStasis()

            set EnemyState.IsStunned = false
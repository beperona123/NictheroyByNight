using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Game }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { UserInterfaces }


# =========================================================
# PICKUP
# =========================================================

pickable_torch := class<concrete>:
    @editable
    Prop : creative_prop = creative_prop{}

    @editable
    Button : button_device = button_device{}


torch_pickup_handler := class:
    Manager : torch_manager_device
    Pickable : pickable_torch

    OnInteracted(Agent : agent) : void =
        Manager.OnTorchButtonInteracted(Agent, Pickable)


# =========================================================
# STATES
# =========================================================

torch_enemy_state := class:
    var IsActive : logic = true
    var IsStunned : logic = false
    var CooldownExpiry : float = 0.0
    # Incrementado a cada stun e por CancelStun; o fim de um stun antigo não solta a stasis.
    var StunGeneration : int = 0


torch_player_state := class:
    var HasTorch : logic = false
    var IsTorchOn : logic = false
    var WasOnBeforeModal : logic = false
    var IsUseLoopRunning : logic = false
    var IsTracking : logic = false
    var IsBetterTorch : logic = false
    # 0 = normal
    # 1 = contenção
    # 2 = sagrada
    # 3 = incendiária
    # 4 = better torch antiga, mantida por compatibilidade
    var TorchType : int = 0
    var HasCountedTorchPickup : logic = false


    var FuelRemaining : float = 0.0
    var MaxFuel : float = 0.0

    # Tocha normal: depois de stunar, apaga e fica recarregando (sem poder acender).
    var IsRecharging : logic = false
    var RechargeGeneration : int = 0
    var HasSeenDrainMessage : logic = false


# =========================================================
# MANAGER
# =========================================================

torch_manager_device := class(creative_device):

    # -----------------------------------------------------
    # REFERENCES
    # -----------------------------------------------------

    @editable
    TorchInput : input_trigger_device = input_trigger_device{}

    @editable
    NormalTorchPickups : []pickable_torch = array{}

    # Configure these Customizable Light Devices as POINT LIGHT in UEFN.
    @editable
    TorchLights : []customizable_light_device = array{}

    @editable
    EnemySpawners : []npc_spawner_device = array{}
    @editable
    PickupTorchTracker : tracker_device = tracker_device{}

    @editable
    PickupTorchCounterTrigger : trigger_device = trigger_device{}

    # Quest HUD that shows the torch quest (Mission0). Refreshed on every target/value change.
    @editable
    QuestHud : ?quest_hud_device = false

    # Index of the torch quest in quest_hud_device.QuestTrackers.
    @editable
    TorchQuestIndex : int = 0


    # -----------------------------------------------------
    # LIGHT TRACKING
    # Same pattern used by flashlight_manager.
    # -----------------------------------------------------

    @editable
    TorchOffset : vector3 =
        vector3{
            X := 0.0,
            Y := 0.0,
            Z := 30.0
        }


    # -----------------------------------------------------
    # FUEL
    # -----------------------------------------------------

    @editable
    NormalFuel : float = 180.0

    @editable
    ContainmentFuel : float = 240.0

    @editable
    HolyFuel : float = 240.0

    @editable
    IncendiaryFuel : float = 180.0

    @editable
    BetterTorchFuel : float = 300.0

    @editable
    EffectTick : float = 0.25


    # -----------------------------------------------------
    # STUN AREA
    # Values are in centimeters.
    # 250 = 2.5 meters.
    # -----------------------------------------------------

    @editable
    NormalStunRange : float = 400.0

    @editable
    BetterStunRange : float = 500.0

    @editable
    NormalStunDuration : float = 5.0

    @editable
    BetterStunDuration : float = 1.25

    @editable
    ContainmentStunRange : float = 300.0

    @editable
    HolyStunRange : float = 250.0

    @editable
    IncendiaryStunRange : float = 250.0


    @editable
    ContainmentStunDuration : float = 1.50

    @editable
    HolyStunDuration : float = 0.85

    @editable
    IncendiaryStunDuration : float = 0.50

    @editable
    EnemyStunCooldown : float = 4.0

    # Tempo que a tocha fica sem dim (brilho forte) quando stuna um inimigo.
    @editable
    StunFlashDuration : float = 1.0

    # DEBUG: loga no Output Log toda chamada de TurnOn/DimLight/UndimLight da tocha.
    @editable
    DebugTorchLightLogs : logic = true

    # DEBUG: ao acender, alterna UNDIM/DIM 3 vezes (1 s cada) para comparar o brilho a olho.
    @editable
    DebugDimTest : logic = false

    # Grito do inimigo atordoado: audio players 3D, teleportados até ele a cada stun.
    @editable
    StunScreamPlayers : []audio_player_device = array{}

    # -----------------------------------------------------
    # TOCHA NORMAL (tipo 0): stun -> brilho -> apaga -> recarga
    # As tochas da loja não usam isto.
    # -----------------------------------------------------

    # Segundos de recarga, contados depois do brilho (quando a tocha apaga); a barra sobe nesse tempo.
    @editable
    BasicTorchRechargeTime : float = 10.0

    # Mostra a fala do jogador na primeira vez que a tocha "suga" uma criatura.
    @editable
    DrainHUDMessage : hud_message_device = hud_message_device{}

    TorchDrainedText<localizes> : message = "My torch won't light... it drained the creature's essence. I need to wait."

    # Mensagem vermelha quando quem já tem tocha tenta pegar outra.
    @editable
    AlreadyHasTorchHUDMessage : hud_message_device = hud_message_device{}

    AlreadyHasTorchText<localizes> : message = "You already have a torch."

    @editable
    HolyHealPerSecond : float = 3.0

    @editable
    IncendiaryDamagePerSecond : float = 30.0


    # -----------------------------------------------------
    # UI
    # -----------------------------------------------------

    @editable
    FuelBarWidth : float = 300.0

    @editable
    FuelBarHeight : float = 24.0

    # Distância da barra até a borda direita / inferior da tela.
    @editable
    FuelBarRightMargin : float = 60.0

    @editable
    FuelBarBottomMargin : float = 140.0


    # -----------------------------------------------------
    # RUNTIME STATE
    # -----------------------------------------------------

    var PlayerStates : [agent]torch_player_state = map{}
    var EnemyStates : [agent]torch_enemy_state = map{}

    var PlayerTorchLights : [agent]customizable_light_device = map{}
    var UnusedTorchLights : []customizable_light_device = array{}

    var TorchHUDs : [agent]torch_hud = map{}
    var FuelCanvases : [agent]canvas = map{}

    var ModalSuppressed : [agent]logic = map{}

    # Só para as tochas da loja (flash sem recarga).
    var FlashGenerations : [agent]int = map{}

    var NextScreamIndex : int = 0

    var TorchQuestDone : logic = false

    # Consulta pública para outros dispositivos (ex: ritual_chase_manager) saberem se o inimigo está atordoado
    IsEnemyStunned(EnemyAgent : agent)<decides><transacts> : void =
        State := EnemyStates[EnemyAgent]
        State.IsStunned = true

    # Encerra o stun sem mexer na stasis: quem chama (game over, freeze, teleporte) assume o controle dela.
    CancelStun<public>(EnemyAgent : agent) : void =
        if (State := EnemyStates[EnemyAgent]):
            set State.StunGeneration += 1
            set State.IsStunned = false


    # =====================================================
    # BEGIN
    # =====================================================

    OnBegin<override>()<suspends> : void =

        set UnusedTorchLights = TorchLights

        for (Light : TorchLights):
            Light.DimLight()
            Light.TurnOff()

        TorchLightLog("OnBegin: DimLight + TurnOff em {TorchLights.Length} luzes")

        for (Pickable : NormalTorchPickups):
            Handler :=
                torch_pickup_handler{
                    Manager := Self,
                    Pickable := Pickable
                }

            Pickable.Button.InteractedWithEvent.Subscribe(
                Handler.OnInteracted
            )

        for (Spawner : EnemySpawners):
            Spawner.SpawnedEvent.Subscribe(OnEnemySpawned)

            for (EnemyAgent : Spawner.GetAgents()):
                RegisterEnemy(EnemyAgent)

        TorchInput.PressedEvent.Subscribe(ToggleTorch)

        PickupTorchTracker.CompleteEvent.Subscribe(OnTorchQuestCompleted)
        GetPlayspace().PlayerAddedEvent().Subscribe(OnPlayerCountChanged)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerCountChanged)

        # Mission0 is assigned on Round Start; wait so SetTarget/SetValue apply to assigned players.
        Sleep(1.0)
        UpdateTorchQuest()

        Print("TORCH QUEST: target configured.")


    # =====================================================
    # ENEMIES
    # =====================================================
    CountTorchForQuest(Agent : agent) : void =

        if (State := PlayerStates[Agent]):

            if (State.HasCountedTorchPickup = false):

                set State.HasCountedTorchPickup = true

                UpdateTorchQuest()

                Print("TORCH QUEST: pickup counted.")


    # =====================================================
    # TORCH QUEST (Mission0)
    # Target = players in the session, value = how many of
    # them already picked up a torch. Recomputed on every
    # pickup, join and leave, then pushed to the quest HUD.
    # =====================================================

    UpdateTorchQuest() : void =

        if (TorchQuestDone?):
            return

        var PlayersCount : int = 0
        var CollectedCount : int = 0

        for (Player : GetPlayspace().GetPlayers()):
            set PlayersCount += 1

            if (
                State := PlayerStates[Player],
                State.HasCountedTorchPickup = true
            ):
                set CollectedCount += 1

        Target := Max(PlayersCount, 1)

        PickupTorchTracker.SetTarget(Target)

        if (CollectedCount >= Target):
            # Complete explicitly: lowering the target below the current value (a player left)
            # does not fire CompleteEvent on its own.
            if (FirstPlayer := GetPlayspace().GetPlayers()[0]):
                set TorchQuestDone = true
                PickupTorchTracker.Complete(FirstPlayer)
                DisableAllTorchPickups()
        else:
            PickupTorchTracker.SetValue(CollectedCount)
            PickupTorchCounterTrigger.Trigger()

            if (QH := QuestHud?):
                QH.RefreshMainQuest(TorchQuestIndex)

        Print("TORCH QUEST: {CollectedCount}/{Target}")


    OnTorchQuestCompleted(Agent : agent) : void =
        set TorchQuestDone = true
        DisableAllTorchPickups()


    # Quest concluída: ninguém mais coleta tocha do chão.
    DisableAllTorchPickups() : void =
        for (Pickable : NormalTorchPickups):
            Pickable.Button.Disable()
        Print("TORCH QUEST: all torch pickup buttons disabled.")


    OnPlayerCountChanged(Player : player) : void =
        spawn{DelayedTorchQuestUpdate()}


    # Lets the playspace finish adding/removing the player before counting.
    DelayedTorchQuestUpdate()<suspends> : void =
        Sleep(0.5)
        UpdateTorchQuest()

    OnEnemySpawned(EnemyAgent : agent) : void =
        RegisterEnemy(EnemyAgent)


    RegisterEnemy(EnemyAgent : agent) : void =

        if (EnemyStates[EnemyAgent]):
            return

        if (
            set EnemyStates[EnemyAgent] =
                torch_enemy_state{}
        ):
            spawn{MonitorEnemyDeath(EnemyAgent)}


    MonitorEnemyDeath(EnemyAgent : agent)<suspends> : void =

        if (EnemyChar := EnemyAgent.GetFortCharacter[]):
            EnemyChar.EliminatedEvent().Await()

            if (EnemyState := EnemyStates[EnemyAgent]):
                set EnemyState.IsActive = false
                set EnemyState.IsStunned = false


    # =====================================================
    # PLAYER STATE / LIGHT ALLOCATION
    # =====================================================

    EnsurePlayerState(Agent : agent) : void =

        if (PlayerStates[Agent]):
            return

        if (
            set PlayerStates[Agent] =
                torch_player_state{}
        ) {}


    EnsureTorchLight(Agent : agent) : void =

        if (PlayerTorchLights[Agent]):
            return

        if (
            UnusedTorchLights.Length > 0,
            Light := UnusedTorchLights[0]
        ):

            if (
                set PlayerTorchLights[Agent] =
                    Light
            ) {}

            var NewArray : []customizable_light_device = array{}

            for (
                Index -> Item : UnusedTorchLights,
                Index <> 0
            ):
                set NewArray += array{Item}

            set UnusedTorchLights = NewArray


    # =====================================================
    # PICKUP
    # Mirrors flashlight_manager:
    # hide pickup prop, allocate a real light, turn it on,
    # register input and start tracking.
    # =====================================================

    OnTorchButtonInteracted(
        Agent : agent,
        Pickable : pickable_torch
    ) : void =

        EnsurePlayerState(Agent)

        if (State := PlayerStates[Agent]):

            if (State.HasTorch = true):
                Print("TORCH: player already has a torch.")
                AlreadyHasTorchHUDMessage.Show(Agent, AlreadyHasTorchText)
                return

            EnsureTorchLight(Agent)

            if (Light := PlayerTorchLights[Agent]):

                Pickable.Prop.Hide()
                Pickable.Button.Disable()

                set State.HasTorch = true
                set State.IsTorchOn = true
                set State.IsBetterTorch = false
                set State.MaxFuel = NormalFuel
                set State.TorchType = 0
                set State.FuelRemaining = NormalFuel
                CountTorchForQuest(Agent)

                Light.TurnOn()
                Light.DimLight()
                TorchLightLog("pickup: TurnOn + DimLight")

                if (DebugDimTest?):
                    spawn{RunDimTest(Agent, Light)}

                CreateTorchUI(Agent)
                UpdateTorchUI(Agent)

                if (IsModalSuppressed(Agent)?):
                    HideTorchUI(Agent)
                    Light.TurnOff()
                    set State.IsTorchOn = false
                else:
                    TorchInput.Register(Agent)
                    RefreshTorchUIVisibility(Agent)

                if (State.IsTracking = false):
                    set State.IsTracking = true
                    spawn{TrackPlayerLife(Agent)}

                if (State.IsTorchOn = true):
                    StartUseLoopIfNeeded(Agent)

                Print("TORCH: pickup OK, light allocated.")

            else:
                Print("TORCH ERROR: no light available. Fill TorchLights in the device.")


    # =====================================================
    # PUBLIC GRANTS
    # Kept so existing scripts do not break.
    # =====================================================

    # =====================================================
    # PUBLIC GRANTS
    # =====================================================

    GrantNormalTorch<public>(Agent : agent) : void =
        GrantTorch(
            Agent,
            0,
            NormalFuel
        )


    GrantContainmentTorch<public>(Agent : agent) : void =
        GrantTorch(
            Agent,
            1,
            ContainmentFuel
        )


    GrantHolyTorch<public>(Agent : agent) : void =
        GrantTorch(
            Agent,
            2,
            HolyFuel
        )


    GrantIncendiaryTorch<public>(Agent : agent) : void =
        GrantTorch(
            Agent,
            3,
            IncendiaryFuel
        )


    # Mantemos por compatibilidade
    GrantBetterTorch<public>(Agent : agent) : void =
        GrantTorch(
            Agent,
            4,
            BetterTorchFuel
        )


    GrantTorch(
        Agent : agent,
        TorchType : int,
        Fuel : float
    ) : void =

        EnsurePlayerState(Agent)
        EnsureTorchLight(Agent)

        if (
            State := PlayerStates[Agent],
            Light := PlayerTorchLights[Agent]
        ):

            set State.HasTorch = true
            set State.IsTorchOn = true

            # Nova tocha cancela a recarga da tocha normal.
            set State.IsRecharging = false
            set State.RechargeGeneration += 1

            set State.TorchType = TorchType

            if (TorchType = 4):
                set State.IsBetterTorch = true
            else:
                set State.IsBetterTorch = false

            set State.MaxFuel = Fuel
            set State.FuelRemaining = Fuel

            Light.TurnOn()
            Light.DimLight()
            TorchLightLog("grant tipo {TorchType}: TurnOn + DimLight")

            CreateTorchUI(Agent)
            UpdateTorchUI(Agent)

            if (IsModalSuppressed(Agent)?):
                HideTorchUI(Agent)
                Light.TurnOff()
                set State.IsTorchOn = false
            else:
                TorchInput.Register(Agent)
                RefreshTorchUIVisibility(Agent)

            if (State.IsTracking = false):
                set State.IsTracking = true
                spawn{TrackPlayerLife(Agent)}

            if (State.IsTorchOn = true):
                StartUseLoopIfNeeded(Agent)

            Print("TORCH: special torch granted.")

        else:
            Print("TORCH ERROR: GrantTorch failed because no TorchLight is available.")

    UpgradeToBetterTorch<public>(Agent : agent) : void =

        if (
            State := PlayerStates[Agent],
            State.HasTorch = true
        ):

            set State.IsBetterTorch = true
            set State.TorchType = 4

            set State.MaxFuel = BetterTorchFuel
            set State.FuelRemaining = BetterTorchFuel

            UpdateTorchUI(Agent)

            Print("TORCH: upgraded to Better Torch.")


    # =====================================================
    # INPUT / MODAL COMPATIBILITY
    # =====================================================

    HasTorchEquipped<public>(Agent : agent)<transacts> : logic =

        if (State := PlayerStates[Agent]):
            if (
                State.HasTorch = true,
                State.FuelRemaining > 0.0
            ):
                return true

        return false


    DisableTorchInput<public>(Agent : agent) : void =
        TorchInput.Unregister(Agent)


    EnableTorchInput<public>(Agent : agent) : void =

        if (
            HasTorchEquipped(Agent)?,
            not IsModalSuppressed(Agent)?,
            not IsTorchRecharging(Agent)?
        ):
            TorchInput.Register(Agent)


    IsTorchRecharging(Agent : agent)<transacts> : logic =

        if (
            State := PlayerStates[Agent],
            State.IsRecharging = true
        ):
            return true

        return false


    IsModalSuppressed(Agent : agent)<transacts> : logic =

        if (
            Suppressed := ModalSuppressed[Agent],
            Suppressed?
        ):
            return true

        return false


    SuppressForModal<public>(Agent : agent) : void =

        if (
            set ModalSuppressed[Agent] =
                true
        ) {}

        TorchInput.Unregister(Agent)
        HideTorchUI(Agent)

        if (State := PlayerStates[Agent]):
            set State.WasOnBeforeModal = State.IsTorchOn

            if (State.IsTorchOn = true):
                set State.IsTorchOn = false

                if (Light := PlayerTorchLights[Agent]):
                    Light.TurnOff()
                    Light.DimLight()


    RestoreAfterModal<public>(Agent : agent) : void =

        if (
            set ModalSuppressed[Agent] =
                false
        ) {}

        if (HasTorchEquipped(Agent)?):
            # Recarregando: a barra volta a aparecer, mas a tocha só pode ser acesa no fim da recarga.
            if (not IsTorchRecharging(Agent)?):
                TorchInput.Register(Agent)
            RefreshTorchUIVisibility(Agent)

            # Restaura o estado anterior da tocha se estava acesa antes da câmera/modal
            if (
                State := PlayerStates[Agent],
                State.WasOnBeforeModal = true,
                State.FuelRemaining > 0.0,
                State.IsRecharging = false,
                Light := PlayerTorchLights[Agent]
            ):
                set State.IsTorchOn = true
                Light.TurnOn()
                Light.DimLight()
                StartUseLoopIfNeeded(Agent)


    # =====================================================
    # TOGGLE
    # =====================================================

    ToggleTorch(Agent : agent) : void =

        if (State := PlayerStates[Agent]):
            TorchLightLog("F recebido: HasTorch={YesNo(State.HasTorch)} IsTorchOn={YesNo(State.IsTorchOn)} Fuel={State.FuelRemaining} Recharging={YesNo(State.IsRecharging)}")
        else:
            TorchLightLog("F recebido: jogador sem estado de tocha")

        if (
            State := PlayerStates[Agent],
            State.HasTorch = true,
            State.FuelRemaining > 0.0,
            State.IsRecharging = false,
            Light := PlayerTorchLights[Agent]
        ):

            if (State.IsTorchOn = true):

                set State.IsTorchOn = false

                Light.TurnOff()
                Light.DimLight()
                TorchLightLog("toggle: TurnOff + DimLight")

            else:

                set State.IsTorchOn = true

                Light.TurnOn()
                Light.DimLight()
                TorchLightLog("toggle: TurnOn + DimLight")

                if (DebugDimTest?):
                    spawn{RunDimTest(Agent, Light)}

                StartUseLoopIfNeeded(Agent)


    StartUseLoopIfNeeded(Agent : agent) : void =

        if (State := PlayerStates[Agent]):

            if (State.IsUseLoopRunning = false):
                set State.IsUseLoopRunning = true
                spawn{TorchUseLoop(Agent)}


    # =====================================================
    # TRACKING
    # Deliberately mirrors flashlight_manager's successful
    # tracking pattern.
    # =====================================================

    # Sobrevive a mortes: depois de eliminado, espera o respawn e volta a seguir o jogador.
    # (Antes encerrava na morte e a luz ficava parada onde o jogador morreu ao reacender.)
    # Só termina quando o jogador sai da partida.
    TrackPlayerLife(Agent : agent)<suspends> : void =

        loop:

            # Jogador saiu da partida.
            if (not Agent.GetFortCharacter[]):
                break

            if (
                FortCharacter := Agent.GetFortCharacter[],
                FortCharacter.IsActive[]
            ):

                race:

                    # -----------------------------------------
                    # FOLLOW PLAYER WHILE ALIVE
                    # -----------------------------------------

                    loop:
                        Sleep(0.0)

                        if (
                            PlayerLight := PlayerTorchLights[Agent],
                            PlayerState := PlayerStates[Agent],
                            # Recarregando: a luz ainda acompanha o jogador durante o brilho do stun.
                            PlayerState.IsTorchOn = true or PlayerState.IsRecharging = true
                        ):

                            Transform := FortCharacter.GetTransform()
                            Rot := FortCharacter.GetViewRotation()

                            Forward := Transform.Rotation.GetLocalForward()
                            Right := Transform.Rotation.GetLocalRight()
                            Up := Transform.Rotation.GetLocalUp()

                            Pos :=
                                Transform.Translation +
                                (Forward * TorchOffset.X) +
                                (Right * TorchOffset.Y) +
                                (Up * TorchOffset.Z)

                            PlayerLight.MoveTo(
                                Pos,
                                Rot,
                                0.01
                            )


                    # -----------------------------------------
                    # PLAYER DEATH
                    # -----------------------------------------

                    block:
                        FortCharacter.EliminatedEvent().Await()


                if (
                    PlayerLight := PlayerTorchLights[Agent],
                    PlayerState := PlayerStates[Agent]
                ):

                    PlayerLight.TurnOff()
                    PlayerLight.DimLight()

                    set PlayerState.IsTorchOn = false
                    set PlayerState.IsUseLoopRunning = false

                TorchLightLog("morte: luz apagada, aguardando respawn")

            # Morto (ou ainda não spawnado): espera o personagem voltar.
            Sleep(0.1)

        if (PlayerState := PlayerStates[Agent]):
            set PlayerState.IsTorchOn = false
            set PlayerState.IsUseLoopRunning = false
            set PlayerState.IsTracking = false


    # =====================================================
    # FUEL + STUN AREA
    # =====================================================

    TorchUseLoop(Agent : agent)<suspends> : void =

        loop:

            if (State := PlayerStates[Agent]):

                if (
                    State.HasTorch = false or
                    State.IsTorchOn = false
                ):

                    set State.IsUseLoopRunning = false
                    return


                if (
                    PlayerChar := Agent.GetFortCharacter[],
                    PlayerChar.IsActive[]
                ):

                    # ==========================================
                    # TOCHA SAGRADA
                    # ==========================================

                    if (State.TorchType = 2):

                        HealHolyTorch(
                            PlayerChar,
                            EffectTick
                        )


                    # ==========================================
                    # STUN
                    # Continua funcionando inclusive na normal.
                    # ==========================================

                    ApplyTorchStunArea(
                        Agent,
                        PlayerChar,
                        State
                    )


                    # ==========================================
                    # COMBUSTÍVEL
                    #
                    # TorchType 0 = NORMAL = INFINITA
                    # Tipos 1, 2, 3, 4 = gastam combustível
                    # ==========================================

                    if (State.TorchType <> 0):

                        set State.FuelRemaining -= EffectTick

                        if (State.FuelRemaining < 0.0):
                            set State.FuelRemaining = 0.0

                        UpdateTorchUI(Agent)

                        if (State.FuelRemaining <= 0.0):

                            BurnOutTorch(Agent)

                            set State.IsUseLoopRunning = false

                            return


                else:

                    set State.IsTorchOn = false
                    set State.IsUseLoopRunning = false

                    if (Light := PlayerTorchLights[Agent]):
                        Light.TurnOff()
                        Light.DimLight()

                    return

            else:

                return


            Sleep(EffectTick)
        
    HealHolyTorch(
        PlayerChar : fort_character,
        DeltaTime : float
    ) : void =

        CurrentHealth :=
            PlayerChar.GetHealth()

        MaxHealth :=
            PlayerChar.GetMaxHealth()

        HealAmount :=
            HolyHealPerSecond * DeltaTime

        var NewHealth : float =
            CurrentHealth + HealAmount

        if (NewHealth > MaxHealth):
            set NewHealth = MaxHealth

        if (NewHealth > CurrentHealth):
            PlayerChar.SetHealth(NewHealth)
            
    ApplyTorchStunArea(
        Owner : agent,
        OwnerChar : fort_character,
        State : torch_player_state
    ) : void =

        # Uma tocha stuna só um inimigo por vez: o mais próximo dela.
        var Target : ?agent = false
        var TargetDist : float = 1000000000.0

        PlayerPos :=
            OwnerChar.GetTransform().Translation

        CurrentTime :=
            GetSimulationElapsedTime()

        CurrentRange :=
            GetTorchStunRange(State)

        CurrentDuration :=
            GetTorchStunDuration(State)

        for (
            EnemyAgent -> EnemyState : EnemyStates,
            EnemyState.IsActive = true,
            EnemyChar := EnemyAgent.GetFortCharacter[],
            EnemyChar.IsActive[]
        ):

            EnemyPos :=
                EnemyChar.GetTransform().Translation

            DistanceToEnemy :=
                Distance(
                    PlayerPos,
                    EnemyPos
                )

            # Inimigo já atordoado (ou imune) não consome a tocha de ninguém.
            # Com vários jogadores perto, só a tocha acesa mais próxima do inimigo stuna.
            if (
                DistanceToEnemy <= CurrentRange,
                DistanceToEnemy < TargetDist,
                CurrentTime >= EnemyState.CooldownExpiry,
                EnemyState.IsStunned = false,
                Closest := FindClosestLitTorchOwner(EnemyPos)?,
                Closest = Owner
            ):
                set Target = option{EnemyAgent}
                set TargetDist = DistanceToEnemy

        if (
            EnemyAgent := Target?,
            EnemyState := EnemyStates[EnemyAgent]
        ):

            set EnemyState.CooldownExpiry =
                CurrentTime +
                CurrentDuration +
                EnemyStunCooldown

            # Stasis e grito só no fim do brilho (UndimLight -> DimLight), quando a tocha apaga.
            spawn{DelayedTorchStun(EnemyAgent, CurrentDuration, EnemyState.StunGeneration)}

            if (State.TorchType = 0):

                # Tocha normal: brilha, apaga e entra em recarga. A partir daqui não stuna mais.
                set State.IsTorchOn = false
                set State.IsRecharging = true
                set State.RechargeGeneration += 1

                TorchInput.Unregister(Owner)

                spawn{RechargeBasicTorch(Owner, State.RechargeGeneration)}

            else:

                spawn{FlashTorchLight(Owner)}


    DelayedTorchStun(EnemyAgent : agent, Duration : float, Gen : int)<suspends> : void =
        Sleep(StunFlashDuration)
        # CancelStun durante o brilho (game over, freeze, teleporte): não stuna nem grita.
        if (EnemyState := EnemyStates[EnemyAgent], EnemyState.StunGeneration = Gen):
            PlayStunScream(EnemyAgent)
            ApplyTorchStun(EnemyAgent, Duration)


    # Leva um audio player (3D) até o inimigo e toca o grito. Rodízio entre os players
    # para dois stuns quase simultâneos não cortarem um ao outro.
    PlayStunScream(EnemyAgent : agent) : void =

        if (
            StunScreamPlayers.Length > 0,
            Index := Mod[NextScreamIndex, StunScreamPlayers.Length],
            Speaker := StunScreamPlayers[Index],
            EnemyChar := EnemyAgent.GetFortCharacter[]
        ):
            set NextScreamIndex = Index + 1

            if (Speaker.TeleportTo[EnemyChar.GetTransform().Translation, IdentityRotation()]) {}

            Speaker.Play()


    YesNo(Value : logic)<transacts> : string =
        if (Value?) then "sim" else "não"


    TorchLightLog(Msg : string) : void =
        if (DebugTorchLightLogs?):
            Print("[TorchLight t={GetSimulationElapsedTime()}] {Msg}", ?Duration := 0.0)


    RunDimTest(Agent : agent, Light : customizable_light_device)<suspends> : void =

        for (Cycle := 1..3):

            Sleep(1.0)
            if (State := PlayerStates[Agent], State.IsTorchOn = false):
                return
            Light.UndimLight()
            TorchLightLog("DIM TEST {Cycle}/3: UndimLight (deveria ficar MAIS FORTE)")

            Sleep(1.0)
            if (State := PlayerStates[Agent], State.IsTorchOn = false):
                return
            Light.DimLight()
            TorchLightLog("DIM TEST {Cycle}/3: DimLight (deveria ficar MAIS FRACA)")


    # Jogador com tocha acesa (fora de recarga) mais próximo do inimigo e dentro do alcance da própria tocha.
    FindClosestLitTorchOwner(EnemyPos : vector3)<transacts> : ?agent =

        var Best : ?agent = false
        var BestDist : float = 1000000000.0

        for (
            PlayerAgent -> PlayerState : PlayerStates,
            PlayerState.HasTorch = true,
            PlayerState.IsTorchOn = true,
            PlayerState.IsRecharging = false,
            PlayerChar := PlayerAgent.GetFortCharacter[],
            PlayerChar.IsActive[]
        ):
            Dist := Distance(PlayerChar.GetTransform().Translation, EnemyPos)

            if (
                Dist <= GetTorchStunRange(PlayerState),
                Dist < BestDist
            ):
                set BestDist = Dist
                set Best = option{PlayerAgent}

        return Best


    # =====================================================
    # TOCHA NORMAL: BRILHO -> APAGA -> RECARGA
    # =====================================================

    RechargeBasicTorch(Agent : agent, Gen : int)<suspends> : void =

        if (
            State := PlayerStates[Agent],
            Light := PlayerTorchLights[Agent]
        ):

            # Brilho forte (o stun já aconteceu) e apaga.
            Light.UndimLight()
            TorchLightLog("stun (normal): UndimLight (brilho)")

            Sleep(StunFlashDuration)

            # Outra tocha (loja) assumiu no meio: não mexe em nada.
            if (State.RechargeGeneration <> Gen):
                return

            Light.DimLight()
            Light.TurnOff()
            TorchLightLog("stun (normal): DimLight + TurnOff (recarga)")

            if (State.HasSeenDrainMessage = false):
                set State.HasSeenDrainMessage = true
                Print("[HUDMSG_DIAG] torch: DrainHUDMessage.Show")
                DrainHUDMessage.Show(Agent, TorchDrainedText)

            # Só agora aparece a barra, subindo do zero.
            SetRechargeBar(Agent, 0.0)
            RefreshTorchUIVisibility(Agent)

            var Elapsed : float = 0.0
            Step : float = 0.1

            loop:

                if (Elapsed >= BasicTorchRechargeTime):
                    break

                Sleep(Step)

                if (State.RechargeGeneration <> Gen):
                    return

                set Elapsed += Step
                SetRechargeBar(Agent, Elapsed / Max(BasicTorchRechargeTime, 0.01))

            # Recarregada: some a barra e pode acender de novo.
            set State.IsRecharging = false

            UpdateTorchUI(Agent)
            RefreshTorchUIVisibility(Agent)

            if (
                State.HasTorch = true,
                not IsModalSuppressed(Agent)?
            ):
                TorchInput.Register(Agent)

            Print("TORCH: normal torch recharged.")


    # Tira o dim da tocha do jogador por StunFlashDuration e volta ao dim.
    FlashTorchLight(Agent : agent)<suspends> : void =

        if (Light := PlayerTorchLights[Agent]):

            var MyGen : int = 1

            if (PrevGen := FlashGenerations[Agent]):
                set MyGen = PrevGen + 1

            if (set FlashGenerations[Agent] = MyGen) {}

            Light.UndimLight()
            TorchLightLog("stun (loja): UndimLight (brilho)")

            Sleep(StunFlashDuration)

            # Um flash mais novo assume; se a tocha apagou, Toggle/BurnOut já deixaram em dim.
            if (
                CurrentGen := FlashGenerations[Agent],
                CurrentGen = MyGen,
                State := PlayerStates[Agent],
                State.IsTorchOn = true
            ):
                Light.DimLight()
                TorchLightLog("stun (loja): DimLight (fim do brilho)")

    GetTorchStunRange(
        State : torch_player_state
    )<transacts> : float =

        if (State.IsBetterTorch = true):
            return BetterStunRange

        return NormalStunRange


    GetTorchStunDuration(
        State : torch_player_state
    ) : float =

        if (State.IsBetterTorch = true):
            return BetterStunDuration

        return NormalStunDuration


    # =====================================================
    # STUN
    # =====================================================

    ApplyTorchStun(
        EnemyAgent : agent,
        Duration : float
    )<suspends> : void =

        if (
            EnemyState := EnemyStates[EnemyAgent],
            EnemyChar := EnemyAgent.GetFortCharacter[],
            EnemyChar.IsActive[]
        ):

            if (EnemyState.IsStunned = true):
                return

            set EnemyState.IsStunned = true
            set EnemyState.StunGeneration += 1
            MyGen := EnemyState.StunGeneration

            EnemyChar.PutInStasis(
                stasis_args{
                    AllowFalling := true,
                    AllowTurning := false,
                    AllowEmotes := false
                }
            )

            Sleep(Duration)

            # CancelStun no meio: outro script assumiu a stasis (game over, freeze, teleporte).
            if (EnemyState.StunGeneration <> MyGen):
                return

            if (EnemyChar.IsActive[]):
                EnemyChar.ReleaseFromStasis()

            set EnemyState.IsStunned = false


    # =====================================================
    # FUEL EMPTY
    # =====================================================

    BurnOutTorch(Agent : agent) : void =

        if (State := PlayerStates[Agent]):

            set State.FuelRemaining = 0.0
            set State.IsTorchOn = false

            if (Light := PlayerTorchLights[Agent]):
                Light.TurnOff()
                Light.DimLight()

            TorchInput.Unregister(Agent)

            UpdateTorchUI(Agent)
            HideTorchUI(Agent)

            Print("TORCH: fuel empty.")


    # =====================================================
    # UI
    # Ícone da tocha (aceso com brilho / apagado) + barra laranja de combustível ou recarga.
    # O ícone aparece desde o pickup; a barra só na tocha da loja ou na recarga da tocha normal.
    # =====================================================

    CreateTorchUI(Agent : agent) : void =

        if (
            Player := player[Agent],
            PlayerUI := GetPlayerUI[Player]
        ):

            if (FuelCanvases[Agent]):
                return

            IconFrameSize : float = 130.0
            IconSize : float = 112.0
            GlowSize : float = 210.0
            FillHeight : float = FuelBarHeight - 8.0

            Track := texture_block:
                DefaultImage := T_UI_TorchBar_Track
                DefaultDesiredSize := vector2{X := FuelBarWidth, Y := FuelBarHeight}

            Fill := texture_block:
                DefaultImage := T_UI_TorchBar_Fill
                DefaultDesiredSize := vector2{X := FuelBarWidth - 8.0, Y := FillHeight}

            Ember := texture_block:
                DefaultImage := T_UI_TorchBar_Ember
                DefaultDesiredSize := vector2{X := 28.0, Y := 28.0}

            # Preenchimento + brasa: a brasa acompanha o fim do preenchimento.
            FillRow := stack_box:
                Orientation := orientation.Horizontal
                Slots := array:
                    stack_box_slot:
                        Widget := Fill
                        VerticalAlignment := vertical_alignment.Center
                    stack_box_slot:
                        Widget := Ember
                        VerticalAlignment := vertical_alignment.Center
                        Padding := margin{Left := -14.0}

            Glow := texture_block:
                DefaultImage := T_UI_Torch_Glow
                DefaultDesiredSize := vector2{X := GlowSize, Y := GlowSize}

            Icon := texture_block:
                DefaultImage := T_UI_Torch_Unlit
                DefaultDesiredSize := vector2{X := IconSize, Y := IconSize}

            IconGroup := overlay:
                Slots := array:
                    overlay_slot:
                        Widget := Glow
                        HorizontalAlignment := horizontal_alignment.Center
                        VerticalAlignment := vertical_alignment.Center
                    overlay_slot:
                        Widget := Icon
                        HorizontalAlignment := horizontal_alignment.Center
                        VerticalAlignment := vertical_alignment.Center

            BarLeft : float = -(FuelBarRightMargin + FuelBarWidth)
            BarCenterY : float = -(FuelBarBottomMargin + FuelBarHeight * 0.5)
            # Ícone centralizado sobre a ponta direita da barra, um pouco acima dela
            IconCenterX : float = -(FuelBarRightMargin + IconFrameSize * 0.5)
            IconCenterY : float = -(FuelBarBottomMargin + FuelBarHeight + 14.0 + IconFrameSize * 0.5)

            BottomRight := anchors{Minimum := vector2{X := 1.0, Y := 1.0}, Maximum := vector2{X := 1.0, Y := 1.0}}

            TorchCanvas := canvas:
                Slots := array:
                    canvas_slot:
                        Anchors := BottomRight
                        Offsets := margin{Left := IconCenterX, Top := IconCenterY, Right := 0.0, Bottom := 0.0}
                        Alignment := vector2{X := 0.5, Y := 0.5}
                        SizeToContent := true
                        ZOrder := 0
                        Widget := IconGroup
                    canvas_slot:
                        Anchors := BottomRight
                        Offsets := margin{Left := BarLeft, Top := BarCenterY, Right := 0.0, Bottom := 0.0}
                        Alignment := vector2{X := 0.0, Y := 0.5}
                        SizeToContent := true
                        ZOrder := 1
                        Widget := Track
                    canvas_slot:
                        Anchors := BottomRight
                        Offsets := margin{Left := BarLeft + 4.0, Top := BarCenterY, Right := 0.0, Bottom := 0.0}
                        Alignment := vector2{X := 0.0, Y := 0.5}
                        SizeToContent := true
                        ZOrder := 2
                        Widget := FillRow

            PlayerUI.AddWidget(TorchCanvas)

            Hud := torch_hud:
                Canvas := TorchCanvas
                Icon := Icon
                Glow := Glow
                Track := Track
                FillRow := FillRow
                Fill := Fill
                FillMaxWidth := FuelBarWidth - 8.0
                FillHeight := FillHeight

            if (set TorchHUDs[Agent] = Hud) {}
            if (set FuelCanvases[Agent] = TorchCanvas) {}

            Hud.SetLit(false)
            Hud.SetBarVisible(false)
            spawn{ TrackTorchIcon(Agent, Hud) }


    # Mantém o ícone em sincronia com IsTorchOn (acender/apagar pelo F, stun, recarga, modal).
    TrackTorchIcon(Agent : agent, Hud : torch_hud)<suspends> : void =
        var LastLit : logic = false
        loop:
            Sleep(0.1)
            if (not Hud.Alive?):
                break
            if (Player := player[Agent], not GetPlayerUI[Player]):
                break
            var Lit : logic = false
            if (State := PlayerStates[Agent], State.IsTorchOn = true):
                set Lit = true
            if (Lit <> LastLit):
                set LastLit = Lit
                Hud.SetLit(Lit)


    UpdateTorchUI(Agent : agent) : void =

        if (
            State := PlayerStates[Agent],
            State.IsRecharging = false,
            Hud := TorchHUDs[Agent]
        ):

            var Percent : float = 0.0

            if (State.MaxFuel > 0.0):
                set Percent = State.FuelRemaining / State.MaxFuel

            Hud.SetPercent(Percent)


    # Recarga da tocha normal: mesma barra (mesma cor), enchendo de 0 a 1.
    SetRechargeBar(Agent : agent, Percent : float) : void =

        if (Hud := TorchHUDs[Agent]):
            Hud.SetPercent(Percent)


    # Ícone: visível enquanto o jogador tem uma tocha utilizável (e nenhuma UI modal aberta).
    # Barra: só na tocha da loja (combustível) ou na tocha normal recarregando.
    RefreshTorchUIVisibility(Agent : agent) : void =

        if (
            State := PlayerStates[Agent],
            State.HasTorch = true,
            not IsModalSuppressed(Agent)?,
            (State.TorchType = 0 or State.FuelRemaining > 0.0)
        ):
            ShowTorchUI(Agent)

            if (Hud := TorchHUDs[Agent]):
                if (
                    State.IsRecharging = true or
                    (State.TorchType <> 0, State.FuelRemaining > 0.0)
                ):
                    Hud.SetBarVisible(true)
                else:
                    Hud.SetBarVisible(false)

        else:
            HideTorchUI(Agent)


    ShowTorchUI(Agent : agent) : void =

        if (TorchCanvas := FuelCanvases[Agent]):
            TorchCanvas.SetVisibility(widget_visibility.Visible)


    HideTorchUI(Agent : agent) : void =

        if (TorchCanvas := FuelCanvases[Agent]):
            TorchCanvas.SetVisibility(widget_visibility.Collapsed)


# Widgets da HUD da tocha de um jogador.
torch_hud := class:
    Canvas : canvas
    Icon : texture_block
    Glow : texture_block
    Track : texture_block
    FillRow : stack_box
    Fill : texture_block
    FillMaxWidth : float
    FillHeight : float

    var Alive : logic = true

    SetLit(Lit : logic) : void =
        if (Lit?):
            Icon.SetImage(T_UI_Torch_Lit)
            Glow.SetVisibility(widget_visibility.Visible)
        else:
            Icon.SetImage(T_UI_Torch_Unlit)
            Glow.SetVisibility(widget_visibility.Hidden)

    SetBarVisible(Show : logic) : void =
        if (Show?):
            Track.SetVisibility(widget_visibility.Visible)
            FillRow.SetVisibility(widget_visibility.Visible)
        else:
            Track.SetVisibility(widget_visibility.Collapsed)
            FillRow.SetVisibility(widget_visibility.Collapsed)

    SetPercent(Percent : float) : void =
        Fill.SetDesiredSize(vector2{X := FillMaxWidth * Clamp(Percent, 0.0, 1.0), Y := FillHeight})

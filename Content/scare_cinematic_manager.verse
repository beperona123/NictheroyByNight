using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/Diagnostics }

# Toca cinemáticas de susto aleatórias; opcionalmente só depois de um jogador entrar na Mutator Zone
scare_cinematic_manager := class(creative_device):

    @editable
    CinematicSequences : []cinematic_sequence_device = array{}

    @editable
    StartWhenEntersZone : logic = true

    @editable
    TriggerZone : mutator_zone_device = mutator_zone_device{}

    @editable
    StopCinematicLoopTrigger : trigger_device = trigger_device{}

    @editable
    MinDelay : float = 5.0

    @editable
    MaxDelay : float = 12.0

    # Desligado: esta instância não faz loop por zona; só toca sustos sob demanda (PlayRandomScare, ex: loja)
    @editable
    UseZoneLoop : logic = true

    var IsCinematicLooping: logic = false

    OnBegin<override>()<suspends>:void =
        if (not UseZoneLoop?):
            return
        StopCinematicLoopTrigger.TriggeredEvent.Subscribe(StopCinematicLoop)
        if (StartWhenEntersZone?):
            TriggerZone.AgentEntersEvent.Subscribe(OnAgentEntersZone)
        else:
            TriggerZone.Disable()
            spawn{ StartCinematicLoop() }

    OnAgentEntersZone(Agent : agent):void =
        # Desativa a zona para vários jogadores não criarem loops concorrentes
        TriggerZone.Disable()
        
        set IsCinematicLooping = true
        spawn{ StartCinematicLoop() }

    StartCinematicLoop()<suspends>:void =
        if (CinematicSequences.Length > 0):
            loop:
                if (IsCinematicLooping = false):
                    return
                
                RandomIndex := GetRandomInt(0, CinematicSequences.Length - 1)
                
                if (SelectedCinematic := CinematicSequences[RandomIndex]):
                    SelectedCinematic.Play()
                
                RandomSleepTime := GetRandomFloat(MinDelay, MaxDelay)
                
                Sleep(RandomSleepTime)

    StopCinematicLoop(Agent : ?agent):void =
        set IsCinematicLooping = false

    # Toca UM susto aleatório para todos. Os CSDs usam Visibility = Everyone: um único Play() alcança a sessão
    # (Play(Target) por jogador reiniciava a cinemática a cada jogador)
    PlayRandomScare<public>():void =
        if (CinematicSequences.Length > 0):
            RandomIndex := GetRandomInt(0, CinematicSequences.Length - 1)
            if (SelectedCinematic := CinematicSequences[RandomIndex]):
                SelectedCinematic.Play()

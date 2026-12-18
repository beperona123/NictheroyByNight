using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/Diagnostics }

# Toca áudios ambientais aleatórios; opcionalmente só depois de um jogador entrar na Mutator Zone
ambience_audio_manager := class(creative_device):

    @editable
    AudioPlayers : []audio_player_device = array{}

    @editable
    StartWhenEntersZone : logic = true

    @editable
    TriggerZone : mutator_zone_device = mutator_zone_device{}

    @editable
    StopAudioLoopTrigger : trigger_device = trigger_device{}

    @editable
    MinDelay : float = 2.0

    @editable
    MaxDelay : float = 5.0

    var AudioLooping: logic = false

    OnBegin<override>()<suspends>:void =
        StopAudioLoopTrigger.TriggeredEvent.Subscribe(StopAudioLoop)
        if (StartWhenEntersZone?):
            TriggerZone.AgentEntersEvent.Subscribe(OnAgentEntersZone)
        else:
            TriggerZone.Disable()
            spawn{ StartAudioLoop() }

    OnAgentEntersZone(Agent : agent):void =
        # Desativa a zona para vários jogadores não criarem loops concorrentes
        TriggerZone.Disable()
        
        set AudioLooping = true
        spawn{ StartAudioLoop() }

    StartAudioLoop()<suspends>:void =
        if (AudioPlayers.Length > 0):
            loop:
                if(AudioLooping = false):
                    return
                RandomIndex := GetRandomInt(0, AudioPlayers.Length - 1)
                
                if (SelectedAudio := AudioPlayers[RandomIndex]):
                    SelectedAudio.Play()
                
                RandomSleepTime := GetRandomFloat(MinDelay, MaxDelay)
                
                Sleep(RandomSleepTime)

    StopAudioLoop(Agent : ?agent):void = 
        set AudioLooping = false
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/Diagnostics }

# Um Verse Device para gerenciar áudios ambientais aleatórios controlados por gatilhos de zona.
ambience_audio_manager := class(creative_device):

    # Array editável contendo os dispositivos de Audio Player que serão escolhidos aleatoriamente
    @editable
    AudioPlayers : []audio_player_device = array{}

    # Se verdadeiro, aguarda o jogador entrar na Mutator Zone. Se falso, inicia o loop imediatamente.
    @editable
    StartWhenEntersZone : logic = true

    # Referência à Mutator Zone (ou Volume Device correspondente)
    @editable
    TriggerZone : mutator_zone_device = mutator_zone_device{}

    @editable
    StopAudioLoopTrigger : trigger_device = trigger_device{}

    # O delay mínimo (em segundos) entre cada som tocado
    @editable
    MinDelay : float = 2.0

    # O delay máximo (em segundos) entre cada som tocado
    @editable
    MaxDelay : float = 5.0

    var AudioLooping: logic = false

    # Executado quando o jogo ou o round se inicia
    OnBegin<override>()<suspends>:void =
        StopAudioLoopTrigger.TriggeredEvent.Subscribe(StopAudioLoop)
        if (StartWhenEntersZone?):
            # Se a flag for true, inscreve o evento de entrada do agente na zona
            TriggerZone.AgentEntersEvent.Subscribe(OnAgentEntersZone)
            Print("Gerenciador de Áudio: Aguardando jogador entrar na zona.")
        else:
            # Se for false, desativa a zona por segurança e inicia o loop direto
            TriggerZone.Disable()
            spawn{ StartAudioLoop() }
            Print("Gerenciador de Áudio: Iniciando loop automaticamente no OnBegin.")

    # Função chamada quando um jogador/agente cruza a borda da Mutator Zone
    OnAgentEntersZone(Agent : agent):void =
        # Desativa a zona imediatamente para que múltiplos jogadores entrando não spawneem múltiplos loops concorrentes
        TriggerZone.Disable()
        Print("Gerenciador de Áudio: Jogador detectado. Desativando zona e iniciando loop.")
        
        # Dispara a função assíncrona (com bloco suspensivo/Sleep) em uma linha de execução separada
        set AudioLooping = true
        spawn{ StartAudioLoop() }

    # O loop principal que escolhe e toca as faixas de áudio
    StartAudioLoop()<suspends>:void =
        # Proteção caso o level designer esqueça de colocar áudios no array
        if (AudioPlayers.Length > 0):
            loop:
                if(AudioLooping = false):
                    return
                # Gera um index randômico baseado no tamanho atual do array
                RandomIndex := GetRandomInt(0, AudioPlayers.Length - 1)
                
                # Pega o áudio player selecionado de forma segura dentro do contexto failable []
                if (SelectedAudio := AudioPlayers[RandomIndex]):
                    Print("Gerenciador de Áudio: Tocando index randômico {RandomIndex}")
                    SelectedAudio.Play()
                
                # Calcula um tempo de repouso aleatório entre o valor mínimo e máximo definidos
                RandomSleepTime := GetRandomFloat(MinDelay, MaxDelay)
                
                # Suspende o loop pelo tempo gerado antes de avançar para a próxima repetição
                Sleep(RandomSleepTime)
        else:
            Print("Gerenciador de Áudio: ERRO! O array AudioPlayers está vazio no Details Panel.")

    StopAudioLoop(Agent : ?agent):void = 
        set AudioLooping = false
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/Diagnostics }

# Um Verse Device para gerenciar sequências cinemáticas de susto aleatórias controladas por gatilhos de zona.
scare_cinematic_manager := class(creative_device):

    # Array editável contendo os dispositivos de Cinematic Sequence que serão escolhidos aleatoriamente
    @editable
    CinematicSequences : []cinematic_sequence_device = array{}

    # Se verdadeiro, aguarda o jogador entrar na Mutator Zone. Se falso, inicia o loop imediatamente.
    @editable
    StartWhenEntersZone : logic = true

    # Referência à Mutator Zone correspondente
    @editable
    TriggerZone : mutator_zone_device = mutator_zone_device{}

    @editable
    StopCinematicLoopTrigger : trigger_device = trigger_device{}

    # O delay mínimo (em segundos) entre cada susto/cinemática tocada
    @editable
    MinDelay : float = 5.0

    # O delay máximo (em segundos) entre cada susto/cinemática tocada
    @editable
    MaxDelay : float = 12.0

    # Off: this instance never loops by zone; it only plays scares on demand (PlayRandomScare, e.g. the shop).
    @editable
    UseZoneLoop : logic = true

    var IsCinematicLooping: logic = false

    # Executado quando o jogo ou o round se inicia
    OnBegin<override>()<suspends>:void =
        if (not UseZoneLoop?):
            return
        StopCinematicLoopTrigger.TriggeredEvent.Subscribe(StopCinematicLoop)
        if (StartWhenEntersZone?):
            # Se a flag for true, inscreve o evento de entrada do agente na zona
            TriggerZone.AgentEntersEvent.Subscribe(OnAgentEntersZone)
        else:
            # Se for false, desativa a zona por segurança e inicia o loop direto
            TriggerZone.Disable()
            spawn{ StartCinematicLoop() }

    # Função chamada quando um jogador/agente cruza a borda da Mutator Zone
    OnAgentEntersZone(Agent : agent):void =
        # Desativa a zona imediatamente para que múltiplos jogadores entrando não acionem múltiplos loops concorrentes
        TriggerZone.Disable()
        
        # Dispara a função assíncrona em uma linha de execução separada
        set IsCinematicLooping = true
        spawn{ StartCinematicLoop() }

    # O loop principal que escolhe e ativa as sequências cinemáticas de susto
    StartCinematicLoop()<suspends>:void =
        # Proteção caso o level designer esqueça de preencher o array no painel de detalhes
        if (CinematicSequences.Length > 0):
            loop:
                if (IsCinematicLooping = false):
                    return
                
                # Gera um index randômico baseado no tamanho atual do array
                RandomIndex := GetRandomInt(0, CinematicSequences.Length - 1)
                
                # Pega a sequência cinemática selecionada de forma segura dentro do contexto failable []
                if (SelectedCinematic := CinematicSequences[RandomIndex]):
                    SelectedCinematic.Play()
                
                # Calcula um tempo de repouso aleatório entre o valor mínimo e máximo definidos
                RandomSleepTime := GetRandomFloat(MinDelay, MaxDelay)
                
                # Suspende o loop pelo tempo gerado antes de avançar para o próximo susto
                Sleep(RandomSleepTime)

    StopCinematicLoop(Agent : ?agent):void =
        set IsCinematicLooping = false

    # Picks ONE random scare and plays it for every player.
    # The scare CSDs use Visibility = Everyone: a single Play() reaches the whole session
    # (Play(Target) per player restarted the cinematic once per player).
    PlayRandomScare<public>():void =
        if (CinematicSequences.Length > 0):
            RandomIndex := GetRandomInt(0, CinematicSequences.Length - 1)
            if (SelectedCinematic := CinematicSequences[RandomIndex]):
                SelectedCinematic.Play()

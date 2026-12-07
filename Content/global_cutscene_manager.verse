using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Fortnite.com/Characters }

global_cutscene_manager := class(creative_device):

    # Array para você colocar TODAS as cutscenes do jogo
    @editable
    CinematicDevices : []cinematic_sequence_device = array{}
    
    @editable
    SkipInput : input_trigger_device = input_trigger_device{}

    # Triggers globais para controlar quando o jogador pode ou não pular
    @editable
    EnterCutsceneTrigger : trigger_device = trigger_device{}
    
    @editable
    ExitCutsceneTrigger : trigger_device = trigger_device{}


    @editable
    TurnToNightCinematicDevice : cinematic_sequence_device = cinematic_sequence_device{}

    # DIAGNÓSTICO (playtest automático pelo MCP): pula as cutscenes sozinho, como se o jogador apertasse o skip.
    @editable
    DiagAutoSkipCutscene : logic = false

    @editable
    DiagAutoSkipCutsceneDelay : float = 3.0

    # Cutscene de intro (CSD Intro). Enquanto ela nao terminar, o skip fica bloqueado.
    @editable
    IntroCinematicDevice : cinematic_sequence_device = cinematic_sequence_device{}

    # DEV: liga para permitir pular a intro (desligado = jogadores nao pulam a intro).
    @editable
    AllowIntroSkip : logic = false

    var IntroFinished : logic = false

    OnBegin<override>()<suspends>:void=
        # Assina os eventos dos triggers e do botão de pulo
        EnterCutsceneTrigger.TriggeredEvent.Subscribe(OnEnterCutscene)
        ExitCutsceneTrigger.TriggeredEvent.Subscribe(OnExitCutscene)
        SkipInput.PressedEvent.Subscribe(OnSkipPressed)
        IntroCinematicDevice.StoppedEvent.Subscribe(OnIntroStopped)
        SkipInput.Disable()
        if (DiagAutoSkipCutscene?):
            spawn{RunDiagAutoSkipCutscene()}

    RunDiagAutoSkipCutscene()<suspends>:void=
        loop:
            Players := GetPlayspace().GetPlayers()
            if (Player := Players[0], PlayerAgent := agent[Player]):
                Sleep(DiagAutoSkipCutsceneDelay)
                Print("DiagAutoSkipCutscene: pulando as cutscenes")
                OnSkipPressed(PlayerAgent)
                break
            Sleep(0.5)

    OnIntroStopped():void=
        set IntroFinished = true

    CanSkipNow()<decides><transacts>:void=
        IntroFinished? or AllowIntroSkip? or DiagAutoSkipCutscene?

    # Quando o jogador entra em uma cutscene
    OnEnterCutscene(MaybeAgent : ?agent):void=
         if (not CanSkipNow[]):
            return
         for(Player : GetPlayspace().GetPlayers(), PlayerAgent := agent[Player]):
            # Habilita o botão de skip apenas para este jogador
            SkipInput.Enable()
           # Print("Jogador pode skippar a cutscene.")

    # Quando a cutscene acaba naturalmente
    OnExitCutscene(MaybeAgent : ?agent):void=
          for(Player : GetPlayspace().GetPlayers(), PlayerAgent := agent[Player]):
            # Desabilita o botão de skip
            SkipInput.Disable()
           # Print("Botao de skip desativado.")

    # Quando o jogador aperta o botão de pular
    OnSkipPressed(Agent : agent):void=
        if (not CanSkipNow[]):
            return
        # Percorre TODAS as cutscenes do seu array
        for (Index -> Cinematic : CinematicDevices):
            # Pula para o último frame e para. 
            # Isso garante que eventos e tracks de diretores no final sejam ativados!

            if(Index = 0):
                TurnToNightCinematicDevice.Play()
                #Print("Cutscene inicial skipada!")
            Cinematic.GoToEndAndStop()
            
        # Opcional, mas recomendado: Desregistra o jogador na hora do skip 
        # para ele não conseguir apertar o botão de novo enquanto o jogo processa o fim
        OnExitCutscene(false)
        #Print("Cutscenes skippadas pelas sombras de Nictheroy!")
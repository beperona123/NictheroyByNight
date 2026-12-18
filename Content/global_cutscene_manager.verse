using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Fortnite.com/Characters }

global_cutscene_manager := class(creative_device):

    @editable
    CinematicDevices : []cinematic_sequence_device = array{}
    
    @editable
    SkipInput : input_trigger_device = input_trigger_device{}

    @editable
    EnterCutsceneTrigger : trigger_device = trigger_device{}
    
    @editable
    ExitCutsceneTrigger : trigger_device = trigger_device{}


    @editable
    TurnToNightCinematicDevice : cinematic_sequence_device = cinematic_sequence_device{}

    # Diagnóstico (playtest via MCP): pula as cutscenes sozinho
    @editable
    DiagAutoSkipCutscene : logic = false

    @editable
    DiagAutoSkipCutsceneDelay : float = 3.0

    # Cutscene de intro (CSD Intro): enquanto não terminar, o skip fica bloqueado
    @editable
    IntroCinematicDevice : cinematic_sequence_device = cinematic_sequence_device{}

    # DEV: permite pular a intro (desligado = ninguém pula)
    @editable
    AllowIntroSkip : logic = false

    var IntroFinished : logic = false

    OnBegin<override>()<suspends>:void=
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
                OnSkipPressed(PlayerAgent)
                break
            Sleep(0.5)

    OnIntroStopped():void=
        set IntroFinished = true

    CanSkipNow()<decides><transacts>:void=
        IntroFinished? or AllowIntroSkip? or DiagAutoSkipCutscene?

    OnEnterCutscene(MaybeAgent : ?agent):void=
         if (not CanSkipNow[]):
            return
         for(Player : GetPlayspace().GetPlayers(), PlayerAgent := agent[Player]):
            SkipInput.Enable()

    OnExitCutscene(MaybeAgent : ?agent):void=
          for(Player : GetPlayspace().GetPlayers(), PlayerAgent := agent[Player]):
            SkipInput.Disable()

    OnSkipPressed(Agent : agent):void=
        if (not CanSkipNow[]):
            return
        for (Index -> Cinematic : CinematicDevices):
            # Pula para o último frame e para: garante que eventos e tracks de diretores no final sejam ativados

            if(Index = 0):
                TurnToNightCinematicDevice.Play()
            Cinematic.GoToEndAndStop()
            
        # Desregistra o jogador no skip para ele não apertar de novo enquanto o jogo processa o fim
        OnExitCutscene(false)
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Playspaces }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }

radio_state := enum:
    Unchecked
    NeedsPlayButton
    ButtonInstalled
    WaitingForTape
    TapeInserted
    NeedsRewind
    ReadyToPlay
    Completed


# Mantido para o level data existente carregar; legendas não aparecem mais
subtitle_line := class<concrete>:
    @editable Text : string = ""
    @editable StartTime : float = 0.0
    @editable EndTime : float = 0.0

tape_audio_entry := class<concrete>:
    @editable AudioSource : audio_player_device = audio_player_device{}
    @editable AudioDuration : float = 0.0
    @editable Subtitles : []subtitle_line = array{}

# Side quest de rádio com uma fita: verificar rádio -> instalar botão -> inserir fita -> rebobinar com caneta -> tocar.
# Depois de tocar a fita o rádio não pode mais ser usado.
radio_puzzle_manager := class(creative_device):

    @editable InventoryManager : inventory_manager_device = inventory_manager_device{}
    @editable InteractionButton : button_device = button_device{}

    # Trackers da side quest, em ordem: 0 verificar rádio, 1 instalar botão, 2 inserir fita, 3 rebobinar, 4 tocar
    @editable Trackers : []tracker_device = array{}

    @editable HUDRadioDevice : hud_message_device = hud_message_device{}

    # Só a primeira entrada é usada (fita única)
    @editable TapeAudioEntries : []tape_audio_entry = array{}

    @editable TurnRadioLedOnCinematic : cinematic_sequence_device = cinematic_sequence_device{}

    @editable FirstInspectionTexts : []string = array{}
    @editable NeedButtonTexts : []string = array{}
    @editable TapeInsertedTexts : []string = array{}
    @editable ButtonInstalledTexts : []string = array{}
    @editable NeedFirstTapeTexts : []string = array{}
    @editable NeedRewindTexts : []string = array{}
    @editable TapeRewoundTexts : []string = array{}
    @editable ReadyToPlayTexts : []string = array{}
    @editable CompletedTexts : []string = array{}

    @editable CheckRadioInteraction : string = "Check Cassette Player"
    @editable InstallButtonInteraction : string = "Install Play Button"
    @editable PressPlayInteraction : string = "Press Play"
    @editable InsertTapeInteraction : string = "Insert Tape"
    @editable RewindTapeInteraction : string = "Rewind Tape"
    @editable PlayTapeInteraction : string = "Play Tape"

    @editable TurnOnAudio : ?audio_player_device = false
    @editable InstallButtonAudio : ?audio_player_device = false
    @editable InsertTapeAudio : ?audio_player_device = false
    @editable RejectTapeAudio : ?audio_player_device = false
    @editable RewindAudio : ?audio_player_device = false
    @editable OnAudio : ?audio_player_device = false
    @editable PressButton : ?audio_player_device = false
    @editable CorruptAudio : ?audio_player_device = false

    # Ids de ConfiguredItems do inventory_manager_device
    @editable PlayButtonID : string = "4"
    @editable PenID : string = "5"
    @editable TapeID : string = "15"

    var CurrentState : radio_state = radio_state.Unchecked

    InteractionToMessage<localizes>(Text : string) : message = "{Text}"

    OnBegin<override>()<suspends>:void=
        InteractionButton.InteractedWithEvent.Subscribe(OnInteract)
        UpdateInteractionText()

    OnInteract(Agent:agent):void=
        spawn{ProcessInteraction(Agent)}

    ProcessInteraction(Agent:agent)<suspends>:void=
        case(CurrentState):
            radio_state.Unchecked => HandleUnchecked()
            radio_state.NeedsPlayButton => HandleNeedsPlayButton()
            radio_state.ButtonInstalled => HandleButtonInstalled()
            radio_state.WaitingForTape => HandleNeedsTape()
            radio_state.TapeInserted => HandleTapeInserted()
            radio_state.NeedsRewind => HandleNeedsRewind()
            radio_state.ReadyToPlay => HandleReadyToPlay()
            radio_state.Completed => HandleCompleted()

    # Muda de estado e reabilita o rádio com o texto de interação correspondente
    AdvanceTo(NewState : radio_state):void=
        set CurrentState = NewState
        UpdateInteractionText()
        InteractionButton.Enable()

    UpdateInteractionText():void=
        Text := case(CurrentState):
            radio_state.Unchecked => CheckRadioInteraction
            radio_state.NeedsPlayButton => InstallButtonInteraction
            radio_state.ButtonInstalled => PressPlayInteraction
            radio_state.WaitingForTape => InsertTapeInteraction
            radio_state.TapeInserted => PlayTapeInteraction
            radio_state.NeedsRewind => RewindTapeInteraction
            radio_state.ReadyToPlay => PlayTapeInteraction
            radio_state.Completed => ""
        InteractionButton.SetInteractionText(InteractionToMessage(Text))

    HandleUnchecked()<suspends>:void=
        InteractionButton.Disable()
        CompleteTracker(0)
        PlayAudioGlobal(TurnOnAudio)
        Sleep(0.6)
        PlayAudioGlobal(OnAudio)
        TurnRadioLedOnCinematic.Play()
        PlayDialogue(FirstInspectionTexts)
        AdvanceTo(radio_state.NeedsPlayButton)

    HandleNeedsPlayButton()<suspends>:void=
        InteractionButton.Disable()
        HasRequiredItem := InventoryManager.HasItem(PlayButtonID)
        if (HasRequiredItem?):
            PlayAudioGlobal(InstallButtonAudio)
            InventoryManager.UseItem(PlayButtonID)
            PlayDialogue(ButtonInstalledTexts)
            AdvanceTo(radio_state.ButtonInstalled)
        else:
            PlayDialogue(NeedButtonTexts)
            InteractionButton.Enable()

    # Cada quest seguinte só aparece quando o jogador tenta o rádio de novo e descobre o que falta
    HandleButtonInstalled()<suspends>:void=
        InteractionButton.Disable()
        PlayAudioGlobal(PressButton)
        PlayDialogue(NeedFirstTapeTexts)
        CompleteTracker(1)
        AdvanceTo(radio_state.WaitingForTape)

    HandleNeedsTape()<suspends>:void=
        InteractionButton.Disable()
        HasRequiredItem := InventoryManager.HasItem(TapeID)
        if (HasRequiredItem?):
            PlayAudioGlobal(InsertTapeAudio)
            InventoryManager.UseItem(TapeID)
            PlayDialogue(TapeInsertedTexts)
            AdvanceTo(radio_state.TapeInserted)
        else:
            PlayAudioGlobal(RejectTapeAudio)
            PlayDialogue(NeedFirstTapeTexts)
            InteractionButton.Enable()

    # Primeira tentativa de tocar: a fita está no fim, então começa a quest de rebobinar
    HandleTapeInserted()<suspends>:void=
        InteractionButton.Disable()
        PlayAudioGlobal(PressButton)
        PlayAudioGlobal(CorruptAudio)
        PlayDialogue(NeedRewindTexts)
        PlayAudioGlobal(RejectTapeAudio)
        CompleteTracker(2)
        AdvanceTo(radio_state.NeedsRewind)

    HandleNeedsRewind()<suspends>:void=
        InteractionButton.Disable()
        HasRequiredItem := InventoryManager.HasItem(PenID)
        if (HasRequiredItem?):
            PlayAudioGlobal(RewindAudio)
            InventoryManager.UseItem(PenID)
            PlayDialogue(TapeRewoundTexts)
            CompleteTracker(3)
            AdvanceTo(radio_state.ReadyToPlay)
        else:
            PlayAudioGlobal(PressButton)
            PlayAudioGlobal(CorruptAudio)
            PlayDialogue(NeedRewindTexts)
            PlayAudioGlobal(RejectTapeAudio)
            InteractionButton.Enable()

    # Toca a fita uma vez; o rádio fica desabilitado depois
    HandleReadyToPlay()<suspends>:void=
        InteractionButton.Disable()
        set CurrentState = radio_state.Completed
        UpdateInteractionText()
        PlayDialogue(ReadyToPlayTexts)
        PlayAudioGlobal(PressButton)
        if (Entry := TapeAudioEntries[0]):
            Entry.AudioSource.Play()
            CompleteTracker(4)
            Sleep(Entry.AudioDuration)
        else:
            CompleteTracker(4)

    HandleCompleted()<suspends>:void=
        InteractionButton.Disable()

    PlayAudioGlobal(AudioDevice : ?audio_player_device):void=
        if (ActualAudio := AudioDevice?):
            ActualAudio.Play()

    CompleteTracker(Index:int):void=
        if (Tracker := Trackers[Index]):
            for (Player : GetPlayspace().GetPlayers()):
                Tracker.Complete(Player)

    PlayDialogue(Texts : []string)<suspends>:void=
        for(Text : Texts):
            HUDRadioDevice.Show(StringToMessage(Text))
            Sleep(2.0)

        for (Player : GetPlayspace().GetPlayers()):
            HUDRadioDevice.Hide(Player)

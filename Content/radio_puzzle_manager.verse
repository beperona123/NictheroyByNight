using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Playspaces }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }

# Enumeração dos Estados do Rádio
radio_state := enum:
    Unchecked
    NeedsPlayButton
    ButtonInstalled
    WaitingForTape
    TapeInserted
    NeedsRewind
    ReadyToPlay
    Completed


# Kept so existing level data still loads. Subtitles are no longer shown.
subtitle_line := class<concrete>:
    @editable Text : string = ""
    @editable StartTime : float = 0.0
    @editable EndTime : float = 0.0

# The audio source of a tape and its total length.
tape_audio_entry := class<concrete>:
    @editable AudioSource : audio_player_device = audio_player_device{}
    @editable AudioDuration : float = 0.0
    @editable Subtitles : []subtitle_line = array{}

# Single-tape radio side quest:
# check radio -> install play button -> insert tape -> rewind with pen -> play.
# After the tape plays the radio can no longer be used.
radio_puzzle_manager := class(creative_device):

    # ==========================================
    # REFERÊNCIAS
    # ==========================================
    @editable InventoryManager : inventory_manager_device = inventory_manager_device{}
    @editable InteractionButton : button_device = button_device{}

    # Side quest trackers, in order:
    # 0 Check radio, 1 Install button, 2 Insert tape, 3 Rewind tape, 4 Play tape
    @editable Trackers : []tracker_device = array{}

    # HUD Messages
    @editable HUDRadioDevice : hud_message_device = hud_message_device{}

    # Only the first entry is used (single tape).
    @editable TapeAudioEntries : []tape_audio_entry = array{}

    @editable TurnRadioLedOnCinematic : cinematic_sequence_device = cinematic_sequence_device{}

    # Texts
    @editable FirstInspectionTexts : []string = array{}
    @editable NeedButtonTexts : []string = array{}
    @editable TapeInsertedTexts : []string = array{}
    @editable ButtonInstalledTexts : []string = array{}
    @editable NeedFirstTapeTexts : []string = array{}
    @editable NeedRewindTexts : []string = array{}
    @editable TapeRewoundTexts : []string = array{}
    @editable ReadyToPlayTexts : []string = array{}
    @editable CompletedTexts : []string = array{}

    # Interaction texts shown on the radio button for each state
    @editable CheckRadioInteraction : string = "Check Cassette Player"
    @editable InstallButtonInteraction : string = "Install Play Button"
    @editable PressPlayInteraction : string = "Press Play"
    @editable InsertTapeInteraction : string = "Insert Tape"
    @editable RewindTapeInteraction : string = "Rewind Tape"
    @editable PlayTapeInteraction : string = "Play Tape"

    # Áudios
    @editable TurnOnAudio : ?audio_player_device = false
    @editable InstallButtonAudio : ?audio_player_device = false
    @editable InsertTapeAudio : ?audio_player_device = false
    @editable RejectTapeAudio : ?audio_player_device = false
    @editable RewindAudio : ?audio_player_device = false
    @editable OnAudio : ?audio_player_device = false
    @editable PressButton : ?audio_player_device = false
    @editable CorruptAudio : ?audio_player_device = false

    # IDs de Itens (inventory_manager_device ConfiguredItems Ids)
    @editable PlayButtonID : string = "4"
    @editable PenID : string = "5"
    @editable TapeID : string = "15"

    # ==========================================
    # VARIÁVEIS
    # ==========================================
    var CurrentState : radio_state = radio_state.Unchecked

    InteractionToMessage<localizes>(Text : string) : message = "{Text}"

    # ==========================================
    # LÓGICA PRINCIPAL
    # ==========================================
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

    # Moves to a new state and re-enables the radio with the matching interaction text.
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

    # ==========================================
    # HANDLERS
    # ==========================================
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

    # Each next quest only appears after the player tries the radio again and finds out what is missing.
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

    # First play attempt: the tape is at the end, so the rewind quest starts.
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

    # Plays the tape once; the radio stays disabled afterwards.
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

    # ==========================================
    # UTILITÁRIOS GLOBAIS
    # ==========================================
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

using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Playspaces }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/SpatialMath }

StringToMessage<localizes>(S: string) : message = "{S}"

subtitle_entry := class<concrete>:
    @editable Text : string = ""
    @editable StartTime : float = 0.0
    @editable EndTime : float = 0.0

audio_entry := class<concrete>:
    @editable AudioSource : audio_player_device = audio_player_device{}
    @editable AudioDuration : float = 0.0  # Duração total da faixa
    @editable Subtitles : []subtitle_entry = array{}

radio_audio_manager := class(creative_device):

    @editable AudioEntries : []audio_entry = array{}
    @editable TriggerZone : mutator_zone_device = mutator_zone_device{}
    @editable HUDMessage : hud_message_device = hud_message_device{}
    
    @editable MinDelay : float = 1.0
    @editable MaxDelay : float = 5.0
    
    # 100 unidades = 1 metro
    @editable MaxRange : float = 1000.0 

    var IsSequencePlaying : logic = false

    OnBegin<override>()<suspends>:void=
        TriggerZone.AgentEntersEvent.Subscribe(OnAgentEnters)

    OnAgentEnters(Agent:agent):void=
        if (IsSequencePlaying?):
            return
            
        set IsSequencePlaying = true
        spawn{ PlayAudioSequence() }

    PlayAudioSequence()<suspends>:void=
        if (AudioEntries.Length = 0):
            return
        
        if (FirstAudio := AudioEntries[0]):
            PlaySingleAudio(FirstAudio)

        var RemainingIndices : []int = array{}
        for (I := 1 .. AudioEntries.Length - 1):
            set RemainingIndices = RemainingIndices + array{I}
        
        var ShuffledIndices : []int = ShuffleIndices(RemainingIndices)

        for (Index : ShuffledIndices):
            if (NextAudio := AudioEntries[Index]):
                Delay := GetRandomFloat(MinDelay, MaxDelay)
                Sleep(Delay)
                PlaySingleAudio(NextAudio)

    PlaySingleAudio(Entry:audio_entry)<suspends>:void=
        Entry.AudioSource.Play()
        
        var CurrentTime : float = 0.0
        
        for (Sub : Entry.Subtitles):
            
            WaitToStart := Sub.StartTime - CurrentTime
            if (WaitToStart > 0.0):
                Sleep(WaitToStart)
                set CurrentTime += WaitToStart
            
            ShowSubtitleToPlayersInRange(Sub, Entry.AudioSource)
            
            WaitToEnd := Sub.EndTime - CurrentTime
            if (WaitToEnd > 0.0):
                Sleep(WaitToEnd)
                set CurrentTime += WaitToEnd
            
            Players := GetPlayspace().GetPlayers()
            for (Player : Players):
                HUDMessage.Hide(Player)

        WaitForAudioFinish := Entry.AudioDuration - CurrentTime
        if (WaitForAudioFinish > 0.0):
            Sleep(WaitForAudioFinish)

    ShowSubtitleToPlayersInRange(Sub:subtitle_entry, Source:audio_player_device):void=
        HUDMessage.SetText(StringToMessage(Sub.Text))
        
        SourceTransform := Source.GetTransform()
        SourcePos := SourceTransform.Translation
        
        Players := GetPlayspace().GetPlayers()
        for (Player : Players, Char := Player.GetFortCharacter[]):
            CharPos := Char.GetTransform().Translation
            Dist := Distance(SourcePos, CharPos)
            
            if (Dist <= MaxRange):
                HUDMessage.Show(Player)

    ShuffleIndices(Input:[]int) : []int =
        var Result : []int = array{}
        var Temp : []int = Input
        
        loop:
            if (Temp.Length = 0):
                break
            
            RandIndex := GetRandomInt(0, Temp.Length - 1)
            
            if (Picked := Temp[RandIndex]):
                set Result = Result + array{Picked}
                
                var NewTemp : []int = array{}
                for (I := 0 .. Temp.Length - 1, I <> RandIndex, Val := Temp[I]):
                    set NewTemp = NewTemp + array{Val}
                set Temp = NewTemp
                
        return Result
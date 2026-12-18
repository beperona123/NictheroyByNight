using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Animation/PlayAnimation }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/SpatialMath }
using{/Verse.org/Assets}
using {UEFNAnimations.Intro}

intro_sequence_controller_device := class(creative_device):

    @editable RoundSettings : round_settings_device = round_settings_device{}
    @editable CinematicSequence : cinematic_sequence_device = cinematic_sequence_device{}
    @editable IntroPlayerRef : ?player_reference_device = false
    @editable IntroLocationHUD : ?hud_message_device = false
    @editable IntroPartnersHUD : ?hud_message_device = false
    @editable InitialTransform : transform = transform{} 


    @editable 
    SpawnPads : []player_spawner_device = array{}

    @editable 
    TargetProps : []creative_prop = array{}

    var FirstPlayer : ?agent = false
    var IsCutsceneActive : logic = false

    OnBegin<override>()<suspends>:void=
        RoundSettings.RoundBeginEvent.Subscribe(OnRoundBegin)
        CinematicSequence.StoppedEvent.Subscribe(OnCinematicEnded)
        GetPlayspace().PlayerAddedEvent().Subscribe(OnPlayerAdded)

    OnRoundBegin():void=
        set IsCutsceneActive = true
        Players := GetPlayspace().GetPlayers()
        
        if (Players.Length > 0, MainPlayer := Players[0]):
            set FirstPlayer = option{MainPlayer}
            
            for (Player : Players):
                if (Player <> MainPlayer):
                    SetupSpectator(Player)
            
            spawn{ StartSynchronizedIntro(MainPlayer) }


    TeleportSpawnPads():void=
        for (Index -> SpawnPad : SpawnPads):
            if (TargetProp := TargetProps[Index]):

                WorldUpVector : vector3 = vector3{X := 0.0, Y := 0.0, Z := 1.0}

                NovaRotacao := TargetProp.GetTransform().Rotation
                NovaPosicao := TargetProp.GetTransform().Translation + (WorldUpVector * 30.0)
                

                if (SpawnPad.TeleportTo[NovaPosicao, NovaRotacao]):
    StartSynchronizedIntro(MainPlayer : agent)<suspends>:void=
        if (PlayerRef := IntroPlayerRef?):
            PlayerRef.Register(MainPlayer)
            PlayerRef.Activate()

        # Aguarda as malhas cosméticas do jogador carregarem antes de ocultar o pawn
        Sleep(0.2)

        if (FortCharacter := MainPlayer.GetFortCharacter[]):
            FortCharacter.PutInStasis(stasis_args{AllowTurning := false, AllowFalling := false, AllowEmotes := false})
            # A intro é filmada onde o jogador principal está; OnCinematicEnded mostra todos de novo
            FortCharacter.Hide()
            TargetRotation := MakeRotationFromYawPitchRollDegrees(-89.999989, 0.0, 0.0)
            TargetPosition := vector3{X:= 0.0, Y:= 0.0, Z:= 0.0} 
            TryTeleportRecursive(FortCharacter, MainPlayer, TargetPosition, TargetRotation, 100)
                    

    SetupSpectator(Player : agent):void=
        if (FortCharacter := Player.GetFortCharacter[]):
            FortCharacter.PutInStasis(stasis_args{AllowTurning := false, AllowFalling := false, AllowEmotes := false})
            FortCharacter.Hide() 

    OnPlayerAdded(Player : agent):void=
        if (IsCutsceneActive?):
            SetupSpectator(Player)

    OnCinematicEnded():void=
        set IsCutsceneActive = false
        Players := GetPlayspace().GetPlayers()
        
        for (Index -> Player : Players):
            if (FortCharacter := Player.GetFortCharacter[]):
                FortCharacter.ReleaseFromStasis()
                FortCharacter.Show() 

             if (Spawner := SpawnPads[Index]):
                SpawnerTransform := Spawner.GetTransform()
                
                LocalUp := SpawnerTransform.Rotation.GetLocalUp()
                
                NovaPosicao := SpawnerTransform.Translation + (LocalUp * 100.0)
                NovaRotacao := SpawnerTransform.Rotation
                
                if (FortCharacter.TeleportTo[NovaPosicao, NovaRotacao]):


    ShowPartnersDelayed(Player : agent, PartnersHUD : hud_message_device)<suspends> : void =
        Sleep(5.5)
        PartnersHUD.Show(Player)

    TryTeleportRecursive(FortCharacter : fort_character, MainPlayer : agent, CurrentPos : vector3, TargetRot : rotation, TentativasRestantes : int)<suspends>:void=
        # Limite de segurança: evita crash do servidor se bater num teto
        if (TentativasRestantes <= 0):
            return 
        
        if (FortCharacter.TeleportTo[CurrentPos, TargetRot]):
            
            if (AnimController := FortCharacter.GetPlayAnimationController[]):
                CinematicSequence.Play()
                TeleportSpawnPads()
                if (LocHUD := IntroLocationHUD?):
                    LocHUD.Show(MainPlayer)
                if (PartnersHUD := IntroPartnersHUD?):
                    spawn{ ShowPartnersDelayed(MainPlayer, PartnersHUD) }
                
        else:
            NextPos := CurrentPos + vector3{X:= 0.0, Y:= 0.0, Z:= 5.0}
            
            
            TryTeleportRecursive(FortCharacter, MainPlayer, NextPos, TargetRot, TentativasRestantes - 1)
                    

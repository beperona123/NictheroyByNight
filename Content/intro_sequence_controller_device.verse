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
          #  Print("Jogador principal definido")
            set FirstPlayer = option{MainPlayer}
            
            # Coloca todos os outros como espectadores invisíveis
            for (Player : Players):
                if (Player <> MainPlayer):
                    SetupSpectator(Player)
            
            # Inicia o fluxo sincronizado para o jogador principal
            spawn{ StartSynchronizedIntro(MainPlayer) }


    # Função que move todos os spawn pads simultaneamente
    TeleportSpawnPads():void=
        # Itera sobre os Spawn Pads, pegando o Índice e o Dispositivo
        for (Index -> SpawnPad : SpawnPads):
            # Tenta pegar o Transform de destino correspondente ao índice atual
            if (TargetProp := TargetProps[Index]):

                WorldUpVector : vector3 = vector3{X := 0.0, Y := 0.0, Z := 1.0}

                NovaRotacao := TargetProp.GetTransform().Rotation
                NovaPosicao := TargetProp.GetTransform().Translation + (WorldUpVector * 30.0)
                

                # Executa o teleporte do dispositivo usando SpatialMath
                if (SpawnPad.TeleportTo[NovaPosicao, NovaRotacao]):
                   # Print("Spawn pad {Index} teleportado com sucesso.")
            else:
                Print("Aviso: Falta configurar o Transform de destino para o Spawn Pad {Index}.")

    StartSynchronizedIntro(MainPlayer : agent)<suspends>:void=
        if (PlayerRef := IntroPlayerRef?):
            PlayerRef.Register(MainPlayer)
            PlayerRef.Activate()

        # Aguarda brevemente para que as malhas cosméticas do jogador carreguem antes de ocultar o pawn
        Sleep(0.2)

        if (FortCharacter := MainPlayer.GetFortCharacter[]):
            FortCharacter.PutInStasis(stasis_args{AllowTurning := false, AllowFalling := false, AllowEmotes := false})
            # The intro is filmed where the main player stands; OnCinematicEnded shows everyone again.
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
                
                # Extrai a direção "Cima" (Up) relativa à rotação do Spawner
                LocalUp := SpawnerTransform.Rotation.GetLocalUp()
                
                # Multiplica o vetor Up por 100 e soma à posição original
                NovaPosicao := SpawnerTransform.Translation + (LocalUp * 100.0)
                NovaRotacao := SpawnerTransform.Rotation
                
                if (FortCharacter.TeleportTo[NovaPosicao, NovaRotacao]):
                   # Print("Jogador teleportado 100 unidades no Local Up do Spawner!")


    ShowPartnersDelayed(Player : agent, PartnersHUD : hud_message_device)<suspends> : void =
        Sleep(5.5)
        PartnersHUD.Show(Player)

    TryTeleportRecursive(FortCharacter : fort_character, MainPlayer : agent, CurrentPos : vector3, TargetRot : rotation, TentativasRestantes : int)<suspends>:void=
        # 1. Condição de Parada por Segurança (evita Crash do servidor se bater num teto)
        if (TentativasRestantes <= 0):
           # Print("ERRO CRÍTICO: Não achou espaço livre após muitas tentativas!")
            # Retorna para cancelar a execução
            return 
        
        # 2. Tenta o teleporte na posição atual
        if (FortCharacter.TeleportTo[CurrentPos, TargetRot]):
            #Print("Teleporte com sucesso no Z = {CurrentPos.Z}")
            
            if (AnimController := FortCharacter.GetPlayAnimationController[]):
                CinematicSequence.Play()
                TeleportSpawnPads()
                if (LocHUD := IntroLocationHUD?):
                    LocHUD.Show(MainPlayer)
                if (PartnersHUD := IntroPartnersHUD?):
                    spawn{ ShowPartnersDelayed(MainPlayer, PartnersHUD) }
                
        else:
            # 4. Falhou (Colisão). Soma +5 no eixo Z
            NextPos := CurrentPos + vector3{X:= 0.0, Y:= 0.0, Z:= 5.0}
            
            # Print("Tentativa falhou. Testando Z = {NextPos.Z}...")
            
            # 5. A MÁGICA RECURSIVA: Chama a própria função novamente com o novo Z
            # Remove 1 do contador de segurança
            TryTeleportRecursive(FortCharacter, MainPlayer, NextPos, TargetRot, TentativasRestantes - 1)
                    

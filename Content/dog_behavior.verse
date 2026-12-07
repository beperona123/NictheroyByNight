using { /Fortnite.com/AI }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/SpatialMath}
using { /Verse.org }


dog_behavior := class(npc_behavior):

  # Marcadores físicos no mapa para o cachorro saber para onde ir
    @editable
    StartPoint : SpatialMath.vector3 = SpatialMath.vector3{}

    @editable
    EndPoint : SpatialMath.vector3 = SpatialMath.vector3{}

    # O gatilho que vai assustar/chamar o cachorro para ele fugir
    @editable
    EscapeTrigger : trigger_device = trigger_device{}


    @editable
    DogBarkAudio : audio_player_device = audio_player_device{}


    var StoredActionsComp : ?npc_actions_component = false

    var StoredSidekickComp : ?npc_sidekick_component = false

    var StoredAwarenessComp : ?npc_awareness_component = false

    var Escaping :logic = false

    OnBegin<override>()<suspends> : void =
        if:
            Agent := GetAgent[]
            Char := Agent.GetFortCharacter[]
            Nav := Char.GetNavigatable[]
            Entity:= GetEntity[]
            SidekickComp := Entity.GetComponent[npc_sidekick_component]
            ActionsComp := Entity.GetComponent[npc_actions_component]
            AwarenessComp := Entity.GetComponent[npc_awareness_component] 
        then:
            #Print("Dog Behavior: Iniciando comportamento do cachorro...")
            set StoredActionsComp = option{ActionsComp}
            set StoredSidekickComp = option{SidekickComp}
            set StoredAwarenessComp = option{AwarenessComp}

            SidekickComp.StopPlayReactionEvent.Subscribe(StopBarkingAudio)
            
            ConvertedStartpoint : vector3 = FromVector3(StartPoint)
            MoveToPoint(ConvertedStartpoint, Char)
            RandomStartBarkingTime := GetRandomFloat(0.5, 1.0)
            Sleep(RandomStartBarkingTime)
            spawn{WaitForEscape(Nav, Char)}
            spawn{BarkingLoop(SidekickComp)}
   


    MoveToPoint(Point : vector3, Char : fort_character)<suspends> : void =
        if(ActionsComp := StoredActionsComp?):
            NavTarget:= MakeNavigationTarget(Point)
            NavResult:= ActionsComp.NavigateTo(NavTarget, ?MovementType :=movement_type.Running)
            #if (SuccessResult := NavResult.GetSuccess[]):
                
                # Now you can safely compare the unwrapped success value
                #if (SuccessResult = navigation_action_success_type.Reached):
                #    Print("Dog Behavior: Chegou no ponto com sucesso!")
               # else:
               #     Print("Dog Behavior: Navegação parcial concluída")
                    
           # else if (ErrorResult := NavResult.GetError[]):
                #if(Char.TeleportTo[Point, Char.GetTransform().Rotation]):
                    Print("Dog Behavior: Teleportando o cachorro para o ponto final devido a falha na navegação.")
              #  else:
                    Print("Dog Behavior: Falha ao teleportar o cachorro para o ponto final.")
              #  Print("Dog Behavior: Falha ao chegar no ponto. Erro da navegação")


    StopBarkingAudio(Reaction : sidekick_reaction) : void =
        DogBarkAudio.Stop()
       # Print("Dog Behavior: Parando o áudio de latido do cachorro.")


    # Função que faz o cachorro latir com intervalos aleatórios
    BarkingLoop(SidekickComp : npc_sidekick_component)<suspends> : void =
        loop:
            if(Escaping = true):
               # Print("Dog Behavior: Cachorro está fugindo, interrompendo o loop de latidos.")
                return

            RandomEmoteIndex := GetRandomInt(0, 2)

            Emote := case (RandomEmoteIndex):
                0 => sidekick_reaction.Angry
                1 => sidekick_reaction.Worried
                2 => sidekick_reaction.Attack
                _ => sidekick_reaction.Angry

            if (SidekickComp.PlayReaction[Emote]):
                DogBarkAudio.Play()
               # Print("Cachorro executando emote!")
            # Espera um tempo aleatório entre 2.0 e 4.5 segundos para parecer orgânico
            RandomIdleTime := GetRandomFloat(4.0, 7.0)

            Sleep(RandomIdleTime)

    # Função que aguarda o susto e faz o cachorro fugir
    Escape(Nav : navigatable, Char : fort_character)<suspends> : void =
        # Fica travado aqui (dormindo) até o trigger de fuga ser acionado
        set Escaping = true

        # 3. O trigger foi acionado! O bloco `race` acima cancela o BarkingLoop NA HORA.
        # O cachorro corre para o ponto final.

        ConvertedEndpoint : vector3 = FromVector3(EndPoint)
        MoveToPoint(ConvertedEndpoint, Char)

        # 4. Chegou no final. Vamos sumir com ele silenciosamente.
        # Jogar o NPC para debaixo do mapa é a forma mais limpa de despawnar sem tocar áudio de morte.
        Upward: vector3 = vector3{
            X := 0.0,
            Y := 0.0,
            Z := 10000.0
        }

        DogTransform : transform = Char.GetTransform()

        CurrentDogPose : vector3 = DogTransform.Translation

        CurrentDogRotation : rotation = DogTransform.Rotation

        DespawnPos : vector3 = CurrentDogPose - Upward
        
        if (Char.TeleportTo[DespawnPos, CurrentDogRotation]):
            # Aplicamos um dano massivo lá embaixo só para limpar a memória do spawner
            Char.Damage(10000.0)

    WaitForEscape(Nav : navigatable, Char : fort_character)<suspends> : void =
        RandomEscapeTime := GetRandomFloat(5.0, 6.0)
        Sleep(RandomEscapeTime)
        Escape(Nav, Char)


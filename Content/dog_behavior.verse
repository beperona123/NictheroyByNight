using { /Fortnite.com/AI }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /UnrealEngine.com/Temporary/SpatialMath}
using { /Verse.org }


dog_behavior := class(npc_behavior):

    @editable
    StartPoint : SpatialMath.vector3 = SpatialMath.vector3{}

    @editable
    EndPoint : SpatialMath.vector3 = SpatialMath.vector3{}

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


    StopBarkingAudio(Reaction : sidekick_reaction) : void =
        DogBarkAudio.Stop()


    BarkingLoop(SidekickComp : npc_sidekick_component)<suspends> : void =
        loop:
            if(Escaping = true):
                return

            RandomEmoteIndex := GetRandomInt(0, 2)

            Emote := case (RandomEmoteIndex):
                0 => sidekick_reaction.Angry
                1 => sidekick_reaction.Worried
                2 => sidekick_reaction.Attack
                _ => sidekick_reaction.Angry

            if (SidekickComp.PlayReaction[Emote]):
                DogBarkAudio.Play()
            RandomIdleTime := GetRandomFloat(4.0, 7.0)

            Sleep(RandomIdleTime)

    Escape(Nav : navigatable, Char : fort_character)<suspends> : void =
        set Escaping = true

        # race cancela o BarkingLoop na hora

        ConvertedEndpoint : vector3 = FromVector3(EndPoint)
        MoveToPoint(ConvertedEndpoint, Char)

        # Despawn sem áudio de morte: manda o NPC para baixo do mapa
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
            # Dano massivo embaixo do mapa só para liberar o spawner
            Char.Damage(10000.0)

    WaitForEscape(Nav : navigatable, Char : fort_character)<suspends> : void =
        RandomEscapeTime := GetRandomFloat(5.0, 6.0)
        Sleep(RandomEscapeTime)
        Escape(Nav, Char)


using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Playspaces }
using { /Verse.org/Simulation }
using { /Verse.org/Simulation/Tags }
using { /Verse.org/SceneGraph }
using { /Verse.org/SpatialMath }
using { /Verse.org/SceneGraph/KeyframedMovement }
using { UserInterfaces.IntroUI }

cinematic_message_tag := class(tag){}

AgentToMessage<localizes>(Agent:agent):message = "{Agent}"

chat_message_data := class<concrete>:
    @editable
    Trigger : trigger_device = trigger_device{}
    @editable
    ChatUser : string = "Nome"
    @editable
    ChatMessage : string = "Mensagem"
    @editable
    ChatTime : string = "12:00"
    @editable
    IsPlayerMessage : logic = false

message_handler := class:
    Data : chat_message_data
    Manager : cinematic_message_manager

    OnTriggered(MaybeAgent : ?agent) : void =
        Manager.UpdateWidgetText(Data)

cinematic_message_manager := class(creative_device):

    @editable
    Messages : []chat_message_data = array{}
    @editable
    FadeInTrigger : trigger_device = trigger_device{}
    @editable
    FadeOutTrigger : trigger_device = trigger_device{}
    @editable
    StartWidgetAnimationTrigger : trigger_device = trigger_device{}

    var MaybeWidget : ?WB_CinematicTextMessage_entity = false

    OnBegin<override>()<suspends> : void =
        InitWidget()
        FadeInTrigger.TriggeredEvent.Subscribe(OnFadeIn)
        FadeOutTrigger.TriggeredEvent.Subscribe(OnFadeOut)
        StartWidgetAnimationTrigger.TriggeredEvent.Subscribe(OnStartWidgetAnimation)
        
        for (MessageData : Messages):
            Handler := message_handler{Data := MessageData, Manager := Self}
            MessageData.Trigger.TriggeredEvent.Subscribe(Handler.OnTriggered)

    InitWidget() : void =
        if (SimEnt := Self.GetSimulationEntity[]):
            for (FoundWidget : SimEnt.FindDescendantEntities(WB_CinematicTextMessage_entity)):
                set MaybeWidget = option{FoundWidget}
                Print("[CinematicMessageManager] WB_CinematicTextMessage_entity found and bound.")
            if (not MaybeWidget?):
                Print("[CinematicMessageManager] Warning: WB_CinematicTextMessage_entity not found in SceneGraph.")

    UpdateWidgetText(Data : chat_message_data) : void =
        if (Widget := MaybeWidget?):
            if (Data.IsPlayerMessage = true):
                Players := GetPlayspace().GetPlayers()
                if (Player := Players[0], PlayerAgent := agent[Player]):
                    set Widget.chatUser = AgentToMessage(PlayerAgent)
                else:
                    set Widget.chatUser = StringToMessage(Data.ChatUser)
            else:
                set Widget.chatUser = StringToMessage(Data.ChatUser)

            set Widget.chatMessage = StringToMessage(Data.ChatMessage)
            set Widget.chatTime = StringToMessage(Data.ChatTime)

    OnFadeIn(MaybeAgent : ?agent) : void =
        if (Widget := MaybeWidget?):
            set Widget.disabled = false
            set Widget.show = 1
            set Widget.hide = 0

    OnFadeOut(MaybeAgent : ?agent) : void =
        if (Widget := MaybeWidget?):
            set Widget.hide = 1
            set Widget.show = 0

    DisableWidget() : void =
        if (Widget := MaybeWidget?):
            set Widget.disabled = true

    EnableWidget() : void =
        if (Widget := MaybeWidget?):
            set Widget.disabled = false

    OnStartWidgetAnimation(MaybeAgent : ?agent):void=
        if (Widget := MaybeWidget?):
            spawn{ PlayWidgetAnimation(Widget) }

    # Function mapping Sequencer track data to Verse
    PlayWidgetAnimation(TaggedEntity : entity)<suspends> : void =
        if :
            MovementComponent := TaggedEntity.GetComponent[keyframed_movement_component]
            TransformComponent := TaggedEntity.GetComponent[transform_component]
        then:
            KeyframesToPlay : []keyframed_movement_delta = array:
                keyframed_movement_delta:
                    Transform := transform:
                        Translation := vector3{Left := 0.0000, Up := 0.0000, Forward := 0.0000}
                        Rotation := IdentityRotation()
                        Scale := vector3{Left := 0.0000, Up := 0.0000, Forward := 0.0000}
                    Duration := 6.0000
                    Easing := linear_easing_function{}
                keyframed_movement_delta:
                    Transform := transform:
                        Translation := vector3{Left := -13.8750, Up := 117.6401, Forward := -17.2734}
                        Rotation := IdentityRotation()
                        Scale := vector3{Left := 0.0000, Up := 0.0000, Forward := 0.0000}
                    Duration := 1.0000
                    Easing := linear_easing_function{}
                keyframed_movement_delta:
                    Transform := transform:
                        Translation := vector3{Left := -267.5781, Up := 0.0000, Forward := -315.1602}
                        Rotation := IdentityRotation()
                        Scale := vector3{Left := 0.0000, Up := 0.0000, Forward := 0.0000}
                    Duration := 4.1333
                    Easing := linear_easing_function{}
                keyframed_movement_delta:
                    Transform := transform:
                        Translation := vector3{Left := -77.3906, Up := -117.6401, Forward := -84.7969}
                        Rotation := IdentityRotation()
                        Scale := vector3{Left := 0.0000, Up := 0.0000, Forward := 0.0000}
                    Duration := 0.8667
                    Easing := linear_easing_function{}
                keyframed_movement_delta:
                    Transform := transform:
                        Translation := vector3{Left := -248.6094, Up := -27.1378, Forward := -237.4219}
                        Rotation := MakeRotationFromYawPitchRollDegrees(9.659729, -1.619629, 0.0)
                        Scale := vector3{Left := 0.0000, Up := 0.0000, Forward := 0.0000}
                    Duration := 1.9333
                    Easing := linear_easing_function{}
                keyframed_movement_delta:
                    Transform := transform:
                        Translation := vector3{Left := -1031.5625, Up := -12.0586, Forward := -354.9609}
                        Rotation := MakeRotationFromYawPitchRollDegrees(-148.789083, 4.055195, 0.0)
                        Scale := vector3{Left := 0.0000, Up := 0.0000, Forward := 0.0000}
                    Duration := 1.9000
                    Easing := linear_easing_function{}
                keyframed_movement_delta:
                    Transform := transform:
                        Translation := vector3{Left := 0.0000, Up := 156.8365, Forward := -201.4414}
                        Rotation := IdentityRotation()
                        Scale := vector3{Left := 0.0000, Up := 0.0000, Forward := 0.0000}
                    Duration := 1.1667
                    Easing := linear_easing_function{}
                keyframed_movement_delta:
                    Transform := transform:
                        Translation := vector3{Left := 235.9688, Up := -102.2590, Forward := -326.8789}
                        Rotation := IdentityRotation()
                        Scale := vector3{Left := -6.5690, Up := -6.5690, Forward := -6.5690}
                    Duration := 1.9333
                    Easing := linear_easing_function{}
                keyframed_movement_delta:
                    Transform := transform:
                        Translation := vector3{Left := 57.9844, Up := -68.7604, Forward := -219.2773}
                        Rotation := IdentityRotation()
                        Scale := vector3{Left := -4.3363, Up := -4.3363, Forward := -4.3363}
                    Duration := 1.3000
                    Easing := linear_easing_function{}
                keyframed_movement_delta:
                    Transform := transform:
                        Translation := vector3{Left := 0.0000, Up := 0.0000, Forward := 0.0000}
                        Rotation := IdentityRotation()
                        Scale := vector3{Left := 0.0000, Up := 0.0000, Forward := 0.0000}
                    Duration := 1.4000
                    Easing := linear_easing_function{}
                keyframed_movement_delta:
                    Transform := transform:
                        Translation := vector3{Left := 0.0000, Up := -24.1241, Forward := 0.0000}
                        Rotation := IdentityRotation()
                        Scale := vector3{Left := 0.0000, Up := 0.0000, Forward := 0.0000}
                    Duration := 0.9667
                    Easing := linear_easing_function{}

            MovementComponent.SetKeyframes(KeyframesToPlay, oneshot_keyframed_movement_playback_mode{})
            MovementComponent.Play()

            for (Index -> Keyframe : KeyframesToPlay):
                Dur := Keyframe.Duration
                Sleep(Dur)
        else:
            Print("[CinematicMessageManager] ERRO: Entidade não possui keyframed_movement_component ou transform_component.")

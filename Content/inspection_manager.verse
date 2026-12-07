using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/UI }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Fortnite.com/Characters }
 
inspectItem := class(creative_device, modal_ui_closer):
 
    @editable Inspect_Button : button_device = button_device{}
    @editable Inspect_Prop : creative_prop = creative_prop{}
 
    @editable Key_Prop : creative_prop = creative_prop{}
    @editable Key_granter : item_granter_device = item_granter_device{}

    @editable ItemName : string = ""
    @editable CollectTrigger : trigger_device = trigger_device{}

    @editable IsCollectable : logic = false;

    # Shared modal UI coordinator: hides HUD/inputs while inspecting, blocks other modal UIs
    @editable Coordinator : ?modal_ui_coordinator = false

    var Collected : logic = false;
    var MaybeCurrentUI : ?canvas = false
    var keyGrabbed : logic = false

    # The prop is a single physical object, so only one player inspects it at a time
    # (the world button is disabled while in use). Tracks who that player is.
    var CurrentPlayer : ?player = false

    InspectStringToMessage<localizes>(value:string) : message = "{value}"

    OnBegin<override>()<suspends>:void=
        Inspect_Button.InteractedWithEvent.Subscribe(InspectProp)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerRemoved)
        if:
            FortChar := GetPlayspace().GetPlayers()[0].GetFortCharacter[]
        then:
            FortChar.Hide()

    InspectProp(Agent : agent):void=
        if:
            Player := player[Agent]
            PlayerUI := GetPlayerUI[Player]
        then:
            # Refuse to open while this player already has another modal UI open.
            CanOpen := BeginModalFor(Player)
            if (CanOpen?):
                Inspect_Button.Disable()
                set CurrentPlayer = option{Player}
                BuildUI(Player, PlayerUI)

    BeginModalFor(Player : player):logic=
        if (C := Coordinator?):
            return C.TryBeginModal(Player, Self)
        return true

    EndModalFor(Player : player):void=
        if (C := Coordinator?):
            C.EndModal(Player)

    # Forced close (jumpscare / game over): same path as the close button.
    ForceCloseModal<override>(Player : player):void=
        if (User := CurrentPlayer?, User = Player):
            CloseInspectFor(Player)

    # Removes the inspect UI, restores the player's HUD/inputs and frees the device.
    CloseInspectFor(Player : player):void=
        if (PlayerUI := GetPlayerUI[Player], CurrentUI := MaybeCurrentUI?):
            PlayerUI.RemoveWidget(CurrentUI)
        set MaybeCurrentUI = false
        set CurrentPlayer = false
        EndModalFor(Player)
        if(Collected = false):
            spawn{EnableButtonDelayed()}

    # The UI vanishes with the player; just free the device for everyone else.
    OnPlayerRemoved(LeavingPlayer : player):void=
        if (User := CurrentPlayer?, User = LeavingPlayer):
            set MaybeCurrentUI = false
            set CurrentPlayer = false
            if(Collected = false):
                Inspect_Button.Enable()

    BuildUI(Player: player, PlayerUI : player_ui):void =
        InspectUI := CreateUI_Inspect()
        PlayerUI.AddWidget(InspectUI, player_ui_slot{ZOrder := 1, InputMode := ui_input_mode.All})
        set MaybeCurrentUI = option{InspectUI}
        if(IsCollectable = true):
            ShowKeyUI(Player)
    
    CreateUI_Inspect():canvas=
        Button_RotateLeft : button_loud = button_loud{DefaultText := StringToMessage("<-")}
        Button_RotateRight : button_loud = button_loud{DefaultText := StringToMessage("->")}
        Button_Close : button_loud = button_loud{DefaultText := StringToMessage("Exit")}
 
        Button_RotateLeft.OnClick().Subscribe(OnPress_RotateLeft)
        Button_RotateRight.OnClick().Subscribe(OnPress_RotateRight)
        Button_Close.OnClick().Subscribe(OnPress_Button_Close)
        
        Canvas_UI : canvas = canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X := 0.1, Y := 0.50}, Maximum := vector2{X := 0.2, Y := 0.60}}
                    Offsets := margin{Top := 0.0, Left := 0.0, Right := 0.0, Bottom := 0.0}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    SizeToContent := true
                    Widget := Button_RotateLeft 
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X := 0.8, Y := 0.50}, Maximum := vector2{X := 0.9, Y := 0.60}}
                    Offsets := margin{Top := 0.0, Left := 0.0, Right := 0.0, Bottom := 0.0}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    SizeToContent := true
                    Widget := Button_RotateRight      
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X := 0.49, Y := 0.05}, Maximum := vector2{X := 0.69, Y := 0.05}}
                    Offsets := margin{Top := 0.0, Left := 0.0, Right := 0.0, Bottom := 0.0}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    SizeToContent := true
                    Widget := Button_Close          
        return Canvas_UI
 
    CreateUI_Key():canvas=
        Button_RotateLeft : button_loud = button_loud{DefaultText := StringToMessage("<-")}
        Button_RotateRight : button_loud = button_loud{DefaultText := StringToMessage("->")}
        Button_Close : button_loud = button_loud{DefaultText := StringToMessage("Exit")}
        Button_KeyGrab : button_loud = button_loud{DefaultText := StringToMessage("Grab {ItemName}")}
 
        Button_RotateLeft.OnClick().Subscribe(OnPress_RotateLeft)
        Button_RotateRight.OnClick().Subscribe(OnPress_RotateRight)
        Button_Close.OnClick().Subscribe(OnPress_Button_Close)
        Button_KeyGrab.OnClick().Subscribe(GrabKey)
 
        Canvas_UI : canvas = canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X := 0.1, Y := 0.50}, Maximum := vector2{X := 0.2, Y := 0.60}}
                    Offsets := margin{Top := 0.0, Left := 0.0, Right := 0.0, Bottom := 0.0}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    SizeToContent := true
                    Widget := Button_RotateLeft 
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X := 0.8, Y := 0.50}, Maximum := vector2{X := 0.9, Y := 0.60}}
                    Offsets := margin{Top := 0.0, Left := 0.0, Right := 0.0, Bottom := 0.0}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    SizeToContent := true
                    Widget := Button_RotateRight      
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X := 0.49, Y := 0.05}, Maximum := vector2{X := 0.69, Y := 0.05}}
                    Offsets := margin{Top := 0.0, Left := 0.0, Right := 0.0, Bottom := 0.0}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    SizeToContent := true
                    Widget := Button_Close 
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X := 0.45, Y := 0.80}, Maximum := vector2{X := 0.55, Y := 0.90}}
                    Offsets := margin{Top := 0.0, Left := 0.0, Right := 0.0, Bottom := 0.0}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    SizeToContent := true
                    Widget := Button_KeyGrab
        return Canvas_UI
    
    OnPress_RotateLeft(Message : widget_message):void=
        spawn:
            RotateProp_Yaw_90(-1.0)
 
    OnPress_RotateRight(Message : widget_message):void=
        spawn:
            RotateProp_Yaw_90(1.0)
 
    RotateProp_Yaw_90(Change : float)<suspends>:void=
        Transfrom_Prop := Inspect_Prop.GetTransform()
        Translation_Prop := Transfrom_Prop.Translation
        Rotation_Prop := Transfrom_Prop.Rotation
        NewRotation := Rotation_Prop.ApplyYaw(PiFloat/2.0 * Change)
        Inspect_Prop.MoveTo(Translation_Prop, NewRotation, 0.2)
    
    OnPress_Button_Close(Message : widget_message):void=
       # Print("Closing Inspect UI")
        CloseInspectFor(Message.Player)


    EnableButtonDelayed()<suspends>:void=
        Sleep(0.5) # Pequena pausa para limpar o input da UI
        Inspect_Button.Enable()
                
 
    GrabKey(Message : widget_message):void=
       # Print("Item collected via inspect UI")
        set keyGrabbed = true
        Key_Prop.Dispose()
        CollectTrigger.Trigger(Message.Player)
        set Collected = true
        # Single close path (previously removed the widget twice).
        CloseInspectFor(Message.Player)

    ShowKeyUI(Player : player):void=
        if:
            PlayerUI := GetPlayerUI[Player]
            CurrentUI := MaybeCurrentUI?
        then:
            PlayerUI.RemoveWidget(CurrentUI)
            KeyUI := CreateUI_Key()
            PlayerUI.AddWidget(KeyUI, player_ui_slot{ZOrder := 1, InputMode := ui_input_mode.All})
            set MaybeCurrentUI = option{KeyUI}
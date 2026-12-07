# -------------------------------------------------------------------------------------------------
# Project: Nitcheroy By Night (Fortnite / UEFN)
# Script: safe_dial_lock_device.verse
# Description: Combination safe UI. One column per digit of Combination, each with up/down arrows
#              (9 wraps to 0 and 0 wraps to 9). Unlocks as soon as the dials match: closes every open
#              dial UI, optionally disables the activation button and fires SuccessTriggers.
#              Per-player sessions, cleaned up on close and on disconnect.
# -------------------------------------------------------------------------------------------------

using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /Verse.org/Simulation }
using { /Verse.org/Colors }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }

safe_dial_digit_handler := class:
    Session : safe_dial_session
    Index : int
    Delta : int

    OnClick(Message : widget_message):void=
        Session.StepDigit(Index, Delta)

safe_dial_session := class:
    Device : safe_dial_lock_device
    Player : player

    var Digits : []int = array{}
    var DigitTexts : []text_block = array{}
    var RootCanvas : ?canvas = false

    SafeText<localizes>(Text : string) : message = "{Text}"

    Open():void=
        if (PlayerUI := GetPlayerUI[Player]):
            if (OldCanvas := RootCanvas?):
                PlayerUI.RemoveWidget(OldCanvas)
            set Digits = for (Char : Device.Combination) { 0 }
            set DigitTexts = array{}
            NewCanvas := BuildCanvas()
            PlayerUI.AddWidget(NewCanvas, player_ui_slot{ZOrder := 1, InputMode := ui_input_mode.All})
            set RootCanvas = option{NewCanvas}

    Close():void=
        if (PlayerUI := GetPlayerUI[Player], OldCanvas := RootCanvas?):
            PlayerUI.RemoveWidget(OldCanvas)
        set RootCanvas = false
        set DigitTexts = array{}

    StepDigit(Index : int, Delta : int):void=
        if (Current := Digits[Index]):
            var NewValue : int = Current + Delta
            if (NewValue > 9):
                set NewValue = 0
            else if (NewValue < 0):
                set NewValue = 9
            if (set Digits[Index] = NewValue) {}
            if (DigitText := DigitTexts[Index]):
                DigitText.SetText(SafeText("{NewValue}"))
            Code := GetCode()
            if (Code = Device.Combination):
                Device.OnSolved(Player)

    GetCode():string=
        var Code : string = ""
        for (Digit : Digits):
            set Code += "{Digit}"
        return Code

    OnCloseClicked(Message : widget_message):void=
        Device.CloseFor(Player)

    BuildDigitColumn(Index : int):stack_box=
        UpButton := button_regular{DefaultText := SafeText("▲")}
        UpButton.OnClick().Subscribe(safe_dial_digit_handler{Session := Self, Index := Index, Delta := 1}.OnClick)
        DownButton := button_regular{DefaultText := SafeText("▼")}
        DownButton.OnClick().Subscribe(safe_dial_digit_handler{Session := Self, Index := Index, Delta := -1}.OnClick)

        DigitText := text_block:
            DefaultText := SafeText("0")
            DefaultTextColor := MakeColorFromHex("#d4af37")
            DefaultTextSize := 56.0
            DefaultJustification := text_justification.Center
        set DigitTexts += array{DigitText}

        return stack_box:
            Orientation := orientation.Vertical
            Slots := array:
                stack_box_slot{Widget := UpButton, HorizontalAlignment := horizontal_alignment.Center}
                stack_box_slot:
                    Widget := DigitText
                    HorizontalAlignment := horizontal_alignment.Center
                    Padding := margin{Top := 14.0, Bottom := 14.0}
                stack_box_slot{Widget := DownButton, HorizontalAlignment := horizontal_alignment.Center}

    BuildCanvas():canvas=
        DialSlots := for (Index -> Char : Device.Combination):
            stack_box_slot:
                Widget := BuildDigitColumn(Index)
                Padding := margin{Left := 18.0, Right := 18.0}

        DialRow := stack_box:
            Orientation := orientation.Horizontal
            Slots := DialSlots

        CloseButton := button_loud{DefaultText := SafeText("Exit")}
        CloseButton.OnClick().Subscribe(OnCloseClicked)

        PanelContent := stack_box:
            Orientation := orientation.Vertical
            Slots := array:
                stack_box_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    Padding := margin{Bottom := 24.0}
                    Widget := text_block:
                        DefaultText := SafeText(Device.Title)
                        DefaultTextColor := MakeColorFromHex("#e63946")
                        DefaultTextSize := 30.0
                        DefaultJustification := text_justification.Center
                stack_box_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    Widget := DialRow
                stack_box_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    Padding := margin{Top := 24.0, Bottom := 18.0}
                    Widget := text_block:
                        DefaultText := SafeText(Device.Hint)
                        DefaultTextColor := MakeColorFromHex("#8a8a93")
                        DefaultTextSize := 16.0
                        DefaultJustification := text_justification.Center
                stack_box_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    Widget := CloseButton

        Panel := overlay:
            Slots := array:
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Fill
                    Widget := color_block{DefaultColor := MakeColorFromHex("#120b10"), DefaultOpacity := 0.95}
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Padding := margin{Left := 48.0, Right := 48.0, Top := 36.0, Bottom := 36.0}
                    Widget := PanelContent

        return canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 1.0, Y := 1.0}}
                    Offsets := margin{Left := 0.0, Top := 0.0, Right := 0.0, Bottom := 0.0}
                    Widget := color_block{DefaultColor := MakeColorFromHex("#050508"), DefaultOpacity := 0.85}
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.5}, Maximum := vector2{X := 0.5, Y := 0.5}}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    SizeToContent := true
                    Widget := Panel

safe_dial_lock_device := class(creative_device, modal_ui_closer):

    @editable
    ActivationButton : button_device = button_device{}

    # Digits only; its length sets how many dials the UI shows.
    @editable
    Combination : string = "1845"

    @editable
    Title : string = "Nocturne's Safe"

    @editable
    Hint : string = "Use the arrows to set the combination."

    @editable
    Coordinator : ?modal_ui_coordinator = false

    @editable
    DisableButtonOnSuccess : logic = true

    @editable
    SuccessTriggers : []trigger_device = array{}

    var Sessions : [player]safe_dial_session = map{}
    var IsUnlocked : logic = false

    OnBegin<override>()<suspends>:void=
        ActivationButton.InteractedWithEvent.Subscribe(OnInteracted)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerRemoved)

    OnInteracted(Agent : agent):void=
        if (IsUnlocked?):
            return
        if (Player := player[Agent], not Sessions[Player]):
            CanOpen := BeginModalFor(Player)
            if (CanOpen?):
                Session := safe_dial_session{Device := Self, Player := Player}
                if (set Sessions[Player] = Session):
                    Session.Open()
                else:
                    EndModalFor(Player)

    CloseFor(Player : player):void=
        if (Session := Sessions[Player]):
            Session.Close()
            RemoveSession(Player)
            EndModalFor(Player)

    OnSolved(Solver : player):void=
        if (IsUnlocked?):
            return
        set IsUnlocked = true
        OpenSessions := Sessions
        for (Player -> Session : OpenSessions):
            CloseFor(Player)
        if (DisableButtonOnSuccess?):
            ActivationButton.Disable()
        for (SuccessTrigger : SuccessTriggers):
            SuccessTrigger.Trigger(Solver)

    OnPlayerRemoved(LeavingPlayer : player):void=
        RemoveSession(LeavingPlayer)

    RemoveSession(Player : player):void=
        var Remaining : [player]safe_dial_session = map{}
        for (Key -> Value : Sessions, Key <> Player):
            if (set Remaining[Key] = Value) {}
        set Sessions = Remaining

    BeginModalFor(Player : player):logic=
        if (C := Coordinator?):
            return C.TryBeginModal(Player, Self)
        return true

    EndModalFor(Player : player):void=
        if (C := Coordinator?):
            C.EndModal(Player)

    # Forced close (jumpscare / game over).
    ForceCloseModal<override>(Player : player):void=
        CloseFor(Player)

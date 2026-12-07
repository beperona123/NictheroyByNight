# -------------------------------------------------------------------------------------------------
# Project: Nitcheroy By Night (Fortnite / UEFN)
# Script: security_terminal_device.verse
# Description: Immersive gothic vampire computer / security terminal puzzle device.
#              Renders a procedural fullscreen desktop OS and interactive security terminal
#              window with on-screen virtual keyboard (letters, numbers, space, backspace, clear),
#              multiplayer session isolation, username & password verification, 5-second failure
#              cooldown, and automatic cinematic sequence playback upon successful authentication.
# -------------------------------------------------------------------------------------------------

using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Fortnite.com/UI }
using { /Verse.org/Colors }
using { /Verse.org/Assets }
using { /Verse.org/Input }
using { /Verse.org/Input/UI }
using { /Fortnite.com/Input/Character } # Importante para ler Interagir, Pular, Recarregar
using { UserInterfaces.SecuritySystemUI }

terminal_input_field := enum:
    None
    User
    Password

# Receives the character associated with a virtual keyboard button.
terminal_key_button_handler := class:
    Character : string
    Session : security_terminal_session

    HandleClickCall() : void =
        Session.OnKeyPressed(Character)

# Visual feedback controller for styled buttons: handles Idle, Highlight and Pressed states.
terminal_button_visual_state := class:
    Widget : button
    Background : color_block
    Label : text_block
    Border : ?color_block = false

    var NormalBgColor : color = MakeColorFromHex("#000000")
    var NormalTextColor : color = MakeColorFromHex("#ffffff")
    HighlightBgColor : color
    HighlightTextColor : color
    PressedBgColor : color
    PressedTextColor : color

    # Corrigido o tipo da função de callback
    OnClickCallback : type { _():void }

    var IsHighlighted : logic = false
    var IsManuallyHighlighted : logic = false
    var IsPressing : logic = false
    var PressCount : int = 0

    OnNativeHighlight(Msg : widget_message) : void =
        set IsHighlighted = true
        if (not IsPressing?):
            ApplyHighlight()

    OnNativeUnhighlight(Msg : widget_message) : void =
        set IsHighlighted = false
        if (not IsPressing? and not IsManuallyHighlighted?):
            ApplyIdle()

    OnNativeClick(Msg : widget_message) : void =
        ExecuteClick()

    ExecuteClick() : void =
        spawn{ PlayPress() }
        OnClickCallback()
        
    SetManualHighlight(Highlighted : logic) : void =
        set IsManuallyHighlighted = Highlighted
        if (Highlighted?):
            ApplyHighlight()
        else:
            if (not IsHighlighted?):
                ApplyIdle()

    SetNormalColors(Bg : color, Txt : color) : void =
        set NormalBgColor = Bg
        set NormalTextColor = Txt
        if (not IsHighlighted? and not IsManuallyHighlighted?):
            ApplyIdle()

    PlayPress()<suspends> : void =
        set IsPressing = true
        set PressCount += 1
        CurrentPress := PressCount
        ApplyPressed()
        Sleep(0.18)
        if (CurrentPress = PressCount):
            set IsPressing = false
            if (IsHighlighted? or IsManuallyHighlighted?):
                ApplyHighlight()
            else:
                ApplyIdle()

    ApplyIdle() : void =
        Background.SetColor(NormalBgColor)
        Label.SetTextColor(NormalTextColor)
        if (B := Border?):
            B.SetColor(NormalBgColor)

    ApplyHighlight() : void =
        Background.SetColor(HighlightBgColor)
        Label.SetTextColor(HighlightTextColor)
        if (B := Border?):
            # A cor da borda quando selecionada pelo controle ou mouse
            B.SetColor(MakeColorFromHex("#ff4d6d"))

    ApplyPressed() : void =
        Background.SetColor(PressedBgColor)
        Label.SetTextColor(PressedTextColor)
        if (B := Border?):
            B.SetColor(PressedBgColor)


security_terminal_device := class(creative_device, modal_ui_closer):

    @editable ActivationButton : button_device = button_device{}
    @editable SequenceDevice : cinematic_sequence_device = cinematic_sequence_device{}
    @editable ExpectedUser : string = "ADMIN"
    @editable ExpectedPassword : string = "666"
    @editable TerminalTitle : string = "BLOOD SEX SECURITY SYSTEM"
    @editable TerminalSubtitle : string = "RESTRICTED ACCESS"
    @editable MaskPassword : logic = true
    @editable ErrorDisplaySeconds : float = 5.0
    @editable Coordinator : ?modal_ui_coordinator = false
    @editable WindowScale : float = 1.3
    @editable MinimumSequencePlaybackSeconds : float = 0.0
    @editable ShowCameraOverlay : logic = true

    DesktopTexture : texture = T_SecurityDesktop
    CameraOverlayTexture : texture = T_SecurityCamOverlay

    var CameraOverlays : [player]canvas = map{}
    var ActiveSessions : [player]security_terminal_session = map{}
    var IsTerminalInUse : logic = false
    var IsPuzzleCompleted : logic = false

    OnBegin<override>()<suspends>:void=
        ActivationButton.InteractedWithEvent.Subscribe(OnPlayerInteraction)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerRemoved)

    OnPlayerRemoved(Player:player):void=
        EndSessionForPlayer(Player, false)
        RemoveCameraOverlay(Player)

    OnPlayerInteraction(Agent:agent):void=
        if (IsPuzzleCompleted? or IsTerminalInUse?):
            return

        if (Player := player[Agent]):
            CanOpen := BeginModalFor(Player)
            if (not CanOpen?):
                return
            set IsTerminalInUse = true
            ActivationButton.Disable()
            StartTerminalSession(Player)

    BeginModalFor(Player:player):logic=
        if (C := Coordinator?):
            return C.TryBeginModal(Player, Self)
        return true

    EndModalFor(Player:player):void=
        if (C := Coordinator?):
            C.EndModal(Player)

    ForceCloseModal<override>(Player:player):void=
        EndSessionForPlayer(Player, true)

    StartTerminalSession(Player:player):void=
        NewSession := security_terminal_session:
            MainDevice := Self
            AssociatedPlayer := Player

        if (set ActiveSessions[Player] = NewSession):
            NewSession.InitializeSession()
        else:
            EndModalFor(Player)
            set IsTerminalInUse = false
            if (IsPuzzleCompleted = false):
                ActivationButton.Enable()

    EndSessionForPlayer(Player:player, RestoreTriggers:logic):void=
        if (Session := ActiveSessions[Player]):
            Session.TerminateSession()

            var PurgedMap : [player]security_terminal_session = map{}
            for (Key -> Value : ActiveSessions, Key <> Player):
                if (set PurgedMap[Key] = Value):
                    ()
            set ActiveSessions = PurgedMap

            if (RestoreTriggers?):
                EndModalFor(Player)

            set IsTerminalInUse = false
            if (IsPuzzleCompleted = false):
                ActivationButton.Enable()

    HandlePuzzleSuccess(Player:player):void=
        if (IsPuzzleCompleted = false):
            set IsPuzzleCompleted = true
            ActivationButton.Disable()
            spawn:
                ExecuteSuccessSequence(Player)

    ExecuteSuccessSequence(Player:player)<suspends>:void=
        EndSessionForPlayer(Player, false)
        SequenceStartSeconds := GetSimulationElapsedTime()
        ShowCameraOverlays()
        SequenceDevice.Play(Player)
        SequenceDevice.StoppedEvent.Await()
        HideCameraOverlays()

        ElapsedSeconds := GetSimulationElapsedTime() - SequenceStartSeconds
        if (ElapsedSeconds < MinimumSequencePlaybackSeconds):
            Sleep(MinimumSequencePlaybackSeconds - ElapsedSeconds)
        EndModalFor(Player)

    ShowCameraOverlays():void=
        if (ShowCameraOverlay?):
            for (P : GetPlayspace().GetPlayers()):
                AddCameraOverlay(P)

    HideCameraOverlays():void=
        for (P -> Overlay : CameraOverlays):
            RemoveCameraOverlay(P)

    AddCameraOverlay(Player:player):void=
        RemoveCameraOverlay(Player)
        if (PlayerUI := GetPlayerUI[Player]):
            Overlay := canvas:
                Slots := array:
                    canvas_slot:
                        Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 1.0, Y := 1.0}}
                        Offsets := margin{Left := 0.0, Top := 0.0, Right := 0.0, Bottom := 0.0}
                        Widget := texture_block:
                            DefaultImage := CameraOverlayTexture
                            DefaultDesiredSize := vector2{X := 1920.0, Y := 1080.0}
            PlayerUI.AddWidget(Overlay, player_ui_slot{ZOrder := 1, InputMode := ui_input_mode.None})
            if (set CameraOverlays[Player] = Overlay):
                ()

    RemoveCameraOverlay(Player:player):void=
        if (Overlay := CameraOverlays[Player]):
            if (PlayerUI := GetPlayerUI[Player]):
                PlayerUI.RemoveWidget(Overlay)
            var Kept : [player]canvas = map{}
            for (Key -> Value : CameraOverlays, Key <> Player):
                if (set Kept[Key] = Value):
                    ()
            set CameraOverlays = Kept


# -------------------------------------------------------------------------------------------------
# Per-player terminal session and UI
# -------------------------------------------------------------------------------------------------

security_terminal_session := class:

    MainDevice : security_terminal_device
    AssociatedPlayer : player

    var ActiveField : terminal_input_field = terminal_input_field.User
    var EnteredUser : string = ""
    var EnteredPassword : string = ""
    var IsLockedOut : logic = false
    var IsTerminated : logic = false

    var UIDesktopCanvas : ?canvas = false
    var UIControlsCanvas : ?canvas = false

    # Custom Navigation Index Array
    var CustomButtons : []terminal_button_visual_state = array{}
    var CurrentIndex : int = 1
    var InputSubs : []cancelable = array{}

    var BtnClose : button = button{Slot := button_slot{Widget := color_block{}}}
    var BtnSelectUser : button = button{Slot := button_slot{Widget := color_block{}}}
    var BtnSelectPassword : button = button{Slot := button_slot{Widget := color_block{}}}
    var BtnUserField : button = button{Slot := button_slot{Widget := color_block{}}}
    var BtnPasswordField : button = button{Slot := button_slot{Widget := color_block{}}}
    var BtnConfirm : button = button{Slot := button_slot{Widget := color_block{}}}
    var BtnSpace : button = button{Slot := button_slot{Widget := color_block{}}}
    var BtnBackspace : button = button{Slot := button_slot{Widget := color_block{}}}
    var BtnClear : button = button{Slot := button_slot{Widget := color_block{}}}

    var VisualBtnUser : ?terminal_button_visual_state = false
    var VisualBtnPass : ?terminal_button_visual_state = false
    var VisualBtnClear : ?terminal_button_visual_state = false
    var VisualBtnSpace : ?terminal_button_visual_state = false
    var VisualBtnBackspace : ?terminal_button_visual_state = false

    var UserFocusFrame : color_block = color_block{}
    var PassFocusFrame : color_block = color_block{}
    var UserDisplayText : text_block = text_block{}
    var PassDisplayText : text_block = text_block{}
    var StatusDisplayText : text_block = text_block{}

    FocusCurrentButton():void =
        if (PlayerUI := GetPlayerUI[AssociatedPlayer]):
            if (Btn := CustomButtons[CurrentIndex]):
                PlayerUI.SetFocus(Btn.Widget)

    InitializeSession():void=
        InitializeUI()

        if (PlayerInput := GetPlayerInput[AssociatedPlayer]):
            # Movimentação - Corrigido erro de "no_rollback" sendo usado em condicionais
            SubPrev := PlayerInput.GetInputEvents(PreviousTab).TriggerActivationEvent.Subscribe(HandlePrev)
            SubNext := PlayerInput.GetInputEvents(NextTab).TriggerActivationEvent.Subscribe(HandleNext)
                
            #PlayerInput.AddInputMapping(TraversalMapping)

            # Seleção (Confirmar) - Corrigido erro de identifier desconhecido
            #SubJump := PlayerInput.GetInputEvents(Jump).TriggerActivationEvent.Subscribe(HandleGamepadSelect)

            #set InputSubs = array{SubPrev, SubNext, SubJump}
            set InputSubs = array{SubPrev, SubNext}

        RenderDesktopLayer()
        RenderControlsLayer()
        UpdateInputDisplays()
        ApplyFocusState()

        # Ativa o Highlight inicial do Controle no índice 0
        if (CustomButtons.Length > 0):
            set CurrentIndex = 1

    TerminateSession():void=
        set IsTerminated = true
        for (Sub : InputSubs):
            Sub.Cancel()
        set InputSubs = array{}

        if (PlayerUI := GetPlayerUI[AssociatedPlayer]):
            if (ControlsWidget := UIControlsCanvas?):
                PlayerUI.RemoveWidget(ControlsWidget)
            if (DesktopWidget := UIDesktopCanvas?):
                PlayerUI.RemoveWidget(DesktopWidget)
        set UIControlsCanvas = false
        set UIDesktopCanvas = false

    # --- Lógica do Gamepad e Índices ---
    
    RegisterButton(Btn : terminal_button_visual_state) : void =
        set CustomButtons = CustomButtons + array{Btn}

    HandlePrev(Data:tuple(player, logic)):void=
        if (Data(1)? and IsTerminated = false and IsLockedOut = false):
            if (CustomButtons.Length > 0):
                if (OldBtn := CustomButtons[CurrentIndex]):
                    OldBtn.SetManualHighlight(false)
                
                set CurrentIndex = CurrentIndex - 1
                if (CurrentIndex < 0):
                    set CurrentIndex = CustomButtons.Length - 1
                    
                if (NewBtn := CustomButtons[CurrentIndex]):
                    NewBtn.SetManualHighlight(true)

                FocusCurrentButton()

    HandleNext(Data:tuple(player, logic)):void=
        if (Data(1)? and IsTerminated = false and IsLockedOut = false):
            if (CustomButtons.Length > 0):
                if (OldBtn := CustomButtons[CurrentIndex]):
                    OldBtn.SetManualHighlight(false)
                
                set CurrentIndex = CurrentIndex + 1
                if (CurrentIndex >= CustomButtons.Length):
                    set CurrentIndex = 0
                    
                if (NewBtn := CustomButtons[CurrentIndex]):
                    NewBtn.SetManualHighlight(true)

                FocusCurrentButton()

    #HandleGamepadSelect(Data:tuple(player, logic)):void=
        #if (Data(1)? and IsTerminated = false and IsLockedOut = false):
            #if (Btn := CustomButtons[CurrentIndex]):
                #Btn.ExecuteClick()


    # --- Widget setup ---

    InitializeUI():void=
        # Instancia todos os botões e os registra no array na ordem exata de navegação
        ExitBtnVisual := CreateStyledButton("EXIT", MakeColorFromHex("#c9253a"), MakeColorFromHex("#ffffff"), 16.0, vector2{X := 100.0, Y := 44.0}, HandleCloseCall)
        RegisterButton(ExitBtnVisual)
        set BtnClose = ExitBtnVisual.Widget

        UserBtnVisual := CreateStyledButton("USER ID", MakeColorFromHex("#393640"), MakeColorFromHex("#e0dcd3"), 13.0, vector2{X := 180.0, Y := 48.0}, HandleSelectUserCall)
        RegisterButton(UserBtnVisual)
        set BtnSelectUser = UserBtnVisual.Widget
        set VisualBtnUser = option{UserBtnVisual}

        PassBtnVisual := CreateStyledButton("PASSCODE", MakeColorFromHex("#393640"), MakeColorFromHex("#e0dcd3"), 13.0, vector2{X := 180.0, Y := 48.0}, HandleSelectPasswordCall)
        RegisterButton(PassBtnVisual)
        set BtnSelectPassword = PassBtnVisual.Widget
        set VisualBtnPass = option{PassBtnVisual}

        ConfirmBtnVisual := CreateStyledButton("CONFIRM", MakeColorFromHex("#c9253a"), MakeColorFromHex("#ffffff"), 20.0, vector2{X := 240.0, Y := 52.0}, HandleConfirmCall)
        RegisterButton(ConfirmBtnVisual)
        set BtnConfirm = ConfirmBtnVisual.Widget
        
        # Displays de campo de texto
        set UserFocusFrame = color_block{DefaultColor := MakeColorFromHex("#706f7b"), DefaultOpacity := 1.0, DefaultDesiredSize := vector2{X := Sz(510.0), Y := Sz(48.0)}}
        set PassFocusFrame = color_block{DefaultColor := MakeColorFromHex("#706f7b"), DefaultOpacity := 1.0, DefaultDesiredSize := vector2{X := Sz(510.0), Y := Sz(48.0)}}

        set UserDisplayText = text_block{DefaultText := MakeUIString("ADMIN"), DefaultTextColor := MakeColorFromHex("#8a8a93"), DefaultTextSize := Sz(15.0), DefaultJustification := text_justification.Left}
        set PassDisplayText = text_block{DefaultText := MakeUIString("A1B2C3"), DefaultTextColor := MakeColorFromHex("#8a8a93"), DefaultTextSize := Sz(15.0), DefaultJustification := text_justification.Left}

        set StatusDisplayText = text_block{DefaultText := MakeUIString(" "), DefaultTextColor := MakeColorFromHex("#8a8a93"), DefaultTextSize := Sz(12.0), DefaultJustification := text_justification.Center}

        # Ações do teclado
        ClearBtnVisual := CreateStyledButton("CLEAR", MakeColorFromHex("#bdbac3"), MakeColorFromHex("#17141d"), 13.0, vector2{X := 100.0, Y := 48.0}, HandleClearCall)
        set BtnClear = ClearBtnVisual.Widget
        set VisualBtnClear = option{ClearBtnVisual}

        SpaceBtnVisual := CreateStyledButton("SPACE", MakeColorFromHex("#bdbac3"), MakeColorFromHex("#17141d"), 15.0, vector2{X := 240.0, Y := 48.0}, HandleSpaceCall)
        set BtnSpace = SpaceBtnVisual.Widget
        set VisualBtnSpace = option{SpaceBtnVisual}

        BackBtnVisual := CreateStyledButton("BACKSPACE", MakeColorFromHex("#bdbac3"), MakeColorFromHex("#17141d"), 13.0, vector2{X := 130.0, Y := 48.0}, HandleBackspaceCall)
        set BtnBackspace = BackBtnVisual.Widget
        set VisualBtnBackspace = option{BackBtnVisual}


    Sz(Value:float):float = Value * MainDevice.WindowScale

    # Criação dos botões (Corrigida Sintaxe do Callback)
    CreateStyledButton(Label:string, BackgroundColor:color, ForegroundColor:color, FontSize:float, DesiredSize:vector2, Callback:type { _():void }):terminal_button_visual_state=
        ButtonBorder := color_block:
            DefaultColor := BackgroundColor
            DefaultDesiredSize := vector2{X := Sz(DesiredSize.X), Y := Sz(DesiredSize.Y)}
        ButtonBackground := color_block:
            DefaultColor := BackgroundColor
            DefaultDesiredSize := vector2{X := Sz(DesiredSize.X - 4.0), Y := Sz(DesiredSize.Y - 4.0)}
        ButtonLabel := text_block:
            DefaultText := MakeUIString(Label)
            DefaultTextColor := ForegroundColor
            DefaultTextSize := Sz(FontSize)
            DefaultJustification := text_justification.Center
            
        ButtonContent := overlay:
            Slots := array:
                overlay_slot{Widget := ButtonBorder}
                overlay_slot{Widget := ButtonBackground, HorizontalAlignment := horizontal_alignment.Center, VerticalAlignment := vertical_alignment.Center}
                overlay_slot{Widget := ButtonLabel, HorizontalAlignment := horizontal_alignment.Center, VerticalAlignment := vertical_alignment.Center, Padding := margin{Left := Sz(3.0), Right := Sz(3.0), Top := Sz(1.0), Bottom := Sz(1.0)}}
        
        NewButton := button{Slot := button_slot{Widget := ButtonContent}}

        IsRedButton := if (BackgroundColor = MakeColorFromHex("#c9253a")) then true else false
        H_Bg := if (IsRedButton?) then MakeColorFromHex("#ff4d6d") else MakeColorFromHex("#e63946")
        H_Txt := MakeColorFromHex("#ffffff")
        P_Bg := MakeColorFromHex("#ffffff")
        P_Txt := if (IsRedButton?) then MakeColorFromHex("#c9253a") else MakeColorFromHex("#8b0000")

        VisualState := terminal_button_visual_state:
            Widget := NewButton
            Background := ButtonBackground
            Label := ButtonLabel
            Border := option{ButtonBorder}
            NormalBgColor := BackgroundColor
            NormalTextColor := ForegroundColor
            HighlightBgColor := H_Bg
            HighlightTextColor := H_Txt
            PressedBgColor := P_Bg
            PressedTextColor := P_Txt
            OnClickCallback := Callback

        # Configura as cores iniciais
        VisualState.SetNormalColors(BackgroundColor, ForegroundColor)

        NewButton.HighlightEvent().Subscribe(VisualState.OnNativeHighlight)
        NewButton.UnhighlightEvent().Subscribe(VisualState.OnNativeUnhighlight)
        NewButton.OnClick().Subscribe(VisualState.OnNativeClick)

        return VisualState

    # --- Callbacks Funcionais ---

    HandleCloseCall():void=
        if (IsTerminated = false):
            spawn{ CloseAfterPress() }

    CloseAfterPress()<suspends>:void=
        Sleep(0.18)
        if (IsTerminated = false):
            MainDevice.EndSessionForPlayer(AssociatedPlayer, true)

    HandleSelectUserNative(Msg:widget_message):void = HandleSelectUserCall()
    HandleSelectUserCall():void=
        if (IsTerminated = false and IsLockedOut = false):
            set ActiveField = terminal_input_field.User
            UpdateInputDisplays()
            ApplyFocusState()

    HandleSelectPassNative(Msg:widget_message):void = HandleSelectPasswordCall()
    HandleSelectPasswordCall():void=
        if (IsTerminated = false and IsLockedOut = false):
            set ActiveField = terminal_input_field.Password
            UpdateInputDisplays()
            ApplyFocusState()

    HandleSpaceCall():void=
        if (IsTerminated = false and IsLockedOut = false):
            case (ActiveField):
                terminal_input_field.User =>
                    if (EnteredUser.Length < 32):
                        set EnteredUser = "{EnteredUser} "
                terminal_input_field.Password =>
                    if (EnteredPassword.Length < 32):
                        set EnteredPassword = "{EnteredPassword} "
                terminal_input_field.None =>
                    ()
            UpdateInputDisplays()

    HandleBackspaceCall():void=
        if (IsTerminated = false and IsLockedOut = false):
            case (ActiveField):
                terminal_input_field.User =>
                    if (EnteredUser.Length > 0):
                        if (Trimmed := EnteredUser.Slice[0, EnteredUser.Length - 1]):
                            set EnteredUser = Trimmed
                        else:
                            set EnteredUser = ""
                terminal_input_field.Password =>
                    if (EnteredPassword.Length > 0):
                        if (Trimmed := EnteredPassword.Slice[0, EnteredPassword.Length - 1]):
                            set EnteredPassword = Trimmed
                        else:
                            set EnteredPassword = ""
                terminal_input_field.None =>
                    ()
            UpdateInputDisplays()

    HandleClearCall():void=
        if (IsTerminated = false and IsLockedOut = false):
            case (ActiveField):
                terminal_input_field.User => set EnteredUser = ""
                terminal_input_field.Password => set EnteredPassword = ""
                terminal_input_field.None => ()
            UpdateInputDisplays()

    OnKeyPressed(Char:string):void=
        if (IsTerminated = false and IsLockedOut = false):
            case (ActiveField):
                terminal_input_field.User =>
                    if (EnteredUser.Length < 32):
                        set EnteredUser = "{EnteredUser}{Char}"
                terminal_input_field.Password =>
                    if (EnteredPassword.Length < 32):
                        set EnteredPassword = "{EnteredPassword}{Char}"
                terminal_input_field.None =>
                    ()
            UpdateInputDisplays()

    HandleConfirmCall():void=
        if (IsTerminated = false and IsLockedOut = false):
            if (EnteredUser.Length > 0 and EnteredPassword.Length > 0 and NormalizeCredential(EnteredUser) = NormalizeCredential(MainDevice.ExpectedUser) and NormalizeCredential(EnteredPassword) = NormalizeCredential(MainDevice.ExpectedPassword)):
                set IsLockedOut = true
                spawn:
                    ProcessLoginSuccess()
            else:
                set IsLockedOut = true
                spawn:
                    ProcessLoginFailure()


    ApplyFocusState():void=
        NeutralBorder := MakeColorFromHex("#393640")
        NeutralFieldBorder := MakeColorFromHex("#706f7b")
        ActiveColor := MakeColorFromHex("#e63946")
        ActiveTxt := MakeColorFromHex("#ffffff")
        NeutralTxt := MakeColorFromHex("#e0dcd3")

        if (ActiveField = terminal_input_field.User):
            if (UB := VisualBtnUser?):
                UB.SetNormalColors(ActiveColor, ActiveTxt)
            UserFocusFrame.SetColor(ActiveColor)
        else:
            if (UB := VisualBtnUser?):
                UB.SetNormalColors(NeutralBorder, NeutralTxt)
            UserFocusFrame.SetColor(NeutralFieldBorder)

        if (ActiveField = terminal_input_field.Password):
            if (PB := VisualBtnPass?):
                PB.SetNormalColors(ActiveColor, ActiveTxt)
            PassFocusFrame.SetColor(ActiveColor)
        else:
            if (PB := VisualBtnPass?):
                PB.SetNormalColors(NeutralBorder, NeutralTxt)
            PassFocusFrame.SetColor(NeutralFieldBorder)


    UpdateInputDisplays():void=
        if (EnteredUser.Length > 0):
            if (ActiveField = terminal_input_field.User):
                UserDisplayText.SetText(MakeUIString("{EnteredUser}_"))
            else:
                UserDisplayText.SetText(MakeUIString(EnteredUser))
            UserDisplayText.SetTextColor(MakeColorFromHex("#f5f2f5"))
        else:
            if (ActiveField = terminal_input_field.User):
                UserDisplayText.SetText(MakeUIString("_"))
                UserDisplayText.SetTextColor(MakeColorFromHex("#f5f2f5"))
            else:
                UserDisplayText.SetText(MakeUIString("ADMIN"))
                UserDisplayText.SetTextColor(MakeColorFromHex("#8a8a93"))

        if (EnteredPassword.Length > 0):
            var DisplayPass : string = EnteredPassword
            if (MainDevice.MaskPassword?):
                var Masked : string = ""
                for (C : EnteredPassword):
                    set Masked = "{Masked}*"
                set DisplayPass = Masked
            if (ActiveField = terminal_input_field.Password):
                PassDisplayText.SetText(MakeUIString("{DisplayPass}_"))
            else:
                PassDisplayText.SetText(MakeUIString(DisplayPass))
            PassDisplayText.SetTextColor(MakeColorFromHex("#f5f2f5"))
        else:
            if (ActiveField = terminal_input_field.Password):
                PassDisplayText.SetText(MakeUIString("_"))
                PassDisplayText.SetTextColor(MakeColorFromHex("#f5f2f5"))
            else:
                PassDisplayText.SetText(MakeUIString("A1B2C3"))
                PassDisplayText.SetTextColor(MakeColorFromHex("#8a8a93"))


    ProcessLoginSuccess()<suspends>:void=
        StatusDisplayText.SetText(MakeUIString("ACCESS GRANTED"))
        StatusDisplayText.SetTextColor(MakeColorFromHex("#2ec4b6"))
        Sleep(0.8)
        if (IsTerminated = false):
            MainDevice.HandlePuzzleSuccess(AssociatedPlayer)

    ProcessLoginFailure()<suspends>:void=
        StatusDisplayText.SetText(MakeUIString("ACCESS DENIED // CHECK CREDENTIALS"))
        StatusDisplayText.SetTextColor(MakeColorFromHex("#e63946"))
        Sleep(MainDevice.ErrorDisplaySeconds)
        if (IsTerminated = false):
            StatusDisplayText.SetText(MakeUIString(" "))
            StatusDisplayText.SetTextColor(MakeColorFromHex("#8a8a93"))
            set IsLockedOut = false

    # --- Layer 0: full-screen desktop ---

    RenderDesktopLayer():void=
        if (PlayerUI := GetPlayerUI[AssociatedPlayer]):
            if (OldDesktop := UIDesktopCanvas?):
                PlayerUI.RemoveWidget(OldDesktop)

            DesktopSolid := color_block:
                DefaultColor := MakeColorFromHex("#050508")
                DefaultDesiredSize := vector2{X := 1920.0, Y := 1080.0}
            DesktopSolidSlot := canvas_slot:
                Widget := DesktopSolid
                Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 1.0, Y := 1.0}}
                Offsets := margin{Left := 0.0, Top := 0.0, Right := 0.0, Bottom := 0.0}
                ZOrder := 0

            DesktopBackdrop := texture_block:
                DefaultImage := MainDevice.DesktopTexture
                DefaultDesiredSize := vector2{X := 1920.0, Y := 1080.0}
            DesktopBackdropSlot := canvas_slot:
                Widget := DesktopBackdrop
                Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.5}, Maximum := vector2{X := 0.5, Y := 0.5}}
                Alignment := vector2{X := 0.5, Y := 0.5}
                SizeToContent := true
                ZOrder := 1

            DesktopIcons := stack_box:
                Orientation := orientation.Vertical
                Slots := array:
                    stack_box_slot{Widget := MakeDesktopIcon("â–£", "SECURITY"), Padding := margin{Bottom := 22.0}}
                    stack_box_slot{Widget := MakeDesktopIcon("â—ˆ", "NETWORK"), Padding := margin{Bottom := 22.0}}
                    stack_box_slot{Widget := MakeDesktopIcon("â–¤", "LOGS")}
            DesktopIconsSlot := canvas_slot:
                Widget := DesktopIcons
                Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 0.0, Y := 0.0}}
                Alignment := vector2{X := 0.0, Y := 0.0}
                Offsets := margin{Left := 30.0, Top := 70.0, Right := 0.0, Bottom := 0.0}
                SizeToContent := true
                ZOrder := 3

            TaskbarBackground := color_block:
                DefaultColor := MakeColorFromHex("#0d0b13")
                DefaultOpacity := 0.96
                DefaultDesiredSize := vector2{X := 1920.0, Y := 34.0}
            TaskbarLeftText := text_block:
                DefaultText := MakeUIString("SANGUINE OS  |  NODE: NIT-07")
                DefaultTextColor := MakeColorFromHex("#8b0000")
                DefaultTextSize := 12.0
            TaskbarRightText := text_block:
                DefaultText := MakeUIString("SECURE PROTOCOL ACTIVE")
                DefaultTextColor := MakeColorFromHex("#5f5f6b")
                DefaultTextSize := 12.0
            TaskbarStack := stack_box:
                Orientation := orientation.Horizontal
                Slots := array:
                    stack_box_slot{Widget := TaskbarLeftText, Distribution := option{1.0}, HorizontalAlignment := horizontal_alignment.Left, VerticalAlignment := vertical_alignment.Center, Padding := margin{Left := 18.0}}
                    stack_box_slot{Widget := TaskbarRightText, Distribution := option{1.0}, HorizontalAlignment := horizontal_alignment.Right, VerticalAlignment := vertical_alignment.Center, Padding := margin{Right := 18.0}}
            TaskbarOverlay := overlay:
                Slots := array:
                    overlay_slot{Widget := TaskbarBackground}
                    overlay_slot{Widget := TaskbarStack}
            TaskbarSlot := canvas_slot:
                Widget := TaskbarOverlay
                Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 1.0, Y := 0.0}}
                Offsets := margin{Left := 0.0, Top := 0.0, Right := 0.0, Bottom := 34.0}
                ZOrder := 4

            NewDesktopCanvas := canvas{Slots := array{DesktopSolidSlot, DesktopBackdropSlot, DesktopIconsSlot, TaskbarSlot}}
            PlayerUI.AddWidget(NewDesktopCanvas, player_ui_slot{ZOrder := 0, InputMode := ui_input_mode.All})
            set UIDesktopCanvas = option{NewDesktopCanvas}

    MakeDesktopIcon(Glyph:string, Label:string):widget=
        IconGlyph := text_block:
            DefaultText := MakeUIString(Glyph)
            DefaultTextColor := MakeColorFromHex("#e63946")
            DefaultTextSize := 25.0
            DefaultJustification := text_justification.Center
        IconLabel := text_block:
            DefaultText := MakeUIString(Label)
            DefaultTextColor := MakeColorFromHex("#b4b0bc")
            DefaultTextSize := 9.0
            DefaultJustification := text_justification.Center
        IconStack := stack_box:
            Orientation := orientation.Vertical
            Slots := array:
                stack_box_slot{Widget := IconGlyph, HorizontalAlignment := horizontal_alignment.Center}
                stack_box_slot{Widget := IconLabel, HorizontalAlignment := horizontal_alignment.Center}
        return IconStack

    # --- Layer 1: central semi-transparent terminal window ---

    RenderControlsLayer():void=
        if (PlayerUI := GetPlayerUI[AssociatedPlayer]):
            if (OldControls := UIControlsCanvas?):
                PlayerUI.RemoveWidget(OldControls)

            TerminalWindowSlot := CreateTerminalWindowSlot()
            LegendSlot := CreateLegendSlot()
            NewControlsCanvas := canvas{Slots := array{TerminalWindowSlot, LegendSlot}}
            PlayerUI.AddWidget(NewControlsCanvas, player_ui_slot{ZOrder := 1, InputMode := ui_input_mode.All})
            set UIControlsCanvas = option{NewControlsCanvas}

    # UI HELPER: Legenda dos controles para quem joga no gamepad
    CreateLegendSlot():canvas_slot=
        BgColor := color_block:
            DefaultColor := MakeColorFromHex("#0c0b11")
            DefaultOpacity := 0.8
            DefaultDesiredSize := vector2{X := Sz(280.0), Y := Sz(95.0)} # Tamanho declarado
        
        BorderColor := color_block:
            DefaultColor := MakeColorFromHex("#393640")
            DefaultOpacity := 1.0
            DefaultDesiredSize := vector2{X := Sz(284.0), Y := Sz(99.0)} # Tamanho declarado

        Header := text_block:
            DefaultText := MakeUIString("GAMEPAD CONTROLS")
            DefaultTextColor := MakeColorFromHex("#e63946")
            DefaultTextSize := Sz(13.0)

        Separator := color_block:
            DefaultColor := MakeColorFromHex("#8b0000")
            DefaultDesiredSize := vector2{X := Sz(220.0), Y := Sz(2.0)}

        Text1 := text_block:
            DefaultText := MakeUIString("TRIGGERS / BUMPERS : SELECT BUTTON")
            DefaultTextColor := MakeColorFromHex("#b4b0bc")
            DefaultTextSize := Sz(10.0)
            
        Text2 := text_block:
            DefaultText := MakeUIString("JUMP BUTTON : PRESS BUTTON")
            DefaultTextColor := MakeColorFromHex("#b4b0bc")
            DefaultTextSize := Sz(10.0)

        ContentStack := stack_box:
            Orientation := orientation.Vertical
            Slots := array:
                stack_box_slot{Widget := Header, HorizontalAlignment := horizontal_alignment.Center, Padding := margin{Bottom := Sz(4.0)}}
                stack_box_slot{Widget := Separator, HorizontalAlignment := horizontal_alignment.Center, Padding := margin{Bottom := Sz(8.0)}}
                stack_box_slot{Widget := Text1, HorizontalAlignment := horizontal_alignment.Center, Padding := margin{Bottom := Sz(6.0)}}
                stack_box_slot{Widget := Text2, HorizontalAlignment := horizontal_alignment.Center}
                
        Overlay := overlay:
            Slots := array:
                overlay_slot{Widget := BorderColor, HorizontalAlignment := horizontal_alignment.Center, VerticalAlignment := vertical_alignment.Center}
                overlay_slot{Widget := BgColor, HorizontalAlignment := horizontal_alignment.Center, VerticalAlignment := vertical_alignment.Center}
                overlay_slot{Widget := ContentStack, HorizontalAlignment := horizontal_alignment.Center, VerticalAlignment := vertical_alignment.Center}
                
        return canvas_slot:
            Widget := Overlay
            Anchors := anchors{Minimum := vector2{X := 1.0, Y := 1.0}, Maximum := vector2{X := 1.0, Y := 1.0}}
            Alignment := vector2{X := 1.0, Y := 1.0}
            Offsets := margin{Left := 0.0, Top := 0.0, Right := 35.0, Bottom := 60.0}

    CreateTerminalWindowSlot():canvas_slot=
        WindowBackdrop := color_block:
            DefaultColor := MakeColorFromHex("#0c0b11")
            DefaultOpacity := 0.52
            DefaultDesiredSize := vector2{X := Sz(900.0), Y := Sz(630.0)}

        TitleTextWidget := text_block:
            DefaultText := MakeUIString(MainDevice.TerminalTitle)
            DefaultTextColor := MakeColorFromHex("#e63946")
            DefaultTextSize := Sz(21.0)
            DefaultJustification := text_justification.Left

        HeaderStack := stack_box:
            Orientation := orientation.Horizontal
            Slots := array:
                stack_box_slot{Widget := TitleTextWidget, Distribution := option{1.0}, HorizontalAlignment := horizontal_alignment.Left, VerticalAlignment := vertical_alignment.Center}
                stack_box_slot{Widget := BtnClose, HorizontalAlignment := horizontal_alignment.Right, VerticalAlignment := vertical_alignment.Center, Padding := margin{Left := Sz(12.0)}}

        SubtitleWidget := text_block:
            DefaultText := MakeUIString(MainDevice.TerminalSubtitle)
            DefaultTextColor := MakeColorFromHex("#b4b0bc")
            DefaultTextSize := Sz(12.0)
            DefaultJustification := text_justification.Left

        HeaderSeparator := color_block:
            DefaultColor := MakeColorFromHex("#8b0000")
            DefaultOpacity := 0.9
            DefaultDesiredSize := vector2{X := Sz(850.0), Y := Sz(2.0)}

        # Field Displays
        UserDisplayBg := color_block:
            DefaultColor := MakeColorFromHex("#050408")
            DefaultOpacity := 0.98
            DefaultDesiredSize := vector2{X := Sz(506.0), Y := Sz(44.0)}
        UserDisplayOverlay := overlay:
            Slots := array:
                overlay_slot{Widget := UserFocusFrame}
                overlay_slot{Widget := UserDisplayBg, Padding := margin{Left := Sz(2.0), Right := Sz(2.0), Top := Sz(2.0), Bottom := Sz(2.0)}}
                overlay_slot{Widget := UserDisplayText, HorizontalAlignment := horizontal_alignment.Left, VerticalAlignment := vertical_alignment.Center, Padding := margin{Left := Sz(14.0), Right := Sz(12.0)}}
        
        set BtnUserField = button{Slot := button_slot{Widget := UserDisplayOverlay}}
        BtnUserField.OnClick().Subscribe(HandleSelectUserNative)
        UserRow := stack_box:
            Orientation := orientation.Horizontal
            Slots := array:
                stack_box_slot{Widget := BtnSelectUser, Padding := margin{Right := Sz(12.0)}}
                stack_box_slot{Widget := BtnUserField}

        PassDisplayBg := color_block:
            DefaultColor := MakeColorFromHex("#050408")
            DefaultOpacity := 0.98
            DefaultDesiredSize := vector2{X := Sz(506.0), Y := Sz(44.0)}
        PassDisplayOverlay := overlay:
            Slots := array:
                overlay_slot{Widget := PassFocusFrame}
                overlay_slot{Widget := PassDisplayBg, Padding := margin{Left := Sz(2.0), Right := Sz(2.0), Top := Sz(2.0), Bottom := Sz(2.0)}}
                overlay_slot{Widget := PassDisplayText, HorizontalAlignment := horizontal_alignment.Left, VerticalAlignment := vertical_alignment.Center, Padding := margin{Left := Sz(14.0), Right := Sz(12.0)}}
        
        set BtnPasswordField = button{Slot := button_slot{Widget := PassDisplayOverlay}}
        BtnPasswordField.OnClick().Subscribe(HandleSelectPassNative)
        PassRow := stack_box:
            Orientation := orientation.Horizontal
            Slots := array:
                stack_box_slot{Widget := BtnSelectPassword, Padding := margin{Right := Sz(12.0)}}
                stack_box_slot{Widget := BtnPasswordField}

        KeyboardSeparator := color_block:
            DefaultColor := MakeColorFromHex("#39313f")
            DefaultOpacity := 0.8
            DefaultDesiredSize := vector2{X := Sz(850.0), Y := Sz(1.0)}

        RowNumbers := CreateKeyboardRow(array{"1", "2", "3", "4", "5", "6", "7", "8", "9", "0"})
        RowLetters1 := CreateKeyboardRow(array{"Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"})
        RowLetters2 := CreateKeyboardRow(array{"A", "S", "D", "F", "G", "H", "J", "K", "L"})
        RowLetters3 := CreateKeyboardRow(array{"Z", "X", "C", "V", "B", "N", "M"})

        # Os controles inferiores entram na navegação somente depois de todas as teclas.
        if (ClearBtnVisual := VisualBtnClear?):
            RegisterButton(ClearBtnVisual)
        if (SpaceBtnVisual := VisualBtnSpace?):
            RegisterButton(SpaceBtnVisual)
        if (BackBtnVisual := VisualBtnBackspace?):
            RegisterButton(BackBtnVisual)

        ActionRowStack := stack_box:
            Orientation := orientation.Horizontal
            Slots := array:
                stack_box_slot{Widget := BtnClear, Padding := margin{Left := Sz(5.0), Right := Sz(5.0), Top := Sz(2.0), Bottom := Sz(2.0)}}
                stack_box_slot{Widget := BtnSpace, Padding := margin{Left := Sz(5.0), Right := Sz(5.0), Top := Sz(2.0), Bottom := Sz(2.0)}}
                stack_box_slot{Widget := BtnBackspace, Padding := margin{Left := Sz(5.0), Right := Sz(5.0), Top := Sz(2.0), Bottom := Sz(2.0)}}
        ActionRowSlot := stack_box_slot{Widget := ActionRowStack, HorizontalAlignment := horizontal_alignment.Center, Padding := margin{Top := Sz(4.0), Bottom := Sz(2.0)}}

        ContentStack := stack_box:
            Orientation := orientation.Vertical
            Slots := array:
                stack_box_slot{Widget := HeaderStack, HorizontalAlignment := horizontal_alignment.Fill, Padding := margin{Bottom := Sz(6.0)}}
                stack_box_slot{Widget := SubtitleWidget, Padding := margin{Bottom := Sz(10.0)}}
                stack_box_slot{Widget := HeaderSeparator, Padding := margin{Bottom := Sz(14.0)}}
                stack_box_slot{Widget := UserRow, Padding := margin{Bottom := Sz(10.0)}}
                stack_box_slot{Widget := PassRow, Padding := margin{Bottom := Sz(10.0)}}
                stack_box_slot{Widget := StatusDisplayText, Padding := margin{Top := Sz(2.0), Bottom := Sz(6.0)}}
                stack_box_slot{Widget := BtnConfirm, HorizontalAlignment := horizontal_alignment.Center, Padding := margin{Bottom := Sz(12.0)}}
                stack_box_slot{Widget := KeyboardSeparator, Padding := margin{Bottom := Sz(8.0)}}
                RowNumbers
                RowLetters1
                RowLetters2
                RowLetters3
                ActionRowSlot

        WindowOverlay := overlay:
            Slots := array:
                overlay_slot{Widget := WindowBackdrop}
                overlay_slot{Widget := ContentStack, HorizontalAlignment := horizontal_alignment.Fill, VerticalAlignment := vertical_alignment.Fill, Padding := margin{Left := Sz(24.0), Right := Sz(24.0), Top := Sz(20.0), Bottom := Sz(20.0)}}

        return canvas_slot:
            Widget := WindowOverlay
            Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.5}, Maximum := vector2{X := 0.5, Y := 0.5}}
            Alignment := vector2{X := 0.5, Y := 0.5}
            SizeToContent := true

    CreateKeyboardRow(RowKeys:[]string):stack_box_slot=
        var RowSlots : []stack_box_slot = array{}
        for (KeyChar : RowKeys):
            KeyBtn := CreateKeyButton(KeyChar)
            set RowSlots = RowSlots + array{stack_box_slot{Widget := KeyBtn, Padding := margin{Left := Sz(3.0), Right := Sz(3.0), Top := Sz(2.0), Bottom := Sz(2.0)}}}

        RowBox := stack_box:
            Orientation := orientation.Horizontal
            Slots := RowSlots

        return stack_box_slot{Widget := RowBox, HorizontalAlignment := horizontal_alignment.Center, Padding := margin{Top := Sz(1.0), Bottom := Sz(1.0)}}

    CreateKeyButton(KeyChar:string):button=
        Handler := terminal_key_button_handler{Character := KeyChar, Session := Self}
        KeyBtnVisual := CreateStyledButton(KeyChar, MakeColorFromHex("#bdbac3"), MakeColorFromHex("#17141d"), 20.0, vector2{X := 56.0, Y := 48.0}, Handler.HandleClickCall)
        
        # Registra a tecla virtual no array de controle
        RegisterButton(KeyBtnVisual)
        return KeyBtnVisual.Widget


# -------------------------------------------------------------------------------------------------
# Helpers
# -------------------------------------------------------------------------------------------------

NormalizeCredential(Value:string)<transacts>:string=
    var Result : string = ""
    for (Character : Value):
        CharacterString := ToString(Character)
        case (CharacterString):
            "a" => set Result = "{Result}A"
            "b" => set Result = "{Result}B"
            "c" => set Result = "{Result}C"
            "d" => set Result = "{Result}D"
            "e" => set Result = "{Result}E"
            "f" => set Result = "{Result}F"
            "g" => set Result = "{Result}G"
            "h" => set Result = "{Result}H"
            "i" => set Result = "{Result}I"
            "j" => set Result = "{Result}J"
            "k" => set Result = "{Result}K"
            "l" => set Result = "{Result}L"
            "m" => set Result = "{Result}M"
            "n" => set Result = "{Result}N"
            "o" => set Result = "{Result}O"
            "p" => set Result = "{Result}P"
            "q" => set Result = "{Result}Q"
            "r" => set Result = "{Result}R"
            "s" => set Result = "{Result}S"
            "t" => set Result = "{Result}T"
            "u" => set Result = "{Result}U"
            "v" => set Result = "{Result}V"
            "w" => set Result = "{Result}W"
            "x" => set Result = "{Result}X"
            "y" => set Result = "{Result}Y"
            "z" => set Result = "{Result}Z"
            _ => set Result = "{Result}{CharacterString}"
    return Result

# -------------------------------------------------------------------------------------------------
# Projeto: Nitcheroy By Night (Fortnite / UEFN)
# Script: document_inspector_device.verse
# Descrição: Dispositivo de inspeção imersiva de documentos, pôsteres, cartas e livros arcanos.
#            Cria proceduralmente uma interface UMG isolada via Verse, capturando os inputs
#            do jogador (ui_input_mode.All), com suporte a Pan, Zoom, alternância para modo
#            de leitura de texto transcrito ("Ler/Ver") e prevenção ativa de Ghost UI.
# -------------------------------------------------------------------------------------------------

using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Fortnite.com/UI }
using { /Verse.org/Colors }
using { /Verse.org/Colors/NamedColors }
using { /Verse.org/Assets }
using { UserInterfaces }
using { UserInterfaces.Documents }


# Função auxiliar localizadora para conversão estrita de string para o tipo primitivo message.
MakeUIString<localizes>(Text: string) : message = "{Text}"

# Dispositivo mestre anexável a entidades do UEFN
document_inspector_device := class(creative_device, modal_ui_closer):

    # Botão 3D posicionado no mundo pelo qual o jogador aciona a inspeção
    @editable
    ActivationButton : button_device = button_device{}

    # Thematic title displayed on the transcription card when reading mode is toggled
    @editable
    DocumentTitle : string = "Hidden Notes of Nitcheroy"

    # Transcribed text lines displayed when toggling reading mode
    @editable
    DocumentLines : []string = array{
        "Night in Nitcheroy belongs to those who have learned to fear the light.",
        "Under the ancient city arches, the clans gathered in a pact of silence.",
        "If these words reached your hands, the Veil has already begun to fray.",
        "Seek the shelter of the shadows before the first chime of midnight."
    }

    # ID da imagem a ser exibida. Corresponde ao índice dentro do array PosterTextures.
    @editable
    ImageID : int = 0

    # Dimensões originais do arquivo de imagem (em pixels, direto do Photoshop, ex: 1489 x 2255).
    # O script calcula a proporção exata e aplica a margem de tela automaticamente sem distorções!
    @editable
    ImagePixelWidth : float = 1489.0

    @editable
    ImagePixelHeight : float = 2255.0

    # Dimensões virtuais da tela no espaço de coordenadas do Canvas UEFN (base 1080p)
    @editable
    ViewportWidth : float = 1920.0

    @editable
    ViewportHeight : float = 1080.0

    # Percentual máximo de cobertura da tela (0.80 = 80% da tela, deixando margem de respiro de 10%).
    @editable
    ScreenCoveragePercent : float = 0.80

    # Margem de respiro adicional permitida nas bordas ao realizar Pan nos limites do documento
    @editable
    PanBoundaryMargin : float = 40.0

    # Se verdadeiro, botões inativos sofrem colapso (Collapsed). Se falso, ficam invisíveis ocupando espaço (Hidden).
    @editable
    CollapseInactiveButtons : logic = false

    # Velocidade com a qual as translações de Pan operam por clique
    @editable
    PanSpeed : float = 120.0

    # Fator de escala mínimo e máximo para o controle de Zoom
    @editable
    MinScale : float = 0.5

    @editable
    MaxScale : float = 2.5

    # Incremento/decremento de escala por clique
    @editable
    ZoomStep : float = 0.25

    # Coordenador de UIs modais (modal_ui_coordinator.verse): oculta inventário, HUD de quests,
    # barra da tocha e todos os input triggers APENAS para o jogador que está lendo (Unregister,
    # nunca o Disable global), restaura tudo ao fechar e impede abrir outra UI modal ao mesmo tempo.
    @editable
    Coordinator : ?modal_ui_coordinator = false

    # Triggers genéricos disparados no início da inspeção
    @editable
    InspectionStartedTriggers : []trigger_device = array{}

    # Triggers genéricos disparados no término da inspeção
    @editable
    InspectionEndedTriggers : []trigger_device = array{}

    # Array de texturas de projeto refletidas no UEFN.
    var PosterTextures : []texture = array{
        T_CorpseManuscript_v2,  # 0
        T_BookFrankenstein,  # 1
        T_BookDracula,       # 2
        T_BookPoe,           # 3
        T_BookJekyllHyde,    # 4
        T_NocturneLaptop,    # 5
        T_RecipeElixir,      # 6
        T_DocKeypadCode_512, # 7
        T_GrimoireFiveGazes  # 8
    }

    # Mapeamento de sessões ativas por jogador para garantir completo isolamento multiplayer
    var ActiveSessions : [player]document_inspector_session = map{}

    # Contador de sessões ativas no dispositivo
    var ActiveSessionCount : int = 0

    # Inicialização do dispositivo no início da rodada/partida
    OnBegin<override>()<suspends>:void=
        ActivationButton.InteractedWithEvent.Subscribe(OnPlayerInteraction)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerLeftServer)

    # Callback de interação física com o botão no mundo
    OnPlayerInteraction(Agent: agent):void=
        if (Player := player[Agent]):
            if (ActiveSessions[Player]):
                Print("Player already has an active inspection session.")
            else:
                CanOpen := BeginModalFor(Player)
                if (CanOpen?):
                    StartInspectorSession(Player)

    BeginModalFor(Player: player):logic=
        if (C := Coordinator?):
            return C.TryBeginModal(Player, Self)
        return true

    EndModalFor(Player: player):void=
        if (C := Coordinator?):
            C.EndModal(Player)

    # Forced close (jumpscare / game over): same path as the X button.
    ForceCloseModal<override>(Player: player):void=
        EndSessionForPlayer(Player)

    # Limpeza preventiva caso um jogador desconecte enquanto inspeciona
    OnPlayerLeftServer(LeavingPlayer: player):void=
        EndSessionForPlayer(LeavingPlayer)

    # Instanciação da sessão e renderização da UI confinada
    StartInspectorSession(Player: player):void=
        var SelectedTexture : ?texture = false
        if (FoundTexture := PosterTextures[ImageID]):
            set SelectedTexture = option{FoundTexture}

        NewSession := document_inspector_session:
            MainDevice := Self
            AssociatedPlayer := Player
            ActiveTexture := SelectedTexture

        if (set ActiveSessions[Player] = NewSession):
            set ActiveSessionCount = ActiveSessionCount + 1
            # Desativa temporariamente o botão no mundo para sumir com o ícone flutuante [E] / 'Ler Manuscrito'
            ActivationButton.Disable()

            # HUD, inventário, tocha e input triggers já foram ocultados pelo coordenador.
            # Dispara triggers de início de inspeção
            for (Trig : InspectionStartedTriggers):
                Trig.Trigger(Player)

            NewSession.InitializeSession()
        else:
            EndModalFor(Player)

    # Encerramento limpo da sessão, restaurando os controles do avatar e liberando a memória
    EndSessionForPlayer(Player: player):void=
        # Só limpa jogadores que realmente têm sessão (evita decrementar o contador ao desconectar
        # um jogador que nunca abriu este documento).
        if (Session := ActiveSessions[Player]):
            Session.TerminateSession()

            # Purga cirúrgica do mapa para evitar vazamentos de memória (Memory Leaks)
            var PurgedMap : [player]document_inspector_session = map{}
            for (Key -> Value : ActiveSessions, Key <> Player):
                if(set PurgedMap[Key] = Value):
                    ()
            set ActiveSessions = PurgedMap

            if (ActiveSessionCount > 0):
                set ActiveSessionCount = ActiveSessionCount - 1

            # Reabilita o botão no mundo quando todas as inspeções deste dispositivo terminarem
            if (ActiveSessionCount <= 0):
                set ActiveSessionCount = 0
                ActivationButton.Enable()

            # Restaura HUD, inventário, tocha e input triggers apenas para este jogador
            EndModalFor(Player)

            # Dispara triggers de fim de inspeção
            for (Trig : InspectionEndedTriggers):
                Trig.Trigger(Player)

    # Calcula automaticamente a largura e altura com encaixe proporcional perfeito (Aspect Fit / Contain)
    GetFittedDimensions() : vector2 =
        MaxAllowedHeight : float = ViewportHeight * ScreenCoveragePercent
        MaxAllowedWidth : float = ViewportWidth * ScreenCoveragePercent

        var SafeWidth : float = 1489.0
        if (ImagePixelWidth > 0.0):
            set SafeWidth = ImagePixelWidth

        var SafeHeight : float = 2255.0
        if (ImagePixelHeight > 0.0):
            set SafeHeight = ImagePixelHeight

        AspectRatio : float = SafeWidth / SafeHeight

        var TargetHeight : float = MaxAllowedHeight
        var TargetWidth : float = TargetHeight * AspectRatio

        if (TargetWidth > MaxAllowedWidth):
            set TargetWidth = MaxAllowedWidth
            set TargetHeight = TargetWidth / AspectRatio

        return vector2{X := TargetWidth, Y := TargetHeight}




# Classe responsável pelo controle (Controller) e visualização (View) vinculados a um jogador
document_inspector_session := class:

    MainDevice : document_inspector_device
    AssociatedPlayer : player
    ActiveTexture : ?texture

    # Variáveis determinísticas mutáveis para a navegação
    var CurrentScale : float = 1.0
    var OffsetX : float = 0.0
    var OffsetY : float = 0.0

    # Estado de alternância entre a visão gráfica da imagem e a leitura do texto transcrito
    var IsReadingMode : logic = false

    # Contêineres de tela para mitigação ativa do Ghost UI
    var UIContentCanvas : ?canvas = false
    var UIControlsCanvas : ?canvas = false

    # Botões do jogo (nbn_ui_buttons.verse): estados normal / apertado / desabilitado
    var BtnZoomIn : ?nbn_slot_button = false
    var BtnZoomOut : ?nbn_slot_button = false
    var BtnUp : ?nbn_slot_button = false
    var BtnDown : ?nbn_slot_button = false
    var BtnLeft : ?nbn_slot_button = false
    var BtnRight : ?nbn_slot_button = false
    var BtnToggleRead : ?nbn_text_button = false

    # Sinalizado ao encerrar a sessão: encerra todas as escutas de clique
    SessionEnded : event() = event(){}

    # Inicializa as camadas da sessão
    InitializeSession():void=
        RenderControlsLayer()
        UpdateControlStates()
        RenderContentLayer()

    # --- ESCUTA DOS BOTÕES ---

    ListenSlot(Btn : nbn_slot_button, Handler : type{_():void})<suspends>:void=
        race:
            SessionEnded.Await()
            loop:
                Btn.AwaitClick()
                Handler()

    ListenText(Btn : nbn_text_button, Handler : type{_():void})<suspends>:void=
        race:
            SessionEnded.Await()
            loop:
                Btn.AwaitClick()
                Handler()

    ListenClose(Btn : nbn_text_button)<suspends>:void=
        race:
            SessionEnded.Await()
            block:
                Btn.AwaitClick()
                # Deixa a animação de clique aparecer antes de fechar
                Sleep(NbNButtonPressTime)
                MainDevice.EndSessionForPlayer(AssociatedPlayer)

    # --- PROCEDIMENTOS DE MANIPULAÇÃO DE ENTRADA (HANDLERS) ---

    HandleZoomIn():void=
        if (CurrentScale < MainDevice.MaxScale):
            var NewScale : float = CurrentScale + MainDevice.ZoomStep
            if (NewScale > MainDevice.MaxScale):
                set NewScale = MainDevice.MaxScale
            set CurrentScale = NewScale
            ClampOffsets()
            UpdateControlStates()
            RenderContentLayer()

    HandleZoomOut():void=
        if (CurrentScale > MainDevice.MinScale):
            var NewScale : float = CurrentScale - MainDevice.ZoomStep
            if (NewScale < MainDevice.MinScale):
                set NewScale = MainDevice.MinScale
            set CurrentScale = NewScale
            ClampOffsets()
            UpdateControlStates()
            RenderContentLayer()

    # Seta para cima (▲): desloca a visualização para cima no documento (imagem desce na tela)
    HandleUp():void=
        FittedSize := MainDevice.GetFittedDimensions()
        DocHeight := FittedSize.Y * CurrentScale
        if (DocHeight > MainDevice.ViewportHeight):
            MaxOffsetY := ((DocHeight - MainDevice.ViewportHeight) * 0.5) + MainDevice.PanBoundaryMargin
            var NewOffsetY : float = OffsetY + MainDevice.PanSpeed
            if (NewOffsetY > MaxOffsetY):
                set NewOffsetY = MaxOffsetY
            set OffsetY = NewOffsetY
            UpdateControlStates()
            RenderContentLayer()

    # Seta para baixo (▼): desloca a visualização para baixo no documento (imagem sobe na tela)
    HandleDown():void=
        FittedSize := MainDevice.GetFittedDimensions()
        DocHeight := FittedSize.Y * CurrentScale
        if (DocHeight > MainDevice.ViewportHeight):
            MaxOffsetY := ((DocHeight - MainDevice.ViewportHeight) * 0.5) + MainDevice.PanBoundaryMargin
            var NewOffsetY : float = OffsetY - MainDevice.PanSpeed
            if (NewOffsetY < -MaxOffsetY):
                set NewOffsetY = -MaxOffsetY
            set OffsetY = NewOffsetY
            UpdateControlStates()
            RenderContentLayer()

    # Seta para esquerda (◀): desloca a visualização para a esquerda no documento (imagem move para a direita)
    HandleLeft():void=
        FittedSize := MainDevice.GetFittedDimensions()
        DocWidth := FittedSize.X * CurrentScale
        if (DocWidth > MainDevice.ViewportWidth):
            MaxOffsetX := ((DocWidth - MainDevice.ViewportWidth) * 0.5) + MainDevice.PanBoundaryMargin
            var NewOffsetX : float = OffsetX + MainDevice.PanSpeed
            if (NewOffsetX > MaxOffsetX):
                set NewOffsetX = MaxOffsetX
            set OffsetX = NewOffsetX
            UpdateControlStates()
            RenderContentLayer()

    # Seta para direita (▶): desloca a visualização para a direita no documento (imagem move para a esquerda)
    HandleRight():void=
        FittedSize := MainDevice.GetFittedDimensions()
        DocWidth := FittedSize.X * CurrentScale
        if (DocWidth > MainDevice.ViewportWidth):
            MaxOffsetX := ((DocWidth - MainDevice.ViewportWidth) * 0.5) + MainDevice.PanBoundaryMargin
            var NewOffsetX : float = OffsetX - MainDevice.PanSpeed
            if (NewOffsetX < -MaxOffsetX):
                set NewOffsetX = -MaxOffsetX
            set OffsetX = NewOffsetX
            UpdateControlStates()
            RenderContentLayer()

    # Alterna entre o modo de visualização da imagem e a leitura do texto transcrito.
    # Ao entrar na leitura, zoom e pan voltam ao padrão para a vinheta cobrir o documento inteiro.
    HandleToggleRead():void=
        if (IsReadingMode?):
            set IsReadingMode = false
            if (Btn := BtnToggleRead?):
                Btn.SetLabel(MakeUIString("Read Document"))
        else:
            set IsReadingMode = true
            set CurrentScale = 1.0
            set OffsetX = 0.0
            set OffsetY = 0.0
            if (Btn := BtnToggleRead?):
                Btn.SetLabel(MakeUIString("View Document"))
        UpdateControlStates()
        RenderContentLayer()

    # --- CALCULA E AJUSTA OS LIMITES MATEMÁTICOS DE PAN E ZOOM ---

    ClampOffsets():void=
        FittedSize := MainDevice.GetFittedDimensions()
        DocWidth := FittedSize.X * CurrentScale
        DocHeight := FittedSize.Y * CurrentScale

        if (DocWidth <= MainDevice.ViewportWidth):
            set OffsetX = 0.0
        else:
            MaxOffsetX := ((DocWidth - MainDevice.ViewportWidth) * 0.5) + MainDevice.PanBoundaryMargin
            if (OffsetX > MaxOffsetX):
                set OffsetX = MaxOffsetX
            else if (OffsetX < -MaxOffsetX):
                set OffsetX = -MaxOffsetX

        if (DocHeight <= MainDevice.ViewportHeight):
            set OffsetY = 0.0
        else:
            MaxOffsetY := ((DocHeight - MainDevice.ViewportHeight) * 0.5) + MainDevice.PanBoundaryMargin
            if (OffsetY > MaxOffsetY):
                set OffsetY = MaxOffsetY
            else if (OffsetY < -MaxOffsetY):
                set OffsetY = -MaxOffsetY

    # Atualiza o estado (habilitado/desabilitado/oculto) de cada seta e botão de zoom
    UpdateControlStates():void=
        if (IsReadingMode?):
            # No modo de leitura, oculta os botões de pan e zoom para manter o foco na transcrição
            SetButtonState(BtnLeft, false, true)
            SetButtonState(BtnRight, false, true)
            SetButtonState(BtnUp, false, true)
            SetButtonState(BtnDown, false, true)
            SetButtonState(BtnZoomIn, false, true)
            SetButtonState(BtnZoomOut, false, true)
        else:
            FittedSize := MainDevice.GetFittedDimensions()
            DocWidth := FittedSize.X * CurrentScale
            DocHeight := FittedSize.Y * CurrentScale

            var CanZoomIn : logic = false
            if (CurrentScale < (MainDevice.MaxScale - 0.01)):
                set CanZoomIn = true

            var CanZoomOut : logic = false
            if (CurrentScale > (MainDevice.MinScale + 0.01)):
                set CanZoomOut = true

            SetButtonState(BtnZoomIn, CanZoomIn, false)
            SetButtonState(BtnZoomOut, CanZoomOut, false)

            if (DocWidth <= MainDevice.ViewportWidth):
                SetButtonState(BtnLeft, false, false)
                SetButtonState(BtnRight, false, false)
            else:
                MaxOffsetX := ((DocWidth - MainDevice.ViewportWidth) * 0.5) + MainDevice.PanBoundaryMargin
                var CanPanLeft : logic = false
                if (OffsetX < (MaxOffsetX - 1.0)):
                    set CanPanLeft = true
                var CanPanRight : logic = false
                if (OffsetX > (-MaxOffsetX + 1.0)):
                    set CanPanRight = true
                SetButtonState(BtnLeft, CanPanLeft, false)
                SetButtonState(BtnRight, CanPanRight, false)

            if (DocHeight <= MainDevice.ViewportHeight):
                SetButtonState(BtnUp, false, false)
                SetButtonState(BtnDown, false, false)
            else:
                MaxOffsetY := ((DocHeight - MainDevice.ViewportHeight) * 0.5) + MainDevice.PanBoundaryMargin
                var CanPanUp : logic = false
                if (OffsetY < (MaxOffsetY - 1.0)):
                    set CanPanUp = true
                var CanPanDown : logic = false
                if (OffsetY > (-MaxOffsetY + 1.0)):
                    set CanPanDown = true
                SetButtonState(BtnUp, CanPanUp, false)
                SetButtonState(BtnDown, CanPanDown, false)

    # Desabilitado = visível e apagado. ForceCollapse (modo leitura) = escondido.
    SetButtonState(TargetButton: ?nbn_slot_button, IsActive: logic, ForceCollapse: logic):void=
        if (Btn := TargetButton?):
            Btn.SetEnabled(IsActive)
            if (ForceCollapse?):
                Btn.Widget.SetVisibility(widget_visibility.Collapsed)
            else if (not IsActive? and MainDevice.CollapseInactiveButtons?):
                Btn.Widget.SetVisibility(widget_visibility.Collapsed)
            else:
                Btn.Widget.SetVisibility(widget_visibility.Visible)

    # --- RENDERIZAÇÃO DA CAMADA DE CONTEÚDO (MUTÁVEL) ---

    RenderContentLayer():void=
        if (PlayerUI := GetPlayerUI[AssociatedPlayer]):
            if (OldContent := UIContentCanvas?):
                PlayerUI.RemoveWidget(OldContent)

            Backdrop := color_block:
                DefaultColor := MakeColorFromHex("#050508")
                DefaultOpacity := 0.88
                DefaultDesiredSize := vector2{X := MainDevice.ViewportWidth, Y := MainDevice.ViewportHeight}

            BackdropSlot := canvas_slot:
                Widget := Backdrop
                Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 1.0, Y := 1.0}}
                Offsets := margin{Left := 0.0, Top := 0.0, Right := 0.0, Bottom := 0.0}

            var CanvasSlots : []canvas_slot = array{BackdropSlot}
            FittedSize := MainDevice.GetFittedDimensions()
            DocSize := vector2{X := FittedSize.X * CurrentScale, Y := FittedSize.Y * CurrentScale}

            if (ResolvedTexture := ActiveTexture?):
                ImageSlot := canvas_slot:
                    Widget := texture_block{DefaultImage := ResolvedTexture, DefaultDesiredSize := DocSize}
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.5}, Maximum := vector2{X := 0.5, Y := 0.5}}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    Offsets := margin{Left := OffsetX, Top := OffsetY, Right := 0.0, Bottom := 0.0}
                    SizeToContent := true
                set CanvasSlots = CanvasSlots + array{ImageSlot}
            else if (not IsReadingMode?):
                set CanvasSlots = CanvasSlots + array{CreatePlaceholderNoticeSlot()}

            if (IsReadingMode?):
                # Vinheta: uma única textura esticada exatamente no tamanho do documento.
                # O degradê chega a 0% de opacidade justo na borda da imagem.
                VignetteSize := GetReadingAreaSize(DocSize)
                VignetteSlot := canvas_slot:
                    Widget := texture_block{DefaultImage := T_UI_ReadingVignette, DefaultDesiredSize := VignetteSize}
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.5}, Maximum := vector2{X := 0.5, Y := 0.5}}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    Offsets := margin{Left := 0.0, Top := 0.0, Right := 0.0, Bottom := 0.0}
                    SizeToContent := true
                set CanvasSlots = CanvasSlots + array{VignetteSlot, CreateReadingCardSlot(VignetteSize)}

            NewContentCanvas := canvas:
                Slots := CanvasSlots
            PlayerUI.AddWidget(NewContentCanvas, player_ui_slot{ZOrder := 50})
            set UIContentCanvas = option{NewContentCanvas}

    # Área de leitura: o próprio documento, com mínimo para o texto não ficar espremido
    GetReadingAreaSize(DocSize : vector2) : vector2 =
        var W : float = DocSize.X
        var H : float = DocSize.Y
        if (W < 760.0):
            set W = 760.0
        if (H < 560.0):
            set H = 560.0
        vector2{X := W, Y := H}

    # Título + linhas da transcrição, direto sobre a vinheta (sem caixa)
    CreateReadingCardSlot(AreaSize : vector2):canvas_slot=
        # Texto ocupa a parte central da vinheta, onde ela é totalmente opaca
        var TextWidth : float = AreaSize.X * 0.62
        if (TextWidth > 900.0):
            set TextWidth = 900.0

        TitleWidget := text_block:
            DefaultText := MakeUIString(MainDevice.DocumentTitle)
            DefaultTextColor := MakeColorFromHex("#d9bf98")
            DefaultTextSize := 30.0
            DefaultJustification := text_justification.Center
            AutoWrap := true
            WrapWidth := TextWidth

        Separator := color_block:
            DefaultColor := MakeColorFromHex("#b0102a")
            DefaultOpacity := 0.85
            DefaultDesiredSize := vector2{X := 220.0, Y := 3.0}

        var TextStackSlots : []stack_box_slot = array{
            stack_box_slot{Widget := TitleWidget, HorizontalAlignment := horizontal_alignment.Center, Padding := margin{Bottom := 12.0}},
            stack_box_slot{Widget := Separator, HorizontalAlignment := horizontal_alignment.Center, Padding := margin{Bottom := 22.0}}
        }

        for (Line : MainDevice.DocumentLines):
            LineWidget := text_block:
                DefaultText := MakeUIString(Line)
                DefaultTextColor := MakeColorFromHex("#f3e7cf")
                DefaultTextSize := 19.0
                DefaultJustification := text_justification.Left
                AutoWrap := true
                WrapWidth := TextWidth
            set TextStackSlots = TextStackSlots + array{
                stack_box_slot{Widget := LineWidget, HorizontalAlignment := horizontal_alignment.Left, Padding := margin{Top := 6.0, Bottom := 6.0}}
            }

        return canvas_slot:
            Widget := stack_box{Orientation := orientation.Vertical, Slots := TextStackSlots}
            Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.5}, Maximum := vector2{X := 0.5, Y := 0.5}}
            Alignment := vector2{X := 0.5, Y := 0.5}
            Offsets := margin{Left := 0.0, Top := 0.0, Right := 0.0, Bottom := 0.0}
            SizeToContent := true

    # Constrói um aviso informativo se nenhuma textura foi configurada para o ImageID
    CreatePlaceholderNoticeSlot():canvas_slot=
        NoticeTitle := text_block:
            DefaultText := MakeUIString(MainDevice.DocumentTitle)
            DefaultTextColor := MakeColorFromHex("#d9bf98")
            DefaultTextSize := 26.0
            DefaultJustification := text_justification.Center

        NoticeText := text_block:
            DefaultText := MakeUIString("Press Read Document to see what is written here.")
            DefaultTextColor := MakeColorFromHex("#f3e7cf")
            DefaultTextSize := 17.0
            DefaultJustification := text_justification.Center
            AutoWrap := true
            WrapWidth := 560.0

        NoticeStack := stack_box:
            Orientation := orientation.Vertical
            Slots := array{
                stack_box_slot{Widget := NoticeTitle, Padding := margin{Bottom := 16.0}},
                stack_box_slot{Widget := NoticeText}
            }

        return canvas_slot:
            Widget := NoticeStack
            Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.5}, Maximum := vector2{X := 0.5, Y := 0.5}}
            Alignment := vector2{X := 0.5, Y := 0.5}
            Offsets := margin{Left := 0.0, Top := 0.0, Right := 0.0, Bottom := 0.0}
            SizeToContent := true

    # --- RENDERIZAÇÃO DA CAMADA DE CONTROLES (ESTÁTICO & INPUT SEQUESTRADO) ---

    RenderControlsLayer():void=
        if (PlayerUI := GetPlayerUI[AssociatedPlayer]):
            if (OldControls := UIControlsCanvas?):
                PlayerUI.RemoveWidget(OldControls)

            NewBtnLeft := MakeNbNSlotButton(MakeUIString("◀"))
            NewBtnUp := MakeNbNSlotButton(MakeUIString("▲"))
            NewBtnDown := MakeNbNSlotButton(MakeUIString("▼"))
            NewBtnRight := MakeNbNSlotButton(MakeUIString("▶"))
            NewBtnZoomIn := MakeNbNSlotButton(MakeUIString("+"))
            NewBtnZoomOut := MakeNbNSlotButton(MakeUIString("-"))
            # Botão de leitura: estética do WB_Close_Details_Button (claro, texto preto)
            NewBtnToggle := MakeNbNTextButton(MakeUIString("Read Document"), "#e8fffd", "#b9d6d3")
            # Sair: vermelho, no fim da barra de botões (fácil de alcançar no controle).
            # Esc / bolinha do controle também fecham (modal_ui_coordinator).
            NewBtnClose := MakeNbNTextButton(MakeUIString("Exit"), "#ff0000", "#b00000")

            set BtnLeft = option{NewBtnLeft}
            set BtnUp = option{NewBtnUp}
            set BtnDown = option{NewBtnDown}
            set BtnRight = option{NewBtnRight}
            set BtnZoomIn = option{NewBtnZoomIn}
            set BtnZoomOut = option{NewBtnZoomOut}
            set BtnToggleRead = option{NewBtnToggle}

            spawn{ ListenSlot(NewBtnLeft, HandleLeft) }
            spawn{ ListenSlot(NewBtnUp, HandleUp) }
            spawn{ ListenSlot(NewBtnDown, HandleDown) }
            spawn{ ListenSlot(NewBtnRight, HandleRight) }
            spawn{ ListenSlot(NewBtnZoomIn, HandleZoomIn) }
            spawn{ ListenSlot(NewBtnZoomOut, HandleZoomOut) }
            spawn{ ListenText(NewBtnToggle, HandleToggleRead) }
            spawn{ ListenClose(NewBtnClose) }

            NavigationBox := stack_box:
                Orientation := orientation.Horizontal
                Slots := array:
                    stack_box_slot{Widget := NewBtnLeft.Widget, VerticalAlignment := vertical_alignment.Center, Padding := margin{Right := 10.0}}
                    stack_box_slot{Widget := NewBtnUp.Widget, VerticalAlignment := vertical_alignment.Center, Padding := margin{Right := 10.0}}
                    stack_box_slot{Widget := NewBtnDown.Widget, VerticalAlignment := vertical_alignment.Center, Padding := margin{Right := 10.0}}
                    stack_box_slot{Widget := NewBtnRight.Widget, VerticalAlignment := vertical_alignment.Center, Padding := margin{Right := 32.0}}
                    stack_box_slot{Widget := NewBtnZoomIn.Widget, VerticalAlignment := vertical_alignment.Center, Padding := margin{Right := 10.0}}
                    stack_box_slot{Widget := NewBtnZoomOut.Widget, VerticalAlignment := vertical_alignment.Center, Padding := margin{Right := 32.0}}
                    stack_box_slot{Widget := NewBtnToggle.Widget, VerticalAlignment := vertical_alignment.Center, Padding := margin{Right := 32.0}}
                    stack_box_slot{Widget := NewBtnClose.Widget, VerticalAlignment := vertical_alignment.Center}

            ControlsCanvas := canvas:
                Slots := array:
                    canvas_slot:
                        Widget := NavigationBox
                        Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.95}, Maximum := vector2{X := 0.5, Y := 0.95}}
                        Alignment := vector2{X := 0.5, Y := 1.0}
                        SizeToContent := true

            # ZOrder 51 e captura de todos os inputs (confinamento de avatar)
            PlayerUI.AddWidget(ControlsCanvas, player_ui_slot{ZOrder := 51, InputMode := ui_input_mode.All})
            set UIControlsCanvas = option{ControlsCanvas}

    # Desalocação completa e reversão do sequestro de input
    TerminateSession():void=
        SessionEnded.Signal()
        if (PlayerUI := GetPlayerUI[AssociatedPlayer]):
            if (OldContent := UIContentCanvas?):
                PlayerUI.RemoveWidget(OldContent)
            if (OldControls := UIControlsCanvas?):
                PlayerUI.RemoveWidget(OldControls)

        set UIContentCanvas = false
        set UIControlsCanvas = false
        set BtnZoomIn = false
        set BtnZoomOut = false
        set BtnUp = false
        set BtnDown = false
        set BtnLeft = false
        set BtnRight = false
        set BtnToggleRead = false

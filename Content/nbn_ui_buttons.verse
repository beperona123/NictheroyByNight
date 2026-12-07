# -------------------------------------------------------------------------------------------------
# Projeto: Nitcheroy By Night (Fortnite / UEFN)
# Script: nbn_ui_buttons.verse
# Descrição: Wrappers dos botões UMG do jogo (WB_NbN_TextButton / WB_NbN_SlotButton).
#            Cada botão tem 3 estados visuais: normal, apertado (rápido, no clique) e desabilitado.
#            O texto do botão sempre vem do código (message localizável), nunca de textura.
# -------------------------------------------------------------------------------------------------

using { /Verse.org/Simulation }
using { /Verse.org/Colors }
using { /UnrealEngine.com/Temporary/UI }
using { UserInterfaces }

# Tempo (s) que o botão fica no estado "apertado" antes de voltar ao normal.
NbNButtonPressTime : float = 0.12

# Botão retangular com texto (mesma estética do WB_Close_Details_Button).
nbn_text_button := class:
    Widget : WB_NbN_TextButton
    NormalColor : color
    PressedColor : color
    DisabledColor : color = MakeColorFromHex("#5b6463")

    var Enabled : logic = true
    var IsPressing : logic = false

    Init(Label : message) : nbn_text_button =
        set Widget.Label = Label
        ApplyIdle()
        Self

    SetLabel(Label : message) : void =
        set Widget.Label = Label

    SetEnabled(E : logic) : void =
        set Enabled = E
        if (not IsPressing?):
            ApplyIdle()

    ApplyIdle() : void =
        if (Enabled?):
            set Widget.FaceColor = color_alpha{Color := NormalColor, A := 1.0}
            set Widget.ShadowOpacity = 1.0
            set Widget.ContentOpacity = 1.0
        else:
            set Widget.FaceColor = color_alpha{Color := DisabledColor, A := 1.0}
            set Widget.ShadowOpacity = 0.0
            set Widget.ContentOpacity = 0.45

    # Espera o próximo clique válido (ignora cliques com o botão desabilitado) e toca a animação.
    AwaitClick()<suspends> : void =
        loop:
            Widget.ReturnOnClick.Await()
            if (Enabled?):
                spawn{ PlayPress() }
                break

    PlayPress()<suspends> : void =
        set IsPressing = true
        set Widget.FaceColor = color_alpha{Color := PressedColor, A := 1.0}
        set Widget.ShadowOpacity = 0.0
        Sleep(NbNButtonPressTime)
        set IsPressing = false
        ApplyIdle()

MakeNbNTextButton(Label : message, NormalHex : string, PressedHex : string) : nbn_text_button =
    Btn := nbn_text_button:
        Widget := WB_NbN_TextButton{FaceColor := color_alpha{Color := MakeColorFromHex(NormalHex), A := 1.0}}
        NormalColor := MakeColorFromHex(NormalHex)
        PressedColor := MakeColorFromHex(PressedHex)
    Btn.Init(Label)

# Botão quadrado no estilo dos slots do inventário (setas de pan, zoom).
nbn_slot_button := class:
    Widget : WB_NbN_SlotButton

    var Enabled : logic = true
    var IsPressing : logic = false

    Init(Label : message) : nbn_slot_button =
        set Widget.Label = Label
        ApplyIdle()
        Self

    SetEnabled(E : logic) : void =
        set Enabled = E
        if (not IsPressing?):
            ApplyIdle()

    ApplyIdle() : void =
        set Widget.NormalOpacity = 1.0
        set Widget.PressedOpacity = 0.0
        if (Enabled?):
            set Widget.RootOpacity = 1.0
        else:
            set Widget.RootOpacity = 0.3

    AwaitClick()<suspends> : void =
        loop:
            Widget.ReturnOnClick.Await()
            if (Enabled?):
                spawn{ PlayPress() }
                break

    PlayPress()<suspends> : void =
        set IsPressing = true
        set Widget.NormalOpacity = 0.0
        set Widget.PressedOpacity = 1.0
        Sleep(NbNButtonPressTime)
        set IsPressing = false
        ApplyIdle()

MakeNbNSlotButton(Label : message) : nbn_slot_button =
    Btn := nbn_slot_button:
        Widget := WB_NbN_SlotButton{}
    Btn.Init(Label)

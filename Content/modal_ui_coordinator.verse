# Fonte única de tudo que precisa sair da tela enquanto o jogador está ocupado: UIs modais (terminal, inspetor de documento, pinpad, item) e cutscenes.
# No máximo uma UI modal por jogador. Com modal ou cutscene ativa, inventário, HUD de quests, barra da tocha e inputs ficam ocultos só para ESSE jogador
# (Unregister, nunca Disable global) e voltam quando ambas terminam.
# Com modal aberta, a ação Voltar (Esc / B) fecha pelo ForceCloseModal do device dono, o mesmo caminho do botão de fechar.

using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Verse.org/Input }
using { /Verse.org/Input/UI }

# Implementado por todo device com UI modal, para o coordinator forçar o fechamento (jumpscare / game over).
# Deve remover a UI e chamar EndModal, como o botão de fechar.
modal_ui_closer := interface:
    ForceCloseModal(Player:player):void

modal_ui_coordinator := class(creative_device):

    @editable
    InventoryManager : ?inventory_manager_device = false

    @editable
    QuestHud : ?quest_hud_device = false

    @editable
    TorchManager : ?torch_manager_device = false

    @editable
    FlashlightManager : ?flashlight_manager_device = false

    @editable
    StoreDevice : ?MyTransactionsDevice = false

    # Outro input a ocultar durante modais e cutscenes; precisa de Registered Player Behavior = Require Registered.
    # NÃO adicionar IT_Torch / IT_Inventory / IT_VBucksStore: os managers já os registram só quando permitido.
    @editable
    ExtraInputTriggers : []input_trigger_device = array{}

    # Sinais de início/fim de cutscene (ex: HideHUDTrigger / ShowHUDTrigger). Com instigator afeta só ele; sem, todos
    @editable
    CutsceneStartTrigger : trigger_device = trigger_device{}

    @editable
    CutsceneEndTrigger : trigger_device = trigger_device{}

    var ActiveModal : [player]logic = map{}
    var ActiveCutscene : [player]logic = map{}
    var ActiveCloser : [player]modal_ui_closer = map{}
    # True enquanto uma cutscene sem instigator está ativa (vale também para quem entra depois)
    var GlobalCutscene : logic = false
    var BackSubscriptions : [player]cancelable = map{}

    OnBegin<override>()<suspends>:void=
        GetPlayspace().PlayerAddedEvent().Subscribe(OnPlayerAdded)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerRemoved)
        CutsceneStartTrigger.TriggeredEvent.Subscribe(OnCutsceneStart)
        CutsceneEndTrigger.TriggeredEvent.Subscribe(OnCutsceneEnd)

    IsInModal(Player:player)<transacts>:logic=
        if (Active := ActiveModal[Player], Active?):
            return true
        return false

    IsInCutscene(Player:player)<transacts>:logic=
        if (Active := ActiveCutscene[Player], Active?):
            return true
        return false

    IsSuppressed(Player:player)<transacts>:logic=
        if (IsInModal(Player)? or IsInCutscene(Player)?):
            return true
        return false

    # Retorna false se já há modal aberta ou cutscene em andamento; quem chama não deve abrir a UI
    TryBeginModal(Player:player, Closer:modal_ui_closer):logic=
        if (IsSuppressed(Player)?):
            return false
        if (set ActiveModal[Player] = true) {}
        if (set ActiveCloser[Player] = Closer) {}
        SuppressAll(Player)
        EnableBackToClose(Player)
        return true

    EndModal(Player:player):void=
        if (not IsInModal(Player)?):
            return
        set ActiveModal = RemoveKey(ActiveModal, Player)
        set ActiveCloser = RemoveCloser(ActiveCloser, Player)
        DisableBackToClose(Player)
        if (not IsInCutscene(Player)?):
            RestoreAll(Player)

    # Fecha a modal aberta. O close do device chama EndModal; se não chamar (ou sem closer), o estado é limpo aqui
    ForceCloseModal(Player:player):void=
        if (Closer := ActiveCloser[Player]):
            Closer.ForceCloseModal(Player)
        if (IsInModal(Player)?):
            set ActiveModal = RemoveKey(ActiveModal, Player)
            set ActiveCloser = RemoveCloser(ActiveCloser, Player)
            DisableBackToClose(Player)
            if (not IsInCutscene(Player)?):
                RestoreAll(Player)


    EnableBackToClose(Player:player):void=
        if (PlayerInput := GetPlayerInput[Player]):
            PlayerInput.AddInputMapping(MenuNavigationMapping)
            if (not BackSubscriptions[Player]):
                Sub := PlayerInput.GetInputEvents(Back).TriggerActivationEvent.Subscribe(OnBackPressed)
                if (set BackSubscriptions[Player] = Sub) {}

    DisableBackToClose(Player:player):void=
        if (PlayerInput := GetPlayerInput[Player]):
            PlayerInput.RemoveInputMapping(MenuNavigationMapping)

    # Só pede ao device dono para fechar. Sem limpar estado aqui: o device pode manter a modal de propósito com a UI já removida
    # (ex: terminal durante a cinemática de sucesso), e Voltar não deve restaurar o HUD
    OnBackPressed(Data:tuple(player, logic)):void=
        Player := Data(0)
        if (IsInModal(Player)?, Closer := ActiveCloser[Player]):
            Closer.ForceCloseModal(Player)

    # Chamar antes de tocar o CSD de susto: entra em modo cutscene (tudo oculto) e fecha qualquer modal.
    # O modo cutscene vem primeiro para o fechamento da modal não restaurar o HUD por um instante
    BeginScare(Player:player):void=
        BeginCutsceneFor(Player)
        ForceCloseModal(Player)

    BeginScareForAll():void=
        for (Player : GetPlayspace().GetPlayers()):
            BeginScare(Player)

    EndScare(Player:player):void=
        EndCutsceneFor(Player)

    EndScareForAll():void=
        for (Player : GetPlayspace().GetPlayers()):
            EndScare(Player)


    OnCutsceneStart(MaybeAgent:?agent):void=
        if (Agent := MaybeAgent?, Player := player[Agent]):
            BeginCutsceneFor(Player)
        else:
            set GlobalCutscene = true
            for (Player : GetPlayspace().GetPlayers()):
                BeginCutsceneFor(Player)

    OnCutsceneEnd(MaybeAgent:?agent):void=
        if (Agent := MaybeAgent?, Player := player[Agent]):
            EndCutsceneFor(Player)
        else:
            set GlobalCutscene = false
            for (Player : GetPlayspace().GetPlayers()):
                EndCutsceneFor(Player)

    BeginCutsceneFor(Player:player):void=
        if (IsInCutscene(Player)?):
            return
        if (set ActiveCutscene[Player] = true) {}
        # Modal já ocultou tudo; não ocultar de novo (sobrescreveria o estado salvo do HUD)
        if (not IsInModal(Player)?):
            SuppressAll(Player)
        else:
            # Modo cutscene já ativo: EndModal não restaura o HUD no meio
            ForceCloseModal(Player)

    EndCutsceneFor(Player:player):void=
        if (not IsInCutscene(Player)?):
            return
        set ActiveCutscene = RemoveKey(ActiveCutscene, Player)
        if (not IsInModal(Player)?):
            RestoreAll(Player)


    SuppressAll(Player:player):void=
        if (IM := InventoryManager?):
            IM.SuppressForModal(Player)
        if (QH := QuestHud?):
            QH.HideForModal(Player)
        if (TM := TorchManager?):
            TM.SuppressForModal(Player)
        if (FM := FlashlightManager?):
            FM.SuppressForModal(Player)
        if (SD := StoreDevice?):
            SD.StoreInput.Unregister(Player)
        for (Trig : ExtraInputTriggers):
            Trig.Unregister(Player)

    RestoreAll(Player:player):void=
        for (Trig : ExtraInputTriggers):
            Trig.Register(Player)
        if (SD := StoreDevice?):
            SD.StoreInput.Register(Player)
        if (FM := FlashlightManager?):
            FM.RestoreAfterModal(Player)
        if (TM := TorchManager?):
            TM.RestoreAfterModal(Player)
        if (QH := QuestHud?):
            QH.RestoreAfterModal(Player)
        if (IM := InventoryManager?):
            IM.RestoreAfterModal(Player)


    OnPlayerAdded(Player:player):void=
        if (GlobalCutscene?):
            spawn{SuppressLateJoiner(Player)}

    # Espera os outros managers terminarem o setup de entrada (que registra inputs) antes de ocultar tudo para quem entrou no meio de uma cutscene
    SuppressLateJoiner(Player:player)<suspends>:void=
        Sleep(0.5)
        if (GlobalCutscene?, Player.IsActive[]):
            BeginCutsceneFor(Player)

    OnPlayerRemoved(Player:player):void=
        set ActiveModal = RemoveKey(ActiveModal, Player)
        set ActiveCutscene = RemoveKey(ActiveCutscene, Player)
        set ActiveCloser = RemoveCloser(ActiveCloser, Player)
        if (Sub := BackSubscriptions[Player]):
            Sub.Cancel()
        var KeptSubs : [player]cancelable = map{}
        for (Key -> Value : BackSubscriptions, Key <> Player):
            if (set KeptSubs[Key] = Value) {}
        set BackSubscriptions = KeptSubs

    RemoveCloser(Map:[player]modal_ui_closer, Player:player):[player]modal_ui_closer=
        var NewMap : [player]modal_ui_closer = map{}
        for (Key -> Value : Map, Key <> Player):
            if (set NewMap[Key] = Value) {}
        NewMap

    RemoveKey(Map:[player]logic, Player:player):[player]logic=
        var NewMap : [player]logic = map{}
        for (Key -> Value : Map, Key <> Player):
            if (set NewMap[Key] = Value) {}
        NewMap

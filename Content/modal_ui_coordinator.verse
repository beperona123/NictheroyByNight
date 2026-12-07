# -------------------------------------------------------------------------------------------------
# Project: Nitcheroy By Night (Fortnite / UEFN)
# Script: modal_ui_coordinator.verse
# Description: Single source of truth for everything that must leave the screen while a player is
#              busy: full-screen "modal" UIs (security terminal, document inspector, pinpad, inspect
#              item) AND cutscenes. Guarantees a player has at most one modal UI open and that, while
#              a modal UI or a cutscene is active, the inventory, quest HUD, torch fuel bar and every
#              input trigger (inventory, store, torch, flashlight, extras) are hidden for THAT player
#              only (Unregister, never the global Disable). Everything is restored when both the
#              modal UI and the cutscene are over.
#              While a modal UI is open, the UI "Back" action (Esc / gamepad B-Circle) closes it
#              through the owning device's ForceCloseModal, the same path as its close button.
# -------------------------------------------------------------------------------------------------

using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Verse.org/Input }
using { /Verse.org/Input/UI }

# Implemented by every device that opens a modal UI, so the coordinator can force it closed
# (e.g. when a jumpscare / game over starts). The implementation must remove the UI and call
# EndModal for the player, exactly like its own close button does.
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

    # Any other input trigger to hide during modal UIs and cutscenes. Each must use
    # Registered Player Behavior = Require Registered. Do NOT add IT_Torch / IT_Inventory /
    # IT_VBucksStore here: their managers already register them only when allowed.
    @editable
    ExtraInputTriggers : []input_trigger_device = array{}

    # Cutscene start / end signals (e.g. HideHUDTrigger / ShowHUDTrigger). With an instigator
    # only that player is affected; without one, every player is.
    @editable
    CutsceneStartTrigger : trigger_device = trigger_device{}

    @editable
    CutsceneEndTrigger : trigger_device = trigger_device{}

    var ActiveModal : [player]logic = map{}
    var ActiveCutscene : [player]logic = map{}
    # Device that owns the modal UI each player has open (to force it closed).
    var ActiveCloser : [player]modal_ui_closer = map{}
    # True while a cutscene started without an instigator (affects late joiners too).
    var GlobalCutscene : logic = false
    # Per-player subscription to the UI Back action (created on the first modal, kept until leave).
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

    # Returns false if the player already has a modal UI open or is watching a cutscene;
    # the caller must not open its UI.
    TryBeginModal(Player:player, Closer:modal_ui_closer):logic=
        Print("[QDIAG] Coord TryBeginModal")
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

    # Closes whatever modal UI the player has open (document, terminal, pinpad...). The device's
    # own close path calls EndModal; if it doesn't (or there is no closer), the state is cleared here.
    ForceCloseModal(Player:player):void=
        if (Closer := ActiveCloser[Player]):
            Closer.ForceCloseModal(Player)
        if (IsInModal(Player)?):
            set ActiveModal = RemoveKey(ActiveModal, Player)
            set ActiveCloser = RemoveCloser(ActiveCloser, Player)
            DisableBackToClose(Player)
            if (not IsInCutscene(Player)?):
                RestoreAll(Player)

    # --- Back (Esc / gamepad B-Circle) closes the open modal UI ---

    EnableBackToClose(Player:player):void=
        if (PlayerInput := GetPlayerInput[Player]):
            PlayerInput.AddInputMapping(MenuNavigationMapping)
            if (not BackSubscriptions[Player]):
                Sub := PlayerInput.GetInputEvents(Back).TriggerActivationEvent.Subscribe(OnBackPressed)
                if (set BackSubscriptions[Player] = Sub) {}

    DisableBackToClose(Player:player):void=
        if (PlayerInput := GetPlayerInput[Player]):
            PlayerInput.RemoveInputMapping(MenuNavigationMapping)

    # Only asks the owning device to close (same path as its close button). No fallback state
    # clearing here: a device may keep the modal on purpose with its UI already gone (e.g. the
    # security terminal during its success cinematic), and Back must not restore the HUD then.
    OnBackPressed(Data:tuple(player, logic)):void=
        Player := Data(0)
        if (IsInModal(Player)?, Closer := ActiveCloser[Player]):
            Closer.ForceCloseModal(Player)

    # --- Jumpscares / game over ---
    # Call before playing a scare CSD: enters cutscene mode (inventory, quest HUD, torch bar and
    # inputs hidden) and closes any modal UI. Cutscene mode comes first so closing the modal
    # does not briefly restore the HUD.
    BeginScare(Player:player):void=
        BeginCutsceneFor(Player)
        ForceCloseModal(Player)

    BeginScareForAll():void=
        for (Player : GetPlayspace().GetPlayers()):
            BeginScare(Player)

    # Call when the scare is over and the player is back at the checkpoint.
    EndScare(Player:player):void=
        EndCutsceneFor(Player)

    EndScareForAll():void=
        for (Player : GetPlayspace().GetPlayers()):
            EndScare(Player)

    # --- Cutscenes ---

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
        Print("[QDIAG] Coord BeginCutscene inCut={if (IsInCutscene(Player)?) then 1 else 0} modal={if (IsInModal(Player)?) then 1 else 0}")
        if (IsInCutscene(Player)?):
            return
        if (set ActiveCutscene[Player] = true) {}
        # A modal UI already hid everything; don't hide twice (would overwrite saved HUD state).
        if (not IsInModal(Player)?):
            SuppressAll(Player)
        else:
            # Any cutscene / HideHUD trigger closes the open modal UI (document, terminal, pinpad...).
            # Cutscene mode is already set, so EndModal will not restore the HUD in between.
            ForceCloseModal(Player)

    EndCutsceneFor(Player:player):void=
        Print("[QDIAG] Coord EndCutscene inCut={if (IsInCutscene(Player)?) then 1 else 0} modal={if (IsInModal(Player)?) then 1 else 0}")
        if (not IsInCutscene(Player)?):
            return
        set ActiveCutscene = RemoveKey(ActiveCutscene, Player)
        if (not IsInModal(Player)?):
            RestoreAll(Player)

    # --- Hide / restore everything for one player ---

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

    # --- Session ---

    OnPlayerAdded(Player:player):void=
        if (GlobalCutscene?):
            spawn{SuppressLateJoiner(Player)}

    # Waits for the other managers to finish their own join setup (which registers inputs)
    # before hiding everything for a player who joined mid-cutscene.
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

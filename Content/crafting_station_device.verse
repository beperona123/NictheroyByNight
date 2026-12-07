# -------------------------------------------------------------------------------------------------
# Project: Nitcheroy By Night (Fortnite / UEFN)
# Script: crafting_station_device.verse
# Description: Generic recipe station. When CraftButton is used, checks the shared inventory for every
#              ingredient (item Id + quantity). Success: consumes the ingredients, optionally disables
#              the button and fires SuccessTriggers. Failure: shows MissingItemsMessage to that player.
# -------------------------------------------------------------------------------------------------

using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }

crafting_station_device := class(creative_device):

    @editable
    InventoryManager : inventory_manager_device = inventory_manager_device{}

    @editable
    CraftButton : button_device = button_device{}

    # Parallel arrays: IngredientQuantities[i] is required of IngredientIds[i] (missing quantity = 1).
    @editable
    IngredientIds : []string = array{}

    @editable
    IngredientQuantities : []int = array{}

    @editable
    ConsumeIngredients : logic = true

    @editable
    DisableButtonOnSuccess : logic = true

    @editable
    SuccessTriggers : []trigger_device = array{}

    @editable
    SuccessTrigger1 : trigger_device = trigger_device{}

    @editable
    MissingItemsMessage : hud_message_device = hud_message_device{}

    var HasCrafted : logic = false

    OnBegin<override>()<suspends>:void=
        CraftButton.InteractedWithEvent.Subscribe(OnCraftPressed)

    # Checkpoint/reset: allows crafting again. Re-enabling the button is up to the caller.
    ResetCraft<public>():void=
        set HasCrafted = false

    OnCraftPressed(Agent : agent):void=
        if (HasCrafted? and DisableButtonOnSuccess?):
            return

        Requirements := for (Index -> ItemId : IngredientIds):
            Quantity := if (Q := IngredientQuantities[Index]) then Q else 1
            (ItemId, Quantity)

        HasAllIngredients := InventoryManager.HasItems(Requirements)
        if (HasAllIngredients?):
            set HasCrafted = true
            if (ConsumeIngredients?):
                InventoryManager.ConsumeItems(IngredientIds)
            if (DisableButtonOnSuccess?):
                CraftButton.Disable()
            SuccessTrigger1.Trigger(Agent)
            for (SuccessTrigger : SuccessTriggers):
                SuccessTrigger.Trigger(Agent)
        else:
            Print("[HUDMSG_DIAG] crafting: MissingItemsMessage.Show")
            MissingItemsMessage.Show(Agent)

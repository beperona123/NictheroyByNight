# Estação de receita genérica. Ao usar CraftButton, confere o inventário compartilhado (Id + quantidade).
# Sucesso: consome os ingredientes, pode desabilitar o botão e dispara SuccessTriggers. Falha: mostra MissingItemsMessage.

using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }

crafting_station_device := class(creative_device):

    @editable
    InventoryManager : inventory_manager_device = inventory_manager_device{}

    @editable
    CraftButton : button_device = button_device{}

    # Arrays paralelos: IngredientQuantities[i] vale para IngredientIds[i] (ausente = 1)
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

    # Reset de checkpoint: libera craftar de novo; reabilitar o botão fica com quem chama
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
            MissingItemsMessage.Show(Agent)

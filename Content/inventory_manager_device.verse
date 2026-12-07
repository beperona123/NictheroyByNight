 using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/UI }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/Assets }
using { /Verse.org/Colors }
using { /Verse.org/Input } 
using { /Verse.org/Input/UI } 
using { UserInterfaces }



inventory_close_handler := class:
    Manager : inventory_manager_device
    HandleClick(Message : widget_message) : void =
        Manager.CloseInventory(Message)

slot_ui_elements := class:
    Background : texture_block
    Description : overlay

player_ui_state := class:
    MainCanvas : canvas
    SlotsElements : []slot_ui_elements

# ---------------------------------------------------------
# 1. EDITABLE ITEM DEFINITION WITH ARRAYS FOR MULTI-USE
# ---------------------------------------------------------
editable_inventory_item := class<concrete>:
    @editable Id : string = ""
    @editable Titles : []string = array{}
    @editable Descriptions : []string = array{}
    
    @editable UseButtonSystem : logic = false

    @editable IsStackable : logic = false
    
    @editable CollectTriggers : []trigger_device = array{}
    @editable UseTriggers : []trigger_device = array{}
    
    @editable CollectButtons : []button_device = array{}
    @editable UseButtons : []button_device = array{}


# ---------------------------------------------------------
# RUNTIME INVENTORY ITEM
# ---------------------------------------------------------
inventory_item := class:
    Id : string
    Titles : []string
    Descriptions : []string
    ItemTexture : texture
    UseButtonSystem : logic
    CollectTriggers : []trigger_device
    UseTriggers : []trigger_device
    CollectButtons : []button_device
    UseButtons : []button_device
    IsStackable : logic
    var Quantity : int = 1


# Copy of the shared inventory by value (Quantity is mutable), used by guard checkpoints.
inventory_snapshot := class:
    ItemIds : []string
    Quantities : []int
    TapeIds : []string
    CollectCounts : [string]int

tape_item := class<concrete>:
    @editable Id : string = ""
    @editable Name : string = ""
    @editable CollectTriggers : []trigger_device = array{}
    @editable UseTriggers : []trigger_device = array{}
    @editable CollectButtons : []button_device = array{}
    @editable UseButtons : []button_device = array{}

item_trigger_handler := class:
    Manager : inventory_manager_device
    Item : inventory_item

    OnTriggerCollect(AgentOpt : ?agent) : void =
        #Print("Trying to Collect Item via Trigger")
        if (Agent := AgentOpt?):
            Manager.CollectItem(Item)

    OnTriggerUse(AgentOpt : ?agent) : void =
        #Print("Trying to Use Item via Trigger")
        if (Agent := AgentOpt?):
            Manager.UseItem(Item)

    OnButtonCollect(Agent : agent) : void =
        #Print("Trying to Collect Item via Button")
        Manager.CollectItem(Item)

    OnButtonUse(Agent : agent) : void =
        #Print("Trying to Use Item via Button")
        Manager.UseItem(Item)

tape_trigger_handler := class:
    Manager : inventory_manager_device
    Tape : tape_item

    OnButtonCollect(Agent : agent) : void =
        #Print("Tentando coletar Tape via Bot  o")
        Manager.CollectTape(Tape)

    OnButtonUse(Agent : agent) : void =
        #Print("Tentando usar Tape via Bot  o")
        Manager.UseTape(Tape)

    OnTriggerUse(AgentOpt : ?agent) : void =
        #Print("Tentando usar Tape via Trigger")
        if (Agent := AgentOpt?):
            Manager.UseTape(Tape)

    OnTriggerCollect(AgentOpt : ?agent) : void =
        #Print("Tentando coletar Tape via Trigger")
        if (Agent := AgentOpt?):
            Manager.CollectTape(Tape)

inventory_slot_handler := class:
    Manager : inventory_manager_device
    SlotIndex : int

    HandleClick(Message : widget_message) : void =
        # Agora o clique abre a tela de detalhes do item
        Manager.ShowItemDetails(Message.Player, SlotIndex)
    
    HandleHighlight(Message : widget_message) : void =
        Manager.OnSlotHovered(Message, SlotIndex, true)

    HandleUnhighlight(Message : widget_message) : void =
        Manager.OnSlotHovered(Message, SlotIndex, false)
    
inventory_manager_device := class(creative_device):

    @editable InventoryTrigger : input_trigger_device = input_trigger_device{}

    @editable DisableInventoryTriggerDevice: trigger_device = trigger_device{}

    @editable EnableInventoryTriggerDevice : trigger_device = trigger_device{}
    
    @editable ConfiguredItems : []editable_inventory_item = array{}
    @editable StartingInventoryFlags : []logic = array{}


    @editable AllTapes : []tape_item = array{}
    
    @editable ItemHUDMessage : hud_message_device = hud_message_device{}


    # --- CONFIGURA    ES DE DIMENSAO DO BACKGROUND ---
    @editable BGWidth : float = 1100.0
    @editable BGHeight : float = 650.0

    # --- EQUA  AO MATEM  TICA DE VERTICAL PADDING & HEADER ---
    @editable HeaderPaddingTop : float = 80.0       # Espa  o do topo at   o texto do Invent  rio
    @editable HeaderButtonPaddingRight : float = 120.0 #Espa  o da direita at   o bot  o X e de voltar
    @editable HeaderHeight : float = 50.0           # Altura reservada para o T  tulo e o bot  o X
    @editable SlotsGapFromHeader : float = 40.0     # Espa  o entre o Header e o in  cio do SlotsStack
    @editable VerticalPaddingBottom : float = 50.0  # Respiro na parte de baixo do fundo

    # --- AJUSTES DO GRID DE SLOTS (RESPONSIVO) ---G
    @editable MaxItemsPerRow : int = 5              # Limite de itens enfileirados horizontalmente
    @editable SlotPaddingHorizontal : float = 2.0   # Dist  ncia horizontal entre os cart  es de itens
    @editable SlotPaddingVertical : float = 5.0     # Dist  ncia vertical entre linhas (se houver mais de 5 itens)
    @editable MaxIndividualSlotSize : float = 250.0  # Tamanho m  ximo de seguran  a que um slot pode ter
    @editable ItemImageSizePercentage : float = 0.6  # Propor    o da imagem em rela    o ao tamanho total do slot (60%)
    
    var ItemTextures : []texture = array{}

    TextTitle<localizes> : message = "INVENTORY"
    TextEmpty<localizes> : message = "No items to show."
    TextClose<localizes> : message = "X"
    TextBack<localizes> : message = "<-"

    HUDTextCollected<localizes>(ItemName : string) : message = "{ItemName} collected!"
    HUDTextUsed<localizes>(ItemName : string) : message = "{ItemName} used!"

    var PlayerUIs : [player]?player_ui_state = map{}
    var PlayerSelectedSlot : [player]int = map{}

    var AllItems : []inventory_item = array{}
    var SharedInventory : []inventory_item = array{}
    var TapeSharedInventory : []tape_item = array{}
    var PlayerDetailUIs : [player]canvas = map{}
    var ModalSuppressed : [player]logic = map{}

    # ADDED: Global tracking of how many times each item ID has been collected
    var ItemCollectCounts : [string]int = map{}

    OnBegin<override>()<suspends> : void =
        #Print("Inventory Manager Script Working")

        # Indexed by ConfiguredItems position, not by item Id.
        set ItemTextures = array{
            T_fuelCanister_512,       # 0: Gas Canister
            T_floorJack_512,          # 1: Car Jack
            T_RustyKey_512,           # 2: Rusty Key
            T_Crowbar_512,            # 3: Crowbar
            T_SpareButton_512,        # 4: Spare Button (radio PLAY key)
            T_BluePen_512,            # 5: Blue Pen (Bic)
            T_BucketHammerNails_512,  # 6: Bucket, Hammer and Nails
            T_WoodPlanks_512,         # 7: Wood Planks
            T_Fuse_512,               # 8: Fuse
            T_CursedArtifact_512,     # 9: Cursed Artifact
            T_Rose_512,               # 10: Rose
            T_AncientKey_512,         # 11: Ancient Key
            T_PhoenixFeather_512,     # 12: Phoenix Feather
            T_VitalEssence_512,       # 13: Vital Essence
            T_Elixir_512,             # 14: Elixir
            T_Tape_512,               # 15: Tape #1 (VHS)
            T_BoltCutter_512,         # 16: Chain Bolt Cutter
            T_BrassKey_512,           # 17: Brass Key (cabin)
            T_RustyKey_512,           # 18: Fallback
            T_RustyKey_512,           # 19: Fallback
            T_RustyKey_512,           # 20: Fallback
            T_RustyKey_512,           # 21: Fallback
            T_RustyKey_512,           # 22: Fallback
            T_BoneKey_512,            # 23: Bone Key (MAC Sanctum Gate)
            T_Saw_512                 # 24: Hand Saw
        }

        for (Index -> EdItem : ConfiguredItems):
            var MaybeRuntimeItem : ?inventory_item = false
            if (Tex := ItemTextures[Index]):
                HasTexItem := inventory_item{
                    Id := EdItem.Id
                    Titles := EdItem.Titles
                    Descriptions := EdItem.Descriptions
                    ItemTexture := Tex
                    UseButtonSystem := EdItem.UseButtonSystem
                    CollectTriggers := EdItem.CollectTriggers
                    UseTriggers := EdItem.UseTriggers
                    CollectButtons := EdItem.CollectButtons
                    UseButtons := EdItem.UseButtons
                    IsStackable := EdItem.IsStackable
                    Quantity := 1 # Come  a sempre com 1
                }

                set MaybeRuntimeItem = option{HasTexItem}
                
            
            else:
                if(Tex:= ItemTextures[0]):
                    #Print("WARNING: No texture found for item at index {Index}. Using fallback texture.")
                    NoTexItem := inventory_item{
                        Id := EdItem.Id
                        Titles := EdItem.Titles
                        Descriptions := EdItem.Descriptions
                        ItemTexture := Tex
                        UseButtonSystem := EdItem.UseButtonSystem
                        CollectTriggers := EdItem.CollectTriggers
                        UseTriggers := EdItem.UseTriggers
                        CollectButtons := EdItem.CollectButtons
                        UseButtons := EdItem.UseButtons
                        IsStackable := EdItem.IsStackable
                        Quantity := 1 # Come  a sempre com 1
                    }

                    set MaybeRuntimeItem = option{NoTexItem}
                else:
                    Print("ERROR: No texture found for item at index {Index}.")
                

            if(Item := MaybeRuntimeItem?):
                set AllItems = AllItems + array{Item}
        # Dentro do seu OnBegin...
        set SharedInventory = array{}


        for (Index -> StartingFlag : StartingInventoryFlags):
            if (StartingFlag?):
                # Usa sua fun    o segura para pegar o item (com fallback para index 0)
                ItemOpt := GetConfiguredItemSafe(Index)
                if (Item := ItemOpt?):
                    
                    # Adiciona ao invent  rio
                    set SharedInventory = SharedInventory + array{Item}
                    
                    # Inicializa a contagem (garante que n  o conte 2x se j   existir)
                    if (set ItemCollectCounts[Item.Id] = 1) {}
            else:
                # Se a flag for false, ele simplesmente ignora e n  o adiciona nada
                #Print("Flag do   ndice {Index} desativada, item n  o adicionado.")


        for (Item : AllItems):
            Handler := item_trigger_handler{Manager := Self, Item := Item}
            
            for (Trigger : Item.CollectTriggers):
                Trigger.TriggeredEvent.Subscribe(Handler.OnTriggerCollect)
            for (Trigger : Item.UseTriggers):
                Trigger.TriggeredEvent.Subscribe(Handler.OnTriggerUse)
                
            for (Button : Item.CollectButtons):
                Button.InteractedWithEvent.Subscribe(Handler.OnButtonCollect)
            for (Button : Item.UseButtons):
                Button.InteractedWithEvent.Subscribe(Handler.OnButtonUse)

        for (Tape : AllTapes):
            TapeHandler := tape_trigger_handler{Manager := Self, Tape := Tape}
            for (Button : Tape.CollectButtons):
                Button.InteractedWithEvent.Subscribe(TapeHandler.OnButtonCollect)
            for (Button : Tape.UseButtons):
                Button.InteractedWithEvent.Subscribe(TapeHandler.OnButtonUse)
            for (Trigger : Tape.CollectTriggers):
                Trigger.TriggeredEvent.Subscribe(TapeHandler.OnTriggerCollect)
            for (Trigger : Tape.UseTriggers):
                Trigger.TriggeredEvent.Subscribe(TapeHandler.OnTriggerUse)

        InventoryTrigger.PressedEvent.Subscribe(OnTriggerPressed)
        DisableInventoryTriggerDevice.TriggeredEvent.Subscribe(DisableInventoryTrigger)
        EnableInventoryTriggerDevice.TriggeredEvent.Subscribe(EnableInventoryTrigger)
        GetPlayspace().PlayerAddedEvent().Subscribe(OnPlayerJoined)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerLeft)
        for (Player : GetPlayspace().GetPlayers()):
            OnPlayerJoined(Player)

    OnPlayerJoined(Player : player) : void =
        if (not PlayerUIs[Player]):
            if (set PlayerUIs[Player] = false) {}
            if (set PlayerSelectedSlot[Player] = -1) {}
        # Require Registered: every player must be registered to see/use the inventory key.
        InventoryTrigger.Register(Player)

    OnPlayerLeft(LeavingPlayer : player) : void =
        var NewUIs : [player]?player_ui_state = map{}
        for (Key -> Value : PlayerUIs, Key <> LeavingPlayer):
            if (set NewUIs[Key] = Value) {}
        set PlayerUIs = NewUIs

        var NewSelected : [player]int = map{}
        for (Key -> Value : PlayerSelectedSlot, Key <> LeavingPlayer):
            if (set NewSelected[Key] = Value) {}
        set PlayerSelectedSlot = NewSelected

        var NewDetails : [player]canvas = map{}
        for (Key -> Value : PlayerDetailUIs, Key <> LeavingPlayer):
            if (set NewDetails[Key] = Value) {}
        set PlayerDetailUIs = NewDetails

        var NewSuppressed : [player]logic = map{}
        for (Key -> Value : ModalSuppressed, Key <> LeavingPlayer):
            if (set NewSuppressed[Key] = Value) {}
        set ModalSuppressed = NewSuppressed

    # ---------------------------------------------------------
    # DYNAMIC ITEM TEXT HELPERS
    # ---------------------------------------------------------
    GetItemTitle(Item : inventory_item) : string =
        var TargetIndex : int = 0
        if (not Item.IsStackable?):
            if (Count := ItemCollectCounts[Item.Id]):
                set TargetIndex = Count - 1
                if (TargetIndex < 0):
                    set TargetIndex = 0

        if (FoundTitle := Item.Titles[TargetIndex]):
            return FoundTitle
        else:
            return Item.Id

    GetItemDescription(Item : inventory_item) : string =
        var TargetIndex : int = 0
        # Mesma l  gica aqui
        if (not Item.IsStackable?):
            if (Count := ItemCollectCounts[Item.Id]):
                set TargetIndex = Count - 1
                if (TargetIndex < 0):
                    set TargetIndex = 0

        if (FoundDesc := Item.Descriptions[TargetIndex]):
            return FoundDesc
        else:
            return ""

    # ---------------------------------------------------------
    # GAMEPLAY LOGIC (COLLECT & USE) WITH HUD NOTIFICATIONS
    # ---------------------------------------------------------


    HasItem(ItemID : string) : logic =
        for (Item : SharedInventory, Item.Id = ItemID):
            return true
        return false

    HasItemCount(ItemID : string, RequiredCount : int) : logic =
        for (Item : SharedInventory, Item.Id = ItemID):
            if (Item.Quantity >= RequiredCount):
                return true
        return false

    # Requirements: (ItemID, RequiredCount) pairs; true only if every one is satisfied.
    HasItems(Requirements : []tuple(string, int)) : logic =
        for (Requirement : Requirements):
            Satisfied := HasItemCount(Requirement(0), Requirement(1))
            if (not Satisfied?):
                return false
        return true
    # Removes each item (the whole stack for stackable items).
    ConsumeItems(ItemIDs : []string) : void =
        for (ItemID : ItemIDs):
            UseItem(ItemID)

    # --- Checkpoint snapshot (guard_area_device) ---

    CaptureSnapshot()<transacts> : inventory_snapshot =
        var Ids : []string = array{}
        var Quantities : []int = array{}
        for (Item : SharedInventory):
            set Ids += array{Item.Id}
            set Quantities += array{Item.Quantity}
        var Tapes : []string = array{}
        for (Tape : TapeSharedInventory):
            set Tapes += array{Tape.Id}
        return inventory_snapshot{ItemIds := Ids, Quantities := Quantities, TapeIds := Tapes, CollectCounts := ItemCollectCounts}

    RestoreSnapshot(Snapshot : inventory_snapshot) : void =
        var NewInventory : []inventory_item = array{}
        for (Index -> Id : Snapshot.ItemIds, Item : AllItems, Item.Id = Id):
            if (Quantity := Snapshot.Quantities[Index]):
                set Item.Quantity = Quantity
            set NewInventory += array{Item}
        set SharedInventory = NewInventory
        var NewTapes : []tape_item = array{}
        for (Id : Snapshot.TapeIds, Tape : AllTapes, Tape.Id = Id):
            set NewTapes += array{Tape}
        set TapeSharedInventory = NewTapes
        set ItemCollectCounts = Snapshot.CollectCounts
        RefreshAllUIs()

    HasTape(TapeID : string) : logic =
        for (Tape : TapeSharedInventory ):
            #Print("Checking for Tape ID: {TapeID}, Found Tape: {Tape.Name}")
            if(Tape.Id = TapeID):
                return true
        return false

    # Per-player lock. IT_Inventory must use Registered Player Behavior = Require Registered.
    # With an instigator only that player is affected; without one, every player is.
    DisableInventoryTrigger(Agent : ?agent):void =
        if (InstigatorAgent := Agent?, Player := player[InstigatorAgent]):
            LockInventoryFor(Player)
        else:
            for (Player : GetPlayspace().GetPlayers()):
                LockInventoryFor(Player)

    EnableInventoryTrigger(Agent : ?agent):void =
        if (InstigatorAgent := Agent?, Player := player[InstigatorAgent]):
            UnlockInventoryFor(Player)
        else:
            for (Player : GetPlayspace().GetPlayers()):
                UnlockInventoryFor(Player)

    LockInventoryFor(Player : player):void =
        # 1. Garante que qualquer tela de detalhes aberta seja fechada
        CloseItemDetails(Player)

        # 2. Se o invent  rio principal estiver aberto, n  s o removemos da tela e limpamos o estado
        if (PlayerUI := GetPlayerUI[Player]):
            if (UIState := PlayerUIs[Player]?):
                PlayerUI.RemoveWidget(UIState.MainCanvas)
                if (set PlayerUIs[Player] = false) {}
                if (set PlayerSelectedSlot[Player] = -1) {}
        InventoryTrigger.Unregister(Player)

    UnlockInventoryFor(Player : player):void =
        # Never re-show the inventory key while a modal UI (terminal, document...) is open.
        if (not IsModalSuppressed(Player)?):
            InventoryTrigger.Register(Player)

    # --- Modal UI coordination (see modal_ui_coordinator.verse) ---

    IsModalSuppressed(Player : player)<transacts>:logic =
        if (Suppressed := ModalSuppressed[Player], Suppressed?):
            return true
        return false

    SuppressForModal(Player : player):void =
        if (set ModalSuppressed[Player] = true) {}
        LockInventoryFor(Player)

    RestoreAfterModal(Player : player):void =
        if (set ModalSuppressed[Player] = false) {}
        UnlockInventoryFor(Player)

    CollectItem(Item : inventory_item) : void =
        #Print("CollectItem called")
        
        # Track the collection times
        var CurrentCount : int = 0
        if (Count := ItemCollectCounts[Item.Id]):
            set CurrentCount = Count
            
        if (set ItemCollectCounts[Item.Id] = CurrentCount + 1) {}

        #Print("Item with ID {Item.Id} collected for the {CurrentCount} time")
        var bFound : logic = false
        for (ExistingItem : SharedInventory, ExistingItem.Id = Item.Id):
            set bFound = true
                # Se achou e    stackable, soma a quantidade
            if (ExistingItem.IsStackable?):
                set ExistingItem.Quantity += 1
                #Print("Item with ID {Item.Id} is stackable and has a quantity of {ExistingItem.Quantity} now.")
            
        if (not bFound?):
            set Item.Quantity = 1 # Garantia de seguran  a
            set SharedInventory = SharedInventory + array{Item}
            #Print("Item with ID {Item.Id} collected for the first time.")
            
        RefreshAllUIs() # Refresh even if already in inventory so the text updates
        
        ItemTitle := GetItemTitle(Item)
        for (Player : GetPlayspace().GetPlayers()):
            ItemHUDMessage.Show(Player, HUDTextCollected(ItemTitle))

    UseItem(Item : inventory_item) : void =
        #Print("UseItem called")
        var bFound : logic = false
        var NewInventory : []inventory_item = array{}
        
        for (ExistingItem : SharedInventory):
            if (ExistingItem.Id = Item.Id):
                set bFound = true
            else:
                set NewInventory = NewInventory + array{ExistingItem}
                
        if (bFound?):
            set SharedInventory = NewInventory
            RefreshAllUIs()
            
            ItemTitle := GetItemTitle(Item)
            for (Player : GetPlayspace().GetPlayers()):
                ItemHUDMessage.Show(Player, HUDTextUsed(ItemTitle))

    CollectTape(Tape : tape_item) : void =
        #Print("CollectTape chamado para: {Tape.Name}")
        
        var bFound : logic = false
        for (ExistingTape : TapeSharedInventory, ExistingTape.Id = Tape.Id):
            set bFound = true
            
        if (not bFound?):
            # Adiciona a fita no invent  rio compartilhado
            set TapeSharedInventory = TapeSharedInventory + array{Tape}
            #Print("Fita {Tape.Name} adicionada com sucesso!")
            
            # Reutiliza o seu HUD Message para mostrar quem coletou a fita
            for (Player : GetPlayspace().GetPlayers()):
                # O HUDTextCollected j   formata "{ItemName} collected!"
                ItemHUDMessage.Show(Player, HUDTextCollected(Tape.Name))
        else:
            Print("A fita {Tape.Name} j   havia sido coletada.")

    UseTape(Tape : tape_item) : void =
        #Print("UseTape chamado para: {Tape.Name}")
        
        var bFound : logic = false
        var NewInventory : []tape_item = array{}
        
        for (ExistingTape : TapeSharedInventory):
            if (ExistingTape.Id = Tape.Id):
                set bFound = true
            else:
                set NewInventory = NewInventory + array{ExistingTape}
                
        if (bFound?):
            set TapeSharedInventory = NewInventory
            RefreshAllUIs()
            
            for (Player : GetPlayspace().GetPlayers()):
                ItemHUDMessage.Show(Player, HUDTextUsed(Tape.Name))
        else:
            Print("A fita {Tape.Name} n  o estava no invent  rio e n  o p  de ser usada.")

    UseItem(ItemID : string) : void =
        #Print("UseItem called")
        var bFound : logic = false
        var NewInventory : []inventory_item = array{}
        var MaybeFoundItem : ?inventory_item = false
        for (ExistingItem : SharedInventory):
            if (ExistingItem.Id = ItemID):
                set bFound = true
                set MaybeFoundItem = option{ExistingItem}
                
            else:
                set NewInventory = NewInventory + array{ExistingItem}
                
        if (bFound?, FoundItem := MaybeFoundItem?):
            set SharedInventory = NewInventory
            RefreshAllUIs()
            ItemTitle := GetItemTitle(FoundItem)
            for (Player : GetPlayspace().GetPlayers()):
                ItemHUDMessage.Show(Player, HUDTextUsed(ItemTitle))

    # ---------------------------------------------------------
    CollectItem(ItemID : string) : void =
        for (Item : AllItems, Item.Id = ItemID):
            CollectItem(Item)
            return

    # UI SYNCHRONIZATION LOGIC & TOGGLE
    # ---------------------------------------------------------

    CloseInventory(Message : widget_message) : void =
        # Limpeza de seguran  a: Se o jogador estiver com a descri    o aberta e clicar no 'X', destru  mos a tela de detalhes primeiro
        CloseItemDetails(Message.Player)
        
        # Depois rodamos o seu fluxo normal de fechar o invent  rio
        ToggleInventory(Message.Player)

    RefreshAllUIs() : void =
        for (Player -> UIStateOpt : PlayerUIs, UIState := UIStateOpt?):
            if (PlayerUI := GetPlayerUI[Player]):
                PlayerUI.RemoveWidget(UIState.MainCanvas)
                
                NewUIState := BuildInventoryCanvas(Player)
                PlayerUI.AddWidget(NewUIState.MainCanvas, player_ui_slot{InputMode := ui_input_mode.All})
                
                if (set PlayerUIs[Player] = option{NewUIState}) {}
                
                var CurrentSelection : int = -1
                if (PrevSel := PlayerSelectedSlot[Player]):
                    set CurrentSelection = PrevSel
                
                if (CurrentSelection >= SharedInventory.Length):
                    set CurrentSelection = -1
                    if (set PlayerSelectedSlot[Player] = CurrentSelection) {}
                
                UpdateSelectionUI(Player, CurrentSelection)


    OnTriggerPressed(Agent : agent) : void =
        if (Player := player[Agent]):
            CloseItemDetails(Player)
            ToggleInventory(Player)
            
    GetConfiguredItemSafe(Index : int) : ?inventory_item =
        if (Item := AllItems[Index]):
            return option{Item}
        else if (AllItems.Length > 0):
            # Fallback para o primeiro item caso o   ndice solicitado n  o exista
            return option{AllItems[0]}
        else:
            # Retorna falso caso o array esteja vazio
            return false

    ToggleInventory(Player : player) : void =
        if (PlayerUI := GetPlayerUI[Player]):
            if (UIState := PlayerUIs[Player]?):
                PlayerUI.RemoveWidget(UIState.MainCanvas)
                if (set PlayerUIs[Player] = false) {}
                if (set PlayerSelectedSlot[Player] = -1) {} 
                #Print("Inventory Closed via Toggle")
            else:
                NewUIState := BuildInventoryCanvas(Player)
                PlayerUI.AddWidget(NewUIState.MainCanvas, player_ui_slot{InputMode := ui_input_mode.All})
                if (set PlayerUIs[Player] = option{NewUIState}) {}
                UpdateSelectionUI(Player, -1)
                #Print("Inventory Opened via Toggle")





    OnSlotClicked(Message : widget_message, SlotIndex : int) : void =
        if (Player := Message.Player, PlayerUI := GetPlayerUI[Player]):
            var NewSelectedIndex : int = SlotIndex
            
            if (Current := PlayerSelectedSlot[Player], Current = SlotIndex):
                set NewSelectedIndex = -1

            if (set PlayerSelectedSlot[Player] = NewSelectedIndex):
                UpdateSelectionUI(Player, NewSelectedIndex)

    OnSlotHovered(Message : widget_message, SlotIndex : int, IsHovered : logic) : void =
        if (Player := Message.Player, UIState := PlayerUIs[Player]?):
            if (Elements := UIState.SlotsElements[SlotIndex]):
                
                var IsSelected : logic = false
                if (CurrentSelected := PlayerSelectedSlot[Player], CurrentSelected = SlotIndex):
                    set IsSelected = true

                if (not IsSelected?):
                    if (IsHovered?):
                        Elements.Background.SetImage(T_Inventory_Hovered_Slot_V1)
                    else:
                        Elements.Background.SetImage(T_Inventory_Slot_V2)

    UpdateSelectionUI(Player : player, SelectedIndex : int) : void =
        if (UIState := PlayerUIs[Player]?):
            for (Index -> Elements : UIState.SlotsElements):
                if (Index = SelectedIndex):
                    Elements.Background.SetImage(T_Inventory_Selected_Slot_V2)
                    Elements.Description.SetVisibility(widget_visibility.Visible)
                else:
                    Elements.Background.SetImage(T_Inventory_Slot_V2)
                    Elements.Description.SetVisibility(widget_visibility.Hidden)

                    
    # ---------------------------------------------------------
    # UI CONSTRUCTION 
    # ---------------------------------------------------------
    
    BuildInventoryCanvas(Player : player) : player_ui_state =
        ActualCount := SharedInventory.Length
        
        SlotsStack := stack_box{Orientation := orientation.Vertical}
        
        # Vari  vel para acumular os elementos visuais e devolver pro PlayerUIState
        var AllElements : []slot_ui_elements = array{}
        
        # 1. VALIDA  AO MATEM  TICA
        AvailableWidth := ((85.0/100.0) * BGWidth) - (SlotPaddingHorizontal * 2.0)
        AvailableHeight := BGHeight - HeaderPaddingTop - HeaderHeight - SlotsGapFromHeader - VerticalPaddingBottom

        if (ActualCount = 0):
            SlotsStack.AddWidget( # CORRE  AO: AddWidget em vez de AddSlot
                stack_box_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Widget := text_block{
                        DefaultText := TextEmpty, 
                        DefaultTextColor := NamedColors.Black,
                        DefaultTextSize := 24.0
                    }
            )
        else:
            var NumRows : float = 1.0
            var ItemsPerRow : float = ActualCount * 1.0
            LimitPerRowFloat := MaxItemsPerRow * 1.0

            if (ActualCount > MaxItemsPerRow):
                set NumRows = 2.0
                set ItemsPerRow = LimitPerRowFloat

            MaxCalculatedWidth := (AvailableWidth / ItemsPerRow) - (SlotPaddingHorizontal * 2 * ActualCount)
            MaxCalculatedHeight := (AvailableHeight / NumRows) - SlotPaddingVertical

            var FinalSlotSize : float = MaxCalculatedWidth
            if (MaxCalculatedHeight < MaxCalculatedWidth):
                set FinalSlotSize = MaxCalculatedHeight

            if (FinalSlotSize > MaxIndividualSlotSize):
                set FinalSlotSize = MaxIndividualSlotSize

            FinalImageSize := FinalSlotSize * ItemImageSizePercentage

            Row1 := stack_box{Orientation := orientation.Horizontal}
            Row2 := stack_box{Orientation := orientation.Horizontal}

            for (Index -> Item : SharedInventory):
                # CORRE  AO: Argumentos corrigidos para bater com a sua fun    o
                CardResult := BuildItemCardContainer(Item, FinalSlotSize, FinalSlotSize, FinalImageSize)
                ItemWidget := CardResult(0)
                Elements := CardResult(1)
                SlotButton := CardResult(2)

                # CORRE  AO: Inscri    o dos eventos usando o Handler do slot
                Handler := inventory_slot_handler{Manager := Self, SlotIndex := Index}
                SlotButton.OnClick().Subscribe(Handler.HandleClick)
                SlotButton.HighlightEvent().Subscribe(Handler.HandleHighlight)
                SlotButton.UnhighlightEvent().Subscribe(Handler.HandleUnhighlight)

                # Guarda a refer  ncia para o Hover brilhar depois
                set AllElements = AllElements + array{Elements}
                
                if (Index < MaxItemsPerRow):
                    Row1.AddWidget( # CORRE  AO: AddWidget
                        stack_box_slot:
                            Padding := margin{Left := SlotPaddingHorizontal, Right := SlotPaddingHorizontal}
                            Widget := ItemWidget
                    )
                else:
                    Row2.AddWidget( # CORRE  AO: AddWidget
                        stack_box_slot:
                            Padding := margin{Left := SlotPaddingHorizontal, Right := SlotPaddingHorizontal}
                            Widget := ItemWidget
                    )

            SlotsStack.AddWidget(
                stack_box_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Widget := Row1
            )

            if (ActualCount > MaxItemsPerRow):
                SlotsStack.AddWidget(
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        VerticalAlignment := vertical_alignment.Center
                        Padding := margin{Top := SlotPaddingVertical}
                        Widget := Row2
                )

        # CORRE  AO: Cria    o do bot  o e subscri    o de eventos correta para o Verse
        CloseButton := WB_Close_Inventory_Button{}
        spawn{ AwaitCustomCloseButton(CloseButton, Player) }

        InventoryContentPanel := overlay:
            Slots := array:
                # Slot 1: Textura de Fundo do Papel/Pergaminho
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Widget := texture_block{
                        DefaultImage := T_Inventory_Background_V1,
                        DefaultDesiredSize := vector2{X := BGWidth, Y := BGHeight}
                    }

                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Top
                    Padding := margin{Top := HeaderPaddingTop}
                    Widget := overlay:
                        Slots := array:
                            # Esqueleto invis  vel para for  ar a altura do header
                            overlay_slot:
                                Widget := color_block{
                                    DefaultColor := NamedColors.White,
                                    DefaultOpacity := 0.0,
                                    DefaultDesiredSize := vector2{X := BGWidth, Y := HeaderHeight}
                                }
                            # T  tulo
                            overlay_slot:
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Widget := text_block{
                                    DefaultText := TextTitle,
                                    DefaultTextColor := NamedColors.Black,
                                    DefaultTextSize := 32.0
                                }
                            # Bot  o X
                            overlay_slot:
                                HorizontalAlignment := horizontal_alignment.Right
                                VerticalAlignment := vertical_alignment.Center
                                Padding := margin{Right := HeaderButtonPaddingRight}
                                Widget := CloseButton

                # Slot 3: O SlotsStack restrito rigidamente pela equa    o matem  tica
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Top
                    Padding := margin{Top := HeaderPaddingTop + HeaderHeight + SlotsGapFromHeader}
                    Widget := SlotsStack

        FinalCanvas := canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.5}, Maximum := vector2{X := 0.5, Y := 0.5}}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    SizeToContent := true
                    Widget := InventoryContentPanel

        # CORRE  AO: Retornando a classe player_ui_state esperada pelo script
        return player_ui_state{MainCanvas := FinalCanvas, SlotsElements := AllElements}


    BuildItemCardContainer(Item : inventory_item, ComputedWidth: float, ComputedHeight: float, ComputedImage: float) : tuple(stack_box, slot_ui_elements, button) =
        CardStack := stack_box{Orientation := orientation.Vertical}
        CurrentTitle := GetItemTitle(Item)

        SlotBgTexture := texture_block{DefaultImage := T_Inventory_Slot_V2, DefaultDesiredSize := vector2{X:= ComputedWidth, Y:= ComputedHeight}}
        
        
        var ImageSlots : []overlay_slot = array:
            overlay_slot{Widget := SlotBgTexture}
            overlay_slot:
                HorizontalAlignment := horizontal_alignment.Center
                VerticalAlignment := vertical_alignment.Center
                Widget := texture_block{DefaultImage := Item.ItemTexture, DefaultDesiredSize := vector2{X:= ComputedImage, Y:= ComputedImage}}

        # Adiciona dinamicamente a layer de quantidade se for Stackable
        if (Item.IsStackable?): 
            #Print("Stackable item description built with quantity: {Item.Quantity}")
            BadgeOverlay := overlay:
                Slots := array:
                    overlay_slot{Widget := color_block{DefaultColor := NamedColors.White, DefaultDesiredSize := vector2{X := 50.0, Y := 50.0}}}
                    overlay_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        VerticalAlignment := vertical_alignment.Center
                        Widget := text_block{DefaultText := StringToMessage("{Item.Quantity}"), DefaultTextColor := NamedColors.Black, DefaultTextSize := 16.0}
            
            set ImageSlots = ImageSlots + array:
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Bottom
                    Padding := margin{Left := 100.0, Bottom := 100.0} # Anchors inferiores esquerdos e paddings aplicados aqui
                    Widget := BadgeOverlay

        ItemImagesOverlay := overlay{Slots := ImageSlots}
        
        # Bug 4 e 6: O bot  o n  o far   mais stutter e tocar   o som normalmente
        SlotButton := button:
            Slot := button_slot:
                Widget := ItemImagesOverlay

        CardStack.AddWidget(stack_box_slot{Widget := SlotButton})
        CardStack.AddWidget(
            stack_box_slot:
                HorizontalAlignment := horizontal_alignment.Center
                Padding := margin{Top := 1.0} 
                Widget := text_block{DefaultText := StringToMessage(CurrentTitle), DefaultTextColor := NamedColors.Black, DefaultTextSize := 20.0,  AutoWrap := true, WrapWidth := ComputedWidth + 10.0}
        )

        Elements := slot_ui_elements:
            Background := SlotBgTexture
            Description := overlay{} 

        return (CardStack, Elements, SlotButton)


    ShowItemDetails(Player : player, SlotIndex : int) : void =
        if (Item := SharedInventory[SlotIndex]):
            if (PlayerUI := GetPlayerUI[Player]):
                
                # CORRE  AO: Mata o widget fantasma se o jogador clicar r  pido demais
                if (OldDetailCanvas := PlayerDetailUIs[Player]):
                    PlayerUI.RemoveWidget(OldDetailCanvas)

                DetailCanvas := BuildItemDetailCanvas(Player, Item)
                PlayerUI.AddWidget(DetailCanvas, player_ui_slot{InputMode := ui_input_mode.All})
                
                if (set PlayerDetailUIs[Player] = DetailCanvas) {}

    CloseItemDetails(Player : player) : void =
        if (PlayerUI := GetPlayerUI[Player]):
            if (DetailCanvas := PlayerDetailUIs[Player]):
                # Removemos a camada superior, o invent  rio principal continua intacto em baixo sem stuttering!
                PlayerUI.RemoveWidget(DetailCanvas)
                
                # Limpa a mem  ria do Map de forma segura
                var NewMap : [player]canvas = map{}
                for (Key -> Value : PlayerDetailUIs, Key <> Player):
                    if(set NewMap[Key] = Value):
                        #Print("Adicionando par valor/chave para o map PlayerDetailUIs")
                set PlayerDetailUIs = NewMap


    BuildItemDetailCanvas(Player : player, Item : inventory_item) : canvas =
        CloseDetailsButton := WB_Close_Details_Button{}
        spawn{ AwaitCustomCloseDetailsButton(CloseDetailsButton, Player) }
        
        CurrentTitle := GetItemTitle(Item)
        CurrentDescription := GetItemDescription(Item)

        # 1. Definimos os slots base da imagem (Fundo e   cone do Item) em uma vari  vel mut  vel
        var ImageOverlaySlots : []overlay_slot = array:
            overlay_slot:
                Widget := texture_block{DefaultImage := T_Inventory_Slot_V2, DefaultDesiredSize := vector2{X:= 400.0, Y:= 400.0}}
            overlay_slot:
                HorizontalAlignment := horizontal_alignment.Center
                VerticalAlignment := vertical_alignment.Center
                Widget := texture_block{DefaultImage := Item.ItemTexture, DefaultDesiredSize := vector2{X:= 200.0, Y:= 200.0}}

        # 2. Se for empilh  vel, constru  mos e anexamos o selo de quantidade aos slots da imagem
        if (Item.IsStackable?): 
            #Print("Stackable item description built with quantity: {Item.Quantity}")
            BadgeOverlay := overlay:
                Slots := array:
                    overlay_slot{Widget := color_block{DefaultColor := NamedColors.White, DefaultDesiredSize := vector2{X := 70.0, Y := 70.0}}}
                    overlay_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        VerticalAlignment := vertical_alignment.Center
                        Widget := text_block{DefaultText := StringToMessage("{Item.Quantity}"), DefaultTextColor := NamedColors.Black, DefaultTextSize := 20.0}
            
            # Adiciona o slot do badge ao array original
            set ImageOverlaySlots += array:
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Bottom
                    Padding := margin{Left := 100.0, Bottom := 100.0}
                    Widget := BadgeOverlay

        # 3. Constru  mos o conte  do detalhado UMA   NICA VEZ, usando os slots din  micos
        DetailContent := stack_box:
            Orientation := orientation.Horizontal
            Slots := array:
                stack_box_slot: # Esquerda: Imagem (agora din  mica)
                    Padding := margin{Right := 50.0}
                    Widget := overlay:
                        Slots := ImageOverlaySlots 
                    
                stack_box_slot: # Direita: T  tulo e Descri    o
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Center
                    Widget := stack_box:
                        Orientation := orientation.Vertical
                        Slots := array:
                            stack_box_slot:
                                HorizontalAlignment := horizontal_alignment.Center
                                Padding := margin{Bottom := 5.0} 
                                Widget := text_block{DefaultText := StringToMessage(CurrentTitle), DefaultTextColor := NamedColors.Black, DefaultTextSize := 24.0 }
                            stack_box_slot:
                                Widget := BuildItemDescriptionBox(CurrentDescription, 450.0, 0.0, true)

        # 4. Constru    o do Painel Principal
        DetailPanel := overlay:
            Slots := array:
                # Fundo padronizado com as vari  veis din  micas
                overlay_slot:
                    Widget := texture_block{DefaultImage := T_Inventory_Background_V1, DefaultDesiredSize := vector2{X:= BGWidth, Y:= BGHeight}}
                
                # Header Agrupado (T  tulo e Bot  o Voltar)
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Top
                    Padding := margin{Top := HeaderPaddingTop}
                    Widget := overlay:
                        Slots := array:
                            # Esqueleto invis  vel para for  ar a altura do header
                            overlay_slot:
                                Widget := color_block{
                                    DefaultColor := NamedColors.White,
                                    DefaultOpacity := 0.0,
                                    DefaultDesiredSize := vector2{X := BGWidth, Y := HeaderHeight}
                                }
                            # T  tulo
                            overlay_slot:
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Widget := text_block{
                                    DefaultText := TextTitle, 
                                    DefaultTextColor := NamedColors.Black, 
                                    DefaultTextSize := 32.0
                                } 
                            # Bot  o Voltar (<-)
                            overlay_slot:
                                HorizontalAlignment := horizontal_alignment.Right 
                                VerticalAlignment := vertical_alignment.Center
                                Padding := margin{Right := HeaderButtonPaddingRight}
                                Widget := CloseDetailsButton
                
                # Conte  do dos detalhes
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Widget := DetailContent

        # 5. Retorno do Canvas
        return canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.5}, Maximum := vector2{X := 0.5, Y := 0.5}}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    SizeToContent := true
                    Widget := DetailPanel


    BuildItemDescriptionBox(DescriptionText : string, WidthConstraint: float, HeightConstraint: float, IsCentered : logic) : overlay =
        return overlay:
            Slots := array:
                overlay_slot:
                    Widget := color_block{
                        DefaultColor := NamedColors.White, 
                        DefaultOpacity := 0.0, 
                        DefaultDesiredSize := vector2{X:= WidthConstraint, Y:= if(IsCentered?) then 0.0 else HeightConstraint} 
                    }
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := if (IsCentered?) then vertical_alignment.Center else vertical_alignment.Top
                    Padding := margin{Left := 10.0, Right := 10.0, Top := if (IsCentered?) then 0.0 else 5.0}
                    Widget := text_block{
                        DefaultText := StringToMessage(DescriptionText), 
                        DefaultTextColor := NamedColors.Black,
                        DefaultTextSize := if (IsCentered?) then 16.0 else 14.0,
                        DefaultJustification := text_justification.Center,
                        AutoWrap := true,
                        WrapWidth := WidthConstraint - 20.0 
                    }

    AwaitCustomCloseButton(ExitButtonWidget : WB_Close_Inventory_Button, Player : player)<suspends> : void =
        race:
            WaitForExitClick(ExitButtonWidget, Player)
            
            loop:
                Sleep(0.5)
                if (not PlayerUIs[Player]?):
                    break
                    

    WaitForExitClick(ExitButtonWidget : WB_Close_Inventory_Button, Player : player)<suspends> : void =
        ExitButtonWidget.ExitOnClick.Await()
        Sleep(0.2)
        CloseItemDetails(Player)
        ToggleInventory(Player)

    AwaitCustomCloseDetailsButton(CloseDetailsButtonWidget : WB_Close_Details_Button, Player : player)<suspends> : void =
        race:
            WaitForCloseDetailsButtonClick(CloseDetailsButtonWidget, Player)
            
            loop:
                Sleep(0.5)
                if (not PlayerUIs[Player]?):
                    break

    WaitForCloseDetailsButtonClick(ReturnButtonWidget : WB_Close_Details_Button, Player : player)<suspends> : void =
        ReturnButtonWidget.ReturnOnClick.Await()
        Sleep(0.2)
        CloseItemDetails(Player)

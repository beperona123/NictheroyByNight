using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Fortnite.com/Marketplace }
using { /Verse.org/Assets }
 

MyEntitlementsInfo<public> := module:

    SpeedEntitlement<public> := module:
        Name<localizes><public> : message = "Velocidade Sobrenatural"
        Description<localizes><public> : message =
            "Aumenta sua velocidade de movimento durante o jogo."
        ShortDescription<localizes><public> : message =
            "Corra mais rápido."

    ScareEntitlement<public> := module:
        Name<localizes><public> : message = "Susto Coletivo"
        Description<localizes><public> : message =
            "Faz o vilão voar em direção aos jogadores e assusta todos na partida. Não causa dano."
        ShortDescription<localizes><public> : message =
            "Assuste todos os jogadores."
    TorchContainmentEntitlement<public> := module:
        Name<localizes><public> : message = "Tocha de Contenção"
        Description<localizes><public> : message =
            "Uma tocha que mantém os vampiros atordoados por mais tempo."
        ShortDescription<localizes><public> : message =
            "Stun maior."

    TorchHolyEntitlement<public> := module:
        Name<localizes><public> : message = "Tocha Sagrada"
        Description<localizes><public> : message =
            "Uma tocha sagrada que cura seu portador enquanto está em uso."
        ShortDescription<localizes><public> : message =
            "Cura enquanto usada."

    TorchIncendiaryEntitlement<public> := module:
        Name<localizes><public> : message = "Tocha Incendiária"
        Description<localizes><public> : message =
            "Uma tocha especializada em causar mais dano aos vampiros."
        ShortDescription<localizes><public> : message =
            "Causa mais dano."
        
MyEntitlements<public> := module:
    using {MyEntitlementsInfo}

    my_island_entitlement<public> :=
        class<abstract><castable>(entitlement){}


    # Upgrade permanente de velocidade.
    basic_Speed<public> :=
        class<concrete>(my_island_entitlement):

            var Name<override> : message =
                SpeedEntitlement.Name

            var Description<override> : message =
                SpeedEntitlement.Description

            var ShortDescription<override> : message =
                SpeedEntitlement.ShortDescription

            var Icon<override> : texture =
                textures.speed

            PaidRandomItem<override> : logic = false
            PaidArea<override> : logic = false

            ConsequentialToGameplay<override> : logic = true

            Consumable<override> : logic = false
            MaxCount<override> : int = 1


    # Produto consumível, podendo ser comprado novamente.
    basic_Scare<public> :=
        class<concrete>(my_island_entitlement):

            var Name<override> : message =
                ScareEntitlement.Name

            var Description<override> : message =
                ScareEntitlement.Description

            var ShortDescription<override> : message =
                ScareEntitlement.ShortDescription

            var Icon<override> : texture =
                textures.iconesusot

            PaidRandomItem<override> : logic = false
            PaidArea<override> : logic = false

            ConsequentialToGameplay<override> : logic = true

            Consumable<override> : logic = true
            MaxCount<override> : int = 1
    basic_TorchContainment<public> :=
        class<concrete>(my_island_entitlement):

            var Name<override> : message =
                TorchContainmentEntitlement.Name

            var Description<override> : message =
                TorchContainmentEntitlement.Description

            var ShortDescription<override> : message =
                TorchContainmentEntitlement.ShortDescription

            var Icon<override> : texture =
                textures.speed

            PaidRandomItem<override> : logic = false
            PaidArea<override> : logic = false
            ConsequentialToGameplay<override> : logic = true

            Consumable<override> : logic = true
            MaxCount<override> : int = 1


    basic_TorchHoly<public> :=
        class<concrete>(my_island_entitlement):

            var Name<override> : message =
                TorchHolyEntitlement.Name

            var Description<override> : message =
                TorchHolyEntitlement.Description

            var ShortDescription<override> : message =
                TorchHolyEntitlement.ShortDescription

            var Icon<override> : texture =
                textures.speed

            PaidRandomItem<override> : logic = false
            PaidArea<override> : logic = false
            ConsequentialToGameplay<override> : logic = true

            Consumable<override> : logic = true
            MaxCount<override> : int = 1


    basic_TorchIncendiary<public> :=
        class<concrete>(my_island_entitlement):

            var Name<override> : message =
                TorchIncendiaryEntitlement.Name

            var Description<override> : message =
                TorchIncendiaryEntitlement.Description

            var ShortDescription<override> : message =
                TorchIncendiaryEntitlement.ShortDescription

            var Icon<override> : texture =
                textures.speed

            PaidRandomItem<override> : logic = false
            PaidArea<override> : logic = false
            ConsequentialToGameplay<override> : logic = true

            Consumable<override> : logic = true
            MaxCount<override> : int = 1
MyOffers<public> := module:
    using{MyEntitlementsInfo}
 
    ScareOffer<public> := class(entitlement_offer):
        var Name<override>:message= MyEntitlementsInfo.ScareEntitlement.Name
        var Description<override>:message = MyEntitlementsInfo.ScareEntitlement.Description
        var ShortDescription<override>:message = MyEntitlementsInfo.ScareEntitlement.ShortDescription
        var Icon<override>:texture = textures.iconesusot
 
        EntitlementType<override>:concrete_subtype(entitlement) = MyEntitlements.basic_Scare
        Price <override>:price_dimension = MakePriceVBucks(500.0)
 
    SpeedOffer<public> := class(entitlement_offer):
        var Name<override>:message= MyEntitlementsInfo.SpeedEntitlement.Name
        var Description<override>:message = MyEntitlementsInfo.SpeedEntitlement.Description
        var ShortDescription<override>:message = MyEntitlementsInfo.SpeedEntitlement.ShortDescription
        var Icon<override>:texture = textures.speed
 
        EntitlementType<override>:concrete_subtype(entitlement) = MyEntitlements.basic_Speed
        Price <override>:price_dimension = MakePriceVBucks(200.0)
    TorchContainmentOffer<public> := class(entitlement_offer):
        var Name<override>:message =
            MyEntitlementsInfo.TorchContainmentEntitlement.Name

        var Description<override>:message =
            MyEntitlementsInfo.TorchContainmentEntitlement.Description

        var ShortDescription<override>:message =
            MyEntitlementsInfo.TorchContainmentEntitlement.ShortDescription

        var Icon<override>:texture = textures.speed

        EntitlementType<override>:concrete_subtype(entitlement) =
            MyEntitlements.basic_TorchContainment

        Price<override>:price_dimension =
            MakePriceVBucks(100.0)


    TorchHolyOffer<public> := class(entitlement_offer):
        var Name<override>:message =
            MyEntitlementsInfo.TorchHolyEntitlement.Name

        var Description<override>:message =
            MyEntitlementsInfo.TorchHolyEntitlement.Description

        var ShortDescription<override>:message =
            MyEntitlementsInfo.TorchHolyEntitlement.ShortDescription

        var Icon<override>:texture = textures.speed

        EntitlementType<override>:concrete_subtype(entitlement) =
            MyEntitlements.basic_TorchHoly

        Price<override>:price_dimension =
            MakePriceVBucks(100.0)


    TorchIncendiaryOffer<public> := class(entitlement_offer):
        var Name<override>:message =
            MyEntitlementsInfo.TorchIncendiaryEntitlement.Name

        var Description<override>:message =
            MyEntitlementsInfo.TorchIncendiaryEntitlement.Description

        var ShortDescription<override>:message =
            MyEntitlementsInfo.TorchIncendiaryEntitlement.ShortDescription

        var Icon<override>:texture = textures.speed

        EntitlementType<override>:concrete_subtype(entitlement) =
            MyEntitlements.basic_TorchIncendiary

        Price<override>:price_dimension =
            MakePriceVBucks(100.0)

 
MyTransactionsDevice := class(creative_device):
 
        # Track which players you're listening for entitlement changes for
    var EntitlementChangeSubscription:[player]?cancelable = map{}
 
    # Track Player Join subscription
    var PlayerJoinSubscription:?cancelable = false
 
    # Track Player Left subscription
    var PlayerLeftSubscription:?cancelable = false
 
    @editable StoreButton : button_device = button_device{}

    @editable StoreInput : input_trigger_device = input_trigger_device{}

    # O boost comprado é aplicado por cima da velocidade das quests de corrida.
    @editable SpeedManager : player_speed_manager_device = player_speed_manager_device{}
    @editable ScareCinematic : cinematic_sequence_device = cinematic_sequence_device{} 
    # Random scare pool (CSD Guard Jumpscare / CSD Villain Jumpscare). Empty = falls back to ScareCinematic.
    @editable ScareManager : ?scare_cinematic_manager = false
    @editable TorchManager : torch_manager_device = torch_manager_device{}
    # Fecha qualquer UI aberta (documento, terminal...) e esconde a HUD durante o susto comprado.
    @editable Coordinator : ?modal_ui_coordinator = false
    # Duração (s) do susto comprado; passado esse tempo a HUD volta ao normal.
    @editable ScareDuration : float = 4.0
 
 
    OnBegin<override>()<suspends>:void =

        # Jogadores que entrarem depois
        SubJoin :=
            GetPlayspace().PlayerAddedEvent().Subscribe(OnPlayerJoin)

        set PlayerJoinSubscription = option{SubJoin}


        SubLeft :=
            GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerLeft)

        set PlayerLeftSubscription = option{SubLeft}


        # Tecla da loja
        StoreInput.PressedEvent.Subscribe(OpenStore)


        # MUITO IMPORTANTE:
        # registra quem já está dentro da sessão
        for (ExistingPlayer : GetPlayspace().GetPlayers()):
            OnPlayerJoin(ExistingPlayer)
    OpenStore(Agent : agent):void=
        if(Player := player[Agent]):
            spawn{ShowArrayOfOffers(Player)}
 
 
    OnEntitlementsChanged(Result : tuple(player, []entitlement_change(entitlement))):void =

        for (EntitlementChange : Result(1)):
            Entitlement := EntitlementChange.Entitlement
            if (MyEntitlements.basic_Speed[Entitlement]):
                if (EntitlementChange.Quantity > 0):

                    SpeedManager.GrantBoost(Result(0))

                    #Print("Velocidade aplicada ao comprador.")
                else:
                    SpeedManager.RevokeBoost(Result(0))

            else if (MyEntitlements.basic_Scare[Entitlement]):
                if (EntitlementChange.Quantity > 0):
                    Print("STORE: SCARE COMPRADO")

                    # Fecha UIs modais abertas (ex.: documento) e oculta a HUD antes do susto.
                    if (C := Coordinator?):
                        C.BeginScareForAll()
                        spawn{EndShopScare()}

                    # A cinemática precisa de instigator: toca para cada jogador da partida.
                    if (SM := ScareManager?):
                        SM.PlayRandomScare()
                    else:
                        for (Target : GetPlayspace().GetPlayers()):
                            ScareCinematic.Play(Target)
                    Print("STORE: CINEMATIC PLAY CHAMADO")

                    #Print("Susto coletivo iniciado.")

                    spawn{ConsumeScare(Result(0))}

            else if (MyEntitlements.basic_TorchContainment[Entitlement]):
                if (EntitlementChange.Quantity > 0):

                    TorchManager.GrantContainmentTorch(Result(0))

                    #Print("Tocha de Contenção comprada.")

                    spawn{
                        TryConsumeEntitlement(
                            Result(0),
                            MyEntitlements.basic_TorchContainment,
                            1
                        )
                    }


            else if (MyEntitlements.basic_TorchHoly[Entitlement]):
                if (EntitlementChange.Quantity > 0):

                    TorchManager.GrantHolyTorch(Result(0))

                    #Print("Tocha Sagrada comprada.")

                    spawn{
                        TryConsumeEntitlement(
                            Result(0),
                            MyEntitlements.basic_TorchHoly,
                            1
                        )
                    }


            else if (MyEntitlements.basic_TorchIncendiary[Entitlement]):
                if (EntitlementChange.Quantity > 0):

                    TorchManager.GrantIncendiaryTorch(Result(0))

                    #Print("Tocha Incendiária comprada.")

                    spawn{
                        TryConsumeEntitlement(
                            Result(0),
                            MyEntitlements.basic_TorchIncendiary,
                            1
                        )
                    }
    
    # Restaura a HUD quando o susto comprado termina.
    EndShopScare()<suspends>:void =
        Sleep(ScareDuration)
        if (C := Coordinator?):
            C.EndScareForAll()

    ConsumeScare(Player : player)<suspends>:void =

        Result :=
            ConsumeEntitlement(
                Player,
                MyEntitlements.basic_Scare,
                ?Count := 1
            )

        if (Result?):
            #Print("Susto consumido com sucesso.")
        else:
            #Print("Não foi possível consumir o susto.")
 
    OnEnd<override>() : void =
        if(Subscription := PlayerJoinSubscription?):
            Subscription.Cancel()
 
        if(Subscription := PlayerLeftSubscription?):
            Subscription.Cancel()
 
    # When a player joins you subscribe to listen to any changes in the entitlements they own.
    OnPlayerJoin(InPlayer : player):void =

        Print("STORE: registrando jogador")

        # Faz a tecla da loja funcionar
        StoreInput.Register(InPlayer)

        # Evita criar duas subscriptions para o mesmo player
        if (ExistingSubscription := EntitlementChangeSubscription[InPlayer]?):

            Print("STORE: jogador já possuía subscription")

        else:

            Subscription :=
                GetEntitlementsChangedEvent(
                    InPlayer,
                    MyEntitlements.my_island_entitlement
                ).Subscribe(OnEntitlementsChanged)

            if (
                set EntitlementChangeSubscription[InPlayer] =
                    option{Subscription}
            ):
                Print("STORE: entitlement subscription OK")

            spawn{
                ValidatePreviousPurchases(InPlayer)
            }
    # clean up any Subscriptions made for that player when they leave, also you can do any other cleanup related to the player here if you choose
    OnPlayerLeft(Player : player):void =

        StoreInput.Unregister(Player)

        if (Subscription := EntitlementChangeSubscription[Player]?):
            Subscription.Cancel()

        var TempMap : [player]?cancelable = map{}

        for (
            Key -> Value : EntitlementChangeSubscription,
            Key <> Player
        ):
            set TempMap =
                ConcatenateMaps(
                    TempMap,
                    map{Key => Value}
                )

        set EntitlementChangeSubscription = TempMap
 
    # How to respond to the Player's purchases having changed for whatever reason, purchasing something
    OnPurchasesChanged(Player:player, EntitlementChanges:[]entitlement_change(entitlement)):void=
        # Adjust Game Values
        # Process refunds
        Print("On Purchases Changed callback called")
 
 
 
 
    ValidatePreviousPurchases(Player:player)<suspends>:void=
        # O boost de velocidade é permanente: reaplica para quem já comprou em outra sessão.
        SpeedPurchases := GetPurchasedEntitlements(Player, MyEntitlements.basic_Speed)
        for (Purchase : SpeedPurchases, Purchase(1) > 0):
            SpeedManager.GrantBoost(Player)
 
    # Base Implementation of how to present players with an offer to purchase in your experience
    TryBuyOffer(Player:player, Offer:entitlement_offer)<suspends>:void =
        Result := BuyOffer(Player, Offer)
 
        if (Result?):
            # do nothing it should respond in the purchase subscription, see OnPurchasesChanged for details
        else:
            #Print("Failed to buy the offer")
 
    # Base Implementation of how to flag a consumable in your experience as being consumed
    TryConsumeEntitlement(Player:player, Entitlement:concrete_subtype(entitlement), NumberConsuming:int)<suspends>:void =
        Result := ConsumeEntitlement(Player, Entitlement, ?Count := NumberConsuming)
 
        if (Result?):
            #Print("Successfully consumed entitlement!")
            # give the player the effect of consuming the thing/react in your game, you can also respond in OnPurchasesChanged as with purchase if you choose
        else:
            #Print("Failed to consume the entitlement")
 
    # Base Implementation of how to give players a entitlement in your experience without them purchasing it
    TryGrantEntitlement(Player:player, Entitlement:concrete_subtype(entitlement), NumberToGrant:int)<suspends>:void =
        Result := GrantEntitlement(Player, Entitlement, ?Count := NumberToGrant)
 
        if (Result?):
        else:
            #Print("Failed to grant the entitlement")
 
    # Base Implementation of how to show an array of offers to the player that are available for purchase
    ShowArrayOfOffers(Player:player)<suspends>:void =
        ShowOffersDialog(Player, array{
            MyOffers.SpeedOffer{},
            MyOffers.ScareOffer{}
            # MyOffers.TorchContainmentOffer{},
            # MyOffers.TorchHolyOffer{},
            # MyOffers.TorchIncendiaryOffer{}
        })

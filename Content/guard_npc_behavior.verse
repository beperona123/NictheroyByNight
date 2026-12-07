using { /Fortnite.com/AI }

# Behavior vazio para NPC guardas.
# Não faz nada; controle é feito pelo guard_device.
guard_npc_behavior := class(npc_behavior):

    OnBegin<override>()<suspends>:void=
        #Print("Guard NPC spawned")
        return

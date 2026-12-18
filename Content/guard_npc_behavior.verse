using { /Fortnite.com/AI }

# Behavior vazio; o controle é do guard_device
guard_npc_behavior := class(npc_behavior):

    OnBegin<override>()<suspends>:void=
        return

using { /Fortnite.com/AI }

# Behavior passivo para o vilão no ritual do MAC (controle direto pelo ritual_chase_manager).
ritual_vampire_behavior := class(npc_behavior):

    OnBegin<override>()<suspends>:void=
        return

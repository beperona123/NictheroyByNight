using { /Fortnite.com/AI }

# Behavior passivo para o vilão (controle direto pelo vampire_chase_manager).
vampire_behavior := class(npc_behavior):

    OnBegin<override>()<suspends>:void=
        return

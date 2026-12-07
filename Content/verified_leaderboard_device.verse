using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }

verified_leaderboard_device := class(creative_device):

    # Arraste aqui a entidade WBP_VerifiedLeaderboard
    # colocada fisicamente na sala GG.
    @editable
    LeaderboardEntity : entity = entity{}


    # ============================================================
    # RANKING MANUAL
    # ============================================================

    @editable
    RankNames : []string = array{
        "PLAYER01",
        "PLAYER02",
        "PLAYER03",
        "PLAYER04",
        "PLAYER05",
        "PLAYER06",
        "PLAYER07",
        "PLAYER08",
        "PLAYER09",
        "PLAYER10"
    }

    @editable
    RankTimes : []string = array{
        "18:42",
        "19:07",
        "20:16",
        "21:02",
        "21:48",
        "22:10",
        "22:45",
        "23:02",
        "23:31",
        "24:06"
    }


    TextToMessage<localizes>(Text : string) : message =
        "{Text}"


    BuildColumn(Values : []string) : string =
        var Result : string = ""

        for (Index -> Value : Values):
            if (Index = 0):
                set Result = Value
            else:
                set Result = Result + "\n" + Value

        Result


    OnBegin<override>()<suspends>:void =

        # Dá um instante para a entidade já colocada iniciar.
        Sleep(0.1)

        NamesText := BuildColumn(RankNames)
        TimesText := BuildColumn(RankTimes)

        if (Board := WBP_VerifiedLeaderboard_entity[LeaderboardEntity]):

            set Board.LeaderboardNamesMessage =
                TextToMessage(NamesText)

            set Board.LeaderboardTimesMessage =
                TextToMessage(TimesText)

            Print("LEADERBOARD: atualizado.")

        else:
            Print("LEADERBOARD: entidade configurada não é WBP_VerifiedLeaderboard.")
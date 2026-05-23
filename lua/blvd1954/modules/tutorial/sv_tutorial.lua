if not BLVD1954.Config.Modules.tutorial then
    return
end

BLVD1954 = BLVD1954 or {}
BLVD1954.Tutorial = BLVD1954.Tutorial or {}

local tutorial = BLVD1954.Tutorial
local core = BLVD1954.Core

local function getFlagStore()
    local data = BLVD1954.Data.GetTable()
    data.tutorialFlags = data.tutorialFlags or {}
    return data.tutorialFlags
end

function tutorial.MarkSeen(ply, topicKey)
    local charID = core.GetCharacterID(ply)
    local flags = getFlagStore()

    flags[charID] = flags[charID] or {}
    flags[charID][topicKey] = os.time()
    BLVD1954.Data.QueueSave()
end

function tutorial.OpenDesk(ply, deskEnt)
    if not core.IsValidPlayer(ply) then
        return
    end

    if IsValid(deskEnt) and (deskEnt:GetClass() ~= "blvd_tutorial_npc" or not core.InUseRange(ply, deskEnt)) then
        core.Notify(ply, "Step close to the tutorial contact before speaking.", "error")
        return
    end

    local flags = getFlagStore()[core.GetCharacterID(ply)] or {}

    net.Start("blvd1954_open_tutorial")
        net.WriteEntity(IsValid(deskEnt) and deskEnt or Entity(0))
        net.WriteTable(tutorial.Topics)
        net.WriteTable(tutorial.Profiles)
        net.WriteTable(flags)
    net.Send(ply)
end

net.Receive("blvd1954_tutorial_action", function(_, ply)
    if not core.IsValidPlayer(ply) then
        return
    end

    local sourceEnt = net.ReadEntity()
    local action = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.short)
    local key = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.short)

    if action == "open" then
        tutorial.OpenDesk(ply, sourceEnt)
        return
    end

    if action == "mark_seen" then
        if tutorial.Topics[key] then
            tutorial.MarkSeen(ply, key)
            core.Notify(ply, "Tutorial entry marked in your notebook.", "success")
        end
        return
    end
end)

concommand.Add("blvd1954_open_tutorial", function(ply)
    if not IsValid(ply) then
        return
    end

    tutorial.OpenDesk(ply, nil)
end)

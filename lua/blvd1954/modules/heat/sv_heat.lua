if not BLVD1954.Config.Modules.heat then
    return
end

BLVD1954 = BLVD1954 or {}
BLVD1954.Heat = BLVD1954.Heat or {}

local heat = BLVD1954.Heat
local core = BLVD1954.Core

local districts = {
    "hollywood",
    "downtown",
    "venice",
    "echo_park",
    "burbank",
    "east_la"
}

local function getHeatStore()
    local data = BLVD1954.Data.GetTable()
    data.heat = data.heat or {
        players = {},
        families = {},
        businesses = {},
        districts = {}
    }

    for _, name in ipairs(districts) do
        data.heat.districts[name] = data.heat.districts[name] or {value = 0, history = {}}
    end

    return data.heat
end

function heat.Add(scope, identifier, amount, reason, actorPly)
    local bucket = heat.ResolveBucket(scope)
    if not bucket then
        return false, "Invalid heat scope."
    end

    identifier = core.ClampText(identifier, BLVD1954.Config.MaxTextLength.short)
    if identifier == "" then
        return false, "Heat identifier is blank."
    end

    amount = tonumber(amount) or 0
    if amount == 0 then
        return false, "Heat change was zero."
    end

    local store = getHeatStore()
    store[bucket][identifier] = store[bucket][identifier] or {value = 0, history = {}}

    local entry = store[bucket][identifier]
    entry.value = math.Clamp((entry.value or 0) + amount, 0, BLVD1954.Config.Heat.maxHeat)

    table.insert(entry.history, {
        amount = amount,
        reason = core.ClampText(reason or "No reason recorded", BLVD1954.Config.MaxTextLength.medium),
        by = IsValid(actorPly) and actorPly:Nick() or "System",
        timestamp = os.time()
    })

    while #entry.history > 30 do
        table.remove(entry.history, 1)
    end

    BLVD1954.Data.QueueSave()
    return true, entry.value
end

function heat.Get(scope, identifier)
    local bucket = heat.ResolveBucket(scope)
    if not bucket then
        return 0
    end

    local store = getHeatStore()
    local entry = store[bucket][identifier]
    if not entry then
        return 0
    end

    return entry.value or 0
end

function heat.GetDistrictSnapshot()
    local out = {}
    local store = getHeatStore()

    for districtName, row in pairs(store.districts or {}) do
        table.insert(out, {
            district = districtName,
            value = row.value or 0,
            pressure = (row.value or 0) >= BLVD1954.Config.Heat.districtAlertThreshold and "High Surveillance" or "Routine Patrol"
        })
    end

    table.sort(out, function(a, b)
        return (a.value or 0) > (b.value or 0)
    end)

    return out
end

function heat.OpenBoard(ply, boardEnt)
    if not core.CanUsePoliceTools(ply) then
        core.Notify(ply, "Only police can review district heat board.", "error")
        return
    end

    if not IsValid(boardEnt) or boardEnt:GetClass() ~= "blvd_oc_board" or not core.InUseRange(ply, boardEnt) then
        core.Notify(ply, "Stand by the organized crime board to review heat.", "error")
        return
    end

    local store = getHeatStore()

    net.Start("blvd1954_open_heat_board")
        net.WriteEntity(boardEnt)
        net.WriteTable({
            districts = heat.GetDistrictSnapshot(),
            businesses = store.businesses,
            families = store.families
        })
    net.Send(ply)
end

net.Receive("blvd1954_heat_action", function(_, ply)
    if not core.IsValidPlayer(ply) then
        return
    end

    local boardEnt = net.ReadEntity()
    local action = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.short)
    local key = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.short)
    local reason = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.medium)

    if action == "refresh" then
        heat.OpenBoard(ply, boardEnt)
        return
    end

    if action == "lay_low" then
        if not core.IsMafia(ply) then
            core.Notify(ply, "Only mafia-connected players can use lay-low option.", "error")
            return
        end

        local familyID = core.GetFamilyID(ply)
        heat.Add("family", familyID, -5, "Family intentionally laid low", ply)
        heat.Add("player", core.GetCharacterID(ply), -3, "Player reduced exposure", ply)
        core.Notify(ply, "Your crew laid low. Heat reduced slightly, but stay quiet.", "success")
        return
    end

    if not core.CanUsePoliceTools(ply) then
        core.Notify(ply, "Only police may annotate the board.", "error")
        return
    end

    if not IsValid(boardEnt) or boardEnt:GetClass() ~= "blvd_oc_board" or not core.InUseRange(ply, boardEnt) then
        core.Notify(ply, "Move to the organized crime board first.", "error")
        return
    end

    if action == "annotate_district" then
        local ok = heat.Add("district", key, 1, reason ~= "" and reason or "Board annotation", ply)
        core.Notify(ply, ok and "District observation logged to heat board." or "Unable to annotate district.", ok and "success" or "error")
    end

    heat.OpenBoard(ply, boardEnt)
end)

timer.Create("BLVD1954_HeatPassiveDecay", BLVD1954.Config.Heat.passiveDecayInterval, 0, function()
    local store = getHeatStore()
    local decay = math.abs(tonumber(BLVD1954.Config.Heat.passiveDecay) or 1)
    local changed = false

    for _, bucketName in pairs(heat.Scopes) do
        local bucket = store[bucketName]
        if istable(bucket) then
            for _, row in pairs(bucket) do
                local previous = row.value or 0
                row.value = math.max(0, previous - decay)
                changed = changed or (row.value ~= previous)
            end
        end
    end

    if changed then
        BLVD1954.Data.QueueSave()
    end
end)

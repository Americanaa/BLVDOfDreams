BLVD1954 = BLVD1954 or {}
BLVD1954.Core = BLVD1954.Core or {}

local core = BLVD1954.Core

local function trimString(str)
    return string.Trim(tostring(str or ""))
end

function core.DebugPrint(...)
    if not BLVD1954.Config.Debug then
        return
    end

    local args = {...}
    local out = "[BLVD1954] "

    for i = 1, #args do
        out = out .. tostring(args[i]) .. (i < #args and " " or "")
    end

    print(out)
end

function core.ClampText(input, maxLength)
    local trimmed = trimString(input)
    local length = math.max(1, tonumber(maxLength) or BLVD1954.Config.MaxTextLength.medium)

    if #trimmed > length then
        return string.sub(trimmed, 1, length)
    end

    return trimmed
end

function core.SafeList(input)
    if not istable(input) then
        return {}
    end

    return table.Copy(input)
end

function core.IsValidPlayer(ply)
    return IsValid(ply) and ply:IsPlayer()
end

function core.InUseRange(ply, ent)
    if not core.IsValidPlayer(ply) or not IsValid(ent) then
        return false
    end

    local limit = BLVD1954.Config.UseDistance or 160
    return ply:GetPos():DistToSqr(ent:GetPos()) <= (limit * limit)
end

function core.GetCharacterID(ply)
    if not core.IsValidPlayer(ply) then
        return "unknown"
    end

    if ply.GetCharacter and ply:GetCharacter() and ply:GetCharacter().GetID then
        return tostring(ply:GetCharacter():GetID())
    end

    if ply.getChar and ply:getChar() and ply:getChar().id then
        return tostring(ply:getChar().id)
    end

    return ply:SteamID64() or ("sid_" .. string.Replace(ply:SteamID(), ":", "_"))
end

local function roleMatchesTag(roleName, tags)
    local loweredRole = string.lower(trimString(roleName))

    for _, tag in ipairs(tags or {}) do
        if string.find(loweredRole, string.lower(tag), 1, true) then
            return true
        end
    end

    return false
end

function core.GetRoleName(ply)
    if not core.IsValidPlayer(ply) then
        return ""
    end

    local teamName = team.GetName(ply:Team()) or ""
    local userGroup = ply:GetUserGroup() or ""

    if teamName ~= "" then
        return teamName
    end

    return userGroup
end

function core.IsPolice(ply)
    return roleMatchesTag(core.GetRoleName(ply), BLVD1954.Config.Roles.policeTags)
end

function core.IsSupervisorOrDA(ply)
    local roleName = core.GetRoleName(ply)
    if roleMatchesTag(roleName, BLVD1954.Config.Roles.supervisorTags) then
        return true
    end

    return core.IsPolice(ply) and ply:IsAdmin()
end

function core.IsMafia(ply)
    return roleMatchesTag(core.GetRoleName(ply), BLVD1954.Config.Roles.mafiaTags)
end

function core.GetFamilyID(ply)
    if not core.IsValidPlayer(ply) then
        return "no_family"
    end

    if ply.GetNWString then
        local family = trimString(ply:GetNWString("blvd_family_id", ""))
        if family ~= "" then
            return family
        end
    end

    return "family_" .. (ply:SteamID64() or "unknown")
end

function core.CanUsePoliceTools(ply)
    return core.IsPolice(ply)
end

function core.CanReviewCaseFile(ply)
    return core.IsSupervisorOrDA(ply)
end

BLVD1954.RuntimeWallet = BLVD1954.RuntimeWallet or {}

function core.GetMoney(ply)
    if not core.IsValidPlayer(ply) then
        return 0
    end

    if ply.getDarkRPVar then
        return math.max(0, tonumber(ply:getDarkRPVar("money")) or 0)
    end

    if ply.GetMoney then
        return math.max(0, tonumber(ply:GetMoney()) or 0)
    end

    return math.max(0, BLVD1954.RuntimeWallet[ply:SteamID64()] or 0)
end

function core.AddMoney(ply, amount)
    if not core.IsValidPlayer(ply) then
        return false
    end

    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then
        return false
    end

    if ply.addMoney then
        ply:addMoney(amount)
        return true
    end

    if ply.AddMoney then
        ply:AddMoney(amount)
        return true
    end

    local sid64 = ply:SteamID64()
    BLVD1954.RuntimeWallet[sid64] = (BLVD1954.RuntimeWallet[sid64] or 0) + amount
    return true
end

function core.TakeMoney(ply, amount)
    if not core.IsValidPlayer(ply) then
        return false, "Invalid payer."
    end

    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then
        return false, "Amount must be above zero."
    end

    if core.GetMoney(ply) < amount then
        return false, "You do not have enough cash on hand."
    end

    if ply.addMoney then
        ply:addMoney(-amount)
        return true
    end

    if ply.AddMoney then
        ply:AddMoney(-amount)
        return true
    end

    local sid64 = ply:SteamID64()
    BLVD1954.RuntimeWallet[sid64] = (BLVD1954.RuntimeWallet[sid64] or 0) - amount
    return true
end

if SERVER then
    function core.Notify(ply, message, level)
        message = core.ClampText(message, BLVD1954.Config.MaxTextLength.long)
        level = core.ClampText(level or "info", BLVD1954.Config.MaxTextLength.short)

        if not core.IsValidPlayer(ply) then
            return
        end

        net.Start("blvd1954_notify")
            net.WriteString(level)
            net.WriteString(message)
        net.Send(ply)
    end
end

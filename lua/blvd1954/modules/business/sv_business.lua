if not BLVD1954.Config.Modules.business then
    return
end

BLVD1954 = BLVD1954 or {}
BLVD1954.Business = BLVD1954.Business or {}

local business = BLVD1954.Business
local core = BLVD1954.Core

local function getStore()
    local data = BLVD1954.Data.GetTable()
    data.businesses = data.businesses or {}
    return data.businesses
end

local function canViewBusiness(ply, row)
    if core.CanUsePoliceTools(ply) then
        return true
    end

    return row.ownerCharID == core.GetCharacterID(ply)
end

local function canManageBusiness(ply, row)
    return row.ownerCharID == core.GetCharacterID(ply) or ply:IsAdmin()
end

local function makeSnapshot(ply, row)
    local isOwner = row.ownerCharID == core.GetCharacterID(ply)
    local isPolice = core.CanUsePoliceTools(ply)

    return {
        id = row.id,
        name = row.name,
        frontType = row.frontType,
        district = row.district,
        ownerName = row.ownerName,
        status = row.status,
        legalIncome = row.legalIncome,
        suspiciousIncome = (isOwner or isPolice) and row.suspiciousIncome or 0,
        hiddenGoods = (isOwner or isPolice) and row.hiddenGoods or {},
        employeeRecords = row.employeeRecords,
        ledger = (isOwner or isPolice) and row.ledger or {},
        licenseExpiresAt = row.licenseExpiresAt,
        heat = BLVD1954.Heat and BLVD1954.Heat.Get and BLVD1954.Heat.Get("business", row.id) or 0
    }
end

function business.GetByID(businessID)
    return getStore()[businessID]
end

function business.Create(ply, name, frontType, district)
    if not core.IsValidPlayer(ply) then
        return false, "Invalid owner."
    end

    name = core.ClampText(name, BLVD1954.Config.MaxTextLength.medium)
    frontType = string.lower(core.ClampText(frontType, BLVD1954.Config.MaxTextLength.short))
    district = string.lower(core.ClampText(district, BLVD1954.Config.MaxTextLength.short))

    if name == "" then
        return false, "Business name is required."
    end

    if not business.IsValidFrontType(frontType) then
        return false, "Invalid front type. Choose one listed in the menu."
    end

    local id = BLVD1954.Data.NextID("business", "BUS")
    getStore()[id] = {
        id = id,
        name = name,
        frontType = frontType,
        district = district ~= "" and district or "hollywood",
        ownerCharID = core.GetCharacterID(ply),
        ownerName = ply:Nick(),
        status = "clean",
        legalIncome = 0,
        suspiciousIncome = 0,
        hiddenGoods = {},
        employeeRecords = {},
        ledger = {},
        licenseExpiresAt = os.time() + (BLVD1954.Config.Business.defaultLicenseDays * 86400),
        lastInspectionAt = 0
    }

    BLVD1954.Data.QueueSave()
    return true, id
end

function business.OpenMenu(ply, clerkEnt)
    if not core.IsValidPlayer(ply) then
        return
    end

    if not IsValid(clerkEnt) or clerkEnt:GetClass() ~= "blvd_business_clerk" or not core.InUseRange(ply, clerkEnt) then
        core.Notify(ply, "Stand at the business clerk window to access records.", "error")
        return
    end

    local rows = {}
    for _, row in pairs(getStore()) do
        if canViewBusiness(ply, row) then
            table.insert(rows, makeSnapshot(ply, row))
        end
    end

    table.sort(rows, function(a, b)
        return a.name < b.name
    end)

    net.Start("blvd1954_open_business_menu")
        net.WriteEntity(clerkEnt)
        net.WriteTable(rows)
        net.WriteTable(BLVD1954.Config.Business.frontTypes)
    net.Send(ply)
end

local function appendLedgerEntry(row, ply, text)
    row.ledger = row.ledger or {}
    table.insert(row.ledger, {
        at = os.time(),
        by = IsValid(ply) and ply:Nick() or "System",
        text = core.ClampText(text, BLVD1954.Config.MaxTextLength.medium)
    })

    while #row.ledger > 50 do
        table.remove(row.ledger, 1)
    end
end

local function performInspection(ply, row)
    if not core.CanUsePoliceTools(ply) then
        return false, "Only police can inspect business fronts."
    end

    local irregularities = {}
    local now = os.time()

    if row.licenseExpiresAt < now then
        table.insert(irregularities, "License appears expired.")
    end

    if row.suspiciousIncome > row.legalIncome * 0.6 then
        table.insert(irregularities, "Suspicious cash ratio is unusually high.")
    end

    if row.status == "dirty" then
        table.insert(irregularities, "Front is flagged as dirty by current records.")
    end

    row.lastInspectionAt = now
    appendLedgerEntry(row, ply, "Police inspection performed.")

    if #irregularities > 0 and BLVD1954.Evidence and BLVD1954.Evidence.CreateEvidence then
        local ok, evidenceID = BLVD1954.Evidence.CreateEvidence({
            type = "business_records",
            label = "Business Record Irregularity Packet",
            description = row.name .. ": " .. table.concat(irregularities, " "),
            quality = 4,
            district = row.district,
            sourcePlayer = ply
        })

        if ok and BLVD1954.Heat and BLVD1954.Heat.Add then
            BLVD1954.Heat.Add("business", row.id, 6, "Inspection found irregularities", ply)
            BLVD1954.Heat.Add("district", row.district, 2, "Inspection in " .. row.name, ply)
            BLVD1954.Heat.Add("player", row.ownerCharID, 2, "Business inspection pressure", ply)
        end

        BLVD1954.Data.QueueSave()
        return true, "Inspection found issues. Evidence packet filed as " .. tostring(evidenceID) .. "."
    end

    BLVD1954.Data.QueueSave()
    return true, "Inspection complete. No major inconsistency recorded."
end

net.Receive("blvd1954_business_action", function(_, ply)
    if not core.IsValidPlayer(ply) then
        return
    end

    local clerkEnt = net.ReadEntity()
    local action = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.short)
    local businessID = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.short)
    local fieldA = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.long)
    local fieldB = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.long)

    if action == "refresh" then
        business.OpenMenu(ply, clerkEnt)
        return
    end

    if not IsValid(clerkEnt) or clerkEnt:GetClass() ~= "blvd_business_clerk" or not core.InUseRange(ply, clerkEnt) then
        core.Notify(ply, "Stand at business clerk before changing records.", "error")
        return
    end

    local ok, message = false, "Unknown business action."

    if action == "create" then
        ok, message = business.Create(ply, fieldA, fieldB, businessID)
        if ok then
            message = "Business registered under ID " .. message .. "."
        end
    else
        local row = business.GetByID(businessID)
        if not row then
            core.Notify(ply, "Business not found. Refresh and try again.", "error")
            business.OpenMenu(ply, clerkEnt)
            return
        end

        if action == "deposit_legal" then
            if not canManageBusiness(ply, row) then
                ok, message = false, "You can only manage your own business records."
            else
                local amount = math.floor(tonumber(fieldA) or 0)
                if amount <= 0 or amount > BLVD1954.Config.Business.maxDepositPerAction then
                    ok, message = false, "Deposit must be between 1 and " .. BLVD1954.Config.Business.maxDepositPerAction .. "."
                else
                    local paid, err = core.TakeMoney(ply, amount)
                    if not paid then
                        ok, message = false, err
                    else
                        row.legalIncome = row.legalIncome + amount
                        appendLedgerEntry(row, ply, "Legal income deposit: $" .. amount)
                        ok, message = true, "Legal income recorded."
                    end
                end
            end
        elseif action == "deposit_suspicious" then
            if not canManageBusiness(ply, row) then
                ok, message = false, "You can only manage your own business records."
            else
                local amount = math.floor(tonumber(fieldA) or 0)
                if amount <= 0 or amount > BLVD1954.Config.Business.maxDepositPerAction then
                    ok, message = false, "Suspicious deposit must be between 1 and " .. BLVD1954.Config.Business.maxDepositPerAction .. "."
                else
                    local paid, err = core.TakeMoney(ply, amount)
                    if not paid then
                        ok, message = false, err
                    else
                        row.suspiciousIncome = row.suspiciousIncome + amount
                        appendLedgerEntry(row, ply, "Suspicious intake recorded.")
                        if BLVD1954.Heat and BLVD1954.Heat.Add then
                            BLVD1954.Heat.Add("business", row.id, 4, "Suspicious income recorded", ply)
                            BLVD1954.Heat.Add("district", row.district, 1, "Suspicious business activity", ply)
                        end
                        ok, message = true, "Suspicious income tucked into records. Risk of exposure increased."
                    end
                end
            end
        elseif action == "launder" then
            if not canManageBusiness(ply, row) then
                ok, message = false, "Only business owner can launder through this front."
            else
                local amount = math.floor(tonumber(fieldA) or 0)
                if amount <= 0 or amount > row.suspiciousIncome then
                    ok, message = false, "Launder amount must be positive and within suspicious balance."
                else
                    local legalOut = math.floor(amount * BLVD1954.Config.Business.launderRate)
                    row.suspiciousIncome = row.suspiciousIncome - amount
                    row.legalIncome = row.legalIncome + legalOut
                    appendLedgerEntry(row, ply, "Laundered $" .. amount .. " into $" .. legalOut .. " legal revenue.")

                    if BLVD1954.Heat and BLVD1954.Heat.Add then
                        BLVD1954.Heat.Add("business", row.id, 5, "Money laundering transaction", ply)
                        BLVD1954.Heat.Add("district", row.district, 2, "Unusual accounting pattern", ply)
                    end

                    ok, message = true, "Laundering complete. Converted amount appears in legal ledger."
                end
            end
        elseif action == "status" then
            if not canManageBusiness(ply, row) then
                ok, message = false, "Only owner can update front status."
            else
                local status = string.lower(fieldA)
                if not business.IsValidStatus(status) then
                    ok, message = false, "Status must be clean, suspicious, or dirty."
                else
                    row.status = status
                    appendLedgerEntry(row, ply, "Status changed to " .. status .. ".")
                    ok, message = true, "Business status updated."
                end
            end
        elseif action == "employee" then
            if not canManageBusiness(ply, row) then
                ok, message = false, "Only owner can add employee records."
            else
                local employeeName = core.ClampText(fieldA, BLVD1954.Config.MaxTextLength.short)
                local roleName = core.ClampText(fieldB, BLVD1954.Config.MaxTextLength.short)
                if employeeName == "" then
                    ok, message = false, "Employee name cannot be empty."
                else
                    table.insert(row.employeeRecords, {
                        name = employeeName,
                        role = roleName ~= "" and roleName or "staff",
                        recordedAt = os.time()
                    })
                    appendLedgerEntry(row, ply, "Employee record added: " .. employeeName)
                    ok, message = true, "Employee record logged."
                end
            end
        elseif action == "ledger_note" then
            if not canManageBusiness(ply, row) then
                ok, message = false, "Only owner can add private ledger notes."
            else
                local note = core.ClampText(fieldA, BLVD1954.Config.MaxTextLength.medium)
                if note == "" then
                    ok, message = false, "Ledger note cannot be blank."
                else
                    appendLedgerEntry(row, ply, note)
                    ok, message = true, "Ledger note added."
                end
            end
        elseif action == "inspect" then
            ok, message = performInspection(ply, row)
        end
    end

    if ok then
        BLVD1954.Data.QueueSave()
    end

    core.Notify(ply, message, ok and "success" or "error")
    business.OpenMenu(ply, clerkEnt)
end)

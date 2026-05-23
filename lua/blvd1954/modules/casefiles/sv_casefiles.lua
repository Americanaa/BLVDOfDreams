if not BLVD1954.Config.Modules.casefiles then
    return
end

BLVD1954 = BLVD1954 or {}
BLVD1954.CaseFiles = BLVD1954.CaseFiles or {}

local caseFiles = BLVD1954.CaseFiles
local core = BLVD1954.Core

local function getStore()
    local data = BLVD1954.Data.GetTable()
    data.cases = data.cases or {}
    return data.cases
end

local function normalizeListComma(text, maxLen)
    local out = {}
    text = string.Trim(tostring(text or ""))

    for _, piece in ipairs(string.Explode(",", text, false)) do
        local clipped = core.ClampText(piece, maxLen or BLVD1954.Config.MaxTextLength.short)
        if clipped ~= "" then
            table.insert(out, clipped)
        end
    end

    return out
end

local function caseSnapshot(record)
    local score, strength = caseFiles.EvaluateStrength(record)
    local ready, reason = caseFiles.CheckWarrantReadiness(record)

    return {
        id = record.id,
        title = record.title,
        crimeType = record.crimeType,
        suspects = core.SafeList(record.suspects),
        victims = core.SafeList(record.victims),
        witnesses = core.SafeList(record.witnesses),
        evidence = core.SafeList(record.evidence),
        notes = core.SafeList(record.notes),
        assigned = core.SafeList(record.assigned),
        status = record.status,
        recommendedCharges = core.SafeList(record.recommendedCharges),
        reviewedBy = record.reviewedBy,
        updatedAt = record.updatedAt,
        score = score,
        strength = strength,
        warrantReady = ready,
        warrantGuidance = reason
    }
end

function caseFiles.EvaluateStrength(record)
    local score = 0

    for _, evidenceID in ipairs(record.evidence or {}) do
        local evidenceRecord = BLVD1954.Evidence and BLVD1954.Evidence.GetByID and BLVD1954.Evidence.GetByID(evidenceID)
        if evidenceRecord then
            score = score + math.Clamp(tonumber(evidenceRecord.quality) or 1, 1, 5)
        end
    end

    score = score + (#(record.witnesses or {}) * 2)

    local strength = "Weak"
    if score >= 18 then
        strength = "Court-ready"
    elseif score >= 11 then
        strength = "Strong"
    elseif score >= 6 then
        strength = "Developing"
    end

    return score, strength
end

function caseFiles.CheckWarrantReadiness(record)
    local witnessCount = #(record.witnesses or {})
    local physicalCount = 0

    for _, evidenceID in ipairs(record.evidence or {}) do
        local e = BLVD1954.Evidence and BLVD1954.Evidence.GetByID and BLVD1954.Evidence.GetByID(evidenceID)
        if e then
            local info = BLVD1954.Config.EvidenceTypes[e.type]
            if info and info.category == "physical" then
                physicalCount = physicalCount + 1
            end
        end
    end

    if witnessCount < BLVD1954.Config.Case.witnessRequirement and physicalCount < BLVD1954.Config.Case.minPhysicalForWarrant then
        return false, "You need at least one witness statement or one physical evidence item before requesting a warrant."
    end

    return true, "Warrant packet minimum met. Add detail notes and target specifics before submission."
end

function caseFiles.GetByID(caseID)
    return getStore()[caseID]
end

function caseFiles.OpenMenu(ply, deskEnt)
    if not core.CanUsePoliceTools(ply) then
        core.Notify(ply, "Only police personnel may access case files.", "error")
        return
    end

    if not IsValid(deskEnt) or deskEnt:GetClass() ~= "blvd_case_desk" or not core.InUseRange(ply, deskEnt) then
        core.Notify(ply, "Stand at the detective desk to open case folders.", "error")
        return
    end

    local snapshots = {}
    for _, record in pairs(getStore()) do
        table.insert(snapshots, caseSnapshot(record))
    end

    table.sort(snapshots, function(a, b)
        return (a.updatedAt or 0) > (b.updatedAt or 0)
    end)

    net.Start("blvd1954_open_case_files")
        net.WriteEntity(deskEnt)
        net.WriteTable(snapshots)
    net.Send(ply)
end

function caseFiles.CreateCase(ply, title, crimeType)
    if not core.CanUsePoliceTools(ply) then
        return false, "Only police can open a case file."
    end

    local id = BLVD1954.Data.NextID("casefile", "CASE")
    local record = {
        id = id,
        title = core.ClampText(title, BLVD1954.Config.MaxTextLength.medium),
        crimeType = core.ClampText(crimeType, BLVD1954.Config.MaxTextLength.short),
        suspects = {},
        victims = {},
        witnesses = {},
        evidence = {},
        notes = {},
        assigned = {ply:Nick()},
        status = "open",
        recommendedCharges = {},
        createdBy = ply:Nick(),
        reviewedBy = "",
        updatedAt = os.time()
    }

    if record.title == "" then
        return false, "Case title cannot be blank."
    end

    if record.crimeType == "" then
        return false, "Pick a crime type for filing."
    end

    getStore()[id] = record
    BLVD1954.Data.QueueSave()
    return true, id
end

local function touchCase(record)
    record.updatedAt = os.time()
    BLVD1954.Data.QueueSave()
end

function caseFiles.AttachEvidence(ply, caseID, evidenceID)
    if not core.CanUsePoliceTools(ply) then
        return false, "Only police can link evidence to a case."
    end

    local record = caseFiles.GetByID(caseID)
    if not record then
        return false, "Case file not found."
    end

    local evidenceRecord = BLVD1954.Evidence and BLVD1954.Evidence.GetByID and BLVD1954.Evidence.GetByID(evidenceID)
    if not evidenceRecord then
        return false, "Evidence item not found."
    end

    if not table.HasValue(record.evidence, evidenceID) then
        table.insert(record.evidence, evidenceID)
    end

    evidenceRecord.linkedCase = caseID
    if BLVD1954.Evidence and BLVD1954.Evidence.AddCustodyEntry then
        BLVD1954.Evidence.AddCustodyEntry(evidenceID, ply, "linked_case", "Attached to case folder", caseID)
    end

    touchCase(record)
    return true, "Evidence attached to " .. caseID .. "."
end

net.Receive("blvd1954_case_action", function(_, ply)
    if not core.IsValidPlayer(ply) then
        return
    end

    local deskEnt = net.ReadEntity()
    local action = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.short)

    if not core.CanUsePoliceTools(ply) then
        core.Notify(ply, "Unauthorized case action blocked.", "error")
        return
    end

    if action == "refresh" then
        caseFiles.OpenMenu(ply, deskEnt)
        return
    end

    if not IsValid(deskEnt) or deskEnt:GetClass() ~= "blvd_case_desk" or not core.InUseRange(ply, deskEnt) then
        core.Notify(ply, "Move to the detective desk before editing case files.", "error")
        return
    end

    local caseID = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.short)
    local fieldA = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.long)
    local fieldB = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.long)

    local ok, message = false, "Unknown case action."

    if action == "create" then
        ok, message = caseFiles.CreateCase(ply, fieldA, fieldB)
        if ok then
            message = "New case created: " .. message
        end
    else
        local record = caseFiles.GetByID(caseID)
        if not record then
            core.Notify(ply, "Case record does not exist. Refresh folders.", "error")
            caseFiles.OpenMenu(ply, deskEnt)
            return
        end

        if action == "add_person" then
            local roleType = string.lower(fieldA)
            local personName = core.ClampText(fieldB, BLVD1954.Config.MaxTextLength.short)

            if personName == "" then
                ok, message = false, "Name is blank. Enter a person for this role."
            elseif roleType == "suspect" then
                table.insert(record.suspects, personName)
                ok, message = true, "Suspect added."
            elseif roleType == "victim" then
                table.insert(record.victims, personName)
                ok, message = true, "Victim added."
            elseif roleType == "witness" then
                table.insert(record.witnesses, personName)
                ok, message = true, "Witness added."
            else
                ok, message = false, "Role must be suspect, victim, or witness."
            end
        elseif action == "add_note" then
            if fieldA == "" then
                ok, message = false, "Case note cannot be empty."
            else
                table.insert(record.notes, {
                    by = ply:Nick(),
                    at = os.time(),
                    text = fieldA
                })
                ok, message = true, "Case note added."
            end
        elseif action == "assign" then
            local officerName = core.ClampText(fieldA, BLVD1954.Config.MaxTextLength.short)
            if officerName == "" then
                ok, message = false, "Enter an officer name to assign."
            else
                table.insert(record.assigned, officerName)
                ok, message = true, "Officer assigned."
            end
        elseif action == "status" then
            local status = string.lower(core.ClampText(fieldA, BLVD1954.Config.MaxTextLength.short))
            if not caseFiles.IsValidStatus(status) then
                ok, message = false, "Invalid status. Use open / active investigation / awaiting warrant / raid approved / closed."
            else
                record.status = status
                ok, message = true, "Case status updated."
            end
        elseif action == "charges" then
            record.recommendedCharges = normalizeListComma(fieldA, BLVD1954.Config.MaxTextLength.short)
            ok, message = true, "Recommended charges updated."
        elseif action == "warrant_check" then
            local ready, reason = caseFiles.CheckWarrantReadiness(record)
            ok = ready
            message = reason
        elseif action == "review" then
            if not core.CanReviewCaseFile(ply) then
                ok, message = false, "Only supervisors or DA may review this file."
            else
                record.reviewedBy = ply:Nick()
                ok, message = true, "Case reviewed and signed by " .. ply:Nick() .. "."
            end
        end

        if ok then
            touchCase(record)
        end
    end

    core.Notify(ply, message, ok and "success" or "error")
    caseFiles.OpenMenu(ply, deskEnt)
end)

if not BLVD1954.Config.Modules.evidence then
    return
end

BLVD1954 = BLVD1954 or {}
BLVD1954.Evidence = BLVD1954.Evidence or {}

local evidence = BLVD1954.Evidence
local core = BLVD1954.Core

local function getStore()
    local data = BLVD1954.Data.GetTable()
    data.evidence = data.evidence or {}
    return data.evidence
end

local function sanitizeEvidenceRecord(record)
    return {
        id = record.id,
        type = record.type,
        label = record.label,
        description = record.description,
        quality = record.quality,
        district = record.district,
        status = record.status,
        linkedCase = record.linkedCase,
        createdAt = record.createdAt,
        collectedBy = record.collectedByName,
        notes = core.SafeList(record.notes),
        custody = core.SafeList(record.custody)
    }
end

function evidence.AddCustodyEntry(evidenceID, actor, action, notes, linkedCase)
    local record = getStore()[evidenceID]
    if not record then
        return false
    end

    record.custody = record.custody or {}
    table.insert(record.custody, {
        actor = IsValid(actor) and actor:Nick() or "System",
        actorCharID = IsValid(actor) and core.GetCharacterID(actor) or "system",
        action = core.ClampText(action or "updated", BLVD1954.Config.MaxTextLength.short),
        notes = core.ClampText(notes or "", BLVD1954.Config.MaxTextLength.medium),
        linkedCase = core.ClampText(linkedCase or "", BLVD1954.Config.MaxTextLength.short),
        timestamp = os.time()
    })

    BLVD1954.Data.QueueSave()
    return true
end

function evidence.GetByID(evidenceID)
    return getStore()[evidenceID]
end

function evidence.GetSnapshotForPlayer(ply)
    local out = {}
    local charID = core.GetCharacterID(ply)

    for _, record in pairs(getStore()) do
        local canView = core.CanUsePoliceTools(ply)
            or record.holderCharacterID == charID
            or (record.createdByCharID == charID and record.status ~= "locker")

        if canView then
            table.insert(out, sanitizeEvidenceRecord(record))
        end
    end

    table.sort(out, function(a, b)
        return (a.createdAt or 0) > (b.createdAt or 0)
    end)

    return out
end

function evidence.CreateEvidence(payload)
    payload = istable(payload) and payload or {}

    local typeID = core.ClampText(payload.type, BLVD1954.Config.MaxTextLength.short)
    if not evidence.IsValidType(typeID) then
        return false, "Evidence type is invalid."
    end

    local sourcePlayer = payload.sourcePlayer
    local ownerCharID = IsValid(sourcePlayer) and core.GetCharacterID(sourcePlayer) or "system"

    local id = BLVD1954.Data.NextID("evidence", "EVD")
    local record = {
        id = id,
        type = typeID,
        label = core.ClampText(payload.label ~= "" and payload.label or evidence.GetDefaultLabel(typeID), BLVD1954.Config.MaxTextLength.medium),
        description = core.ClampText(payload.description or "", BLVD1954.Config.MaxTextLength.long),
        quality = math.Clamp(tonumber(payload.quality or evidence.GetQuality(typeID)) or 1, 1, 5),
        district = core.ClampText(payload.district or "unknown", BLVD1954.Config.MaxTextLength.short),
        status = "scene",
        linkedCase = "",
        createdAt = os.time(),
        createdByCharID = ownerCharID,
        createdByName = IsValid(sourcePlayer) and sourcePlayer:Nick() or "System",
        position = payload.position,
        notes = {},
        custody = {}
    }

    getStore()[id] = record
    evidence.AddCustodyEntry(id, sourcePlayer, "created", "Evidence created", "")
    BLVD1954.Data.QueueSave()

    return true, id
end

function evidence.SpawnWorldEvidence(position, payload)
    if not position or not isvector(position) then
        return false, "Invalid location for evidence."
    end

    payload = payload or {}
    payload.position = position

    local ok, result = evidence.CreateEvidence(payload)
    if not ok then
        return false, result
    end

    local ent = ents.Create("blvd_evidence_item")
    if not IsValid(ent) then
        return false, "Failed to spawn evidence entity."
    end

    ent:SetPos(position + Vector(0, 0, 8))
    ent:SetEvidenceID(result)
    ent:Spawn()

    return true, result
end

function evidence.BagEvidence(ply, evidenceID, reason)
    if not core.CanUsePoliceTools(ply) then
        return false, "Only police can bag evidence. Ask a detective or patrol officer."
    end

    local record = evidence.GetByID(evidenceID)
    if not record then
        return false, "Evidence was not found. Refresh the menu."
    end

    if record.status == "locker" then
        return false, "That evidence is already locked in storage."
    end

    record.status = "bagged"
    record.holderCharacterID = core.GetCharacterID(ply)
    record.collectedByName = ply:Nick()
    record.collectedAt = os.time()
    evidence.AddCustodyEntry(evidenceID, ply, "bagged", reason or "Collected at scene", record.linkedCase)
    BLVD1954.Data.QueueSave()

    return true
end

function evidence.StoreInLocker(ply, lockerEnt, evidenceID, note)
    if not core.CanUsePoliceTools(ply) then
        return false, "Only police can store evidence."
    end

    if not IsValid(lockerEnt) or lockerEnt:GetClass() ~= "blvd_evidence_room" or not core.InUseRange(ply, lockerEnt) then
        return false, "Stand near the evidence room before storing items."
    end

    local record = evidence.GetByID(evidenceID)
    if not record then
        return false, "That evidence item could not be found."
    end

    local charID = core.GetCharacterID(ply)
    if record.holderCharacterID ~= charID and record.status ~= "locker" then
        return false, "You are not carrying this evidence bag."
    end

    record.status = "locker"
    record.lockerEntity = lockerEnt:EntIndex()
    record.holderCharacterID = ""
    evidence.AddCustodyEntry(evidenceID, ply, "stored", note ~= "" and note or "Stored in evidence room", record.linkedCase)
    BLVD1954.Data.QueueSave()

    return true
end

function evidence.RetrieveFromLocker(ply, lockerEnt, evidenceID)
    if not core.CanUsePoliceTools(ply) then
        return false, "Only police can retrieve evidence."
    end

    if not IsValid(lockerEnt) or lockerEnt:GetClass() ~= "blvd_evidence_room" or not core.InUseRange(ply, lockerEnt) then
        return false, "Move to the evidence room locker first."
    end

    local record = evidence.GetByID(evidenceID)
    if not record then
        return false, "Evidence entry missing. Refresh and try again."
    end

    if record.status ~= "locker" then
        return false, "That item is not currently stored in the locker."
    end

    record.status = "bagged"
    record.holderCharacterID = core.GetCharacterID(ply)
    evidence.AddCustodyEntry(evidenceID, ply, "retrieved", "Pulled from locker", record.linkedCase)
    BLVD1954.Data.QueueSave()

    return true
end

function evidence.OpenEvidenceRoomMenu(ply, lockerEnt)
    if not core.CanUsePoliceTools(ply) then
        core.Notify(ply, "You must be police to access the evidence room.", "error")
        return
    end

    if not IsValid(lockerEnt) or lockerEnt:GetClass() ~= "blvd_evidence_room" or not core.InUseRange(ply, lockerEnt) then
        core.Notify(ply, "Stand by the evidence room window to access inventory.", "error")
        return
    end

    net.Start("blvd1954_open_evidence_room")
        net.WriteEntity(lockerEnt)
        net.WriteTable(evidence.GetSnapshotForPlayer(ply))
    net.Send(ply)
end

net.Receive("blvd1954_evidence_room_action", function(_, ply)
    if not core.IsValidPlayer(ply) then
        return
    end

    local lockerEnt = net.ReadEntity()
    local action = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.short)

    if not core.CanUsePoliceTools(ply) then
        core.Notify(ply, "Unauthorized evidence action blocked.", "error")
        return
    end

    if action == "refresh" then
        evidence.OpenEvidenceRoomMenu(ply, lockerEnt)
        return
    end

    local evidenceID = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.short)
    local aux = core.ClampText(net.ReadString(), BLVD1954.Config.MaxTextLength.long)
    local ok, message = false, "Unknown evidence action."

    if action == "store" then
        ok, message = evidence.StoreInLocker(ply, lockerEnt, evidenceID, aux)
    elseif action == "retrieve" then
        ok, message = evidence.RetrieveFromLocker(ply, lockerEnt, evidenceID)
    elseif action == "link_case" then
        if not BLVD1954.CaseFiles or not BLVD1954.CaseFiles.AttachEvidence then
            ok, message = false, "Case file module is unavailable."
        else
            ok, message = BLVD1954.CaseFiles.AttachEvidence(ply, aux, evidenceID)
        end
    elseif action == "add_note" then
        local record = evidence.GetByID(evidenceID)
        if record then
            record.notes = record.notes or {}
            table.insert(record.notes, {
                by = ply:Nick(),
                at = os.time(),
                text = aux
            })
            evidence.AddCustodyEntry(evidenceID, ply, "note", aux, record.linkedCase)
            BLVD1954.Data.QueueSave()
            ok, message = true, "Evidence note added to chain-of-custody."
        else
            ok, message = false, "Evidence record not found."
        end
    end

    core.Notify(ply, message, ok and "success" or "error")
    evidence.OpenEvidenceRoomMenu(ply, lockerEnt)
end)

concommand.Add("blvd1954_spawn_evidence", function(ply, _, args)
    if IsValid(ply) and not ply:IsAdmin() then
        return
    end

    local typeID = core.ClampText(args[1] or "ledger", BLVD1954.Config.MaxTextLength.short)
    if not evidence.IsValidType(typeID) then
        if IsValid(ply) then
            core.Notify(ply, "Invalid evidence type. Example: ledger or betting_slip.", "error")
        end
        return
    end

    local pos = IsValid(ply) and ply:GetEyeTrace().HitPos or Vector(0, 0, 0)
    local ok, result = evidence.SpawnWorldEvidence(pos, {
        type = typeID,
        label = evidence.GetDefaultLabel(typeID),
        description = "Field-generated evidence marker for investigation workflow tests.",
        sourcePlayer = IsValid(ply) and ply or nil,
        district = "hollywood"
    })

    if IsValid(ply) then
        core.Notify(ply, ok and ("Spawned evidence ID " .. result) or result, ok and "success" or "error")
    end
end)

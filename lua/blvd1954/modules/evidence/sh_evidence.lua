BLVD1954 = BLVD1954 or {}
BLVD1954.Evidence = BLVD1954.Evidence or {}

local evidence = BLVD1954.Evidence

function evidence.GetTypeData(typeID)
    return BLVD1954.Config.EvidenceTypes[typeID]
end

function evidence.IsValidType(typeID)
    return evidence.GetTypeData(typeID) ~= nil
end

function evidence.GetDefaultLabel(typeID)
    local info = evidence.GetTypeData(typeID)
    if not info then
        return "Unknown Evidence"
    end

    return info.name
end

function evidence.GetQuality(typeID)
    local info = evidence.GetTypeData(typeID)
    if not info then
        return 1
    end

    return math.Clamp(tonumber(info.quality) or 1, 1, 5)
end

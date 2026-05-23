BLVD1954 = BLVD1954 or {}
BLVD1954.CaseFiles = BLVD1954.CaseFiles or {}

local caseFiles = BLVD1954.CaseFiles

caseFiles.Statuses = {
    "open",
    "active investigation",
    "awaiting warrant",
    "raid approved",
    "closed"
}

function caseFiles.IsValidStatus(status)
    status = string.lower(string.Trim(tostring(status or "")))
    for _, option in ipairs(caseFiles.Statuses) do
        if option == status then
            return true
        end
    end

    return false
end

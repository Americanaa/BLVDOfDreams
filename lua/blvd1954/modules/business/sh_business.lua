BLVD1954 = BLVD1954 or {}
BLVD1954.Business = BLVD1954.Business or {}

local business = BLVD1954.Business

business.Statuses = {
    clean = true,
    suspicious = true,
    dirty = true
}

function business.IsValidStatus(status)
    status = string.lower(string.Trim(tostring(status or "")))
    return business.Statuses[status] == true
end

function business.IsValidFrontType(frontType)
    frontType = string.lower(string.Trim(tostring(frontType or "")))

    for _, available in ipairs(BLVD1954.Config.Business.frontTypes) do
        if frontType == available then
            return true
        end
    end

    return false
end

BLVD1954 = BLVD1954 or {}
BLVD1954.Heat = BLVD1954.Heat or {}

local heat = BLVD1954.Heat

heat.Scopes = {
    player = "players",
    family = "families",
    business = "businesses",
    district = "districts"
}

function heat.ResolveBucket(scope)
    return heat.Scopes[scope]
end

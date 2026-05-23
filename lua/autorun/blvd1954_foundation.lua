BLVD1954 = BLVD1954 or {}

local sharedFiles = {
    "blvd1954/config/sh_config.lua",
    "blvd1954/core/sh_core.lua",
    "blvd1954/modules/evidence/sh_evidence.lua",
    "blvd1954/modules/casefiles/sh_casefiles.lua",
    "blvd1954/modules/heat/sh_heat.lua",
    "blvd1954/modules/business/sh_business.lua",
    "blvd1954/modules/tutorial/sh_tutorial.lua"
}

local serverFiles = {
    "blvd1954/core/sv_data.lua",
    "blvd1954/core/sv_network.lua",
    "blvd1954/modules/evidence/sv_evidence.lua",
    "blvd1954/modules/casefiles/sv_casefiles.lua",
    "blvd1954/modules/heat/sv_heat.lua",
    "blvd1954/modules/business/sv_business.lua",
    "blvd1954/modules/tutorial/sv_tutorial.lua"
}

local clientFiles = {
    "blvd1954/core/cl_style.lua",
    "blvd1954/modules/evidence/cl_evidence.lua",
    "blvd1954/modules/casefiles/cl_casefiles.lua",
    "blvd1954/modules/heat/cl_heat.lua",
    "blvd1954/modules/business/cl_business.lua",
    "blvd1954/modules/tutorial/cl_tutorial.lua"
}

for _, filePath in ipairs(sharedFiles) do
    if SERVER then
        AddCSLuaFile(filePath)
    end

    include(filePath)
end

if SERVER then
    for _, filePath in ipairs(serverFiles) do
        include(filePath)
    end

    for _, filePath in ipairs(clientFiles) do
        AddCSLuaFile(filePath)
    end
else
    for _, filePath in ipairs(clientFiles) do
        include(filePath)
    end
end

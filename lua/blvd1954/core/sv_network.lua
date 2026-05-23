local networkStrings = {
    "blvd1954_notify",
    "blvd1954_open_evidence_room",
    "blvd1954_evidence_room_action",
    "blvd1954_open_case_files",
    "blvd1954_case_action",
    "blvd1954_open_heat_board",
    "blvd1954_heat_action",
    "blvd1954_open_business_menu",
    "blvd1954_business_action",
    "blvd1954_open_tutorial",
    "blvd1954_tutorial_action"
}

for _, strName in ipairs(networkStrings) do
    util.AddNetworkString(strName)
end

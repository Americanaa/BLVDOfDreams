if not BLVD1954.Config.Modules.casefiles then
    return
end

BLVD1954 = BLVD1954 or {}
BLVD1954.CaseFiles = BLVD1954.CaseFiles or {}

local function sendCaseAction(deskEnt, action, caseID, fieldA, fieldB)
    net.Start("blvd1954_case_action")
        net.WriteEntity(deskEnt)
        net.WriteString(action or "")
        if action ~= "refresh" then
            net.WriteString(caseID or "")
            net.WriteString(fieldA or "")
            net.WriteString(fieldB or "")
        end
    net.SendToServer()
end

local function joinList(list)
    if not istable(list) or #list == 0 then
        return "-"
    end

    return table.concat(list, ", ")
end

local function openCaseMenu(deskEnt, cases)
    local frame = BLVD1954.UI.MakeFrame("Detective Case Files", 1120, 720)
    BLVD1954.UI.AddHelpButtons(frame, "case_files", "Create a case, add people and notes, attach evidence, then run warrant readiness checks.")

    local steps = vgui.Create("DLabel", frame)
    steps:Dock(TOP)
    steps:DockMargin(8, 2, 8, 6)
    steps:SetWrap(true)
    steps:SetAutoStretchVertical(true)
    steps:SetFont("BLVD1954_Body")
    steps:SetText("Step 1: Create a case title and crime type.\nStep 2: Add suspects, victims, and witnesses.\nStep 3: Link evidence from evidence room.\nStep 4: Use Warrant Check to see what is missing.")

    local splitter = vgui.Create("DHorizontalDivider", frame)
    splitter:Dock(FILL)
    splitter:DockMargin(8, 0, 8, 8)
    splitter:SetLeftWidth(430)
    splitter:SetDividerWidth(6)

    local left = vgui.Create("DPanel", splitter)
    left:DockPadding(6, 6, 6, 6)
    left.Paint = function(_, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(222, 212, 188, 180))
    end
    splitter:SetLeft(left)

    local right = vgui.Create("DPanel", splitter)
    right:DockPadding(6, 6, 6, 6)
    right.Paint = function(_, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(226, 217, 196, 180))
    end
    splitter:SetRight(right)

    local list = vgui.Create("DListView", left)
    list:Dock(FILL)
    list:AddColumn("Case ID"):SetFixedWidth(105)
    list:AddColumn("Title")
    list:AddColumn("Status"):SetFixedWidth(120)
    list:AddColumn("Strength"):SetFixedWidth(100)
    list:AddColumn("Score"):SetFixedWidth(60)

    local selectedID
    local selectedCase

    for _, c in ipairs(cases or {}) do
        local row = list:AddLine(c.id, c.title, c.status, c.strength, tostring(c.score or 0))
        row.caseData = c
    end

    local details = vgui.Create("RichText", right)
    details:Dock(TOP)
    details:SetTall(345)
    details.PerformLayout = function(self)
        self:SetFontInternal("BLVD1954_Small")
        self:SetFGColor(Color(20, 20, 18))
    end

    local function refreshDetails()
        details:SetText("")
        if not selectedCase then
            details:AppendText("Select a case file to see suspects, witnesses, evidence, and warrant guidance.")
            return
        end

        details:AppendText("Case: " .. selectedCase.id .. " - " .. selectedCase.title .. "\n")
        details:AppendText("Crime Type: " .. selectedCase.crimeType .. "\n")
        details:AppendText("Status: " .. selectedCase.status .. "\n")
        details:AppendText("Case Strength: " .. selectedCase.strength .. " (Score " .. tostring(selectedCase.score or 0) .. ")\n")
        details:AppendText("Warrant Ready: " .. (selectedCase.warrantReady and "Yes" or "No") .. "\n")
        details:AppendText("Warrant Guidance: " .. selectedCase.warrantGuidance .. "\n")
        details:AppendText("Reviewed By: " .. (selectedCase.reviewedBy ~= "" and selectedCase.reviewedBy or "Not yet") .. "\n\n")
        details:AppendText("Suspects: " .. joinList(selectedCase.suspects) .. "\n")
        details:AppendText("Victims: " .. joinList(selectedCase.victims) .. "\n")
        details:AppendText("Witnesses: " .. joinList(selectedCase.witnesses) .. "\n")
        details:AppendText("Evidence IDs: " .. joinList(selectedCase.evidence) .. "\n")
        details:AppendText("Assigned Officers: " .. joinList(selectedCase.assigned) .. "\n")
        details:AppendText("Charges: " .. joinList(selectedCase.recommendedCharges) .. "\n")
    end

    list.OnRowSelected = function(_, _, row)
        selectedID = row:GetValue(1)
        selectedCase = row.caseData
        refreshDetails()
    end

    refreshDetails()

    local titleInput = vgui.Create("DTextEntry", right)
    titleInput:Dock(TOP)
    titleInput:DockMargin(0, 6, 0, 4)
    titleInput:SetPlaceholderText("New case title")

    local crimeInput = vgui.Create("DTextEntry", right)
    crimeInput:Dock(TOP)
    crimeInput:DockMargin(0, 0, 0, 6)
    crimeInput:SetPlaceholderText("Crime type (bookmaking, extortion, blackmail, etc.)")

    local actionInputA = vgui.Create("DTextEntry", right)
    actionInputA:Dock(TOP)
    actionInputA:DockMargin(0, 0, 0, 4)
    actionInputA:SetPlaceholderText("Action input A (name, status, note, or charges comma list)")

    local actionInputB = vgui.Create("DTextEntry", right)
    actionInputB:Dock(TOP)
    actionInputB:DockMargin(0, 0, 0, 6)
    actionInputB:SetPlaceholderText("Action input B (role name for add_person)")

    local function selectedNeeded()
        if not selectedID then
            notification.AddLegacy("Select a case first.", NOTIFY_ERROR, 5)
            return false
        end

        return true
    end

    local buttonGrid = vgui.Create("DIconLayout", right)
    buttonGrid:Dock(FILL)
    buttonGrid:SetSpaceY(4)
    buttonGrid:SetSpaceX(4)

    local function addActionButton(label, callback)
        local btn = buttonGrid:Add("DButton")
        btn:SetSize(322, 30)
        btn:SetText(label)
        btn.DoClick = callback
    end

    addActionButton("Create Case Folder", function()
        local title = string.Trim(titleInput:GetText() or "")
        local crimeType = string.Trim(crimeInput:GetText() or "")
        if title == "" or crimeType == "" then
            notification.AddLegacy("Enter both title and crime type.", NOTIFY_ERROR, 5)
            return
        end

        sendCaseAction(deskEnt, "create", "", title, crimeType)
        frame:Close()
    end)

    addActionButton("Add Person to Case", function()
        if not selectedNeeded() then
            return
        end

        local roleName = string.lower(string.Trim(actionInputA:GetText() or ""))
        local personName = string.Trim(actionInputB:GetText() or "")
        if roleName == "" or personName == "" then
            notification.AddLegacy("Use input A for role (suspect/victim/witness), input B for name.", NOTIFY_ERROR, 5)
            return
        end

        sendCaseAction(deskEnt, "add_person", selectedID, roleName, personName)
        frame:Close()
    end)

    addActionButton("Add Case Note", function()
        if not selectedNeeded() then
            return
        end

        local note = string.Trim(actionInputA:GetText() or "")
        if note == "" then
            notification.AddLegacy("Write a case note in input A.", NOTIFY_ERROR, 5)
            return
        end

        sendCaseAction(deskEnt, "add_note", selectedID, note, "")
        frame:Close()
    end)

    addActionButton("Assign Officer (Input A)", function()
        if not selectedNeeded() then
            return
        end

        sendCaseAction(deskEnt, "assign", selectedID, actionInputA:GetText() or "", "")
        frame:Close()
    end)

    addActionButton("Set Status (Input A)", function()
        if not selectedNeeded() then
            return
        end

        sendCaseAction(deskEnt, "status", selectedID, actionInputA:GetText() or "", "")
        frame:Close()
    end)

    addActionButton("Set Recommended Charges (Input A comma list)", function()
        if not selectedNeeded() then
            return
        end

        sendCaseAction(deskEnt, "charges", selectedID, actionInputA:GetText() or "", "")
        frame:Close()
    end)

    addActionButton("Warrant Readiness Check", function()
        if not selectedNeeded() then
            return
        end

        sendCaseAction(deskEnt, "warrant_check", selectedID, "", "")
        frame:Close()
    end)

    addActionButton("Supervisor/DA Review Sign-Off", function()
        if not selectedNeeded() then
            return
        end

        sendCaseAction(deskEnt, "review", selectedID, "", "")
        frame:Close()
    end)

    addActionButton("Refresh Case Board", function()
        sendCaseAction(deskEnt, "refresh")
        frame:Close()
    end)
end

net.Receive("blvd1954_open_case_files", function()
    local deskEnt = net.ReadEntity()
    local cases = net.ReadTable() or {}
    openCaseMenu(deskEnt, cases)
end)

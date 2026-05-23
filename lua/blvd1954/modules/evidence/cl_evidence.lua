if not BLVD1954.Config.Modules.evidence then
    return
end

BLVD1954 = BLVD1954 or {}
BLVD1954.Evidence = BLVD1954.Evidence or {}

local evidence = BLVD1954.Evidence

local function sendEvidenceAction(lockerEnt, action, evidenceID, aux)
    net.Start("blvd1954_evidence_room_action")
        net.WriteEntity(lockerEnt)
        net.WriteString(action or "")
        if action ~= "refresh" then
            net.WriteString(evidenceID or "")
            net.WriteString(aux or "")
        end
    net.SendToServer()
end

local function openEvidenceMenu(lockerEnt, entries)
    local frame = BLVD1954.UI.MakeFrame("Evidence Room - Chain of Custody", 980, 670)
    BLVD1954.UI.AddHelpButtons(frame, "evidence_room", "Store bagged items, attach them to a case, and keep custody notes complete.")

    local instructions = vgui.Create("DLabel", frame)
    instructions:Dock(TOP)
    instructions:DockMargin(8, 2, 8, 6)
    instructions:SetWrap(true)
    instructions:SetAutoStretchVertical(true)
    instructions:SetFont("BLVD1954_Body")
    instructions:SetText("Step 1: Select evidence from the list.\nStep 2: Store it in locker or retrieve for review.\nStep 3: Link it to a case ID and write a custody note.\nIf an action fails, read the error message and fix location/permissions.")

    local left = vgui.Create("DPanel", frame)
    left:Dock(LEFT)
    left:SetWide(530)
    left:DockMargin(8, 0, 4, 8)
    left.Paint = function(_, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(220, 210, 186, 180))
    end

    local list = vgui.Create("DListView", left)
    list:Dock(FILL)
    list:DockMargin(6, 6, 6, 6)
    list:SetMultiSelect(false)
    list:AddColumn("ID"):SetFixedWidth(110)
    list:AddColumn("Type"):SetFixedWidth(150)
    list:AddColumn("Label")
    list:AddColumn("Status"):SetFixedWidth(90)
    list:AddColumn("Case"):SetFixedWidth(90)
    list:AddColumn("Quality"):SetFixedWidth(70)

    local selected
    local selectedData

    for _, entry in ipairs(entries or {}) do
        local line = list:AddLine(entry.id, entry.type, entry.label, entry.status, entry.linkedCase ~= "" and entry.linkedCase or "-", tostring(entry.quality or 1))
        line.entryData = entry
    end

    list.OnRowSelected = function(_, _, row)
        selected = row:GetValue(1)
        selectedData = row.entryData
    end

    local right = vgui.Create("DPanel", frame)
    right:Dock(FILL)
    right:DockMargin(4, 0, 8, 8)
    right.Paint = function(_, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(225, 216, 194, 180))
    end

    local details = vgui.Create("RichText", right)
    details:Dock(TOP)
    details:SetTall(290)
    details:DockMargin(8, 8, 8, 6)
    details.PerformLayout = function(self)
        self:SetFontInternal("BLVD1954_Small")
        self:SetFGColor(Color(20, 18, 16))
    end

    local function refreshDetails()
        details:SetText("")
        if not selectedData then
            details:AppendText("Select an evidence item to review chain-of-custody notes and actions.")
            return
        end

        details:AppendText("Evidence ID: " .. selectedData.id .. "\n")
        details:AppendText("Type: " .. selectedData.type .. "\n")
        details:AppendText("Label: " .. selectedData.label .. "\n")
        details:AppendText("Status: " .. selectedData.status .. "\n")
        details:AppendText("Quality: " .. tostring(selectedData.quality or 1) .. "\n")
        details:AppendText("Linked Case: " .. (selectedData.linkedCase ~= "" and selectedData.linkedCase or "None") .. "\n")
        details:AppendText("Collected By: " .. (selectedData.collectedBy or "Unknown") .. "\n\n")
        details:AppendText("Last Custody Entries:\n")

        local custody = selectedData.custody or {}
        for i = math.max(1, #custody - 4), #custody do
            local entry = custody[i]
            if entry then
                details:AppendText(string.format("- %s: %s (%s)\n", tostring(entry.actor), tostring(entry.action), tostring(entry.notes)))
            end
        end
    end

    list.OnRowSelected = function(_, _, row)
        selected = row:GetValue(1)
        selectedData = row.entryData
        refreshDetails()
    end

    refreshDetails()

    local caseEntry = vgui.Create("DTextEntry", right)
    caseEntry:Dock(TOP)
    caseEntry:DockMargin(8, 0, 8, 4)
    caseEntry:SetPlaceholderText("Case ID (example: CASE-00001)")
    caseEntry:SetTooltip("Attach selected evidence to a detective case file.")

    local noteEntry = vgui.Create("DTextEntry", right)
    noteEntry:Dock(TOP)
    noteEntry:DockMargin(8, 0, 8, 8)
    noteEntry:SetPlaceholderText("Custody note (what changed, where, why)")
    noteEntry:SetTooltip("Write clear notes the DA can understand in court.")

    local function requireSelection()
        if not selected then
            notification.AddLegacy("Pick evidence from the list first.", NOTIFY_ERROR, 5)
            return false
        end

        return true
    end

    local buttonPanel = vgui.Create("DPanel", right)
    buttonPanel:Dock(FILL)
    buttonPanel:DockMargin(8, 0, 8, 8)
    buttonPanel.Paint = nil

    local storeBtn = vgui.Create("DButton", buttonPanel)
    storeBtn:Dock(TOP)
    storeBtn:SetTall(32)
    storeBtn:DockMargin(0, 0, 0, 4)
    storeBtn:SetText("Store Selected in Locker")
    storeBtn:SetTooltip("Use when an officer has bagged evidence and is securing it.")
    storeBtn.DoClick = function()
        if not requireSelection() then
            return
        end

        sendEvidenceAction(lockerEnt, "store", selected, noteEntry:GetText())
        frame:Close()
    end

    local retrieveBtn = vgui.Create("DButton", buttonPanel)
    retrieveBtn:Dock(TOP)
    retrieveBtn:SetTall(32)
    retrieveBtn:DockMargin(0, 0, 0, 4)
    retrieveBtn:SetText("Retrieve Selected from Locker")
    retrieveBtn:SetTooltip("Use when evidence must be reviewed or moved to a hearing.")
    retrieveBtn.DoClick = function()
        if not requireSelection() then
            return
        end

        sendEvidenceAction(lockerEnt, "retrieve", selected, "")
        frame:Close()
    end

    local linkBtn = vgui.Create("DButton", buttonPanel)
    linkBtn:Dock(TOP)
    linkBtn:SetTall(32)
    linkBtn:DockMargin(0, 0, 0, 4)
    linkBtn:SetText("Attach Selected to Case")
    linkBtn:SetTooltip("Links selected evidence to the case folder entered above.")
    linkBtn.DoClick = function()
        if not requireSelection() then
            return
        end

        local caseID = string.Trim(caseEntry:GetText() or "")
        if caseID == "" then
            notification.AddLegacy("Enter a case ID before attaching evidence.", NOTIFY_ERROR, 5)
            return
        end

        sendEvidenceAction(lockerEnt, "link_case", selected, caseID)
        frame:Close()
    end

    local noteBtn = vgui.Create("DButton", buttonPanel)
    noteBtn:Dock(TOP)
    noteBtn:SetTall(32)
    noteBtn:DockMargin(0, 0, 0, 4)
    noteBtn:SetText("Add Custody Note")
    noteBtn:SetTooltip("Use short factual notes. Avoid roleplay fluff in legal records.")
    noteBtn.DoClick = function()
        if not requireSelection() then
            return
        end

        local note = string.Trim(noteEntry:GetText() or "")
        if note == "" then
            notification.AddLegacy("Write a custody note first.", NOTIFY_ERROR, 5)
            return
        end

        sendEvidenceAction(lockerEnt, "add_note", selected, note)
        frame:Close()
    end

    local refreshBtn = vgui.Create("DButton", buttonPanel)
    refreshBtn:Dock(TOP)
    refreshBtn:SetTall(32)
    refreshBtn:SetText("Refresh Ledger")
    refreshBtn:SetTooltip("Reload evidence records if officers changed storage.")
    refreshBtn.DoClick = function()
        sendEvidenceAction(lockerEnt, "refresh")
        frame:Close()
    end
end

net.Receive("blvd1954_open_evidence_room", function()
    local lockerEnt = net.ReadEntity()
    local entries = net.ReadTable() or {}
    openEvidenceMenu(lockerEnt, entries)
end)

if not BLVD1954.Config.Modules.business then
    return
end

local function sendBusinessAction(clerkEnt, action, businessID, fieldA, fieldB)
    net.Start("blvd1954_business_action")
        net.WriteEntity(clerkEnt)
        net.WriteString(action or "")
        net.WriteString(businessID or "")
        net.WriteString(fieldA or "")
        net.WriteString(fieldB or "")
    net.SendToServer()
end

local function formatLedger(ledger)
    if not istable(ledger) or #ledger == 0 then
        return "No ledger notes yet."
    end

    local lines = {}
    for i = math.max(1, #ledger - 5), #ledger do
        local row = ledger[i]
        if row then
            table.insert(lines, "- " .. tostring(row.by) .. ": " .. tostring(row.text))
        end
    end

    return table.concat(lines, "\n")
end

local function openBusinessMenu(clerkEnt, rows, frontTypes)
    local frame = BLVD1954.UI.MakeFrame("Business Front Registry", 1050, 700)
    BLVD1954.UI.AddHelpButtons(frame, "business_fronts", "Register a front, keep records clean, and inspect suspicious books through roleplay.")

    local steps = vgui.Create("DLabel", frame)
    steps:Dock(TOP)
    steps:DockMargin(8, 2, 8, 6)
    steps:SetWrap(true)
    steps:SetAutoStretchVertical(true)
    steps:SetFont("BLVD1954_Body")
    steps:SetText("Step 1: Register or select a business.\nStep 2: Choose legal or suspicious ledger actions.\nStep 3: Add staff and notes to tell your RP story.\nPolice: inspect for inconsistencies and open a case if needed.")

    local list = vgui.Create("DListView", frame)
    list:Dock(LEFT)
    list:SetWide(500)
    list:DockMargin(8, 0, 4, 8)
    list:AddColumn("ID"):SetFixedWidth(90)
    list:AddColumn("Name")
    list:AddColumn("Type"):SetFixedWidth(130)
    list:AddColumn("Status"):SetFixedWidth(90)
    list:AddColumn("District"):SetFixedWidth(90)
    list:AddColumn("Heat"):SetFixedWidth(60)

    local selectedID
    local selectedData
    for _, row in ipairs(rows or {}) do
        local line = list:AddLine(row.id, row.name, row.frontType, row.status, row.district, tostring(row.heat or 0))
        line.rowData = row
    end

    local right = vgui.Create("DPanel", frame)
    right:Dock(FILL)
    right:DockMargin(4, 0, 8, 8)
    right.Paint = function(_, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(226, 216, 190, 180))
    end

    local details = vgui.Create("RichText", right)
    details:Dock(TOP)
    details:SetTall(280)
    details:DockMargin(8, 8, 8, 6)
    details.PerformLayout = function(self)
        self:SetFontInternal("BLVD1954_Small")
        self:SetFGColor(Color(20, 18, 16))
    end

    local function refreshDetails()
        details:SetText("")
        if not selectedData then
            details:AppendText("Select a business to view ledger and roleplay guidance.")
            return
        end

        details:AppendText("Business: " .. selectedData.name .. " (" .. selectedData.id .. ")\n")
        details:AppendText("Front Type: " .. selectedData.frontType .. "\n")
        details:AppendText("Status: " .. selectedData.status .. "\n")
        details:AppendText("Owner: " .. selectedData.ownerName .. "\n")
        details:AppendText("District: " .. selectedData.district .. "\n")
        details:AppendText("Heat: " .. tostring(selectedData.heat or 0) .. "\n")
        details:AppendText("Legal Income: $" .. tostring(selectedData.legalIncome or 0) .. "\n")
        details:AppendText("Suspicious Income: $" .. tostring(selectedData.suspiciousIncome or 0) .. "\n\n")
        details:AppendText("Recent Ledger Notes:\n" .. formatLedger(selectedData.ledger))
    end

    list.OnRowSelected = function(_, _, row)
        selectedID = row:GetValue(1)
        selectedData = row.rowData
        refreshDetails()
    end

    refreshDetails()

    local createName = vgui.Create("DTextEntry", right)
    createName:Dock(TOP)
    createName:DockMargin(8, 0, 8, 4)
    createName:SetPlaceholderText("New business name")

    local createDistrict = vgui.Create("DTextEntry", right)
    createDistrict:Dock(TOP)
    createDistrict:DockMargin(8, 0, 8, 4)
    createDistrict:SetPlaceholderText("District (hollywood, downtown, etc.)")
    createDistrict:SetText("hollywood")

    local frontTypeCombo = vgui.Create("DComboBox", right)
    frontTypeCombo:Dock(TOP)
    frontTypeCombo:DockMargin(8, 0, 8, 6)
    frontTypeCombo:SetValue("Select front type")
    for _, option in ipairs(frontTypes or {}) do
        frontTypeCombo:AddChoice(option)
    end

    local inputA = vgui.Create("DTextEntry", right)
    inputA:Dock(TOP)
    inputA:DockMargin(8, 0, 8, 4)
    inputA:SetPlaceholderText("Input A (amount, status, note, employee name)")

    local inputB = vgui.Create("DTextEntry", right)
    inputB:Dock(TOP)
    inputB:DockMargin(8, 0, 8, 6)
    inputB:SetPlaceholderText("Input B (employee role, optional)")

    local buttonWrap = vgui.Create("DIconLayout", right)
    buttonWrap:Dock(FILL)
    buttonWrap:SetSpaceY(4)
    buttonWrap:SetSpaceX(4)

    local function requireBusiness()
        if not selectedID then
            notification.AddLegacy("Select a business first.", NOTIFY_ERROR, 5)
            return false
        end

        return true
    end

    local function addButton(label, callback, tooltip)
        local btn = buttonWrap:Add("DButton")
        btn:SetSize(250, 30)
        btn:SetText(label)
        if tooltip then
            btn:SetTooltip(tooltip)
        end
        btn.DoClick = callback
    end

    addButton("Register New Business", function()
        local businessName = string.Trim(createName:GetText() or "")
        local district = string.Trim(createDistrict:GetText() or "")
        local frontType = frontTypeCombo:GetSelected() and frontTypeCombo:GetSelected():GetValue() or ""
        if businessName == "" or frontType == "" then
            notification.AddLegacy("Enter business name and front type.", NOTIFY_ERROR, 5)
            return
        end

        sendBusinessAction(clerkEnt, "create", district, businessName, frontType)
        frame:Close()
    end, "Creates a registered front with paper trail and license.")

    addButton("Deposit Legal Income (Input A)", function()
        if not requireBusiness() then
            return
        end

        sendBusinessAction(clerkEnt, "deposit_legal", selectedID, inputA:GetText() or "", "")
        frame:Close()
    end, "Use for legitimate revenue deposits.")

    addButton("Deposit Suspicious Income (Input A)", function()
        if not requireBusiness() then
            return
        end

        sendBusinessAction(clerkEnt, "deposit_suspicious", selectedID, inputA:GetText() or "", "")
        frame:Close()
    end, "Adds risky money; raises potential scrutiny.")

    addButton("Launder Suspicious Income (Input A)", function()
        if not requireBusiness() then
            return
        end

        sendBusinessAction(clerkEnt, "launder", selectedID, inputA:GetText() or "", "")
        frame:Close()
    end, "Converts suspicious funds into cleaner books at a loss.")

    addButton("Set Business Status (Input A)", function()
        if not requireBusiness() then
            return
        end

        sendBusinessAction(clerkEnt, "status", selectedID, inputA:GetText() or "", "")
        frame:Close()
    end, "Status options: clean, suspicious, dirty.")

    addButton("Add Employee Record (A name, B role)", function()
        if not requireBusiness() then
            return
        end

        sendBusinessAction(clerkEnt, "employee", selectedID, inputA:GetText() or "", inputB:GetText() or "")
        frame:Close()
    end, "Creates paper records that can support alibis or investigations.")

    addButton("Add Ledger Note (Input A)", function()
        if not requireBusiness() then
            return
        end

        sendBusinessAction(clerkEnt, "ledger_note", selectedID, inputA:GetText() or "", "")
        frame:Close()
    end, "Useful for owner RP bookkeeping and audit trails.")

    addButton("Police Inspection of Selected", function()
        if not requireBusiness() then
            return
        end

        sendBusinessAction(clerkEnt, "inspect", selectedID, "", "")
        frame:Close()
    end, "Police action: checks records and may create business-record evidence.")

    addButton("Refresh Registry", function()
        sendBusinessAction(clerkEnt, "refresh", "", "", "")
        frame:Close()
    end)
end

net.Receive("blvd1954_open_business_menu", function()
    local clerkEnt = net.ReadEntity()
    local rows = net.ReadTable() or {}
    local frontTypes = net.ReadTable() or {}
    openBusinessMenu(clerkEnt, rows, frontTypes)
end)

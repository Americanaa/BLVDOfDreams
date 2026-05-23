if not BLVD1954.Config.Modules.heat then
    return
end

local function sendHeatAction(boardEnt, action, key, reason)
    net.Start("blvd1954_heat_action")
        net.WriteEntity(IsValid(boardEnt) and boardEnt or Entity(0))
        net.WriteString(action or "")
        net.WriteString(key or "")
        net.WriteString(reason or "")
    net.SendToServer()
end

local function openHeatMenu(boardEnt, payload)
    local frame = BLVD1954.UI.MakeFrame("Organized Crime Heat Board", 920, 620)
    BLVD1954.UI.AddHelpButtons(frame, "heat_board", "Watch high-heat districts, then prioritize surveillance, complaints, and evidence collection.")

    local intro = vgui.Create("DLabel", frame)
    intro:Dock(TOP)
    intro:DockMargin(8, 2, 8, 6)
    intro:SetWrap(true)
    intro:SetAutoStretchVertical(true)
    intro:SetFont("BLVD1954_Body")
    intro:SetText("Step 1: Review district heat from highest to lowest.\nStep 2: Add patrol observations as annotations.\nStep 3: Build case files in districts where heat stays high.")

    local list = vgui.Create("DListView", frame)
    list:Dock(LEFT)
    list:SetWide(500)
    list:DockMargin(8, 0, 4, 8)
    list:SetMultiSelect(false)
    list:AddColumn("District"):SetFixedWidth(160)
    list:AddColumn("Heat"):SetFixedWidth(80)
    list:AddColumn("Police Pressure")

    local selectedDistrict
    for _, row in ipairs(payload.districts or {}) do
        list:AddLine(row.district, tostring(row.value), row.pressure)
    end

    list.OnRowSelected = function(_, _, row)
        selectedDistrict = row:GetValue(1)
    end

    local right = vgui.Create("DPanel", frame)
    right:Dock(FILL)
    right:DockMargin(4, 0, 8, 8)
    right.Paint = function(_, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(222, 214, 190, 180))
    end

    local noteEntry = vgui.Create("DTextEntry", right)
    noteEntry:Dock(TOP)
    noteEntry:DockMargin(8, 8, 8, 4)
    noteEntry:SetPlaceholderText("Observation note (examples: witness calls, patrol sightings, suspicious traffic)")

    local info = vgui.Create("DLabel", right)
    info:Dock(TOP)
    info:DockMargin(8, 0, 8, 8)
    info:SetWrap(true)
    info:SetAutoStretchVertical(true)
    info:SetFont("BLVD1954_Small")
    info:SetText("What if this fails?\n- If you see 'Stand by board' you are too far away.\n- If district is blank, select a row first.\n- If role denied, ask an officer or detective to log it.")

    local annotate = vgui.Create("DButton", right)
    annotate:Dock(TOP)
    annotate:SetTall(34)
    annotate:DockMargin(8, 0, 8, 4)
    annotate:SetText("Log District Observation")
    annotate:SetTooltip("Adds a small heat annotation and reason to district board.")
    annotate.DoClick = function()
        if not selectedDistrict then
            notification.AddLegacy("Select a district first.", NOTIFY_ERROR, 5)
            return
        end

        sendHeatAction(boardEnt, "annotate_district", selectedDistrict, noteEntry:GetText() or "")
        frame:Close()
    end

    local refresh = vgui.Create("DButton", right)
    refresh:Dock(TOP)
    refresh:SetTall(34)
    refresh:DockMargin(8, 0, 8, 4)
    refresh:SetText("Refresh Board")
    refresh.DoClick = function()
        sendHeatAction(boardEnt, "refresh", "", "")
        frame:Close()
    end

    local layLow = vgui.Create("DButton", right)
    layLow:Dock(TOP)
    layLow:SetTall(34)
    layLow:DockMargin(8, 0, 8, 4)
    layLow:SetText("Criminal Option: Lay Low")
    layLow:SetTooltip("For mafia players: reduce personal/family heat by limiting activity.")
    layLow.DoClick = function()
        sendHeatAction(Entity(0), "lay_low", "", "")
        frame:Close()
    end
end

net.Receive("blvd1954_open_heat_board", function()
    local boardEnt = net.ReadEntity()
    local payload = net.ReadTable() or {}
    openHeatMenu(boardEnt, payload)
end)

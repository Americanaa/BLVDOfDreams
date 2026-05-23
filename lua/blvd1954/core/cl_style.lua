BLVD1954 = BLVD1954 or {}
BLVD1954.UI = BLVD1954.UI or {}

surface.CreateFont("BLVD1954_Title", {
    font = "Trebuchet MS",
    size = 26,
    weight = 700,
    antialias = true
})

surface.CreateFont("BLVD1954_Subtitle", {
    font = "Courier New",
    size = 18,
    weight = 550,
    antialias = true
})

surface.CreateFont("BLVD1954_Body", {
    font = "Tahoma",
    size = 16,
    weight = 500,
    antialias = true
})

surface.CreateFont("BLVD1954_Small", {
    font = "Tahoma",
    size = 14,
    weight = 400,
    antialias = true
})

local function paintPaper(panel, width, height, title)
    draw.RoundedBox(6, 0, 0, width, height, Color(238, 230, 208, 252))
    draw.RoundedBox(6, 0, 0, width, 34, Color(84, 65, 49, 240))
    draw.SimpleText(title or "BLVD 1954", "BLVD1954_Subtitle", 12, 8, Color(245, 240, 228), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

function BLVD1954.UI.MakeFrame(title, width, height)
    local frame = vgui.Create("DFrame")
    frame:SetSize(width, height)
    frame:Center()
    frame:SetTitle("")
    frame:ShowCloseButton(true)
    frame:MakePopup()
    frame.Paint = function(self, w, h)
        paintPaper(self, w, h, title)
    end

    return frame
end

function BLVD1954.UI.HelpDialog(title, body, nextSteps)
    local frame = BLVD1954.UI.MakeFrame(title, 560, 420)

    local rich = vgui.Create("RichText", frame)
    rich:Dock(FILL)
    rich:DockMargin(8, 38, 8, 8)
    rich.PerformLayout = function(self)
        self:SetFontInternal("BLVD1954_Body")
        self:SetFGColor(Color(30, 28, 24))
    end

    rich:SetVerticalScrollbarEnabled(true)
    rich:AppendText((body or "") .. "\n\n")

    if nextSteps and nextSteps ~= "" then
        rich:InsertColorChange(140, 42, 42, 255)
        rich:AppendText("What do I do next?\n")
        rich:InsertColorChange(30, 28, 24, 255)
        rich:AppendText(nextSteps)
    end
end

function BLVD1954.UI.AddHelpButtons(parent, topicKey, nextText)
    local bar = vgui.Create("DPanel", parent)
    bar:Dock(TOP)
    bar:SetTall(32)
    bar:DockMargin(8, 40, 8, 4)
    bar.Paint = function(_, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(208, 196, 165, 220))
    end

    local what = vgui.Create("DButton", bar)
    what:Dock(LEFT)
    what:SetWide(180)
    what:SetText("What is this?")
    what:SetFont("BLVD1954_Small")
    what.DoClick = function()
        if BLVD1954.Tutorial and BLVD1954.Tutorial.OpenTopic then
            BLVD1954.Tutorial.OpenTopic(topicKey, nextText)
        end
    end

    local nextButton = vgui.Create("DButton", bar)
    nextButton:Dock(LEFT)
    nextButton:SetWide(210)
    nextButton:DockMargin(4, 0, 0, 0)
    nextButton:SetText("What do I do next?")
    nextButton:SetFont("BLVD1954_Small")
    nextButton.DoClick = function()
        if BLVD1954.Tutorial and BLVD1954.Tutorial.OpenTopic then
            BLVD1954.Tutorial.OpenTopic(topicKey, nextText)
        else
            BLVD1954.UI.HelpDialog("Next Steps", "Tutorial module is unavailable.", nextText)
        end
    end

    return bar
end

net.Receive("blvd1954_notify", function()
    local level = net.ReadString()
    local message = net.ReadString()
    local color = Color(32, 32, 32)

    if level == "error" then
        color = Color(175, 45, 45)
    elseif level == "success" then
        color = Color(35, 124, 58)
    elseif level == "warn" then
        color = Color(180, 108, 28)
    end

    chat.AddText(color, "[BLVD 1954] ", Color(245, 235, 212), message)
    notification.AddLegacy(message, level == "error" and NOTIFY_ERROR or NOTIFY_HINT, 5)
end)

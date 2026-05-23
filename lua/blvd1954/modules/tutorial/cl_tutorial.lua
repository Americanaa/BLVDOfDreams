if not BLVD1954.Config.Modules.tutorial then
    return
end

BLVD1954 = BLVD1954 or {}
BLVD1954.Tutorial = BLVD1954.Tutorial or {}

local tutorial = BLVD1954.Tutorial

local cachedTopics = tutorial.Topics or {}
local cachedProfiles = tutorial.Profiles or {}

local function sendTutorialAction(sourceEnt, action, key)
    net.Start("blvd1954_tutorial_action")
        net.WriteEntity(IsValid(sourceEnt) and sourceEnt or Entity(0))
        net.WriteString(action or "")
        net.WriteString(key or "")
    net.SendToServer()
end

function tutorial.OpenTopic(topicKey, overrideNext)
    local topic = cachedTopics[topicKey] or tutorial.Topics[topicKey]
    if not topic then
        BLVD1954.UI.HelpDialog("Tutorial Missing", "That tutorial entry does not exist yet.", "Try another topic from the tutorial desk.")
        return
    end

    local nextSteps = (overrideNext and overrideNext ~= "") and overrideNext or topic.next
    BLVD1954.UI.HelpDialog(topic.title, topic.what, nextSteps)
    sendTutorialAction(Entity(0), "mark_seen", topicKey)
end

local function openTutorialDesk(sourceEnt, topics, profiles, seenFlags)
    cachedTopics = topics or cachedTopics or {}
    cachedProfiles = profiles or cachedProfiles or {}

    local frame = BLVD1954.UI.MakeFrame("City Tutorial Desk - 1954 Guidance", 980, 650)
    BLVD1954.UI.AddHelpButtons(frame, "tutorial_desk", "Choose a desk profile, then open the topic you need right now.")

    local intro = vgui.Create("DLabel", frame)
    intro:Dock(TOP)
    intro:DockMargin(8, 2, 8, 6)
    intro:SetWrap(true)
    intro:SetAutoStretchVertical(true)
    intro:SetFont("BLVD1954_Body")
    intro:SetText("No outside handbook needed. Every workflow is taught in-world.\n1) Pick a guide profile on the left. 2) Read their briefing. 3) Open a topic and follow the steps shown in your paper-style help card.")

    local left = vgui.Create("DPanel", frame)
    left:Dock(LEFT)
    left:SetWide(360)
    left:DockMargin(8, 0, 4, 8)
    left.Paint = function(_, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(221, 210, 184, 180))
    end

    local right = vgui.Create("DPanel", frame)
    right:Dock(FILL)
    right:DockMargin(4, 0, 8, 8)
    right.Paint = function(_, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(228, 218, 193, 180))
    end

    local profileList = vgui.Create("DListView", left)
    profileList:Dock(FILL)
    profileList:DockMargin(6, 6, 6, 6)
    profileList:AddColumn("Advisor")
    profileList:AddColumn("Role")

    local profileKeys = {}
    for key, profile in pairs(cachedProfiles) do
        local row = profileList:AddLine(profile.name, profile.description)
        row.profileKey = key
        table.insert(profileKeys, key)
    end

    table.sort(profileKeys)

    local briefing = vgui.Create("RichText", right)
    briefing:Dock(TOP)
    briefing:SetTall(210)
    briefing:DockMargin(8, 8, 8, 6)
    briefing.PerformLayout = function(self)
        self:SetFontInternal("BLVD1954_Small")
        self:SetFGColor(Color(20, 18, 16))
    end
    briefing:AppendText("Select an advisor profile to read their guidance.")

    profileList.OnRowSelected = function(_, _, row)
        local key = row.profileKey
        local profile = cachedProfiles[key]
        if not profile then
            return
        end

        briefing:SetText("")
        briefing:AppendText(profile.name .. "\n")
        briefing:AppendText(profile.description .. "\n\n")
        briefing:AppendText(profile.briefing .. "\n")
    end

    local topicList = vgui.Create("DListView", right)
    topicList:Dock(FILL)
    topicList:DockMargin(8, 0, 8, 6)
    topicList:AddColumn("Topic")
    topicList:AddColumn("Notebook Status")

    for key, topic in pairs(cachedTopics) do
        local status = seenFlags and seenFlags[key] and "Read" or "Unread"
        local row = topicList:AddLine(topic.title, status)
        row.topicKey = key
    end

    local openButton = vgui.Create("DButton", right)
    openButton:Dock(BOTTOM)
    openButton:SetTall(34)
    openButton:DockMargin(8, 0, 8, 8)
    openButton:SetText("Open Selected Topic")
    openButton:SetTooltip("Opens a paper-style help card with exact next steps.")

    local selectedTopic
    topicList.OnRowSelected = function(_, _, row)
        selectedTopic = row.topicKey
    end

    openButton.DoClick = function()
        if not selectedTopic then
            notification.AddLegacy("Choose a tutorial topic first.", NOTIFY_ERROR, 5)
            return
        end

        tutorial.OpenTopic(selectedTopic, "")
    end
end

net.Receive("blvd1954_open_tutorial", function()
    local sourceEnt = net.ReadEntity()
    local topics = net.ReadTable() or {}
    local profiles = net.ReadTable() or {}
    local seenFlags = net.ReadTable() or {}
    openTutorialDesk(sourceEnt, topics, profiles, seenFlags)
end)

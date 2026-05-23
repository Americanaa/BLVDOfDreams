BLVD1954 = BLVD1954 or {}
BLVD1954.Data = BLVD1954.Data or {}

local dataModule = BLVD1954.Data
local core = BLVD1954.Core

local defaults = {
    version = 1,
    nextIds = {
        evidence = 1,
        casefile = 1,
        business = 1
    },
    evidence = {},
    cases = {},
    heat = {
        players = {},
        families = {},
        businesses = {},
        districts = {}
    },
    businesses = {},
    tutorialFlags = {}
}

local function deepMergeTable(destination, source)
    for key, value in pairs(source) do
        if istable(value) then
            destination[key] = destination[key] or {}
            deepMergeTable(destination[key], value)
        elseif destination[key] == nil then
            destination[key] = value
        end
    end
end

dataModule.Cache = table.Copy(defaults)
dataModule.SaveQueued = false

function dataModule.GetTable()
    return dataModule.Cache
end

function dataModule.Load()
    file.CreateDir("blvd1954")

    if not file.Exists(BLVD1954.Config.DataFile, "DATA") then
        dataModule.Cache = table.Copy(defaults)
        dataModule.Save()
        core.DebugPrint("Created new data store:", BLVD1954.Config.DataFile)
        return
    end

    local raw = file.Read(BLVD1954.Config.DataFile, "DATA")
    local parsed = util.JSONToTable(raw or "")

    if not istable(parsed) then
        core.DebugPrint("Data file corrupted; rebuilding defaults.")
        dataModule.Cache = table.Copy(defaults)
        dataModule.Save()
        return
    end

    dataModule.Cache = parsed
    deepMergeTable(dataModule.Cache, defaults)
    core.DebugPrint("Loaded foundation data.")
end

function dataModule.Save()
    local encoded = util.TableToJSON(dataModule.Cache, true)
    if not encoded then
        core.DebugPrint("Failed to encode data cache.")
        return
    end

    file.Write(BLVD1954.Config.DataFile, encoded)
    dataModule.SaveQueued = false
end

function dataModule.QueueSave()
    if dataModule.SaveQueued then
        return
    end

    dataModule.SaveQueued = true
    timer.Create("BLVD1954_DataSaveQueue", 2, 1, function()
        if not dataModule.SaveQueued then
            return
        end

        dataModule.Save()
    end)
end

function dataModule.NextID(bucketName, prefix)
    local state = dataModule.GetTable()
    state.nextIds[bucketName] = tonumber(state.nextIds[bucketName] or 1) or 1

    local current = state.nextIds[bucketName]
    state.nextIds[bucketName] = current + 1
    dataModule.QueueSave()

    return string.format("%s-%05d", tostring(prefix or bucketName), current)
end

hook.Add("Initialize", "BLVD1954_DataInitialize", function()
    dataModule.Load()
end)

hook.Add("ShutDown", "BLVD1954_DataShutdownSave", function()
    dataModule.Save()
end)

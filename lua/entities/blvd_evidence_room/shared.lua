ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Evidence Room Desk"
ENT.Author = "BLVD1954"
ENT.Spawnable = true
ENT.AdminOnly = false
ENT.Category = "BLVD 1954 Foundation"

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "RoomLabel")
end

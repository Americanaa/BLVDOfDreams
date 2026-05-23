ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Scene Evidence"
ENT.Author = "BLVD1954"
ENT.Spawnable = false
ENT.AdminOnly = false
ENT.Category = "BLVD 1954 Foundation"

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "EvidenceID")
end

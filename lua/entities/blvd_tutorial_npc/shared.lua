ENT.Type = "ai"
ENT.Base = "base_ai"
ENT.PrintName = "Tutorial Contact"
ENT.Author = "BLVD1954"
ENT.Spawnable = true
ENT.AdminOnly = false
ENT.Category = "BLVD 1954 Foundation"

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "TutorLabel")
end

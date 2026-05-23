AddCSLuaFile("shared.lua")
AddCSLuaFile("cl_init.lua")
include("shared.lua")

function ENT:Initialize()
    self:SetModel("models/props_lab/box01a.mdl")
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)

    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:Wake()
    end
end

function ENT:Use(activator)
    if not IsValid(activator) or not activator:IsPlayer() then
        return
    end

    local evidenceID = self:GetEvidenceID()
    if evidenceID == "" or not BLVD1954.Evidence or not BLVD1954.Evidence.BagEvidence then
        return
    end

    local ok, message = BLVD1954.Evidence.BagEvidence(activator, evidenceID, "Collected from scene marker")
    BLVD1954.Core.Notify(activator, message or (ok and "Evidence bagged." or "Could not bag evidence."), ok and "success" or "error")

    if ok then
        self:Remove()
    end
end

include("shared.lua")

function ENT:Draw()
    self:DrawModel()

    local eyeDist = LocalPlayer():GetPos():DistToSqr(self:GetPos())
    if eyeDist > (280 * 280) then
        return
    end

    local pos = self:GetPos() + Vector(0, 0, 25)
    local ang = LocalPlayer():EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    cam.Start3D2D(pos, Angle(0, ang.y, 90), 0.08)
        draw.RoundedBox(4, -170, -30, 340, 68, Color(28, 24, 20, 220))
        draw.SimpleText("POTENTIAL EVIDENCE", "BLVD1954_Subtitle", 0, -14, Color(241, 232, 212), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Press USE to bag and label for case work", "BLVD1954_Small", 0, 10, Color(224, 216, 196), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

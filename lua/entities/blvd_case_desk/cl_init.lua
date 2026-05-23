include("shared.lua")

function ENT:Draw()
    self:DrawModel()

    local pos = self:GetPos() + Vector(0, 0, 42)
    local ang = LocalPlayer():EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    cam.Start3D2D(pos, Angle(0, ang.y, 90), 0.1)
        draw.RoundedBox(4, -145, -30, 290, 70, Color(46, 38, 29, 220))
        draw.SimpleText("DETECTIVE CASE DESK", "BLVD1954_Subtitle", 0, -14, Color(241, 230, 206), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Press USE to edit case folders", "BLVD1954_Small", 0, 12, Color(225, 216, 191), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

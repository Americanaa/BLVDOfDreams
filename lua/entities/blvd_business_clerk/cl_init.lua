include("shared.lua")

function ENT:Draw()
    self:DrawModel()

    local pos = self:GetPos() + Vector(0, 0, 18)
    local ang = LocalPlayer():EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    cam.Start3D2D(pos, Angle(0, ang.y, 90), 0.08)
        draw.RoundedBox(4, -180, -25, 360, 60, Color(39, 33, 27, 220))
        draw.SimpleText("BUSINESS CLERK REGISTRY", "BLVD1954_Subtitle", 0, -10, Color(241, 230, 206), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Press USE to file or inspect records", "BLVD1954_Small", 0, 12, Color(223, 214, 191), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

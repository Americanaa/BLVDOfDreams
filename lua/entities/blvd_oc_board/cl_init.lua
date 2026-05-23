include("shared.lua")

function ENT:Draw()
    self:DrawModel()

    local pos = self:GetPos() + Vector(0, 0, 42)
    local ang = LocalPlayer():EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    cam.Start3D2D(pos, Angle(0, ang.y, 90), 0.1)
        draw.RoundedBox(4, -160, -35, 320, 76, Color(37, 30, 24, 225))
        draw.SimpleText("ORGANIZED CRIME BOARD", "BLVD1954_Subtitle", 0, -16, Color(238, 226, 199), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Press USE to review district heat", "BLVD1954_Small", 0, 12, Color(220, 210, 185), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

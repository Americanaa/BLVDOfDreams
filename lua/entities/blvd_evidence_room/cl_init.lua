include("shared.lua")

function ENT:Draw()
    self:DrawModel()

    local pos = self:GetPos() + Vector(0, 0, 40)
    local ang = LocalPlayer():EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    cam.Start3D2D(pos, Angle(0, ang.y, 90), 0.1)
        draw.RoundedBox(4, -150, -30, 300, 70, Color(45, 37, 29, 220))
        draw.SimpleText("EVIDENCE ROOM", "BLVD1954_Subtitle", 0, -18, Color(240, 226, 198), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Press USE to open chain-of-custody ledger", "BLVD1954_Small", 0, 10, Color(223, 214, 190), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

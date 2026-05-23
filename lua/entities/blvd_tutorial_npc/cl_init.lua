include("shared.lua")

function ENT:Draw()
    self:DrawModel()

    local pos = self:GetPos() + Vector(0, 0, 86)
    local ang = LocalPlayer():EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    cam.Start3D2D(pos, Angle(0, ang.y, 90), 0.09)
        draw.RoundedBox(4, -190, -28, 380, 66, Color(34, 30, 25, 220))
        draw.SimpleText("CITY TUTORIAL CONTACT", "BLVD1954_Subtitle", 0, -12, Color(239, 227, 202), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Press USE for police and underworld guidance", "BLVD1954_Small", 0, 12, Color(224, 215, 194), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

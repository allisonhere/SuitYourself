-- The look: flat dark panels and quiet gold. With Tempus installed, panels and labels follow its theme and fonts.
local _, T = ...
local S = {}
T.Style = S

S.WHITE = "Interface\\Buttons\\WHITE8X8"
S.FONT = "Fonts\\FRIZQT__.TTF"
S.C = {
    panel = { 0.055, 0.06, 0.075, 0.97 },
    field = { 0.03, 0.035, 0.045, 1 },
    card  = { 0.10, 0.11, 0.135, 1 },
    text  = { 0.9, 0.92, 0.95 },
    muted = { 0.55, 0.6, 0.68 },
}

local function Host() return T.hosted and _G.Tempus.Style or nil end

function S.Tex(parent, layer, color, sub)
    local t = parent:CreateTexture(nil, layer or "BACKGROUND", nil, sub or 0)
    t:SetTexture(S.WHITE)
    if color then t:SetVertexColor(color[1], color[2], color[3], color[4] or 1) end
    return t
end

function S.Text(parent, size, color)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(S.FONT, size or 12, "")
    fs:SetShadowOffset(1, -1)
    fs:SetShadowColor(0, 0, 0, 0.8)
    color = color or S.C.text
    fs:SetTextColor(color[1], color[2], color[3])
    fs:SetJustifyH("LEFT")
    return fs
end

-- Labels put on the game's own frames (quest rewards, loot rolls).
function S.ApplyFont(fs, size)
    local host = Host()
    if host then return host.ApplyFont(fs, size) end
    fs:SetFont(S.FONT, size, "OUTLINE")
    fs:SetShadowColor(0, 0, 0, 0.9)
    fs:SetShadowOffset(1, -1)
end

-- A one pixel line around a frame, just inside it.
function S.Border(frame, color)
    local lines = {}
    for i, p in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local t = S.Tex(frame, "BORDER", color)
        t:SetPoint(p[1])
        t:SetPoint(p[2])
        if i <= 2 then t:SetHeight(1) else t:SetWidth(1) end
        lines[i] = t
    end
    function lines:SetColor(r, g, b, a)
        for _, t in ipairs(self) do t:SetVertexColor(r, g, b, a or 1) end
    end
    return lines
end

function S.Backdrop(frame, opts)
    local host = Host()
    if host then return host.Backdrop(frame, opts) end
    S.Tex(frame, "BACKGROUND", S.C.panel, -7):SetAllPoints()
    S.Border(frame, { 1, 1, 1, 0.12 })
end

-- Colors a texture with the accent: ours, or the one picked in Tempus.
function S.Accent(tex, alpha)
    local host = Host()
    local c = host and _G.Tempus.accent or T.accent
    tex:SetVertexColor(c[1], c[2], c[3], alpha or 1)
    return tex
end

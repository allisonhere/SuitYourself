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

-- Everything drawn in the accent, so a new color repaints it at once: textures by their alpha, and text.
local textures, texts = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })

function S.Accent(tex, alpha)
    local c = T.accent
    textures[tex] = alpha or 1
    tex:SetVertexColor(c[1], c[2], c[3], alpha or 1)
    return tex
end

-- The accent at an alpha, for S.Tex and S.Border.
function S.Tint(alpha) return { tint = alpha } end

-- Change the accent: `c` is { r, g, b }. Pieces that take it on only at times (the chosen tab, a sorted
-- heading) are painted by the window itself.
function S.SetAccent(c)
    local a = T.accent
    if a[1] == c[1] and a[2] == c[2] and a[3] == c[3] then return end
    a[1], a[2], a[3] = c[1], c[2], c[3]
    T.accentHex = ("%02x%02x%02x"):format(c[1] * 255 + 0.5, c[2] * 255 + 0.5, c[3] * 255 + 0.5)
    for tex, alpha in pairs(textures) do tex:SetVertexColor(a[1], a[2], a[3], alpha) end
    for fs in pairs(texts) do fs:SetTextColor(a[1], a[2], a[3]) end
    if T.Market and T.Market.PaintAccent then T.Market:PaintAccent() end
end

function S.Tex(parent, layer, color, sub)
    local t = parent:CreateTexture(nil, layer or "BACKGROUND", nil, sub or 0)
    t:SetTexture(S.WHITE)
    if color and color.tint then S.Accent(t, color.tint)
    elseif color then t:SetVertexColor(color[1], color[2], color[3], color[4] or 1) end
    return t
end

function S.Text(parent, size, color)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(S.FONT, size or 12, "")
    fs:SetShadowOffset(1, -1)
    fs:SetShadowColor(0, 0, 0, 0.8)
    color = color or S.C.text
    if color == T.accent then texts[fs] = true end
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

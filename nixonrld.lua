local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService      = game:GetService("TextService")
local Workspace        = game:GetService("Workspace")
local Lighting         = game:GetService("Lighting")
local CoreGui          = game:GetService("CoreGui")
local StarterGui       = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer

local BLOCKED_USERS = {}
local IS_BLOCKED = BLOCKED_USERS[string.lower(LocalPlayer.Name)] == true
local Blk = {}

local GUI_NAME = "rld_ui"
local SCRIPT_NAME = "Rooms: Low Detailed (Unofficial)"
local OWNER_NAME = "Web_Julio9"
local IS_OWNER = LocalPlayer.Name == OWNER_NAME

local SECTION_IDS = { "A", "B", "G", "MAZE", "T", "U", "Y", "Z", "?" }

local ESP_BLACKLIST = {}
for _, n in ipairs({
    "B-300Baby", "B300Explosion", "ABC", "ABA", "BBB", "M-222", "AMON", "AMON2",
    "M-120-B", "CMOB1", "CMOB2", "CMOB3", "XH1", "ZH2",
    "MOB1", "MOB2", "SN-1", "Glee", "WideGlee", "Glee?", "Bigman", "SB-1", "Happyman", "Sadman", "Angryman", "Mournfulman", "Smartman", "Nerdman", "Shortman", "Scaredman", "G-3", "G-300", "Man", "Joyfulman", "Tallman", "C-1", "1-A", "JB-1",
    "Mushman", "Microman", "Superman", "Sleepyman",
    "SA-150", "PXI-150", "SRG-150", "GCH-150", "THI-150",
    "CYK-150", "TLP-150", "ROT-150", "Glingo", "OMG",
    "CV-300", "FA-122", "GW-122", "UGF-122", "GB-122",
    "BG-122", "MS-122", "JE-122", "TE-222", "MAR-222",
    "SPI-222", "GL-1", "nibbleton", "Spookyman",
    "Pumpkin Tallman", "Ghostman", "Jollyman",
    "Widowed Sleeper", "CAT-120", "Gnarp",
}) do
    ESP_BLACKLIST[string.lower(n)] = true
end

local function normalizeName(name)
    return (string.gsub(string.lower(tostring(name)), "[%s%(%)%[%]]", ""))
end

local ALERT_IGNORE = {}
for _, n in ipairs({
    "Happyman", "Joyfulman", "Nerdman", "Mournfulman", "Shortman", "Tallman",
    "Angryman", "Sadman", "Bigman", "SB-1", "1-A", "1-B", "1-G", "A-1", "CB-1", "Glee", "A-120", "Hardcore-120", "AMON", "AMON2",
    "A-120 (V)", "A-120 (B)", "A-120 (G)", "A-120 (U)", "A-120 (E)", "C-1", "B-1", "G-1", "B-15", "G-3",
    "Widowed Sleeper", "SP-1",
    "E-1", "DG-1", "XE-1", "CHA-1", "BM-1", "V-5", "XV-5", "SN-1",
    "MOB1", "MOB2", "M-222", "B-300Baby", "B300Explosion", "ABC", "ABA", "BBB",
    "M-120-B", "CMOB1", "CMOB2", "CMOB3", "XH1", "ZH2",
    "WideGlee", "Glee?", "Man", "Scaredman",
    "Mushman", "Microman", "Superman", "Sleepyman",
    "SA-150", "PXI-150", "SRG-150", "GCH-150", "THI-150",
    "CYK-150", "TLP-150", "ROT-150", "Glingo", "OMG",
    "CV-300", "FA-122", "GW-122", "UGF-122", "GB-122",
    "BG-122", "MS-122", "JE-122", "TE-222", "MAR-222",
    "SPI-222", "GL-1", "nibbleton", "Spookyman",
    "Pumpkin Tallman", "Ghostman", "Jollyman", "CAT-120", "Gnarp",
}) do
    ALERT_IGNORE[normalizeName(n)] = true
end

local function isAlertIgnored(name)
    local n = normalizeName(name)
    if ALERT_IGNORE[n] == true then return true end
    local flat = string.gsub(n, "[^%w]", "")
    if string.find(flat, "^notreal") then return true end
    return string.find(flat, "a120", 1, true) ~= nil
end

local function isEspIgnored(name)
    local low = string.lower(name)
    if ESP_BLACKLIST[low] then return true end
    local norm = string.gsub(low, "[^%w]", "")
    if string.find(norm, "^notreal") then return true end
    if #norm >= 2 and string.match(norm, "^[xyz]+$") then return true end
    if string.find(norm, "a120", 1, true) then return true end
    if string.find(norm, "300minion", 1, true) or string.find(norm, "minion300", 1, true) then return true end
    return false
end

local function isSpecIgnored(name)
    local flat = string.gsub(string.lower(tostring(name)), "[^%w]", "")
    if string.find(flat, "^notreal") then return true end

    local ignored = {
        "1a", "1b", "1g", "mob1", "mob2",

        "happyman", "joyfulman", "nerdman", "mournfulman",
        "shortman", "tallman", "angryman", "sadman", "bigman",
        "sb1", "glee", "a120", "hardcore120", "amon", "amon2",
        "a120v", "a120b", "a120g", "a120u",
        "c1", "b1", "g1", "b15", "g3",
        "widowedsleeper", "sp1", "e1", "dg1", "xe1",
        "cha1", "bm1", "v5", "xv5", "sn1",
        "b300baby", "b300explosion", "abc", "aba", "bbb",
        "m222", "m120b", "cmob1", "cmob2", "cmob3",
        "xh1", "zh2", "mushman", "microman", "superman",
        "sleepyman", "sa150", "pxi150", "srg150", "gch150",
        "thi150", "cyk150", "tlp150", "rot150", "glingo",
        "omg", "cv300", "fa122", "gw122", "ugf122",
        "gb122", "bg122", "ms122", "je122", "te222",
        "mar222", "spi222", "gl1", "nibbleton",
        "spookyman", "pumpkintallman", "ghostman",
        "jollyman", "cat120", "gnarp"
    }

    for _, v in ipairs(ignored) do
        if flat == v then
            return true
        end
    end

    return false
end

local RETRY_AFTER = 0.3

local Theme = {
    bg      = Color3.fromRGB(12, 12, 18),
    header  = Color3.fromRGB(18, 19, 27),
    card    = Color3.fromRGB(24, 25, 36),
    cardHi  = Color3.fromRGB(37, 38, 54),
    stroke  = Color3.fromRGB(50, 51, 72),
    text    = Color3.fromRGB(242, 242, 250),
    sub     = Color3.fromRGB(143, 145, 170),
    accent  = Color3.fromRGB(122, 98, 255),
    accent2 = Color3.fromRGB(171, 156, 255),
    accentText = Color3.fromRGB(255, 255, 255),
    on      = Color3.fromRGB(64, 206, 142),
    off     = Color3.fromRGB(37, 38, 54),
    danger  = Color3.fromRGB(240, 84, 108),
    warn    = Color3.fromRGB(247, 190, 85),
}

do
local OLD_NAMES = { GUI_NAME, "wtrald_ui", "wtrald_ui_beta" }
for _, getParent in ipairs({
    function() return (gethui and gethui()) or CoreGui end,
    function() return LocalPlayer:FindFirstChildOfClass("PlayerGui") end,
}) do
    pcall(function()
        local parent = getParent()
        for _, child in ipairs(parent:GetChildren()) do
            for _, oldName in ipairs(OLD_NAMES) do
                if child.Name == oldName or child.Name == oldName .. "_ESP" then
                    child:Destroy()
                    break
                end
            end
        end
    end)
end
end

local WHITE = Color3.new(1, 1, 1)
local conns = {}
local function bind(signal, fn)
    local c = signal:Connect(fn)
    table.insert(conns, c)
    return c
end

local function mount(obj)
    local ok = pcall(function() obj.Parent = (gethui and gethui()) or CoreGui end)
    if not ok or not obj.Parent then
        obj.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
end

local function create(class, props, children)
    local o = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then
            parent = v
        elseif k == "Font" and typeof(v) == "Font" then
            o.FontFace = v
        else
            o[k] = v
        end
    end
    for _, c in ipairs(children or {}) do c.Parent = o end
    if parent then o.Parent = parent end
    return o
end

local function corner(r) return create("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function pill() return create("UICorner", { CornerRadius = UDim.new(0.5, 0) }) end
local function stroke(color, thickness, transparency)
    return create("UIStroke", {
        Color = color, Thickness = thickness or 1, Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end
local function tween(obj, t, props, style, dir)
    local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local MONTSERRAT = "rbxasset://fonts/families/Montserrat.json"
local FONT_MED   = Enum.Font.BuilderSansMedium
local FONT_BOLD  = Enum.Font.BuilderSansBold
local FONT_BLACK = Enum.Font.BuilderSansExtraBold
local FONT_MONO  = Enum.Font.BuilderSansMedium
local FONT_TITLE = Font.new(MONTSERRAT, Enum.FontWeight.ExtraBold)

local function label(props)
    props.BackgroundTransparency = 1
    props.Font = props.Font or FONT_MED
    props.TextColor3 = props.TextColor3 or Theme.text
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return create("TextLabel", props)
end

local ICON_SHAPES = {
    door   = { ring = { { 9, 9, 11, 15, 2 } }, dot = { { 12, 9.5, 2.4, 2.4, 2 }, { 9, 17, 16, 1.6, 1 } } },
    eye    = { ring = { { 9, 9, 16, 10, 5 } }, dot = { { 9, 9, 5, 5, 3 } } },
    radar  = { ring = { { 9, 9, 16, 16, 8 }, { 9, 9, 8, 8, 4 } }, dot = { { 9, 9, 3, 3, 2 }, { 12, 6, 8, 1.6, 1, -45 } } },
    bag    = { ring = { { 9, 11, 14, 11, 3 }, { 9, 4.5, 7, 6, 3 } }, dot = { { 9, 10, 6, 1.6, 1 } } },
    user   = { ring = { { 9, 5, 7, 7, 4 }, { 9, 14, 13, 6, 3 } }, dot = {} },
    pad    = { ring = { { 9, 9.5, 17, 11, 5 } },
        dot = { { 5.5, 9.5, 5, 1.6, 1 }, { 5.5, 9.5, 1.6, 5, 1 }, { 12, 8, 2.4, 2.4, 2 }, { 13.5, 11, 2.4, 2.4, 2 } } },
    crown  = { ring = {}, dot = { { 9, 14, 14, 2.6, 1 }, { 3.6, 8.5, 2, 8, 1, -22 }, { 9, 7.5, 2, 10, 1 },
        { 14.4, 8.5, 2, 8, 1, 22 }, { 9, 3, 3.4, 3.4, 2 }, { 2, 4.5, 3, 3, 2 }, { 16, 4.5, 3, 3, 2 } } },
    chat   = { ring = { { 9, 8, 16, 12, 4 } }, dot = { { 5.5, 8, 2, 2, 1 }, { 9, 8, 2, 2, 1 }, { 12.5, 8, 2, 2, 1 }, { 5.5, 15, 5, 1.8, 1, -40 } } },
    window = { ring = { { 9, 9, 16, 14, 3 } }, dot = { { 9, 6, 14, 1.6, 1 }, { 5, 4, 1.6, 1.6, 1 } } },
}

local function makeIcon(kind, parent, size, color)
    local box = create("Frame", {
        Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Parent = parent,
    })
    local t = math.max(2, size * 0.12)
    local function bar(len, thick, rot, cx, cy)
        return create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx * size, cy * size),
            Size = UDim2.fromOffset(len * size, thick), Rotation = rot, BackgroundColor3 = color,
            BorderSizePixel = 0, Parent = box,
        }, { pill() })
    end
    local shapes = ICON_SHAPES[kind]
    if shapes then
        local k = size / 18
        for _, group in ipairs({ "ring", "dot" }) do
            for _, s in ipairs(shapes[group]) do
                local f = create("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(s[1] * k, s[2] * k),
                    Size = UDim2.fromOffset(s[3] * k, s[4] * k), Rotation = s[6] or 0, BackgroundColor3 = color,
                    BackgroundTransparency = group == "ring" and 1 or 0, BorderSizePixel = 0, Parent = box,
                }, { corner(s[5] * k) })
                if group == "ring" then stroke(color, 1.6 * k, 0).Parent = f end
            end
        end
    elseif kind == "close" then
        bar(0.9, t, 45, 0.5, 0.5)
        bar(0.9, t, -45, 0.5, 0.5)
    elseif kind == "minus" then
        bar(0.75, t, 0, 0.5, 0.5)
    elseif kind == "chevronRight" then
        bar(0.5, t, 45, 0.5, 0.5 - 0.177)
        bar(0.5, t, -45, 0.5, 0.5 + 0.177)
    elseif kind == "chevronLeft" then
        bar(0.5, t, -45, 0.5, 0.5 - 0.177)
        bar(0.5, t, 45, 0.5, 0.5 + 0.177)
    elseif kind == "check" then
        bar(0.32, t, 45, 0.25, 0.61)
        bar(0.62, t, -45, 0.58, 0.50)
    elseif kind == "warn" then
        bar(0.5, t + 0.5, 90, 0.5, 0.36)
        local dot = bar(0.01, t + 1, 0, 0.5, 0.80)
        dot.Size = UDim2.fromOffset(t + 1, t + 1)
    else
        local dot = bar(0.01, t + 1, 0, 0.5, 0.22)
        dot.Size = UDim2.fromOffset(t + 1, t + 1)
        bar(0.42, t + 0.5, 90, 0.5, 0.60)
    end
    return box
end

local function tintIcon(icon, color)
    for _, c in ipairs(icon:GetChildren()) do
        if c:IsA("Frame") then
            c.BackgroundColor3 = color
            local outline = c:FindFirstChildOfClass("UIStroke")
            if outline then outline.Color = color end
        end
    end
end

local function getHRP()
    local c = LocalPlayer.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
    local c = LocalPlayer.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function esc(s)
    return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function tapFx(btn, base, hi)
    btn.MouseButton1Down:Connect(function() tween(btn, 0.08, { BackgroundColor3 = hi }) end)
    local function up() tween(btn, 0.22, { BackgroundColor3 = base }) end
    btn.MouseButton1Up:Connect(up)
    btn.MouseLeave:Connect(up)
    btn.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch then up() end
    end)
end

local vp = (Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize) or Vector2.new(800, 400)

local ScreenGui = create("ScreenGui", {
    Name = GUI_NAME, ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999,
})
mount(ScreenGui)

local ESPFolder = create("Folder", { Name = GUI_NAME .. "_ESP" })
mount(ESPFolder)

local win = create("Frame", {
    Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 26),
    Size = UDim2.fromOffset(600, 400), BackgroundColor3 = Theme.bg, BorderSizePixel = 0, Active = true,
    Parent = ScreenGui,
}, { corner(18) })
stroke(Theme.stroke, 1.2, 0).Parent = win

local uiScale = create("UIScale", { Parent = win })
local function fitScale()
    local cam = Workspace.CurrentCamera
    if not cam then return 1 end
    local v = cam.ViewportSize
    return math.clamp(math.min(v.X / 620, (v.Y - 62) / 408), 0.5, 1.15)
end
uiScale.Scale = fitScale()
if Workspace.CurrentCamera then
    bind(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function() uiScale.Scale = fitScale() end)
end

local sidebar = create("Frame", {
    Size = UDim2.new(0, 156, 1, -16), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = Theme.header,
    BorderSizePixel = 0, Active = true, Parent = win,
}, { corner(14), stroke(Theme.stroke, 1, 0.45) })
do
    local mark = create("Frame", {
        Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = Theme.accent,
        BorderSizePixel = 0, Parent = sidebar,
    }, { corner(9) })
    label({
        Text = "R", Font = FONT_TITLE, TextSize = 17, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Center,
        Size = UDim2.fromScale(1, 1), Parent = mark,
    })
    label({
        Text = "RLD", Font = FONT_TITLE, TextSize = 14, Position = UDim2.fromOffset(50, 11),
        Size = UDim2.new(1, -54, 0, 18), Parent = sidebar,
    })
    label({
        Text = "version 1.5", TextSize = 11, TextColor3 = Theme.sub, Position = UDim2.fromOffset(50, 28),
        Size = UDim2.new(1, -54, 0, 14), Parent = sidebar,
    })

    local userCard = create("Frame", {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 44),
        BackgroundColor3 = Theme.card, BorderSizePixel = 0, Parent = sidebar,
    }, { corner(11) })
    create("ImageLabel", {
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150",
        Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = Theme.cardHi,
        BorderSizePixel = 0, Parent = userCard,
    }, { pill(), stroke(Theme.accent, 1.2, 0.2) })
    label({
        Text = LocalPlayer.DisplayName, TextSize = 12, Font = FONT_BOLD, TextTruncate = Enum.TextTruncate.AtEnd,
        Position = UDim2.fromOffset(44, 7), Size = UDim2.new(1, -48, 0, 15), Parent = userCard,
    })
    label({
        Text = IS_OWNER and "Owner" or "Member", TextSize = 11, TextColor3 = IS_OWNER and Theme.warn or Theme.sub,
        Position = UDim2.fromOffset(44, 22), Size = UDim2.new(1, -48, 0, 14), Parent = userCard,
    })
end

local pageTitle = label({
    Text = "", Font = FONT_TITLE, TextSize = 19, Position = UDim2.fromOffset(180, 12),
    Size = UDim2.new(1, -196, 0, 22), Parent = win,
})
local pageHint = label({
    Text = "", TextSize = 12, TextColor3 = Theme.sub, Position = UDim2.fromOffset(180, 34),
    Size = UDim2.new(1, -196, 0, 16), Parent = win,
})
create("Frame", {
    Position = UDim2.fromOffset(180, 56), Size = UDim2.new(1, -192, 0, 1), BackgroundColor3 = Theme.stroke,
    BackgroundTransparency = 0.3, BorderSizePixel = 0, Parent = win,
})
local PAGE_HINTS = {
    Doors = "Doors, hiding and alerts", ESP = "See entities and players", Tracker = "Live entity map",
    Items = "Teleport to items", Player = "Movement and script options", Modes = "Gamemode shortcuts",
    Admin = "Commands for members who allowed them",
}

do
    local dragging, dragStart, startPos
    local function begin(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, i.Position, win.Position
        end
    end
    local top = create("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(164, 0), Size = UDim2.new(1, -164, 0, 56),
        Active = true, Parent = win,
    })
    bind(top.InputBegan, begin)
    bind(sidebar.InputBegan, begin)
    bind(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = (i.Position - dragStart) / uiScale.Scale
            win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    bind(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end

local topBar = create("Frame", {
    Name = "TopButtons", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
    Size = UDim2.fromOffset(236, 42), BackgroundColor3 = Theme.bg, BorderSizePixel = 0, ZIndex = 20, Parent = ScreenGui,
}, {
    corner(14), stroke(Theme.stroke, 1.2, 0),
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
    }),
})
local function topButton(text, order, icon)
    local b = create("TextButton", {
        Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(110, 32), BackgroundColor3 = Theme.card,
        BorderSizePixel = 0, LayoutOrder = order, Parent = topBar,
    }, { corner(10) })
    local holder = create("Frame", {
        Position = UDim2.fromOffset(9, 7), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, Parent = b,
    })
    makeIcon(icon, holder, 18, Theme.accent2)
    local text_ = label({
        Text = text, TextSize = 13, Font = FONT_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
        Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -32, 1, 0), Parent = b,
    })
    b.MouseEnter:Connect(function() tween(b, 0.15, { BackgroundColor3 = Theme.cardHi }) end)
    b.MouseLeave:Connect(function() tween(b, 0.15, { BackgroundColor3 = Theme.card }) end)
    return b, text_
end
local uiBtn, uiText = topButton("Hide UI", 1, "window")

local function setOpen(v)
    win.Visible = v
    uiText.Text = v and "Hide UI" or "Show UI"
    if v then
        local s = fitScale()
        uiScale.Scale = s * 0.9
        tween(uiScale, 0.25, { Scale = s }, Enum.EasingStyle.Back)
    end
end
uiBtn.Activated:Connect(function() setOpen(not win.Visible) end)
bind(UserInputService.InputBegan, function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.R then setOpen(not win.Visible) end
end)

local pages, tabBtns = {}, {}
local orders = setmetatable({}, { __mode = "k" })
local function nextOrder(page)
    orders[page] = (orders[page] or 0) + 1
    return orders[page]
end

local function selectTab(name)
    for n, p in pairs(pages) do p.Visible = (n == name) end
    for n, t in pairs(tabBtns) do
        local on = n == name
        tween(t.b, 0.2, { BackgroundTransparency = on and 0 or 1 })
        tween(t.text, 0.2, { TextColor3 = on and Theme.text or Theme.sub })
        tween(t.mark, 0.25, { Size = UDim2.fromOffset(3, on and 18 or 0) }, Enum.EasingStyle.Back)
        tintIcon(t.icon, on and Theme.accent2 or Theme.sub)
    end
    pageTitle.Text, pageHint.Text = name, PAGE_HINTS[name] or ""
    local page = pages[name]
    if page then
        page.Position = UDim2.fromOffset(0, 10)
        tween(page, 0.25, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint)
    end
end

do
local side = create("Frame", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 54), Size = UDim2.new(1, -16, 1, -112), Parent = sidebar,
}, { create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }) })

local content = create("Frame", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(180, 66), Size = UDim2.new(1, -188, 1, -76),
    ClipsDescendants = true, Parent = win,
})

local TAB_NAMES = { "Doors", "ESP", "Tracker", "Items", "Player", "Modes" }
if IS_OWNER then table.insert(TAB_NAMES, "Admin") end
local TAB_ICONS = { Doors = "door", ESP = "eye", Tracker = "radar", Items = "bag", Player = "user", Modes = "pad", Admin = "crown" }

for i, name in ipairs(TAB_NAMES) do
    local page = create("ScrollingFrame", {
        Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.accent, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, Parent = content,
    }, {
        create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
        create("UIPadding", {
            PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 9),
        }),
    })
    pages[name] = page
    local b = create("TextButton", {
        Text = "", BackgroundColor3 = Theme.cardHi, BackgroundTransparency = 1, AutoButtonColor = false,
        Size = UDim2.new(1, 0, 0, 36), BorderSizePixel = 0, LayoutOrder = i, Parent = side,
    }, { corner(10) })
    local mark = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(3, 0),
        BackgroundColor3 = Theme.accent, BorderSizePixel = 0, Parent = b,
    }, { pill() })
    local holder = create("Frame", {
        Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, Parent = b,
    })
    local icon = makeIcon(TAB_ICONS[name], holder, 18, Theme.sub)
    local text = label({
        Text = name, Font = FONT_BOLD, TextSize = 13, TextColor3 = Theme.sub,
        Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -44, 1, 0), Parent = b,
    })
    tabBtns[name] = { b = b, mark = mark, icon = icon, text = text }
    b.MouseButton1Click:Connect(function() selectTab(name) end)
end

end

local function sectionLabel(page, text)
    local holder = create("Frame", {
        Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = nextOrder(page), Parent = page,
    })
    create("Frame", {
        Position = UDim2.fromOffset(2, 7), Size = UDim2.fromOffset(3, 11), BackgroundColor3 = Theme.accent,
        BorderSizePixel = 0, Parent = holder,
    }, { pill() })
    return label({
        Text = string.upper(text), TextSize = 10, Font = FONT_TITLE, TextColor3 = Theme.accent2,
        Position = UDim2.fromOffset(12, 3), Size = UDim2.new(1, -12, 1, -3), Parent = holder,
    })
end

local function baseRow(page, h)
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = Theme.card, BorderSizePixel = 0,
        LayoutOrder = nextOrder(page), Parent = page,
    }, { corner(12) })
    local st = create("UIStroke", { Color = Theme.stroke, Thickness = 1, Transparency = 0.55, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = row })
    return row, st
end

local function rowTexts(row, title, sub, rightW, danger, rich)
    local w = -(28 + rightW)
    label({
        Text = title, RichText = rich == true, TextSize = 13, Font = FONT_BOLD,
        TextColor3 = danger and Theme.danger or Theme.text,
        TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(14, 8),
        Size = UDim2.new(1, w, 0, 18), Parent = row,
    })
    label({
        Text = sub or "", TextSize = 11, Font = FONT_MED, TextColor3 = Theme.sub,
        TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(14, 28),
        Size = UDim2.new(1, w, 0, 14), Parent = row,
    })
end

local function overlayButton(row)
    return create("TextButton", {
        Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), AutoButtonColor = false,
        ZIndex = 5, Parent = row,
    })
end

local function pressFx(btn, onDown, onUp)
    btn.MouseButton1Down:Connect(onDown)
    btn.MouseButton1Up:Connect(onUp)
    btn.MouseLeave:Connect(onUp)
    btn.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch then onUp() end
    end)
end

local function makeToggle(page, title, sub, onChange)
    local row, rowStroke = baseRow(page, 52)
    rowTexts(row, title, sub, 56)
    local sw = create("Frame", {
        Size = UDim2.fromOffset(46, 25), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        BackgroundColor3 = Theme.cardHi, BorderSizePixel = 0, Parent = row,
    }, { pill() })
    local knob = create("Frame", {
        Size = UDim2.fromOffset(19, 19), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
        BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = sw,
    }, { pill() })
    local btn = overlayButton(row)
    pressFx(btn,
        function() tween(row, 0.1, { BackgroundColor3 = Theme.cardHi }) end,
        function() tween(row, 0.25, { BackgroundColor3 = Theme.card }) end)

    local state = false
    local function set(v, silent)
        state = v
        tween(sw, 0.18, { BackgroundColor3 = v and Theme.accent or Theme.cardHi })
        tween(knob, 0.18, { Position = v and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) })
        tween(rowStroke, 0.3, { Color = v and Theme.accent or Theme.stroke, Transparency = v and 0.35 or 0.55 })
        if not silent and onChange then task.spawn(onChange, v) end
    end
    btn.Activated:Connect(function() set(not state) end)
    return { Set = set, Get = function() return state end }
end

local function makeButton(page, title, sub, onClick, danger, rich)
    local row = baseRow(page, 52)
    rowTexts(row, title, sub, 30, danger, rich)
    local tint = danger and Theme.danger or Theme.accent2
    local chev = create("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(16, 22), Parent = row,
    })
    create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(26, 26),
        BackgroundColor3 = danger and Color3.fromRGB(56, 27, 38) or Theme.cardHi, BorderSizePixel = 0, Parent = chev,
    }, { corner(8) })
    local chevIcon = makeIcon("chevronRight", chev, 11, Theme.sub)
    chevIcon.ZIndex = 2
    local btn = overlayButton(row)
    pressFx(btn,
        function()
            tween(row, 0.1, { BackgroundColor3 = Theme.cardHi })
            tween(chev, 0.15, { Position = UDim2.new(1, -10, 0.5, 0) }, Enum.EasingStyle.Quint)
            tintIcon(chevIcon, tint)
        end,
        function()
            tween(row, 0.25, { BackgroundColor3 = Theme.card })
            tween(chev, 0.3, { Position = UDim2.new(1, -14, 0.5, 0) }, Enum.EasingStyle.Quint)
            tintIcon(chevIcon, Theme.sub)
        end)
    btn.Activated:Connect(function() task.spawn(onClick) end)
end

local function makeParagraph(page, text, h)
    local row = baseRow(page, h)
    local l = label({
        Text = text, RichText = true, TextSize = 12, TextColor3 = Theme.sub, TextWrapped = true,
        TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top,
        Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -24, 1, -16), Parent = row,
    })
    return l
end

local function makeStat(page, title)
    local row = baseRow(page, 50)
    label({
        Text = string.upper(title), TextSize = 10, Font = FONT_BOLD, TextColor3 = Theme.sub,
        Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 13), Parent = row,
    })
    local value = label({
        Text = "...", TextSize = 12, Font = FONT_MONO, TextColor3 = Theme.text,
        TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(14, 25),
        Size = UDim2.new(1, -28, 0, 18), Parent = row,
    })
    return function(text) value.Text = text end
end

local function makeStatus(page, title)
    local row = baseRow(page, 50)
    label({
        Text = string.upper(title), TextSize = 10, Font = FONT_BOLD, TextColor3 = Theme.sub,
        Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 13), Parent = row,
    })
    local dot = create("Frame", {
        Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(14, 31), BackgroundColor3 = Theme.on,
        BorderSizePixel = 0, Parent = row,
    }, { pill() })
    local value = label({
        Text = "...", TextSize = 12, Font = FONT_MONO, TextColor3 = Theme.text,
        TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(30, 25),
        Size = UDim2.new(1, -44, 0, 18), Parent = row,
    })
    return function(text, tone)
        value.Text = text
        if tone then tween(dot, 0.3, { BackgroundColor3 = tone }) end
    end
end

local function makeDualStat(page, titleA, titleB)
    local row = baseRow(page, 50)
    local function column(x, title)
        local px = (x == 0) and 14 or 10
        label({
            Text = string.upper(title), TextSize = 10, Font = FONT_BOLD, TextColor3 = Theme.sub,
            Position = UDim2.new(x, px, 0, 8), Size = UDim2.new(0.5, -20, 0, 13), Parent = row,
        })
        local v = label({
            Text = "-", TextSize = 12, Font = FONT_MONO, TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(x, px, 0, 25), Size = UDim2.new(0.5, -20, 0, 18), Parent = row,
        })
        return function(text) v.Text = text end
    end
    create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 1, 1, -22),
        BackgroundColor3 = Theme.stroke, BorderSizePixel = 0, Parent = row,
    })
    return column(0, titleA), column(0.5, titleB)
end

local function isDark(c)
    return (c.R * 0.299 + c.G * 0.587 + c.B * 0.114) < 0.25
end

local findEntityImage

local function makeInput(page, title, placeholder, onSubmit)
    local row = baseRow(page, 84)
    label({
        Text = title, TextSize = 13, Font = FONT_BOLD,
        Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 18), Parent = row,
    })
    local box = create("TextBox", {
        Text = "", PlaceholderText = placeholder, PlaceholderColor3 = Theme.sub, TextColor3 = Theme.text,
        TextSize = 13, Font = FONT_MONO, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(14, 40), Size = UDim2.new(1, -92, 0, 32), BackgroundColor3 = Theme.cardHi,
        BorderSizePixel = 0, Parent = row,
    }, { corner(8), create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }) })
    local ok = create("TextButton", {
        Text = "OK", TextSize = 13, Font = FONT_BOLD, TextColor3 = Theme.accentText,
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 40), Size = UDim2.fromOffset(56, 32),
        BackgroundColor3 = Theme.accent, AutoButtonColor = false, BorderSizePixel = 0, Parent = row,
    }, { corner(8) })
    box.FocusLost:Connect(function(enter) if enter then onSubmit(box.Text) end end)
    ok.Activated:Connect(function() onSubmit(box.Text) end)
end

local notify
local CornerHolder

do
local ToastHolder = create("Frame", {
    Name = "Toasts", ZIndex = 40, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 58),
    Size = UDim2.fromOffset(math.clamp(vp.X - 90, 230, 320), 0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1, Parent = ScreenGui,
}, {
    create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
})

CornerHolder = create("Frame", {
    Name = "CornerToasts", ZIndex = 40, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 58),
    Size = UDim2.fromOffset(math.clamp(vp.X * 0.34, 200, 260), 0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1, Parent = ScreenGui,
}, {
    create("UIListLayout", {
        Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
    }),
})

local activeToasts = {}
local activeCorner = {}
local MAX_TOASTS = 3
local TOAST_H = 52
local toastN = 0

local function removeActive(entry)
    local list = entry.list or activeToasts
    local i = table.find(list, entry)
    if i then table.remove(list, i) end
end

local function dismissToast(entry, fast)
    if entry.dismissed then return end
    entry.dismissed = true
    local t = fast and 0.15 or 0.28
    tween(entry.card, t, { GroupTransparency = 1 })
    if entry.ringStroke then tween(entry.ringStroke, t, { Transparency = 1 }) end
    tween(entry.wrap, t + 0.06, { Size = UDim2.new(1, 0, 0, 0) })
    task.delay(t + 0.12, function()
        if entry.wrap and entry.wrap.Parent then entry.wrap:Destroy() end
    end)
end

function notify(text, color, duration, glyph, toCorner)
    local list = toCorner and activeCorner or activeToasts
    local holder = toCorner and CornerHolder or ToastHolder
    color = color or Theme.accent
    duration = duration or 3.5
    glyph = glyph or (color == Theme.on and "✓") or ((color == Theme.warn or color == Theme.danger) and "!") or "i"

    for _, e in ipairs(list) do
        if e.text == text and not e.dismissed then e.restart(duration) return end
    end
    while #list >= MAX_TOASTS do
        local old = table.remove(list, 1)
        if old then dismissToast(old, true) end
    end

    toastN += 1
    local wrap = create("Frame", {
        Size = UDim2.new(1, 0, 0, TOAST_H), BackgroundTransparency = 1,
        LayoutOrder = toastN, Parent = holder,
    })
    local card = create("CanvasGroup", {
        Size = UDim2.new(1, 0, 0, TOAST_H), BackgroundColor3 = Theme.header, GroupTransparency = 1, Parent = wrap,
    }, { corner(12) })
    local ring = create("Frame", {
        Size = UDim2.new(1, 0, 0, TOAST_H), BackgroundTransparency = 1, BorderSizePixel = 0,
        ZIndex = 5, Parent = wrap,
    }, { corner(12) })
    local ringStroke = create("UIStroke", {
        Color = color, Thickness = 1.5, Transparency = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ring,
    })
    local badge = create("TextLabel", {
        Text = "", TextSize = 14, Font = FONT_BLACK, TextColor3 = color, BackgroundColor3 = color,
        BackgroundTransparency = 0.84, Size = UDim2.fromOffset(26, 26), Position = UDim2.fromOffset(10, 11),
        BorderSizePixel = 0, Parent = card,
    }, { corner(8) })
    makeIcon((color == Theme.on) and "check" or ((color == Theme.warn or color == Theme.danger) and "warn" or "info"),
        badge, 16, color)
    label({
        Text = text, RichText = true, TextSize = 12, Font = FONT_MED, TextWrapped = true,
        TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Center,
        Position = UDim2.fromOffset(44, 2), Size = UDim2.new(1, -54, 1, -10), Parent = card,
    })
    local barTrack = create("Frame", {
        Position = UDim2.new(0, 10, 1, -7), Size = UDim2.new(1, -20, 0, 2), BackgroundColor3 = Theme.stroke,
        BackgroundTransparency = 0.4, BorderSizePixel = 0, Parent = card,
    }, { pill() })
    local bar = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, BorderSizePixel = 0, Parent = barTrack }, { pill() })

    local entry = { text = text, wrap = wrap, card = card, ringStroke = ringStroke, list = list, dismissed = false, token = 0 }
    local barTween
    local function start(dur)
        entry.token += 1
        local token = entry.token
        if barTween then barTween:Cancel() end
        bar.Size = UDim2.fromScale(1, 1)
        barTween = tween(bar, dur, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
        task.delay(dur, function()
            if entry.token == token and not entry.dismissed then
                removeActive(entry)
                dismissToast(entry, false)
            end
        end)
    end
    entry.restart = function(dur) start(dur) end
    table.insert(list, entry)
    tween(card, 0.3, { GroupTransparency = 0 })
    tween(ringStroke, 0.3, { Transparency = 0.1 })
    start(duration)
end

end

local Dialog = { onConfirm = nil, base = Theme.accent, hi = Theme.accent }

do
local DialogOverlay = create("Frame", {
    Name = "Dialog", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 1, BorderSizePixel = 0, Active = true, Visible = false, ZIndex = 50, Parent = ScreenGui,
})
local DialogCard = create("CanvasGroup", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(math.clamp(vp.X - 48, 250, 330), 184), BackgroundColor3 = Theme.card,
    GroupTransparency = 1, ZIndex = 51, Parent = DialogOverlay,
}, { corner(14), stroke(Theme.stroke, 1, 0) })
local DialogBar = create("Frame", {
    Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = Theme.danger, BorderSizePixel = 0, Parent = DialogCard,
})
local DialogTitle = label({
    Text = "", RichText = true, TextSize = 17, Font = FONT_BOLD, TextColor3 = Color3.new(1, 1, 1),
    Position = UDim2.fromOffset(18, 18), Size = UDim2.new(1, -36, 0, 22), Parent = DialogCard,
})
local DialogBody = label({
    Text = "", RichText = true, TextWrapped = true, TextSize = 13, Font = FONT_MED, TextColor3 = Theme.sub,
    TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(18, 48), Size = UDim2.new(1, -36, 0, 62),
    Parent = DialogCard,
})

local function dialogButton(text, bg, fg, anchorX)
    return create("TextButton", {
        Text = text, TextSize = 14, Font = FONT_BOLD, TextColor3 = fg, AutoButtonColor = false,
        AnchorPoint = Vector2.new(anchorX, 0), Position = UDim2.new(anchorX, anchorX == 0 and 16 or -16, 1, -58),
        Size = UDim2.new(0.5, -22, 0, 42), BackgroundColor3 = bg, BorderSizePixel = 0, Parent = DialogCard,
    }, { corner(10) })
end
local ConfirmBtn = dialogButton("Confirm", Theme.danger, Color3.new(1, 1, 1), 0)
local CancelBtn = dialogButton("Cancel", Theme.cardHi, Theme.text, 1)
tapFx(CancelBtn, Theme.cardHi, Theme.stroke)
do
    ConfirmBtn.MouseButton1Down:Connect(function() tween(ConfirmBtn, 0.08, { BackgroundColor3 = Dialog.hi }) end)
    local function up() tween(ConfirmBtn, 0.22, { BackgroundColor3 = Dialog.base }) end
    ConfirmBtn.MouseButton1Up:Connect(up)
    ConfirmBtn.MouseLeave:Connect(up)
    ConfirmBtn.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch then up() end
    end)
end

function Dialog.hide()
    DialogOverlay.Visible = false
    DialogOverlay.Active = false

    DialogOverlay.BackgroundTransparency = 1
    DialogCard.GroupTransparency = 1

    Dialog.onConfirm = nil
end

function Dialog.show(opts)
    Dialog.onConfirm = opts.onConfirm
    Dialog.base = opts.confirmBg or Theme.accent
    Dialog.hi = Dialog.base:Lerp(Color3.new(0, 0, 0), 0.2)
    DialogTitle.Text = opts.title or ""
    DialogBody.Text = opts.body or ""
    DialogBar.BackgroundColor3 = opts.bar or Theme.accent
    ConfirmBtn.Text = opts.confirmText or "Confirm"
    ConfirmBtn.BackgroundColor3 = Dialog.base
    ConfirmBtn.TextColor3 = opts.confirmFg or Theme.accentText
    CancelBtn.Text = opts.cancelText or "Cancel"
    DialogOverlay.Active = true
    DialogOverlay.BackgroundTransparency = 1
    DialogCard.GroupTransparency = 1
    DialogOverlay.Visible = true
    tween(DialogOverlay, 0.2, { BackgroundTransparency = 0.45 })
    DialogCard.Position = UDim2.new(0.5, 0, 0.5, 16)
    tween(DialogCard, 0.3, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Back)
end

CancelBtn.Activated:Connect(function()
    Dialog.onConfirm = nil
    Dialog.hide()
end)
ConfirmBtn.Activated:Connect(function()
    local fn = Dialog.onConfirm
    Dialog.onConfirm = nil
    Dialog.hide()
    if fn then task.spawn(fn) end
end)
end

local function getAllEntities()
    local list = {}
    local folder = Workspace:FindFirstChild("Entities")
    if not folder then return list end
    for _, obj in ipairs(folder:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("BasePart") then
            if obj.Name == "B-65" then pcall(function() obj.Name = "B-67" end) end
            local ancestor = obj.Parent
            local insideModel = false
            while ancestor and ancestor ~= folder do
                if ancestor:IsA("Model") then insideModel = true break end
                ancestor = ancestor.Parent
            end
            if not insideModel then table.insert(list, obj) end
        end
    end
    return list
end

local naturalLess
do
local naturalKeys = {}
local function naturalKey(name)
    local k = naturalKeys[name]
    if k then return k end
    k = {}
    local s, i = string.lower(name), 1
    while i <= #s do
        local d = string.match(s, "^%d+", i)
        if d then
            k[#k + 1] = tonumber(d)
            i += #d
        else
            local x = string.match(s, "^%D+", i)
            k[#k + 1] = x
            i += #x
        end
    end
    naturalKeys[name] = k
    return k
end
naturalLess = function(a, b)
    local ka, kb = naturalKey(a.Name), naturalKey(b.Name)
    for i = 1, math.min(#ka, #kb) do
        local x, y = ka[i], kb[i]
        if x ~= y then
            local tx, ty = type(x), type(y)
            if tx ~= ty then return tx == "number" end
            return x < y
        end
    end
    if #ka ~= #kb then return #ka < #kb end
    return a.Name < b.Name
end
end

local function getEntities()
    local list = {}
    for _, c in ipairs(getAllEntities()) do
        if not isEspIgnored(c.Name) then table.insert(list, c) end
    end
    local custom = Workspace:FindFirstChild("RLD_CustomEntities")
    local fp = custom and custom:FindFirstChild("FullPrice")
    if fp then table.insert(list, fp) end
    table.sort(list, naturalLess)
    return list
end

local function getSpectables()
    local list = {}
    for _, c in ipairs(getEntities()) do
        if not isSpecIgnored(c.Name) then table.insert(list, c) end
    end
    return list
end

local function getRoot(entity)
    if entity:IsA("BasePart") then return entity end
    return entity.PrimaryPart
        or entity:FindFirstChild("HumanoidRootPart")
        or entity:FindFirstChildWhichIsA("BasePart", true)
end

local function entityPos(entity)
    if entity:IsA("Model") then return entity:GetPivot().Position end
    return entity.Position
end

local entityColor
do
local lightCache = setmetatable({}, { __mode = "k" })

local function findLight(entity)
    local rush = (entity.Name == "RushNew") and entity or entity:FindFirstChild("RushNew", true)
    if rush then
        if rush:IsA("PointLight") then return rush end
        local l = rush:FindFirstChild("PointLight", true)
        if l and l:IsA("Light") then return l end
    end
    local l2 = entity:FindFirstChild("PointLight2", true)
    if l2 and l2:IsA("Light") then return l2 end
    local l3 = entity:FindFirstChild("PointLight", true)
    if l3 and l3:IsA("Light") then return l3 end
    return entity:FindFirstChildWhichIsA("PointLight", true)
end

local function findMockLight(entity)
    local fallback
    for _, d in ipairs(entity:GetDescendants()) do
        if string.lower(d.Name) == "mock" then
            local l = d:IsA("Light") and d or d:FindFirstChildWhichIsA("Light", true)
            if l then
                if l.Enabled then return l end
                fallback = fallback or l
            end
        end
    end
    return fallback
end

local G88_COLORS = {
    orange = Color3.fromRGB(255, 128, 0),
    pink   = Color3.fromRGB(255, 105, 180),
    red    = Color3.fromRGB(255, 0, 0),
    yellow = Color3.fromRGB(255, 230, 0),
}
local g88Last = setmetatable({}, { __mode = "k" })

local function g88Color(entity)
    local anyLight
    for _, d in ipairs(entity:GetDescendants()) do
        if d:IsA("Light") then
            local col = G88_COLORS[string.lower(d.Name)]
            if col then
                anyLight = anyLight or d
                if d.Enabled and d.Brightness > 0 then
                    g88Last[entity] = col
                    return col
                end
            end
        end
    end
    if g88Last[entity] then return g88Last[entity] end
    if anyLight then return G88_COLORS[string.lower(anyLight.Name)] end
    return nil
end

entityColor = function(entity)
    local lowName = string.lower(entity.Name)
    if lowName == "cb-60" or lowName == "b-60" then
        local want = (lowName == "cb-60") and "PointLight2" or "PointLight"
        local l = entity:FindFirstChild(want, true)
        if l and l:IsA("Light") then return l.Color end
    end
    if lowName == "g-177" then
        local mock = findMockLight(entity)
        if mock then return mock.Color end
    end
    if lowName == "g-88" then
        local col = g88Color(entity)
        if col then return col end
    end

    local c = lightCache[entity]
    if not c or (c.light and not c.light.Parent) or (not c.light and os.clock() - c.t > 1) then
        c = { light = findLight(entity), t = os.clock() }
        lightCache[entity] = c
    end
    if c.light then return c.light.Color end
    return Color3.new(1, 1, 1)
end
end

local function richName(name, color)
    local text = string.format('<font color="#%s">%s</font>', color:ToHex(), esc(name))
    if isDark(color) then
        text = '<stroke color="#FFFFFF" thickness="1">' .. text .. '</stroke>'
    end
    return text
end

local setESP

do
local ESP = { on = false, items = {} }

local function espRemove(entity)
    local item = ESP.items[entity]
    if item then
        item.gui:Destroy()
        item.hl:Destroy()
        ESP.items[entity] = nil
    end
end

local function espAdd(entity)
    if ESP.items[entity] then return end
    local root = getRoot(entity)
    if not root then return end
    local color = entityColor(entity)

    local gui = create("BillboardGui", {
        Name = "EntityESP", Adornee = root, AlwaysOnTop = true, Size = UDim2.fromOffset(200, 46),
        StudsOffset = Vector3.new(0, 3.4, 0), ResetOnSpawn = false, Parent = ESPFolder,
    })
    local function line(y, size, font, text)
        return label({
            Text = text, TextSize = size, Font = font, TextColor3 = color, TextStrokeTransparency = 0.25,
            TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, y),
            Size = UDim2.new(1, 0, 0, size + 2), Parent = gui,
        })
    end
    local lbl = line(0, 15, FONT_BOLD, entity.Name)
    local bar = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 22), Size = UDim2.fromOffset(56, 2),
        BackgroundColor3 = color, BorderSizePixel = 0, Parent = gui,
    }, { pill(), stroke(Color3.new(0, 0, 0), 1, 0.5) })
    local distLbl = line(29, 13, FONT_MED, "0m")
    local hl = create("Highlight", {
        Adornee = entity, FillColor = color, OutlineColor = color, FillTransparency = 0.78,
        OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Parent = ESPFolder,
    })
    ESP.items[entity] = { gui = gui, label = lbl, bar = bar, dist = distLbl, hl = hl }
end

function setESP(v)
    ESP.on = v
    if v then
        for _, e in ipairs(getEntities()) do espAdd(e) end
    else
        for e in pairs(ESP.items) do espRemove(e) end
    end
end

task.spawn(function()
    while ScreenGui.Parent do
        if ESP.on then
            pcall(function()
                local current = {}
                for _, e in ipairs(getEntities()) do
                    current[e] = true
                    espAdd(e)
                end
                local myRoot = getHRP()
                for entity, item in pairs(ESP.items) do
                    if not entity.Parent or not current[entity] then
                        espRemove(entity)
                    else
                        local root = getRoot(entity)
                        if root then item.gui.Adornee = root end
                        local dist = myRoot and math.floor((entityPos(entity) - myRoot.Position).Magnitude + 0.5) or 0
                        item.label.Text = entity.Name
                        item.dist.Text = dist .. "m"
                        local c = entityColor(entity)
                        local dark = isDark(c)
                        item.label.TextColor3 = c
                        item.label.TextStrokeColor3 = dark and Color3.new(1, 1, 1) or Color3.new(0, 0, 0)
                        item.dist.TextColor3 = c
                        item.dist.TextStrokeColor3 = item.label.TextStrokeColor3
                        item.bar.BackgroundColor3 = c
                        item.hl.FillColor = c
                        item.hl.OutlineColor = dark and Color3.new(1, 1, 1) or c
                    end
                end
            end)
        end
        task.wait(0.1)
    end
end)

end

local Spec = { active = false, entity = nil }
local specOpen, specClose, specStep, specRestoreAudio

do
local SpecAudio = { originals = {}, group = nil }

local function restoreSpectateAudio()
    for sound, original in pairs(SpecAudio.originals) do
        pcall(function()
            if sound.Parent then sound.SoundGroup = original or nil end
        end)
    end
    SpecAudio.originals = {}
    if SpecAudio.group then
        pcall(function() SpecAudio.group:Destroy() end)
        SpecAudio.group = nil
    end
end

local function updateSpectateAudio()
    if not Spec.active or not Spec.entity then return end
    local selected = Spec.entity
    if not SpecAudio.group then
        SpecAudio.group = create("SoundGroup", { Name = "RLD_Mute", Volume = 0, Parent = game:GetService("SoundService") })
    end
    for _, entity in ipairs(getAllEntities()) do
        for _, obj in ipairs(entity:GetDescendants()) do
            if obj:IsA("Sound") then
                pcall(function()
                    if entity == selected then
                        if SpecAudio.originals[obj] ~= nil then
                            obj.SoundGroup = SpecAudio.originals[obj] or nil
                            SpecAudio.originals[obj] = nil
                        end
                    else
                        if SpecAudio.originals[obj] == nil then SpecAudio.originals[obj] = obj.SoundGroup or false end
                        if obj.SoundGroup ~= SpecAudio.group then obj.SoundGroup = SpecAudio.group end
                    end
                end)
            end
        end
    end
end

local SpectateBar = create("Frame", {
    Name = "Spectate", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24),
    Size = UDim2.fromOffset(280, 92), BackgroundTransparency = 1, Visible = false, Parent = ScreenGui,
})
local CloseBtn = create("TextButton", {
    Text = "Close Spectate", TextSize = 13, Font = FONT_BOLD, TextColor3 = Color3.new(1, 1, 1),
    AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0),
    Size = UDim2.fromOffset(140, 28), BackgroundColor3 = Theme.danger, BorderSizePixel = 0, Parent = SpectateBar,
}, { pill() })
tapFx(CloseBtn, Theme.danger, Color3.fromRGB(190, 58, 63))
local NavRow = create("Frame", {
    Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = Theme.card,
    BorderSizePixel = 0, Parent = SpectateBar,
}, { corner(12), stroke(Theme.stroke, 1, 0) })

local function navBtn(kind, anchorX)
    local b = create("TextButton", {
        Text = "", TextSize = 20, Font = FONT_BOLD, TextColor3 = Theme.text, AutoButtonColor = false,
        AnchorPoint = Vector2.new(anchorX, 0.5), Position = UDim2.new(anchorX, anchorX == 0 and 7 or -7, 0.5, 0),
        Size = UDim2.fromOffset(44, 38), BackgroundColor3 = Theme.cardHi, BorderSizePixel = 0, Parent = NavRow,
    }, { corner(9) })
    makeIcon(kind, b, 18, Theme.text)
    tapFx(b, Theme.cardHi, Theme.stroke)
    return b
end
local PrevBtn, NextBtn = navBtn("chevronLeft", 0), navBtn("chevronRight", 1)
local NameLabel = label({
    Text = "", RichText = true, TextSize = 15, Font = FONT_BOLD, TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(58, 0), Size = UDim2.new(1, -116, 1, 0),
    Parent = NavRow,
})

local function updateSpecLabel()
    local e = Spec.entity
    if not e then return end
    NameLabel.Text = "<b>" .. richName(e.Name, entityColor(e)) .. "</b>"
end

do
    local acc = 0
    bind(RunService.Heartbeat, function(dt)
        if not Spec.active then return end
        acc += dt
        if acc < 0.1 then return end
        acc = 0
        updateSpecLabel()
        updateSpectateAudio()
    end)
end

specRestoreAudio = restoreSpectateAudio

local function specSet(entity)
    Spec.entity = entity
    updateSpectateAudio()
    local cam = Workspace.CurrentCamera
    local hum = entity:FindFirstChildWhichIsA("Humanoid", true)
    cam.CameraType = Enum.CameraType.Custom
    cam.CameraSubject = hum or getRoot(entity)
    updateSpecLabel()
end

function specClose()
    Spec.active, Spec.entity = false, nil
    restoreSpectateAudio()
    SpectateBar.Visible = false
    local cam = Workspace.CurrentCamera
    local hum = getHum()
    if cam and hum then cam.CameraSubject = hum end
end

function specStep(dir)
    local list = getSpectables()
    if #list == 0 then
        specClose()
        notify("No entities left to spectate, returning your camera...", Theme.warn)
        return
    end
    local idx = table.find(list, Spec.entity) or 0
    idx = ((idx - 1 + dir) % #list) + 1
    specSet(list[idx])
end

function specOpen()
    local list = getSpectables()
    if #list == 0 then
        notify("No entities found in <b>Workspace.Entities</b>.", Theme.warn)
        return
    end
    Spec.active = true
    SpectateBar.Visible = true
    specSet(list[1])
end

PrevBtn.Activated:Connect(function() specStep(-1) end)
NextBtn.Activated:Connect(function() specStep(1) end)
CloseBtn.Activated:Connect(specClose)
end

local AlertOn = false
local DespawnAlertOn = false
local ALERT_VARIANT = {}
do
local function regVariant(list, suffix)
    for _, name in ipairs(list) do ALERT_VARIANT[normalizeName(name)] = suffix end
end

regVariant({
    "A-105", "C-105", "A-100", "X-100", "A-320", "B-170", "B-40",
    "G-55", "CG-55", "G-150", "G-122", "Cate-40", "Noonir-40",
    "Omg-40", "G-10", "CG-10", "T-110", "GodHasForsaken",
}, ' spawned, hide in a <font color="#CDA46F">table</font>!')

regVariant({
    "A-200", "B-120", "CV-300", "FO-300", "G-140", "MY_INNER_SKIN",
}, ' spawned, hide on a <font color="#A3A2A5">grey locker</font> or <font color="#0D69AC">blue locker</font>!')

regVariant({ "A-185" }, ' spawned, hide on a <font color="#A3A2A5">grey locker</font> or a <font color="#CDA46F">table</font>!')
end

local TrackerEvents = { spawned = "—", despawned = "—" }

local alertNotify
do
local SOUND_URL = "https://github.com/thanzinvx-star/nixonrld/raw/refs/heads/main/alertsound.mp3"
local SOUND_FILE = "rld_alertsound.mp3"
local alertSound, lastSound = nil, 0

task.spawn(function()
    local ok, err = pcall(function()
        local toAsset = getcustomasset or getsynasset
        assert(toAsset and writefile, "executor has no getcustomasset/writefile")
        if not (isfile and isfile(SOUND_FILE)) then
            local data = game:HttpGet(SOUND_URL)
            assert(#data > 1000 and (string.sub(data, 1, 3) == "ID3" or string.byte(data, 1) == 255), "download is not an mp3")
            writefile(SOUND_FILE, data)
        end
        alertSound = create("Sound", { Name = "RLD_Alert", SoundId = toAsset(SOUND_FILE), Volume = 1, Parent = ScreenGui })
    end)
    if not ok then
        warn("[RLD] alert sound: " .. tostring(err))
        notify("Alert sound could not be loaded.", Theme.warn, 4)
    end
end)

local function playAlert()
    if not alertSound or os.clock() - lastSound < 0.4 then return end
    lastSound = os.clock()
    pcall(function()
        alertSound.TimePosition = 0
        alertSound:Play()
    end)
end

local function imageFrom(gui)
    if gui:IsA("StringValue") and gui.Value ~= "" then
        return { Image = gui.Value, Offset = Vector2.zero, Size = Vector2.zero }
    end
    local src
    if gui:IsA("ImageLabel") or gui:IsA("ImageButton") then
        src = gui
    else
        src = gui:FindFirstChildWhichIsA("ImageLabel", true) or gui:FindFirstChildWhichIsA("ImageButton", true)
    end
    if src and src.Image ~= "" then
        return { Image = src.Image, Offset = src.ImageRectOffset, Size = src.ImageRectSize }
    end
    local decal = gui:FindFirstChildWhichIsA("Decal", true) or gui:FindFirstChildWhichIsA("Texture", true)
    if decal and decal.Texture ~= "" then
        return { Image = decal.Texture, Offset = Vector2.zero, Size = Vector2.zero }
    end
    return nil
end

local IMAGE_GUI_NAMES = { "MonsterGui", "BillboardGui" }

function findEntityImage(entity)
    local roots = {}
    local rush = (entity.Name == "RushNew") and entity or entity:FindFirstChild("RushNew", true)
    if rush then table.insert(roots, rush) end
    table.insert(roots, entity)

    for _, root in ipairs(roots) do
        for _, nm in ipairs(IMAGE_GUI_NAMES) do
            local gui = (root.Name == nm) and root or root:FindFirstChild(nm, true)
            if gui then
                local r = imageFrom(gui)
                if r then return r end
            end
        end
    end
    for _, d in ipairs(entity:GetDescendants()) do
        if d:IsA("BillboardGui") then
            local r = imageFrom(d)
            if r then return r end
        end
    end
    return nil
end

local activeAlerts, alertN = {}, 0
local ALERT_SHOW, MAX_ALERTS = 4.5, 5

local function dismissAlert(a)
    if a.dead then return end
    a.dead = true
    local i = table.find(activeAlerts, a)
    if i then table.remove(activeAlerts, i) end
    tween(a.card, 0.25, { Position = UDim2.new(1, 20, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    task.delay(0.27, function() a.wrap:Destroy() end)
end

alertNotify = function(entity, suffix, gone)
    local color = gone and gone.color or entityColor(entity)
    local accent = isDark(color) and WHITE or color
    local message = gone and "despawned." or (string.gsub(suffix or " appeared. Hide!", "^%s+", ""))

    while #activeAlerts >= MAX_ALERTS do dismissAlert(activeAlerts[1]) end

    alertN += 1
    local wrap = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = 1000000 + alertN, Parent = CornerHolder,
    })
    local card = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.new(1, 20, 0, 0),
        BackgroundColor3 = Theme.header, BorderSizePixel = 0, Parent = wrap,
    }, {
        corner(10), stroke(accent, 1.2, gone and 0.65 or 0.2),
        create("UIPadding", {
            PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
        }),
    })
    local img = create("ImageLabel", {
        BackgroundTransparency = 1, Size = UDim2.fromOffset(28, 28), ScaleType = Enum.ScaleType.Fit,
        Visible = false, Parent = card,
    })
    local dot = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(10, 10),
        BackgroundColor3 = color, BorderSizePixel = 0, Parent = card,
    }, { pill(), stroke(Theme.text, 1, 0.4) })
    label({
        Text = "<b>" .. richName(entity.Name, color) .. "</b> " .. message, RichText = true, TextSize = 12,
        TextWrapped = true, Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -36, 0, 28),
        AutomaticSize = Enum.AutomaticSize.Y, Parent = card,
    })

    local function showImage(src)
        img.Image, img.ImageRectOffset, img.ImageRectSize = src.Image, src.Offset, src.Size
        img.Visible, dot.Visible = true, false
    end

    local a = { wrap = wrap, card = card, dead = false }
    table.insert(activeAlerts, a)
    tween(card, 0.3, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quint)

    if gone then
        if gone.image then showImage(gone.image) end
    else
        playAlert()
        task.spawn(function()
            local t0 = os.clock()
            while not a.dead and os.clock() - t0 < 2 do
                local ok, src = pcall(findEntityImage, entity)
                if ok and src then
                    showImage(src)
                    return
                end
                task.wait(0.1)
            end
        end)
    end
    task.delay(gone and 3.5 or ALERT_SHOW, function() dismissAlert(a) end)
end
end

local function watchG100(entity)
    local prevSpawn, prevTrans = false, false
    while entity.Parent and ScreenGui.Parent do
        local moving = entity:FindFirstChild("Moving")
        local spawnSound = moving and moving:FindFirstChild("Spawn")
        local transitionSound = moving and moving:FindFirstChild("Transition")
        local playingSpawn = spawnSound and spawnSound:IsA("Sound") and spawnSound.Playing or false
        local playingTransition = transitionSound and transitionSound:IsA("Sound") and transitionSound.Playing or false

        if AlertOn then
            if playingSpawn and not prevSpawn then
                alertNotify(entity, ' spawned, hide on a <font color="#A3A2A5">grey</font> or <font color="#0D69AC">blue locker</font>!')
            end
            if playingTransition and not prevTrans then
                alertNotify(entity, ' will check <font color="#A3A2A5">grey lockers</font> now, hide in a <font color="#0D69AC">blue locker</font> or <font color="#CDA46F">table</font>!')
            end
        end
        prevSpawn, prevTrans = playingSpawn, playingTransition
        task.wait(0.1)
    end
end

local function onEntitySpawned(entity)
    if isAlertIgnored(entity.Name) then return end
    TrackerEvents.spawned = entity.Name

    local key = normalizeName(entity.Name)
    if key == "g-100" then
        task.spawn(watchG100, entity)
        return
    end
    if not AlertOn then return end

    task.spawn(function()
        task.wait(0.15)
        if not entity.Parent then return end
        alertNotify(entity, ALERT_VARIANT[key] or " appeared. Hide!")
    end)
end

local seenInfo = setmetatable({}, { __mode = "k" })

local function rememberEntity(entity)
    local info = seenInfo[entity]
    if not info then
        info = { lastTry = 0 }
        seenInfo[entity] = info
    end
    info.color = entityColor(entity)
    if not info.image and os.clock() - info.lastTry > 0.5 then
        info.lastTry = os.clock()
        local ok, src = pcall(findEntityImage, entity)
        if ok and src then info.image = src end
    end
end

local function onEntityRemoved(entity)
    local info = seenInfo[entity]
    seenInfo[entity] = nil
    if DespawnAlertOn and not isAlertIgnored(entity.Name) then
        task.spawn(alertNotify, entity, nil, info or { color = Theme.text })
    end
    if not isAlertIgnored(entity.Name) then TrackerEvents.despawned = entity.Name end
    if Spec.active and Spec.entity == entity then specStep(1) end
end

do
    local known, firstPass = {}, true
    task.spawn(function()
        while ScreenGui.Parent do
            pcall(function()
                local current = {}
                for _, entity in ipairs(getEntities()) do
                    current[entity] = true
                    if not isAlertIgnored(entity.Name) then pcall(rememberEntity, entity) end
                    if not known[entity] then
                        known[entity] = true
                        if not firstPass then onEntitySpawned(entity) end
                    end
                end
                for entity in pairs(known) do
                    if not current[entity] then
                        known[entity] = nil
                        onEntityRemoved(entity)
                    end
                end
                firstPass = false
            end)
            task.wait(0.2)
        end
    end)
end

local function setAlert(value)
    AlertOn = value
end

local Speed = { value = nil, default = 16 }

local function applySpeed(text)
    local hum = getHum()
    local n = tonumber(text)
    if n and n >= 0 then
        if Speed.value == nil and hum then Speed.default = hum.WalkSpeed end
        Speed.value = math.clamp(n, 0, 1000)
        if hum then hum.WalkSpeed = Speed.value end
        notify("Speed set to <b>" .. Speed.value .. "</b>", Theme.on)
    else
        Speed.value = nil
        if hum then hum.WalkSpeed = Speed.default end
        notify("Speed reset to <b>" .. Speed.default .. "</b>", Theme.accent2)
    end
end

bind(RunService.Heartbeat, function()
    if Speed.value then
        local h = getHum()
        if h and h.WalkSpeed ~= Speed.value then h.WalkSpeed = Speed.value end
    end
end)

local setNoclip
do
local noclipConn
function setNoclip(v)
    if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    if v then
        noclipConn = bind(RunService.Stepped, function()
            local c = LocalPlayer.Character
            if not c then return end
            for _, part in ipairs(c:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
            end
        end)
    end
end
end

local setFullbright
do
local FB = { conn = nil, saved = {}, atm = {} }
local FB_PROPS = { "Brightness", "ClockTime", "FogEnd", "GlobalShadows", "Ambient", "OutdoorAmbient" }

local function fbApply()
    Lighting.Brightness = 2
    Lighting.ClockTime = 14
    Lighting.FogEnd = 1e6
    Lighting.GlobalShadows = false
    Lighting.Ambient = Color3.new(1, 1, 1)
    Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    for _, a in ipairs(Lighting:GetChildren()) do
        if a:IsA("Atmosphere") then
            if not FB.atm[a] then FB.atm[a] = { Density = a.Density, Haze = a.Haze } end
            a.Density, a.Haze = 0, 0
        end
    end
end

function setFullbright(v)
    if FB.conn then FB.conn:Disconnect() FB.conn = nil end
    if v then
        for _, prop in ipairs(FB_PROPS) do FB.saved[prop] = Lighting[prop] end
        FB.conn = bind(RunService.RenderStepped, fbApply)
        fbApply()
    else
        for prop, val in pairs(FB.saved) do pcall(function() Lighting[prop] = val end) end
        for a, vals in pairs(FB.atm) do
            if a.Parent then a.Density, a.Haze = vals.Density, vals.Haze end
        end
        FB.saved, FB.atm = {}, {}
    end
end
end

local setAntiVoid
do
local AV = { conn = nil, floor = nil, floorY = nil }
local AV_TRIGGER_Y = 2

local function avRemoveFloor()
    if AV.floor then AV.floor:Destroy() end
    AV.floor, AV.floorY = nil, nil
end

function setAntiVoid(v)
    if AV.conn then AV.conn:Disconnect() AV.conn = nil end
    avRemoveFloor()
    if not v then return end

    AV.conn = bind(RunService.Heartbeat, function()
        local hrp, hum = getHRP(), getHum()
        if not hrp or not hum or hum.Health <= 0 then
            avRemoveFloor()
            return
        end
        local pos = hrp.Position

        if AV.floor then
            AV.floor.Position = Vector3.new(pos.X, AV.floorY - 3, pos.Z)
            if pos.Y > AV_TRIGGER_Y + 25 then avRemoveFloor() end
            return
        end

        if pos.Y > AV_TRIGGER_Y or hum.FloorMaterial ~= Enum.Material.Air then return end

        local off = (hum.RigType == Enum.HumanoidRigType.R6) and 3 or (hrp.Size.Y / 2 + hum.HipHeight)
        AV.floorY = AV_TRIGGER_Y - off
        local floor = create("Part", {
            Name = "RLD_AntiVoid", Anchored = true, CanCollide = true, CastShadow = false,
            Transparency = 1, Size = Vector3.new(80, 6, 80),
            Position = Vector3.new(pos.X, AV.floorY - 3, pos.Z),
        })
        pcall(function() floor.CollisionGroup = hrp.CollisionGroup end)
        floor.Parent = Workspace
        AV.floor = floor

        local vel = hrp.AssemblyLinearVelocity
        hrp.AssemblyLinearVelocity = Vector3.new(vel.X, 0, vel.Z)
        hrp.CFrame = hrp.CFrame + Vector3.new(0, AV_TRIGGER_Y - pos.Y + 0.5, 0)
        notify("<b>Anti-Void</b>: floor created at Y = " .. AV_TRIGGER_Y .. ".", Theme.warn, 2.5)
    end)
end
end

local showShakerDialog

do
local ShakerState = { conn = nil }

local function isShaker(o)
    return o:IsA("LuaSourceContainer") and string.lower(o.Name) == "shaker"
end

local function killShaker(o)
    pcall(function() if o:IsA("BaseScript") then o.Disabled = true end end)
    pcall(function() o:Destroy() end)
end

local function deleteAllShakers()
    local n = 0
    local function sweep(list)
        for _, o in ipairs(list) do
            if isShaker(o) then
                killShaker(o)
                n += 1
            end
        end
    end
    local ok, all = pcall(function() return game:GetDescendants() end)
    if ok then sweep(all) end
    if getnilinstances then
        local ok2, nils = pcall(getnilinstances)
        if ok2 and nils then sweep(nils) end
    end
    return n
end

local function activateShakerDelete()
    local n = deleteAllShakers()
    if not ShakerState.conn then
        ShakerState.conn = bind(game.DescendantAdded, function(o)
            task.defer(function()
                if isShaker(o) then killShaker(o) end
            end)
        end)
    end
    notify(string.format("<b>Shaker</b> deleted (%d found). New ones are deleted too.", n), Theme.on, 4)
end

function showShakerDialog()
    Dialog.show({
        title = "Delete Shaker",
        body = 'This deletes every "Shaker" script, so there will be <b>no more screen shake</b>. It <b>cannot be undone</b>.',
        bar = Theme.danger, confirmText = "Delete", confirmBg = Theme.danger, confirmFg = Color3.new(1, 1, 1),
        onConfirm = activateShakerDelete,
    })
end

end

local function getSections()
    local out, used = {}, {}
    for _, id in ipairs(SECTION_IDS) do
        local f = Workspace:FindFirstChild("CurrentRooms" .. id)
        if f then
            used[f] = true
            table.insert(out, { id = id, folder = f })
        end
    end
    for _, f in ipairs(Workspace:GetChildren()) do
        if not used[f] and string.sub(string.lower(f.Name), 1, 12) == "currentrooms" then
            table.insert(out, { id = string.sub(f.Name, 13), folder = f })
        end
    end
    return out
end

local function getNumberedRooms(folder)
    local out = {}
    for _, c in ipairs(folder:GetChildren()) do
        local n = tonumber(c.Name)
        if n then table.insert(out, { num = n, inst = c }) end
    end
    table.sort(out, function(a, b) return a.num < b.num end)
    return out
end

local function findDoor(room)
    for _, c in ipairs(room:GetChildren()) do
        if string.lower(c.Name) == "door" then return c end
    end
    for _, d in ipairs(room:GetDescendants()) do
        if string.lower(d.Name) == "door" and (d:IsA("Model") or d:IsA("BasePart") or d:IsA("Folder")) then return d end
    end
    return nil
end

local promptCache = setmetatable({}, { __mode = "k" })
local function getDoorPrompts(room)
    local now = os.clock()
    local c = promptCache[room]
    if c then
        local alive = #c.list > 0
        for _, p in ipairs(c.list) do
            if not p.Parent then alive = false break end
        end
        if alive then return c.list end
    end
    local list = {}
    local door = findDoor(room)
    if door then
        if door:IsA("ProximityPrompt") then table.insert(list, door) end
        for _, d in ipairs(door:GetDescendants()) do
            if d:IsA("ProximityPrompt") then table.insert(list, d) end
        end
    end
    promptCache[room] = { list = list, t = now }
    return list
end

local Auto = { doors = false }
local Stats = { sections = 0, rooms = 0, fired = 0 }

do
local lastFire = setmetatable({}, { __mode = "k" })

local function triggerPrompt(prompt)
    local oldDist = prompt.MaxActivationDistance
    pcall(function()
        prompt.HoldDuration = 0
        prompt.RequiresLineOfSight = false
        prompt.MaxActivationDistance = math.max(oldDist, 1000)
    end)
    local ok = false
    if fireproximityprompt then
        ok = pcall(fireproximityprompt, prompt)
    end
    if not ok then
        task.spawn(function()
            pcall(function()
                prompt:InputHoldBegin()
                task.wait(0.05)
                prompt:InputHoldEnd()
            end)
        end)
    end
    task.delay(0.4, function()
        pcall(function() prompt.MaxActivationDistance = oldDist end)
    end)
end

local function firePrompt(prompt)
    local now = os.clock()
    local last = lastFire[prompt]
    if not last or (prompt.Enabled and now - last >= RETRY_AFTER) then
        lastFire[prompt] = now
        triggerPrompt(prompt)
        return true
    end
    return false
end

task.spawn(function()
    while ScreenGui.Parent do
        pcall(function()
            local sections = getSections()
            local rooms = 0
            for _, s in ipairs(sections) do
                local list = getNumberedRooms(s.folder)
                rooms += #list
                if Auto.doors and not IS_BLOCKED then
                    for _, r in ipairs(list) do
                        for _, p in ipairs(getDoorPrompts(r.inst)) do
                            if p.Parent and firePrompt(p) then Stats.fired += 1 end
                        end
                    end
                end
            end
            Stats.sections, Stats.rooms = #sections, rooms
        end)
        task.wait(0.25)
    end
end)
end

local function doorFrame(door)
    if door:IsA("BasePart") then return door.CFrame, door.Size end
    if door:IsA("Model") then return door:GetBoundingBox() end
    local part = door:FindFirstChildWhichIsA("BasePart", true)
    if part then return part.CFrame, part.Size end
    return nil
end

local function getActiveChain()
    local roomA1
    local candidates = {}
    local hrp = getHRP()
    for _, s in ipairs(getSections()) do
        local list = getNumberedRooms(s.folder)
        local best, advanced = math.huge, false
        for _, r in ipairs(list) do
            r.id = s.id
            if s.id == "A" and r.num == 1 then roomA1 = r end
            if r.num >= 2 then
                advanced = true
                local door = hrp and findDoor(r.inst)
                if door then
                    local cf = doorFrame(door)
                    if cf then best = math.min(best, (cf.Position - hrp.Position).Magnitude) end
                end
            end
        end
        if advanced then table.insert(candidates, { id = s.id, list = list, dist = best }) end
    end

    local active
    for _, c in ipairs(candidates) do
        if not active or c.dist < active.dist then active = c end
    end

    if not active then return roomA1 and { roomA1 } or {} end
    local chain = {}
    if roomA1 and active.id ~= "A" then table.insert(chain, roomA1) end
    for _, r in ipairs(active.list) do table.insert(chain, r) end
    return chain
end

local function getPendingRoom()
    local best, fallback
    for _, r in ipairs(getActiveChain()) do
        local door = findDoor(r.inst)
        if door then
            local info = { room = r.inst, num = r.num, id = r.id, door = door }
            if not fallback or r.num > fallback.num then fallback = info end
            local pending = false
            for _, p in ipairs(getDoorPrompts(r.inst)) do
                if p.Parent and p.Enabled then pending = true break end
            end
            if pending and (not best or r.num > best.num) then best = info end
        end
    end
    if best then return best, true end
    return fallback, false
end

local function getFirstRoom()
    local first
    for _, r in ipairs(getActiveChain()) do
        local door = findDoor(r.inst)
        if door and (not first or r.num < first.num) then
            first = { num = r.num, door = door, id = r.id }
        end
    end
    return first
end

local function isSpotFree(pos, char)
    local params = OverlapParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { char }
    for _, part in ipairs(Workspace:GetPartBoundsInBox(CFrame.new(pos), Vector3.new(3, 4.5, 3), params)) do
        if part.CanCollide then return false end
    end
    return true
end

local function teleportToLastRoom()
    local hrp = getHRP()
    if not hrp then
        notify("Character not loaded or currently dead.", Theme.warn)
        return
    end
    local t, pending = getPendingRoom()
    if not t then
        notify("No doors found in <b>Workspace.CurrentRooms*</b>.", Theme.warn)
        return
    end
    local cf, size = doorFrame(t.door)
    if not cf then
        notify("Door of room <b>" .. t.num .. "</b> has no usable position.", Theme.warn)
        return
    end

    local axes = { cf.RightVector, cf.UpVector, cf.LookVector }
    local dims = { size.X, size.Y, size.Z }
    local thin = 1
    for i = 2, 3 do
        if dims[i] < dims[thin] then thin = i end
    end

    local target
    if thin == 2 then
        target = cf.Position + Vector3.new(0, 4, 0)
    else
        local n = Vector3.new(axes[thin].X, 0, axes[thin].Z)
        n = n.Magnitude > 0.01 and n.Unit or Vector3.new(0, 0, 1)
        local y = cf.Position.Y - size.Y / 2 + 3.2
        local base = Vector3.new(cf.Position.X, y, cf.Position.Z)
        local options = { base + n * 4.5, base - n * 4.5 }
        table.sort(options, function(a, b)
            return (a - hrp.Position).Magnitude < (b - hrp.Position).Magnitude
        end)
        target = options[1]
        for _, o in ipairs(options) do
            if isSpotFree(o, LocalPlayer.Character) then target = o break end
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.CFrame = CFrame.lookAt(target, Vector3.new(cf.Position.X, target.Y, cf.Position.Z))
        notify(string.format(pending and "At the door of room <b>%d</b> (section <b>%s</b>)."
            or "All doors already open - at the last door, room <b>%d</b> (section <b>%s</b>).", t.num, t.id),
            pending and Theme.on or Theme.warn)
        return
    end

    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = CFrame.new(target)
    notify(string.format("At the door of room <b>%d</b> (section <b>%s</b>).", t.num, t.id), Theme.on)
end

local ITEM_POS = {
    medicine   = Vector3.new(-47.579, 3.500, -51.043),
    blacklight = Vector3.new(-39.167, 3.500, 26.813),
    powerful   = Vector3.new(-182.429, 3.500, -27.810),
    delux      = Vector3.new(-248.202, 3.500, -33.477),
}

local function teleportToPos(pos, name)
    local hrp = getHRP()
    if not hrp then
        notify("Character not loaded or currently dead.", Theme.warn)
        return
    end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    local cur = hrp.CFrame
    hrp.CFrame = CFrame.new(pos) * (cur - cur.Position)
    notify("Teleported to <b>" .. name .. "</b>.", Theme.on, 2.5)
end

local function colored(text, color, outline, bold)
    local t = string.format('<font color="#%s">%s</font>', color:ToHex(), text)
    if bold then t = "<b>" .. t .. "</b>" end
    if outline then t = '<stroke color="#FFFFFF" thickness="1" transparency="0.35">' .. t .. "</stroke>" end
    return t
end

local IC = {
    white      = Color3.fromRGB(255, 255, 255),
    blacklight = Color3.fromRGB(98, 37, 209),
    powerful   = Color3.fromRGB(255, 0, 0),
    delux      = Color3.fromRGB(0, 0, 255),
    sectionB   = Color3.fromRGB(86, 66, 54),
    sectionG   = Color3.fromRGB(255, 0, 0),
}

local function itemWarning(titleRich, sectionName, sectionColor, outline, bar, pos, itemName)
    Dialog.show({
        title = titleRich,
        body = colored("You must reach ", IC.white) .. colored(sectionName, sectionColor, outline, true)
            .. colored(" to get this flashlight", IC.white),
        bar = bar, confirmText = "Teleport", confirmBg = Theme.accent, confirmFg = WHITE,
        cancelText = "Cancel",
        onConfirm = function() teleportToPos(pos, itemName) end,
    })
end

local AutoHide, isThreatEntity

do
AutoHide = {
    on = false, side = -1, origin = nil, moved = false,
    handled = setmetatable({}, { __mode = "k" }),
    track   = setmetatable({}, { __mode = "k" }),
    sizes   = setmetatable({}, { __mode = "k" }),
    list = {}, listT = 0,
    clearSince = nil, hold = nil,
    CLEAR_RADIUS = 1000,
    CLEAR_TIME = 8,
    PROMPT_TIME = 30,
    asked = false, prompt = nil,
    REACT_TIME = 0.9,
    SPEED_CAP = 4000,
    FAST_SPEED = 150,
    HOLD_TIME = 0.6,
}

local STRONG_AIM_ENTITIES = { ["b-85"] = true, ["a-75"] = true }
local LIGHT_AIM_ENTITIES = {
    ["b-200"] = true, ["a-200"] = true, ["g-26"] = true,
    ["jack-o-26"] = true, ["cg-26"] = true,
}
local G159_NAME, G159_OFFSET = "g-159", 350

function isThreatEntity(entity)
    return not isAlertIgnored(entity.Name) and not isEspIgnored(entity.Name)
end

local function getAutoHideProfile(entity)
    local low = string.lower(entity.Name)
    if low == G159_NAME then
        return G159_OFFSET, math.huge, "G-159 appeared, throwing you away from him.", true
    elseif low == "a-332" then
        return 6000, 450, "A-332 has a very powerful aimscript, throwing you 6,000 meters...", false
    elseif STRONG_AIM_ENTITIES[low] then
        return 5000, 250, string.format("%s has a strong aimscript, we put you at 5000 meters.", entity.Name), false
    elseif LIGHT_AIM_ENTITIES[low] then
        return 1000, 250, string.format("%s has a light aimscript, stay within 1000 meters.", entity.Name), false
    end
    return 300, 140, string.format("%s does not have an aimscript, stay around up to 140 meters, as some entity can kill you in its hitbox.", entity.Name), false
end

function AutoHide.isLongRange(entity)
    local low = string.lower(entity.Name)
    return low == "a-332" or STRONG_AIM_ENTITIES[low] == true or LIGHT_AIM_ENTITIES[low] == true
end

function AutoHide.hideOffsetFor(entity, speed)
    local offset, trigger, message, always = getAutoHideProfile(entity)
    if not always and speed >= AutoHide.FAST_SPEED and AutoHide.isLongRange(entity) then
        local needed = math.min(8000, speed * 1.5 + 200)
        if needed > offset then
            offset = math.floor(needed)
            message = string.format("%s is massively fast (~%d studs/s), throwing you %d meters away.",
                entity.Name, math.floor(speed), offset)
        end
    end
    return offset, trigger, message, always
end

function AutoHide.sampleEntity(entity, now)
    local ok, pos = pcall(entityPos, entity)
    if not ok or typeof(pos) ~= "Vector3" then return end
    local t = AutoHide.track[entity]
    if not t then
        AutoHide.track[entity] = { pos = pos, t = now, speed = 0, prev = 0 }
        return
    end
    local dt = now - t.t
    if dt <= 0.001 then return end
    local inst = (dt > 0.5) and 0 or math.min((pos - t.pos).Magnitude / dt, AutoHide.SPEED_CAP)
    local eff = math.min(inst, t.prev)
    t.prev = inst
    t.speed = (eff > t.speed) and eff or (t.speed * 0.92 + eff * 0.08)
    t.pos, t.t = pos, now
end

function AutoHide.entityRadius(entity, now)
    local c = AutoHide.sizes[entity]
    if not c or now - c.t > 1 then
        local r = 0
        pcall(function()
            if entity:IsA("Model") then r = entity:GetExtentsSize().Magnitude / 2
            elseif entity:IsA("BasePart") then r = entity.Size.Magnitude / 2 end
        end)
        c = { r = math.min(r, 400), t = now }
        AutoHide.sizes[entity] = c
    end
    return c.r
end

function AutoHide.refreshHideEntities(now)
    if now - AutoHide.listT >= 0.1 then
        AutoHide.list, AutoHide.listT = getAllEntities(), now
    end
    for _, e in ipairs(AutoHide.list) do
        if e.Parent then AutoHide.sampleEntity(e, now) end
    end
end

local function findThreatNear(position, radius, enforceProfileRadius, now)
    local bestEntity, bestDist, bestOffset
    for _, entity in ipairs(AutoHide.list) do
        pcall(function()
            if entity.Parent and isThreatEntity(entity) then
                local ok, pos = pcall(entityPos, entity)
                if not ok or typeof(pos) ~= "Vector3" then
                    local rootOk, root = pcall(getRoot, entity)
                    pos = (rootOk and root) and root.Position or nil
                end
                if pos then
                    local long = AutoHide.isLongRange(entity)
                    local tr = AutoHide.track[entity]
                    local speed = (long and tr) and tr.speed or 0
                    local dist = (pos - position).Magnitude
                    if long then dist = math.max(0, dist - AutoHide.entityRadius(entity, now)) end
                    local offset, trigger, _, always = AutoHide.hideOffsetFor(entity, speed)
                    local eligible
                    if always then
                        eligible = (not enforceProfileRadius) or not AutoHide.handled[entity]
                    elseif enforceProfileRadius then
                        eligible = dist <= trigger + speed * AutoHide.REACT_TIME
                    else
                        eligible = dist <= radius
                    end
                    if eligible and (not bestEntity or offset > bestOffset or (offset == bestOffset and dist < bestDist)) then
                        bestEntity, bestDist, bestOffset = entity, dist, offset
                    end
                end
            end
        end)
    end
    return bestEntity, bestDist
end

function AutoHide.anyThreatWithin(position, radius)
    for _, entity in ipairs(AutoHide.list) do
        if entity.Parent and isThreatEntity(entity) then
            local ok, pos = pcall(entityPos, entity)
            if ok and typeof(pos) == "Vector3" and (pos - position).Magnitude <= radius then
                return true
            end
        end
    end
    return false
end

function AutoHide.closePrompt()
    local p = AutoHide.prompt
    if not p then return end
    AutoHide.prompt = nil
    tween(p.card, 0.25, { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 0, 186) })
    task.delay(0.3, function() if p.card.Parent then p.card:Destroy() end end)
end

function AutoHide.showPrompt(onYes, onNo)
    if AutoHide.prompt then return end
    local w = math.clamp(vp.X - 40, 240, 330)
    local card = create("CanvasGroup", {
        Name = "TeleportPrompt", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 206),
        Size = UDim2.fromOffset(w, 128), BackgroundColor3 = Theme.card, GroupTransparency = 1,
        ZIndex = 20, Parent = ScreenGui,
    }, { corner(12), stroke(Theme.stroke, 1, 0) })
    label({
        Text = "No entity was found within 1000 meters, do you want to teleport to current room?",
        TextSize = 12, Font = FONT_MED, TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
        TextYAlignment = Enum.TextYAlignment.Top,
        Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -28, 0, 40), Parent = card,
    })
    local function btn(text, bg, fg, right)
        return create("TextButton", {
            Text = text, TextSize = 14, Font = FONT_BOLD, TextColor3 = fg, AutoButtonColor = false,
            AnchorPoint = Vector2.new(right and 1 or 0, 0),
            Position = UDim2.new(right and 1 or 0, right and -14 or 14, 0, 66),
            Size = UDim2.new(0.5, -21, 0, 34), BackgroundColor3 = bg, BorderSizePixel = 0, Parent = card,
        }, { corner(9) })
    end
    local yes = btn("Yes", Theme.accent, WHITE, false)
    local nah = btn("Nah", Theme.cardHi, Theme.text, true)
    tapFx(yes, Theme.accent, Color3.fromRGB(110, 70, 210))
    tapFx(nah, Theme.cardHi, Theme.stroke)
    local track = create("Frame", {
        Position = UDim2.new(0, 14, 1, -10), Size = UDim2.new(1, -28, 0, 2), BackgroundColor3 = Theme.stroke,
        BackgroundTransparency = 0.4, BorderSizePixel = 0, Parent = card,
    }, { pill() })
    local bar = create("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.accent, BorderSizePixel = 0, Parent = track,
    }, { pill() })

    local p = { card = card }
    AutoHide.prompt = p
    tween(card, 0.4, { GroupTransparency = 0, Position = UDim2.new(0.5, 0, 0, 196) }, Enum.EasingStyle.Back)
    tween(bar, AutoHide.PROMPT_TIME, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)

    yes.Activated:Connect(function()
        if AutoHide.prompt ~= p then return end
        AutoHide.closePrompt()
        task.spawn(onYes)
    end)
    nah.Activated:Connect(function()
        if AutoHide.prompt == p then
            AutoHide.closePrompt()
            if onNo then onNo() end
        end
    end)
    task.delay(AutoHide.PROMPT_TIME, function()
        if AutoHide.prompt == p then
            AutoHide.closePrompt()
            if onNo then onNo() end
        end
    end)
end

function AutoHide.autoHideStep()
    if not AutoHide.on or IS_BLOCKED then
        AutoHide.clearSince, AutoHide.asked = nil, false
        AutoHide.closePrompt()
        return
    end
    local hrp = getHRP()
    if not hrp then return end
    local now = os.clock()
    AutoHide.refreshHideEntities(now)

    local hold = AutoHide.hold
    if hold then
        if now >= hold.untilT then
            AutoHide.hold = nil
        elseif (hrp.Position - hold.cf.Position).Magnitude > 20 then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            hrp.CFrame = hold.cf
        end
    end

    local threat = findThreatNear(hrp.Position, 0, true, now)
    if threat then
        AutoHide.clearSince, AutoHide.asked = nil, false
        AutoHide.closePrompt()
        local tr = AutoHide.track[threat]
        local offset, _, message, always = AutoHide.hideOffsetFor(threat, tr and tr.speed or 0)
        if not AutoHide.moved or not AutoHide.origin then
            AutoHide.origin = hrp.CFrame
        end

        local dir = AutoHide.side
        if always then
            AutoHide.handled[threat] = true
            local okPos, epos = pcall(entityPos, threat)
            if okPos and typeof(epos) == "Vector3" then
                local dx = hrp.Position.X - epos.X
                if math.abs(dx) > 1 then dir = dx > 0 and 1 or -1 end
            end
        end

        local cur = hrp.CFrame
        local newCF = CFrame.new(hrp.Position + Vector3.new(dir * offset, 0, 0)) * (cur - cur.Position)
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.CFrame = newCF
        AutoHide.hold = AutoHide.isLongRange(threat) and { cf = newCF, untilT = now + AutoHide.HOLD_TIME } or nil
        AutoHide.moved = true
        notify(esc(message), Theme.warn, 4)
        return
    end

    local near = AutoHide.anyThreatWithin(hrp.Position, AutoHide.CLEAR_RADIUS)
    if not near and AutoHide.moved and AutoHide.origin then
        near = AutoHide.anyThreatWithin(AutoHide.origin.Position, AutoHide.CLEAR_RADIUS)
    end
    if near then
        AutoHide.clearSince, AutoHide.asked = nil, false
        AutoHide.closePrompt()
    else
        AutoHide.clearSince = AutoHide.clearSince or now
        if not AutoHide.asked and not AutoHide.prompt and now - AutoHide.clearSince >= AutoHide.CLEAR_TIME then
            AutoHide.asked = true
            AutoHide.showPrompt(function()
                AutoHide.origin, AutoHide.moved, AutoHide.hold = nil, false, nil
                task.spawn(teleportToLastRoom)
            end, function()
                AutoHide.origin, AutoHide.moved, AutoHide.hold = nil, false, nil
            end)
        end
    end
end

bind(RunService.Heartbeat, function()
    local ok, err = pcall(AutoHide.autoHideStep)
    if not ok then warn("[RLD AutoHide] " .. tostring(err)) end
end)
end

local MODES = { "BRAZIL", "burbur", "fish", "hard", "insane", "lobotomy", "thecantloupe" }

local function getGamemodes()
    local a = Workspace:FindFirstChild("CurrentRoomsA")
    local r1 = a and a:FindFirstChild("1")
    local cp = r1 and r1:FindFirstChild("NewestCheckpoint")
    return cp and cp:FindFirstChild("gamemodes")
end

local function findMode(name)
    local gm = getGamemodes()
    if not gm then return nil end
    local exact = gm:FindFirstChild(name)
    if exact then return exact end
    local low = string.lower(name)
    for _, c in ipairs(gm:GetChildren()) do
        if string.lower(c.Name) == low then return c end
    end
    return nil
end

local confirmMode

do
local function modeText(inst)
    local t = inst:FindFirstChild("txt", true)
    if not t then return nil end
    local ok, s = pcall(function()
        if t:IsA("TextLabel") or t:IsA("TextBox") or t:IsA("TextButton") then return t.Text end
        local x = t:FindFirstChildWhichIsA("TextLabel", true) or t:FindFirstChildWhichIsA("TextBox", true)
        return x and x.Text or nil
    end)
    if ok and type(s) == "string" and s ~= "" then return s end
    return nil
end

local function modePivot(inst)
    if inst:IsA("Model") then return inst:GetPivot().Position end
    if inst:IsA("BasePart") then return inst.Position end
    local p = inst:FindFirstChildWhichIsA("BasePart", true)
    return p and p.Position or nil
end

local function activateMode(name)
    if IS_BLOCKED then
        notify("<b>Modes</b> are blocked for your account.", Theme.danger, 3)
        return
    end
    local inst = findMode(name)
    if not inst then
        notify("Mode <b>" .. esc(name) .. "</b> not found (is the checkpoint loaded?).", Theme.warn)
        return
    end
    local hrp = getHRP()
    local fired = 0
    local all = inst:GetDescendants()
    table.insert(all, 1, inst)
    for _, d in ipairs(all) do
        if d:IsA("ProximityPrompt") and fireproximityprompt then
            pcall(function()
                d.HoldDuration = 0
                d.RequiresLineOfSight = false
                fireproximityprompt(d)
            end)
            fired += 1
        elseif d:IsA("ClickDetector") and fireclickdetector then
            if pcall(fireclickdetector, d) then fired += 1 end
        elseif d:IsA("BasePart") and hrp and firetouchinterest and d:FindFirstChildOfClass("TouchInterest") then
            pcall(function()
                firetouchinterest(hrp, d, 0)
                firetouchinterest(hrp, d, 1)
            end)
            fired += 1
        end
    end
    if fired > 0 then
        notify("Mode <b>" .. esc(name) .. "</b> activated (" .. fired .. " trigger" .. (fired > 1 and "s" or "") .. ").", Theme.on)
        return
    end
    local pos = modePivot(inst)
    if hrp and pos then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
        notify("No trigger found in <b>" .. esc(name) .. "</b> — teleported next to it.", Theme.warn)
    else
        notify("Nothing to trigger in <b>" .. esc(name) .. "</b>.", Theme.warn)
    end
end

function confirmMode(name)
    if IS_BLOCKED then
        notify("<b>Modes</b> are blocked for your account.", Theme.danger, 3)
        return
    end
    local inst = findMode(name)
    local txt = inst and modeText(inst)
    Dialog.show({
        title = "Activate <b>" .. esc(name) .. "</b>",
        body = "Fires the mode's prompt / click / touch (or teleports next to it if there is none)."
            .. (txt and ('\nSign says: <b>' .. esc(txt) .. '</b>') or ""),
        bar = Theme.accent, confirmText = "Activate", confirmBg = Theme.accent, confirmFg = WHITE,
        onConfirm = function() activateMode(name) end,
    })
end

end

local Kill = { on = false, saved = setmetatable({}, { __mode = "k" }), count = 0 }

local setKillOff

do
local function findKillParts()
    local out = {}
    for _, f in ipairs(Workspace:GetChildren()) do
        if string.sub(f.Name, 1, 12) == "CurrentRooms" then
            for _, room in ipairs(f:GetChildren()) do
                local k = room:FindFirstChild("the part that kills")
                if k then table.insert(out, k) end
            end
        end
    end
    return out
end

local function applyKill(inst)
    local parts = {}
    if inst:IsA("BasePart") then table.insert(parts, inst) end
    for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("BasePart") then table.insert(parts, d) end
    end
    for _, p in ipairs(parts) do
        if Kill.saved[p] == nil then Kill.saved[p] = p.CanTouch end
        pcall(function() p.CanTouch = false end)
        local ti = p:FindFirstChildOfClass("TouchInterest")
        if ti then pcall(function() ti:Destroy() end) end
    end
end

function setKillOff(v)
    Kill.on = v
    if not v then
        for p, orig in pairs(Kill.saved) do
            pcall(function() p.CanTouch = orig end)
        end
        Kill.saved = setmetatable({}, { __mode = "k" })
    end
end

task.spawn(function()
    while ScreenGui.Parent do
        pcall(function()
            local list = findKillParts()
            Kill.count = #list
            if Kill.on then
                for _, k in ipairs(list) do applyKill(k) end
            end
        end)
        task.wait(0.25)
    end
end)

end

local setJumpBlock

do
local Jump = { on = false, saved = setmetatable({}, { __mode = "k" }), conn = nil }

local function jumpGui()
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    return pg and pg:FindFirstChild("Jumpscares")
end

local function jumpApply()
    local g = jumpGui()
    if not g then return end
    if g:IsA("ScreenGui") then
        if Jump.saved[g] == nil then Jump.saved[g] = g.Enabled end
        g.Enabled = false
    end
    for _, d in ipairs(g:GetDescendants()) do
        if d:IsA("GuiObject") then
            if Jump.saved[d] == nil then Jump.saved[d] = d.Visible end
            if d.Visible then d.Visible = false end
        elseif d:IsA("Sound") then
            if Jump.saved[d] == nil then Jump.saved[d] = d.Volume end
            d.Volume = 0
            if d.Playing then pcall(function() d:Stop() end) end
        end
    end
end

function setJumpBlock(v)
    Jump.on = v
    if Jump.conn then Jump.conn:Disconnect() Jump.conn = nil end
    if v then
        local acc = 0
        Jump.conn = bind(RunService.RenderStepped, function(dt)
            acc += dt
            if acc < 0.05 then return end
            acc = 0
            pcall(jumpApply)
        end)
        pcall(jumpApply)
    else
        for obj, orig in pairs(Jump.saved) do
            pcall(function()
                if obj:IsA("ScreenGui") then obj.Enabled = orig
                elseif obj:IsA("GuiObject") then obj.Visible = orig
                elseif obj:IsA("Sound") then obj.Volume = orig end
            end)
        end
        Jump.saved = setmetatable({}, { __mode = "k" })
    end
end

end

local Plush = { on = false, found = 0 }
do
local last = setmetatable({}, { __mode = "k" })

local function plushMatch(cd)
    local inst, depth = cd, 0
    while inst and inst ~= Workspace and depth < 6 do
        local low = string.lower(inst.Name)
        if low == "boundingbox" or string.find(low, "freddy", 1, true) then return true end
        inst, depth = inst.Parent, depth + 1
    end
    return false
end

task.spawn(function()
    while ScreenGui.Parent do
        if Plush.on and fireclickdetector then
            pcall(function()
                local found, n = 0, 0
                for _, d in ipairs(Workspace:GetDescendants()) do
                    n += 1
                    if n % 3000 == 0 then task.wait() end
                    if not Plush.on then break end
                    if d:IsA("ClickDetector") and plushMatch(d) then
                        found += 1
                        local t = last[d]
                        if not t or os.clock() - t > 2 then
                            last[d] = os.clock()
                            pcall(function() d.MaxActivationDistance = 1e6 end)
                            pcall(fireclickdetector, d)
                        end
                    end
                end
                Plush.found = found
            end)
        end
        task.wait(1)
    end
end)
end


local setPlayerESP, teleportToRandomPlayer

do
local PlayerESP = { on = false, items = {} }

local function pespRemove(plr)
    local it = PlayerESP.items[plr]
    if it then
        it.gui:Destroy()
        PlayerESP.items[plr] = nil
    end
end

local function pespAdd(plr, head)
    local gui = create("BillboardGui", {
        Name = "PlayerESP", Adornee = head, AlwaysOnTop = true, Size = UDim2.fromOffset(300, 22),
        StudsOffset = Vector3.new(0, 3, 0), ResetOnSpawn = false, Parent = ESPFolder,
    })
    local lbl = label({
        Text = "", TextSize = 14, Font = FONT_BOLD, TextStrokeTransparency = 0.25,
        TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), Parent = gui,
    })
    PlayerESP.items[plr] = { gui = gui, label = lbl, head = head }
end

function setPlayerESP(v)
    PlayerESP.on = v
    if not v then
        for plr in pairs(PlayerESP.items) do pespRemove(plr) end
    end
end

task.spawn(function()
    while ScreenGui.Parent do
        if PlayerESP.on then
            pcall(function()
                local myRoot = getHRP()
                local seen = {}
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer then
                        local char = plr.Character
                        local head = char and char:FindFirstChild("Head")
                        local hum = char and char:FindFirstChildOfClass("Humanoid")
                        if head and hum then
                            seen[plr] = true
                            local it = PlayerESP.items[plr]
                            if it and it.head ~= head then
                                pespRemove(plr)
                                it = nil
                            end
                            if not it then
                                pespAdd(plr, head)
                                it = PlayerESP.items[plr]
                            end
                            local root = char:FindFirstChild("HumanoidRootPart") or head
                            local dist = myRoot and math.floor((root.Position - myRoot.Position).Magnitude + 0.5) or 0
                            local hp = math.max(0, math.floor(hum.Health + 0.5))
                            local frac = hum.MaxHealth > 0 and math.clamp(hum.Health / hum.MaxHealth, 0, 1) or 1
                            it.label.Text = string.format("%s | %dm | %dhp", plr.DisplayName, dist, hp)
                            it.label.TextColor3 = Color3.fromHSV(frac * 0.33, 0.55, 1)
                        end
                    end
                end
                for plr in pairs(PlayerESP.items) do
                    if not seen[plr] then pespRemove(plr) end
                end
            end)
        end
        task.wait(0.1)
    end
end)

function teleportToRandomPlayer()
    local hrp = getHRP()
    if not hrp then
        notify("Character not loaded or currently dead.", Theme.warn)
        return
    end
    local options = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            if root then table.insert(options, { plr = plr, root = root }) end
        end
    end
    if #options == 0 then
        notify("No other players with a character to teleport to.", Theme.warn)
        return
    end
    local pick = options[math.random(1, #options)]
    local pos = pick.root.Position - pick.root.CFrame.LookVector * 4 + Vector3.new(0, 1, 0)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    local cur = hrp.CFrame
    hrp.CFrame = CFrame.new(pos) * (cur - cur.Position)
    notify(string.format("Teleported to <b>%s</b>.", esc(pick.plr.DisplayName)), Theme.on, 2.5)
end
end
local P = pages.Doors
sectionLabel(P, "Doors")
Blk.doors = makeToggle(P, "Auto-Open Doors", "Opens doors in room order", function(v)
    if v and IS_BLOCKED then
        Blk.doors.Set(false, true)
        notify("<b>Auto-Open Doors</b> is blocked for your account.", Theme.danger, 3)
        return
    end
    Auto.doors = v
    if v then
        if not fireproximityprompt then
            notify("Executor without <b>fireproximityprompt</b> - using fallback.", Theme.warn, 5)
        end
        notify("Auto-Open Doors <b>enabled</b>.", Theme.on, 2.5)
    end
end)
makeButton(P, "Teleport to current room", "Move to the room currently being opened", teleportToLastRoom)
local setDoorStat = makeStat(P, "Status")

P = pages.ESP
sectionLabel(P, "Entities")
makeToggle(P, "ESP Entities", "Name, bar and distance in the light color", setESP)
makeButton(P, "Spectate Entities", "Camera follows the entity; others muted", specOpen)
local setEspStat = makeStat(P, "Tracking")

sectionLabel(P, "Alerts")
makeToggle(P, "Alert Entities", "Notify when an entity spawns", setAlert)
makeToggle(P, "Alert Despawned Entities", "Notify when an entity is gone", function(v) DespawnAlertOn = v end)

sectionLabel(P, "Auto Hide")
Blk.hide = makeToggle(P, "Auto-Hide from entity", "Sidesteps lethal entities, G-159 on spawn", function(v)
    if v and IS_BLOCKED then
        Blk.hide.Set(false, true)
        notify("<b>Auto-Hide</b> is blocked for your account.", Theme.danger, 3)
        return
    end
    AutoHide.on = v
    if not v then AutoHide.origin, AutoHide.moved, AutoHide.hold = nil, false, nil end
end)
makeButton(P, "Switch hide side", "Choose left or right (never forward/back)", function()
    AutoHide.side = -AutoHide.side
    notify("Auto hide side: <b>" .. (AutoHide.side < 0 and "Left" or "Right") .. "</b>.", Theme.accent)
end)

P = pages.Tracker
local TRACKER_RANGE = 1000
local FALL_LIMIT = -50000

local function makeEntityBar(page)
    local row = baseRow(page, 186)
    row.ClipsDescendants = true
    local RAIL_Y, MAX_DROP, TOKEN = 66, 92, 34

    create("Frame", {
        Position = UDim2.new(0, 8, 0, 104), Size = UDim2.new(1, -16, 1, -112), BackgroundColor3 = Color3.fromRGB(7, 6, 12),
        BackgroundTransparency = 0.15, BorderSizePixel = 0, Parent = row,
    }, { corner(10) })
    for i = 0, 19 do
        create("Frame", {
            Position = UDim2.new(i / 20, 12 - i, 0, 104), Size = UDim2.fromOffset(10, 1),
            BackgroundColor3 = Theme.accent, BackgroundTransparency = 0.55, BorderSizePixel = 0, Parent = row,
        })
    end

    local lane = create("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(46, 0), Size = UDim2.new(1, -92, 1, 0), Parent = row,
    })
    create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -14, 0, RAIL_Y), Size = UDim2.new(1, 28, 0, 6),
        BackgroundColor3 = Theme.cardHi, BorderSizePixel = 0, Parent = lane,
    }, { pill() })
    for i = 0, 10 do
        create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(i / 10, 0, 0, RAIL_Y), Size = UDim2.fromOffset(2, 2),
            BackgroundColor3 = Theme.sub, BorderSizePixel = 0, Parent = lane,
        }, { pill() })
    end
    for _, side in ipairs({ { 0, -28, Theme.sub }, { 1, 28, Theme.accent2 } }) do
        local holder = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(side[1], side[2], 0, RAIL_Y),
            Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, Parent = lane,
        })
        makeIcon("door", holder, 18, side[3])
    end

    local pool = {}

    local function ensure(entity)
        local e = pool[entity]
        if e then return e end
        local holder = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(TOKEN, TOKEN), BackgroundTransparency = 1,
            ZIndex = 3, Parent = lane,
        })
        local scale = create("UIScale", { Scale = 0, Parent = holder })
        local face = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = holder })
        local dot = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(12, 12),
            BorderSizePixel = 0, Parent = face,
        }, { pill() })
        local img = create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Visible = false, Parent = face,
        })
        local name = label({
            Text = entity.Name, TextSize = 12, Font = FONT_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
            TextStrokeTransparency = 0.4, AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(#entity.Name * 7 + 10, 15),
            ZIndex = 4, Parent = lane,
        })
        e = {
            holder = holder, scale = scale, face = face, dot = dot, img = img, name = name,
            x = nil, fall = 0, hasImg = false, lastTry = 0, broke = false,
        }
        tween(scale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
        pool[entity] = e
        return e
    end

    local function breakRail(x, color)
        local flash = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(x, 0, 0, RAIL_Y), Size = UDim2.fromOffset(8, 8),
            BackgroundTransparency = 1, ZIndex = 2, Parent = lane,
        }, { pill() })
        local fs = stroke(color, 2, 0)
        fs.Parent = flash
        tween(flash, 0.45, { Size = UDim2.fromOffset(46, 46) })
        tween(fs, 0.45, { Transparency = 1 })
        task.delay(0.5, function() flash:Destroy() end)
        for _, s in ipairs({ { -18, 14, -50 }, { -7, 24, 35 }, { 8, 20, -25 }, { 19, 12, 55 } }) do
            local shard = create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(x, 0, 0, RAIL_Y), Size = UDim2.fromOffset(7, 3),
                BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = 2, Parent = lane,
            })
            tween(shard, 0.55, { Position = UDim2.new(x, s[1], 0, RAIL_Y + s[2]), Rotation = s[3], BackgroundTransparency = 1 })
            task.delay(0.6, function() shard:Destroy() end)
        end
    end

    local function setFade(e, fade)
        e.img.ImageTransparency = fade
        e.dot.BackgroundTransparency = fade
        e.name.TextTransparency = fade
        e.name.TextStrokeTransparency = 0.4 + 0.6 * fade
    end

    local function vanish(e)
        local fell = e.fall > 0.02
        local x = e.x or 0
        if fell then
            local y = RAIL_Y + MAX_DROP + 20
            tween(e.holder, 0.55, { Position = UDim2.new(x, 0, 0, y), Rotation = 220 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            tween(e.name, 0.55, { Position = UDim2.new(x, 0, 0, y - 20) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        end
        tween(e.scale, 0.55, { Scale = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(e.img, 0.5, { ImageTransparency = 1 })
        tween(e.dot, 0.5, { BackgroundTransparency = 1 })
        tween(e.name, 0.5, { TextTransparency = 1, TextStrokeTransparency = 1 })
        task.delay(0.6, function()
            e.name:Destroy()
            e.holder:Destroy()
        end)
    end

    local function update(entities, startPos, endPos, dt)
        local seen = {}
        if startPos and endPos then
            local axis = endPos - startPos
            local len2 = math.max(axis:Dot(axis), 1)
            local alpha = 1 - math.exp(-14 * dt)
            for _, entity in ipairs(entities) do
                local ok, pos = pcall(entityPos, entity)
                if entity.Parent and ok and pos.Y > FALL_LIMIT then
                    seen[entity] = true
                    local e = ensure(entity)
                    local f = math.clamp((pos - startPos):Dot(axis) / len2, 0, 1)
                    local drop = startPos.Y + (endPos.Y - startPos.Y) * f - pos.Y - 40
                    local fall = 0
                    if drop > 0 then
                        fall = math.clamp(math.log(1 + drop / 20) / math.log(1 - FALL_LIMIT / 20), 0, 1)
                    end
                    if not e.x then e.x, e.fall = f, fall end
                    e.x += (f - e.x) * alpha
                    e.fall += (fall - e.fall) * alpha

                    local color = entityColor(entity)
                    local bright = isDark(color) and WHITE or color
                    if e.fall > 0.04 and not e.broke then
                        e.broke = true
                        breakRail(e.x, bright)
                    elseif e.fall < 0.01 then
                        e.broke = false
                    end

                    local y = RAIL_Y + e.fall * MAX_DROP
                    e.holder.Position = UDim2.new(e.x, 0, 0, y)
                    e.holder.Rotation = e.broke and math.sin(e.fall * 14) * 28 or 0
                    e.name.Position = UDim2.new(e.x, 0, 0, y - TOKEN / 2 - 5)
                    if e.broke then e.scale.Scale = 1 - 0.45 * e.fall end
                    setFade(e, math.clamp((e.fall - 0.5) * 2, 0, 1))

                    e.dot.BackgroundColor3 = color
                    e.name.TextColor3 = color
                    e.name.TextStrokeColor3 = isDark(color) and WHITE or Color3.new(0, 0, 0)
                    if not e.hasImg and os.clock() - e.lastTry > 1 then
                        e.lastTry = os.clock()
                        local okI, src = pcall(findEntityImage, entity)
                        if okI and src then
                            e.img.Image = src.Image
                            e.img.ImageRectOffset = src.Offset
                            e.img.ImageRectSize = src.Size
                            e.hasImg = true
                        end
                    end
                    e.img.Visible = e.hasImg
                    e.dot.Visible = not e.hasImg
                end
            end
        end
        for entity, e in pairs(pool) do
            if not seen[entity] then
                pool[entity] = nil
                vanish(e)
            end
        end
    end

    return update, row
end

local updateTracker = makeEntityBar(P)
local Track = { startPos = nil, endPos = nil, list = {}, listT = 0 }
bind(RunService.RenderStepped, function(dt)
    if not win.Visible or not pages.Tracker.Visible then return end
    if os.clock() - Track.listT > 0.15 then
        Track.listT = os.clock()
        local list = {}
        for _, entity in ipairs(getEntities()) do
            if isThreatEntity(entity) then table.insert(list, entity) end
        end
        Track.list = list
    end
    local startPos, endPos, hrp = Track.startPos, Track.endPos, getHRP()
    if hrp then
        startPos = startPos or hrp.Position
        if not endPos or (endPos - startPos).Magnitude < 20 then
            endPos = startPos + hrp.CFrame.LookVector * Vector3.new(1, 0, 1) * 500
        end
    end
    updateTracker(Track.list, startPos, endPos, dt)
end)

local setItemESP

do
local KINDS = {
    battery = { label = "Battery", text = "Battery", fill = Color3.fromRGB(255, 145, 30), outline = Color3.fromRGB(255, 145, 30), color = Color3.fromRGB(255, 145, 30), edge = Color3.new(0, 0, 0) },
    medicine = { label = "Medicine", text = '<font color="#FFFFFF">Medi</font><font color="#FF3C46">cine</font>', fill = Color3.fromRGB(255, 45, 55), outline = WHITE, color = WHITE, edge = Color3.fromRGB(90, 0, 0) },
    bandage = { label = "Bandage", text = "Bandage", fill = WHITE, outline = WHITE, color = WHITE, edge = Color3.new(0, 0, 0) },
}
local MAX_HIGHLIGHTS = 18
local ESP = { on = false, items = {} }

local function kindOf(name)
    local n = string.lower(name)
    if string.find(n, "bandage", 1, true) then return KINDS.bandage end
    if string.find(n, "batter", 1, true) then return KINDS.battery end
    if string.find(n, "med", 1, true) then return KINDS.medicine end
    return nil
end

local function partOf(inst)
    if inst:IsA("BasePart") then return inst end
    return inst:FindFirstChildWhichIsA("BasePart", true)
end

local function collect(container, out)
    for _, child in ipairs(container:GetChildren()) do
        local kind = kindOf(child.Name)
        local part = kind and partOf(child)
        if part then
            out[child] = { kind = kind, part = part }
        else
            collect(child, out)
        end
    end
end

local function scan()
    local out = {}
    for _, section in ipairs(getSections()) do
        for _, room in ipairs(section.folder:GetChildren()) do
            local box = room:FindFirstChild("BatteriesMedAndBandage")
            if box then collect(box, out) end
        end
    end
    return out
end

local function remove(inst)
    local item = ESP.items[inst]
    if not item then return end
    item.gui:Destroy()
    if item.hl then item.hl:Destroy() end
    ESP.items[inst] = nil
end

local function add(inst, found)
    local kind = found.kind
    local gui = create("BillboardGui", {
        Name = "ItemESP", Adornee = found.part, AlwaysOnTop = true, Size = UDim2.fromOffset(130, 32),
        StudsOffset = Vector3.new(0, 1.4, 0), ResetOnSpawn = false, Parent = ESPFolder,
    })
    local function line(y, size, font, text, color)
        return label({
            Text = text, RichText = true, TextSize = size, Font = font, TextColor3 = color,
            TextStrokeColor3 = kind.edge, TextStrokeTransparency = 0.2,
            TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, y),
            Size = UDim2.new(1, 0, 0, size + 2), Parent = gui,
        })
    end
    line(0, 13, FONT_BOLD, kind.text, kind.color)
    ESP.items[inst] = { gui = gui, dist = line(16, 11, FONT_MED, "0m", kind.color), part = found.part, kind = kind }
end

local function update()
    local found = scan()
    for inst, item in pairs(ESP.items) do
        if not found[inst] or found[inst].part ~= item.part then remove(inst) end
    end
    for inst, data in pairs(found) do
        if not ESP.items[inst] then add(inst, data) end
    end

    local root = getHRP()
    local list = {}
    for inst, item in pairs(ESP.items) do
        local d = root and (item.part.Position - root.Position).Magnitude or 0
        item.dist.Text = math.floor(d + 0.5) .. "m"
        table.insert(list, { inst = inst, item = item, d = d })
    end
    table.sort(list, function(a, b) return a.d < b.d end)
    for i, entry in ipairs(list) do
        local item = entry.item
        if i <= MAX_HIGHLIGHTS and not item.hl then
            item.hl = create("Highlight", {
                Adornee = entry.inst, FillColor = item.kind.fill, OutlineColor = item.kind.outline,
                FillTransparency = 0.5, OutlineTransparency = 0,
                DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Parent = ESPFolder,
            })
        elseif i > MAX_HIGHLIGHTS and item.hl then
            item.hl:Destroy()
            item.hl = nil
        end
    end
end

function setItemESP(v)
    ESP.on = v
    if v then
        pcall(update)
    else
        for inst in pairs(ESP.items) do remove(inst) end
    end
end

task.spawn(function()
    while ScreenGui.Parent do
        if ESP.on then
            local ok, err = pcall(update)
            if not ok then warn("[RLD item ESP] " .. tostring(err)) end
        end
        task.wait(0.5)
    end
end)
end

P = pages.Items
sectionLabel(P, "ESP")
makeToggle(P, "ESP Battery/Medicine/Bandage", "Shows them through walls in every section", setItemESP)

local function posText(v)
    return string.format("%.1f, %.1f, %.1f", v.X, v.Y, v.Z)
end
sectionLabel(P, "Teleports")
makeButton(P,
    colored("Teleport to Medicine", IC.white),
    posText(ITEM_POS.medicine),
    function() teleportToPos(ITEM_POS.medicine, "Medicine") end,
    false, true)
makeButton(P,
    colored("Teleport to ", IC.white) .. colored("Blacklight", IC.blacklight) .. colored(" Dispenser", IC.white),
    posText(ITEM_POS.blacklight),
    function()
        itemWarning(
            colored("Blacklight", IC.blacklight, false, true) .. colored(" Dispenser", IC.white, false, true),
            "Section B", IC.sectionB, true, IC.blacklight,
            ITEM_POS.blacklight, "Blacklight Dispenser")
    end,
    false, true)
makeButton(P,
    colored("Teleport to ", IC.white) .. colored("Powerful Flashlight", IC.powerful),
    posText(ITEM_POS.powerful),
    function()
        itemWarning(
            colored("Powerful Flashlight", IC.powerful, false, true),
            "Section G", IC.sectionG, false, IC.powerful,
            ITEM_POS.powerful, "Powerful Flashlight")
    end,
    false, true)
makeButton(P,
    colored("Teleport to ", IC.white) .. colored("Delux Flashlight", IC.delux, true),
    posText(ITEM_POS.delux),
    function() teleportToPos(ITEM_POS.delux, "Delux Flashlight") end,
    false, true)

sectionLabel(P, "Auto")
makeToggle(P, "Auto Pick Freddies Plush", "ClickDetectors: Freddy / BOUNDINGBOX", function(v)
    Plush.on = v
    if v and not fireclickdetector then
        notify("Executor without <b>fireclickdetector</b>.", Theme.warn, 4)
    elseif v then
        notify("Auto Pick Freddies Plush <b>enabled</b>.", Theme.on, 2.5)
    end
end)

P = pages.Player
sectionLabel(P, "Movement")
makeInput(P, "Change Speed", "Number (empty = reset)", applySpeed)
makeToggle(P, "Noclip", "Walk through walls", setNoclip)
makeToggle(P, "Anti-Void", "Invisible floor if you fall", setAntiVoid)

sectionLabel(P, "Players")
makeToggle(P, "Enable ESP Players", "Name | distance | health", setPlayerESP)
makeButton(P, "Teleport to Random Player", "Teleports next to a random player", teleportToRandomPlayer)

sectionLabel(P, "World")
makeToggle(P, "Fullbright", "Bright map, no fog", setFullbright)
makeButton(P, "Delete Shaker", "Deletes the screen shake scripts", showShakerDialog, true)

sectionLabel(P, "Hazards")
makeToggle(P, "Disable kill part", "\"the part that kills\" (client-side)", setKillOff)
local setKillStat = makeStat(P, "Kill parts found")
makeToggle(P, "Block Jumpscares", "Hides PlayerGui.Jumpscares + sounds", setJumpBlock)

P = pages.Modes
sectionLabel(P, "Checkpoint gamemodes")
local setModesStatus = makeStatus(P, "Gamemodes folder")
local MODE_LABELS = {
    BRAZIL = "Brazil",
    burbur = "Burbur",
    fish = "Fish",
    hard = "Hard",
    insane = "Insane",
    lobotomy = "Lobotomy",
    thecantloupe = "The Cantaloupe",
}
for _, m in ipairs(MODES) do
    makeButton(P, "Activate " .. (MODE_LABELS[m] or m), "Checkpoint game mode", function() confirmMode(m) end)
end
makeParagraph(P, "Entities <b>1-A</b>, <b>1-B</b> and <b>1-G</b> are ignored by alerts, auto-hide, tracker and spectate.", 54)

local Chat = {
    DB = "https://rld-chat-8b60b-default-rtdb.firebaseio.com/",
    HOST = OWNER_NAME,
    LIMIT = 5,
    BAD_WORDS = { "porra", "caralho", "puta", "fdp", "merda", "fuck", "shit", "bitch" },
    running = false, msgs = {}, order = {}, dbIds = {}, users = {},
    seen = {}, deleted = {}, fresh = {}, floor = nil, allowAdmin = false,
    activeUntil = 0, errShown = false, loaded = false,
    MAX_STRIKES = 20,
    SPAM_GAP = 1,
    KICK_MSG = "You have been kicked from this script, try not to swear again.",
    strikes = 0, spam = 0, lastAttempt = 0,
}
Chat.isHost = (LocalPlayer.Name == Chat.HOST)
Chat.http = (syn and syn.request) or http_request or request
    or (http and http.request) or (fluxus and fluxus.request)

do
local HttpService = game:GetService("HttpService")

local chatWin = create("Frame", {
    Name = "ChatWindow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(360, 300), BackgroundColor3 = Theme.bg, BorderSizePixel = 0, Active = true,
    Visible = false, ZIndex = 10, Parent = ScreenGui,
}, { corner(18), stroke(Theme.stroke, 1.2, 0) })
local chatScale = create("UIScale", { Scale = fitScale(), Parent = chatWin })
if Workspace.CurrentCamera then
    bind(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function() chatScale.Scale = fitScale() end)
end

local chatTop = create("Frame", {
    BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), Active = true, Parent = chatWin,
})
do
    local holder = create("Frame", {
        Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, Parent = chatTop,
    })
    makeIcon("chat", holder, 18, Theme.accent2)
end
label({
    Text = "Chat", Font = FONT_TITLE, TextSize = 15, Position = UDim2.fromOffset(38, 0),
    Size = UDim2.new(0, 70, 1, 0), Parent = chatTop,
})
local chatClose = create("TextButton", {
    Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
    Size = UDim2.fromOffset(28, 24), BackgroundColor3 = Theme.card, BorderSizePixel = 0, Parent = chatTop,
}, { corner(8) })
makeIcon("close", chatClose, 11, Theme.sub)
chatClose.Activated:Connect(function() chatWin.Visible = false end)

local statusLbl = label({
    Text = "...", TextSize = 11, Font = FONT_MONO, TextColor3 = Theme.sub, TextTruncate = Enum.TextTruncate.AtEnd,
    Position = UDim2.fromOffset(12, 36), Size = UDim2.new(1, -24, 0, 16), Parent = chatWin,
})
local function setChatUsers(text, tone)
    statusLbl.Text = text
    if tone then statusLbl.TextColor3 = tone end
end

local chatScroll = create("ScrollingFrame", {
    Position = UDim2.fromOffset(10, 58), Size = UDim2.new(1, -20, 1, -108), BackgroundTransparency = 1,
    BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.accent,
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = chatWin,
}, {
    create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
    create("UIPadding", { PaddingRight = UDim.new(0, 6) }),
})

local chatBox = create("TextBox", {
    Text = "", PlaceholderText = "Message...", PlaceholderColor3 = Theme.sub, TextColor3 = Theme.text,
    TextSize = 13, Font = FONT_MED, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.new(0, 10, 1, -42), Size = UDim2.new(1, -84, 0, 32), BackgroundColor3 = Theme.cardHi,
    BorderSizePixel = 0, Parent = chatWin,
}, { corner(8), create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }) })
local sendBtn = create("TextButton", {
    Text = "Send", TextSize = 13, Font = FONT_BOLD, TextColor3 = Theme.accentText,
    AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 1, -42), Size = UDim2.fromOffset(56, 32),
    BackgroundColor3 = Theme.accent, AutoButtonColor = false, BorderSizePixel = 0, Parent = chatWin,
}, { corner(8) })

do
    local dragging, dragStart, startPos
    bind(chatTop.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, i.Position, chatWin.Position
        end
    end)
    bind(UserInputService.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            chatWin.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    bind(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end

local chatToggle = topButton("Chat", 2, "chat")
chatToggle.Activated:Connect(function() chatWin.Visible = not chatWin.Visible end)

Chat.hideRoblox = true
function Chat.restoreRoblox()
    Chat.hideRoblox = false
    pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true) end)
end
task.spawn(function()
    while ScreenGui.Parent and Chat.hideRoblox do
        pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false) end)
        task.wait(0.5)
    end
end)

if Chat.isHost then
    local delAll = create("TextButton", {
        Text = "Delete all messages", TextSize = 11, Font = FONT_BOLD, TextColor3 = WHITE,
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -42, 0.5, 0), Size = UDim2.fromOffset(130, 24),
        BackgroundColor3 = Theme.danger, AutoButtonColor = false, BorderSizePixel = 0, Parent = chatTop,
    }, { corner(8) })
    delAll.Activated:Connect(function()
        Dialog.show({
            title = "Delete all messages", body = "Removes every message of this server's chat, for everyone.",
            bar = Theme.danger, confirmText = "Delete", confirmBg = Theme.danger, confirmFg = WHITE,
            onConfirm = function() Chat.clearAll() end,
        })
    end)
end

do
    local jid = (game.JobId ~= "" and game.JobId) or tostring(game.PlaceId)
    Chat.base = Chat.DB .. "chat/" .. (string.gsub(jid, "[^%w]", ""))
end

local function scrollDown()
    task.defer(function()
        task.wait()
        chatScroll.CanvasPosition = Vector2.new(0, chatScroll.AbsoluteCanvasSize.Y)
    end)
end

function Chat.isBad(text)
    local low = string.lower(tostring(text or ""))
    for _, w in ipairs(Chat.BAD_WORDS) do
        if string.find(low, w, 1, true) then return true end
    end
    return false
end

Chat.bubbles = {}
function Chat.bubble(plr, text)
    local char = plr and plr.Character
    local head = char and char:FindFirstChild("Head")
    if not head then return end
    local old = Chat.bubbles[plr]
    if old then pcall(function() old:Destroy() end) end

    text = tostring(text)
    local ok, size = pcall(function()
        return TextService:GetTextSize(text, 14, FONT_MED, Vector2.new(200, 1000))
    end)
    local w = ok and math.clamp(size.X, 24, 200) or 160
    local h = ok and size.Y or 18

    local gui = create("BillboardGui", {
        Name = "ScriptBubble", Adornee = head, AlwaysOnTop = true,
        Size = UDim2.fromOffset(w + 22, h + 14), StudsOffset = Vector3.new(0, 4.4, 0),
        MaxDistance = 150, ResetOnSpawn = false, Parent = ESPFolder,
    })
    local frame = create("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.08,
        BorderSizePixel = 0, Parent = gui,
    }, { corner(10) })
    local lbl = label({
        Text = text, TextSize = 14, Font = FONT_MED, TextColor3 = Color3.fromRGB(25, 25, 30),
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center,
        Size = UDim2.new(1, -12, 1, -8), Position = UDim2.fromOffset(6, 4), Parent = frame,
    })
    Chat.bubbles[plr] = gui

    task.delay(math.clamp(3 + #text / 12, 4, 10), function()
        if Chat.bubbles[plr] == gui then Chat.bubbles[plr] = nil end
        if not gui.Parent then return end
        tween(frame, 0.3, { BackgroundTransparency = 1 })
        tween(lbl, 0.3, { TextTransparency = 1 })
        task.delay(0.35, function() if gui.Parent then gui:Destroy() end end)
    end)
end

function Chat.req(method, path, body, query)
    if not Chat.http then return nil, 0 end
    local ok, res = pcall(Chat.http, {
        Url = Chat.base .. path .. ".json" .. (query or ""),
        Method = method,
        Headers = { ["Content-Type"] = "application/json" },
        Body = body ~= nil and HttpService:JSONEncode(body) or nil,
    })
    if not ok or type(res) ~= "table" then return nil, 0 end
    local data
    if type(res.Body) == "string" and res.Body ~= "" then
        local ok2, d = pcall(function() return HttpService:JSONDecode(res.Body) end)
        if ok2 then data = d end
    end
    return data, tonumber(res.StatusCode) or 0
end

function Chat.removeMessage(id)
    local m = Chat.msgs[id]
    Chat.dbIds[id] = nil
    Chat.fresh[id] = nil
    if not m then return end
    Chat.msgs[id] = nil
    local i = table.find(Chat.order, id)
    if i then table.remove(Chat.order, i) end
    if m.frame.Parent then m.frame:Destroy() end
end

function Chat.deleteRemote(id)
    Chat.deleted[id] = true
    Chat.removeMessage(id)
    task.spawn(function()
        local _, status = Chat.req("DELETE", "/messages/" .. id)
        if status ~= 200 then
            Chat.deleted[id] = nil
            notify("Failed to delete (" .. tostring(status) .. ").", Theme.danger, 3)
        end
    end)
end

function Chat.clearAll()
    local _, status = Chat.req("DELETE", "/messages")
    if status ~= 200 then
        notify("Failed to delete (" .. tostring(status) .. ").", Theme.danger, 3)
        return
    end
    for id in pairs(Chat.seen) do Chat.deleted[id] = true end
    for _, id in ipairs(table.clone(Chat.order)) do Chat.removeMessage(id) end
    notify("All messages deleted.", Theme.on, 2.5)
end

function Chat.addRow(id, richText, deletable)
    local frame = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        Parent = chatScroll,
    })
    label({
        Text = richText, RichText = true, TextSize = 12, TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        Size = UDim2.new(1, deletable and -28 or 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = frame,
    })
    if deletable then
        local del = create("TextButton", {
            Text = "", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(22, 20),
            BackgroundColor3 = Theme.cardHi, AutoButtonColor = false, BorderSizePixel = 0, Parent = frame,
        }, { corner(6) })
        makeIcon("close", del, 10, Theme.danger)
        del.Activated:Connect(function() Chat.deleteRemote(id) end)
    end
    Chat.msgs[id] = { frame = frame }
    table.insert(Chat.order, id)

    table.sort(Chat.order)
    while #Chat.order > Chat.LIMIT do
        local old = Chat.order[1]
        if not Chat.floor or old > Chat.floor then Chat.floor = old end
        Chat.deleted[old] = true
        Chat.removeMessage(old)
    end
    for i, key in ipairs(Chat.order) do Chat.msgs[key].frame.LayoutOrder = i end
    scrollDown()
end

function Chat.upsert(id, rec)
    if Chat.msgs[id] or Chat.deleted[id] or type(rec) ~= "table" then return false end
    if Chat.floor and id < Chat.floor then return false end
    local text = tostring(rec.m or "")
    local uid = tonumber(rec.i)
    if text == "" or not uid then return false end

    if Chat.isBad(text) then
        if Chat.isHost then Chat.deleteRemote(id) end
        return false
    end

    local plr = Players:GetPlayerByUserId(uid)
    local name = plr and plr.DisplayName or tostring(rec.d or rec.u or "?")

    local own = uid == LocalPlayer.UserId
    local isOwner = plr ~= nil and plr.Name == Chat.HOST
    local tag = isOwner and '<b>👑 <font color="#FF4D4D">O</font><font color="#FFD93D">w</font><font color="#4DDB6E">n</font><font color="#4DA6FF">e</font><font color="#B26BFF">r</font></b>  ' or '<font color="#9EA3B8">👤 Member</font>  '
    local who = "<b>" .. esc(name) .. "</b>"
    if isOwner then who = '<font color="#BFFF00">' .. who .. "</font>" end

    local isNew = not Chat.seen[id]
    Chat.seen[id] = true
    Chat.dbIds[id] = true
    Chat.addRow(id, tag .. who .. ": " .. esc(text), own or Chat.isHost)

    if Chat.loaded and isNew and Chat.msgs[id] then
        notify("New message!", Theme.accent2, 2.5, nil, true)
        if plr then pcall(Chat.bubble, plr, text) end
    end
    return isNew
end

function Chat.fail(status)
    if status == 401 or status == 403 then
        setChatUsers("Firebase: access denied (check rules)", Theme.danger)
    else
        setChatUsers("Connection problem (" .. tostring(status) .. ")", Theme.warn)
    end
end

function Chat.poll()
    local data, status = Chat.req("GET", "/messages", nil, '?orderBy=%22%24key%22&limitToLast=' .. Chat.LIMIT)
    if status ~= 200 then Chat.fail(status) return false end
    local keys, set = {}, {}
    if type(data) == "table" then
        for k in pairs(data) do table.insert(keys, k) end
        table.sort(keys)
    end
    if not Chat.loaded and #keys >= Chat.LIMIT then Chat.floor = keys[1] end
    for _, k in ipairs(keys) do
        set[k] = true
        if Chat.upsert(k, data[k]) then Chat.activeUntil = os.clock() + 30 end
    end
    local minKey = keys[1]
    for id in pairs(Chat.dbIds) do
        local justSent = Chat.fresh[id] and os.clock() - Chat.fresh[id] < 5
        if not set[id] and not justSent and (not minKey or id >= minKey) then Chat.removeMessage(id) end
    end
    Chat.loaded = true
    return true
end

function Chat.presence()
    Chat.req("PUT", "/users/" .. LocalPlayer.UserId, { n = LocalPlayer.Name, t = os.time(), a = Chat.allowAdmin })
    local data, status = Chat.req("GET", "/users")
    if status ~= 200 then return end
    local now, names, n, users = os.time(), {}, 0, {}
    if type(data) == "table" then
        for uid, info in pairs(data) do
            if type(info) == "table" and now - (tonumber(info.t) or 0) <= 90 then
                local plr = Players:GetPlayerByUserId(tonumber(uid) or 0)
                if plr then
                    n += 1
                    table.insert(names, plr.DisplayName)
                    if plr ~= LocalPlayer then table.insert(users, { plr = plr, allow = info.a == true }) end
                end
            end
        end
    end
    table.sort(names)
    table.sort(users, function(a, b) return a.plr.DisplayName < b.plr.DisplayName end)
    Chat.users = users
    if Chat.onUsers then pcall(Chat.onUsers) end
    if n == 0 then n, names = 1, { LocalPlayer.DisplayName } end
    local shown = {}
    for i = 1, math.min(#names, 5) do shown[i] = names[i] end
    setChatUsers(string.format("%d online · %s%s", n, table.concat(shown, ", "), #names > 5 and "..." or ""),
        n > 1 and Theme.on or Theme.warn)
end

function Chat.kickSelf()
    Chat.running = false
    pcall(function() LocalPlayer:Kick(Chat.KICK_MSG) end)
end

function Chat.send(text)
    text = string.gsub(tostring(text or ""), "^%s+", "")
    text = string.gsub(text, "%s+$", "")
    if text == "" then return end

    local now = os.clock()
    local gap = now - Chat.lastAttempt
    Chat.lastAttempt = now
    if gap < Chat.SPAM_GAP then
        Chat.spam += 1
        if Chat.spam >= Chat.MAX_STRIKES then Chat.kickSelf() return end
        notify(string.format("Slow down (%d/%d).", Chat.spam, Chat.MAX_STRIKES), Theme.warn, 2)
        return
    end
    Chat.spam = 0

    local cut = utf8.offset(text, 201)
    if cut then text = string.sub(text, 1, cut - 1) end

    if Chat.isBad(text) then
        Chat.strikes += 1
        if Chat.strikes >= Chat.MAX_STRIKES then Chat.kickSelf() return end
        notify(string.format("Message blocked (bad word) %d/%d.", Chat.strikes, Chat.MAX_STRIKES), Theme.warn, 2.5)
        return
    end
    if not Chat.http then
        notify("Executor without <b>request</b>.", Theme.danger, 3)
        return
    end
    chatBox.Text = ""
    Chat.activeUntil = os.clock() + 30
    task.spawn(function()
        local rec = { u = LocalPlayer.Name, i = LocalPlayer.UserId, d = LocalPlayer.DisplayName, m = text, t = os.time() }
        local data, status = Chat.req("POST", "/messages", rec)
        if status == 200 and type(data) == "table" and data.name then
            Chat.fresh[data.name] = os.clock()
            Chat.upsert(data.name, rec)
        else
            chatBox.Text = text
            notify("Failed to send (" .. tostring(status) .. ").", Theme.danger, 3)
        end
    end)
end
chatBox.FocusLost:Connect(function(enter) if enter then Chat.send(chatBox.Text) end end)
sendBtn.Activated:Connect(function() Chat.send(chatBox.Text) end)

function Chat.start()
    if not Chat.http then
        setChatUsers("Executor without HTTP request", Theme.danger)
        notify("Chat needs an executor with <b>request</b> / <b>http_request</b>.", Theme.danger, 5)
        return
    end
    Chat.running = true
    setChatUsers("Connecting...", Theme.warn)
    bind(Players.PlayerRemoving, function(p)
        if p == LocalPlayer then return end
        task.spawn(Chat.req, "DELETE", "/users/" .. p.UserId)
    end)
    task.spawn(function()
        local lastPresence = 0
        while ScreenGui.Parent and Chat.running do
            pcall(Chat.poll)
            if os.clock() - lastPresence >= 4 then
                lastPresence = os.clock()
                pcall(Chat.presence)
            end
            task.wait(os.clock() < Chat.activeUntil and 1.5 or 3)
        end
    end)
end

function Chat.stop()
    if not Chat.running then return end
    Chat.running = false
    task.spawn(Chat.req, "DELETE", "/users/" .. LocalPlayer.UserId)
end

Chat.start()
end

--==========================================================================
-- BLOCO 1 — Entidade Full Price (client-side, so quem usa o script ve)
--==========================================================================
;(function()
local SoundService = game:GetService("SoundService")

local FP = { active = false, state = nil, handled = {} }
Chat.FullPrice = FP

local CFG = {
    IMAGE_URL    = "https://raw.githubusercontent.com/thanzinvx-star/nixonrld/refs/heads/main/images.jpeg",
    SPAWN_URL    = "https://github.com/thanzinvx-star/nixonrld/raw/refs/heads/main/fullPRICEEntity.mp3",
    AMBIENCE_URL = "https://github.com/thanzinvx-star/nixonrld/raw/refs/heads/main/fullPriceAmbience.mp3",
    BLUE            = Color3.fromRGB(60, 150, 255),
    WAIT_TIME       = 4,      -- segundos parado no spawn
    SPEED           = 90,     -- studs por segundo
    CYCLES          = 16,     -- quantas vezes vai ate a sala atual e volta
    SPAWN_VOLUME    = 5,
    AMBIENCE_VOLUME = 3.5,
    KILL_RADIUS     = 14,     -- distancia para "acertar" o jogador
    KILL_BELOW      = 0.5,    -- so mata abaixo de 50% de vida
    SPRITE_STUDS    = 10,     -- tamanho da imagem
    RING_EVERY      = 0.12,   -- intervalo entre os rings azuis
}

-- ---------------------------------------------------------------- assets
local assets = { image = nil, spawn = nil, ambience = nil, done = false }

local function isImage(d)
    return (string.byte(d, 1) == 255 and string.byte(d, 2) == 216) or string.sub(d, 2, 4) == "PNG"
end
local function isMp3(d)
    return #d > 1000 and (string.sub(d, 1, 3) == "ID3" or string.byte(d, 1) == 255)
end

local function fetchAsset(url, file, valid)
    local toAsset = getcustomasset or getsynasset
    if not (toAsset and writefile) then return nil end
    local ok = pcall(function()
        if not (isfile and isfile(file)) then
            local data = game:HttpGet(url)
            assert(type(data) == "string" and valid(data), "invalid file")
            writefile(file, data)
        end
    end)
    if not ok then return nil end
    local ok2, asset = pcall(toAsset, file)
    return ok2 and asset or nil
end

task.spawn(function()
    assets.image    = fetchAsset(CFG.IMAGE_URL, "rld_fullprice.jpg", isImage)
    assets.spawn    = fetchAsset(CFG.SPAWN_URL, "rld_fullprice_spawn.mp3", isMp3)
    assets.ambience = fetchAsset(CFG.AMBIENCE_URL, "rld_fullprice_ambience.mp3", isMp3)
    assets.done = true
    if not (assets.image and assets.spawn and assets.ambience) then
        warn("[RLD] Full Price could not load every asset")
    end
end)

local function makeSound(name, id, volume, looped)
    if not id then return nil end
    return create("Sound", { Name = name, SoundId = id, Volume = volume, Looped = looped, Parent = SoundService })
end

local folder
local function getFolder()
    if not folder or not folder.Parent then
        folder = create("Folder", { Name = "RLD_CustomEntities", Parent = Workspace })
    end
    return folder
end

local function getBackPosition()
    local things = Workspace:FindFirstChild("Things")
    local back = things and things:FindFirstChild("back")
    if not back then return nil end
    if back:IsA("BasePart") then return back.Position end
    if back:IsA("Model") then return back:GetPivot().Position end
    if back:IsA("Attachment") then return back.WorldPosition end
    local part = back:FindFirstChildWhichIsA("BasePart", true)
    return part and part.Position or nil
end

-- back -> porta de cada sala ate a sala atual
local function buildPath(backPos)
    local pts = { backPos }
    local pending = getPendingRoom()
    local limit = pending and pending.num
    for _, r in ipairs(getActiveChain()) do
        if not limit or r.num <= limit then
            local door = findDoor(r.inst)
            local cf = door and doorFrame(door)
            if cf then table.insert(pts, cf.Position) end
        end
    end
    if #pts < 2 then
        local hrp = getHRP()
        if hrp then table.insert(pts, hrp.Position) end
    end
    return pts
end

-- ---------------------------------------------------------------- kill
local function killCheck(state)
    -- so mata quem liberou "Allow Owner commands" (e o proprio Owner)
    if not (IS_OWNER or Chat.allowAdmin) then return end
    local hrp, hum = getHRP(), getHum()
    if not hrp or not hum or hum.Health <= 0 then return end
    if (hrp.Position - state.pos).Magnitude > CFG.KILL_RADIUS then return end
    if hum.MaxHealth > 0 and hum.Health / hum.MaxHealth < CFG.KILL_BELOW then
        hum.Health = 0
        notify("<b>Full Price</b> got you.", Theme.danger, 3)
    end
end

-- ---------------------------------------------------------------- rings
local function spawnRing(pos, dir)
    local up = math.abs(dir.Y) > 0.99 and Vector3.new(1, 0, 0) or Vector3.new(0, 1, 0)
    local ring = create("Part", {
        Name = "Ring", Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false,
        Transparency = 1, Size = Vector3.new(3, 3, 0.2), CFrame = CFrame.lookAt(pos, pos + dir, up),
        Parent = getFolder(),
    })
    local strokes = {}
    for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
        local gui = create("SurfaceGui", {
            Face = face, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(256, 256),
            LightInfluence = 0, Brightness = 2, AlwaysOnTop = false, Parent = ring,
        })
        local frame = create("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = gui,
        }, { pill() })
        table.insert(strokes, create("UIStroke", {
            Color = CFG.BLUE, Thickness = 14, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = frame,
        }))
    end
    tween(ring, 0.8, { Size = Vector3.new(28, 28, 0.2) })
    for _, s in ipairs(strokes) do tween(s, 0.8, { Transparency = 1 }) end
    task.delay(0.85, function() ring:Destroy() end)
end

-- ---------------------------------------------------------------- movement
local function update(state, dt, moving)
    if not state.alive then return end
    state.root.CFrame = CFrame.new(state.pos)
    state.trail.Enabled = moving
    if moving then
        state.ringT += dt
        if state.ringT >= CFG.RING_EVERY then
            state.ringT = 0
            spawnRing(state.pos, state.dir)
        end
    end
    killCheck(state)
end

local function moveTo(state, target)
    while state.alive do
        local dt = RunService.Heartbeat:Wait()
        local delta = target - state.pos
        local dist = delta.Magnitude
        if dist > 0.001 then state.dir = delta / dist end
        local stepLen = CFG.SPEED * dt
        if dist <= stepLen then
            state.pos = target
            update(state, dt, true)
            return true
        end
        state.pos += state.dir * stepLen
        update(state, dt, true)
    end
    return false
end

-- ---------------------------------------------------------------- main
function FP.run()
    local t0 = os.clock()
    while not assets.done and os.clock() - t0 < 15 do task.wait(0.1) end

    local backPos = getBackPosition()
    if not backPos then
        local first = getFirstRoom()
        local cf = first and doorFrame(first.door)
        if cf then
            backPos = cf.Position
            notify("<b>Workspace.Things.back</b> not found - using the first door.", Theme.warn, 4)
        else
            notify("<b>Workspace.Things.back</b> not found.", Theme.warn, 4)
            return
        end
    end

    -- Model invisivel com a imagem encaixada
    local model = create("Model", { Name = "FullPrice", Parent = getFolder() })
    local root = create("Part", {
        Name = "Root", Size = Vector3.new(4, 6, 1), Transparency = 1, Anchored = true,
        CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false,
        CFrame = CFrame.new(backPos), Parent = model,
    })
    model.PrimaryPart = root

    local state = {
        alive = true, pos = backPos, dir = Vector3.new(0, 0, -1), ringT = 0, model = model, root = root,
    }
    FP.state = state

    local sprite = create("BillboardGui", {
        Name = "Sprite", Adornee = root, AlwaysOnTop = false, LightInfluence = 0, MaxDistance = math.huge,
        Size = UDim2.fromScale(CFG.SPRITE_STUDS, CFG.SPRITE_STUDS), ResetOnSpawn = false, Parent = root,
    })
    if assets.image then
        state.fade = create("ImageLabel", {
            Name = "Image", Image = assets.image, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
            ScaleType = Enum.ScaleType.Fit, Parent = sprite,
        })
        state.fadeProp = "ImageTransparency"
    else
        state.fade = label({
            Text = "FULL PRICE", TextScaled = true, Font = FONT_BLACK, TextColor3 = CFG.BLUE,
            TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), Parent = sprite,
        })
        state.fadeProp = "TextTransparency"
    end

    -- trail azul (so liga ao andar)
    local a0 = create("Attachment", { Position = Vector3.new(0, 2.5, 0), Parent = root })
    local a1 = create("Attachment", { Position = Vector3.new(0, -2.5, 0), Parent = root })
    state.trail = create("Trail", {
        Attachment0 = a0, Attachment1 = a1, Color = ColorSequence.new(CFG.BLUE),
        Transparency = NumberSequence.new(0.1, 1), Lifetime = 0.7, LightEmission = 1,
        FaceCamera = true, Enabled = false, Parent = root,
    })
    create("PointLight", { Color = CFG.BLUE, Range = 30, Brightness = 3, Parent = root })

    -- sons globais (tocam no mapa inteiro)
    state.spawnSnd = makeSound("RLD_FullPrice_Spawn", assets.spawn, CFG.SPAWN_VOLUME, false)
    state.ambSnd = makeSound("RLD_FullPrice_Ambience", assets.ambience, CFG.AMBIENCE_VOLUME, true)

    notify('<font color="#3C96FF"><b>He wanna pay full price...</b></font>', CFG.BLUE, 5)
    if state.spawnSnd then state.spawnSnd:Play() end

    -- parado por 4 segundos
    local waited = 0
    while waited < CFG.WAIT_TIME and state.alive do
        local dt = RunService.Heartbeat:Wait()
        waited += dt
        update(state, dt, false)
    end
    if not state.alive then return end

    -- comeca a andar + ambience em loop
    if state.ambSnd then state.ambSnd:Play() end

    for _ = 1, CFG.CYCLES do
        local pts = buildPath(backPos)

        -- ida: back -> salas -> sala atual
        local idx = 2
        while idx <= #pts do
            if not moveTo(state, pts[idx]) then return end
            idx += 1
            if idx > #pts then
                local fresh = buildPath(backPos)   -- sala atual avancou?
                if #fresh > #pts then pts = fresh end
            end
        end

        -- rebound: volta pelas salas ate o back
        for i = #pts - 1, 1, -1 do
            if not moveTo(state, pts[i]) then return end
        end
    end

    -- depois dos 16: cai no void e some junto com os sons
    tween(state.fade, 1.4, { [state.fadeProp] = 1 })
    local t, vel = 0, 0
    while t < 1.5 and state.alive do
        local dt = RunService.Heartbeat:Wait()
        t += dt
        vel += 300 * dt
        state.pos -= Vector3.new(0, vel * dt, 0)
        state.dir = Vector3.new(0, -1, 0)
        update(state, dt, true)
    end
end

function FP.finish()
    local s = FP.state
    FP.state = nil
    FP.active = false
    if not s then return end
    s.alive = false
    for _, snd in ipairs({ s.spawnSnd, s.ambSnd }) do
        if snd then pcall(function() snd:Stop() snd:Destroy() end) end
    end
    if s.model then pcall(function() s.model:Destroy() end) end
end

function FP.cleanup()
    FP.finish()
    if folder and folder.Parent then pcall(function() folder:Destroy() end) end
end

function FP.spawn()
    if FP.active then
        notify("<b>Full Price</b> is already active.", Theme.warn, 2.5)
        return false
    end
    FP.active = true
    task.spawn(function()
        local ok, err = pcall(FP.run)
        if not ok then warn("[RLD Full Price] " .. tostring(err)) end
        FP.finish()
    end)
    return true
end

ScreenGui.Destroying:Connect(FP.cleanup)

-- membros: escutam o spawn enviado pelo Owner
if not IS_OWNER then
    task.spawn(function()
        local first = true
        while ScreenGui.Parent do
            if Chat.running then
                local data, status = Chat.req("GET", "/spawns")
                if status == 200 then
                    if type(data) == "table" then
                        local keys = {}
                        for k in pairs(data) do table.insert(keys, k) end
                        table.sort(keys)
                        for _, k in ipairs(keys) do
                            if not FP.handled[k] then
                                FP.handled[k] = true
                                local rec = data[k]
                                if not first and type(rec) == "table" and rec.e == "fullprice"
                                    and math.abs(os.time() - (tonumber(rec.t) or 0)) <= 30 then
                                    FP.spawn()
                                end
                            end
                        end
                    end
                    first = false
                end
            end
            task.wait(1)
        end
    end)
end
end)()

local Admin = { frozen = nil, busy = false, follow = nil, jail = nil, ownerCages = {} }
do
local CMD_NAMES = {
    kill = "Kill", bring = "Bring", freeze = "Freeze", unfreeze = "Unfreeze", explode = "Explode",
    speed = "Set Speed", kick = "Kick", follow = "Follow Owner", unfollow = "Unfollow Owner",
    jail = "Jail", unjail = "Unjail", fling = "Fling",
    dark = "Set Full Darkness", light = "Remove Darkness", damage = "Take Damage", spin = "Spin Player",
}

local function buildCage(center, solid)
    local model = create("Model", { Name = "RLD_Jail" })
    local iron, gold = Color3.fromRGB(46, 49, 58), Color3.fromRGB(222, 176, 66)
    local radius, height, count = 4, 8, 16
    local base = center - Vector3.new(0, 3, 0)
    local upright = CFrame.Angles(0, 0, math.rad(90))
    local function part(props)
        props.Anchored, props.CanCollide, props.CanTouch, props.CanQuery = true, solid, false, false
        props.Material = props.Material or Enum.Material.Metal
        props.Parent = model
        return create("Part", props)
    end
    local function disc(y, thick, diameter, color)
        part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(thick, diameter, diameter), Color = color,
            CFrame = CFrame.new(base + Vector3.new(0, y, 0)) * upright })
    end
    disc(-0.25, 0.4, radius * 2 + 1.2, iron)
    disc(0, 0.12, radius * 2 + 0.6, gold)
    disc(height, 0.5, radius * 2 + 1.2, iron)
    disc(height + 0.4, 0.3, radius * 1.2, gold)
    part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1.2, 1.2, 1.2), Color = gold,
        CFrame = CFrame.new(base + Vector3.new(0, height + 1.1, 0)) })
    local chord = 2 * radius * math.sin(math.pi / count) + 0.1
    for i = 1, count do
        local a = (i / count) * math.pi * 2
        local offset = Vector3.new(math.cos(a) * radius, 0, math.sin(a) * radius)
        part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(height, 0.32, 0.32), Color = iron,
            CFrame = CFrame.new(base + offset + Vector3.new(0, height / 2, 0)) * upright })
        local mid = a + math.pi / count
        local m = Vector3.new(math.cos(mid), 0, math.sin(mid)) * (radius * math.cos(math.pi / count))
        for _, y in ipairs({ 1, height * 0.55, height - 0.5 }) do
            local at = base + m + Vector3.new(0, y, 0)
            part({ Size = Vector3.new(0.22, 0.28, chord), Color = gold,
                CFrame = CFrame.new(at) * CFrame.Angles(0, -mid, 0) })
        end
    end
    model.Parent = Workspace
    return model
end

function Admin.unfreeze()
    if Admin.frozen and Admin.frozen.Parent then Admin.frozen.Anchored = false end
    Admin.frozen = nil
end

function Admin.unfollow()
    if Admin.follow then Admin.follow:Disconnect() Admin.follow = nil end
    local hum, hrp = getHum(), getHRP()
    if hum and hrp then hum:MoveTo(hrp.Position) end
end

function Admin.unjail()
    local j = Admin.jail
    if not j then return end
    Admin.jail = nil
    j.conn:Disconnect()
    j.model:Destroy()
end

local function removeOwnerCage(userId)
    if Admin.ownerCages[userId] then
        Admin.ownerCages[userId]:Destroy()
        Admin.ownerCages[userId] = nil
    end
end

function Admin.release()
    Admin.unfreeze()
    if Admin.follow then Admin.unfollow() end
    Admin.unjail()
    for userId in pairs(Admin.ownerCages) do removeOwnerCage(userId) end
end

local function die()
    local char, hum = LocalPlayer.Character, getHum()
    Admin.release()
    if hum then hum.Health = 0 end
    if char then pcall(function() char:BreakJoints() end) end
end

local function ownerPlayer()
    local p = Players:FindFirstChild(OWNER_NAME)
    return p and p:IsA("Player") and p or nil
end

local function ownerRoot()
    local owner = ownerPlayer()
    return owner and owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
end

local function follow()
    Admin.release()
    Admin.follow = bind(RunService.Heartbeat, function()
        local target, hrp, hum = ownerRoot(), getHRP(), getHum()
        if not target or not hrp or not hum or hum.Health <= 0 then return end
        local dist = (target.Position - hrp.Position).Magnitude
        if dist > 40 then
            hrp.AssemblyLinearVelocity = Vector3.zero
            LocalPlayer.Character:PivotTo(target.CFrame * CFrame.new(0, 0, 4))
        elseif dist > 5 then
            hum:MoveTo(target.Position)
        end
    end)
end

local function jail()
    local hrp = getHRP()
    if not hrp then return end
    Admin.release()
    local center = hrp.Position
    hrp.AssemblyLinearVelocity = Vector3.zero
    Admin.jail = { model = buildCage(center, true) }
    Admin.jail.conn = bind(RunService.Heartbeat, function()
        local root = getHRP()
        if not root then return end
        local d = root.Position - center
        if Vector3.new(d.X, 0, d.Z).Magnitude > 3.5 or math.abs(d.Y) > 5 then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = CFrame.new(center)
        end
    end)
end

local darkSaved
function Admin.setDark(on)
    if Admin.darkConn then Admin.darkConn:Disconnect() Admin.darkConn = nil end
    if on then
        darkSaved = darkSaved or {
            Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness,
            ExposureCompensation = Lighting.ExposureCompensation, EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
            EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
        }
        Admin.darkConn = bind(RunService.RenderStepped, function()
            Lighting.Ambient = Color3.new(0, 0, 0)
            Lighting.OutdoorAmbient = Color3.new(0, 0, 0)
            Lighting.Brightness = 0
            Lighting.ExposureCompensation = -1
            Lighting.EnvironmentDiffuseScale = 0
            Lighting.EnvironmentSpecularScale = 0
        end)
    elseif darkSaved then
        for k, v in pairs(darkSaved) do pcall(function() Lighting[k] = v end) end
        darkSaved = nil
    end
end

function Admin.setSpin(speed)
    if Admin.spinConn then Admin.spinConn:Disconnect() Admin.spinConn = nil end
    local hum = getHum()
    if hum and Admin.spinAuto ~= nil then hum.AutoRotate = Admin.spinAuto end
    Admin.spinAuto = nil
    if not speed or speed <= 0 then return end
    if hum then Admin.spinAuto = hum.AutoRotate hum.AutoRotate = false end
    Admin.spinConn = bind(RunService.Heartbeat, function(dt)
        local root = getHRP()
        if root then root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(speed * 360 * dt), 0) end
    end)
end

function Admin.clearFx()
    Admin.setDark(false)
    Admin.setSpin(nil)
end

function Admin.releaseAll()
    Admin.release()
    Admin.clearFx()
end

local flinging = false
local function fling()
    local hrp, hum = getHRP(), getHum()
    if not hrp or not hum or flinging then return end
    Admin.release()
    flinging = true
    local block = create("Part", {
        Name = "RLD_Fling", Size = Vector3.new(3, 3, 3), Color = Theme.danger, Material = Enum.Material.Neon,
        CanCollide = false, CanTouch = false, CanQuery = false, Massless = true,
        CFrame = hrp.CFrame * CFrame.new(0, 0, 1.8),
    })
    create("WeldConstraint", { Part0 = hrp, Part1 = block, Parent = block })
    block.Parent = Workspace
    hum.PlatformStand = true
    local angle = math.random() * math.pi * 2
    hrp.AssemblyLinearVelocity = Vector3.new(math.cos(angle) * 140, 170, math.sin(angle) * 140)
    hrp.AssemblyAngularVelocity = Vector3.new(25, 35, 25)
    task.delay(1.5, function()
        block:Destroy()
        if hum.Parent then hum.PlatformStand = false end
        flinging = false
    end)
end

local function run(cmd)
    local owner = ownerPlayer()
    if not owner or not CMD_NAMES[cmd.c] then return end
    local hrp = getHRP()
    notify("👑 Owner used <b>" .. CMD_NAMES[cmd.c] .. "</b> on you.", Theme.warn, 3)

    if cmd.c == "kill" then
        die()
    elseif cmd.c == "bring" then
        local target = ownerRoot()
        if hrp and target then
            Admin.release()
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.CFrame = target.CFrame * CFrame.new(0, 0, -4)
        end
    elseif cmd.c == "freeze" then
        if hrp then
            if Admin.follow then Admin.unfollow() end
            hrp.Anchored = true
            Admin.frozen = hrp
        end
    elseif cmd.c == "unfreeze" then
        Admin.unfreeze()
    elseif cmd.c == "follow" then
        follow()
    elseif cmd.c == "unfollow" then
        Admin.unfollow()
    elseif cmd.c == "jail" then
        jail()
    elseif cmd.c == "unjail" then
        Admin.unjail()
    elseif cmd.c == "fling" then
        fling()
    elseif cmd.c == "explode" then
        if hrp then
            create("Explosion", {
                Position = hrp.Position, BlastPressure = 0, DestroyJointRadiusPercent = 0, Parent = Workspace,
            })
        end
        die()
    elseif cmd.c == "dark" then
        Admin.setDark(true)
    elseif cmd.c == "light" then
        Admin.setDark(false)
    elseif cmd.c == "damage" then
        local n = tonumber(cmd.v)
        local hum = getHum()
        if n and hum and hum.Health > 0 then
            n = math.clamp(math.floor(n), 1, 99)
            hum.Health = math.max(0, hum.Health - n)
        end
    elseif cmd.c == "spin" then
        Admin.setSpin(math.clamp(tonumber(cmd.v) or 0, 0, 30))
    elseif cmd.c == "kick" then
        pcall(function() LocalPlayer:Kick("You were kicked by the script Owner.") end)
    elseif cmd.c == "speed" then
        local n = tonumber(cmd.v)
        applySpeed(n and tostring(math.clamp(n, 0, 200)) or "")
    end
end

local handled = {}
local function poll()
    local path = "/cmds/" .. LocalPlayer.UserId
    local data, status = Chat.req("GET", path)
    if status ~= 200 or type(data) ~= "table" then return end
    local keys = {}
    for k in pairs(data) do table.insert(keys, k) end
    table.sort(keys)
    for _, k in ipairs(keys) do
        local cmd = data[k]
        if not handled[k] then
            handled[k] = true
            task.spawn(Chat.req, "DELETE", path .. "/" .. k)
            if Chat.allowAdmin and type(cmd) == "table" and math.abs(os.time() - (tonumber(cmd.t) or 0)) <= 120 then
                task.spawn(run, cmd)
            end
        end
    end
end

function Admin.setAllow(v)
    Chat.allowAdmin = v
    if not v then Admin.releaseAll() end
    task.spawn(function()
        Admin.busy = true
        Chat.req("DELETE", "/cmds/" .. LocalPlayer.UserId)
        Admin.busy = false
        pcall(Chat.presence)
    end)
end

if not IS_OWNER then
    task.spawn(function()
        while ScreenGui.Parent do
            if Chat.allowAdmin and Chat.running and not Admin.busy then
                pcall(poll)
                task.wait(0.2)
            else
                task.wait(0.5)
            end
        end
    end)

    P = pages.Player
    sectionLabel(P, "Owner commands")
    makeToggle(P, "Allow Owner commands", "Kill, kick, jail, fling, follow and more", function(v)
        Admin.setAllow(v)
        notify(v and "The Owner can now use commands on you." or "Owner commands <b>blocked</b>.",
            v and Theme.warn or Theme.on, 3)
    end)
else
    local selected
    P = pages.Admin
    local API_KEY = "AIzaSyCDzS9GEbcLxovZaTBTTQ6R3Vf069SAMoE"
    local session = { token = nil, expires = 0, busy = false }
    sectionLabel(P, "Owner login")
    local setLogin = makeStatus(P, "Account")
    setLogin("Not logged in", Theme.warn)
    local function field(placeholder)
        return create("TextBox", {
            Text = "", PlaceholderText = placeholder, PlaceholderColor3 = Theme.sub, TextColor3 = Theme.text,
            TextSize = 13, Font = FONT_MED, ClearTextOnFocus = false, ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Theme.cardHi, BorderSizePixel = 0,
            LayoutOrder = nextOrder(P), Parent = P,
        }, { corner(8) })
    end
    local emailBox = field("E-mail")
    local passBox = field("Password")
    passBox.TextTransparency = 1
    local mask = label({
        Text = "", TextSize = 13, TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Center,
        Size = UDim2.fromScale(1, 1), Parent = passBox,
    })
    passBox:GetPropertyChangedSignal("Text"):Connect(function()
        mask.Text = string.rep("*", #passBox.Text)
    end)
    local function login()
        if session.busy then return end
        local email, password = emailBox.Text, passBox.Text
        if email == "" or password == "" or not Chat.http then
            notify("Type your e-mail and password.", Theme.warn, 3)
            return
        end
        session.busy = true
        passBox.Text = ""
        setLogin("Logging in...", Theme.warn)
        task.spawn(function()
            local HttpService = game:GetService("HttpService")
            local ok, data = pcall(function()
                local res = Chat.http({
                    Url = "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=" .. API_KEY,
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = HttpService:JSONEncode({ email = email, password = password, returnSecureToken = true }),
                })
                return HttpService:JSONDecode(res.Body)
            end)
            session.busy = false
            if ok and type(data) == "table" and data.idToken then
                session.token = data.idToken
                session.expires = os.time() + (tonumber(data.expiresIn) or 3600) - 60
                setLogin("Logged in", Theme.on)
            else
                session.token = nil
                setLogin("Login failed", Theme.danger)
                local reason = ok and type(data) == "table" and data.error and data.error.message
                notify("Login failed: " .. esc(tostring(reason or "no response")), Theme.danger, 4)
            end
        end)
    end
    makeButton(P, "Log in", "Required to send commands", login)
    sectionLabel(P, "Target (members using the script)")
    local setTarget = makeStatus(P, "Selected")
    local listFrame = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = nextOrder(P), Parent = P,
    }, { create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })

    local function findUser()
        for _, u in ipairs(Chat.users) do
            if u.plr == selected then return u end
        end
        return nil
    end

    local function refresh()
        for _, c in ipairs(listFrame:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        for i, u in ipairs(Chat.users) do
            local b = create("TextButton", {
                Text = u.plr.DisplayName .. (u.allow and "  ✅ allowed" or "  🔒 not allowed"),
                TextSize = 13, Font = FONT_BOLD, TextColor3 = u.allow and Theme.text or Theme.sub,
                BackgroundColor3 = u.plr == selected and Theme.accent or Theme.card, AutoButtonColor = false,
                Size = UDim2.new(1, 0, 0, 32), BorderSizePixel = 0, LayoutOrder = i, Parent = listFrame,
            }, { corner(8) })
            b.Activated:Connect(function()
                selected = u.plr
                refresh()
            end)
        end
        local u = findUser()
        if u then
            setTarget(u.plr.DisplayName .. (u.allow and "" or " (not allowed)"), u.allow and Theme.on or Theme.warn)
        else
            setTarget(#Chat.users == 0 and "No members using the script" or "Pick a member below", Theme.warn)
        end
    end
    Chat.onUsers = refresh
    refresh()

    local function send(cmd, value)
        local u = findUser()
        if not u then
            notify("Pick a member first.", Theme.warn, 2.5)
            return
        end
        if not u.allow then
            notify("This member did not allow Owner commands.", Theme.warn, 3)
            return
        end
        if not session.token or os.time() >= session.expires then
            session.token = nil
            setLogin("Not logged in", Theme.warn)
            notify("Log in first.", Theme.warn, 3)
            return
        end
        local plr = u.plr
        task.spawn(function()
            local _, status = Chat.req("POST", "/cmds/" .. plr.UserId, { c = cmd, v = value, t = os.time() }, "?auth=" .. session.token)
            if status ~= 200 then
                notify("Failed to send (" .. tostring(status) .. ").", Theme.danger, 3)
                return
            end
            notify("<b>" .. CMD_NAMES[cmd] .. "</b> sent to " .. esc(plr.DisplayName) .. ".", Theme.on, 2)
            if cmd == "jail" or cmd == "unjail" or cmd == "kill" or cmd == "bring" or cmd == "follow"
                or cmd == "fling" or cmd == "explode" or cmd == "kick" then
                removeOwnerCage(plr.UserId)
            end
            if cmd == "jail" then
                local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                if root then Admin.ownerCages[plr.UserId] = buildCage(root.Position, false) end
            end
        end)
    end

    sectionLabel(P, "Commands")
    local grid = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        LayoutOrder = nextOrder(P), Parent = P,
    }, {
        create("UIGridLayout", {
            CellSize = UDim2.new(0.5, -4, 0, 36), CellPadding = UDim2.fromOffset(8, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    })
    local order = 0
    local function cmdButton(text, danger, onClick)
        order += 1
        local bg = danger and Color3.fromRGB(70, 34, 40) or Theme.card
        local b = create("TextButton", {
            Text = text, TextSize = 14, Font = FONT_BOLD, TextColor3 = danger and Color3.fromRGB(255, 150, 150) or Theme.text,
            BackgroundColor3 = bg, AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = order, Parent = grid,
        }, { corner(9), stroke(danger and Theme.danger or Theme.stroke, 1, 0.4) })
        tapFx(b, bg, Theme.cardHi)
        b.Activated:Connect(onClick)
    end
    local function simple(text, cmd, danger)
        cmdButton(text, danger, function() send(cmd) end)
    end
    simple("Bring", "bring")
    simple("Fling", "fling", true)
    simple("Follow Owner", "follow")
    simple("Unfollow Owner", "unfollow")
    simple("Jail", "jail")
    simple("Unjail", "unjail")
    simple("Freeze", "freeze")
    simple("Unfreeze", "unfreeze")
    simple("Kill", "kill", true)
    simple("Explode", "explode", true)
    simple("Set Full Darkness", "dark")
    simple("Remove Darkness", "light")
    cmdButton("Kick", true, function()
        local u = findUser()
        Dialog.show({
            title = "Kick member",
            body = u and ("Kick <b>" .. esc(u.plr.DisplayName) .. "</b> from the game?") or "Kick the selected member?",
            bar = Theme.danger, confirmText = "Kick", confirmBg = Theme.danger, confirmFg = WHITE,
            onConfirm = function() send("kick") end,
        })
    end)
    makeInput(P, "Set Speed", "0-200 (empty = reset)", function(text) send("speed", text) end)
    makeInput(P, "Take Damage", "1 to 99", function(text)
        local n = tonumber(text)
        if not n or n < 1 or n > 99 then
            notify("Damage must be between 1 and 99.", Theme.warn, 2.5)
            return
        end
        send("damage", tostring(math.floor(n)))
    end)
    makeInput(P, "Spin Player", "Speed 1-30 (0 = stop)", function(text)
        local n = tonumber(text)
        if not n or n < 0 or n > 30 then
            notify("Spin speed must be between 0 and 30.", Theme.warn, 2.5)
            return
        end
        send("spin", tostring(n))
    end)
    
--==========================================================================
-- BLOCO 2 — Sub-aba "Spawn Custom Entities" dentro do Admin
--==========================================================================
;(function()
    local FullPrice = Chat.FullPrice

    -- tudo que o Admin ja criou vira a sub-aba "Commands"
    local commandItems = {}
    for _, c in ipairs(P:GetChildren()) do
        if c:IsA("GuiObject") then table.insert(commandItems, c) end
    end

    local function spawnFullPrice()
        if not FullPrice.spawn() then return end   -- spawna localmente (teste sem scripters)
        if not session.token or os.time() >= session.expires then
            notify("Spawned only for you. <b>Log in</b> to show it to the other script users.", Theme.warn, 4)
            return
        end
        local token = session.token
        task.spawn(function()
            local data, status = Chat.req("POST", "/spawns",
                { e = "fullprice", t = os.time(), by = LocalPlayer.UserId }, "?auth=" .. token)
            if status ~= 200 or type(data) ~= "table" or not data.name then
                notify("Failed to broadcast (" .. tostring(status) .. "). Check the Firebase rules for /spawns.",
                    Theme.danger, 4)
                return
            end
            FullPrice.handled[data.name] = true
            task.delay(60, function()
                if session.token then
                    Chat.req("DELETE", "/spawns/" .. data.name, nil, "?auth=" .. session.token)
                end
            end)
        end)
    end

    sectionLabel(P, "Spawn Custom Entities")
    makeButton(P, "Spawn Full Price", "Blue rings, 16 rebounds, kills script users under 50% HP", spawnFullPrice)

    local entityItems, known = {}, {}
    for _, c in ipairs(commandItems) do known[c] = true end
    for _, c in ipairs(P:GetChildren()) do
        if c:IsA("GuiObject") and not known[c] then table.insert(entityItems, c) end
    end

    local subBar = create("Frame", {
        Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Theme.card, BorderSizePixel = 0,
        LayoutOrder = 0, Parent = P,
    }, { corner(10), stroke(Theme.stroke, 1, 0.55) })

    local subBtns = {}
    local function showSub(which)
        for _, c in ipairs(commandItems) do c.Visible = (which == "commands") end
        for _, c in ipairs(entityItems) do c.Visible = (which == "entities") end
        for name, b in pairs(subBtns) do
            local on = name == which
            tween(b, 0.15, { BackgroundTransparency = on and 0 or 1 })
            b.TextColor3 = on and WHITE or Theme.sub
        end
    end

    for i, def in ipairs({ { "commands", "Commands" }, { "entities", "Spawn Custom Entities" } }) do
        local b = create("TextButton", {
            Text = def[2], TextSize = 12, Font = FONT_BOLD, TextColor3 = Theme.sub, AutoButtonColor = false,
            BackgroundColor3 = Theme.accent, BackgroundTransparency = 1, BorderSizePixel = 0,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new((i - 1) * 0.5, i == 1 and 4 or 2, 0, 4),
            Size = UDim2.new(0.5, -6, 1, -8), Parent = subBar,
        }, { corner(8) })
        subBtns[def[1]] = b
        b.Activated:Connect(function() showSub(def[1]) end)
    end
    showSub("commands")
end)()
end
end

P = pages.Player
sectionLabel(P, "Script")
local function disableUI()
    Auto.doors = false
    AutoHide.on = false
    AutoHide.origin, AutoHide.moved, AutoHide.hold = nil, false, nil
    AlertOn, DespawnAlertOn = false, false
    Plush.on = false
    Chat.allowAdmin = false
    pcall(Admin.releaseAll)
    pcall(Chat.restoreRoblox)
    pcall(Chat.stop)
    pcall(setESP, false)
    pcall(setItemESP, false)
    pcall(specClose)
    pcall(setNoclip, false)
    pcall(setFullbright, false)
    pcall(setAntiVoid, false)
    pcall(setPlayerESP, false)
    pcall(setKillOff, false)
    pcall(setJumpBlock, false)
    if Speed.value then
        Speed.value = nil
        local h = getHum()
        if h then h.WalkSpeed = Speed.default end
    end
    ScreenGui:Destroy()
end

local disableArmed = 0
makeButton(P, "Disable UI", "Unloads the script", function()
    if os.clock() - disableArmed < 3 then
        disableUI()
    else
        disableArmed = os.clock()
        notify("Tap <b>Disable UI</b> again to confirm.", Theme.danger, 3)
    end
end, true)


task.spawn(function()
    while ScreenGui.Parent do
        pcall(function()
        setDoorStat(string.format("%d sections · %d rooms · %d fired", Stats.sections, Stats.rooms, Stats.fired))
        setEspStat(string.format("%d entities in Workspace.Entities", #getEntities()))

        local function doorPos(info)
            if not info then return nil end
            local cf = doorFrame(info.door)
            if cf then return cf.Position end
            return nil
        end
        Track.endPos = doorPos((getPendingRoom())) or Track.endPos
        local hrp = getHRP()
        Track.startPos = doorPos(getFirstRoom()) or Track.startPos or (hrp and hrp.Position)

        local gm = getGamemodes()
        if gm then
            local n = 0
            for _, m in ipairs(MODES) do if findMode(m) then n += 1 end end
            setModesStatus(string.format("Found · %d/%d modes", n, #MODES), n == #MODES and Theme.on or Theme.warn)
        else
            setModesStatus("Not loaded (CurrentRoomsA.1.NewestCheckpoint)", Theme.danger)
        end
        setKillStat(string.format("%d%s", Kill.count, Kill.on and " · disabled" or ""))
        end)
        task.wait(0.5)
    end
end)

selectTab("Doors")
setOpen(true)

ScreenGui.Destroying:Connect(function()
    if specRestoreAudio then pcall(specRestoreAudio) end
    Chat.allowAdmin = false
    pcall(Admin.releaseAll)
    pcall(Chat.restoreRoblox)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() ESPFolder:Destroy() end)
end)

notify("<b>" .. SCRIPT_NAME .. "</b> loaded.", Theme.on, 2.5)

;(function()
local XMAS = tonumber(os.date("%Y%m%d")) < 20270103
local TITLE = "Rooms: Low Detailed (Unofficial)"
local BASE = "https://raw.githubusercontent.com/thanzinvx-star/nixonrld/refs/heads/main/"
local IMAGE_URL = XMAS and (BASE .. "Jollymanremaster.png") or (BASE .. "roblox.4wxUFtpOd17f1lJerKp_d_x9fdM%3D.png")
local IMAGE_FILE = XMAS and "rld_logo_xmas.png" or "rld_logo.png"

if XMAS then
    local new = {
        bg = Color3.fromRGB(10, 22, 18), header = Color3.fromRGB(15, 34, 27), card = Color3.fromRGB(21, 45, 36),
        cardHi = Color3.fromRGB(34, 66, 52), stroke = Color3.fromRGB(150, 122, 66), sub = Color3.fromRGB(170, 195, 180),
        accent = Color3.fromRGB(200, 40, 55), accent2 = Color3.fromRGB(255, 212, 110),
    }
    local swaps = {}
    for key, color in pairs(new) do
        table.insert(swaps, { old = Theme[key], new = color })
        Theme[key] = color
    end
    Theme.off = new.cardHi
    local function recolor(obj, prop)
        for _, s in ipairs(swaps) do
            if obj[prop] == s.old then
                obj[prop] = s.new
                return
            end
        end
    end
    for _, o in ipairs(ScreenGui:GetDescendants()) do
        if o:IsA("GuiObject") then recolor(o, "BackgroundColor3") end
        if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then recolor(o, "TextColor3") end
        if o:IsA("TextBox") then recolor(o, "PlaceholderColor3") end
        if o:IsA("ScrollingFrame") then recolor(o, "ScrollBarImageColor3") end
        if o:IsA("UIStroke") then recolor(o, "Color") end
    end

    local flakes = {}
    for i = 1, 28 do
        local size = math.random(2, 4)
        local flake = create("Frame", {
            Size = UDim2.fromOffset(size, size), BackgroundColor3 = WHITE, BackgroundTransparency = 0.45,
            BorderSizePixel = 0, ZIndex = 30, Parent = win,
        }, { pill() })
        flakes[i] = { f = flake, x = math.random(), y = math.random(), speed = math.random(4, 11) / 100, phase = math.random() * 6 }
    end
    bind(RunService.RenderStepped, function(dt)
        if not win.Visible then return end
        for _, s in ipairs(flakes) do
            s.y = (s.y + s.speed * dt) % 0.98
            s.f.Position = UDim2.new(math.clamp(s.x + math.sin(os.clock() + s.phase) * 0.012, 0.02, 0.98), 0, s.y, 0)
        end
    end)
end

local mark
for _, child in ipairs(sidebar:GetChildren()) do
    if child:IsA("Frame") then
        local text = child:FindFirstChildOfClass("TextLabel")
        if text and text.Text == "R" then mark = child end
    elseif child:IsA("TextLabel") then
        if child.Text == "RLD" then
            child.Text, child.TextSize = "Rooms:", 13
            child.Position, child.Size = UDim2.fromOffset(50, 7), UDim2.new(1, -52, 0, 14)
        elseif child.Text == "version 1.5" then
            child.Text, child.TextSize, child.TextColor3, child.Font = "Low Detailed", 12, Theme.text, FONT_BOLD
            child.Position = UDim2.fromOffset(50, 22)
        end
    end
end
label({
    Text = "(Unofficial)", TextSize = 10, TextColor3 = Theme.sub, Position = UDim2.fromOffset(50, 36),
    Size = UDim2.new(1, -52, 0, 12), Parent = sidebar,
})

task.spawn(function()
    local ok, err = pcall(function()
        local toAsset = getcustomasset or getsynasset
        assert(mark and toAsset and writefile, "image not supported")
        if not (isfile and isfile(IMAGE_FILE)) then
            local data = game:HttpGet(IMAGE_URL)
            assert(string.sub(data, 2, 4) == "PNG", "file is not a PNG")
            writefile(IMAGE_FILE, data)
        end
        local image = create("ImageLabel", {
            Image = toAsset(IMAGE_FILE), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
            ScaleType = Enum.ScaleType.Fit, Parent = mark,
        }, { corner(9) })
        mark:FindFirstChildOfClass("TextLabel").Visible = false
        image.ZIndex = 2
        mark.BackgroundTransparency = 1
    end)
    if not ok then warn("[RLD] logo: " .. tostring(err)) end
end)

if not IS_OWNER then
    local function ownerAlert(plr)
        if plr.Name == OWNER_NAME then
            notify("👑 The script owner <b>" .. esc(plr.DisplayName) .. "</b> is in this server!", Theme.warn, 8)
        end
    end
    bind(Players.PlayerAdded, ownerAlert)
    for _, plr in ipairs(Players:GetPlayers()) do ownerAlert(plr) end
end

local function styleBar(gui)
    if gui.Name ~= "EntityESP" then return end
    task.defer(function()
        local bar = gui:FindFirstChildOfClass("Frame")
        if not bar then return end
        local outline = bar:FindFirstChildOfClass("UIStroke")
        if outline then outline:Destroy() end
        bar.Size, bar.Position = UDim2.fromOffset(90, 2), UDim2.new(0.5, 0, 0, 22)
        create("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.1),
                NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.7, 0.1),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Parent = bar,
        })
    end)
end
bind(ESPFolder.ChildAdded, styleBar)
for _, gui in ipairs(ESPFolder:GetChildren()) do styleBar(gui) end

do
    local first = tabBtns.Doors.b
    local side, content = first.Parent, pages.Doors.Parent
    local page = pages.Doors:Clone()
    for _, child in ipairs(page:GetChildren()) do
        if child:IsA("GuiObject") then child:Destroy() end
    end
    page.Name, page.Visible, page.Parent = "Status", false, content
    pages.Status = page
    PAGE_HINTS.Status = "You, the server and the script"

    local b = create("TextButton", {
        Text = "", BackgroundColor3 = Theme.cardHi, BackgroundTransparency = 1, AutoButtonColor = false,
        Size = UDim2.new(1, 0, 0, 31), BorderSizePixel = 0, LayoutOrder = 7, Parent = side,
    }, { corner(10) })
    if tabBtns.Admin then tabBtns.Admin.b.LayoutOrder = 8 end
    local line = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(3, 0),
        BackgroundColor3 = Theme.accent, BorderSizePixel = 0, Parent = b,
    }, { pill() })
    local holder = create("Frame", {
        Position = UDim2.fromOffset(12, 6), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, Parent = b,
    })
    local icon = makeIcon("info", holder, 18, Theme.sub)
    local text = label({
        Text = "Status", Font = FONT_BOLD, TextSize = 13, TextColor3 = Theme.sub,
        Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -44, 1, 0), Parent = b,
    })
    tabBtns.Status = { b = b, mark = line, icon = icon, text = text }
    b.MouseButton1Click:Connect(function() selectTab("Status") end)
    for _, t in pairs(tabBtns) do
        t.b.Size = UDim2.new(1, 0, 0, 31)
        t.icon.Parent.Position = UDim2.fromOffset(12, 6)
    end

    sectionLabel(page, "Information")
    local setName = makeStat(page, "Player")
    local setServer = makeStat(page, "Players in server")
    local setUsers = makeStat(page, "Script users in server")
    local setExecutor = makeStat(page, "Executor")
    local setRoom = makeStat(page, "Current room")
    local setDate = makeStat(page, "Date")

    local getName = identifyexecutor or getexecutorname
    local ok, executor = pcall(function() return getName() end)
    setExecutor((ok and executor) and tostring(executor) or "Unknown")

    task.spawn(function()
        while ScreenGui.Parent do
            pcall(function()
                setName(string.format("%s (@%s)", LocalPlayer.DisplayName, LocalPlayer.Name))
                setServer(string.format("%d/%d", #Players:GetPlayers(), Players.MaxPlayers))
                local users = #Chat.users + 1
                setUsers(Chat.running and (users .. (users == 1 and " player" or " players")) or "Unavailable")
                local room = getPendingRoom()
                setRoom(room and tostring(room.num) or "Unknown")
                setDate(os.date("%d/%m/%Y, %H:%M"))
            end)
            task.wait(1)
        end
    end)
end

do
    local pending
    local function respawn()
        local remote = game:GetService("ReplicatedStorage"):FindFirstChild("respaw")
        if remote then
            remote:FireServer()
        else
            notify("Respawn remote not found.", Theme.warn, 3)
        end
    end
    local function watch(char)
        local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
        if not hum then return end
        local fired = false
        local function died()
            if fired or not ScreenGui.Parent then return end
            fired = true
            pending = function() respawn() end
            Dialog.show({
                title = "You died.", body = "Do you want to respawn?", bar = Theme.danger,
                confirmText = "YES", cancelText = "NO", confirmBg = Theme.accent, confirmFg = WHITE,
                onConfirm = pending,
            })
        end
        bind(hum.Died, died)
        if hum.Health <= 0 then died() end
    end
    bind(LocalPlayer.CharacterAdded, function(char)
        if pending and Dialog.onConfirm == pending then Dialog.hide() end
        pending = nil
        task.spawn(watch, char)
    end)
    if LocalPlayer.Character then task.spawn(watch, LocalPlayer.Character) end
end

do
    local chatWin = ScreenGui:FindFirstChild("ChatWindow")
    if not chatWin then return end
    local gear = create("TextButton", {
        Text = "⚙", TextSize = 16, Font = FONT_BOLD, TextColor3 = Theme.text, AutoButtonColor = false,
        Position = UDim2.fromOffset(86, 6), Size = UDim2.fromOffset(28, 24), BackgroundColor3 = Theme.card,
        BorderSizePixel = 0, ZIndex = 6, Parent = chatWin,
    }, { corner(8) })
    local menu = create("TextButton", {
        Text = "", TextSize = 12, Font = FONT_BOLD, TextColor3 = Theme.text, AutoButtonColor = false,
        Position = UDim2.fromOffset(86, 34), Size = UDim2.fromOffset(190, 30), BackgroundColor3 = Theme.cardHi,
        BorderSizePixel = 0, Visible = false, ZIndex = 20, Parent = chatWin,
    }, { corner(8), stroke(Theme.stroke, 1, 0) })
    local hidden, token, unloaded = true, 0, false
    local function refresh()
        menu.Text = hidden and "Enable Roblox Chat" or "Disable Roblox Chat"
    end
    local function apply(value)
        hidden = value
        token += 1
        local mine = token
        Chat.hideRoblox = false
        pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, not value) end)
        if value then
            task.spawn(function()
                while ScreenGui.Parent and token == mine and not unloaded do
                    pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false) end)
                    task.wait(0.5)
                end
            end)
        end
        refresh()
    end
    local restore = Chat.restoreRoblox
    Chat.restoreRoblox = function()
        unloaded = true
        restore()
    end
    gear.Activated:Connect(function() menu.Visible = not menu.Visible end)
    menu.Activated:Connect(function()
        apply(not hidden)
        menu.Visible = false
    end)
    apply(true)
end
end)()

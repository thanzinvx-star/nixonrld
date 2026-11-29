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

-- accounts that cannot use Auto-Open and Auto-Hide
local BLOCKED_USERS = { ["shxdowlessxo"] = true }
local IS_BLOCKED = BLOCKED_USERS[string.lower(LocalPlayer.Name)] == true
local Blk = {} -- holds the blocked toggles so they can be reset

local GUI_NAME = "wtrald_ui"
local SCRIPT_NAME = "WTRALD v.1.5"
local OWNER_NAME = "Web_Julio9"
local IS_OWNER = LocalPlayer.Name == OWNER_NAME

-- Interminable Rooms: room types inside Workspace.Rooms
local DOOR_ROOMS = {
    "LockerRoom", "OfficeRoom", "OddRoom", "RoomWithDesk", "TwoLockerRoom", "KitchenRoom", "OddLockerRoom",
    "StorageRoom", "PrettyOddRoom", "TableRoom", "MetalRoom", "SimpleRoom", "OneLockerRoom",
}
local DOOR_SET = {}
for _, n in ipairs(DOOR_ROOMS) do DOOR_SET[n] = true end

local RETRY_AFTER = 0.2 -- seconds between instant prompt fires

local Theme = {
    bg      = Color3.fromRGB(10, 10, 15),
    header  = Color3.fromRGB(17, 17, 26),
    card    = Color3.fromRGB(26, 26, 39),
    cardHi  = Color3.fromRGB(38, 38, 58),
    stroke  = Color3.fromRGB(60, 60, 88),
    text    = Color3.fromRGB(242, 242, 252),
    sub     = Color3.fromRGB(150, 150, 178),
    accent  = Color3.fromRGB(139, 92, 246),
    accent2 = Color3.fromRGB(34, 211, 238),
    accentText = Color3.fromRGB(10, 10, 15),
    on      = Color3.fromRGB(82, 196, 128),
    off     = Color3.fromRGB(38, 38, 58),
    danger  = Color3.fromRGB(229, 77, 82),
    warn    = Color3.fromRGB(236, 196, 84),
}

do
local OLD_NAMES = { GUI_NAME, "wtrald_ui_beta", "RoomsHub_UI" }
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
        if k == "Parent" then parent = v else o[k] = v end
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
local function accentGrad(rot)
    return create("UIGradient", { Color = ColorSequence.new(Theme.accent, Theme.accent2), Rotation = rot or 0 })
end
local function tween(obj, t, props, style, dir)
    local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local FONT_MED   = Enum.Font.GothamMedium
local FONT_BOLD  = Enum.Font.GothamBold
local FONT_BLACK = Enum.Font.GothamBlack
local FONT_MONO  = Enum.Font.RobotoMono

local function label(props)
    props.BackgroundTransparency = 1
    props.Font = props.Font or FONT_MED
    props.TextColor3 = props.TextColor3 or Theme.text
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return create("TextLabel", props)
end

-- vector icons drawn with frames (no text glyphs)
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
    if kind == "close" then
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
    else -- info
        local dot = bar(0.01, t + 1, 0, 0.5, 0.22)
        dot.Size = UDim2.fromOffset(t + 1, t + 1)
        bar(0.42, t + 0.5, 90, 0.5, 0.60)
    end
    return box
end

local function tintIcon(icon, color)
    for _, c in ipairs(icon:GetChildren()) do
        if c:IsA("Frame") then c.BackgroundColor3 = color end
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
    Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(560, 360), BackgroundColor3 = WHITE, BorderSizePixel = 0, Active = true,
    Parent = ScreenGui,
}, {
    corner(20),
    create("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(22, 17, 40), Color3.fromRGB(9, 9, 14)), Rotation = 125 }),
})
local winGrad = accentGrad()
winGrad.Parent = create("UIStroke", { Color = WHITE, Thickness = 2, Transparency = 0.1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = win })

local uiScale = create("UIScale", { Parent = win })
local function fitScale()
    local cam = Workspace.CurrentCamera
    if not cam then return 1 end
    local v = cam.ViewportSize
    return math.clamp(math.min(v.X / 610, v.Y / 410), 0.5, 1.15)
end
uiScale.Scale = fitScale()
if Workspace.CurrentCamera then
    bind(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function() uiScale.Scale = fitScale() end)
end

local top = create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44), Parent = win })
accentGrad().Parent = label({
    Text = "INTERMINABLE ROOMS", Font = FONT_BLACK, TextSize = 20, TextColor3 = WHITE,
    Position = UDim2.new(0, 16, 0, 0), Size = UDim2.new(0, 90, 1, 0), Parent = top,
})

local function topBtn(kind, x, cb)
    local b = create("TextButton", {
        Text = "", BackgroundColor3 = Theme.card,
        AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0),
        Size = UDim2.fromOffset(30, 26), BorderSizePixel = 0, Parent = top,
    }, { corner(8) })
    local ic = makeIcon(kind, b, 12, Theme.sub)
    b.MouseEnter:Connect(function()
        tween(b, 0.15, { BackgroundColor3 = Theme.cardHi })
        tintIcon(ic, Theme.text)
    end)
    b.MouseLeave:Connect(function()
        tween(b, 0.15, { BackgroundColor3 = Theme.card })
        tintIcon(ic, Theme.sub)
    end)
    b.MouseButton1Click:Connect(cb)
    return b
end

do
    local dragging, dragStart, startPos
    bind(top.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, i.Position, win.Position
        end
    end)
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

local fab = create("TextButton", {
    Text = "",
    BackgroundColor3 = WHITE,
    AutoButtonColor = false,
    Position = UDim2.new(0, 12, 0.5, -24),
    Size = UDim2.fromOffset(48, 48),
    BorderSizePixel = 0,
    ZIndex = 5,
    Parent = ScreenGui,
}, {
    corner(24),
    stroke(WHITE, 2, 0.6)
})

accentGrad(45).Parent = fab

for i = 0, 2 do
    create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, (i - 1) * 7),
        Size = UDim2.fromOffset(20, 3), BackgroundColor3 = Theme.bg, BorderSizePixel = 0, ZIndex = 6, Parent = fab,
    }, { pill() })
end

local function setOpen(v)
    win.Visible = v
    if v then
        local s = fitScale()
        uiScale.Scale = s * 0.88
        tween(uiScale, 0.25, { Scale = s })
    end
end
fab.MouseButton1Click:Connect(function() setOpen(not win.Visible) end)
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
        t.g.Enabled = on
        tween(t.b, 0.2, { BackgroundColor3 = on and WHITE or Theme.card, TextColor3 = on and Theme.bg or Theme.sub })
    end
end

do
local side = create("Frame", {
    BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 48), Size = UDim2.new(0, 128, 1, -58), Parent = win,
}, { create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })

local content = create("Frame", {
    BackgroundTransparency = 1, Position = UDim2.new(0, 146, 0, 48), Size = UDim2.new(1, -156, 1, -58),
    ClipsDescendants = true, Parent = win,
})

local TAB_NAMES = { "Doors", "ESP", "Tracker", "Player" }
if IS_OWNER then table.insert(TAB_NAMES, "Admin") end
local TAB_ICONS = { Doors = "🚪", ESP = "👁", Tracker = "📡", Player = "👤", Admin = "👑" }

for i, name in ipairs(TAB_NAMES) do
    local page = create("ScrollingFrame", {
        Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.accent, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, Parent = content,
    }, {
        create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
        create("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
    })
    pages[name] = page
    local b = create("TextButton", {
        Text = TAB_ICONS[name] .. "  " .. name, Font = FONT_BOLD, TextSize = 12, TextColor3 = Theme.sub,
        BackgroundColor3 = Theme.card, AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 34), BorderSizePixel = 0,
        LayoutOrder = i, TextXAlignment = Enum.TextXAlignment.Left, Parent = side,
    }, { corner(10), create("UIPadding", { PaddingLeft = UDim.new(0, 12) }) })
    local g = accentGrad()
    g.Enabled = false
    g.Parent = b
    tabBtns[name] = { b = b, g = g }
    b.MouseButton1Click:Connect(function() selectTab(name) end)
end

end

local function sectionLabel(page, text)
    local l = label({
        Text = string.upper(text), TextSize = 11, Font = FONT_BOLD, TextColor3 = Theme.accent2,
        Size = UDim2.new(1, 0, 0, 20), LayoutOrder = nextOrder(page), Parent = page,
    })
    return l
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
        Size = UDim2.fromOffset(42, 22), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        BackgroundColor3 = Theme.cardHi, BorderSizePixel = 0, Parent = row,
    }, { corner(11) })
    local g = accentGrad()
    g.Enabled = false
    g.Parent = sw
    local knob = create("Frame", {
        Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
        BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = sw,
    }, { corner(8) })
    local btn = overlayButton(row)
    pressFx(btn,
        function() tween(row, 0.1, { BackgroundColor3 = Theme.cardHi }) end,
        function() tween(row, 0.25, { BackgroundColor3 = Theme.card }) end)

    local state = false
    local function set(v, silent)
        state = v
        g.Enabled = v
        tween(sw, 0.18, { BackgroundColor3 = v and WHITE or Theme.cardHi })
        tween(knob, 0.18, { Position = v and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) })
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
    local chevIcon = makeIcon("chevronRight", chev, 14, Theme.sub)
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

local TRACK_W = 368

local function isDark(c)
    return (c.R * 0.299 + c.G * 0.587 + c.B * 0.114) < 0.25
end

local findEntityImage

local function makeEntityBar(page, title)
    local row = baseRow(page, 100)
    label({
        Text = string.upper(title), TextSize = 10, Font = FONT_BOLD, TextColor3 = Theme.sub,
        Position = UDim2.fromOffset(14, 9), Size = UDim2.new(1, -28, 0, 13), Parent = row,
    })
    local info = label({
        Text = "", TextSize = 10, Font = FONT_MONO, TextColor3 = Theme.sub, TextXAlignment = Enum.TextXAlignment.Right,
        Position = UDim2.fromOffset(14, 9), Size = UDim2.new(1, -28, 0, 13), Parent = row,
    })
    local lane = create("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 1, 0), Parent = row,
    })
    create("Frame", {
        Position = UDim2.fromOffset(0, 50), Size = UDim2.new(1, 0, 0, 8), BackgroundColor3 = Theme.bg,
        BorderSizePixel = 0, Parent = lane,
    }, { pill(), stroke(Theme.stroke, 1, 0) })
    local leftLbl = label({
        Text = "", TextSize = 10, Font = FONT_MONO, TextColor3 = Theme.sub,
        Position = UDim2.fromOffset(0, 82), Size = UDim2.new(0.5, 0, 0, 14), Parent = lane,
    })
    local rightLbl = label({
        Text = "", TextSize = 10, Font = FONT_MONO, TextColor3 = Theme.sub, TextXAlignment = Enum.TextXAlignment.Right,
        Position = UDim2.new(0.5, 0, 0, 82), Size = UDim2.new(0.5, 0, 0, 14), Parent = lane,
    })

    local pool, widths = {}, {}

    local function textW(name)
        local w = widths[name]
        if not w then
            local ok, size = pcall(function()
                return TextService:GetTextSize(name, 10, FONT_BOLD, Vector2.new(1000, 20))
            end)
            w = (ok and size.X or #name * 6) + 6
            widths[name] = w
        end
        return w
    end

    local function ensure(key)
        local e = pool[key]
        if e then return e end
        local ds = stroke(Theme.card, 2, 0)
        local dot = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(0, 54), Size = UDim2.fromOffset(12, 12),
            BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 3, Parent = lane,
        }, { pill(), ds })
        local img = create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(0, 54), Size = UDim2.fromOffset(22, 22),
            BackgroundTransparency = 1, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Fit,
            Visible = false, ZIndex = 3, Parent = lane,
        })
        local lbl = label({
            Text = "", TextSize = 10, Font = FONT_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
            TextStrokeTransparency = 0.4, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(40, 14),
            Position = UDim2.fromOffset(0, 26), ZIndex = 4, Parent = lane,
        })
        e = { dot = dot, img = img, stroke = ds, label = lbl, init = false, hasImg = false, lastTry = 0 }
        pool[key] = e
        return e
    end

    return function(items, leftText, rightText)
        leftLbl.Text, rightLbl.Text = leftText or "", rightText or ""
        info.Text = string.format("%d entities", #items)
        table.sort(items, function(a, b) return a.frac < b.frac end)

        local seen = {}
        local lastA, lastB = -1e9, -1e9
        for _, it in ipairs(items) do
            seen[it.key] = true
            local e = ensure(it.key)
            local w = textW(it.name)
            local x = it.frac * TRACK_W
            local cx = math.clamp(x, w / 2 - 12, TRACK_W - w / 2 + 12)
            local l, r = cx - w / 2, cx + w / 2
            local y
            if l >= lastA + 3 then
                y, lastA = 26, r
            elseif l >= lastB + 3 then
                y, lastB = 68, r
            elseif lastA <= lastB then
                y, lastA = 26, math.max(lastA, r)
            else
                y, lastB = 68, math.max(lastB, r)
            end

            local dark = isDark(it.color)
            e.label.Text = it.name
            e.label.Size = UDim2.fromOffset(w, 14)
            e.label.TextColor3 = it.color
            e.label.TextStrokeColor3 = dark and WHITE or Color3.new(0, 0, 0)
            e.dot.BackgroundColor3 = it.color
            e.stroke.Color = dark and WHITE or Theme.card

            -- the entity picture replaces the dot (dot stays as fallback when there is no picture)
            if it.entity and not e.hasImg and os.clock() - e.lastTry > 1 then
                e.lastTry = os.clock()
                local okI, src = pcall(findEntityImage, it.entity)
                if okI and src then
                    e.img.Image = src.Image
                    e.img.ImageRectOffset = src.Offset
                    e.img.ImageRectSize = src.Size
                    e.hasImg = true
                end
            end
            e.img.Visible = e.hasImg
            e.dot.Visible = not e.hasImg

            local dp, lp = UDim2.fromOffset(x, 54), UDim2.fromOffset(cx, y)
            if e.init then
                tween(e.dot, 0.3, { Position = dp }, Enum.EasingStyle.Quint)
                tween(e.img, 0.3, { Position = dp }, Enum.EasingStyle.Quint)
                tween(e.label, 0.3, { Position = lp }, Enum.EasingStyle.Quint)
            else
                e.dot.Position, e.img.Position, e.label.Position = dp, dp, lp
                e.init = true
            end
        end

        for key, e in pairs(pool) do
            if not seen[key] then
                e.dot:Destroy()
                e.img:Destroy()
                e.label:Destroy()
                pool[key] = nil
            end
        end
    end
end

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
        BackgroundColor3 = WHITE, AutoButtonColor = false, BorderSizePixel = 0, Parent = row,
    }, { corner(8) })
    accentGrad(45).Parent = ok
    box.FocusLost:Connect(function(enter) if enter then onSubmit(box.Text) end end)
    ok.Activated:Connect(function() onSubmit(box.Text) end)
end

local notify

do
local ToastHolder = create("Frame", {
    Name = "Toasts", ZIndex = 40, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 56),
    Size = UDim2.fromOffset(math.clamp(vp.X - 90, 230, 320), 0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1, Parent = ScreenGui,
}, {
    create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
})

local CornerHolder = create("Frame", {
    Name = "CornerToasts", ZIndex = 40, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 56),
    Size = UDim2.fromOffset(math.clamp(vp.X - 90, 200, 260), 0), AutomaticSize = Enum.AutomaticSize.Y,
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
    -- border lives on its own frame (outside the CanvasGroup) so the corners stay clean
    local ring = create("Frame", {
        Size = UDim2.new(1, 0, 0, TOAST_H), BackgroundTransparency = 1, BorderSizePixel = 0,
        ZIndex = 5, Parent = wrap,
    }, { corner(12) })
    local ringStroke = create("UIStroke", {
        Color = WHITE, Thickness = 1.5, Transparency = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ring,
    })
    create("UIGradient", {
        Color = ColorSequence.new(color, isDark(color) and Theme.accent2 or color:Lerp(WHITE, 0.5)),
        Rotation = 35, Parent = ringStroke,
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

bind(RunService.Heartbeat, function(dt)
    winGrad.Rotation = (winGrad.Rotation + dt * 50) % 360
end)

local function getAllEntities()
    local list = {}
    local folder = Workspace:FindFirstChild("Entities")
    if not folder then return list end
    for _, c in ipairs(folder:GetChildren()) do
        if c:IsA("Model") or c:IsA("BasePart") then table.insert(list, c) end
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
    local list = getAllEntities()
    table.sort(list, naturalLess)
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

local firstSeen = setmetatable({}, { __mode = "k" })
local entityColor
do
-- Main source: Workspace.Entities[name].HumanoidRootPart.PointLight
-- The table below is only used when an entity has no light at all.
local C = {
    darkblue = Color3.fromRGB(45, 85, 235), blue = Color3.fromRGB(40, 130, 255), cyan = Color3.fromRGB(0, 230, 255),
    turquoise = Color3.fromRGB(64, 224, 208), green = Color3.fromRGB(50, 220, 70), darkgreen = Color3.fromRGB(0, 150, 60),
    greenish = Color3.fromRGB(140, 215, 125), tealgreen = Color3.fromRGB(0, 175, 150), lime = Color3.fromRGB(160, 255, 40),
    lightlime = Color3.fromRGB(205, 255, 130), yellow = Color3.fromRGB(255, 225, 40), orange = Color3.fromRGB(255, 150, 30),
    red = Color3.fromRGB(255, 50, 50), darkred = Color3.fromRGB(190, 25, 30), lightred = Color3.fromRGB(255, 120, 120),
    pink = Color3.fromRGB(255, 105, 180), lightpink = Color3.fromRGB(255, 175, 215), magenta = Color3.fromRGB(255, 0, 255),
    purplemagenta = Color3.fromRGB(190, 50, 220), pinkpurple = Color3.fromRGB(205, 95, 205),
    purple = Color3.fromRGB(160, 50, 240), violet = Color3.fromRGB(125, 80, 255), darkpurple = Color3.fromRGB(95, 35, 155),
    white = Color3.fromRGB(255, 255, 255), black = Color3.fromRGB(0, 0, 0), gray = Color3.fromRGB(150, 150, 150),
}
local CYCLE_TIME, APPEAR_TIME = 1.3, 6
local TABLE = {}
local function reg(spec, ...)
    for _, n in ipairs({ ... }) do TABLE[string.lower(n)] = spec end
end
local function cyc(...) return { cycle = { ... } } end
reg(C.darkblue, "A-10")
reg(C.cyan, "X-10", "A-150", "Sad Billy")
reg(C.green, "A-35", "A-221", "CHA-1", "XV-5", "X-247", "XX-60", "Ay eight ee", "X-100", "XX-100")
reg(C.pink, "X-35", "TLAB-278", "DG-1", "Tabble Bobb")
reg(C.red, "A-60", "BM-1", "A-50", "Bully Billy", "XX-10", "Awesome-60", "A-260",
    "SCARY-15", "SCARY-120", "SCAMY-120", "SCARY-150", "SCARY-183", "SCARY-245", "SCARY-300",
    "SCARY-350", "SCARE-60")
reg(C.yellow, "X-60", "A-120", "M-120", "E-1")
reg(C.darkgreen, "A-80")
reg(C.purplemagenta, "A-100")
reg(C.orange, "A-183", "A-258", "E-22", "Ay two hundred and fifty eight")
reg(C.white, "A-200", "A-300", "E-200", "V-50", "Awesome-200", "A-400", "SCARY-200", "SCARY-332",
    "SCARE-200", "SCARV-5", "SCARV-50", "John")
reg(C.black, "X-200", "SCARV-27", "SCARV-35")
reg(C.turquoise, "A-245", "XXV-5")
reg(C.purple, "A-246", "V-5", "A-247", "Purple Billy")
reg(C.violet, "A-278", "Bille Bobb")
reg(C.blue, "ULB-278", "XE-22", "Billy", "XX-35", "Blueh Bobb", "SCARE-22")
reg(C.tealgreen, "A-332")
reg(C.greenish, "XE-1")
reg(C.darkred, "E-42", "E-60", "A-1", "Noah")
reg(C.pinkpurple, "V-27")
reg(C.magenta, "V-35", "SCARY-100")
reg(C.lime, "A-220")
reg(C.darkpurple, "X-220")
reg(C.lightpink, "XXE-1")
reg(C.gray, "XX-200")
reg(C.lightlime, "XXE-22")
reg(C.lightred, "SCARE-42")
reg(cyc(C.white, C.red, C.green, C.blue, C.black), "A-350")
reg(cyc(C.black, C.pink), "E-142", "SCARE-142")
reg(cyc(C.white, C.green), "E-144", "SCARE-144")
reg(cyc(C.black, C.white), "SCARY-60")
reg({ rainbow = true }, "Rainbow-200")
reg({ base = C.red, appear = C.green }, "SCARY-35")

local lightCache = setmetatable({}, { __mode = "k" })

local function findLight(entity)
    local hrp = entity.Name == "HumanoidRootPart" and entity or entity:FindFirstChild("HumanoidRootPart")
    local l = hrp and hrp:FindFirstChild("PointLight")
    if l and l:IsA("Light") then return l, true end
    return entity:FindFirstChildWhichIsA("Light", true), false
end

entityColor = function(entity)
    local now = os.clock()
    local c = lightCache[entity]
    -- keep looking until the HumanoidRootPart light has loaded
    if not c or (c.light and not c.light.Parent) or (not c.exact and now - c.t > 0.5) then
        local light, exact = findLight(entity)
        c = { light = light, exact = exact, t = now }
        lightCache[entity] = c
    end
    if c.light then return c.light.Color end -- read live, so colour transitions follow the light

    local spec = TABLE[string.lower(entity.Name)]
    if typeof(spec) == "Color3" then return spec end
    if spec then
        if spec.rainbow then return Color3.fromHSV((now * 0.4) % 1, 1, 1) end
        if spec.cycle then return spec.cycle[math.floor(now / CYCLE_TIME) % #spec.cycle + 1] end
        local seen = firstSeen[entity]
        return (seen and now - seen < APPEAR_TIME) and spec.appear or spec.base
    end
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
        Name = "EntityESP", Adornee = root, AlwaysOnTop = true, Size = UDim2.fromOffset(220, 24),
        StudsOffset = Vector3.new(0, 3, 0), ResetOnSpawn = false, Parent = ESPFolder,
    })
    local lbl = label({
        Text = entity.Name, TextSize = 15, Font = FONT_BOLD, TextColor3 = color,
        TextStrokeTransparency = 0.25, TextXAlignment = Enum.TextXAlignment.Center,
        Size = UDim2.fromScale(1, 1), Parent = gui,
    })
    local hl = create("Highlight", {
        Adornee = entity, FillColor = color, OutlineColor = color, FillTransparency = 0.78,
        OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Parent = ESPFolder,
    })
    ESP.items[entity] = { gui = gui, label = lbl, hl = hl }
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
                        item.label.Text = string.format("%s | %dm", entity.Name, dist)
                        local c = entityColor(entity)
                        local dark = isDark(c)
                        item.label.TextColor3 = c
                        item.label.TextStrokeColor3 = dark and Color3.new(1, 1, 1) or Color3.new(0, 0, 0)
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
local specOpen, specClose, specStep

do
local SpecAudio = { originals = setmetatable({}, { __mode = "k" }) }

local function restoreSpectateAudio()
    for sound, original in pairs(SpecAudio.originals) do
        if sound and sound.Parent then pcall(function() sound.Volume = original end) end
    end
    table.clear(SpecAudio.originals)
end

local function updateSpectateAudio()
    if not Spec.active or not Spec.entity then return end
    local selected = Spec.entity
    for _, entity in ipairs(getAllEntities()) do
        for _, obj in ipairs(entity:GetDescendants()) do
            if obj:IsA("Sound") then
                if SpecAudio.originals[obj] == nil then SpecAudio.originals[obj] = obj.Volume end
                pcall(function() obj.Volume = (entity == selected) and 1.5 or 0 end)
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
    local list = getEntities()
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
    local list = getEntities()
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
local TrackerEvents = { spawned = "—", despawned = "—" }

-- Centered alert card with the entity picture
local alertNotify
do
local AlertHolder = create("Frame", {
    Name = "Alerts", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.32),
    Size = UDim2.fromOffset(math.clamp(vp.X - 60, 240, 360), 0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1, ZIndex = 30, Parent = ScreenGui,
}, {
    create("UIListLayout", {
        Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
    }),
})

-- Finds the entity picture in any MonsterGui / BillboardGui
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
    local roots = { entity }

    for _, root in ipairs(roots) do
        for _, nm in ipairs(IMAGE_GUI_NAMES) do
            local gui = (root.Name == nm) and root or root:FindFirstChild(nm, true)
            if gui then
                local r = imageFrom(gui)
                if r then return r end
            end
        end
    end
    -- last resort: any BillboardGui object inside the entity
    for _, d in ipairs(entity:GetDescendants()) do
        if d:IsA("BillboardGui") then
            local r = imageFrom(d)
            if r then return r end
        end
    end
    return nil
end

local activeAlerts, alertN = {}, 0
local ALERT_SHOW = 4

local function dismissAlert(a, instant)
    if a.dead then return end
    a.dead = true
    local i = table.find(activeAlerts, a)
    if i then table.remove(activeAlerts, i) end
    if instant then
        if a.wrap.Parent then a.wrap:Destroy() end
        return
    end
    tween(a.card, 0.25, { GroupTransparency = 1 })
    if a.ringStroke then tween(a.ringStroke, 0.25, { Transparency = 1 }) end
    tween(a.wrap, 0.3, { Size = UDim2.new(1, 0, 0, 0) })
    task.delay(0.35, function() if a.wrap.Parent then a.wrap:Destroy() end end)
end

alertNotify = function(entity)
    local color = entityColor(entity)
    local accent = isDark(color) and WHITE or color

    -- only one alert at a time: a new one replaces the current one right away
    while #activeAlerts >= 1 do dismissAlert(activeAlerts[1], true) end

    alertN += 1
    local wrap = create("Frame", {
        Size = UDim2.new(1, 0, 0, 84), BackgroundTransparency = 1,
        LayoutOrder = alertN, ZIndex = 30, Parent = AlertHolder,
    })
    local card = create("CanvasGroup", {
        Size = UDim2.new(1, 0, 0, 84), BackgroundColor3 = Theme.header, GroupTransparency = 1,
        ZIndex = 31, Parent = wrap,
    }, { corner(14) })
    -- border on its own frame (outside the CanvasGroup) so the corners stay clean
    local ring = create("Frame", {
        Size = UDim2.new(1, 0, 0, 84), BackgroundTransparency = 1, BorderSizePixel = 0,
        ZIndex = 33, Parent = wrap,
    }, { corner(14) })
    local ringStroke = create("UIStroke", {
        Color = WHITE, Thickness = 2, Transparency = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ring,
    })
    create("UIGradient", {
        Color = ColorSequence.new(accent, isDark(color) and Theme.accent2 or color:Lerp(WHITE, 0.5)),
        Rotation = 35, Parent = ringStroke,
    })

    -- picture only: no frame, no background, no rounded corners
    local img = create("ImageLabel", {
        BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
        Size = UDim2.fromOffset(64, 64), Position = UDim2.fromOffset(10, 10),
        ScaleType = Enum.ScaleType.Fit, ZIndex = 32, Parent = card,
    })

    local nameLbl = label({
        Text = "<b>" .. richName(entity.Name, color) .. "</b>", RichText = true, TextSize = 16,
        Font = FONT_BOLD, TextTruncate = Enum.TextTruncate.AtEnd,
        Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 20), Parent = card,
    })
    local descLbl = label({
        Text = "The entity appeared, hide.", TextSize = 12, Font = FONT_MED, TextColor3 = Theme.text,
        TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
        Position = UDim2.fromOffset(12, 32), Size = UDim2.new(1, -24, 0, 44), Parent = card,
    })
    local track = create("Frame", {
        Position = UDim2.new(0, 10, 1, -6), Size = UDim2.new(1, -20, 0, 2),
        BackgroundColor3 = Theme.stroke, BackgroundTransparency = 0.4, BorderSizePixel = 0, Parent = card,
    }, { pill() })
    local bar = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = accent, BorderSizePixel = 0, Parent = track }, { pill() })

    local a = { wrap = wrap, card = card, ringStroke = ringStroke, dead = false }
    table.insert(activeAlerts, a)

    -- the picture may load a moment after the entity spawns: retry for a bit
    task.spawn(function()
        local t0 = os.clock()
        while not a.dead and os.clock() - t0 < 2 do
            local ok, src = pcall(findEntityImage, entity)
            if ok and src then
                img.Image = src.Image
                img.ImageRectOffset = src.Offset
                img.ImageRectSize = src.Size
                img.Visible = true
                nameLbl.Position = UDim2.fromOffset(86, 10)
                nameLbl.Size = UDim2.new(1, -96, 0, 20)
                descLbl.Position = UDim2.fromOffset(86, 32)
                descLbl.Size = UDim2.new(1, -96, 0, 44)
                return
            end
            task.wait(0.1)
        end
    end)
    tween(card, 0.25, { GroupTransparency = 0 })
    tween(ringStroke, 0.25, { Transparency = 0.1 })
    tween(bar, ALERT_SHOW, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
    task.delay(ALERT_SHOW, function() dismissAlert(a) end)
end
end

local function onEntitySpawned(entity)
    firstSeen[entity] = os.clock()
    TrackerEvents.spawned = entity.Name
    if not AlertOn then return end

    task.spawn(function()
        task.wait(0.15)
        if entity.Parent then alertNotify(entity) end
    end)
end

local function onEntityRemoved(entity)
    TrackerEvents.despawned = entity.Name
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
local AV_TRIGGER_Y = 2 -- Anti-Void only acts when the player reaches this height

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

        -- above Y = 2 nothing happens; standing on real ground does not count either
        if pos.Y > AV_TRIGGER_Y or hum.FloorMaterial ~= Enum.Material.Air then return end

        local off = (hum.RigType == Enum.HumanoidRigType.R6) and 3 or (hrp.Size.Y / 2 + hum.HipHeight)
        AV.floorY = AV_TRIGGER_Y - off
        local floor = create("Part", {
            Name = "WTRALD_AntiVoid", Anchored = true, CanCollide = true, CastShadow = false,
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

local function doorTarget(room)
    local d = room:FindFirstChild("Door")
    if not d then return nil end
    return d:FindFirstChild("Door") or d
end

local function collectPrompts(target, withClick)
    local list = {}
    if not target then return list end
    local function ok(o) return o:IsA("ProximityPrompt") or (withClick and o:IsA("ClickDetector")) end
    if ok(target) then return { target } end
    for _, d in ipairs(target:GetDescendants()) do
        if ok(d) then table.insert(list, d) end
    end
    return list
end

local promptCache = setmetatable({}, { __mode = "k" })
local crateCache = setmetatable({}, { __mode = "k" })

local function cacheAlive(c)
    if #c.list == 0 then return false end
    for _, o in ipairs(c.list) do
        if not o.Parent then return false end
    end
    return true
end

-- Workspace.Rooms.<room>.Door.Door (fallback: any prompt inside Door)
local function getDoorPrompts(room)
    local now = os.clock()
    local c = promptCache[room]
    if c and (cacheAlive(c) or (#c.list == 0 and now - c.t < 1)) then return c.list end
    local d = room:FindFirstChild("Door")
    local list = {}
    if d then
        list = collectPrompts(d:FindFirstChild("Door"))
        if #list == 0 then list = collectPrompts(d) end
    end
    promptCache[room] = { list = list, t = now }
    return list
end

local Auto = { doors = false, crates = false, reportDoors = false }
local Stats = { rooms = 0, doors = 0, crates = 0, fired = 0 }
local lastFire = setmetatable({}, { __mode = "k" })
local resetOpened

do
local originalDist = setmetatable({}, { __mode = "k" })
local budget = 0

local function triggerPrompt(prompt)
    -- remember the real distance once, so 0.2s refiring does not lose it
    if originalDist[prompt] == nil then originalDist[prompt] = prompt.MaxActivationDistance end
    pcall(function()
        prompt.HoldDuration = 0
        prompt.RequiresLineOfSight = false
        prompt.MaxActivationDistance = math.max(originalDist[prompt], 1000)
    end)
    local ok = false
    if fireproximityprompt then ok = pcall(fireproximityprompt, prompt) end
    if not ok then
        task.spawn(function()
            pcall(function()
                prompt:InputHoldBegin()
                task.wait(0.05)
                prompt:InputHoldEnd()
            end)
        end)
    end
    local token = os.clock()
    lastFire[prompt] = token
    task.delay(0.4, function()
        if lastFire[prompt] == token then
            pcall(function() prompt.MaxActivationDistance = originalDist[prompt] end)
        end
    end)
end

local function fireObj(obj)
    local last = lastFire[obj]
    if obj:IsA("ClickDetector") then
        if last or not fireclickdetector then return false end -- one click per detector
        lastFire[obj] = os.clock()
        pcall(fireclickdetector, obj)
        return true
    end
    if not last or (obj.Enabled and os.clock() - last >= RETRY_AFTER) then
        triggerPrompt(obj)
        return true
    end
    return false
end

-- crates sit at different depths: any descendant named "OpenableCrate"
local function getCratePrompts(room)
    local c = crateCache[room]
    local now = os.clock()
    if c and (cacheAlive(c) or now - c.t < c.wait) then return c.list end
    if budget <= 0 then return c and c.list or {} end -- limit heavy searches per tick
    budget -= 1
    local list = {}
    for _, d in ipairs(room:GetDescendants()) do
        if d.Name == "OpenableCrate" then
            for _, o in ipairs(collectPrompts(d, true)) do table.insert(list, o) end
        end
    end
    crateCache[room] = { list = list, t = now, wait = 15 + math.random() * 10 }
    return list
end

function resetOpened()
    table.clear(lastFire)
    table.clear(promptCache)
    table.clear(crateCache)
    Stats.fired = 0
end

task.spawn(function()
    while ScreenGui.Parent do
        pcall(function()
            local folder = Workspace:FindFirstChild("Rooms")
            local rooms = folder and folder:GetChildren() or {}
            local doors, crates = 0, 0
            budget = 3
            for _, room in ipairs(rooms) do
                if DOOR_SET[room.Name] then
                    doors += 1
                    if Auto.doors and not IS_BLOCKED then
                        for _, p in ipairs(getDoorPrompts(room)) do
                            if p.Parent and fireObj(p) then Stats.fired += 1 end
                        end
                    end
                end
                if Auto.crates and not IS_BLOCKED then
                    for _, o in ipairs(getCratePrompts(room)) do
                        if o.Parent then
                            crates += 1
                            if fireObj(o) then Stats.fired += 1 end
                        end
                    end
                end
            end
            Stats.rooms, Stats.doors, Stats.crates = #rooms, doors, crates
            if Auto.doors and Auto.reportDoors then
                Auto.reportDoors = false
                notify(string.format("<b>Doors</b>: %d door rooms found.", doors), doors > 0 and Theme.on or Theme.danger, 4)
            end
        end)
        task.wait(0.1)
    end
end)
end

local function doorFrame(inst)
    if inst:IsA("BasePart") then return inst.CFrame, inst.Size end
    if inst:IsA("Model") then
        local cf, size = inst:GetBoundingBox()
        if size.Magnitude > 0 then return cf, size end
        return nil
    end
    local part = inst:FindFirstChildWhichIsA("BasePart", true)
    if part then return part.CFrame, part.Size end
    return nil
end

-- Rooms are numbered by the order they appear in Workspace.Rooms (new rooms get higher numbers)
local roomSeq = setmetatable({}, { __mode = "k" })
local seqN = 0

local function getDoorRooms()
    local out = {}
    local folder = Workspace:FindFirstChild("Rooms")
    if not folder then return out end
    for _, room in ipairs(folder:GetChildren()) do
        if not roomSeq[room] then
            seqN += 1
            roomSeq[room] = seqN
        end
        if DOOR_SET[room.Name] then
            local door = doorTarget(room)
            if door then table.insert(out, { room = room, door = door, seq = roomSeq[room] }) end
        end
    end
    table.sort(out, function(a, b) return a.seq < b.seq end)
    return out
end

task.spawn(function()
    while ScreenGui.Parent do
        pcall(getDoorRooms) -- record the creation order as rooms appear
        task.wait(0.25)
    end
end)

-- current room = newest room whose door is still waiting; otherwise the newest door
local function getPendingRoom()
    local list = getDoorRooms()
    for i = #list, math.max(1, #list - 5), -1 do
        local info = list[i]
        if info then
            for _, p in ipairs(getDoorPrompts(info.room)) do
                if p.Parent and p.Enabled then return info, true end
            end
        end
    end
    return list[#list], false
end

local function getFirstRoom()
    return getDoorRooms()[1]
end

local function isSpotFree(pos, char)
    local params = OverlapParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { char }
    for _, part in ipairs(Workspace:GetPartBoundsInBox(CFrame.new(pos), Vector3.new(2.5, 4, 2.5), params)) do
        if part.CanCollide then return false end
    end
    return true
end

local function teleportToLastRoom()
    local hrp, hum = getHRP(), getHum()
    if not hrp or not hum then
        notify("Character not loaded or currently dead.", Theme.warn)
        return
    end
    local t, pending = getPendingRoom()
    if not t then
        notify("No doors found in <b>Workspace.Rooms</b>.", Theme.warn)
        return
    end

    -- a far room may not be streamed to the client yet
    local pivot = t.room:IsA("Model") and t.room:GetPivot().Position or nil
    local cf, size = doorFrame(t.door)
    local goal = cf and cf.Position or pivot
    if goal then pcall(function() LocalPlayer:RequestStreamAroundAsync(goal, 3) end) end
    t.door = doorTarget(t.room) or t.door
    cf, size = doorFrame(t.door)
    if not cf then
        notify("The door of the current room is not loaded yet, try again.", Theme.warn)
        return
    end

    -- the thinnest horizontal axis of the door is its facing direction
    local axis = (size.X < size.Z) and cf.RightVector or cf.LookVector
    axis = Vector3.new(axis.X, 0, axis.Z)
    axis = axis.Magnitude > 0.01 and axis.Unit or Vector3.new(0, 0, 1)

    -- stand on the side of the door that belongs to its room
    local center
    if t.room:IsA("Model") then center = t.room:GetBoundingBox().Position end
    center = center or hrp.Position
    if (center - cf.Position):Dot(axis) < 0 then axis = -axis end

    local char = LocalPlayer.Character
    local height = (hum.RigType == Enum.HumanoidRigType.R6) and 3 or (hrp.Size.Y / 2 + hum.HipHeight)
    local ray = RaycastParams.new()
    ray.FilterType = Enum.RaycastFilterType.Exclude
    ray.FilterDescendantsInstances = { char }

    local target, fallback
    for _, dist in ipairs({ 4, 6, 2.5, 9, -4, -6 }) do
        local p = cf.Position + axis * dist
        local hit = Workspace:Raycast(Vector3.new(p.X, cf.Position.Y + 1, p.Z), Vector3.new(0, -30, 0), ray)
        if hit then
            local spot = Vector3.new(p.X, hit.Position.Y + height + 0.2, p.Z)
            fallback = fallback or spot
            if isSpotFree(spot + Vector3.new(0, 0.4, 0), char) then target = spot break end
        end
    end
    target = target or fallback or (cf.Position + axis * 4 + Vector3.new(0, 1, 0))

    if hum.SeatPart then hum.Sit = false end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    char:PivotTo(CFrame.lookAt(target, Vector3.new(cf.Position.X, target.Y, cf.Position.Z)))
    notify(string.format(pending and "At the door of <b>%s</b>." or "All doors open - at the newest one, <b>%s</b>.",
        esc(t.room.Name)), pending and Theme.on or Theme.warn)
end

local AutoHide = {
    on = false, side = -1, origin = nil, moved = false,
    track = setmetatable({}, { __mode = "k" }),
    list = {}, listT = 0,
    clearSince = nil, asked = false, prompt = nil,
    CLEAR_RADIUS = 1000, CLEAR_TIME = 8, PROMPT_TIME = 30,
    TRIGGER = 140, REACT_TIME = 0.9, SPEED_CAP = 4000,
}

do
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

function AutoHide.refreshHideEntities(now)
    if now - AutoHide.listT >= 0.1 then
        AutoHide.list, AutoHide.listT = getAllEntities(), now
    end
    for _, e in ipairs(AutoHide.list) do
        if e.Parent then AutoHide.sampleEntity(e, now) end
    end
end

local function findThreatNear(position, now)
    local best, bestReach
    for _, entity in ipairs(AutoHide.list) do
        if entity.Parent then
            local ok, pos = pcall(entityPos, entity)
            if ok and typeof(pos) == "Vector3" then
                local tr = AutoHide.track[entity]
                local reach = AutoHide.TRIGGER + (tr and tr.speed or 0) * AutoHide.REACT_TIME
                if (pos - position).Magnitude <= reach and (not best or reach > bestReach) then
                    best, bestReach = entity, reach
                end
            end
        end
    end
    return best, bestReach
end

function AutoHide.anyThreatWithin(position, radius)
    for _, entity in ipairs(AutoHide.list) do
        if entity.Parent then
            local ok, pos = pcall(entityPos, entity)
            if ok and typeof(pos) == "Vector3" and (pos - position).Magnitude <= radius then return true end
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

    local threat, reach = findThreatNear(hrp.Position, now)
    if threat then
        AutoHide.clearSince, AutoHide.asked = nil, false
        AutoHide.closePrompt()
        if not AutoHide.moved or not AutoHide.origin then AutoHide.origin = hrp.CFrame end
        local offset = math.floor(math.clamp(reach + 200, 300, 8000))
        local cur = hrp.CFrame
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.CFrame = CFrame.new(hrp.Position + Vector3.new(AutoHide.side * offset, 0, 0)) * (cur - cur.Position)
        AutoHide.moved = true
        notify(string.format("%s is close, moved you %d studs away.", esc(threat.Name), offset), Theme.warn, 4)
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
                AutoHide.origin, AutoHide.moved = nil, false
                task.spawn(teleportToLastRoom)
            end, function()
                AutoHide.origin, AutoHide.moved = nil, false
            end)
        end
    end
end

bind(RunService.Heartbeat, function()
    local ok, err = pcall(AutoHide.autoHideStep)
    if not ok then warn("[WTRALD AutoHide] " .. tostring(err)) end
end)
end

-- Player ESP: "Display | 626m | 100hp"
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
Blk.doors = makeToggle(P, "Auto-Open Doors", "Instant prompt on every door (0.2s)", function(v)
    if v and IS_BLOCKED then
        Blk.doors.Set(false, true)
        notify("<b>Auto-Open Doors</b> is blocked for your account.", Theme.danger, 3)
        return
    end
    Auto.doors, Auto.reportDoors = v, v
    if v then
        if not fireproximityprompt then
            notify("Executor without <b>fireproximityprompt</b> - using fallback.", Theme.warn, 5)
        end
        notify("Auto-Open Doors <b>enabled</b>.", Theme.on, 2.5)
    end
end)
Blk.crates = makeToggle(P, "Auto-Open Crates", "Instant prompt on crates", function(v)
    if v and IS_BLOCKED then
        Blk.crates.Set(false, true)
        notify("<b>Auto-Open Crates</b> is blocked for your account.", Theme.danger, 3)
        return
    end
    Auto.crates = v
    if v then
        notify("Auto-Open Crates <b>enabled</b>.", Theme.on, 2.5)
        if not fireclickdetector then
            notify("Executor without <b>fireclickdetector</b> - only prompts are used.", Theme.warn, 4)
        end
    end
end)
makeButton(P, "Teleport to current room", "Newest door that is still closed", teleportToLastRoom)
makeButton(P, "Reset Opened Rooms", "Lets every prompt fire again", function()
    resetOpened()
    notify("Opened rooms reset.", Theme.accent2)
end)
local setDoorStat = makeStat(P, "Status")

P = pages.ESP
sectionLabel(P, "Entities")
makeToggle(P, "ESP Entities", "Name, distance and light color", setESP)
makeButton(P, "Spectate Entities", "Camera follows the entity; others muted", specOpen)
local setEspStat = makeStat(P, "Tracking")

sectionLabel(P, "Alerts")
makeToggle(P, "Alert Entities", "Notify when an entity spawns", setAlert)

sectionLabel(P, "Auto Hide")
Blk.hide = makeToggle(P, "Auto-Hide from entity", "Moves you sideways when an entity is close", function(v)
    if v and IS_BLOCKED then
        Blk.hide.Set(false, true)
        notify("<b>Auto-Hide</b> is blocked for your account.", Theme.danger, 3)
        return
    end
    AutoHide.on = v
    if not v then AutoHide.origin, AutoHide.moved = nil, false end
end)
makeButton(P, "Switch hide side", "Choose left or right (never forward/back)", function()
    AutoHide.side = -AutoHide.side
    notify("Auto hide side: <b>" .. (AutoHide.side < 0 and "Left" or "Right") .. "</b>.", Theme.accent)
end)

P = pages.Tracker
local TRACKER_RANGE = 1000
sectionLabel(P, "Threat radar")
local setTrackerStatus = makeStatus(P, "Detection status")
local setTrackerBar = makeEntityBar(P, "Entity map")
sectionLabel(P, "Activity")
local setTrackerSpawn, setTrackerDespawn = makeDualStat(P, "Last spawned", "Last despawned")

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

-- Chat tab: Firebase Realtime Database (REST). Never touches the Roblox chat.
local Chat = {
    DB = "https://rld-chat-8b60b-default-rtdb.firebaseio.com/",
    HOST = OWNER_NAME,
    LIMIT = 5, -- maximum entries shown in the chat
    BAD_WORDS = { "porra", "caralho", "puta", "fdp", "merda", "fuck", "shit", "bitch" },
    running = false, msgs = {}, order = {}, dbIds = {}, users = {},
    seen = {}, deleted = {}, fresh = {}, floor = nil, allowAdmin = false,
    activeUntil = 0, errShown = false, loaded = false,
    MAX_STRIKES = 20,      -- bad words OR rapid-fire messages before the kick
    SPAM_GAP = 1,          -- messages closer than this (seconds) count as spam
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
}, { corner(16), stroke(Theme.accent, 2, 0.2) })
local chatScale = create("UIScale", { Scale = fitScale(), Parent = chatWin })
if Workspace.CurrentCamera then
    bind(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function() chatScale.Scale = fitScale() end)
end

local chatTop = create("Frame", {
    BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), Active = true, Parent = chatWin,
})
label({
    Text = "💬 Chat", Font = FONT_BLACK, TextSize = 15, Position = UDim2.fromOffset(12, 0),
    Size = UDim2.new(0, 90, 1, 0), Parent = chatTop,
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
    BackgroundColor3 = WHITE, AutoButtonColor = false, BorderSizePixel = 0, Parent = chatWin,
}, { corner(8) })
accentGrad(45).Parent = sendBtn

-- drag the chat window by its header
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

-- chat button, bottom-left corner
local chatToggle = create("TextButton", {
    Name = "ChatToggle", Text = "💬", TextSize = 22, Font = FONT_BOLD, TextColor3 = Theme.text,
    AutoButtonColor = false, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -12), Size = UDim2.fromOffset(44, 44),
    BackgroundColor3 = Theme.bg, BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 20, Parent = ScreenGui,
}, { corner(22), stroke(Theme.accent, 1.5, 0.3) })
chatToggle.Activated:Connect(function() chatWin.Visible = not chatWin.Visible end)

-- keep the Roblox chat hidden while the script is loaded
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

-- owner only: delete every message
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

-- one channel per server, so people only talk to those in the same server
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

-- speech bubble above a player's head, drawn by the script (script users see it)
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

-- Firebase REST helper: returns decoded JSON (or nil), HTTP status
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

-- messages ------------------------------------------------------------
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

-- delete on the database; the message stays hidden so a late poll cannot bring it back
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

    -- Firebase keys sort by creation time, so the order never gets mixed up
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
    if Chat.floor and id < Chat.floor then return false end -- older than what the chat already dropped
    local text = tostring(rec.m or "")
    local uid = tonumber(rec.i)
    if text == "" or not uid then return false end

    -- host removes bad words for everyone
    if Chat.isBad(text) then
        if Chat.isHost then Chat.deleteRemote(id) end
        return false
    end

    -- the name comes from the real player in the server, not from what the record claims
    local plr = Players:GetPlayerByUserId(uid)
    local name = plr and plr.DisplayName or tostring(rec.d or rec.u or "?")

    local own = uid == LocalPlayer.UserId
    local isOwner = plr ~= nil and plr.Name == Chat.HOST
    local tag = isOwner and '<font color="#FFD966"><b>👑 Owner</b></font>  ' or '<font color="#9EA3B8">👤 Member</font>  '
    local who = "<b>" .. esc(name) .. "</b>"
    if isOwner then who = '<font color="#BFFF00">' .. who .. "</font>" end -- lime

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

-- polling -------------------------------------------------------------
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
    -- on the first load, remember where the window starts so older messages never "come back"
    if not Chat.loaded and #keys >= Chat.LIMIT then Chat.floor = keys[1] end
    for _, k in ipairs(keys) do
        set[k] = true
        if Chat.upsert(k, data[k]) then Chat.activeUntil = os.clock() + 30 end
    end
    -- messages deleted on the database disappear here too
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

-- sending -------------------------------------------------------------
function Chat.kickSelf()
    Chat.running = false
    pcall(function() LocalPlayer:Kick(Chat.KICK_MSG) end)
end

function Chat.send(text)
    text = string.gsub(tostring(text or ""), "^%s+", "")
    text = string.gsub(text, "%s+$", "")
    if text == "" then return end

    -- spam guard: too many messages in a row, too fast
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

    -- bad word guard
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
            if os.clock() - lastPresence >= 8 then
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

-- Owner commands. A member is only affected after turning on "Allow Owner commands".
local Admin = { frozen = nil, busy = false }
do
local CMD_NAMES = { kill = "Kill", bring = "Bring", freeze = "Freeze", unfreeze = "Unfreeze", explode = "Explode", speed = "Set Speed", kick = "Kick" }

function Admin.unfreeze()
    if Admin.frozen and Admin.frozen.Parent then Admin.frozen.Anchored = false end
    Admin.frozen = nil
end

local function die()
    local char, hum = LocalPlayer.Character, getHum()
    Admin.unfreeze()
    if hum then hum.Health = 0 end
    if char then pcall(function() char:BreakJoints() end) end
end

local function ownerPlayer()
    local p = Players:FindFirstChild(OWNER_NAME)
    return p and p:IsA("Player") and p or nil
end

local function run(cmd)
    local owner = ownerPlayer()
    if not owner or not CMD_NAMES[cmd.c] then return end
    local hrp = getHRP()
    notify("👑 Owner used <b>" .. CMD_NAMES[cmd.c] .. "</b> on you.", Theme.warn, 4)

    if cmd.c == "kill" then
        die()
    elseif cmd.c == "bring" then
        local target = owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
        if hrp and target then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.CFrame = target.CFrame * CFrame.new(0, 0, -4)
        end
    elseif cmd.c == "freeze" then
        if hrp then
            hrp.Anchored = true
            Admin.frozen = hrp
        end
    elseif cmd.c == "unfreeze" then
        Admin.unfreeze()
    elseif cmd.c == "explode" then
        if hrp then
            create("Explosion", {
                Position = hrp.Position, BlastPressure = 0, DestroyJointRadiusPercent = 0, Parent = Workspace,
            })
        end
        die()
    elseif cmd.c == "kick" then
        pcall(function() LocalPlayer:Kick("You were kicked by the script Owner.") end)
    elseif cmd.c == "speed" then
        local n = tonumber(cmd.v)
        applySpeed(n and tostring(math.clamp(n, 0, 200)) or "")
    end
end

local function poll()
    local path = "/cmds/" .. LocalPlayer.UserId
    local data, status = Chat.req("GET", path)
    if status ~= 200 or type(data) ~= "table" then return end
    local keys = {}
    for k in pairs(data) do table.insert(keys, k) end
    table.sort(keys)
    for _, k in ipairs(keys) do
        local cmd = data[k]
        local _, del = Chat.req("DELETE", path .. "/" .. k)
        -- re-check the permission: it may have been turned off while waiting
        if del == 200 and Chat.allowAdmin and type(cmd) == "table" and math.abs(os.time() - (tonumber(cmd.t) or 0)) <= 120 then
            run(cmd)
        end
    end
end

function Admin.setAllow(v)
    Chat.allowAdmin = v
    if not v then Admin.unfreeze() end
    task.spawn(function()
        -- drop anything queued before the permission changed
        Admin.busy = true
        Chat.req("DELETE", "/cmds/" .. LocalPlayer.UserId)
        Admin.busy = false
        pcall(Chat.presence)
    end)
end

if not IS_OWNER then
    task.spawn(function()
        while ScreenGui.Parent do
            if Chat.allowAdmin and Chat.running and not Admin.busy then pcall(poll) end
            task.wait(1.5)
        end
    end)

    P = pages.Player
    sectionLabel(P, "Owner commands")
    makeToggle(P, "Allow Owner commands", "Kill, kick, bring, freeze, explode, speed", function(v)
        Admin.setAllow(v)
        notify(v and "The Owner can now use commands on you." or "Owner commands <b>blocked</b>.",
            v and Theme.warn or Theme.on, 3)
    end)
else
    -- owner panel
    local selected
    P = pages.Admin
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
                TextSize = 12, Font = FONT_BOLD, TextColor3 = u.allow and Theme.text or Theme.sub,
                BackgroundColor3 = u.plr == selected and Theme.cardHi or Theme.card, AutoButtonColor = false,
                Size = UDim2.new(1, 0, 0, 30), BorderSizePixel = 0, LayoutOrder = i, Parent = listFrame,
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
        task.spawn(function()
            local _, status = Chat.req("POST", "/cmds/" .. u.plr.UserId, { c = cmd, v = value, t = os.time() })
            if status == 200 then
                notify("<b>" .. CMD_NAMES[cmd] .. "</b> sent to " .. esc(u.plr.DisplayName) .. ".", Theme.on, 2)
            else
                notify("Failed to send (" .. tostring(status) .. ").", Theme.danger, 3)
            end
        end)
    end

    sectionLabel(P, "Commands")
    makeButton(P, "Kill", "Resets the member's character", function() send("kill") end, true)
    makeButton(P, "Bring", "Moves the member to you", function() send("bring") end)
    makeButton(P, "Freeze", "Locks the member in place", function() send("freeze") end)
    makeButton(P, "Unfreeze", "Releases the member", function() send("unfreeze") end)
    makeButton(P, "Explode", "Explosion on the member's screen + reset", function() send("explode") end, true)
    makeButton(P, "Kick", "Removes the member from the game", function()
        local u = findUser()
        Dialog.show({
            title = "Kick member",
            body = u and ("Kick <b>" .. esc(u.plr.DisplayName) .. "</b> from the game?") or "Kick the selected member?",
            bar = Theme.danger, confirmText = "Kick", confirmBg = Theme.danger, confirmFg = WHITE,
            onConfirm = function() send("kick") end,
        })
    end, true)
    makeInput(P, "Set Speed", "0-200 (empty = reset)", function(text) send("speed", text) end)
end
end

P = pages.Player
sectionLabel(P, "Script")
local function disableUI()
    Auto.doors, Auto.crates = false, false
    AutoHide.on = false
    AutoHide.origin, AutoHide.moved = nil, false
    AlertOn = false
    Chat.allowAdmin = false
    pcall(Admin.unfreeze)
    pcall(Chat.restoreRoblox)
    pcall(Chat.stop)
    pcall(setESP, false)
    pcall(specClose)
    pcall(setNoclip, false)
    pcall(setFullbright, false)
    pcall(setAntiVoid, false)
    pcall(setPlayerESP, false)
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

topBtn("close", -10, disableUI)
topBtn("minus", -46, function() setOpen(false) end)

task.spawn(function()
    while ScreenGui.Parent do
        pcall(function()
        setDoorStat(string.format("%d rooms · %d door rooms · %d crates · %d fired",
            Stats.rooms, Stats.doors, Stats.crates, Stats.fired))
        setEspStat(string.format("%d entities in Workspace.Entities", #getEntities()))

        local first = getFirstRoom()
        local room, pending = getPendingRoom()
        local startPos, endPos
        if first then
            local cf = doorFrame(first.door)
            if cf then startPos = cf.Position end
        end
        if room then
            local cf = doorFrame(room.door)
            if cf then endPos = cf.Position end
        end

        local reference = endPos or (getHRP() and getHRP().Position)
        local nearby = {}
        if reference then
            for _, entity in ipairs(getEntities()) do
                local ok, pos = pcall(entityPos, entity)
                if ok then
                    local dist = (pos - reference).Magnitude
                    if dist <= TRACKER_RANGE then table.insert(nearby, { entity = entity, dist = dist }) end
                end
            end
        end
        table.sort(nearby, function(a, b) return a.dist < b.dist end)
        local nearest = nearby[1]
        local tone = Theme.on
        if nearest then tone = nearest.dist < 250 and Theme.danger or (nearest.dist < 500 and Theme.warn or Theme.on) end
        setTrackerStatus(string.format("%s · %d entities in range",
            room and (pending and "Door pending" or "At last door") or "Player area", #nearby), tone)

        local barItems = {}
        if startPos and endPos then
            local axis = endPos - startPos
            local len2 = math.max(axis:Dot(axis), 1)
            for _, entity in ipairs(getEntities()) do
                local ok, pos = pcall(entityPos, entity)
                if ok and typeof(pos) == "Vector3" then
                    local f = math.clamp((pos - startPos):Dot(axis) / len2, 0, 1)
                    table.insert(barItems, { key = entity, entity = entity, name = entity.Name, frac = f, color = entityColor(entity) })
                end
            end
        end
        setTrackerBar(barItems, first and "First door" or "", room and "Current door" or "")

        setTrackerSpawn(TrackerEvents.spawned)
        setTrackerDespawn(TrackerEvents.despawned)

        end)
        task.wait(0.5)
    end
end)

selectTab("Doors")
setOpen(true)

ScreenGui.Destroying:Connect(function()
    Chat.allowAdmin = false
    pcall(Admin.unfreeze)
    pcall(Chat.restoreRoblox)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() ESPFolder:Destroy() end)
end)

notify("<b>" .. SCRIPT_NAME .. "</b> loaded.", Theme.on, 2.5)

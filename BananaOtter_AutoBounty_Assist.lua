-- Banana Otter Hub - Bounty Tracker
-- Script độc lập, chạy riêng được, không cần script chính.
-- Thống kê bounty của bạn (mốc bắt đầu, hiện tại, kiếm được), thời gian chạy, ID server, và ESP.
-- KHÔNG teleport, KHÔNG tấn công, không can thiệp người chơi khác.
-- Phím RightShift: ẩn/hiện bảng. Bấm dòng ID để sao chép.
-- Gỡ: bấm X trên bảng, hoặc gọi getgenv().BananaOtterBountyAssistUnload()

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local env = (getgenv and getgenv()) or _G
if env.BananaOtterBountyAssistUnload then pcall(env.BananaOtterBountyAssistUnload) end

local guiParent = (gethui and gethui()) or game:GetService("CoreGui")
local old = guiParent:FindFirstChild("BananaOtterBountyAssist")
if old then old:Destroy() end

-- ═══════════ BẢNG MÀU (giống script chính) ═══════════
local C = {
    Bg = Color3.fromRGB(18, 18, 20),
    Panel = Color3.fromRGB(24, 24, 27),
    Row = Color3.fromRGB(34, 34, 38),
    RowHover = Color3.fromRGB(48, 48, 53),
    Field = Color3.fromRGB(44, 44, 49),
    Line = Color3.fromRGB(62, 62, 68),
    Text = Color3.fromRGB(242, 243, 247),
    Sub = Color3.fromRGB(170, 170, 176),
    Accent = Color3.fromRGB(255, 198, 45),
    OnAccent = Color3.fromRGB(24, 20, 8),
    Danger = Color3.fromRGB(236, 92, 82),
    White = Color3.fromRGB(255, 255, 255),
}
local LOGO_FILE = "banana_otter_logo_v102.png"
local LOGO_B64 = [==[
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
dOiBV1IV9P8DwVY7hPkUz3sAAAAASUVORK5CYII=
]==]

local alive = true
local connections = {}
local function connect(signal, fn)
    local c = signal:Connect(fn)
    connections[#connections + 1] = c
    return c
end

-- ═══════════ CÀI ĐẶT (lưu lại giữa các lần chạy) ═══════════
local HttpService = game:GetService("HttpService")
local CONFIG_FILE = "banana_otter_bounty_assist.json"
local RANGES = { { "Tất cả", math.huge }, { "500", 500 }, { "1500", 1500 }, { "5000", 5000 } }
local cfg = { Enabled = false, Name = true, Bounty = true, Health = true, Distance = true, Range = 1, Visible = true }

pcall(function()
    if not (readfile and isfile and isfile(CONFIG_FILE)) then return end
    local saved = HttpService:JSONDecode(readfile(CONFIG_FILE))
    for key, default in pairs(cfg) do
        if type(saved[key]) == type(default) then cfg[key] = saved[key] end
    end
    local session = saved.Session
    if type(session) == "table" and type(session.Began) == "number" then cfg.Session = session end
    for _, key in ipairs({ "WindowPos", "BubblePos" }) do
        local v = saved[key]
        if type(v) == "table" and #v == 4 then cfg[key] = v end
    end
end)
if not RANGES[cfg.Range] then cfg.Range = 1 end

local function save()
    pcall(function()
        if writefile then writefile(CONFIG_FILE, HttpService:JSONEncode(cfg)) end
    end)
end

local function loadPos(t, default)
    if t then return UDim2.new(t[1], t[2], t[3], t[4]) end
    return default
end

-- ═══════════ THÀNH PHẦN UI ═══════════
local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function corner(o, r)
    return new("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end

local function stroke(o, color, thickness)
    return new("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = color,
        Thickness = thickness or 1,
    }, o)
end

local function tween(o, t, props, style)
    TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function label(parent, text, size, font, color, xalign)
    return new("TextLabel", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = text,
        TextSize = size,
        Font = font,
        TextColor3 = color,
        TextXAlignment = xalign or Enum.TextXAlignment.Left,
    }, parent)
end

-- Logo gốc của Banana Otter Hub, nhúng sẵn trong file
local logoAsset
pcall(function()
    local getAsset = getcustomasset or getsynasset
    if not (getAsset and writefile) then return end
    if not (isfile and isfile(LOGO_FILE)) then
        local lookup, chars = {}, "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        for i = 1, #chars do lookup[chars:sub(i, i)] = i - 1 end
        local out, buf, len = {}, 0, 0
        for ch in LOGO_B64:gmatch("[%w%+/]") do
            buf = buf * 64 + lookup[ch]
            len = len + 6
            if len >= 8 then
                len = len - 8
                local p = 2 ^ len
                out[#out + 1] = string.char(math.floor(buf / p))
                buf = buf % p
            end
        end
        writefile(LOGO_FILE, table.concat(out))
    end
    logoAsset = getAsset(LOGO_FILE)
end)

local function logo(parent, size, pos)
    local img = new("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = pos,
        Size = size,
        BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Fit,
    }, parent)
    if logoAsset then
        img.Image = logoAsset
    else
        local fb = label(img, "BO", 14, Enum.Font.GothamBlack, C.Accent, Enum.TextXAlignment.Center)
        fb.Size = UDim2.new(1, 0, 1, 0)
        fb.TextScaled = true
    end
    return img
end

-- Kéo bằng chuột hoặc cảm ứng. Trả về hàm cho biết vừa kéo hay chỉ bấm.
local function draggable(handle, target, key)
    local dragging, startInput, startPos, moved = false, nil, nil, false
    connect(handle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, moved = true, false
            startInput, startPos = input.Position, target.Position
            local ended
            ended = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    ended:Disconnect()
                    if moved and alive then
                        local p = target.Position
                        cfg[key] = { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset }
                        save()
                    end
                end
            end)
        end
    end)
    connect(UIS.InputChanged, function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local d = input.Position - startInput
        if d.Magnitude > 6 then moved = true end
        target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end)
    return function() return moved end
end

-- ═══════════ CỬA SỔ ═══════════
local gui = new("ScreenGui", { Name = "BananaOtterBountyAssist", ResetOnSpawn = false, DisplayOrder = 50, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, guiParent)
-- BillboardGui phải nằm trong Folder: đặt lồng trong ScreenGui thì Roblox không vẽ
local espFolder = new("Folder", { Name = "BananaOtterBountyESP" }, guiParent)

local WIDTH, HEIGHT = 500, 340
local main = new("Frame", {
    Name = "Window",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = loadPos(cfg.WindowPos, UDim2.new(0.5, 0, 0.5, 0)),
    Size = UDim2.fromOffset(WIDTH, HEIGHT),
    Visible = cfg.Visible,
    BackgroundColor3 = C.Bg,
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
    Active = true,
}, gui)
corner(main, 8)
stroke(main, Color3.fromRGB(150, 160, 180), 1).Transparency = 0.45

-- Màn hình điện thoại thấp thì tự thu nhỏ
local mainScale = new("UIScale", {}, main)
local camera = workspace.CurrentCamera
local function fit()
    if camera then
        local view = camera.ViewportSize
        mainScale.Scale = math.min(1, (view.Y - 40) / HEIGHT, (view.X - 20) / WIDTH)
    end
end
fit()
if camera then connect(camera:GetPropertyChangedSignal("ViewportSize"), fit) end

-- Thanh đầu
local header = new("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, Active = true }, main)
new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = C.Line, BorderSizePixel = 0 }, header)
logo(header, UDim2.fromOffset(28, 28), UDim2.new(0, 26, 0.5, 0))
local title = label(header, "BANANA OTTER", 14, Enum.Font.GothamBold, C.Text)
title.Position, title.Size = UDim2.fromOffset(48, 7), UDim2.fromOffset(112, 18)
local badge = label(header, "BOUNTY", 9, Enum.Font.GothamBold, C.OnAccent, Enum.TextXAlignment.Center)
badge.Position, badge.Size = UDim2.fromOffset(166, 9), UDim2.fromOffset(52, 14)
badge.BackgroundTransparency, badge.BackgroundColor3 = 0, C.Accent
corner(badge, 4)
local sub = label(header, "Bounty Tracker · thống kê và ESP", 10, Enum.Font.Gotham, C.Sub)
sub.Position, sub.Size = UDim2.fromOffset(48, 25), UDim2.new(1, -120, 0, 14)

local function control(text, fromRight, hoverColor)
    local b = new("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -fromRight, 0.5, 0),
        Size = UDim2.fromOffset(26, 26),
        BackgroundColor3 = C.Row,
        AutoButtonColor = false,
        Text = text,
        TextColor3 = C.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
    }, header)
    corner(b, 6)
    stroke(b, C.Line, 1)
    connect(b.MouseEnter, function() tween(b, 0.1, { BackgroundColor3 = hoverColor }) end)
    connect(b.MouseLeave, function() tween(b, 0.1, { BackgroundColor3 = C.Row }) end)
    return b
end
local minButton = control("–", 42, C.RowHover)
local closeButton = control("X", 10, C.Danger)

-- Danh sách tùy chọn
local body = new("Frame", { Position = UDim2.fromOffset(255, 50), Size = UDim2.new(0, 235, 1, -90), BackgroundTransparency = 1 }, main)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }, body)

local order = 0
local function row(text)
    order = order + 1
    local r = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 32),
        LayoutOrder = order,
        BackgroundColor3 = C.Row,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, body)
    corner(r, 10)
    stroke(r, C.Line, 1)
    local l = label(r, text, 12, Enum.Font.GothamBold, C.Text)
    l.Position, l.Size = UDim2.fromOffset(12, 0), UDim2.new(1, -110, 1, 0)
    local press = new("UIScale", {}, r)
    connect(r.MouseEnter, function() tween(r, 0.1, { BackgroundColor3 = C.RowHover }) end)
    connect(r.MouseLeave, function() tween(r, 0.12, { BackgroundColor3 = C.Row }) end)
    connect(r.MouseButton1Click, function()
        press.Scale = 0.96
        tween(press, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
    return r
end

local function toggle(text, key, onChange)
    local r = row(text)
    local box = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(20, 20),
        BackgroundTransparency = 1,
    }, r)
    corner(box, 6)
    stroke(box, C.Accent, 2)
    local fill = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -6, 1, -6),
        BackgroundColor3 = C.Accent,
        BorderSizePixel = 0,
        Visible = cfg[key],
    }, box)
    corner(fill, 4)
    connect(r.MouseButton1Click, function()
        cfg[key] = not cfg[key]
        fill.Visible = cfg[key]
        if cfg[key] then
            fill.Size = UDim2.fromOffset(4, 4)
            tween(fill, 0.14, { Size = UDim2.new(1, -6, 1, -6) })
        end
        if onChange then onChange() end
        save()
    end)
end

-- Thanh trạng thái
local status = label(main, "ESP đang tắt", 11, Enum.Font.GothamMedium, C.Text)
status.Position, status.Size = UDim2.new(0, 10, 1, -32), UDim2.new(1, -20, 0, 24)
status.BackgroundTransparency, status.BackgroundColor3 = 0.15, C.Panel
corner(status, 6)
stroke(status, C.Line, 1)
new("UIPadding", { PaddingLeft = UDim.new(0, 24), PaddingRight = UDim.new(0, 8) }, status)
local dot = new("Frame", {
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, -15, 0.5, 0),
    Size = UDim2.fromOffset(7, 7),
    BackgroundColor3 = C.Sub,
    BorderSizePixel = 0,
}, status)
corner(dot, 7)

-- ═══════════ THỐNG KÊ PHIÊN (cột trái) ═══════════
local statsBox = new("Frame", { Position = UDim2.fromOffset(10, 50), Size = UDim2.new(0, 237, 1, -90), BackgroundTransparency = 1 }, main)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, statsBox)

local statOrder = 0
local function statRow(name, color)
    statOrder = statOrder + 1
    local r = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 24),
        LayoutOrder = statOrder,
        BackgroundColor3 = C.Row,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, statsBox)
    corner(r, 7)
    stroke(r, C.Line, 1)
    local l = label(r, name, 11, Enum.Font.Gotham, C.Sub)
    l.Position, l.Size = UDim2.fromOffset(9, 0), UDim2.new(0, 90, 1, 0)
    local v = label(r, "...", 11, Enum.Font.GothamBold, color or C.Text, Enum.TextXAlignment.Right)
    v.Position, v.Size = UDim2.fromOffset(92, 0), UDim2.new(1, -101, 1, 0)
    v.TextTruncate = Enum.TextTruncate.AtEnd
    return v, r
end

local nowValue = statRow("Hiện tại", C.Accent)
local startValue = statRow("Lúc bắt đầu")
local earnedValue = statRow("Kiếm được")
local rateValue = statRow("Mỗi giờ")
local timeValue = statRow("Thời gian chạy")

local function idRow(name, value)
    local v, r = statRow(name)
    value = tostring(value)
    v.Text = value
    connect(r.MouseButton1Click, function()
        local ok = setclipboard and pcall(setclipboard, value)
        v.Text = ok and "Đã sao chép" or "Không chép được"
        task.delay(1.2, function() if alive then v.Text = value end end)
    end)
end
idRow("UID của bạn", LocalPlayer.UserId)
idRow("ID server", game.JobId)
idRow("ID game", game.PlaceId)

-- Mốc phiên: giữ nguyên nếu chạy lại script trong cùng server
local session = cfg.Session
if not session or session.JobId ~= game.JobId or session.UserId ~= LocalPlayer.UserId then
    session = { JobId = game.JobId, UserId = LocalPlayer.UserId, Began = os.time() }
    cfg.Session = session
    save()
end

local function readBounty(plr)
    local stats = plr:FindFirstChild("leaderstats")
    if not stats then return nil end
    for _, name in ipairs({ "Bounty/Honor", "Bounty", "Honor" }) do
        local v = stats:FindFirstChild(name)
        if v and v:IsA("ValueBase") then
            local text = tostring(v.Value):gsub(",", "")
            local number, suffix = text:match("^%s*%$?(%-?[%d%.]+)%s*([KkMm]?)")
            local n = tonumber(number)
            if n then
                if suffix:lower() == "k" then n = n * 1000 elseif suffix:lower() == "m" then n = n * 1000000 end
                return n, name
            end
        end
    end
    return nil
end

local function short(n)
    local sign = n < 0 and "-" or ""
    n = math.abs(n)
    if n >= 1000000 then return sign .. string.format("%.2fM", n / 1000000) end
    if n >= 1000 then return sign .. string.format("%.1fK", n / 1000) end
    return sign .. tostring(math.floor(n))
end

local function signed(n)
    return (n > 0 and "+" or "") .. short(n)
end

-- Thông báo nhỏ mỗi khi bounty thay đổi
local function toast(text, color)
    local card = new("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 260, 0, 60),
        Size = UDim2.fromOffset(230, 46),
        BackgroundColor3 = Color3.fromRGB(49, 50, 56),
        BorderSizePixel = 0,
    }, gui)
    corner(card, 8)
    logo(card, UDim2.fromOffset(28, 28), UDim2.new(0, 22, 0.5, 0))
    local head = label(card, "Banana Otter Hub", 11, Enum.Font.GothamBold, C.Accent)
    head.Position, head.Size = UDim2.fromOffset(42, 7), UDim2.new(1, -48, 0, 14)
    local info = label(card, text, 12, Enum.Font.GothamBold, color)
    info.Position, info.Size = UDim2.fromOffset(42, 24), UDim2.new(1, -48, 0, 16)
    tween(card, 0.35, { Position = UDim2.new(1, -12, 0, 60) }, Enum.EasingStyle.Quint)
    task.delay(3, function()
        if not alive then return end
        tween(card, 0.3, { Position = UDim2.new(1, 260, 0, 60) })
        task.delay(0.35, function() card:Destroy() end)
    end)
end

local lastBounty
local function updateStats()
    local seconds = math.max(0, os.time() - session.Began)
    timeValue.Text = string.format("%02d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds / 60) % 60, seconds % 60)

    local now, name = readBounty(LocalPlayer)
    if not now then
        nowValue.Text = "Đang chờ..."
        return
    end
    if not session.Start then
        session.Start, session.StartAt = now, os.time()
        save()
    end
    local earned = now - session.Start
    nowValue.Text = short(now) .. (name == "Bounty/Honor" and "" or " " .. name)
    startValue.Text = short(session.Start)
    earnedValue.Text = signed(earned)
    earnedValue.TextColor3 = earned < 0 and C.Danger or (earned > 0 and Color3.fromRGB(105, 220, 130) or C.Text)
    local tracked = os.time() - (session.StartAt or session.Began)
    rateValue.Text = tracked >= 60 and signed(math.floor(earned * 3600 / tracked)) or "Chờ đủ 1 phút"
    if lastBounty and now ~= lastBounty then
        local diff = now - lastBounty
        toast(signed(diff) .. " · tổng " .. short(now), diff > 0 and Color3.fromRGB(105, 220, 130) or C.Danger)
    end
    lastBounty = now
end

do
    statOrder = statOrder + 1
    local reset = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 28),
        LayoutOrder = statOrder,
        BackgroundColor3 = C.Row,
        AutoButtonColor = false,
        Text = "Đặt lại mốc bounty và thời gian",
        TextColor3 = C.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
    }, statsBox)
    corner(reset, 7)
    stroke(reset, C.Accent, 1)
    connect(reset.MouseButton1Click, function()
        session.Began, session.Start, session.StartAt, lastBounty = os.time(), nil, nil, nil
        startValue.Text, earnedValue.Text, rateValue.Text = "...", "...", "..."
        save()
        updateStats()
    end)
end

pcall(updateStats)
local statsClock = 0
connect(RunService.Heartbeat, function(dt)
    statsClock = statsClock + dt
    if not alive or statsClock < 1 then return end
    statsClock = 0
    pcall(updateStats)
end)

-- ═══════════ ESP ═══════════
local boards = {} -- mỗi người chơi một bảng, tái sử dụng qua các lần hồi sinh

local function removeBoard(plr)
    local b = boards[plr]
    if b then
        b.gui:Destroy()
        boards[plr] = nil
    end
end

local function hideBoard(plr)
    local b = boards[plr]
    if b then b.gui.Enabled = false end
end

local function clearAll()
    for plr in pairs(boards) do removeBoard(plr) end
end

local function refreshState()
    dot.BackgroundColor3 = cfg.Enabled and C.Accent or C.Sub
    if not cfg.Enabled then
        clearAll()
        status.Text = "ESP đang tắt"
    else
        status.Text = "Đang quét..."
    end
end
toggle("Bật Bounty ESP", "Enabled", refreshState)
refreshState()
toggle("Hiện tên", "Name")
toggle("Hiện Bounty / Honor", "Bounty")
toggle("Hiện máu", "Health")
toggle("Hiện khoảng cách", "Distance")

do
    local r = row("Tầm hiển thị")
    local chip = label(r, RANGES[cfg.Range][1], 11, Enum.Font.GothamSemibold, C.Accent, Enum.TextXAlignment.Center)
    chip.AnchorPoint = Vector2.new(1, 0.5)
    chip.Position, chip.Size = UDim2.new(1, -8, 0.5, 0), UDim2.fromOffset(78, 22)
    chip.BackgroundTransparency, chip.BackgroundColor3 = 0, C.Field
    corner(chip, 5)
    connect(r.MouseButton1Click, function()
        cfg.Range = cfg.Range % #RANGES + 1
        chip.Text = RANGES[cfg.Range][1]
        save()
    end)
end

local function bountyText(plr)
    local n, name = readBounty(plr)
    return n and (name .. ": " .. short(n)) or "Bounty: ?"
end

local function newBoard(root)
    local b = new("BillboardGui", {
        Name = "BO_BountyESP",
        Adornee = root,
        AlwaysOnTop = true,
        LightInfluence = 0,
        ResetOnSpawn = false,
        Size = UDim2.fromOffset(210, 48),
        StudsOffset = Vector3.new(0, 3.2, 0),
    }, espFolder)
    local text = label(b, "", 12, Enum.Font.GothamBold, C.Accent, Enum.TextXAlignment.Center)
    text.Size = UDim2.fromScale(1, 1)
    text.TextStrokeTransparency = 0.25
    text.TextWrapped = true
    return { gui = b, label = text }
end

-- Trả về true nếu người chơi này đang được đánh dấu
local function updatePlayer(plr, myRoot)
    local char = plr.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then
        hideBoard(plr)
        return false
    end
    local distance = myRoot and (root.Position - myRoot.Position).Magnitude
    if distance and distance > RANGES[cfg.Range][2] then
        hideBoard(plr)
        return false
    end

    local b = boards[plr]
    if not b then
        b = newBoard(root)
        boards[plr] = b
    end

    local lines, info = {}, {}
    if cfg.Name then lines[#lines + 1] = plr.DisplayName .. " (@" .. plr.Name .. ")" end
    if cfg.Bounty then lines[#lines + 1] = bountyText(plr) end
    if cfg.Health then info[#info + 1] = "HP " .. math.floor(hum.Health) end
    if cfg.Distance and distance then info[#info + 1] = math.floor(distance) .. " studs" end
    if #info > 0 then lines[#lines + 1] = table.concat(info, " | ") end

    -- chỉ ghi khi có thay đổi để đỡ tốn máy
    local text = table.concat(lines, "\n")
    if b.text ~= text then
        b.text = text
        b.label.Text = text
    end
    if b.gui.Adornee ~= root then b.gui.Adornee = root end
    b.gui.Enabled = true
    return true
end

local INTERVAL = 0.15
local elapsed = 0
local lastStatus = ""
connect(RunService.Heartbeat, function(dt)
    elapsed = elapsed + dt
    if not alive or not cfg.Enabled or elapsed < INTERVAL then return end
    elapsed = 0
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local shown, total, failed = 0, 0, 0
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            total = total + 1
            -- lỗi ở một người không làm hỏng những người còn lại
            local ok, visible = pcall(updatePlayer, plr, myRoot)
            if not ok then
                failed = failed + 1
                removeBoard(plr)
            elseif visible then
                shown = shown + 1
            end
        end
    end
    local text = "Đang đánh dấu " .. shown .. "/" .. total .. " người chơi"
    if failed > 0 then text = text .. " · lỗi " .. failed end
    if text ~= lastStatus or status.Text ~= text then
        lastStatus = text
        status.Text = text
    end
end)
connect(Players.PlayerRemoving, removeBoard)

-- ═══════════ NÚT TRÒN, THU NHỎ, ĐÓNG ═══════════
local bubble = new("TextButton", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = loadPos(cfg.BubblePos, UDim2.new(0, 31, 0.5, 0)), -- mặc định cạnh trái
    Size = UDim2.fromOffset(38, 38),
    BackgroundColor3 = C.Bg,
    AutoButtonColor = false,
    Text = "",
}, gui)
corner(bubble, 40)
local ring = stroke(bubble, C.White, 2)
local bubbleLogo = logo(bubble, UDim2.fromScale(1.18, 1.18), UDim2.fromScale(0.5, 0.5))
local function paintBubble(open)
    local k = open and 1.18 or 0.9
    tween(bubbleLogo, 0.25, { Size = UDim2.fromScale(k, k) }, Enum.EasingStyle.Back)
    tween(ring, 0.2, { Transparency = open and 0 or 0.7 })
end
paintBubble(cfg.Visible)

local bubbleMoved = draggable(bubble, bubble, "BubblePos")
draggable(header, main, "WindowPos")

local function setVisible(value)
    cfg.Visible = value
    main.Visible = value
    paintBubble(value)
    save()
end

connect(bubble.MouseButton1Click, function()
    if not bubbleMoved() then setVisible(not main.Visible) end
end)
connect(minButton.MouseButton1Click, function() setVisible(false) end)
connect(UIS.InputBegan, function(input, typing)
    if not typing and input.KeyCode == Enum.KeyCode.RightShift then setVisible(not main.Visible) end
end)

local function unload()
    if not alive then return end
    alive = false
    for _, c in ipairs(connections) do c:Disconnect() end
    clearAll()
    espFolder:Destroy()
    gui:Destroy()
    env.BananaOtterBountyAssistUnload = nil
end
env.BananaOtterBountyAssistUnload = unload

-- Bấm X thì hỏi lại trước khi gỡ
connect(closeButton.MouseButton1Click, function()
    if main:FindFirstChild("Confirm") then return end
    local shade = new("TextButton", {
        Name = "Confirm",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.45,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 10,
    }, main)
    corner(shade, 8)
    local card = new("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(250, 120),
        BackgroundColor3 = C.Bg,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 11,
    }, shade)
    corner(card, 16)
    stroke(card, C.Line, 1)
    local q = label(card, "Gỡ Bounty Tracker?", 15, Enum.Font.GothamBold, C.Text, Enum.TextXAlignment.Center)
    q.Position, q.Size, q.ZIndex = UDim2.fromOffset(0, 24), UDim2.new(1, 0, 0, 20), 12
    local function answer(text, x, color, fn)
        local b = new("TextButton", {
            Position = UDim2.new(0, x, 1, -48),
            Size = UDim2.fromOffset(105, 34),
            BackgroundColor3 = C.Row,
            Text = text,
            TextColor3 = color,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            ZIndex = 12,
        }, card)
        corner(b, 17)
        stroke(b, color, 1)
        b.MouseButton1Click:Connect(fn)
    end
    answer("Hủy", 14, C.Text, function() shade:Destroy() end)
    answer("Gỡ", 131, C.Danger, unload)
    shade.MouseButton1Click:Connect(function() shade:Destroy() end)
end)

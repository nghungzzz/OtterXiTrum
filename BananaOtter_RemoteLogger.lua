-- Banana Otter | Remote Logger. Log nằm trên máy, tên người chơi được che.
local G = getgenv()
if G.BO_Log2 and G.BO_Log2.gui and G.BO_Log2.gui.Parent then G.BO_Log2.gui.Enabled = true return end

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local state = { entries = {}, byKey = {}, paused = false, dirty = true }
G.BO_Log2 = state
local MAX = 6000

local function clean(s)
    for _, p in ipairs(Players:GetPlayers()) do
        for _, n in ipairs({ p.Name, p.DisplayName }) do
            if #n > 2 then s = string.gsub(s, (string.gsub(n, "%p", "%%%0")), p == player and "<me>" or "<player>") end
        end
    end
    return s
end

local function path(o)
    if o == game then return "game" end
    if not o.Parent then return "nil --[[" .. o.ClassName .. " " .. o.Name .. "]]" end
    if o.Parent == game then return string.format("game:GetService(%q)", o.ClassName) end
    return path(o.Parent) .. string.format(":WaitForChild(%q)", o.Name)
end

local function ser(v, depth)
    local t = typeof(v)
    if t == "string" then return string.format("%q", string.sub(v, 1, 300)) end
    if t == "Instance" then return path(v) end
    if t == "Vector3" or t == "Vector2" or t == "CFrame" or t == "Color3" or t == "UDim2" then
        return t .. ".new(" .. tostring(v) .. ")"
    end
    if t == "buffer" then return "--[[buffer " .. buffer.len(v) .. " byte]]" end
    if t == "table" then
        if depth >= 4 then return "{ --[[...]] }" end
        local out = {}
        for k, x in pairs(v) do
            if #out >= 30 then out[#out + 1] = "--[[...]]" break end
            out[#out + 1] = "[" .. ser(k, depth + 1) .. "]=" .. ser(x, depth + 1)
        end
        return "{" .. table.concat(out, ", ") .. "}"
    end
    return tostring(v)
end

local function where()
    local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    return r and tostring(r.Position) or "?"
end

-- kind: gui | nhan | ui | vat | doi
local function add(kind, title, detail, key)
    if state.paused then return end
    title = clean(title)
    local old = key and state.byKey[key]
    if old then old.n = old.n + 1 state.new = true return end
    local e = { kind = kind, title = title, n = 1, time = os.date("%H:%M:%S"),
        detail = clean((detail or "") .. "\ntôi ở " .. where()) }
    state.entries[#state.entries + 1] = e
    if key then state.byKey[key] = e end
    if #state.entries > MAX then table.remove(state.entries, 1) end
    state.new = true
end

local function remote(kind, r, method, args)
    local full = r:GetFullName()
    if string.find(string.lower(full), "chat", 1, true) then return end
    local parts = {}
    for i = 1, args.n do parts[i] = ser(args[i], 0) end
    local text = table.concat(parts, ", ")
    local detail = kind == "gui" and (path(r) .. ":" .. method .. "(" .. text .. ")") or (full .. "\n" .. text)
    -- lệnh y hệt thì gộp lại và đếm số lần
    add(kind, r.Name .. "  " .. string.sub(text, 1, 60), detail, kind .. full .. string.sub(text, 1, 200))
end
state.remote = remote

-- hook chỉ cài một lần, luôn gọi về bản logger đang chạy
if not G.BO_Hooked2 and hookmetamethod and getnamecallmethod and newcclosure then
    local old
    old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local m = getnamecallmethod()
        if (m == "FireServer" or m == "InvokeServer") and not (checkcaller and checkcaller()) then
            task.defer(G.BO_Log2.remote, "gui", self, m, table.pack(...))
        end
        return old(self, ...)
    end))
    G.BO_Hooked2 = true
end

local seenRemote = setmetatable({}, { __mode = "k" })
local function watchRemote(r)
    if seenRemote[r] or not (r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent")) then return end
    seenRemote[r] = true
    r.OnClientEvent:Connect(function(...) remote("nhan", r, "OnClientEvent", table.pack(...)) end)
end
for _, r in ipairs(game:GetDescendants()) do pcall(watchRemote, r) end
game.DescendantAdded:Connect(function(o) pcall(watchRemote, o) end)

game:GetService("ProximityPromptService").PromptTriggered:Connect(function(p)
    add("ui", "PROMPT " .. p.ActionText .. " / " .. p.ObjectText, path(p))
end)

local gui -- giao diện của logger, không tự ghi chính nó
local function watchGui(o)
    if gui and o:IsDescendantOf(gui) then return end
    if o:IsA("GuiButton") then
        o.Activated:Connect(function()
            local label = o:IsA("TextButton") and o.Text or ""
            if label == "" then
                local t = o:FindFirstChildWhichIsA("TextLabel", true)
                label = t and t.Text or o.Name
            end
            add("ui", "BẤM " .. label, o:GetFullName())
        end)
    end
    if o:IsA("TextLabel") then
        task.delay(0.3, function()
            if o.Parent and o.Text ~= "" and not tonumber(o.Text) then
                add("ui", "CHỮ " .. o.Text, o:GetFullName(), "txt" .. o.Text)
            end
        end)
    end
end

workspace.DescendantAdded:Connect(function(o)
    if o:IsA("Model") or o:IsA("ProximityPrompt") then
        task.defer(function()
            if not o.Parent then return end
            local pos = o:IsA("Model") and tostring(o:GetPivot().Position) or ""
            add("vat", "XUẤT HIỆN " .. o.Name, o:GetFullName() .. " @ " .. pos, "new" .. o.ClassName .. o.Name)
        end)
    end
end)

local function watchValue(v)
    if v:IsA("ValueBase") then
        v.Changed:Connect(function(x) add("doi", v.Name .. " = " .. tostring(x), v:GetFullName()) end)
    end
end
for _, name in ipairs({ "Data", "leaderstats", "Backpack" }) do
    local f = player:FindFirstChild(name)
    if f then
        for _, v in ipairs(f:GetDescendants()) do watchValue(v) end
        f.ChildAdded:Connect(function(c) add("doi", name .. " + " .. c.Name, c:GetFullName()) end)
    end
end
local function watchCharacter(c)
    c.ChildAdded:Connect(function(o) if o:IsA("Tool") then add("doi", "CẦM " .. o.Name, o:GetFullName()) end end)
    local hum = c:WaitForChild("Humanoid", 10)
    if hum then
        hum.Seated:Connect(function(on, seat)
            if on and seat then add("doi", "NGỒI " .. seat.ClassName .. " " .. seat.Name, seat:GetFullName()) end
        end)
    end
end
if player.Character then task.spawn(watchCharacter, player.Character) end
player.CharacterAdded:Connect(watchCharacter)

local function fullScan()
    local wasPaused = state.paused
    state.paused = false
    for i, o in ipairs(game:GetDescendants()) do
        if i % 3000 == 0 then task.wait() end
        pcall(function()
            local what
            if o:IsA("RemoteEvent") or o:IsA("RemoteFunction") or o:IsA("UnreliableRemoteEvent") then what = "REMOTE"
            elseif o:IsA("ProximityPrompt") then what = "PROMPT " .. o.ActionText
            elseif o:IsA("ClickDetector") then what = "CLICK"
            elseif o:IsA("Seat") or o:IsA("VehicleSeat") then what = "GHẾ"
            elseif o:IsA("Model") and o:FindFirstChildOfClass("Humanoid") then what = "NPC/QUÁI"
            elseif o:IsA("ModuleScript") and o:IsDescendantOf(RS) then what = "MODULE"
            elseif o.Parent and o.Parent.Name == "Locations" then what = "ĐẢO"
            end
            if what then
                local pos = ""
                if o:IsA("BasePart") then pos = " @ " .. tostring(o.Position)
                elseif o:IsA("Model") then pos = " @ " .. tostring(o:GetPivot().Position) end
                add("vat", what .. " " .. o.Name, o:GetFullName() .. pos, "scan" .. o:GetFullName())
            end
        end)
    end
    state.paused = wasPaused
end

local LogoAsset = nil
local LogoLabels = {}
local LogoBytes = nil
local LogoFile = "banana_otter_logo_v102.png"
local LOGO_B64 = [==[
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
dOiBV1IV9P8DwVY7hPkUz3sAAAAASUVORK5CYII=
]==]

local function decodeLogoBytes()
    if LogoBytes then return LogoBytes end
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local lookup = {}
    for i = 1, #alphabet do
        lookup[alphabet:sub(i, i)] = i - 1
    end
    local data = LOGO_B64:gsub("%s", "")
    local out, buf, bufLen = {}, 0, 0
    for i = 1, #data do
        local v = lookup[data:sub(i, i)]
        if v then
            buf = buf * 64 + v
            bufLen = bufLen + 6
            if bufLen >= 8 then
                bufLen = bufLen - 8
                local p = 2 ^ bufLen
                out[#out + 1] = string.char(math.floor(buf / p))
                buf = buf % p
            end
        end
    end
    LogoBytes = table.concat(out)
    return LogoBytes
end

local function tryLoadLogo()
    local ok, asset = pcall(function()
        local getAsset = getcustomasset or getsynasset or (getgenv and getgenv().getcustomasset)
        if not (writefile and getAsset) then return nil end
        local bytes = decodeLogoBytes()
        local needWrite = true
        if isfile and readfile and isfile(LogoFile) then
            local rok, existing = pcall(readfile, LogoFile)
            if rok and existing == bytes then needWrite = false end
        end
        if needWrite then writefile(LogoFile, bytes) end
        local a = getAsset(LogoFile)
        if type(a) ~= "string" or a == "" then return nil end
        local probe = Instance.new("ImageLabel")
        probe.Image = a
        pcall(function()
            game:GetService("ContentProvider"):PreloadAsync({ probe })
        end)
        probe:Destroy()
        return a
    end)
    if ok and asset then
        LogoAsset = asset
        for _, label in ipairs(LogoLabels) do
            if label and label.Parent then
                label.Image = asset
                local fb = label:FindFirstChild("BO_LogoFallback")
                if fb then fb:Destroy() end
            end
        end
        return true
    end
    return false
end

local function bindLogo(label)
    if LogoAsset then
        label.Image = LogoAsset
    else
        local fb = Instance.new("TextLabel")
        fb.Name = "BO_LogoFallback"
        fb.Size = UDim2.new(1, 0, 1, 0)
        fb.BackgroundTransparency = 1
        fb.Text = "BO"
        fb.TextColor3 = Color3.fromRGB(255, 205, 40)
        fb.Font = Enum.Font.GothamBlack
        fb.TextScaled = true
        fb.Parent = label
        table.insert(LogoLabels, label)
    end
end


-- ===== giao diện =====
;(function()
    local BG, CARD = Color3.fromRGB(28, 23, 18), Color3.fromRGB(45, 38, 30)
    local GOLD, WHITE, GREY = Color3.fromRGB(250, 196, 72), Color3.fromRGB(242, 240, 235), Color3.fromRGB(165, 155, 140)
    local function new(class, parent, props)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end
    local function round(o, r) new("UICorner", o, { CornerRadius = UDim.new(0, r) }) end

    gui = new("ScreenGui", (gethui and gethui()) or pg, { Name = "BananaOtterLogger", ResetOnSpawn = false, DisplayOrder = 999 })
    state.gui = gui
    local main = new("Frame", gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(460, 290), BackgroundColor3 = BG, Active = true })
    round(main, 14)
    new("UIStroke", main, { Color = GOLD, Transparency = 0.5 })
    local scale = new("UIScale", main, {})
    local vp = gui.AbsoluteSize
    if vp.X > 0 then scale.Scale = math.min(1, (vp.X - 20) / 460, (vp.Y - 20) / 290) end

    local bubble = new("ImageButton", gui, { Size = UDim2.fromOffset(48, 48), Position = UDim2.new(0, 14, 0.3, 0),
        BackgroundColor3 = CARD, ScaleType = Enum.ScaleType.Fit })
    round(bubble, 24)
    bindLogo(bubble)
    bubble.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)

    local title = new("TextLabel", main, { Position = UDim2.fromOffset(12, 6), Size = UDim2.fromOffset(200, 30),
        BackgroundTransparency = 1, Text = "Banana Otter", TextColor3 = GOLD, Font = Enum.Font.FredokaOne,
        TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left, Active = true })
    local info = new("TextLabel", main, { Position = UDim2.new(0, 12, 1, -20), Size = UDim2.new(1, -24, 0, 16),
        BackgroundTransparency = 1, TextColor3 = GREY, Font = Enum.Font.Gotham, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "" })

    local search = new("TextBox", main, { Position = UDim2.fromOffset(10, 40), Size = UDim2.new(1, -20, 0, 30),
        BackgroundColor3 = CARD, Text = "", PlaceholderText = "🔍  Tìm remote, chữ, vật thể...",
        PlaceholderColor3 = GREY, TextColor3 = WHITE, Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false })
    round(search, 8)

    local filter, opened, limit = nil, nil, 50
    local function matches(e)
        if filter and e.kind ~= filter then return false end
        local q = string.lower(search.Text)
        return q == "" or string.find(string.lower(e.title .. " " .. e.detail), q, 1, true) ~= nil
    end
    local function line(e)
        return "[" .. e.time .. "] [" .. e.kind .. "] " .. e.title .. (e.n > 1 and "  x" .. e.n or "") .. "\n    " .. e.detail:gsub("\n", "\n    ")
    end
    local function export() -- đúng những gì đang lọc
        local out = { "PlaceId " .. game.PlaceId }
        for _, e in ipairs(state.entries) do
            if matches(e) then out[#out + 1] = line(e) end
        end
        return table.concat(out, "\n"), #out - 1
    end
    local function say(t) info.Text = t state.holdInfo = os.clock() + 3 end

    local x = -10
    local function icon(emoji, fn)
        x = x - 34
        local b = new("TextButton", main, { Position = UDim2.new(1, x + 4, 0, 6), Size = UDim2.fromOffset(30, 30),
            BackgroundColor3 = CARD, Text = emoji, TextSize = 15, TextColor3 = WHITE })
        round(b, 8)
        b.MouseButton1Click:Connect(function() fn(b) end)
        return b
    end
    icon("✖️", function() main.Visible = false end)
    icon("🗑️", function() state.entries, state.byKey, opened, state.dirty = {}, {}, nil, true end)
    icon("💾", function()
        if not writefile then return say("Executor không ghi được file") end
        local text, n = export()
        local name = "BananaOtter_Remote_" .. os.date("%Y%m%d_%H%M%S") .. ".txt"
        local ok = pcall(writefile, name, text)
        say(ok and ("Đã tải " .. n .. " mục → " .. name) or "Không lưu được file")
    end)
    icon("📋", function()
        if not setclipboard then return say("Executor không sao chép được") end
        local text, n = export()
        setclipboard(text)
        say("Đã sao chép " .. n .. " mục")
    end)
    icon("📡", function() say("Đang quét toàn game...") task.spawn(function() fullScan() say("Đã quét xong") end) end)
    icon("⏸️", function(b)
        state.paused = not state.paused
        b.Text = state.paused and "▶️" or "⏸️"
        say(state.paused and "Đã tạm dừng" or "Đang ghi")
    end)

    local chips = {}
    for i, c in ipairs({ { "Tất cả" }, { "📤 Gửi", "gui" }, { "📥 Nhận", "nhan" }, { "🖱️ UI", "ui" },
        { "📦 Vật thể", "vat" }, { "🔁 Thay đổi", "doi" } }) do
        local b = new("TextButton", main, { Position = UDim2.fromOffset(10 + (i - 1) * 74, 76), Size = UDim2.fromOffset(70, 24),
            BackgroundColor3 = i == 1 and GOLD or CARD, TextColor3 = i == 1 and BG or WHITE, Text = c[1],
            Font = Enum.Font.GothamMedium, TextSize = 11 })
        round(b, 12)
        chips[#chips + 1] = b
        b.MouseButton1Click:Connect(function()
            filter, limit, state.dirty = c[2], 50, true
            for _, o in ipairs(chips) do
                o.BackgroundColor3, o.TextColor3 = o == b and GOLD or CARD, o == b and BG or WHITE
            end
        end)
    end

    local list = new("ScrollingFrame", main, { Position = UDim2.fromOffset(10, 106), Size = UDim2.new(1, -20, 1, -130),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = GOLD,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y })
    new("UIListLayout", list, { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })

    local function render()
        for _, c in ipairs(list:GetChildren()) do
            if c:IsA("GuiObject") then c:Destroy() end
        end
        local shown = 0
        local function row(text, h, color, order)
            local b = new("TextButton", list, { LayoutOrder = order, Size = UDim2.new(1, -8, 0, h), BackgroundColor3 = CARD,
                Text = text, TextColor3 = color, Font = Enum.Font.Code, TextSize = 11, TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
            round(b, 7)
            new("UIPadding", b, { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
            return b
        end
        for i = #state.entries, 1, -1 do -- mới nhất ở trên
            local e = state.entries[i]
            if matches(e) then
                if shown >= limit then
                    row("⬇️ Xem thêm", 28, GOLD, shown * 2 + 2).MouseButton1Click:Connect(function()
                        limit, state.dirty = limit + 50, true
                    end)
                    break
                end
                shown = shown + 1
                row(e.time .. "  " .. e.title .. (e.n > 1 and "  ×" .. e.n or ""), 28, WHITE, shown * 2)
                    .MouseButton1Click:Connect(function()
                        opened, state.dirty = opened ~= e and e or nil, true
                    end)
                if opened == e then
                    row("📋 chạm để chép\n" .. string.sub(e.detail, 1, 900), 110, GOLD, shown * 2 + 1)
                        .MouseButton1Click:Connect(function()
                            if setclipboard then setclipboard(e.detail) say("Đã sao chép mục này") end
                        end)
                end
            end
        end
    end
    search:GetPropertyChangedSignal("Text"):Connect(function() limit, state.dirty = 50, true end)

    local drag, from, start
    title.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            drag, from, start = i, i.Position, main.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and (i == drag or i.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = i.Position - from
            main.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i == drag or i.UserInputType == Enum.UserInputType.MouseButton1 then drag = nil end
    end)

    for _, o in ipairs(pg:GetDescendants()) do watchGui(o) end
    pg.DescendantAdded:Connect(watchGui)

    task.spawn(function() tryLoadLogo() end)
    task.spawn(function()
        while gui.Parent do
            -- đang mở xem một mục thì không vẽ lại, để bấm không bị trượt
            if (state.dirty or (state.new and not opened)) and main.Visible then
                state.dirty, state.new = false, false
                local ok, err = pcall(render)
                if not ok then warn("[Logger] " .. tostring(err)) end
            end
            if os.clock() > (state.holdInfo or 0) then
                info.Text = (G.BO_Hooked2 and "" or "Executor không bắt được lệnh gửi • ") .. #state.entries .. " mục • kéo tiêu đề để di chuyển"
            end
            task.wait(0.5)
        end
    end)
end)()

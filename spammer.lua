local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local lp = Players.LocalPlayer

-- Admin Remote
local core = { remote = nil }
task.spawn(function()
    if not lp.Character then lp.CharacterAdded:Wait() end
    task.wait(1)
    local net = ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Net")
    local ch = net:GetChildren()
    local idx, n2i = {}, {}
    for i, o in ipairs(ch) do idx[i] = o; n2i[o.Name] = i end
    local a = n2i["RF/a0e78691-cb9b-4efc-ac08-9c06fea70059"]
    if a then
        local r = idx[a + 1]
        if r then core.remote = r end
    end
end)

-- Commands (control removed)
local CMDS = {"rocket","ragdoll","balloon","inverse","nightvision","jail","tiny","jumpscare","morph"}
local DUR = {
    rocket = 119,
    ragdoll = 29,
    balloon = 29,
    inverse = 59,
    nightvision = 59,
    jail = 59,
    tiny = 59,
    jumpscare = 59,
    morph = 59
}

local cooldowns = {}
local selPlayer = nil
local cardMap = {}

-- Black & White Theme
local C = {
    panel   = Color3.fromRGB(15, 15, 15),
    header  = Color3.fromRGB(10, 10, 10),
    card    = Color3.fromRGB(20, 20, 20),
    border  = Color3.fromRGB(255, 255, 255),
    selBdr  = Color3.fromRGB(255, 255, 255),
    spam    = Color3.fromRGB(255, 255, 255),
    white   = Color3.new(1,1,1),
    grey    = Color3.fromRGB(180, 180, 180),
    minBtn  = Color3.fromRGB(30, 30, 30),
}

if CoreGui:FindFirstChild("RaqSpammer") then CoreGui.RaqSpammer:Destroy() end

local SG = Instance.new("ScreenGui")
SG.Name = "RaqSpammer"
SG.ResetOnSpawn = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Global
SG.IgnoreGuiInset = true
SG.Parent = CoreGui

-- Main Panel
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 115, 0, 200)
panel.Position = UDim2.new(0, 10, 0, 60)
panel.BackgroundColor3 = C.panel
panel.BorderSizePixel = 0
panel.Active = true
panel.Parent = SG

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 6)
corner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Thickness = 1
stroke.Color = C.border
stroke.Parent = panel

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 24)
header.BackgroundColor3 = C.header
header.BorderSizePixel = 0
header.Parent = panel

local hCorner = Instance.new("UICorner")
hCorner.CornerRadius = UDim.new(0, 6)
hCorner.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -30, 1, 0)
title.Position = UDim2.new(0, 8, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Raq Spammer"
title.TextColor3 = C.white
title.Font = Enum.Font.GothamBlack
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 16, 0, 16)
minBtn.Position = UDim2.new(1, -20, 0.5, -8)
minBtn.BackgroundColor3 = C.minBtn
minBtn.Text = "-"
minBtn.TextColor3 = C.white
minBtn.Font = Enum.Font.GothamBlack
minBtn.TextSize = 11
minBtn.Parent = header

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 4)
minCorner.Parent = minBtn

-- Dragging
local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = panel.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        dragging = false
    end
end)

-- Minimize
local minimized = false
local originalSize = panel.Size
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        panel.Size = UDim2.new(0, 115, 0, 24)
        minBtn.Text = "+"
    else
        panel.Size = originalSize
        minBtn.Text = "-"
    end
end)

-- Scroll Frame
local scroll = Instance.new("ScrollingFrame")
scroll.Position = UDim2.new(0, 5, 0, 28)
scroll.Size = UDim2.new(1, -10, 1, -60)
scroll.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = Color3.fromRGB(200, 200, 200)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = panel

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 3)
listLayout.Parent = scroll

-- Spam Button
local spamBtn = Instance.new("TextButton")
spamBtn.Size = UDim2.new(1, -10, 0, 24)
spamBtn.Position = UDim2.new(0, 5, 1, -30)
spamBtn.BackgroundColor3 = C.spam
spamBtn.Text = "SPAM (Press C)"
spamBtn.TextColor3 = Color3.new(0,0,0)
spamBtn.Font = Enum.Font.GothamBlack
spamBtn.TextSize = 12
spamBtn.Parent = panel

local sCorner = Instance.new("UICorner")
sCorner.CornerRadius = UDim.new(0, 5)
sCorner.Parent = spamBtn

-- Player Cards
local function refreshCards()
    for _, c in pairs(cardMap) do pcall(function() c:Destroy() end) end
    table.clear(cardMap)

    for _, p in ipairs(Players:GetPlayers()) do
        if p == lp then continue end

        local card = Instance.new("TextButton")
        card.Name = p.Name
        card.Size = UDim2.new(1, -4, 0, 22)
        card.BackgroundColor3 = C.card
        card.Text = ""
        card.Parent = scroll

        local cCorner = Instance.new("UICorner")
        cCorner.CornerRadius = UDim.new(0, 4)
        cCorner.Parent = card

        local cs = Instance.new("UIStroke")
        cs.Thickness = 1
        cs.Color = (selPlayer == p) and C.selBdr or C.border
        cs.Parent = card

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, -8, 0, 10)
        nameLabel.Position = UDim2.new(0, 6, 0, 2)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = p.DisplayName
        nameLabel.TextColor3 = C.white
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 10
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.Parent = card

        local userLabel = Instance.new("TextLabel")
        userLabel.Size = UDim2.new(1, -8, 0, 9)
        userLabel.Position = UDim2.new(0, 6, 0, 12)
        userLabel.BackgroundTransparency = 1
        userLabel.Text = "@" .. p.Name
        userLabel.TextColor3 = C.grey
        userLabel.Font = Enum.Font.Gotham
        userLabel.TextSize = 9
        userLabel.TextXAlignment = Enum.TextXAlignment.Left
        userLabel.Parent = card

        card.MouseButton1Click:Connect(function()
            selPlayer = p
            for _, c2 in pairs(cardMap) do
                local st = c2:FindFirstChildOfClass("UIStroke")
                if st then st.Color = C.border end
            end
            cs.Color = C.selBdr
        end)

        cardMap[p.UserId] = card
    end
end

Players.PlayerAdded:Connect(refreshCards)
Players.PlayerRemoving:Connect(function() task.wait(0.1) refreshCards() end)
refreshCards()

-- Spam Function
local function spamTarget()
    if not core.remote then
        warn("Remote not found yet")
        return
    end

    local target = selPlayer
    if not target then
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local best, bd = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp and p.Character then
                local h = p.Character:FindFirstChild("HumanoidRootPart")
                if h then
                    local d = (h.Position - hrp.Position).Magnitude
                    if d < bd then bd = d best = p end
                end
            end
        end
        target = best
    end
    if not target then return end

    local now = tick()
    for _, cmd in ipairs(CMDS) do
        if (cooldowns[cmd] or 0) <= now then
            pcall(function()
                core.remote:InvokeServer("f888ee6e-c86d-46e1-93d7-0639d6635d42", target, cmd)
            end)
            cooldowns[cmd] = now + DUR[cmd]
        end
    end
end

spamBtn.MouseButton1Click:Connect(spamTarget)

UserInputService.InputBegan:Connect(function(i, gpe)
    if gpe then return end
    if i.KeyCode == Enum.KeyCode.C then
        spamTarget()
    end
end)

print("Raq Spammer loaded successfully ✅ (Control removed)")

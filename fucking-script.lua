-- FUCKING SCRIPT v6.0 — Clean Rebuild
-- Madium v2 / любой экзекьютор
-- RCtrl — меню

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = Workspace.CurrentCamera
local CoreGui = game:GetService("CoreGui")

-- ==================== SETTINGS ====================
local Settings = {
    ESP_Enabled = true,
    ESP_MaxDist = 5000,
    ESP_Boxes = true,
    ESP_Names = true,
    ESP_Distance = true,
    ESP_Tracers = true,
    ESP_TeamCheck = true,
    Aimbot_Enabled = true,
    Aimbot_FOV = 180,
    Aimbot_Smooth = 0.12,
    Aimbot_Part = "Head",
    Aimbot_VisCheck = true,
    Aimbot_TeamCheck = true,
    Aimbot_FOVCircle = true,
    KillAura_Enabled = false,
    KillAura_Range = 15,
    KillAura_Speed = 0.1,
    KillAura_TeamCheck = true,
    AntiStun_Enabled = true,
    Repair_Enabled = true,
    Repair_Range = 30,
    Repair_Instant = true,
    Repair_All = true,
    Misc_AutoRespawn = false,
    Misc_WalkSpeed = 16,
    Misc_JumpPower = 50
}

-- ==================== ESP ====================
local ESP_Objects = {}

local function CreateESP(plr)
    if ESP_Objects[plr] then return end
    local char = plr.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    
    local bg = Instance.new("BillboardGui")
    bg.Size = UDim2.new(0, 200, 0, 36)
    bg.StudsOffset = Vector3.new(0, 2.5, 0)
    bg.AlwaysOnTop = true
    bg.Parent = head
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0, 15)
    nameLabel.Position = UDim2.new(0, 0, 0, -16)
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextStrokeTransparency = 0.5
    nameLabel.Text = plr.Name
    nameLabel.Font = Enum.Font.SourceSansBold
    nameLabel.TextSize = 13
    nameLabel.Parent = bg
    
    local distLabel = Instance.new("TextLabel")
    distLabel.Size = UDim2.new(1, 0, 0, 13)
    distLabel.Position = UDim2.new(0, 0, 0, 0)
    distLabel.BackgroundTransparency = 1
    distLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    distLabel.TextStrokeTransparency = 0.5
    distLabel.Text = "0 studs"
    distLabel.Font = Enum.Font.SourceSans
    distLabel.TextSize = 11
    distLabel.Parent = bg
    
    ESP_Objects[plr] = { Billboard = bg, DistLabel = distLabel }
end

local function RemoveESP(plr)
    if ESP_Objects[plr] then
        ESP_Objects[plr].Billboard:Destroy()
        ESP_Objects[plr] = nil
    end
end

local function UpdateESP()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then
            RemoveESP(plr)
            continue
        end
        
        if Settings.ESP_Enabled and plr.Character and LocalPlayer.Character then
            local plrRoot = plr.Character:FindFirstChild("HumanoidRootPart")
            local myRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if plrRoot and myRoot then
                local dist = (myRoot.Position - plrRoot.Position).Magnitude
                if dist <= Settings.ESP_MaxDist then
                    CreateESP(plr)
                    if ESP_Objects[plr] then
                        ESP_Objects[plr].Billboard.Enabled = true
                        ESP_Objects[plr].DistLabel.Text = math.floor(dist) .. " studs"
                    end
                else
                    if ESP_Objects[plr] then
                        ESP_Objects[plr].Billboard.Enabled = false
                    end
                end
            end
        else
            if ESP_Objects[plr] then
                ESP_Objects[plr].Billboard.Enabled = false
            end
        end
    end
end

-- ==================== TRACERS ====================
local Tracers = {}

local function UpdateTracers()
    for _, beam in ipairs(Tracers) do
        pcall(function() beam:Destroy() end)
    end
    Tracers = {}
    
    if not Settings.ESP_Enabled then return end
    if not LocalPlayer.Character then return end
    local myRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local plrRoot = plr.Character:FindFirstChild("HumanoidRootPart")
            if plrRoot then
                local dist = (myRoot.Position - plrRoot.Position).Magnitude
                if dist <= Settings.ESP_MaxDist then
                    local a0 = Instance.new("Attachment", myRoot)
                    local a1 = Instance.new("Attachment", plrRoot)
                    local beam = Instance.new("Beam", myRoot)
                    beam.Attachment0 = a0
                    beam.Attachment1 = a1
                    beam.Color = ColorSequence.new(Color3.fromRGB(255, 100, 100))
                    beam.Width0 = 0.06
                    beam.Width1 = 0.06
                    beam.FaceCamera = true
                    table.insert(Tracers, beam)
                end
            end
        end
    end
end

-- ==================== AIMBOT ====================
local function IsVisible(part)
    local origin = Camera.CFrame.Position
    local dir = (part.Position - origin).Unit * 1000
    local ray = Ray.new(origin, dir)
    local hit = Workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character})
    return hit and hit:IsDescendantOf(part.Parent)
end

local function GetClosestPlayer()
    local closest = nil
    local shortest = Settings.Aimbot_FOV
    local mx, my = Mouse.X, Mouse.Y
    
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local part = plr.Character:FindFirstChild(Settings.Aimbot_Part) or plr.Character:FindFirstChild("Head")
            if part then
                local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local d = (Vector2.new(pos.X, pos.Y) - Vector2.new(mx, my)).Magnitude
                    if d < shortest then
                        if not Settings.Aimbot_VisCheck or IsVisible(part) then
                            shortest = d
                            closest = plr
                        end
                    end
                end
            end
        end
    end
    return closest
end

local function AimbotStep()
    if not Settings.Aimbot_Enabled then return end
    local target = GetClosestPlayer()
    if target and target.Character then
        local part = target.Character:FindFirstChild(Settings.Aimbot_Part) or target.Character:FindFirstChild("Head")
        if part then
            Camera.CFrame = Camera.CFrame:Lerp(
                CFrame.new(Camera.CFrame.Position, part.Position),
                Settings.Aimbot_Smooth
            )
        end
    end
end

-- ==================== KILL AURA ====================
local lastAttack = 0

local function KillAuraStep()
    if not Settings.KillAura_Enabled then return end
    if tick() - lastAttack < Settings.KillAura_Speed then return end
    
    local char = LocalPlayer.Character
    if not char then return end
    local myRoot = char:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local plrRoot = plr.Character:FindFirstChild("HumanoidRootPart")
            local plrHead = plr.Character:FindFirstChild("Head")
            if plrRoot and plrHead then
                if (myRoot.Position - plrRoot.Position).Magnitude <= Settings.KillAura_Range then
                    local oldPos = myRoot.CFrame
                    myRoot.CFrame = plrRoot.CFrame * CFrame.new(0, 0, 2)
                    
                    local tool = char:FindFirstChildOfClass("Tool")
                    if tool and tool:FindFirstChild("Handle") then
                        pcall(function()
                            firetouchinterest(tool.Handle, plrHead, 0)
                            firetouchinterest(tool.Handle, plrHead, 1)
                        end)
                    end
                    
                    myRoot.CFrame = oldPos
                    lastAttack = tick()
                    break
                end
            end
        end
    end
end

-- ==================== ANTI-STUN ====================
local function AntiStunStep()
    if not Settings.AntiStun_Enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    end
end

-- ==================== AUTO REPAIR ====================
local function AutoRepairStep()
    if not Settings.Repair_Enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local myRoot = char:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find("generator") then
            local dist = (myRoot.Position - obj.Position).Magnitude
            if dist <= Settings.Repair_Range then
                local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
                if prompt then
                    pcall(function() fireproximityprompt(prompt) end)
                end
                local cd = obj:FindFirstChildOfClass("ClickDetector")
                if cd then
                    pcall(function() fireclickdetector(cd) end)
                end
                if not Settings.Repair_All then break end
            end
        end
    end
end

-- ==================== UI ====================
local UI_Open = true

-- ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FuckingScript"
ScreenGui.ResetOnSpawn = false
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Main window
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 480, 0, 320)
Main.Position = UDim2.new(0, 120, 0, 100)
Main.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = false
Main.Parent = ScreenGui

-- Header
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 30)
Header.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
Header.BorderSizePixel = 0
Header.Parent = Main

local HeaderAccent = Instance.new("Frame")
HeaderAccent.Size = UDim2.new(1, 0, 0, 2)
HeaderAccent.BackgroundColor3 = Color3.fromRGB(130, 100, 255)
HeaderAccent.BorderSizePixel = 0
HeaderAccent.Parent = Header

local HeaderTitle = Instance.new("TextLabel")
HeaderTitle.Text = "FUCKING SCRIPT v6"
HeaderTitle.Size = UDim2.new(0, 200, 1, 0)
HeaderTitle.Position = UDim2.new(0, 10, 0, 0)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.TextColor3 = Color3.fromRGB(220, 220, 230)
HeaderTitle.Font = Enum.Font.SourceSansBold
HeaderTitle.TextSize = 14
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.Parent = Header

-- Close button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Text = "X"
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -30, 0, 1)
CloseBtn.BackgroundTransparency = 1
CloseBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
CloseBtn.Font = Enum.Font.SourceSansBold
CloseBtn.TextSize = 16
CloseBtn.Parent = Header
CloseBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
    UI_Open = false
end)

-- Drag header
local dragging = false
local dragStart = nil
local startPos = nil

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- Tabs
local tabs = {"Aimbot", "ESP", "Kill Aura", "Anti Stun", "Repair", "Misc"}
local activeTab = "Aimbot"
local tabBtns = {}
local tabFrames = {}

local TabBar = Instance.new("Frame")
TabBar.Name = "TabBar"
TabBar.Size = UDim2.new(0, 110, 1, -30)
TabBar.Position = UDim2.new(0, 0, 0, 30)
TabBar.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
TabBar.BorderSizePixel = 0
TabBar.Parent = Main

-- Tab content area
local ContentArea = Instance.new("Frame")
ContentArea.Name = "Content"
ContentArea.Size = UDim2.new(1, -110, 1, -30)
ContentArea.Position = UDim2.new(0, 110, 0, 30)
ContentArea.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
ContentArea.BorderSizePixel = 0
ContentArea.Parent = Main

-- Create tabs
for i, tabName in ipairs(tabs) do
    -- Tab button
    local btn = Instance.new("TextButton")
    btn.Name = tabName
    btn.Text = tabName
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.Position = UDim2.new(0, 0, 0, (i-1) * 30)
    btn.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
    btn.BorderSizePixel = 0
    btn.TextColor3 = Color3.fromRGB(150, 150, 160)
    btn.Font = Enum.Font.SourceSansSemibold
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.Parent = TabBar
    table.insert(tabBtns, btn)
    
    -- Accent indicator
    local accent = Instance.new("Frame")
    accent.Name = "Accent"
    accent.Size = UDim2.new(0, 2, 1, 0)
    accent.BackgroundColor3 = Color3.fromRGB(130, 100, 255)
    accent.BorderSizePixel = 0
    accent.Visible = (tabName == "Aimbot")
    accent.Parent = btn
    
    -- Content frame
    local sf = Instance.new("ScrollingFrame")
    sf.Name = tabName
    sf.Size = UDim2.new(1, -20, 1, -20)
    sf.Position = UDim2.new(0, 10, 0, 10)
    sf.BackgroundTransparency = 1
    sf.BorderSizePixel = 0
    sf.ScrollBarThickness = 3
    sf.ScrollBarImageColor3 = Color3.fromRGB(50, 50, 60)
    sf.CanvasSize = UDim2.new(0, 0, 0, 400)
    sf.Visible = (tabName == "Aimbot")
    sf.Parent = ContentArea
    
    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 6)
    list.Parent = sf
    
    table.insert(tabFrames, sf)
    
    -- Click handler
    btn.MouseButton1Click:Connect(function()
        activeTab = tabName
        for _, b in ipairs(tabBtns) do
            b.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
            b.TextColor3 = Color3.fromRGB(150, 150, 160)
            b:FindFirstChild("Accent").Visible = false
        end
        btn.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
        btn.TextColor3 = Color3.fromRGB(220, 220, 230)
        accent.Visible = true
        
        for _, f in ipairs(tabFrames) do
            f.Visible = f.Name == tabName
        end
    end)
end

-- ==================== UI COMPONENTS ====================
local function AddToggle(parent, label, getter, setter)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 26)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local lbl = Instance.new("TextLabel")
    lbl.Text = label
    lbl.Size = UDim2.new(0, 180, 1, 0)
    lbl.Position = UDim2.new(0, 4, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(210, 210, 220)
    lbl.Font = Enum.Font.SourceSans
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame
    
    local toggleBg = Instance.new("Frame")
    toggleBg.Size = UDim2.new(0, 34, 0, 18)
    toggleBg.Position = UDim2.new(1, -38, 0, 4)
    toggleBg.BackgroundColor3 = getter() and Color3.fromRGB(130, 100, 255) or Color3.fromRGB(55, 55, 65)
    toggleBg.BorderSizePixel = 0
    toggleBg.Parent = frame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = toggleBg
    
    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 14, 0, 14)
    dot.Position = getter() and UDim2.new(0, 18, 0, 2) or UDim2.new(0, 2, 0, 2)
    dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    dot.BorderSizePixel = 0
    dot.Parent = toggleBg
    
    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot
    
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(1, 0, 1, 0)
    toggleBtn.BackgroundTransparency = 1
    toggleBtn.Text = ""
    toggleBtn.Parent = toggleBg
    
    toggleBtn.MouseButton1Click:Connect(function()
        local newVal = not getter()
        setter(newVal)
        toggleBg.BackgroundColor3 = newVal and Color3.fromRGB(130, 100, 255) or Color3.fromRGB(55, 55, 65)
        dot.Position = newVal and UDim2.new(0, 18, 0, 2) or UDim2.new(0, 2, 0, 2)
    end)
end

local function AddSlider(parent, label, getter, setter, minVal, maxVal, suffix)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 36)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local val = getter()
    local displayVal = math.floor(val * 100 + 0.5) / 100
    
    local lbl = Instance.new("TextLabel")
    lbl.Text = label
    lbl.Size = UDim2.new(0, 100, 0, 14)
    lbl.Position = UDim2.new(0, 4, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(210, 210, 220)
    lbl.Font = Enum.Font.SourceSans
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame
    
    local valLbl = Instance.new("TextLabel")
    valLbl.Text = displayVal .. (suffix or "")
    valLbl.Size = UDim2.new(0, 60, 0, 14)
    valLbl.Position = UDim2.new(1, -64, 0, 0)
    valLbl.BackgroundTransparency = 1
    valLbl.TextColor3 = Color3.fromRGB(130, 100, 255)
    valLbl.Font = Enum.Font.SourceSansSemibold
    valLbl.TextSize = 11
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = frame
    
    local sliderBg = Instance.new("Frame")
    sliderBg.Size = UDim2.new(1, -8, 0, 6)
    sliderBg.Position = UDim2.new(0, 4, 0, 20)
    sliderBg.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    sliderBg.BorderSizePixel = 0
    sliderBg.Parent = frame
    
    local bgCorner = Instance.new("UICorner")
    bgCorner.CornerRadius = UDim.new(1, 0)
    bgCorner.Parent = sliderBg
    
    local fillRatio = (val - minVal) / (maxVal - minVal)
    local sliderFill = Instance.new("Frame")
    sliderFill.Size = UDim2.new(fillRatio, 0, 1, 0)
    sliderFill.BackgroundColor3 = Color3.fromRGB(130, 100, 255)
    sliderFill.BorderSizePixel = 0
    sliderFill.Parent = sliderBg
    
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = sliderFill
    
    local sliderBtn = Instance.new("TextButton")
    sliderBtn.Size = UDim2.new(1, 0, 1, 10)
    sliderBtn.Position = UDim2.new(0, 0, 0, -2)
    sliderBtn.BackgroundTransparency = 1
    sliderBtn.Text = ""
    sliderBtn.Parent = sliderBg
    
    local sliding = false
    sliderBtn.MouseButton1Down:Connect(function() sliding = true end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if sliding and input.UserInputType == Enum.UserInputType.MouseMovement then
            local rel = math.clamp((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
            local newVal = minVal + rel * (maxVal - minVal)
            newVal = math.floor(newVal * 100 + 0.5) / 100
            newVal = math.clamp(newVal, minVal, maxVal)
            setter(newVal)
            valLbl.Text = newVal .. (suffix or "")
            sliderFill.Size = UDim2.new((newVal - minVal) / (maxVal - minVal), 0, 1, 0)
        end
    end)
end

local function AddDropdown(parent, label, getter, setter, options)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 42)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local lbl = Instance.new("TextLabel")
    lbl.Text = label
    lbl.Size = UDim2.new(0, 100, 0, 14)
    lbl.Position = UDim2.new(0, 4, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(210, 210, 220)
    lbl.Font = Enum.Font.SourceSans
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame
    
    local ddFrame = Instance.new("Frame")
    ddFrame.Size = UDim2.new(0, 140, 0, 22)
    ddFrame.Position = UDim2.new(0, 4, 0, 16)
    ddFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
    ddFrame.BorderSizePixel = 0
    ddFrame.Parent = frame
    
    local ddCorner = Instance.new("UICorner")
    ddCorner.CornerRadius = UDim.new(0, 4)
    ddCorner.Parent = ddFrame
    
    local ddText = Instance.new("TextLabel")
    ddText.Text = getter()
    ddText.Size = UDim2.new(1, -20, 1, 0)
    ddText.Position = UDim2.new(0, 8, 0, 0)
    ddText.BackgroundTransparency = 1
    ddText.TextColor3 = Color3.fromRGB(210, 210, 220)
    ddText.Font = Enum.Font.SourceSans
    ddText.TextSize = 11
    ddText.TextXAlignment = Enum.TextXAlignment.Left
    ddText.Parent = ddFrame
    
    local ddArrow = Instance.new("TextLabel")
    ddArrow.Text = "▼"
    ddArrow.Size = UDim2.new(0, 14, 1, 0)
    ddArrow.Position = UDim2.new(1, -18, 0, 0)
    ddArrow.BackgroundTransparency = 1
    ddArrow.TextColor3 = Color3.fromRGB(150, 150, 160)
    ddArrow.Font = Enum.Font.SourceSans
    ddArrow.TextSize = 8
    ddArrow.Parent = ddFrame
    
    local ddList = Instance.new("Frame")
    ddList.Size = UDim2.new(0, 140, 0, 0)
    ddList.Position = UDim2.new(0, 0, 0, 22)
    ddList.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
    ddList.BorderSizePixel = 0
    ddList.ClipsDescendants = true
    ddList.Parent = ddFrame
    
    local ddListCorner = Instance.new("UICorner")
    ddListCorner.CornerRadius = UDim.new(0, 4)
    ddListCorner.Parent = ddList
    
    local ddListLayout = Instance.new("UIListLayout")
    ddListLayout.Parent = ddList
    
    local isOpen = false
    
    for _, opt in ipairs(options) do
        local optBtn = Instance.new("TextButton")
        optBtn.Text = opt
        optBtn.Size = UDim2.new(1, 0, 0, 20)
        optBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
        optBtn.BorderSizePixel = 0
        optBtn.TextColor3 = Color3.fromRGB(180, 180, 190)
        optBtn.Font = Enum.Font.SourceSans
        optBtn.TextSize = 10
        optBtn.AutoButtonColor = false
        optBtn.Parent = ddList
        
        optBtn.MouseEnter:Connect(function()
            optBtn.BackgroundColor3 = Color3.fromRGB(130, 100, 255)
        end)
        optBtn.MouseLeave:Connect(function()
            optBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
        end)
        
        optBtn.MouseButton1Click:Connect(function()
            setter(opt)
            ddText.Text = opt
            isOpen = false
            ddList.Size = UDim2.new(0, 140, 0, 0)
        end)
    end
    
    local ddBtn = Instance.new("TextButton")
    ddBtn.Size = UDim2.new(1, 0, 0, 22)
    ddBtn.BackgroundTransparency = 1
    ddBtn.Text = ""
    ddBtn.ZIndex = 2
    ddBtn.Parent = ddFrame
    
    ddBtn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        ddList.Size = isOpen and UDim2.new(0, 140, 0, #options * 20) or UDim2.new(0, 140, 0, 0)
    end)
end

-- ==================== POPULATE TABS ====================
for _, sf in ipairs(tabFrames) do
    local name = sf.Name
    
    if name == "Aimbot" then
        AddToggle(sf, "Enabled", function() return Settings.Aimbot_Enabled end, function(v) Settings.Aimbot_Enabled = v end)
        AddSlider(sf, "FOV", function() return Settings.Aimbot_FOV end, function(v) Settings.Aimbot_FOV = v end, 10, 360, "°")
        AddSlider(sf, "Smoothness", function() return Settings.Aimbot_Smooth end, function(v) Settings.Aimbot_Smooth = v end, 0.01, 1, "")
        AddDropdown(sf, "Target Part", function() return Settings.Aimbot_Part end, function(v) Settings.Aimbot_Part = v end, {"Head", "Torso", "HumanoidRootPart"})
        AddToggle(sf, "Visibility Check", function() return Settings.Aimbot_VisCheck end, function(v) Settings.Aimbot_VisCheck = v end)
        AddToggle(sf, "Team Check", function() return Settings.Aimbot_TeamCheck end, function(v) Settings.Aimbot_TeamCheck = v end)
        AddToggle(sf, "FOV Circle", function() return Settings.Aimbot_FOVCircle end, function(v) Settings.Aimbot_FOVCircle = v end)
    elseif name == "ESP" then
        AddToggle(sf, "Enabled", function() return Settings.ESP_Enabled end, function(v) Settings.ESP_Enabled = v end)
        AddSlider(sf, "Max Distance", function() return Settings.ESP_MaxDist end, function(v) Settings.ESP_MaxDist = v end, 100, 10000, " studs")
        AddToggle(sf, "Boxes", function() return Settings.ESP_Boxes end, function(v) Settings.ESP_Boxes = v end)
        AddToggle(sf, "Names", function() return Settings.ESP_Names end, function(v) Settings.ESP_Names = v end)
        AddToggle(sf, "Distance", function() return Settings.ESP_Distance end, function(v) Settings.ESP_Distance = v end)
        AddToggle(sf, "Tracers", function() return Settings.ESP_Tracers end, function(v) Settings.ESP_Tracers = v end)
        AddToggle(sf, "Team Check", function() return Settings.ESP_TeamCheck end, function(v) Settings.ESP_TeamCheck = v end)
    elseif name == "Kill Aura" then
        AddToggle(sf, "Enabled", function() return Settings.KillAura_Enabled end, function(v) Settings.KillAura_Enabled = v end)
        AddSlider(sf, "Range", function() return Settings.KillAura_Range end, function(v) Settings.KillAura_Range = v end, 1, 50, " studs")
        AddSlider(sf, "Speed", function() return Settings.KillAura_Speed end, function(v) Settings.KillAura_Speed = v end, 0.01, 1, "s")
        AddToggle(sf, "Team Check", function() return Settings.KillAura_TeamCheck end, function(v) Settings.KillAura_TeamCheck = v end)
    elseif name == "Anti Stun" then
        AddToggle(sf, "Enabled", function() return Settings.AntiStun_Enabled end, function(v) Settings.AntiStun_Enabled = v end)
    elseif name == "Repair" then
        AddToggle(sf, "Enabled", function() return Settings.Repair_Enabled end, function(v) Settings.Repair_Enabled = v end)
        AddSlider(sf, "Range", function() return Settings.Repair_Range end, function(v) Settings.Repair_Range = v end, 5, 100, " studs")
        AddToggle(sf, "Instant Complete", function() return Settings.Repair_Instant end, function(v) Settings.Repair_Instant = v end)
        AddToggle(sf, "Repair All", function() return Settings.Repair_All end, function(v) Settings.Repair_All = v end)
    elseif name ==

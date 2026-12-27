local SCRIPT_URL = "https://raw.githubusercontent.com/Kitkatik48/Scrip.lua/refs/heads/main/Scrip.lua"

if not game:IsLoaded() then
    game.Loaded:Wait()
end
while not game:GetService("Players").LocalPlayer do
    task.wait(0.2)
end

local qot = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
if qot then
    pcall(function()
        qot('loadstring(game:HttpGet("' .. SCRIPT_URL .. '"))()')
    end)
end

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local menuCollapsed = false
local espEnabled = true
local hpBarEnabled = true
local skyboxEnabled = true
local fovEnabled = true
local fovValue = 120
local aimEnabled = true
local aimActive = false
local holdMode = false
local aimPart = "Head"
local aimScreenRadius = 250
local MAX_WORLD_DIST = 500
local lockedTarget = nil

local BLACK_SKY_TEX = "rbxassetid://159454299"

local function hijackSky(sky)
    if not sky or not sky:IsA("Sky") then return end
    sky.SkyboxBk = BLACK_SKY_TEX
    sky.SkyboxDn = BLACK_SKY_TEX
    sky.SkyboxFt = BLACK_SKY_TEX
    sky.SkyboxLf = BLACK_SKY_TEX
    sky.SkyboxRt = BLACK_SKY_TEX
    sky.SkyboxUp = BLACK_SKY_TEX
    sky.SunTextureId = ""
    sky.MoonTextureId = ""
    sky.StarCount = 0
end
local function applyBlackSky()
    if not skyboxEnabled then return end
    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA("Atmosphere") then
            obj:Destroy()
        elseif obj:IsA("Sky") then
            hijackSky(obj)
        end
    end
    if not Lighting:FindFirstChildOfClass("Sky") then
        local blackSky = Instance.new("Sky")
        blackSky.Name = "BlackSky"
        hijackSky(blackSky)
        blackSky.Parent = Lighting
    end
    Lighting.ClockTime = 0
    Lighting.Brightness = 1
    Lighting.OutdoorAmbient = Color3.fromRGB(110, 110, 115)
    Lighting.Ambient = Color3.fromRGB(110, 110, 115)
    Lighting.FogColor = Color3.fromRGB(0, 0, 0)
    Lighting.FogEnd = 100000
end

applyBlackSky()
Lighting.ChildAdded:Connect(function(child)
    if skyboxEnabled and (child:IsA("Sky") or child:IsA("Atmosphere")) then
        task.wait(0.1)
        applyBlackSky()
    end
end)

if PlayerGui:FindFirstChild("RivalsHubGui") then
    PlayerGui.RivalsHubGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RivalsHubGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 420, 0, 235)
MainFrame.Position = UDim2.new(0, 20, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BackgroundTransparency = 0.65
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.Parent = ScreenGui
local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Thickness = 2
MainStroke.Color = Color3.fromRGB(255, 255, 255)
MainStroke.Transparency = 0.5
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MainStroke.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -90, 0, 40)
Title.Position = UDim2.new(0, 18, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "RIVALS HUB"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 16
Title.Font = Enum.Font.SourceSansBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Active = true
Title.Parent = MainFrame

local SidebarFrame = Instance.new("Frame")
SidebarFrame.Name = "SidebarFrame"
SidebarFrame.Size = UDim2.new(0, 120, 1, -40)
SidebarFrame.Position = UDim2.new(0, 0, 0, 40)
SidebarFrame.BackgroundTransparency = 1
SidebarFrame.Parent = MainFrame

local SidebarList = Instance.new("UIListLayout")
SidebarList.SortOrder = Enum.SortOrder.LayoutOrder
SidebarList.Padding = UDim.new(0, 6)
SidebarList.Parent = SidebarFrame

local SidebarPadding = Instance.new("UIPadding")
SidebarPadding.PaddingLeft = UDim2.new(0, 10)
SidebarPadding.PaddingTop = UDim2.new(0, 8)
SidebarPadding.Parent = SidebarFrame

local tabsList = {}
local pagesList = {}

local function createTabButton(name, layoutOrder)
    local TabBtn = Instance.new("TextButton")
    TabBtn.Size = UDim2.new(1, -6, 0, 32)
    TabBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    TabBtn.BackgroundTransparency = 1
    TabBtn.Text = ""
    TabBtn.LayoutOrder = layoutOrder
    TabBtn.Parent = SidebarFrame
    Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 5)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -10, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextSize = 15
    Label.Font = Enum.Font.SourceSansBold
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = TabBtn

    table.insert(tabsList, TabBtn)
    return TabBtn
end
local ToggleMenuBtn = Instance.new("TextButton")
ToggleMenuBtn.Size = UDim2.new(0, 28, 0, 28)
ToggleMenuBtn.AnchorPoint = Vector2.new(1, 0)
ToggleMenuBtn.Position = UDim2.new(1, -45, 0, 6)
ToggleMenuBtn.BackgroundTransparency = 1
ToggleMenuBtn.Text = "-"
ToggleMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleMenuBtn.TextSize = 20
ToggleMenuBtn.Font = Enum.Font.SourceSansBold
ToggleMenuBtn.ZIndex = 100
ToggleMenuBtn.Active = true
ToggleMenuBtn.Parent = MainFrame

local CloseMenuBtn = Instance.new("TextButton")
CloseMenuBtn.Size = UDim2.new(0, 28, 0, 28)
CloseMenuBtn.AnchorPoint = Vector2.new(1, 0)
CloseMenuBtn.Position = UDim2.new(1, -10, 0, 6)
CloseMenuBtn.BackgroundTransparency = 1
CloseMenuBtn.Text = "X"
CloseMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseMenuBtn.TextSize = 15
CloseMenuBtn.Font = Enum.Font.SourceSansBold
CloseMenuBtn.ZIndex = 100
CloseMenuBtn.Active = true
CloseMenuBtn.Parent = MainFrame

local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, -130, 1, -40)
ContentFrame.Position = UDim2.new(0, 130, 0, 40)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

local PageVisual = Instance.new("ScrollingFrame")
PageVisual.Name = "PageVisual"
PageVisual.Size = UDim2.new(1, 0, 1, 0)
PageVisual.BackgroundTransparency = 1
PageVisual.BorderSizePixel = 0
PageVisual.ScrollBarThickness = 3
PageVisual.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
PageVisual.CanvasSize = UDim2.new(0, 0, 0, 220)
PageVisual.Visible = true
PageVisual.Parent = ContentFrame

local PVList = Instance.new("UIListLayout")
PVList.SortOrder = Enum.SortOrder.LayoutOrder
PVList.Padding = UDim.new(0, 8)
PVList.Parent = PageVisual

local PVPadding = Instance.new("UIPadding")
PVPadding.PaddingLeft, PVPadding.PaddingRight, PVPadding.PaddingTop = UDim.new(0, 5), UDim.new(0, 14), UDim.new(0, 6)
PVPadding.Parent = PageVisual

local PageAim = Instance.new("Frame")
PageAim.Name = "PageAim"
PageAim.Size = UDim2.new(1, 0, 1, 0)
PageAim.BackgroundTransparency = 1
PageAim.Visible = false
PageAim.Parent = ContentFrame

local PAList = Instance.new("UIListLayout")
PAList.SortOrder = Enum.SortOrder.LayoutOrder
PAList.Padding = UDim.new(0, 10)
PAList.Parent = PageAim

local PAPadding = Instance.new("UIPadding")
PAPadding.PaddingLeft, PAPadding.PaddingRight, PAPadding.PaddingTop = UDim.new(0, 5), UDim.new(0, 18), UDim.new(0, 8)
PAPadding.Parent = PageAim

pagesList["Tab1"] = PageVisual
pagesList["Tab2"] = PageAim
local function createToggle(parent, text, layoutOrder, initialState)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 32)
    Frame.BackgroundTransparency = 1
    Frame.LayoutOrder = layoutOrder
    Frame.Parent = parent

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -60, 1, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextSize = 15
    Label.Font = Enum.Font.SourceSansBold
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local SwitchBG = Instance.new("TextButton")
    SwitchBG.Size = UDim2.new(0, 48, 0, 22)
    SwitchBG.Position = UDim2.new(1, -48, 0.5, -11)
    SwitchBG.BackgroundColor3 = initialState and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(80, 80, 80)
    SwitchBG.BackgroundTransparency = initialState and 0 or 0.3
    SwitchBG.Text = ""
    SwitchBG.Parent = Frame
    Instance.new("UICorner", SwitchBG).CornerRadius = UDim.new(1, 0)

    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0, 16, 0, 16)
    Circle.Position = initialState and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    Circle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Circle.BorderSizePixel = 0
    Circle.Parent = SwitchBG
    Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)

    local function setStatus(state)
        local targetPos = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        local targetColor = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(80, 80, 80)
        local targetTransparency = state and 0 or 0.3
        TweenService:Create(Circle, TweenInfo.new(0.2), {Position = targetPos}):Play()
        TweenService:Create(SwitchBG, TweenInfo.new(0.2), {BackgroundColor3 = targetColor, BackgroundTransparency = targetTransparency}):Play()
    end

    return SwitchBG, setStatus, Frame
end

local ToggleEspBtn, setEspStatus = createToggle(PageVisual, "ВХ (500м)", 1, espEnabled)
local ToggleHpBtn, setHpStatus = createToggle(PageVisual, "Полоска HP", 2, hpBarEnabled)
local ToggleSkyBtn, setSkyStatus = createToggle(PageVisual, "Чёрный Скайбокс", 3, skyboxEnabled)

local FovContainer = Instance.new("Frame")
FovContainer.Name = "FovContainer"
FovContainer.Size = UDim2.new(1, 0, 0, 64)
FovContainer.BackgroundTransparency = 1
FovContainer.ClipsDescendants = true
FovContainer.LayoutOrder = 4
FovContainer.Parent = PageVisual

local ToggleFovBtn, setFovStatus, FovToggleFrame = createToggle(FovContainer, "FOV (120-240)", 1, fovEnabled)
FovToggleFrame.Position = UDim2.new(0, 0, 0, 0)

local SliderFrame = Instance.new("Frame")
SliderFrame.Size = UDim2.new(1, 0, 0, 30)
SliderFrame.Position = UDim2.new(0, 0, 0, 32)
SliderFrame.BackgroundTransparency = 1
SliderFrame.Parent = FovContainer

local SliderLabel = Instance.new("TextLabel")
SliderLabel.Size = UDim2.new(0, 60, 1, 0)
SliderLabel.BackgroundTransparency = 1
SliderLabel.Text = "Значение"
SliderLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
SliderLabel.TextSize = 13
SliderLabel.Font = Enum.Font.SourceSansBold
SliderLabel.TextXAlignment = Enum.TextXAlignment.Left
SliderLabel.Parent = SliderFrame
local SliderBG = Instance.new("TextButton")
SliderBG.Size = UDim2.new(1, -110, 0, 6)
SliderBG.Position = UDim2.new(0, 65, 0.5, -3)
SliderBG.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
SliderBG.Text = ""
SliderBG.Parent = SliderFrame
Instance.new("UICorner", SliderBG).CornerRadius = UDim.new(1, 0)

local Fill = Instance.new("Frame")
Fill.Size = UDim2.new((fovValue - 120) / (240 - 120), 0, 1, 0)
Fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Fill.BorderSizePixel = 0
Fill.Parent = SliderBG
Instance.new("UICorner", Fill).CornerRadius = UDim.new(1, 0)

local ValueLabel = Instance.new("TextLabel")
ValueLabel.Size = UDim2.new(0, 40, 1, 0)
ValueLabel.Position = UDim2.new(1, -40, 0, 0)
ValueLabel.BackgroundTransparency = 1
ValueLabel.Text = tostring(fovValue)
ValueLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
ValueLabel.TextSize = 14
ValueLabel.Font = Enum.Font.SourceSansBold
ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
ValueLabel.Parent = SliderFrame

local snapBtn = Instance.new("Frame")
snapBtn.Size = UDim2.new(0, 14, 0, 14)
snapBtn.AnchorPoint = Vector2.new(0.5, 0.5)
snapBtn.Position = UDim2.new((fovValue - 120) / (240 - 120), 0, 0.5, 0)
snapBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
snapBtn.Parent = SliderBG
Instance.new("UICorner", snapBtn).CornerRadius = UDim.new(1, 0)

local isSliding = false
local function updateSliderValue(inputPos)
    local relativeX = math.clamp((inputPos.X - SliderBG.AbsolutePosition.X) / SliderBG.AbsoluteSize.X, 0, 1)
    fovValue = math.floor(120 + (relativeX * (240 - 120)))
    ValueLabel.Text = tostring(fovValue)
    Fill.Size = UDim2.new(relativeX, 0, 1, 0)
    snapBtn.Position = UDim2.new(relativeX, 0, 0.5, 0)
    local Camera = workspace.CurrentCamera
    if fovEnabled and Camera then
        Camera.FieldOfView = fovValue
    end
end

SliderBG.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isSliding = true
        updateSliderValue(input.Position)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if isSliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        updateSliderValue(input.Position)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isSliding = false
    end
end)

local ToggleAimBtn, setAimStatus = createToggle(PageAim, "Аимбот [Q] (500м)", 1, aimEnabled)
local ToggleHoldBtn, setHoldStatus = createToggle(PageAim, "Зажатие [Q] (выкл = 1 клик)", 2, holdMode)
local TogglePartBtn, setPartStatus = createToggle(PageAim, "Цель: Тело (выкл = Голова)", 3, false)

local function selectTab(activeBtn, pageKey)
    for _, btn in ipairs(tabsList) do
        TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundTransparency = (btn == activeBtn) and 0.5 or 1}):Play()
    end
    for key, page in pairs(pagesList) do
        page.Visible = (key == pageKey)
    end
end

local Tab1 = createTabButton("Визуал", 1)
local Tab2 = createTabButton("Аимбот", 2)
selectTab(Tab1, "Tab1")

Tab1.MouseButton1Click:Connect(function() selectTab(Tab1, "Tab1") end)
Tab2.MouseButton1Click:Connect(function() selectTab(Tab2, "Tab2") end)
local espFolder = Instance.new("Folder", ScreenGui)
espFolder.Name = "EspStorage"

local function isEnemyInRange(plr)
    if plr == LocalPlayer then return false end
    if LocalPlayer.Team and plr.Team and LocalPlayer.Team == plr.Team then return false end
    local myT = LocalPlayer:GetAttribute("Team")
    local plT = plr:GetAttribute("Team")
    if myT and plT and myT == plT then return false end

    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local targetChar = plr.Character
    local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
    if not myRoot or not targetRoot then return false end

    return (myRoot.Position - targetRoot.Position).Magnitude <= MAX_WORLD_DIST
end

local function isValidTarget(part)
    if not part or not part.Parent then return false end
    local hum = part.Parent:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return false end
    return (myRoot.Position - part.Position).Magnitude <= MAX_WORLD_DIST
end

local function getClosestTarget()
    local Camera = workspace.CurrentCamera
    if not Camera then return nil end
    local bestPart = nil
    local shortestDist = aimScreenRadius
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, plr in ipairs(Players:GetPlayers()) do
        if isEnemyInRange(plr) and plr.Character then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local part = plr.Character:FindFirstChild(aimPart) or plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and part then
                local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                    if dist < shortestDist then
                        shortestDist = dist
                        bestPart = part
                    end
                end
            end
        end
    end
    return bestPart
end

ToggleEspBtn.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    setEspStatus(espEnabled)
    if not espEnabled then
        for _, v in ipairs(espFolder:GetChildren()) do
            if string.find(v.Name, "_HL$") then v:Destroy() end
        end
    end
end)

ToggleHpBtn.MouseButton1Click:Connect(function()
    hpBarEnabled = not hpBarEnabled
    setHpStatus(hpBarEnabled)
    if not hpBarEnabled then
        for _, v in ipairs(espFolder:GetChildren()) do
            if string.find(v.Name, "_HP$") then v:Destroy() end
        end
    end
end)

ToggleSkyBtn.MouseButton1Click:Connect(function()
    skyboxEnabled = not skyboxEnabled
    setSkyStatus(skyboxEnabled)
    if skyboxEnabled then applyBlackSky() end
end)

ToggleFovBtn.MouseButton1Click:Connect(function()
    fovEnabled = not fovEnabled
    setFovStatus(fovEnabled)
    local targetHeight = fovEnabled and 64 or 32
    TweenService:Create(FovContainer, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, targetHeight)}):Play()
    local Camera = workspace.CurrentCamera
    if not fovEnabled and Camera then
        Camera.FieldOfView = 70
    end
end)

ToggleAimBtn.MouseButton1Click:Connect(function()
    aimEnabled = not aimEnabled
    setAimStatus(aimEnabled)
    if not aimEnabled then
        aimActive = false
        lockedTarget = nil
    end
end)

ToggleHoldBtn.MouseButton1Click:Connect(function()
    holdMode = not holdMode
    setHoldStatus(holdMode)
    aimActive = false
    lockedTarget = nil
end)

TogglePartBtn.MouseButton1Click:Connect(function()
    lockedTarget = nil
    local isTorso = (aimPart == "Head")
    aimPart = isTorso and "HumanoidRootPart" or "Head"
    setPartStatus(isTorso)
end)

UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Q and aimEnabled then
        if holdMode then
            aimActive = true
        else
            aimActive = not aimActive
            if not aimActive then lockedTarget = nil end
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Q and holdMode then
        aimActive = false
        lockedTarget = nil
    end
end)

local run = true
local bindName = "RivalsHardAimLock"

RunService:BindToRenderStep(bindName, Enum.RenderPriority.Last.Value + 50, function()
    if not run then return end
    local Camera = workspace.CurrentCamera
    if not Camera then return end

    if fovEnabled and Camera.FieldOfView ~= fovValue then
        Camera.FieldOfView = fovValue
    end

    if aimEnabled and aimActive then
        if not isValidTarget(lockedTarget) then
            lockedTarget = getClosestTarget()
        end
        if lockedTarget then
            local screenPos, onScreen = Camera:WorldToViewportPoint(lockedTarget.Position)
            if onScreen and mousemoverel then
                local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
                mousemoverel(screenPos.X - center.X, screenPos.Y - center.Y)
            end
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, lockedTarget.Position)
        end
    else
        lockedTarget = nil
    end
end)

task.spawn(function()
    while run and ScreenGui.Parent do
        if skyboxEnabled then applyBlackSky() end
        local activeHl = {}
        local activeHp = {}

        for _, plr in ipairs(Players:GetPlayers()) do
            if isEnemyInRange(plr) and plr.Character then
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local head = plr.Character:FindFirstChild("Head") or hrp
                if hum and hum.Health > 0 and hrp then
                    if espEnabled then
                        activeHl[plr.Name .. "_HL"] = true
                        local hl = espFolder:FindFirstChild(plr.Name .. "_HL")
                        if not hl then
                            hl = Instance.new("Highlight", espFolder)
                            hl.Name = plr.Name .. "_HL"
                            hl.FillColor = Color3.fromRGB(255, 55, 70)
                            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                            hl.FillTransparency = 0.65
                            hl.OutlineTransparency = 0.1
                        end
                        hl.Adornee = plr.Character
                    end

                    if hpBarEnabled and head then
                        activeHp[plr.Name .. "_HP"] = true
                        local bb = espFolder:FindFirstChild(plr.Name .. "_HP")
                        if not bb then
                            bb = Instance.new("BillboardGui", espFolder)
                            bb.Name = plr.Name .. "_HP"
                            bb.Size = UDim2.new(0, 56, 0, 6)
                            bb.StudsOffset = Vector3.new(0, 2.2, 0)
                            bb.AlwaysOnTop = true

                            local bg = Instance.new("Frame", bb)
                            bg.Name = "BG"
                            bg.Size = UDim2.new(1, 0, 1, 0)
                            bg.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
                            bg.BorderSizePixel = 0
                            Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)

                            local stroke = Instance.new("UIStroke", bg)
                            stroke.Thickness = 1
                            stroke.Color = Color3.fromRGB(255, 255, 255)
                            stroke.Transparency = 0.4

                            local fill = Instance.new("Frame", bg)
                            fill.Name = "Fill"
                            fill.Size = UDim2.new(1, 0, 1, 0)
                            fill.BackgroundColor3 = Color3.fromRGB(70, 235, 110)
                            fill.BorderSizePixel = 0
                            Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
                        end
                        bb.Adornee = head
                        local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        local fillBar = bb.BG.Fill
                        fillBar.Size = UDim2.new(ratio, 0, 1, 0)
                        fillBar.BackgroundColor3 = Color3.fromHSV(ratio * 0.33, 0.85, 0.95)
                    end
                end
            end
        end

        for _, child in ipairs(espFolder:GetChildren()) do
            if not activeHl[child.Name] and not activeHp[child.Name] then
                child:Destroy()
            end
        end
        task.wait(0.15)
    end
end)

local dragging, dragInput, dragStart, startPos
Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
Title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
ToggleMenuBtn.MouseButton1Click:Connect(function()
    menuCollapsed = not menuCollapsed
    local targetHeight = menuCollapsed and 40 or 235
    ToggleMenuBtn.Text = menuCollapsed and "+" or "-"
    TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 420, 0, targetHeight)}):Play()
    ContentFrame.Visible = not menuCollapsed
    SidebarFrame.Visible = not menuCollapsed
end)

CloseMenuBtn.MouseButton1Click:Connect(function()
    run = false
    pcall(function() RunService:UnbindFromRenderStep(bindName) end)
    local Camera = workspace.CurrentCamera
    if Camera then Camera.FieldOfView = 70 end
    ContentFrame.Visible = false
    SidebarFrame.Visible = false
    local closeTween = TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, 420, 0, 0)})
    closeTween:Play()
    closeTween.Completed:Connect(function()
        ScreenGui:Destroy()
    end)
end)

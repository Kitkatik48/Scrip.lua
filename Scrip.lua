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
local skyboxEnabled = true
local aimEnabled = true
local aimActive = false
local holdMode = false
local aimPart = "Head"
local fovRadius = 250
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
MainFrame.Size = UDim2.new(0, 420, 0, 180)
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
SidebarPadding.PaddingLeft = UDim.new(0, 10)
SidebarPadding.PaddingTop = UDim.new(0, 8)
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

local PageVisual = Instance.new("Frame")
PageVisual.Name = "PageVisual"
PageVisual.Size = UDim2.new(1, 0, 1, 0)
PageVisual.BackgroundTransparency = 1
PageVisual.Visible = true
PageVisual.Parent = ContentFrame

local PVList = Instance.new("UIListLayout")
PVList.SortOrder = Enum.SortOrder.LayoutOrder
PVList.Padding = UDim.new(0, 10)
PVList.Parent = PageVisual

local PVPadding = Instance.new("UIPadding")
PVPadding.PaddingLeft, PVPadding.PaddingRight, PVPadding.PaddingTop = UDim.new(0, 5), UDim.new(0, 18), UDim.new(0, 8)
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
    Frame.Size = UDim2.new(1, 0, 0, 34)
    Frame.BackgroundTransparency = 1
    Frame.LayoutOrder = layoutOrder
    Frame.Parent = parent

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -60, 1, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextSize = 16
    Label.Font = Enum.Font.SourceSansBold
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local SwitchBG = Instance.new("TextButton")
    SwitchBG.Size = UDim2.new(0, 50, 0, 24)
    SwitchBG.Position = UDim2.new(1, -50, 0.5, -12)
    SwitchBG.BackgroundColor3 = initialState and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(80, 80, 80)
    SwitchBG.BackgroundTransparency = initialState and 0 or 0.3
    SwitchBG.Text = ""
    SwitchBG.Parent = Frame

    Instance.new("UICorner", SwitchBG).CornerRadius = UDim.new(1, 0)

    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0, 18, 0, 18)
    Circle.Position = initialState and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
    Circle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Circle.BorderSizePixel = 0
    Circle.Parent = SwitchBG

    Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)

    local function setStatus(state)
        local targetPos = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
        local targetColor = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(80, 80, 80)
        local targetTransparency = state and 0 or 0.3
        TweenService:Create(Circle, TweenInfo.new(0.2), {Position = targetPos}):Play()
        TweenService:Create(SwitchBG, TweenInfo.new(0.2), {BackgroundColor3 = targetColor, BackgroundTransparency = targetTransparency}):Play()
    end

    return SwitchBG, setStatus
end

local ToggleEspBtn, setEspStatus = createToggle(PageVisual, "ВХ (ESP)", 1, espEnabled)
local ToggleSkyBtn, setSkyStatus = createToggle(PageVisual, "Чёрный Скайбокс", 2, skyboxEnabled)

local ToggleAimBtn, setAimStatus = createToggle(PageAim, "Аимбот [Q]", 1, aimEnabled)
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

local function isEnemy(plr)
    if plr == LocalPlayer then return false end
    if LocalPlayer.Team and plr.Team and LocalPlayer.Team == plr.Team then return false end
    local myT = LocalPlayer:GetAttribute("Team")
    local plT = plr:GetAttribute("Team")
    if myT and plT and myT == plT then return false end
    return true
end

local function isValidTarget(part)
    if not part or not part.Parent then return false end
    local hum = part.Parent:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health > 0
end

local function getClosestTarget()
    local Camera = workspace.CurrentCamera
    if not Camera then return nil end
    local bestPart = nil
    local shortestDist = fovRadius
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, plr in ipairs(Players:GetPlayers()) do
        if isEnemy(plr) and plr.Character then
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
        for _, v in ipairs(espFolder:GetChildren()) do v:Destroy() end
    end
end)

ToggleSkyBtn.MouseButton1Click:Connect(function()
    skyboxEnabled = not skyboxEnabled
    setSkyStatus(skyboxEnabled)
    if skyboxEnabled then applyBlackSky() end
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

RunService:BindToRenderStep(bindName, Enum.RenderPriority.Camera.Value + 10, function()
    if not run then return end
    local Camera = workspace.CurrentCamera
    if not Camera then return end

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
        if espEnabled then
            local activeNames = {}
            for _, plr in ipairs(Players:GetPlayers()) do
                if isEnemy(plr) and plr.Character then
                    local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    if hum and hum.Health > 0 and hrp then
                        activeNames[plr.Name] = true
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
                end
            end
            for _, child in ipairs(espFolder:GetChildren()) do
                local ownerName = string.match(child.Name, "^(.+)_HL$")
                if ownerName and not activeNames[ownerName] then
                    child:Destroy()
                end
            end
        end
        task.wait(0.2)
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
    local targetHeight = menuCollapsed and 40 or 180
    ToggleMenuBtn.Text = menuCollapsed and "+" or "-"
    TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 420, 0, targetHeight)}):Play()
    ContentFrame.Visible = not menuCollapsed
    SidebarFrame.Visible = not menuCollapsed
end)

CloseMenuBtn.MouseButton1Click:Connect(function()
    run = false
    pcall(function() RunService:UnbindFromRenderStep(bindName) end)
    ContentFrame.Visible = false
    SidebarFrame.Visible = false
    local closeTween = TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, 420, 0, 0)})
    closeTween:Play()
    closeTween.Completed:Connect(function()
        ScreenGui:Destroy()
    end)
end)

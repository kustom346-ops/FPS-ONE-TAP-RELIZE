local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

local Window = Rayfield:CreateWindow({
    name = "SLAUGHTER",
    subtitle = "RELIZE: 2.0",
    sidebarLayout = true,
    configuration = {
        autoSave = false,
        autoLoad = false,
        fileName = "SlaughterConfig"
    }
})

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")

local Settings = {
    AimBotEnabled = false,
    AimSmoothness = 1,
    AutoFireEnabled = false,
    AimPart = "Head",
    SilentEnabled = false,
    SilentPart = "Hitbox_Head",
    RapidFireConstantsEnabled = false,
    RapidFireSpamEnabled = false,
    BulletsPerShot = 10,
    UltraAnimations = false,
    FOV = 200,
    VisibleCheckEnabled = true,
    MaxTargetDistance = 1000,
    ESPEnabled = false,
    ESPColor = Color3.fromRGB(255, 0, 0),
    ESPBoxes = false,
    ESPTracers = false,
    ESPNames = false,
    ESPDistance = false,
    ESPHealth = false,
    ESPSkeleton = false,
    ESPTracerOrigin = "Bottom",
    ESPMaxDistance = 1000,
    ESPTextSize = 14,
    HitboxEnabled = false,
    HitboxSize = 10.0,
    HitboxTransparency = 0.7,
    NightModeEnabled = false,
    NightIntensity = -0.2,
    NightSaturation = -0.3,
    NightTint = Color3.fromRGB(100, 120, 180),
    FogEnd = 1000,
    FogColor = Color3.fromRGB(192, 192, 192),
    NewYearModeEnabled = false,
    MagicBulletEnabled = false,
}

local OriginalHitboxes = {}

-- Визуальные эффекты (Ночной режим)
local nightModeCC = Instance.new("ColorCorrectionEffect")
nightModeCC.Name = "SlaughterNightMode"
nightModeCC.Brightness = Settings.NightIntensity
nightModeCC.Contrast = 0.1
nightModeCC.Saturation = Settings.NightSaturation
nightModeCC.TintColor = Settings.NightTint
nightModeCC.Enabled = false
nightModeCC.Parent = Lighting

-- ==================== NEW YEAR MODE (SNOW) ====================
local nySnowPart = nil
local nyCC = nil

local function toggleNewYearMode(state)
    Settings.NewYearModeEnabled = state
    
    if state then
        if not nySnowPart then
            nySnowPart = Instance.new("Part")
            nySnowPart.Name = "NewYearSnowPart"
            nySnowPart.Size = Vector3.new(1, 1, 1)
            nySnowPart.Transparency = 1
            nySnowPart.Anchored = true
            nySnowPart.CanCollide = false
            nySnowPart.Parent = Workspace
            
            local snowEmitter = Instance.new("ParticleEmitter")
            snowEmitter.Texture = "rbxassetid://241876428"
            snowEmitter.Rate = 1000
            snowEmitter.Lifetime = NumberRange.new(3, 5)
            snowEmitter.Speed = NumberRange.new(5, 10)
            snowEmitter.Acceleration = Vector3.new(0, -5, 0)
            snowEmitter.Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.3),
                NumberSequenceKeypoint.new(1, 0.5)
            })
            snowEmitter.Rotation = NumberRange.new(0, 360)
            snowEmitter.RotSpeed = NumberRange.new(-20, 20)
            snowEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
            snowEmitter.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.5),
                NumberSequenceKeypoint.new(1, 0.9)
            })
            snowEmitter.Parent = nySnowPart
        end
        
        if not nyCC then
            nyCC = Instance.new("ColorCorrectionEffect")
            nyCC.Name = "NewYearCC"
            nyCC.TintColor = Color3.fromRGB(180, 220, 255)
            nyCC.Brightness = 0.1
            nyCC.Contrast = 0.1
            nyCC.Parent = Lighting
        end
        
        task.spawn(function()
            while Settings.NewYearModeEnabled do
                if nySnowPart and nySnowPart.Parent and Camera then
                    nySnowPart.CFrame = Camera.CFrame * CFrame.new(0, 30, -50)
                end
                task.wait(0.05)
            end
        end)
        
    else
        if nySnowPart then
            nySnowPart:Destroy()
            nySnowPart = nil
        end
        if nyCC then
            nyCC:Destroy()
            nyCC = nil
        end
    end
end
-- =====================================================

-- ==================== MAGIC BULLET (NOCLIP) ====================
local function toggleMagicBullet(state)
    Settings.MagicBulletEnabled = state
    local map = workspace:FindFirstChild("Map")
    if not map then return end

    if state then
        for _, part in ipairs(map:GetDescendants()) do
            if part:IsA("BasePart") then
                if part:GetAttribute("OriginalCanCollide") == nil then
                    part:SetAttribute("OriginalCanCollide", part.CanCollide)
                end
                part.CanCollide = false
            end
        end
    else
        for _, part in ipairs(map:GetDescendants()) do
            if part:IsA("BasePart") then
                local orig = part:GetAttribute("OriginalCanCollide")
                if orig ~= nil then
                    part.CanCollide = orig
                    part:SetAttribute("OriginalCanCollide", nil)
                end
            end
        end
    end
end
-- =====================================================

local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1.5
fovCircle.NumSides = 60
fovCircle.Filled = false
fovCircle.Color = Color3.fromRGB(255, 0, 0)
fovCircle.Transparency = 1
fovCircle.Visible = false

RunService.RenderStepped:Connect(function()
    if Settings.AimBotEnabled or Settings.SilentEnabled or Settings.RapidFireSpamEnabled or Settings.RapidFireConstantsEnabled then
        fovCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        fovCircle.Radius = Settings.FOV
        fovCircle.Visible = true
    else
        fovCircle.Visible = false
    end
end)

local function getPlayerCharacterSet()
    local set = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character then
            set[player.Character] = true
        end
    end
    if LocalPlayer.Character then
        set[LocalPlayer.Character] = true
    end
    return set
end

-- ==================== ESP ====================
local ESPObjects = {}

local function newDrawing(class, props)
    local d = Drawing.new(class)
    for k, v in pairs(props) do d[k] = v end
    d.Visible = false
    return d
end

local function createESPEntry(model)
    if not model or not model:IsA("Model") or not model:FindFirstChild("Humanoid") then return nil end
    if ESPObjects[model] then return ESPObjects[model] end

    local highlight = Instance.new("Highlight")
    highlight.Name = "SlaughterESP"
    highlight.Adornee = model
    highlight.FillColor = Settings.ESPColor
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = Settings.ESPColor
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = model

    local entry = {
        highlight = highlight,
        box = newDrawing("Square", { Thickness = 1.5, Filled = false, Color = Settings.ESPColor, Transparency = 1 }),
        boxOutline = newDrawing("Square", { Thickness = 3, Filled = false, Color = Color3.fromRGB(0,0,0), Transparency = 0.6 }),
        tracer = newDrawing("Line", { Thickness = 1.5, Color = Settings.ESPColor, Transparency = 1 }),
        tracerOutline = newDrawing("Line", { Thickness = 3, Color = Color3.fromRGB(0,0,0), Transparency = 0.6 }),
        name = newDrawing("Text", { Size = Settings.ESPTextSize, Center = true, Outline = true, OutlineColor = Color3.fromRGB(0,0,0), Color = Color3.fromRGB(255,255,255), Font = 2 }),
        distance = newDrawing("Text", { Size = Settings.ESPTextSize, Center = true, Outline = true, OutlineColor = Color3.fromRGB(0,0,0), Color = Color3.fromRGB(200,200,200), Font = 2 }),
        healthBarBg = newDrawing("Square", { Thickness = 1, Filled = true, Color = Color3.fromRGB(0,0,0), Transparency = 0.5 }),
        healthBar = newDrawing("Square", { Thickness = 1, Filled = true, Color = Color3.fromRGB(0,255,0), Transparency = 0.3 }),
        skeletonLines = {},
    }

    ESPObjects[model] = entry
    return entry
end

local function destroyESPEntry(model)
    local entry = ESPObjects[model]
    if not entry then return end

    if entry.highlight and entry.highlight.Parent then
        entry.highlight:Destroy()
    end

    for key, d in pairs(entry) do
        if key ~= "highlight" and key ~= "skeletonLines" then
            if d and d.Remove then
                pcall(function() d:Remove() end)
            end
        end
    end

    if entry.skeletonLines then
        for _, line in ipairs(entry.skeletonLines) do
            if line and line.Remove then
                pcall(function() line:Remove() end)
            end
        end
    end

    ESPObjects[model] = nil
end

local function clearAllESP()
    for model, _ in pairs(ESPObjects) do
        destroyESPEntry(model)
    end
    ESPObjects = {}
end

local SKELETON_PAIRS = {
    {"Head", "UpperTorso"},
    {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"},
    {"LeftUpperArm", "LeftLowerArm"},
    {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"},
    {"RightUpperArm", "RightLowerArm"},
    {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"},
    {"LeftUpperLeg", "LeftLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"},
    {"RightUpperLeg", "RightLowerLeg"},
    {"RightLowerLeg", "RightFoot"},
}

local R6_MAP = {
    Head = "Head", UpperTorso = "Torso", LowerTorso = "Torso",
    LeftUpperArm = "Left Arm", LeftLowerArm = "Left Arm", LeftHand = "Left Arm",
    RightUpperArm = "Right Arm", RightLowerArm = "Right Arm", RightHand = "Right Arm",
    LeftUpperLeg = "Left Leg", LeftLowerLeg = "Left Leg", LeftFoot = "Left Leg",
    RightUpperLeg = "Right Leg", RightLowerLeg = "Right Leg", RightFoot = "Right Leg",
}

local function getPart(model, name)
    local p = model:FindFirstChild(name)
    if p and p:IsA("BasePart") then return p end
    local alt = R6_MAP[name]
    if alt then
        local r6 = model:FindFirstChild(alt)
        if r6 and r6:IsA("BasePart") then return r6 end
    end
    return nil
end

local function getBoundingBox(model)
    local head = model:FindFirstChild("Head")
    if not head or not head:IsA("BasePart") then return nil end
    local root = model:FindFirstChild("HumanoidRootPart") or head
    if not root:IsA("BasePart") then return nil end

    local topPos = head.Position + Vector3.new(0, head.Size.Y / 2, 0)
    local bottomPos = root.Position - Vector3.new(0, 3, 0)

    local topScreen, topOn = Camera:WorldToViewportPoint(topPos)
    local bottomScreen, bottomOn = Camera:WorldToViewportPoint(bottomPos)
    if not (topOn and bottomOn) then return nil end

    local height = math.abs(bottomScreen.Y - topScreen.Y)
    local width = height * 0.55

    return {
        x = topScreen.X - width / 2,
        y = topScreen.Y,
        w = width,
        h = height,
        centerX = topScreen.X,
        topY = topScreen.Y,
        bottomY = bottomScreen.Y,
    }
end

local function updateESP()
    if not Settings.ESPEnabled then return end

    local playerSet = getPlayerCharacterSet()
    local camPos = Camera.CFrame.Position
    local vpSize = Camera.ViewportSize
    local tracerOrigin = Vector2.new(vpSize.X / 2, vpSize.Y)
    if Settings.ESPTracerOrigin == "Mouse" then
        local m = UserInputService:GetMouseLocation()
        tracerOrigin = Vector2.new(m.X, m.Y)
    elseif Settings.ESPTracerOrigin == "Center" then
        tracerOrigin = Vector2.new(vpSize.X / 2, vpSize.Y / 2)
    end

    local validModels = {}

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            validModels[player.Character] = player
        end
    end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model")
        and obj:FindFirstChild("Humanoid")
        and not playerSet[obj]
        and obj ~= LocalPlayer.Character
        and validModels[obj] == nil then
            validModels[obj] = false
        end
    end

    for model, entry in pairs(ESPObjects) do
        local hum = model:FindFirstChildOfClass("Humanoid")
        local head = model:FindFirstChild("Head")
        local isDead = (not hum) or hum.Health <= 0
        local isGone = not model.Parent or not head or not head:IsA("BasePart")
        local tooFar = false
        if not isGone and head then
            tooFar = (head.Position - camPos).Magnitude > Settings.ESPMaxDistance
        end

        if isDead or isGone or tooFar or validModels[model] == nil then
            destroyESPEntry(model)
        end
    end

    for model, player in pairs(validModels) do
        if not model.Parent then continue end

        local hum = model:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end

        local head = model:FindFirstChild("Head")
        if not head or not head:IsA("BasePart") then continue end

        local dist = (head.Position - camPos).Magnitude
        if dist > Settings.ESPMaxDistance then continue end

        local entry = createESPEntry(model)
        if not entry then continue end

        local box = getBoundingBox(model)

        entry.highlight.Enabled = true
        entry.highlight.FillColor = Settings.ESPColor
        entry.highlight.OutlineColor = Settings.ESPColor
        entry.highlight.FillTransparency = 0.5

        if Settings.ESPBoxes and box then
            entry.boxOutline.Visible = true
            entry.boxOutline.Size = Vector2.new(box.w, box.h)
            entry.boxOutline.Position = Vector2.new(box.x, box.y)
            entry.boxOutline.Color = Color3.fromRGB(0, 0, 0)

            entry.box.Visible = true
            entry.box.Size = Vector2.new(box.w, box.h)
            entry.box.Position = Vector2.new(box.x, box.y)
            entry.box.Color = Settings.ESPColor
        else
            entry.box.Visible = false
            entry.boxOutline.Visible = false
        end

        if Settings.ESPTracers and box then
            entry.tracerOutline.Visible = true
            entry.tracerOutline.From = tracerOrigin
            entry.tracerOutline.To = Vector2.new(box.centerX, box.bottomY)
            entry.tracerOutline.Color = Color3.fromRGB(0, 0, 0)

            entry.tracer.Visible = true
            entry.tracer.From = tracerOrigin
            entry.tracer.To = Vector2.new(box.centerX, box.bottomY)
            entry.tracer.Color = Settings.ESPColor
        else
            entry.tracer.Visible = false
            entry.tracerOutline.Visible = false
        end

        if Settings.ESPNames and box then
            local nameStr
            if player then
                nameStr = player.Name
            else
                nameStr = model.Name ~= "Model" and model.Name or "Bot"
            end
            entry.name.Visible = true
            entry.name.Text = nameStr
            entry.name.Position = Vector2.new(box.centerX, box.topY - 16)
            entry.name.Color = Settings.ESPColor
            entry.name.Size = Settings.ESPTextSize
        else
            entry.name.Visible = false
        end

        if Settings.ESPDistance and box then
            entry.distance.Visible = true
            entry.distance.Text = string.format("[%d m]", math.floor(dist))
            entry.distance.Position = Vector2.new(box.centerX, box.bottomY + 2)
            entry.distance.Color = Color3.fromRGB(200, 200, 200)
            entry.distance.Size = Settings.ESPTextSize
        else
            entry.distance.Visible = false
        end

        if Settings.ESPHealth and box then
            local hp = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            local barW = 3
            local barX = box.x - 6

            entry.healthBarBg.Visible = true
            entry.healthBarBg.Size = Vector2.new(barW, box.h)
            entry.healthBarBg.Position = Vector2.new(barX, box.y)
            entry.healthBarBg.Color = Color3.fromRGB(0, 0, 0)

            entry.healthBar.Visible = true
            entry.healthBar.Size = Vector2.new(barW, box.h * hp)
            entry.healthBar.Position = Vector2.new(barX, box.y + box.h * (1 - hp))
            entry.healthBar.Color = Color3.fromRGB(
                math.floor(255 * (1 - hp)),
                math.floor(255 * hp),
                0
            )
        else
            entry.healthBar.Visible = false
            entry.healthBarBg.Visible = false
        end

        if Settings.ESPSkeleton and box then
            if #entry.skeletonLines == 0 then
                for _ = 1, #SKELETON_PAIRS do
                    table.insert(entry.skeletonLines, newDrawing("Line", {
                        Thickness = 1,
                        Color = Settings.ESPColor,
                        Transparency = 1,
                    }))
                end
            end

            for i, pair in ipairs(SKELETON_PAIRS) do
                local line = entry.skeletonLines[i]
                local p1 = getPart(model, pair[1])
                local p2 = getPart(model, pair[2])
                if p1 and p2 then
                    local s1, on1 = Camera:WorldToViewportPoint(p1.Position)
                    local s2, on2 = Camera:WorldToViewportPoint(p2.Position)
                    if on1 and on2 then
                        line.Visible = true
                        line.From = Vector2.new(s1.X, s1.Y)
                        line.To = Vector2.new(s2.X, s2.Y)
                        line.Color = Settings.ESPColor
                    else
                        line.Visible = false
                    end
                else
                    line.Visible = false
                end
            end
        else
            for _, line in ipairs(entry.skeletonLines) do
                line.Visible = false
            end
        end
    end
end

RunService.RenderStepped:Connect(function()
    if Settings.ESPEnabled then
        updateESP()
    else
        if next(ESPObjects) ~= nil then
            clearAllESP()
        end
    end
end)

-- ==================== AIM / SILENT / RAPID ====================
local function isVisible(targetPart, targetModel)
    if not Settings.VisibleCheckEnabled then return true end
    local localChar = LocalPlayer.Character
    if not localChar then return false end

    local origin = Camera.CFrame.Position
    local delta = targetPart.Position - origin
    if delta.Magnitude > Settings.MaxTargetDistance then return false end

    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {localChar, targetModel}
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local ray = Workspace:Raycast(origin, delta, rayParams)
    return ray == nil
end

local targetCache = { part = nil, time = 0, result = nil }

local function getBestTarget(targetPartName)
    local now = tick()
    if targetCache.part == targetPartName and (now - targetCache.time) < 0.016 then
        return targetCache.result
    end

    local closest = nil
    local shortestDist = Settings.FOV
    local localChar = LocalPlayer.Character
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    if not localChar or not localChar:FindFirstChild("HumanoidRootPart") then
        targetCache.part = targetPartName
        targetCache.time = now
        targetCache.result = nil
        return nil
    end

    local playerSet = getPlayerCharacterSet()

    local function checkTarget(targetPart, targetModel)
        if not targetPart or not targetPart.Parent then return end
        if targetModel == LocalPlayer.Character then return end
        if targetPart:IsDescendantOf(LocalPlayer.Character) then return end
        local humanoid = targetModel:FindFirstChild("Humanoid")
        if humanoid and humanoid.Health <= 0 then return end

        local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
        if onScreen then
            local dist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
            if dist < shortestDist then
                if isVisible(targetPart, targetModel) then
                    shortestDist = dist
                    closest = targetPart
                end
            end
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local targetPart = player.Character:FindFirstChild(targetPartName) or player.Character:FindFirstChild("HumanoidRootPart")
            checkTarget(targetPart, player.Character)
        end
    end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and not playerSet[obj] then
            local targetPart = obj:FindFirstChild(targetPartName) or obj:FindFirstChild("HumanoidRootPart")
            checkTarget(targetPart, obj)
        end
    end

    targetCache.part = targetPartName
    targetCache.time = now
    targetCache.result = closest
    return closest
end

local WeaponConstants = nil
local OriginalConstants = nil

local function findWeaponConstants()
    if WeaponConstants then return WeaponConstants end
    local success, gc = pcall(getgc, true)
    if not success or type(gc) ~= "table" then return nil end
    
    for _, obj in pairs(gc) do
        if type(obj) == "table" then
            local success2, constants = pcall(function() return obj.Constants end)
            if success2 and type(constants) == "table" then
                local success3, firerate = pcall(function() return constants.DEFAULT_FIRERATE end)
                if success3 and firerate then
                    WeaponConstants = constants
                    return WeaponConstants
                end
            end
        end
    end
    return nil
end

local function setRapidFireConstants(state)
    local constants = findWeaponConstants()
    if not constants then return end

    if state then
        if not OriginalConstants then
            OriginalConstants = {
                DEFAULT_FIRERATE = constants.DEFAULT_FIRERATE,
                DEFAULT_PISTOL_FIRERATE = constants.DEFAULT_PISTOL_FIRERATE,
                DEFAULT_RELOAD_TIME = constants.DEFAULT_RELOAD_TIME,
                DEFAULT_PISTOL_RELOAD_TIME = constants.DEFAULT_PISTOL_RELOAD_TIME,
                DEFAULT_MAGAZINE = constants.DEFAULT_MAGAZINE,
            }
        end
        pcall(function()
            constants.DEFAULT_FIRERATE = 0
            constants.DEFAULT_PISTOL_FIRERATE = 0
            constants.DEFAULT_RELOAD_TIME = 0
            constants.DEFAULT_PISTOL_RELOAD_TIME = 0
            constants.DEFAULT_MAGAZINE = 999999
        end)
    else
        if OriginalConstants then
            pcall(function()
                for k, v in pairs(OriginalConstants) do
                    constants[k] = v
                end
            end)
        end
    end
end

local function speedUpAnimations()
    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then return end

    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        local animName = track.Animation and track.Animation.Name:lower() or ""
        if animName:find("reload") or animName:find("fire") or animName:find("bolt") or animName:find("shoot") or animName:find("primary") then
            track:AdjustSpeed(1000)
        end
    end
end

task.spawn(function()
    while task.wait(0.1) do
        if Settings.UltraAnimations then
            speedUpAnimations()
        end
    end
end)

local function hookFastCast()
    local success, FastCastRedux = pcall(function()
        return require(Workspace.Parent.ReplicatedStorage.Common.Components.FastCastRedux)
    end)

    if not success or not FastCastRedux then return false end

    local originalFire = FastCastRedux.Fire or (FastCastRedux.ActiveCast and FastCastRedux.ActiveCast.Fire)
    if not originalFire then return false end

    local newFire = function(self, origin, direction, ...)
        local extraArgs = table.pack(...)

        local isLocalShot = false
        if origin then
            local distToCamera = (origin - Camera.CFrame.Position).Magnitude
            if distToCamera < 25 then isLocalShot = true end
        end

        if isLocalShot then
            if Settings.SilentEnabled then
                local target = getBestTarget(Settings.SilentPart)
                if target then
                    origin = Camera.CFrame.Position
                    direction = (target.Position - origin).Unit
                end
            end

            if Settings.RapidFireSpamEnabled then
                task.spawn(function()
                    for i = 1, Settings.BulletsPerShot do
                        if not Settings.RapidFireSpamEnabled then break end
                        originalFire(self, origin, direction, table.unpack(extraArgs, 1, extraArgs.n))
                        task.wait(0.05)
                    end
                end)
                return
            end
        end

        return originalFire(self, origin, direction, table.unpack(extraArgs, 1, extraArgs.n))
    end

    if FastCastRedux.Fire then FastCastRedux.Fire = newFire
    elseif FastCastRedux.ActiveCast then FastCastRedux.ActiveCast.Fire = newFire end
    return true
end

task.spawn(function()
    while not hookFastCast() do task.wait(2) end
end)

local aimConnection = nil
local lastFireTime = 0

local function getAngleDelta(fromCF, toCF)
    local dot = math.clamp(fromCF.LookVector:Dot(toCF.LookVector), -1, 1)
    return math.deg(math.acos(dot))
end

local function aimAt(target, dt)
    local desired = CFrame.new(Camera.CFrame.Position, target.Position)
    if Settings.AimSmoothness <= 0 then
        Camera.CFrame = desired
        return
    end

    local speedDegPerSec = 720 / Settings.AimSmoothness
    local angle = getAngleDelta(Camera.CFrame, desired)
    if angle < 0.1 then
        Camera.CFrame = desired
        return
    end

    local step = math.clamp((speedDegPerSec * dt) / angle, 0, 1)
    Camera.CFrame = Camera.CFrame:Lerp(desired, step)
end

local function smartAutoFire(aimTarget)
    if not Settings.AutoFireEnabled then return end
    if not aimTarget then return end

    local now = tick()
    if now - lastFireTime < 0.1 then return end

    local screenPos, onScreen = Camera:WorldToViewportPoint(aimTarget.Position)
    if not onScreen then return end

    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    if (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude > 50 then return end

    lastFireTime = now
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
    task.wait(0.05)
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
end

local function startAimBot()
    if aimConnection then aimConnection:Disconnect() end
    aimConnection = RunService.RenderStepped:Connect(function(dt)
        if not Settings.AimBotEnabled then return end
        local target = getBestTarget(Settings.AimPart)
        if target then
            aimAt(target, dt)
            smartAutoFire(target)
        end
    end)
end

startAimBot()

task.spawn(function()
    while task.wait(0.05) do
        if Settings.AutoFireEnabled and Settings.SilentEnabled and not Settings.AimBotEnabled then
            local target = getBestTarget(Settings.SilentPart)
            if target then
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
                task.wait(0.03)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
            end
        end
    end
end)

-- ==================== HITBOX ====================
local function applyHitbox(part, expand)
    if not part or not part:IsA("BasePart") then return end

    if expand then
        if not OriginalHitboxes[part] then
            OriginalHitboxes[part] = {
                Size = part.Size,
                Transparency = part.Transparency,
                CanCollide = part.CanCollide,
                Massless = part.Massless,
            }
        end
        part.CanCollide = false
        part.Massless = true
        part.Size = OriginalHitboxes[part].Size * Settings.HitboxSize
        part.Transparency = Settings.HitboxTransparency
    else
        local orig = OriginalHitboxes[part]
        if orig then
            part.Size = orig.Size
            part.Transparency = orig.Transparency
            part.CanCollide = orig.CanCollide
            part.Massless = orig.Massless
            OriginalHitboxes[part] = nil
        end
    end
end

local function updateHitboxes()
    if not Settings.HitboxEnabled then return end
    local playerSet = getPlayerCharacterSet()

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local part = player.Character:FindFirstChild("Hitbox_Head") or player.Character:FindFirstChild("Head")
            if part then applyHitbox(part, true) end
        end
    end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and not playerSet[obj] and obj ~= LocalPlayer.Character then
            local part = obj:FindFirstChild("Hitbox_Head") or obj:FindFirstChild("Head")
            if part then applyHitbox(part, true) end
        end
    end
end

local function restoreAllHitboxes()
    for part, _ in pairs(OriginalHitboxes) do
        applyHitbox(part, false)
    end
    OriginalHitboxes = {}
end

task.spawn(function()
    while task.wait(0.5) do
        if Settings.HitboxEnabled then
            updateHitboxes()
        end
    end
end)

-- ==================== RESPAWN ====================
local InstantRespawnEnabled = false
local respawnConnection = nil
local lastRespawnTime = 0

local function setInstantRespawn(state)
    InstantRespawnEnabled = state
    if respawnConnection then
        respawnConnection:Disconnect()
        respawnConnection = nil
    end
    if state then
        respawnConnection = RunService.Heartbeat:Connect(function()
            local char = LocalPlayer.Character
            if not char then return end
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health <= 0 and (tick() - lastRespawnTime) > 0.3 then
                lastRespawnTime = tick()
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                task.wait(0.01)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
            end
        end)
    end
end

-- ==================== BHOP ====================
local BHopEnabled = false
local BHopTargetSpeed = 49
local BHopJumpPower = 0
local BHopJumping = false
local originalWalkSpeed = nil
local originalJumpPower = nil

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Space then
        BHopJumping = true
    end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.Space then
        BHopJumping = false
    end
end)

UserInputService.WindowFocusReleased:Connect(function()
    BHopJumping = false
end)

local bhopConnection = RunService.Heartbeat:Connect(function()
    if not BHopEnabled then return end

    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return end

    if not originalWalkSpeed then originalWalkSpeed = humanoid.WalkSpeed end
    if not originalJumpPower then originalJumpPower = humanoid.JumpPower end

    humanoid.WalkSpeed = BHopTargetSpeed

    if BHopJumpPower > 0 then
        humanoid.JumpPower = BHopJumpPower
        humanoid.UseJumpPower = true
    else
        humanoid.JumpPower = originalJumpPower
    end

    if BHopJumping and humanoid.FloorMaterial ~= Enum.Material.Air then
        humanoid.Jump = true
    end
end)

local function setBHop(state)
    BHopEnabled = state
    if not state then
        local char = LocalPlayer.Character
        if char then
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            if humanoid then
                if originalWalkSpeed then humanoid.WalkSpeed = originalWalkSpeed end
                if originalJumpPower then humanoid.JumpPower = originalJumpPower end
            end
        end
        originalWalkSpeed = nil
        originalJumpPower = nil
        BHopJumping = false
    end
end

-- ==================== MAGNET ====================
local MagnetEnabled = false
local MagnetTargetPlayers = true
local MagnetTargetBots = true
local MagnetConnection = nil
local SavedAnchors = {}

local function startMagnet()
    if MagnetConnection then MagnetConnection:Disconnect() end
    MagnetConnection = RunService.RenderStepped:Connect(function()
        if not MagnetEnabled then return end
        local myChar = LocalPlayer.Character
        if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return end

        local playerSet = getPlayerCharacterSet()
        local targetPoint = Camera.CFrame.Position + (Camera.CFrame.LookVector * 10)

        local function pullModel(model)
            if not model then return end
            local targetPart = model:FindFirstChild("Head") or model:FindFirstChild("Hitbox_Head")
            if not targetPart then return end
            local hum = model:FindFirstChildOfClass("Humanoid")
            if not hum or hum.Health <= 0 then return end
            if model == myChar then return end

            if not targetPart.Anchored then
                targetPart.Anchored = true
                SavedAnchors[targetPart] = true
            end
            targetPart.CFrame = CFrame.new(targetPoint, targetPoint + Camera.CFrame.LookVector)

            local root = model:FindFirstChild("HumanoidRootPart")
            if root then
                if not root.Anchored then
                    root.Anchored = true
                    SavedAnchors[root] = true
                end
                root.CFrame = targetPart.CFrame * CFrame.new(0, -1.5, 0)
            end
        end

        if MagnetTargetPlayers then
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    pullModel(player.Character)
                end
            end
        end

        if MagnetTargetBots then
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and not playerSet[obj] and obj ~= myChar then
                    pullModel(obj)
                end
            end
        end
    end)
end

local function stopMagnet()
    if MagnetConnection then MagnetConnection:Disconnect() end
    for part, _ in pairs(SavedAnchors) do
        if part and part.Parent then part.Anchored = false end
    end
    SavedAnchors = {}
end

-- ==================== KILL SOUND ====================
local KillSoundEnabled = false
local killSoundConnection = nil

local CUSTOM_KILL_ID = "rbxassetid://8679627751"
local CUSTOM_HEADSHOT_ID = "rbxassetid://8679627751"
local ORIGINAL_KILL_ID = "128825426756691"
local ORIGINAL_HEADSHOT_ID = "75228431293068"

local myKillSound = Instance.new("Sound")
pcall(function() myKillSound.SoundId = CUSTOM_KILL_ID end)
myKillSound.Volume = 2
myKillSound.Parent = SoundService

local myHeadshotSound = Instance.new("Sound")
pcall(function() myHeadshotSound.SoundId = CUSTOM_HEADSHOT_ID end)
myHeadshotSound.Volume = 2
myHeadshotSound.Parent = SoundService

local function handleNewSound(sound)
    if not sound:IsA("Sound") then return end
    local isKill = string.find(sound.SoundId, ORIGINAL_KILL_ID, 1, true)
    local isHeadshot = string.find(sound.SoundId, ORIGINAL_HEADSHOT_ID, 1, true)

    if isKill or isHeadshot then
        sound.Volume = 0
        sound.Playing = false
        if isKill then myKillSound:Play()
        elseif isHeadshot then myHeadshotSound:Play() end
        task.delay(1, function()
            if sound and sound.Parent then sound:Destroy() end
        end)
    end
end

local function setKillSound(state)
    KillSoundEnabled = state
    if killSoundConnection then
        killSoundConnection:Disconnect()
        killSoundConnection = nil
    end
    if state then
        killSoundConnection = game.DescendantAdded:Connect(function(obj)
            if obj:IsA("Sound") then
                task.spawn(function()
                    task.wait(0.01)
                    handleNewSound(obj)
                end)
            end
        end)
    end
end

-- ==================== UI (Rayfield Gen 2) ====================
local CombatTab = Window:CreateTab({ name = "COMBAT", icon = "rbxassetid://4483345998" })

CombatTab:CreateSection("General Settings")
CombatTab:CreateSlider({ name = "FOV Radius", range = {50, 600}, increment = 10, value = 200, callback = function(v) Settings.FOV = v end })
CombatTab:CreateSlider({ name = "Max Target Distance", range = {100, 5000}, increment = 100, value = 1000, callback = function(v) Settings.MaxTargetDistance = v end })
CombatTab:CreateToggle({ name = "Visible Check", value = true, callback = function(s) Settings.VisibleCheckEnabled = s end })
CombatTab:CreateToggle({ name = "Auto Fire", value = false, callback = function(s) Settings.AutoFireEnabled = s end })

CombatTab:CreateSection("AimBot Settings")
CombatTab:CreateToggle({ name = "Enable AimBot", value = false, callback = function(s) Settings.AimBotEnabled = s end })
CombatTab:CreateSlider({ name = "Smoothness", range = {0, 20}, increment = 1, value = 1, callback = function(v) Settings.AimSmoothness = v end })
CombatTab:CreateDropdown({ name = "Target Part", options = {"Head", "HumanoidRootPart", "UpperTorso"}, currentOption = {"Head"}, callback = function(o) Settings.AimPart = o[1] end })

CombatTab:CreateSection("Silent Aim Settings")
CombatTab:CreateToggle({ name = "Enable Silent Aim", value = false, callback = function(s) Settings.SilentEnabled = s end })
CombatTab:CreateDropdown({ name = "Silent Target Part", options = {"Hitbox_Head", "Head", "HumanoidRootPart"}, currentOption = {"Hitbox_Head"}, callback = function(o) Settings.SilentPart = o[1] end })

CombatTab:CreateSection("Rapid Fire Settings")
CombatTab:CreateToggle({ name = "Rapid Fire", value = false, callback = function(s) Settings.RapidFireConstantsEnabled = s; setRapidFireConstants(s) end })
CombatTab:CreateToggle({ name = "Multi-Bullet Spam", value = false, callback = function(s) Settings.RapidFireSpamEnabled = s end })
CombatTab:CreateToggle({ name = "Ultra Animations", value = false, callback = function(s) Settings.UltraAnimations = s end })
CombatTab:CreateSlider({ name = "Bullets Per Shot", range = {1, 50}, increment = 1, value = 10, callback = function(v) Settings.BulletsPerShot = v end })

CombatTab:CreateSection("Magic Bullet [BETA]")
CombatTab:CreateToggle({ name = "Enable Magic Bullet [BETA]", value = false, callback = function(s) toggleMagicBullet(s) end })

local ESPTab = Window:CreateTab({ name = "ESP", icon = "rbxassetid://3947051614" })
ESPTab:CreateSection("ESP Settings")

ESPTab:CreateToggle({ name = "Enable ESP", value = false, callback = function(s)
    Settings.ESPEnabled = s
    if not s then clearAllESP() end
end })

ESPTab:CreateToggle({ name = "Boxes", value = false, callback = function(s) Settings.ESPBoxes = s end })
ESPTab:CreateToggle({ name = "Tracers", value = false, callback = function(s) Settings.ESPTracers = s end })
ESPTab:CreateToggle({ name = "Names", value = false, callback = function(s) Settings.ESPNames = s end })
ESPTab:CreateToggle({ name = "Distance", value = false, callback = function(s) Settings.ESPDistance = s end })
ESPTab:CreateToggle({ name = "Health Bar", value = false, callback = function(s) Settings.ESPHealth = s end })
ESPTab:CreateToggle({ name = "Skeleton", value = false, callback = function(s) Settings.ESPSkeleton = s end })

ESPTab:CreateDropdown({ name = "Tracer Origin", options = {"Bottom", "Mouse", "Center"}, currentOption = {"Bottom"}, callback = function(o) Settings.ESPTracerOrigin = o[1] end })
ESPTab:CreateSlider({ name = "Max ESP Distance", range = {100, 5000}, increment = 100, value = 1000, callback = function(v) Settings.ESPMaxDistance = v end })
ESPTab:CreateSlider({ name = "Text Size", range = {10, 24}, increment = 1, value = 14, callback = function(v) Settings.ESPTextSize = v end })

ESPTab:CreateColorPicker({ name = "ESP Color", color = Color3.fromRGB(255, 0, 0), callback = function(c)
    Settings.ESPColor = c
    for model, entry in pairs(ESPObjects) do
        if entry.highlight and entry.highlight.Parent then
            entry.highlight.FillColor = c
            entry.highlight.OutlineColor = c
        end
    end
end })

local VisualTab = Window:CreateTab({ name = "VISUAL", icon = "rbxassetid://4483345998" })

VisualTab:CreateSection("Night Mode Settings")
VisualTab:CreateToggle({ name = "Enable Night Mode", value = false, callback = function(s) Settings.NightModeEnabled = s; updateNightMode(s) end })
VisualTab:CreateSlider({ name = "Night Intensity (Brightness)", range = {-1.0, 0.0}, increment = 0.05, value = -0.2, callback = function(v) Settings.NightIntensity = v; nightModeCC.Brightness = v end })
VisualTab:CreateSlider({ name = "Night Saturation", range = {-1.0, 1.0}, increment = 0.05, value = -0.3, callback = function(v) Settings.NightSaturation = v; nightModeCC.Saturation = v end })
VisualTab:CreateColorPicker({ name = "Night Tint Color", color = Color3.fromRGB(100, 120, 180), callback = function(c) Settings.NightTint = c; nightModeCC.TintColor = c end })

VisualTab:CreateSection("NEW YEAR MODE")
VisualTab:CreateToggle({ name = "Enable New Year Mode", value = false, callback = function(s) toggleNewYearMode(s) end })

VisualTab:CreateSection("Fog Changer")
VisualTab:CreateSlider({ name = "Fog Distance (End)", range = {100, 5000}, increment = 100, value = 1000, callback = function(v) Settings.FogEnd = v; setFog() end })
VisualTab:CreateColorPicker({ name = "Fog Color", color = Color3.fromRGB(192, 192, 192), callback = function(c) Settings.FogColor = c; setFog() end })

local MiscTab = Window:CreateTab({ name = "MISC", icon = "rbxassetid://4483345998" })

MiscTab:CreateSection("BunnyHop")
MiscTab:CreateToggle({ name = "Enable BunnyHop", value = false, callback = function(state) setBHop(state) end })
MiscTab:CreateSlider({ name = "Max Speed", range = {10, 100}, increment = 1, value = 49, callback = function(v) BHopTargetSpeed = v end })
MiscTab:CreateSlider({ name = "Jump Power (0 = Normal)", range = {0, 200}, increment = 5, value = 0, callback = function(v) BHopJumpPower = v end })

MiscTab:CreateSection("Magnet (Hard Lock)")
MiscTab:CreateToggle({ name = "Enable Magnet", value = false, callback = function(s) MagnetEnabled = s; if s then startMagnet() else stopMagnet() end end })
MiscTab:CreateToggle({ name = "Target Players", value = true, callback = function(s) MagnetTargetPlayers = s end })
MiscTab:CreateToggle({ name = "Target Bots", value = true, callback = function(s) MagnetTargetBots = s end })

MiscTab:CreateSection("Hitbox Expander")
MiscTab:CreateToggle({ name = "Enable Hitbox Expander", value = false, callback = function(s) Settings.HitboxEnabled = s; if not s then restoreAllHitboxes() end end })
MiscTab:CreateSlider({ name = "Head Size", range = {5.0, 30.0}, increment = 1.0, value = 10.0, callback = function(v) Settings.HitboxSize = v end })
MiscTab:CreateSlider({ name = "Transparency", range = {0.0, 1.0}, increment = 0.1, value = 0.7, callback = function(v) Settings.HitboxTransparency = v end })

MiscTab:CreateSection("Respawn")
MiscTab:CreateToggle({ name = "Instant Respawn", value = false, callback = function(s) setInstantRespawn(s) end })

MiscTab:CreateSection("Kill Sound")
MiscTab:CreateToggle({ name = "Enable Kill Sound", value = false, callback = function(s) setKillSound(s) end })

local SettingsTab = Window:CreateTab({ name = "SETTINGS", icon = "rbxassetid://6031094667" })
SettingsTab:CreateSection("Actions")

SettingsTab:CreateButton({ name = "UNLOAD SCRIPT", callback = function()
    Settings.AimBotEnabled = false
    Settings.ESPEnabled = false
    Settings.SilentEnabled = false
    Settings.AutoFireEnabled = false
    Settings.RapidFireConstantsEnabled = false
    Settings.RapidFireSpamEnabled = false
    Settings.UltraAnimations = false
    Settings.HitboxEnabled = false
    Settings.NightModeEnabled = false
    BHopEnabled = false
    InstantRespawnEnabled = false
    KillSoundEnabled = false
    MagnetEnabled = false
    Settings.NewYearModeEnabled = false
    Settings.MagicBulletEnabled = false

    if setRapidFireConstants then setRapidFireConstants(false) end
    if clearAllESP then clearAllESP() end
    if restoreAllHitboxes then restoreAllHitboxes() end
    if setInstantRespawn then setInstantRespawn(false) end
    if setKillSound then setKillSound(false) end
    if stopMagnet then stopMagnet() end
    if updateNightMode then updateNightMode(false) end
    if toggleNewYearMode then toggleNewYearMode(false) end
    if toggleMagicBullet then toggleMagicBullet(false) end
    if setBHop then setBHop(false) end

    if nightModeCC then pcall(function() nightModeCC:Destroy() end) end
    if sunRays then pcall(function() sunRays:Destroy() end) end
    if rainSound then pcall(function() rainSound:Destroy() end) end
    if myKillSound then pcall(function() myKillSound:Destroy() end) end
    if myHeadshotSound then pcall(function() myHeadshotSound:Destroy() end) end

    if aimConnection then pcall(function() aimConnection:Disconnect() end) end
    if bhopConnection then pcall(function() bhopConnection:Disconnect() end) end
    if fovCircle then pcall(function() fovCircle:Remove() end) end

    if LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum and originalJumpPower then hum.JumpPower = originalJumpPower end
    end

    pcall(function()
        Window:Unload()
    end)
end })

Window:Notify({
    title = "SLAUGHTER 2.0",
    content = "Successfully loaded",
    duration = 5
})

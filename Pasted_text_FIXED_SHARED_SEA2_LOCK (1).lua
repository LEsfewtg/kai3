repeat task.wait() until game:IsLoaded()
repeat task.wait() until game:GetService("Players").LocalPlayer

getgenv().Config = getgenv().Config or {}

local _C = getgenv().Config

_C.Team = "Pirates"

_C.Items = {
    ["OneClickFully"]      = true,
    Saber                  = true,
}

_C.Settings = {
    FpsBoost              = true,
    HideMap               = false,
    StripMap              = true,
    NoClip                = true,
    TpBypass              = true,
    TpBypassDistance      = 1200,
    TweenSpeed            = 250,
    WaitToGetDarkFragment = false,
}

_C.Configuration = {
    HopWhenIdle = true,
    GetSoulGuitar = true,
}

_C.Items.SoulGuitar = _C.Items.SoulGuitar ~= nil and _C.Items.SoulGuitar or _C.Configuration.GetSoulGuitar

_G.Config = _C

local Config = getgenv().Config

if Config.Settings.FpsBoost ~= false then
    task.spawn(function()
        local Lighting = game:GetService("Lighting")
        local Terrain  = workspace:FindFirstChildOfClass("Terrain")
        local plastic  = Enum.Material.Plastic

        pcall(function()
            workspace.ClientAnimatorThrottling = Enum.ClientAnimatorThrottlingMode.Enabled
            workspace.InterpolationThrottling  = Enum.InterpolationThrottlingMode.Enabled
            workspace.LevelOfDetail            = Enum.ModelLevelOfDetail.Disabled
        end)

        pcall(function()
            settings():GetService("RenderSettings").EagerBulkExecution = false
        end)
        pcall(function()
            workspace:SetPhysicsThrottleEnabled(true)
        end)
        pcall(function()
            settings().Rendering.QualityLevel = "Level01"
        end)
        pcall(function()
            settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level04
        end)

        pcall(function()
            Lighting.GlobalShadows            = false
            Lighting.FogEnd                   = 9e9
            Lighting.Brightness               = 0
            Lighting.EnvironmentDiffuseScale  = 0
            Lighting.EnvironmentSpecularScale = 0
            Lighting.ShadowSoftness           = 0
        end)

        if Terrain then
            pcall(function()
                Terrain.WaterWaveSize     = 0
                Terrain.WaterWaveSpeed    = 0
                Terrain.WaterReflectance  = 0
                Terrain.WaterTransparency = 0
            end)
        end

        if sethiddenproperty then
            pcall(function()
                sethiddenproperty(Terrain, "Decoration", false)
            end)
            pcall(function()
                sethiddenproperty(Lighting, "Technology", 2)
            end)
        end

        if setfflag then
            pcall(function() setfflag("DebugGraphicsDisableDirect3D11", "false") end)
            pcall(function() setfflag("TextureCompositorActiveJobs", "0") end)
            pcall(function() setfflag("DebugSkyGray", "true") end)
            pcall(function() setfflag("RenderLocalLightUpdatesMax", "1") end)
            pcall(function() setfflag("RenderLocalLightUpdatesMin", "1") end)
            pcall(function() setfflag("TextureQualityOverrideEnabled", "true") end)
            pcall(function() setfflag("TextureQualityOverride", "0") end)
            pcall(function() setfflag("RenderGrassHeightScaler", "0") end)
            pcall(function() setfflag("RenderGrassDetailStrands", "0") end)
            pcall(function() setfflag("FIntRenderShadowIntensity", "0") end)
        end

        local function stripEffects(root)
            for _, e in ipairs(root:GetChildren()) do
                if e:IsA("BlurEffect")
                or e:IsA("SunRaysEffect")
                or e:IsA("ColorCorrectionEffect")
                or e:IsA("BloomEffect")
                or e:IsA("DepthOfFieldEffect") then
                    e.Enabled = false
                elseif e:IsA("Sky") then
                    e.CelestialBodiesShown = false
                    e.StarCount = 0
                elseif e:IsA("Atmosphere") then
                    e.Density = 0
                    e.Haze = 0
                    e.Glare = 0
                elseif e:IsA("Clouds") then
                    e.Cover = 0
                    e.Density = 0
                end
            end
        end

        pcall(function()
            stripEffects(Lighting)
        end)

        pcall(function()
            local clouds = Terrain and Terrain:FindFirstChildOfClass("Clouds")
            if clouds then
                clouds.Cover = 0
                clouds.Density = 0
            end
        end)

        local stripMap = Config.Settings.StripMap ~= false

        local function optimize(v)
            if v:IsA("ParticleEmitter")
            or v:IsA("Trail")
            or v:IsA("Beam")
            or v:IsA("Smoke")
            or v:IsA("Sparkles")
            or v:IsA("Fire")
            or v:IsA("PointLight")
            or v:IsA("SpotLight")
            or v:IsA("SurfaceLight") then
                v.Enabled = false
            elseif v:IsA("Decal") or v:IsA("Texture") then
                v.Transparency = 1
            elseif v:IsA("Sound") then
                v.Volume  = 0
                v:Stop()
            elseif v:IsA("BasePart") then
                if v.Material ~= plastic then
                    v.Material = plastic
                end
                v.Reflectance = 0
                v.CastShadow  = false
                if stripMap and v:IsA("MeshPart") and v.TextureID ~= "" then
                    v.TextureID = ""
                end
            elseif v:IsA("SpecialMesh") then
                v.TextureId = ""
            elseif v:IsA("Shirt") then
                v.ShirtTemplate = ""
            elseif v:IsA("Pants") then
                v.PantsTemplate = ""
            elseif v:IsA("ShirtGraphic") then
                v.Graphic = ""
            elseif v:IsA("Explosion") then
                v.BlastPressure = 1
                v.BlastRadius   = 1
            end
        end

        local processed = 0

        for _, v in ipairs(workspace:GetDescendants()) do
            pcall(optimize, v)
            processed = processed + 1
            if processed % 600 == 0 then
                task.wait()
            end
        end

        local queue    = {}
        local flushing = false

        local function flush()
            if flushing then
                return
            end

            flushing = true

            task.spawn(function()
                while #queue > 0 do
                    local batch = queue
                    queue = {}
                    for i = 1, #batch do
                        pcall(optimize, batch[i])
                        if i % 250 == 0 then
                            task.wait()
                        end
                    end
                    task.wait(0.6)
                end
                flushing = false
            end)
        end

        workspace.DescendantAdded:Connect(function(v)
            if #queue < 4000 then
                queue[#queue + 1] = v
                flush()
            end
        end)

        Lighting.DescendantAdded:Connect(function(v)
            pcall(function()
                if v:IsA("BlurEffect")
                or v:IsA("SunRaysEffect")
                or v:IsA("ColorCorrectionEffect")
                or v:IsA("BloomEffect")
                or v:IsA("DepthOfFieldEffect") then
                    v.Enabled = false
                elseif v:IsA("Sky") then
                    v.CelestialBodiesShown = false
                    v.StarCount = 0
                elseif v:IsA("Atmosphere") then
                    v.Density = 0
                    v.Haze = 0
                    v.Glare = 0
                elseif v:IsA("Clouds") then
                    v.Cover = 0
                    v.Density = 0
                end
            end)
        end)

        if Config.Settings.HideMap == true then
            task.spawn(function()
                local targets = {}
                local map     = workspace:FindFirstChild("Map")

                if map then
                    targets[#targets + 1] = map
                end

                for _, name in ipairs({ "Island", "Islands", "MapFolder", "Buildings", "Trees", "Grass" }) do
                    local f = workspace:FindFirstChild(name)
                    if f then
                        targets[#targets + 1] = f
                    end
                end

                local function hidePart(d)
                    if d:IsA("BasePart") then
                        d.LocalTransparencyModifier = 1
                        d.CastShadow                = false
                    elseif d:IsA("Decal") or d:IsA("Texture") then
                        d.Transparency = 1
                    end
                end

                local hideQueue = {}
                local hideBusy  = false

                local function hideFlush()
                    if hideBusy then
                        return
                    end

                    hideBusy = true

                    task.spawn(function()
                        while #hideQueue > 0 do
                            local batch = hideQueue
                            hideQueue   = {}
                            for i = 1, #batch do
                                pcall(hidePart, batch[i])
                                if i % 250 == 0 then
                                    task.wait()
                                end
                            end
                            task.wait(0.6)
                        end
                        hideBusy = false
                    end)
                end

                for _, c in ipairs(targets) do
                    pcall(function()
                        local n = 0
                        for _, d in ipairs(c:GetDescendants()) do
                            pcall(hidePart, d)
                            n = n + 1
                            if n % 600 == 0 then
                                task.wait()
                            end
                        end
                        c.DescendantAdded:Connect(function(d)
                            if #hideQueue < 3000 then
                                hideQueue[#hideQueue + 1] = d
                                hideFlush()
                            end
                        end)
                    end)
                end
            end)
        end

        if Config.Settings.WhiteScreen == true then
            pcall(function()
                game:GetService("RunService"):Set3dRenderingEnabled(false)
            end)
        end
    end)
end

local SVC = {
    Players           = game:GetService("Players"),
    HttpService       = game:GetService("HttpService"),
    ReplicatedStorage = game:GetService("ReplicatedStorage"),
    Lighting          = game:GetService("Lighting"),
    TweenService      = game:GetService("TweenService"),
    RunService        = game:GetService("RunService"),
    VirtualUser       = game:GetService("VirtualUser"),
    CollectionService = game:GetService("CollectionService"),
    GuiService        = game:GetService("GuiService"),
    TeleportService   = game:GetService("TeleportService"),
    StarterGui        = game:GetService("StarterGui"),
    CoreGui           = game:GetService("CoreGui"),
}
SVC.LocalPlayer = SVC.Players.LocalPlayer
LocalPlayer = SVC.LocalPlayer
Players           = SVC.Players
HttpService       = SVC.HttpService
ReplicatedStorage = SVC.ReplicatedStorage
Lighting          = SVC.Lighting
TweenService      = SVC.TweenService
RunService        = SVC.RunService
VirtualUser       = SVC.VirtualUser
CollectionService = SVC.CollectionService
GuiService        = SVC.GuiService
TeleportService   = SVC.TeleportService
StarterGui        = SVC.StarterGui
CoreGui           = SVC.CoreGui

local _CfgModule    = nil
local _SvcModule    = nil
local _KeysModule   = nil
local _ItemIdModule = nil
local _InvReady     = false

task.spawn(function()
    while not _InvReady do
        local okCfg, cfg = pcall(function()
            return require(ReplicatedStorage:WaitForChild("ItemConfig"))
        end)

        local okSvc, svc = pcall(function()
            return require(ReplicatedStorage:WaitForChild("ItemReplicationService"))
        end)

        local okKeys, keys = pcall(function()
            return require(ReplicatedStorage.ItemReplicationService:WaitForChild("KEYS"))
        end)

        local okItemId, itemId = pcall(function()
            return require(ReplicatedStorage:WaitForChild("Economy"):WaitForChild("ItemId"))
        end)

        if okCfg and okSvc and okKeys and okItemId
        and cfg and svc and keys and itemId then
            _CfgModule    = cfg
            _SvcModule    = svc
            _KeysModule   = keys
            _ItemIdModule = itemId

            repeat
                task.wait(0.2)
            until svc.IsInitialized == true

            _InvReady = true
            break
        end

        task.wait(0.5)
    end
end)

local function ApplyHighlight(character)
    local existing = character:FindFirstChild("_No1Hl")

    if existing then
        existing:Destroy()
    end

    local hl = Instance.new("Highlight")
    hl.Name                = "_No1Hl"
    hl.Adornee             = character
    hl.Parent              = character
    hl.FillColor           = Color3.fromRGB(180, 180, 180)
    hl.FillTransparency    = 0.25
    hl.OutlineColor        = Color3.fromRGB(255, 255, 255)
    hl.OutlineTransparency = 0
end

if LocalPlayer.Character then
    ApplyHighlight(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(ApplyHighlight)

local Interface = { Instances = {} }

local function CreateUI()
    local parentGui = LocalPlayer:WaitForChild("PlayerGui")

    local gui = Instance.new("ScreenGui")
    gui.Name           = "GUI"
    gui.Parent         = parentGui
    gui.ResetOnSpawn   = false
    gui.IgnoreGuiInset = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local blueA = Color3.fromRGB(64, 196, 255)
    local blueB = Color3.fromRGB(0, 122, 255)

    local function gradient(parent, rot)
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, blueA),
            ColorSequenceKeypoint.new(1, blueB),
        })
        g.Rotation = rot or 0
        g.Parent   = parent
        return g
    end

    local frame = Instance.new("Frame")
    frame.Name                   = "Main"
    frame.AnchorPoint            = Vector2.new(0.5, 0)
    frame.Position               = UDim2.new(0.5, 0, 0.02, 0)
    frame.Size                   = UDim2.new(0, 520, 0, 126)
    frame.BackgroundColor3       = Color3.fromRGB(20, 20, 20)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel        = 0
    frame.Parent                 = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent       = frame

    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color           = Color3.fromRGB(255, 255, 255)
    stroke.LineJoinMode    = Enum.LineJoinMode.Round
    stroke.Thickness       = 1.5
    stroke.Parent          = frame
    gradient(stroke, 45)

    local title = Instance.new("TextLabel")
    title.Name                   = "Title"
    title.BackgroundTransparency = 1
    title.Position               = UDim2.new(0, 0, 0, 8)
    title.Size                   = UDim2.new(1, 0, 0, 34)
    title.Font                   = Enum.Font.Highway
    title.Text                   = "Kaitun GodMax"
    title.TextSize               = 26
    title.TextColor3             = Color3.fromRGB(255, 255, 255)
    title.TextStrokeTransparency = 1
    title.TextXAlignment         = Enum.TextXAlignment.Center
    title.Parent                 = frame
    gradient(title, 0)

    local divider = Instance.new("Frame")
    divider.Position               = UDim2.new(0.05, 0, 0, 44)
    divider.Size                   = UDim2.new(0.9, 0, 0, 1)
    divider.BackgroundColor3       = Color3.fromRGB(255, 255, 255)
    divider.BackgroundTransparency = 0.6
    divider.BorderSizePixel        = 0
    divider.Parent                 = frame
    gradient(divider, 0)

    local function Row(text, y, size, alpha)
        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1
        lbl.Position               = UDim2.new(0.05, 0, 0, y)
        lbl.Size                   = UDim2.new(0.9, 0, 0, 26)
        lbl.Font                   = Enum.Font.Ubuntu
        lbl.Text                   = text
        lbl.TextSize               = size
        lbl.TextColor3             = Color3.fromRGB(255, 255, 255)
        lbl.TextTransparency       = alpha or 0
        lbl.TextStrokeTransparency = 1
        lbl.TextXAlignment         = Enum.TextXAlignment.Left
        lbl.TextYAlignment         = Enum.TextYAlignment.Center
        lbl.TextTruncate           = Enum.TextTruncate.AtEnd
        lbl.RichText               = true
        lbl.Parent                 = frame
        return lbl
    end

    Interface.Instances.Task1 = Row("Status : ...", 52, 20, 0)
    Interface.Instances.Task2 = Row("Sub Task : ...", 82, 19, 0.15)

    local function Float(yOff, grad, size)
        local lbl = Instance.new("TextLabel")
        lbl.AnchorPoint            = Vector2.new(0.5, 0)
        lbl.Position               = UDim2.new(0.5, 0, 0.02, yOff)
        lbl.Size                   = UDim2.new(0, 520, 0, 22)
        lbl.BackgroundTransparency = 1
        lbl.Font                   = Enum.Font.GothamBold
        lbl.TextSize               = size or 16
        lbl.Text                   = ""
        lbl.TextColor3             = Color3.fromRGB(255, 255, 255)
        lbl.TextStrokeTransparency = 0.4
        lbl.RichText               = true
        lbl.Parent                 = gui

        if grad then
            gradient(lbl, 0)
        end

        return lbl
    end

    Interface.Instances.Melees     = Float(134, true, 16)
    Interface.Instances.Currencies = Float(158, false, 16)
    Interface.Instances.LiveTime   = Float(182, true, 15)
end

CreateUI()

local function SetText(name, text)
    pcall(function()
        local label = Interface.Instances[name]
        if label and label.Text ~= text then
            label.Text = text
        end
    end)
end

local StartTime      = os.time()
local OldSessionTime = 0

local function DispTime(time, detailed)
    time = tonumber(time)

    if not time then
        return "[err]"
    end

    local days    = math.floor(time / 86400)
    local hours   = math.floor(time % 86400 / 3600)
    local minutes = math.floor(time % 3600 / 60)
    local seconds = math.floor(time % 60)

    if detailed then
        return days .. "d " .. hours .. "h " .. minutes .. "m " .. seconds .. "s"
    end

    return days .. "d " .. hours .. "h"
end

local function ConvertTo(Type, v)
    return Type.new(v.X, v.Y, v.Z)
end

local function CaculateDistance(origin, destination)
    if not origin then
        return 0
    end

    destination = destination
        or (LocalPlayer.Character
            and LocalPlayer.Character.HumanoidRootPart
            and LocalPlayer.Character.HumanoidRootPart.CFrame)

    if not destination then
        return 0
    end

    return (ConvertTo(Vector3, origin) - ConvertTo(Vector3, destination)).Magnitude
end

local function Split(str, sep)
    sep = sep or "%s"
    local t = {}

    for s in string.gmatch(str, "([^" .. sep .. "]+)") do
        table.insert(t, s)
    end

    return t
end

local function FruitIdToName(id)
    local parsed = string.match(id, "(((%u)%-?)([^-.]+))$")
    return (parsed or id) .. " Fruit"
end

local function FruitNameToId(name)
    local id = Split(name)[1]
    return id .. "-" .. id
end

local function GetMonAsSortedRange()
    local result = {}

    for _, mon in ipairs(workspace.Enemies:GetChildren()) do
        if mon:FindFirstChild("Humanoid")
        and mon:FindFirstChild("HumanoidRootPart")
        and mon.Humanoid.Health > 0 then
            table.insert(result, mon)
        end
    end

    for _, mon in ipairs(ReplicatedStorage:GetChildren()) do
        if mon:FindFirstChild("Humanoid")
        and mon:FindFirstChild("HumanoidRootPart")
        and mon.Humanoid.Health > 0 then
            table.insert(result, mon)
        end
    end

    table.sort(result, function(a, b)
        return CaculateDistance(a.HumanoidRootPart.CFrame) < CaculateDistance(b.HumanoidRootPart.CFrame)
    end)

    return result
end

local placeId  = game.PlaceId
local Sea      = nil
local SeaIndex = nil

if placeId == 2753915549 or placeId == 85211729168715 then
    Sea      = "Main"
    SeaIndex = 1
elseif placeId == 4442272183 or placeId == 79091703265657 then
    Sea      = "Dressrosa"
    SeaIndex = 2
elseif placeId == 7449423635 or placeId == 100117331123089 then
    Sea      = "Zou"
    SeaIndex = 3
else
    Sea      = "Main"
    SeaIndex = 1
end

local SeaIndexes = { "Main", "Dressrosa", "Zou" }

local Storage     = { WRITE_DELAY = 8, Data = {} }
local StoragePath = ".storage_u_" .. tostring(LocalPlayer)

function Storage:Set(key, value)
    self.Data[key] = value
end

function Storage:Get(key)
    return self.Data[key]
end

function Storage:Save()
    pcall(writefile, StoragePath, HttpService:JSONEncode(self.Data))
end

if not isfile(StoragePath) then
    writefile(StoragePath, "{}")
end

pcall(function()
    Storage.Data = HttpService:JSONDecode(readfile(StoragePath) or "{}")
end)

local Sea2PurposeKey = "Sea2Purpose"
local Sea2PurposeTTL = 7200

local Sea2PurposeOwners = {
    Melee = true,
    GodhumanMaterial = true,
    SoulGuitar = true,
}

local function NormalizeSea2Purpose(raw)
    if type(raw) ~= "table" then
        return nil
    end

    local owner = tostring(raw.Owner or "")
    local expiresAt = tonumber(raw.ExpiresAt) or 0

    if not Sea2PurposeOwners[owner]
    or (expiresAt > 0 and os.time() >= expiresAt) then
        return nil
    end

    local now = os.time()

    return {
        Owner = owner,
        Reason = tostring(raw.Reason or ""),
        Goal = tostring(raw.Goal or ""),
        CreatedAt = tonumber(raw.CreatedAt) or now,
        UpdatedAt = tonumber(raw.UpdatedAt) or now,
        ExpiresAt = expiresAt > 0 and expiresAt or (now + Sea2PurposeTTL),
    }
end

local function GetSea2Purpose()
    local purpose = NormalizeSea2Purpose(Storage:Get(Sea2PurposeKey))

    if not purpose then
        Storage:Set(Sea2PurposeKey, nil)
        getgenv().KaitunSea2Purpose = nil
        return nil
    end

    Storage:Set(Sea2PurposeKey, purpose)
    getgenv().KaitunSea2Purpose = purpose

    return purpose
end

local function ClaimSea2Purpose(owner, reason, goal)
    owner = tostring(owner or "")

    if not Sea2PurposeOwners[owner] then
        return false, GetSea2Purpose()
    end

    local current = GetSea2Purpose()

    if current and current.Owner ~= owner then
        return false, current
    end

    local now = os.time()
    local purpose = {
        Owner = owner,
        Reason = tostring(reason or (current and current.Reason) or ""),
        Goal = tostring(goal or (current and current.Goal) or ""),
        CreatedAt = current and current.CreatedAt or now,
        UpdatedAt = now,
        ExpiresAt = now + Sea2PurposeTTL,
    }

    local changed = not current
        or current.Reason ~= purpose.Reason
        or current.Goal ~= purpose.Goal

    Storage:Set(Sea2PurposeKey, purpose)
    getgenv().KaitunSea2Purpose = purpose

    if changed then
        Storage:Save()
    end

    return true, purpose
end

local function ReleaseSea2Purpose(owner)
    local current = GetSea2Purpose()

    if not current then
        return true
    end

    if owner and current.Owner ~= tostring(owner) then
        return false, current
    end

    Storage:Set(Sea2PurposeKey, nil)
    getgenv().KaitunSea2Purpose = nil
    Storage:Save()

    return true
end

local function IsSea2PurposeActive(owner)
    if SeaIndex ~= 2 then
        return false
    end

    local purpose = GetSea2Purpose()

    if not purpose then
        return false
    end

    return owner == nil or purpose.Owner == tostring(owner)
end

local Sea2MeleeMissionKey = "Sea2MeleeMission"
local Sea2MeleeMissionTTL = 3600

local Sea2MeleeTargets = {
    ["Death Step"] = true,
    ["Sharkman Karate"] = true,
}

local function ClearSea2MeleeMission()
    Storage:Set(Sea2MeleeMissionKey, nil)
    getgenv().KaitunSea2MeleeMission = nil
    ReleaseSea2Purpose("Melee")
    Storage:Save()
end

local function GetSea2MeleeMission()
    local mission = Storage:Get(Sea2MeleeMissionKey)

    if type(mission) ~= "table" then
        return nil
    end

    local goalName = tostring(mission.GoalName or "")
    local expiresAt = tonumber(mission.ExpiresAt) or 0

    if not Sea2MeleeTargets[goalName]
    or (expiresAt > 0 and os.time() >= expiresAt) then
        ClearSea2MeleeMission()
        return nil
    end

    local purpose = GetSea2Purpose()

    if purpose and purpose.Owner ~= "Melee" then
        Storage:Set(Sea2MeleeMissionKey, nil)
        getgenv().KaitunSea2MeleeMission = nil
        return nil
    end

    local claimed = ClaimSea2Purpose(
        "Melee",
        "Sea 2 melee unlock/buy",
        goalName
    )

    if not claimed then
        return nil
    end

    mission.GoalName = goalName
    mission.ReturnSea = 3
    mission.ExpiresAt = expiresAt > 0 and expiresAt or (os.time() + Sea2MeleeMissionTTL)

    Storage:Set(Sea2MeleeMissionKey, mission)
    getgenv().KaitunSea2MeleeMission = mission

    return mission
end

local function BeginSea2MeleeMission(goalName)
    goalName = tostring(goalName or "")

    if not Sea2MeleeTargets[goalName] then
        return nil
    end

    local claimed = ClaimSea2Purpose(
        "Melee",
        "Sea 2 melee unlock/buy",
        goalName
    )

    if not claimed then
        return nil
    end

    local mission = {
        GoalName = goalName,
        ReturnSea = 3,
        CreatedAt = os.time(),
        UpdatedAt = os.time(),
        ExpiresAt = os.time() + Sea2MeleeMissionTTL,
    }

    Storage:Set(Sea2MeleeMissionKey, mission)
    getgenv().KaitunSea2MeleeMission = mission
    Storage:Save()

    return mission
end

local function IsSea2MeleeMissionActive()
    return SeaIndex == 2 and GetSea2MeleeMission() ~= nil
end

task.spawn(function()
    while task.wait(Storage.WRITE_DELAY) do
        Storage:Save()
    end
end)

TeleportCoordinator = {
    Mode = "Idle",
}

local function SetTeleportMode(mode)
    TeleportCoordinator.Mode = tostring(mode or "Idle")
    getgenv().KaitunTeleportMode = TeleportCoordinator.Mode
end

local function IsTeleportMode(mode)
    return TeleportCoordinator.Mode == mode
end

SetTeleportMode("Idle")

HopToken = (tonumber(getgenv().KaitunHopToken) or 0) + 1
getgenv().KaitunHopToken = HopToken

RejoinData = {
    PlaceId = game.PlaceId,
    JobId = game.JobId,
    Token = (tonumber(getgenv().KaitunRejoinToken) or 0) + 1,
    Active = false,
    RetryDelay = 1.25,
}

getgenv().KaitunRejoinToken = RejoinData.Token

local function ServerTeleport(jobId)
    local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")

    if not browser then
        return false
    end

    local ok = pcall(function()
        browser:InvokeServer("teleport", tostring(jobId or ""))
    end)

    return ok
end

local function NotifyRejoin(reason)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "Auto Rejoin",
            Text = tostring(reason or "Disconnected") .. " | Rejoining...",
            Duration = 4,
        })
    end)
end

local function BeginKickRejoin(reason)
    if RejoinData.Active then
        return
    end

    if IsTeleportMode("Hopping") then
        getgenv().KaitunHopToken = (tonumber(getgenv().KaitunHopToken) or 0) + 1
    end

    SetTeleportMode("Rejoining")
    RejoinData.Active = true

    reason = tostring(reason or "Disconnected")

    warn("[Auto Rejoin] " .. reason)
    NotifyRejoin(reason)

    SetText("Task1", "Status : Auto Rejoin")
    SetText("Task2", "Sub Task : " .. reason)

    task.spawn(function()
        local attempt = 0

        while RejoinData.Active
        and getgenv().KaitunRejoinToken == RejoinData.Token
        and IsTeleportMode("Rejoining") do
            attempt = attempt + 1

            SetText(
                "Task2",
                "Sub Task : Rejoining server... attempt " .. tostring(attempt)
            )

            local browserInvoked = ServerTeleport(RejoinData.JobId)

            if not browserInvoked or attempt % 2 == 0 then
                pcall(function()
                    TeleportService:TeleportToPlaceInstance(
                        RejoinData.PlaceId,
                        RejoinData.JobId,
                        LocalPlayer
                    )
                end)
            end

            task.wait(RejoinData.RetryDelay)
        end
    end)
end

local function IsKickOrDisconnectMessage(message)
    local raw = tostring(message or "")
    local lower = string.lower(raw)

    local disconnectType = false

    pcall(function()
        disconnectType = GuiService:GetErrorType()
            == Enum.ConnectionError.DisconnectErrors
    end)

    return disconnectType
        or string.find(lower, "security kick", 1, true) ~= nil
        or string.find(lower, "disconnected", 1, true) ~= nil
        or string.find(lower, "disconnect", 1, true) ~= nil
        or string.find(lower, "error code: 267", 1, true) ~= nil
        or string.find(lower, "error code 267", 1, true) ~= nil
        or string.find(lower, "kicked", 1, true) ~= nil
        or string.find(lower, "kick", 1, true) ~= nil
end

local function HopViaBrowser()
    if RejoinData.Active or IsTeleportMode("Rejoining") then
        return false
    end

    if IsTeleportMode("Hopping") then
        return false
    end

    SetTeleportMode("Hopping")

    HopToken = (tonumber(getgenv().KaitunHopToken) or 0) + 1
    getgenv().KaitunHopToken = HopToken

    local token = HopToken
    local browser = ReplicatedStorage:FindFirstChild("__ServerBrowser")

    if not browser then
        if IsTeleportMode("Hopping") then
            SetTeleportMode("Idle")
        end
        return false
    end

    local completed = 0
    local serversByJob = {}

    for page = 1, 100 do
        task.delay(page / 50, function()
            if getgenv().KaitunHopToken ~= token
            or RejoinData.Active
            or IsTeleportMode("Rejoining") then
                completed = completed + 1
                return
            end

            local result = nil

            for attempt = 1, 3 do
                if getgenv().KaitunHopToken ~= token or RejoinData.Active then
                    break
                end

                local ok, response = pcall(function()
                    return browser:InvokeServer(page)
                end)

                if ok and type(response) == "table" then
                    result = response
                    break
                end

                if attempt < 3 then
                    task.wait(0.35)
                end
            end

            if getgenv().KaitunHopToken == token
            and not RejoinData.Active then
                for jobId, serverData in pairs(result or {}) do
                    if tostring(jobId) ~= tostring(game.JobId)
                    and type(serverData) == "table"
                    and (tonumber(serverData.Count) or 99) < 9 then
                        serversByJob[tostring(jobId)] = {
                            JobId = tostring(jobId),
                            Count = tonumber(serverData.Count) or 99,
                        }
                    end
                end
            end

            completed = completed + 1
        end)
    end

    local deadline = os.clock() + 8

    repeat
        if getgenv().KaitunHopToken ~= token
        or RejoinData.Active
        or IsTeleportMode("Rejoining") then
            return false
        end

        task.wait()
    until completed >= 100 or os.clock() >= deadline

    local pool = {}

    for _, server in pairs(serversByJob) do
        pool[#pool + 1] = server
    end

    table.sort(pool, function(a, b)
        if a.Count == b.Count then
            return a.JobId < b.JobId
        end

        return a.Count < b.Count
    end)

    if #pool == 0 then
        if IsTeleportMode("Hopping") then
            SetTeleportMode("Idle")
        end
        return false
    end

    local limit = math.min(#pool, 12)

    for index = 1, limit do
        if getgenv().KaitunHopToken ~= token
        or RejoinData.Active
        or IsTeleportMode("Rejoining") then
            return false
        end

        local ok = pcall(function()
            browser:InvokeServer("teleport", pool[index].JobId or "")
        end)

        if ok then
            task.wait(5)

            if IsTeleportMode("Hopping") then
                SetTeleportMode("Idle")
            end

            return true
        end

        task.wait(0.1)
    end

    if IsTeleportMode("Hopping") then
        SetTeleportMode("Idle")
    end

    return false
end

GuiService.ErrorMessageChanged:Connect(function(message)
    if IsKickOrDisconnectMessage(message) then
        local raw = tostring(message or "")

        BeginKickRejoin(
            raw ~= "" and raw or "Kick / Disconnect detected"
        )
    end
end)

TeleportService.TeleportInitFailed:Connect(function(player, teleportResult, message)
    if player ~= LocalPlayer or not RejoinData.Active then
        return
    end

    warn(
        "[Auto Rejoin] Teleport failed: "
            .. tostring(teleportResult and teleportResult.Name or teleportResult)
            .. " | "
            .. tostring(message or "")
    )
end)

pcall(function()
    local promptGui = CoreGui:FindFirstChild("RobloxPromptGui")
        or CoreGui:WaitForChild("RobloxPromptGui", 5)

    local promptOverlay = promptGui and (
        promptGui:FindFirstChild("promptOverlay")
        or promptGui:WaitForChild("promptOverlay", 5)
    )

    if not promptOverlay then
        return
    end

    promptOverlay.ChildAdded:Connect(function(prompt)
        if prompt.Name == "ErrorPrompt" then
            BeginKickRejoin("Roblox ErrorPrompt")
        end
    end)

    local existingPrompt = promptOverlay:FindFirstChild("ErrorPrompt")

    if existingPrompt then
        BeginKickRejoin("Existing Roblox ErrorPrompt")
    end
end)

ScriptStorage = {
    PlayerData        = {},
    Melees            = {},
    MeleeOwned        = {},
    MeleeInventoryReady = false,
    SeaMeleeDataCheckAt = 0,
    CurrentMeleeData  = {},
    Enemies           = {},
    Tools             = {},
    Backpack          = {},
    IgnoreStoreFruits = {},
    Connections       = { LocalPlayer = {} },
    Task              = {},
    NPCs              = {},
    MobRegions        = {},
    RespawnReadyAt    = 0,
}

ScriptStorage.Hop = HopViaBrowser

setmetatable(ScriptStorage.Enemies, {
    __index = function(_, k)
        return workspace.Enemies:FindFirstChild(k) or ReplicatedStorage:FindFirstChild(k)
    end,
})

setmetatable(ScriptStorage.Tools, {
    __index = function(_, k)
        return (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild(k))
            or LocalPlayer.Backpack:FindFirstChild(k)
    end,
})

setmetatable(ScriptStorage.NPCs, {
    __index = function(_, k)
        local wNPCs = workspace:FindFirstChild("NPCs")

        if wNPCs then
            local n = wNPCs:FindFirstChild(k)
            if n then
                return n
            end
        end

        local rNPCs = ReplicatedStorage:FindFirstChild("NPCs")

        if rNPCs then
            return rNPCs:FindFirstChild(k)
        end
    end,
})

local function SafeInvoke(...)
    local args    = { ... }
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")

    if not remotes then
        return nil
    end

    local f = remotes:FindFirstChild("CommF_")

    if not f then
        return nil
    end

    local ok, res = pcall(function()
        return f:InvokeServer(table.unpack(args))
    end)

    if ok then
        return res
    end

    return nil
end

local Remotes = setmetatable({}, {
    __index = function(_, key)
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")

        if not remotes then
            return nil
        end

        return remotes:FindFirstChild(key)
    end,
})

Remotes.CommF_ = {
    InvokeServer = function(_, ...)
        return SafeInvoke(...)
    end,
}

local FunctionsHandler

local function SetTask(index, value)
    if ScriptStorage.Task[index] == value then
        return
    end

    local parser    = { MainTask = "Task1", SubTask = "Task2" }
    local labelName = { MainTask = "Status", SubTask = "Task" }

    if parser[index] then
        SetText(parser[index], (labelName[index] or index) .. ": " .. value)
    end

    ScriptStorage.Task[index]         = value
    ScriptStorage.Task[index .. "-d"] = os.time()
end

local function Sea2PurposeText(purpose)
    if not purpose then
        return ""
    end

    local text = tostring(purpose.Owner or "Sea2")

    if purpose.Goal and purpose.Goal ~= "" then
        text = text .. ": " .. tostring(purpose.Goal)
    end

    return text
end

local function RequestTravelZou(reason, owner, releaseOwner)
    local purpose = GetSea2Purpose()

    if SeaIndex == 2 and purpose then
        if tostring(owner or "") ~= purpose.Owner or releaseOwner ~= true then
            SetTask("MainTask", "Sea 2 Reserved")
            SetTask("SubTask", "Holding Sea 2 for " .. Sea2PurposeText(purpose))
            return false, "SEA2_RESERVED"
        end

        local released = ReleaseSea2Purpose(owner)

        if not released then
            return false, "SEA2_RELEASE_FAILED"
        end
    elseif releaseOwner == true and owner then
        ReleaseSea2Purpose(owner)
    end

    local ok, result = pcall(function()
        return Remotes.CommF_:InvokeServer("TravelZou")
    end)

    if not ok then
        warn("[Sea Travel] TravelZou failed: " .. tostring(reason or result))
        return false, result
    end

    return true, result
end

local function RequestTravelDressrosa(reason, owner, goal)
    local normalizedReason = string.lower(tostring(reason or ""))

    if not owner
    and (string.find(normalizedReason, "soul guitar", 1, true)
        or string.find(normalizedReason, "soulguitar", 1, true)) then
        owner = "SoulGuitar"
        goal = goal or tostring(reason or "Soul Guitar material")
    end

    if owner then
        local claimed, purpose = ClaimSea2Purpose(owner, reason, goal)

        if not claimed then
            SetTask("MainTask", "Sea 2 Reserved")
            SetTask("SubTask", "Holding Sea 2 for " .. Sea2PurposeText(purpose))
            return false, "SEA2_RESERVED"
        end

        Storage:Save()
    end

    local ok, result = pcall(function()
        return Remotes.CommF_:InvokeServer("TravelDressrosa")
    end)

    if not ok then
        warn("[Sea Travel] TravelDressrosa failed: " .. tostring(reason or result))
        return false, result
    end

    return true, result
end

ScriptStorage.GetSea2Purpose = GetSea2Purpose
ScriptStorage.ClaimSea2Purpose = ClaimSea2Purpose
ScriptStorage.ReleaseSea2Purpose = ReleaseSea2Purpose
ScriptStorage.IsSea2PurposeActive = IsSea2PurposeActive
ScriptStorage.RequestTravelZou = RequestTravelZou
ScriptStorage.RequestTravelDressrosa = RequestTravelDressrosa

local function AwaitUntilPlayerLoaded(player)
    repeat
        task.wait(0.2)
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local data = player:FindFirstChild("Data")
    until player.Team and player.Team.Name == Config.Team
        and humanoid and humanoid.Health > 0
        and character:FindFirstChild("HumanoidRootPart")
        and player:FindFirstChild("Backpack")
        and data and data:FindFirstChild("Level")
        and data:FindFirstChild("Beli") and data:FindFirstChild("Fragments")
end

task.spawn(function()
    for _ = 1, 60 do
        if LocalPlayer.Team and LocalPlayer.Team.Name == Config.Team then
            break
        end

        pcall(function()
            Remotes.CommF_:InvokeServer("SetTeam", Config.Team)
        end)

        pcall(function()
            local gui = LocalPlayer.PlayerGui:FindFirstChild("Main")
            local choose = gui and gui:FindFirstChild("ChooseTeam")
            local container = choose and choose:FindFirstChild("Container")
            local side = container and container:FindFirstChild(Config.Team)
            local button = side and side:FindFirstChildWhichIsA("TextButton", true)
            if button then
                button:Activate()
            end
        end)

        task.wait(0.5)
    end
end)

AwaitUntilPlayerLoaded(LocalPlayer)

do
    local function cleanMobName(name)
        return tostring(name):gsub(" %p?Lv%.? %d+%p?", "")
    end

    local function addMobSpawn(instance)
        if not instance:IsA("BasePart") then
            return
        end

        local name = cleanMobName(instance.Name)
        local list = ScriptStorage.MobRegions[name] or {}

        for _, position in ipairs(list) do
            if (position - instance.Position).Magnitude < 10 then
                return
            end
        end

        list[#list + 1] = instance.Position
        ScriptStorage.MobRegions[name] = list
    end

    local origin = workspace:FindFirstChild("_WorldOrigin")
    local spawns = origin and origin:FindFirstChild("EnemySpawns")

    if spawns then
        for _, instance in ipairs(spawns:GetDescendants()) do
            addMobSpawn(instance)
        end
        spawns.DescendantAdded:Connect(addMobSpawn)
    end
end

Portals = ({
    {
        Vector3.new(-7894.62, 5545.49, -380.25),
        Vector3.new(-4607.82, 872.54, -1667.56),
        Vector3.new(61163.85, 11.76, 1819.78),
        Vector3.new(3876.28, 35.11, -1939.32),
    },
    {
        Vector3.new(-288.46, 306.13, 597.99),
        Vector3.new(2284.91, 15.15, 905.48),
        Vector3.new(923.21, 126.98, 32852.83),
        Vector3.new(-6508.56, 89.03, -132.84),
    },
    {},
})[SeaIndex] or {}

TweenInstance   = nil
TweenController = {}
TweenTarget     = nil
TweenRoot       = nil
TweenToken      = 0
TweenStartedAt  = 0
TweenNoClipUntil = 0
TweenPortalAt   = 0
OriginalCollision = setmetatable({}, { __mode = "k" })

local function TweenIsPlaying()
    if not TweenInstance then
        return false
    end

    local ok, state = pcall(function()
        return TweenInstance.PlaybackState
    end)

    return ok and state == Enum.PlaybackState.Playing
end

local function RestoreCharacterCollision(character)
    if not character then
        return
    end

    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") and OriginalCollision[part] ~= nil then
            pcall(function()
                part.CanCollide = OriginalCollision[part]
            end)
            OriginalCollision[part] = nil
        end
    end
end

RunService.Stepped:Connect(function()
    local character = LocalPlayer.Character

    if not character then
        return
    end

    local active = Config.Settings.NoClip ~= false
        and (TweenIsPlaying()
            or os.clock() < TweenNoClipUntil
            or ScriptStorage.RaidMovementLocked == true)

    if not active then
        RestoreCharacterCollision(character)
        return
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")

    if humanoid then
        humanoid.Sit = false
    end

    if root then
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end

    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if OriginalCollision[part] == nil then
                OriginalCollision[part] = part.CanCollide
            end
            part.CanCollide = false
        elseif part:IsA("BodyVelocity") and part.Name == "RMG" then
            part:Destroy()
        end
    end
end)

local function GetPortal(position)
    local nearest = 9e9
    local current = nil

    for _, portal in ipairs(Portals) do
        local dist = CaculateDistance(portal, position)

        if dist < (CaculateDistance(position) - 300) and dist < nearest then
            nearest = dist
            current = portal
        end
    end

    if current then
        pcall(function()
            Remotes.CommF_:InvokeServer("requestEntrance", current)
        end)
        task.wait()
    end
end

TpBlockItems = {
    "Hallow Essence", "Fist of Darkness", "God's Chalice", "Sweet Chalice",
    "Fire Essence", "Special Microchip",
    "Hidden Key", "Water Key", "Library Key", "Red Key",
}

TpBlockHeldItems = {
    "Holy Torch", "Torch", "Cup", "Relic",
    "Flower 1", "Flower 2", "Flower 3",
}

local function TpHasItem(name)
    if LocalPlayer.Backpack:FindFirstChild(name) then
        return true
    end
    local charLive = LocalPlayer.Character
    if charLive and charLive:FindFirstChild(name) then
        return true
    end
    if ScriptStorage.Backpack[name] or ScriptStorage.Tools[name] then
        return true
    end

    return false
end

local function TpBlockedByItems()
    if ScriptStorage.NoTpBypass then
        return true
    end

    for _, name in ipairs(TpBlockItems) do
        if TpHasItem(name) then
            return true
        end
    end

    local char = LocalPlayer.Character

    if char then
        for _, name in ipairs(TpBlockHeldItems) do
            if char:FindFirstChild(name) then
                return true
            end
        end
    end

    return false
end

BypassTpLocation = {}
PlayerSpawnsLot  = {}
LocationsCache   = {}
SpawnCache       = { Locations = {}, Spawns = {} }
SpawnCachePath   = "spawns_sea" .. tostring(SeaIndex) .. ".json"

local function RebuildBypassData()
    PlayerSpawnsLot  = {}
    BypassTpLocation = {}
    LocationsCache   = {}

    for name, v in pairs(SpawnCache.Spawns) do
        table.insert(PlayerSpawnsLot, { name, Vector3.new(v[1], v[2], v[3]) })
    end

    for name, v in pairs(SpawnCache.Locations) do
        local pos    = Vector3.new(v[1], v[2], v[3])
        local radius = v[4]
        local list   = {}

        for _, sp in ipairs(PlayerSpawnsLot) do
            if (sp[2] - pos).Magnitude <= radius then
                table.insert(list, sp)
            end
        end

        LocationsCache[name]   = { Position = pos, Radius = radius }
        BypassTpLocation[name] = list
    end

    return #PlayerSpawnsLot > 0
end

local function SaveSpawnCache()
    pcall(function()
        writefile(SpawnCachePath, HttpService:JSONEncode(SpawnCache))
    end)
end

local function LoadSpawnCache()
    if not isfile(SpawnCachePath) then
        return false
    end

    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(SpawnCachePath))
    end)

    if not ok
    or type(data) ~= "table"
    or type(data.Spawns) ~= "table"
    or type(data.Locations) ~= "table" then
        return false
    end

    SpawnCache = data

    if RebuildBypassData() then
        ScriptStorage.SpawnBuilt = true
        return true
    end

    return false
end

local function BuildSpawnData(force)
    if ScriptStorage.SpawnBuilt and not force then
        return true
    end

    local origin = workspace:FindFirstChild("_WorldOrigin")

    if not origin then
        return ScriptStorage.SpawnBuilt == true
    end

    local spawnsFolder = origin:FindFirstChild("PlayerSpawns")
    local locsFolder   = origin:FindFirstChild("Locations")

    if not spawnsFolder or not locsFolder then
        return ScriptStorage.SpawnBuilt == true
    end

    local changed = false

    for _, folder in ipairs(spawnsFolder:GetChildren()) do
        for _, sp in ipairs(folder:GetChildren()) do
            if not SpawnCache.Spawns[sp.Name] then
                local ok, pos = pcall(function()
                    return sp:GetModelCFrame().Position
                end)

                if ok and pos then
                    SpawnCache.Spawns[sp.Name] = { pos.X, pos.Y, pos.Z }
                    changed = true
                end
            end
        end
    end

    for _, loc in ipairs(locsFolder:GetChildren()) do
        if not SpawnCache.Locations[loc.Name] then
            local mesh   = loc:FindFirstChild("Mesh")
            local radius = mesh and (mesh.Scale.X * loc.Size.X / 2) or (loc.Size.X / 2)
            SpawnCache.Locations[loc.Name] = { loc.Position.X, loc.Position.Y, loc.Position.Z, radius }
            changed = true
        end
    end

    if changed then
        RebuildBypassData()
        SaveSpawnCache()
    end

    if next(SpawnCache.Spawns) then
        ScriptStorage.SpawnBuilt = true
        return true
    end

    return false
end

LoadSpawnCache()

task.spawn(function()
    if not LocalPlayer.Character then
        LocalPlayer.CharacterAdded:Wait()
    end

    for _ = 1, 40 do
        if BuildSpawnData(true) then
            break
        end
        task.wait(0.5)
    end
end)

local function GetTPLocation(targetPos)
    local closest    = math.huge
    local closestName = nil

    for name, loc in pairs(LocationsCache) do
        if (targetPos - loc.Position).Magnitude <= loc.Radius and BypassTpLocation[name] then
            for _, sp in ipairs(BypassTpLocation[name]) do
                local d = (targetPos - sp[2]).Magnitude
                if d < closest then
                    closest      = d
                    closestName  = sp[1]
                end
            end
        end
    end

    return closestName
end

local function TPBypassNear(targetCF)
    if not Config.Settings.TpBypass then
        return false
    end

    local targetPos = typeof(targetCF) == "CFrame" and targetCF.Position or targetCF
    local char      = LocalPlayer.Character
    local hum       = char and char:FindFirstChild("Humanoid")
    local hrp       = char and char:FindFirstChild("HumanoidRootPart")

    if not hrp or not hum or hum.Health <= 0 then
        return false
    end

    if (hrp.Position - targetPos).Magnitude < (Config.Settings.TpBypassDistance or 1000) then
        return false
    end

    if SeaIndex == 3 and (Vector3.new(11256, -2138, 9888) - targetPos).Magnitude < 1500 then
        return false
    end

    if TpBlockedByItems() then
        return false
    end

    if not ScriptStorage.SpawnBuilt then
        BuildSpawnData()
    end

    local lsp = char:FindFirstChild("LastSpawnPoint")

    if not lsp then
        return false
    end

    local available = {}

    for name in pairs(LocationsCache) do
        local list = BypassTpLocation[name]
        if list then
            for _, sp in ipairs(list) do
                table.insert(available, sp[2])
            end
        end
    end

    if #available == 0 then
        return false
    end

    table.sort(available, function(a, b)
        return (a - targetPos).Magnitude < (b - targetPos).Magnitude
    end)

    lsp.Disabled = true
    task.wait()

    for _, spawnPos in ipairs(available) do
        local dToTarget = (spawnPos - targetPos).Magnitude
        local dToPlayer = (spawnPos - hrp.Position).Magnitude
        local pToTarget = (targetPos - hrp.Position).Magnitude

        if dToTarget + 300 < pToTarget and dToPlayer >= 300 then
            local spawnName = GetTPLocation(spawnPos)

            if spawnName then
                pcall(function()
                    Remotes.CommF_:InvokeServer("SetLastSpawnPoint", spawnName)
                end)
                local applied = false
                local applyDeadline = os.clock() + 1.5
                repeat
                    task.wait(0.12)
                    pcall(function()
                        applied = LocalPlayer.Data.LastSpawnPoint.Value == spawnName
                    end)
                until applied or os.clock() >= applyDeadline

                if applied then
                    SetTask("SubTask", "TP Bypass: " .. spawnName)

                    pcall(function()
                        char.Humanoid.Health = 0
                    end)

                    local deadline = os.clock() + 8

                    repeat
                        task.wait(0.1)
                        char = LocalPlayer.Character
                        hum  = char and char:FindFirstChild("Humanoid")
                        hrp  = char and char:FindFirstChild("HumanoidRootPart")
                    until (hum and hum.Health > 0 and hrp) or os.clock() > deadline

                    task.wait(0.3)

                    local nlsp = char and char:FindFirstChild("LastSpawnPoint")

                    if nlsp then
                        nlsp.Disabled = false
                    end

                    return hrp and (hrp.Position - targetPos).Magnitude < pToTarget - 200
                end
            end
        end
    end

    lsp.Disabled = false

    return false
end

function TweenController.Cancel(keepNoClip)
    TweenToken = TweenToken + 1

    if TweenInstance then
        pcall(function()
            TweenInstance:Cancel()
        end)
    end

    TweenInstance = nil
    TweenTarget   = nil
    TweenRoot     = nil

    if keepNoClip then
        TweenNoClipUntil = math.max(TweenNoClipUntil, os.clock() + 0.45)
    end
end


LocalPlayer.CharacterAdded:Connect(function(char)
    TweenController.Cancel(false)
    TweenRoot = nil
    TweenInstance = nil
    ScriptStorage.RespawnReadyAt = math.max(ScriptStorage.RespawnReadyAt or 0, os.clock() + 1.2)
    pcall(function() char:WaitForChild("HumanoidRootPart", 5) end)
end)

function TweenController.Create(position)
    if not position then
        return
    end

    if ScriptStorage.RaidMovementLocked then
        TweenController.Cancel(true)
        return
    end

    if os.clock() < ScriptStorage.RespawnReadyAt then
        TweenController.Cancel(true)
        return
    end

    local cf = typeof(position) ~= "CFrame" and ConvertTo(CFrame, position) or position

    local char = LocalPlayer.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")

    if not hrp then
        return
    end


    if TweenRoot and (not TweenRoot.Parent or not TweenRoot:IsDescendantOf(workspace)) then
        TweenRoot = nil
        TweenInstance = nil
    end
    if not hrp:IsDescendantOf(workspace) then
        return
    end

    TweenNoClipUntil = math.max(TweenNoClipUntil, os.clock() + 0.45)

    local sameRoot = TweenRoot == hrp
    local targetDelta = TweenTarget and (TweenTarget.Position - cf.Position).Magnitude or math.huge

    if sameRoot and targetDelta <= 8 and TweenIsPlaying() then
        return
    end

    if sameRoot and TweenIsPlaying()
    and os.clock() - TweenStartedAt < 0.25
    and targetDelta <= 30 then
        return
    end

    if CaculateDistance(cf) > (Config.Settings.TpBypassDistance or 1000) then
        if TPBypassNear(cf) then
            task.wait(0.5)
        end

        if os.clock() < ScriptStorage.RespawnReadyAt then
            return
        end
        char = LocalPlayer.Character
        hrp  = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then
            return
        end

        TweenRoot = nil
        TweenInstance = nil
    end
    if CaculateDistance(cf) > 500 and SeaIndex ~= 3
    and os.clock() - TweenPortalAt >= 1 then
        TweenPortalAt = os.clock()
        GetPortal(cf.Position)
        char = LocalPlayer.Character
        hrp  = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then
            return
        end
    end

    local dist = CaculateDistance(hrp.CFrame, cf)

    if dist <= 3 then
        TweenController.Cancel(true)
        hrp.CFrame = cf
        return
    end

    TweenController.Cancel(true)

    TweenToken     = TweenToken + 1
    local myToken = TweenToken
    TweenTarget    = cf
    TweenRoot      = hrp
    TweenStartedAt = os.clock()

    local instance = TweenService:Create(
        hrp,
        TweenInfo.new(
            math.max(dist / (Config.Settings.TweenSpeed or 320), 0.05),
            Enum.EasingStyle.Linear,
            Enum.EasingDirection.Out
        ),
        { CFrame = cf }
    )

    TweenInstance = instance

    instance.Completed:Connect(function()
        if TweenToken == myToken and TweenInstance == instance then
            TweenInstance = nil
            TweenRoot     = nil
            TweenNoClipUntil = math.max(TweenNoClipUntil, os.clock() + 0.2)
        end
    end)

    instance:Play()
end

SubmergedEntryCF = CFrame.new(
    -16269.7041, 25.2288494, 1373.65955,
    0.997390985, 1.47309942e-09, -0.0721890926,
    -4.00651912e-09, 0.99999994, -2.51183763e-09,
    0.0721890852, 5.75363091e-10, 0.997390926
)

SubmergedInsideCF = CFrame.new(
    11419.7988, -2142.21631, 9720.08301,
    -0.998720646, -6.54985934e-06, 0.0505685173,
    6.54985934e-06, 0.99999994, 0.000258883199,
    -0.0505685173, 0.000258883199, -0.998720646
)

local function GoToSubmergedIsland()
    if LocalPlayer:GetAttribute("CurrentLocation") == "Submerged Island" then
        return true
    end

    local net = ReplicatedStorage:FindFirstChild("Modules")
    net = net and net:FindFirstChild("Net")

    if not net then
        return false
    end

    local deadline = os.time() + 12

    repeat
        task.wait()
        TweenController.Create(SubmergedEntryCF)
    until CaculateDistance(SubmergedEntryCF) < 5 or os.time() > deadline

    local worker = net:FindFirstChild("RF/SubmarineWorkerSpeak")

    if not worker then
        return false
    end

    local ok = pcall(function()
        worker:InvokeServer("TravelToSubmergedIsland")
    end)

    return ok
end


MeleesTable = {
    "Black Leg", "Electro", "Fishman Karate", "Dragon Claw",
    "Superhuman", "Death Step", "Electric Claw", "Sharkman Karate",
    "Dragon Talon", "Godhuman",
}

MeleeAliases = {
    ["Dark Step"]     = "Black Leg",
    ["Electric"]      = "Electro",
    ["Water Kung Fu"] = "Fishman Karate",
    ["Dragon Breath"] = "Dragon Claw",
}

MeleeLookup = {}

for _, meleeName in ipairs(MeleesTable) do
    MeleeLookup[meleeName] = true
end

local function NormalizeMeleeName(value)
    if type(value) ~= "string" or value == "" then
        return nil
    end

    local name = value
        :gsub("^%-%-%s*", "")
        :gsub("^_+", "")
        :match("^(.-)%s*%[") or value

    name = name:gsub("^%s+", ""):gsub("%s+$", "")
    name = MeleeAliases[name] or name

    if MeleeLookup[name] then
        return name
    end

    return nil
end

local function ReadMeleeItem(key, itemId)
    if not key or not itemId or not _SvcModule then
        return nil
    end

    local ok, value = pcall(function()
        return _SvcModule:ReadItem(key, itemId)
    end)

    if ok then
        return value
    end

    return nil
end

local function GetMovesetId(storageName)
    if not _ItemIdModule then
        return nil
    end

    local ok, option = pcall(function()
        return _ItemIdModule.getId(storageName, "Moveset")
    end)

    if not ok or not option then
        return nil
    end

    local success, itemId = pcall(function()
        return option:asNullable()
    end)

    if success then
        return itemId
    end

    return nil
end

local function GetMeleeData(storageName)
    local itemId = GetMovesetId(storageName)

    if not itemId then
        return {
            Name = storageName,
            ItemId = nil,
            Owned = false,
            Mastery = 0,
            Quantity = 0,
        }
    end

    local mastery = tonumber(ReadMeleeItem(_KeysModule.MASTERY, itemId)) or 0
    local quantity = tonumber(ReadMeleeItem(_KeysModule.QUANTITY, itemId)) or 0
    local ownedFlag = false

    if _KeysModule.IS_OWNED then
        local ownedValue = ReadMeleeItem(_KeysModule.IS_OWNED, itemId)
        ownedFlag = ownedValue == true or ownedValue == 1
    end

    return {
        Name = storageName,
        ItemId = itemId,
        Owned = ownedFlag == true or mastery > 0,
        Mastery = mastery,
        Quantity = quantity,
    }
end

local function RefreshMeleeData()
    if not (_InvReady and _SvcModule and _KeysModule and _ItemIdModule) then
        ScriptStorage.MeleeInventoryReady = false
        return false
    end

    local owned = {}
    local masteries = {}

    for _, melee in ipairs(MeleesTable) do
        local info = GetMeleeData(melee)

        if info.Owned then
            owned[melee] = true
        end

        masteries[melee] = tonumber(info.Mastery) or 0
    end

    ScriptStorage.MeleeOwned = owned
    ScriptStorage.Melees = masteries
    ScriptStorage.MeleeInventoryReady = true
    ScriptStorage.MeleeDataAt = os.clock()

    return true
end

MeleePurchaseAliases = {
    BlackLeg = "Black Leg",
    Electro = "Electro",
    FishmanKarate = "Fishman Karate",
    DragonClaw = "Dragon Claw",
    Superhuman = "Superhuman",
    DeathStep = "Death Step",
    SharkmanKarate = "Sharkman Karate",
    ElectricClaw = "Electric Claw",
    DragonTalon = "Dragon Talon",
    Godhuman = "Godhuman",
}

MeleePurchaseProfiles = {
    ["Black Leg"] = {
        Seller = "Dark Step Teacher",
        Probe = { "BuyBlackLeg", true },
        Buy = { "BuyBlackLeg" },
        SellerCF = {
            [2] = CFrame.new(-4752.43212890625, 33.929847717285156, -4848.0390625),
            [3] = CFrame.new(-5045.60205078125, 370.010986328125, -3182.304931640625),
        },
    },
    ["Electro"] = {
        Seller = "Mad Scientist",
        Probe = { "BuyElectro", true },
        Buy = { "BuyElectro" },
        SellerCF = {
            [2] = CFrame.new(-4866.150390625, 33.929847717285156, -4767.1025390625),
            [3] = CFrame.new(-4996.0517578125, 313.2139587402344, -3201.82373046875),
        },
    },
    ["Fishman Karate"] = {
        Seller = "Water Kung-fu Teacher",
        Probe = { "BuyFishmanKarate", true },
        Buy = { "BuyFishmanKarate" },
        SellerCF = {
            [2] = CFrame.new(-4957.67041015625, 35.94983673095703, -4665.599609375),
            [3] = CFrame.new(-5023.9091796875, 371.0299987792969, -3191.45751953125),
        },
    },
    ["Dragon Claw"] = {
        Seller = "Sabi",
        Probe = { "BlackbeardReward", "DragonClaw", "1" },
        Buy = { "BlackbeardReward", "DragonClaw", "2" },
        SellerCF = {
            [2] = CFrame.new(699.0289916992188, 185.66099548339844, 654.89501953125),
            [3] = CFrame.new(-4981.162109375, 370.010986328125, -3208.3388671875),
        },
    },
    ["Superhuman"] = {
        Seller = "Martial Arts Master",
        Probe = { "BuySuperhuman", true },
        Buy = { "BuySuperhuman" },
        SellerCF = {
            [2] = CFrame.new(1377.125, 246.54200744628906, -5189.951171875),
            [3] = CFrame.new(-5004.72119140625, 370.42333984375, -3198.915283203125),
        },
    },
    ["Death Step"] = {
        Seller = "Phoeyu, the Reformed",
        Probe = { "BuyDeathStep", true },
        Buy = { "BuyDeathStep" },
        SellerCF = {
            [2] = CFrame.new(6356.47216796875, 296.1000061035156, -6762.77099609375),
            [3] = CFrame.new(-4999.23046875, 314.0144958496094, -3221.572265625),
        },
    },
    ["Sharkman Karate"] = {
        Seller = "Sharkman Teacher",
        Probe = { "BuySharkmanKarate", true },
        Buy = { "BuySharkmanKarate" },
        SellerCF = {
            [2] = CFrame.new(-2599.621826171875, 238.19833374023438, -10315.998046875),
            [3] = CFrame.new(-4971.2060546875, 313.8869323730469, -3223.0791015625),
        },
    },
    ["Electric Claw"] = {
        Seller = "Previous Hero",
        Probe = { "BuyElectricClaw", true },
        Buy = { "BuyElectricClaw" },
        SellerCF = {
            [3] = CFrame.new(-10371.4716796875, 330.7640075683594, -10131.419921875),
        },
    },
    ["Dragon Talon"] = {
        Seller = "Uzoth",
        Probe = { "BuyDragonTalon", true },
        Buy = { "BuyDragonTalon" },
        SellerCF = {
            [3] = CFrame.new(5661.89794921875, 1210.876953125, 863.176025390625),
        },
    },
    ["Godhuman"] = {
        Seller = "Ancient Monk",
        Probe = { "BuyGodhuman", true },
        Buy = { "BuyGodhuman" },
        SellerCF = {
            [3] = CFrame.new(-13774.0908203125, 333.7330017089844, -9879.9072265625),
        },
    },
}

local function ResolveMeleePurchaseName(name)
    name = tostring(name or "")
    return MeleePurchaseAliases[name] or name
end

local function FindNPC(name, workspaceOnly)
    local wNPCs = workspace:FindFirstChild("NPCs")

    if wNPCs then
        local n = wNPCs:FindFirstChild(name)
        if n then
            return n
        end
    end

    if workspaceOnly then
        return nil
    end

    local rNPCs = ReplicatedStorage:FindFirstChild("NPCs")

    if rNPCs then
        return rNPCs:FindFirstChild(name)
    end
end

local function GetNPCPosition(npc)
    if not npc or not npc.Parent then
        return nil
    end

    local root = npc:FindFirstChild("HumanoidRootPart")
        or npc:FindFirstChild("Head")
        or npc.PrimaryPart

    if root and root:IsA("BasePart") then
        return root.CFrame
    end

    local ok, pivot = pcall(function()
        return npc:GetPivot()
    end)

    if ok and typeof(pivot) == "CFrame" then
        return pivot
    end

    return nil
end

local function GetMeleeSellerTarget(canonical, suppliedNPC)
    local profile = MeleePurchaseProfiles[canonical]
    local expected = profile and profile.SellerCF and profile.SellerCF[SeaIndex]
    local workspaceNPC = profile and FindNPC(profile.Seller, true) or nil
    local actual = GetNPCPosition(workspaceNPC)

    if actual then
        if not expected or (actual.Position - expected.Position).Magnitude <= 750 then
            return actual, workspaceNPC, "workspace"
        end
    end

    if expected then
        return expected, nil, "fixed"
    end

    if suppliedNPC then
        local suppliedCF = GetNPCPosition(suppliedNPC)

        if suppliedCF then
            if suppliedNPC:IsDescendantOf(workspace) then
                return suppliedCF, suppliedNPC, "supplied"
            end


            if false and SeaIndex == 1 then
                return suppliedCF, suppliedNPC, "sea1-name"
            end
        end
    end

    return nil, nil, "none"
end

local function InvokeMeleeRemote(args)
    if type(args) ~= "table" or #args == 0 then
        return false, nil
    end

    local ok, result = pcall(function()
        return Remotes.CommF_:InvokeServer(table.unpack(args))
    end)

    return ok, result
end

BuyingMelee = false
BuyingMeleeSince = 0
MELEE_BUY_TIMEOUT = 45

local function BuyMeleeTween(meleeName, npc)
    local canonical = ResolveMeleePurchaseName(meleeName)
    local profile = MeleePurchaseProfiles[canonical]

    if not profile then
        return false
    end

    if BuyingMelee then
        if os.clock() - (BuyingMeleeSince or 0) > MELEE_BUY_TIMEOUT then
            BuyingMelee = false
            BuyingMeleeSince = 0
            TweenController.Cancel(true)
        else
            return false
        end
    end
    BuyingMelee = true
    BuyingMeleeSince = os.clock()
    SetTask("MainTask", "Buying Melee: " .. canonical)

    local function cleanup()
        BuyingMelee = false
        BuyingMeleeSince = 0
        if TweenInstance then
            pcall(function() TweenInstance:Cancel() end)
            TweenInstance = nil
            TweenTarget = nil
            TweenRoot = nil
        end
    end

    local function confirmOwned()
        if RefreshInventory then
            pcall(RefreshInventory)
        end

        local ok, owned = pcall(function()
            return OwnsMelee and OwnsMelee(canonical)
        end)

        return ok and owned == true
    end

    local function tryRemote(stage)
        SetTask("SubTask", canonical .. ": " .. stage)
        InvokeMeleeRemote(profile.Probe)
        local ok, result = InvokeMeleeRemote(profile.Buy)
        task.wait(0.45)

        if confirmOwned() then
            return true, result
        end

        return false, result
    end

    local success, result = xpcall(function()
        if confirmOwned() then
            return true
        end

        local bought = false
        local targetCF, _, targetSource = GetMeleeSellerTarget(canonical, npc)

        if not targetCF then
            SetTask(
                "SubTask",
                canonical .. ": " .. tostring(profile.Seller) .. " unavailable; waiting for seller"
            )
            return false
        end

        local deadline = os.clock() + 25

        repeat
            local character = LocalPlayer.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local root = character and character:FindFirstChild("HumanoidRootPart")

            if humanoid and humanoid.Health > 0 and root then
                local currentTarget, _, refreshedSource = GetMeleeSellerTarget(canonical, npc)

                if currentTarget then
                    targetCF = currentTarget
                    targetSource = refreshedSource
                end

                SetTask(
                    "SubTask",
                    canonical .. ": moving to " .. profile.Seller .. " [" .. tostring(targetSource) .. "]"
                )

                pcall(function()
                    TweenController.Create(targetCF + Vector3.new(0, 2, 3))
                end)

                local okDistance, distance = pcall(function()
                    return CaculateDistance(targetCF)
                end)

                if okDistance and distance <= 10 then
                    pcall(function()
                        root.CFrame = targetCF + Vector3.new(0, 2, 3)
                        root.AssemblyLinearVelocity = Vector3.zero
                        root.AssemblyAngularVelocity = Vector3.zero
                    end)
                    break
                end
            end

            task.wait(0.15)
        until os.clock() >= deadline

        local closeEnough = false
        pcall(function()
            closeEnough = CaculateDistance(targetCF) <= 14
        end)

        if not closeEnough then
            SetTask("SubTask", canonical .. ": seller reach timeout")
            return false
        end

        for attempt = 1, 3 do
            local sellerNow = GetMeleeSellerTarget(canonical, npc)
            local stillNear = false

            if sellerNow then
                pcall(function()
                    stillNear = CaculateDistance(sellerNow) <= 16
                end)
            end

            if not stillNear then
                SetTask("SubTask", canonical .. ": moved away from " .. tostring(profile.Seller) .. "; retrying movement")
                return false
            end

            bought = tryRemote("purchase at " .. tostring(profile.Seller) .. " " .. tostring(attempt) .. "/3")

            if bought then
                return true
            end

            task.wait(0.35)
        end

        return false
    end, debug.traceback)

    cleanup()

    if not success then
        warn("[Melee Purchase] " .. canonical .. ": " .. tostring(result))
        SetTask("SubTask", canonical .. ": purchase error; safe retry")
        return false
    end

    return result == true
end

MaxLevel = 2800

BossesOrderBase = {
    "Awakened Ice Admiral", "Tide Keeper", "Deandre",
    "Urban", "Diablo", "Soul Reaper", "Cake Prince",
}

BossesOrder = {}

for i, v in ipairs(BossesOrderBase) do
    BossesOrder[i] = v
end

BossesOrderLevel = {
    ["Awakened Ice Admiral"] = 700,
    ["Tide Keeper"]          = 700,
    ["Deandre"]              = 1500,
    ["Urban"]                = 1500,
    ["Diablo"]               = 1500,
    ["Cake Prince"]          = 1500,
    ["Soul Reaper"]          = 1500,
}

SpecialBossesOrder = {
    ["Core"]                = 700,
    ["Darkbeard"]           = 700,
    ["rip_indra True Form"] = 1500,
    ["Dough King"]          = 1500,
}

local function CheckMaterial(name)
    local cached = ScriptStorage.Backpack[name]

    if not cached or cached.Type ~= "Material" then
        return 0
    end

    return tonumber(cached.Count) or 0
end

GodhumanMaterials = {
    ["Fish Tail"] = {
        20, 3,
        { "Fishman Raider", "Fishman Captain" },
        { "DeepForestIsland3", 1, 1775, "Turtle Adventure Quest Giver" },
    },
    ["Dragon Scale"] = {
        10, 3,
        { "Dragon Crew Warrior", "Dragon Crew Archer" },
        { "DragonCrewQuest", 1, 1575, "Dragon Crew Quest Giver" },
    },
    ["Magma Ore"] = {
        20, 2,
        { "Magma Ninja" },
        { "FireSideQuest", 1, 1100, "Fire Quest Giver" },
    },
    ["Mystic Droplet"] = {
        10, 2,
        { "Sea Soldier", "Water Fighter" },
        { "ForgottenQuest", 2, 1425, "Forgotten Quest Giver" },
    },
}

local GodhumanMaterialOrder = {
    "Fish Tail",
    "Dragon Scale",
    "Magma Ore",
    "Mystic Droplet",
}

local function GetPendingGodhumanMaterial()
    local currentSeaChoice = nil
    local fallbackChoice = nil

    for _, material in ipairs(GodhumanMaterialOrder) do
        local data = GodhumanMaterials[material]
        local have = CheckMaterial(material)

        if data and have < data[1] then
            local result = {
                Name = material,
                Have = have,
                Need = data[1],
                Data = data,
            }

            if data[2] == SeaIndex then
                currentSeaChoice = currentSeaChoice or result
            else
                fallbackChoice = fallbackChoice or result
            end
        end
    end

    return currentSeaChoice or fallbackChoice
end

local function GetGodhumanMaterialPriority()
    if OwnsMelee and OwnsMelee("Godhuman") then
        return false, nil
    end

    if not ScriptStorage.MeleeInventoryReady then
        return false, nil
    end

    for _, melee in ipairs(MeleesTable) do
        if melee == "Godhuman" then
            break
        end

        local data = MeleePrices and MeleePrices[melee]

        if data then
            if not OwnsMelee(melee) then
                return false, nil
            end

            local mastery = GetMeleeMastery(melee) or 0
            local required = tonumber(data.NextLevelRequirement) or 0

            if mastery < required then
                return false, nil
            end
        end
    end

    local material = GetPendingGodhumanMaterial()
    return material ~= nil, material
end

TasksOrder = {
    "SoulGuitar",
    "MeleesController",
    "SpecialBossesTask",
    "RandomFruit", "RaidController", "Trevor", "UtillyItemsActivitation", "ColosseumPuzzle",
    "ThirdSeaPuzzle", "Yama", "Saber",
    "PirateRaid", "SecondSeaPuzzle", "CollectDrops", "BossesTask",
    "ExpRedeem", "LevelFarm",
}

OpenSea3Tasks = {
    "SoulGuitar",
    "ColosseumPuzzle",
    "ThirdSeaPuzzle",
    "Trevor",
    "DonSwanTask",
    "CollectDrops",
    "LevelFarm",
}

Sea2MeleeTasks = {
    "RaidController",
    "MeleesController",
    "CollectDrops",
    "LevelFarm",
}

Sea2SoulGuitarTasks = {
    "SoulGuitar",
    "SpecialBossesTask",
    "CollectDrops",
    "BossesTask",
}

MeleePrices = {
    ["Black Leg"] = {
        Price                = { Beli = 150000 },
        NextLevelRequirement = 400,
        Requirements         = function() return true end,
        Buy = function()
            BuyMeleeTween("BlackLeg", FindNPC("Dark Step Teacher"))
        end,
    },
    ["Electro"] = {
        Price                = { Beli = 500000 },
        NextLevelRequirement = 400,
        Requirements         = function() return true end,
        Buy = function()
            BuyMeleeTween("Electro", FindNPC("Mad Scientist"))
        end,
    },
    ["Fishman Karate"] = {
        Price                = { Beli = 750000 },
        NextLevelRequirement = 400,
        Requirements         = function() return true end,
        Buy = function()
            BuyMeleeTween("FishmanKarate", FindNPC("Water Kung-fu Teacher"))
        end,
    },
    ["Dragon Claw"] = {
        Price                = { Fragments = 1500 },
        NextLevelRequirement = 400,
        Requirements         = function() return true end,
        Buy = function()
            BuyMeleeTween("DragonClaw", FindNPC("Sabi", true))
        end,
    },
    ["Superhuman"] = {
        Price                = { Beli = 3000000 },
        NextLevelRequirement = 400,
        Requirements         = function() return true end,
        Buy = function()
            BuyMeleeTween("Superhuman", FindNPC("Martial Arts Master", true))
        end,
    },
    ["Death Step"] = {
        Price                = { Beli = 2500000, Fragments = 5000 },
        NextLevelRequirement = 400,
        Requirements         = function() return true end,
        Buy = function()
            BuyMeleeTween("DeathStep", FindNPC("Phoeyu, the Reformed", true))
        end,
    },
    ["Electric Claw"] = {
        Price                = { Beli = 3000000, Fragments = 5000 },
        NextLevelRequirement = 400,
        Requirements         = function() return true end,
        Buy = function()
            BuyMeleeTween("ElectricClaw", FindNPC("Previous Hero", true))
        end,
    },
    ["Sharkman Karate"] = {
        Price                = { Beli = 2500000, Fragments = 5000 },
        NextLevelRequirement = 400,
        Requirements         = function() return true end,
        Buy = function()
            BuyMeleeTween("SharkmanKarate", FindNPC("Sharkman Teacher", true))
        end,
    },
    ["Dragon Talon"] = {
        Price                = { Beli = 3000000, Fragments = 5000 },
        NextLevelRequirement = 400,
        Requirements         = function() return true end,
        Buy = function()
            BuyMeleeTween("DragonTalon", FindNPC("Uzoth", true))
        end,
    },
    ["Godhuman"] = {
        Price                = { Beli = 5000000, Fragments = 5000 },
        NextLevelRequirement = 350,
        Requirements         = function() return true end,
        Buy = function()
            BuyMeleeTween("Godhuman", FindNPC("Ancient Monk", true))
        end,
    },
}

AttackController = {}

do
    local Net = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net"))
    local RegisterAttack = Net:RemoteEvent("RegisterAttack")
    local RegisterHit = Net:RemoteEvent("RegisterHit", true)

    local FastAttackController = {
        Distance = 75,
        StackDistance = 18,
        AttackDelay = 0.025,
        AttackCooldown = 0,
        MaxTargets = 6,
        LastAttack = 0,
        LastWarning = 0,
        HitThread = nil,
    }

    local function IsAlive(mob)
        if not mob or mob.Parent ~= workspace.Enemies then
            return false
        end

        local humanoid = mob:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then
            return false
        end
        local hrp = mob:FindFirstChild("HumanoidRootPart")
        if not hrp or not hrp.Parent then
            return false
        end
        return true
    end

    local function GetRoot(mob)
        return mob and (mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart)
    end

    local function GetHitPart(mob)
        if not mob then
            return nil
        end

        local part = mob:FindFirstChild("Head")
            or mob:FindFirstChild("UpperTorso")
            or mob:FindFirstChild("Torso")
            or mob:FindFirstChild("ModelHitbox")
            or mob:FindFirstChild("HumanoidRootPart")

        if part and part:IsA("BasePart") then
            return part
        end

        return nil
    end

    local function WarnFastAttack(message, interval)
        local now = os.clock()
        interval = tonumber(interval) or 3

        if now - (FastAttackController.LastWarning or 0) >= interval then
            FastAttackController.LastWarning = now
            warn("[FastAttack] " .. tostring(message))
        end
    end

    local function CreateHitThread()
        local thread

        thread = coroutine.create(function()
            local threadKey = tostring(LocalPlayer.UserId):sub(2, 4)
                .. tostring(coroutine.running()):sub(11, 15)

            RegisterHit:FireServer(threadKey)

            while true do
                local primaryPart, extraTargets = coroutine.yield()

                if primaryPart and primaryPart.Parent then
                    RegisterHit:FireServer(primaryPart, extraTargets or {}, nil, threadKey)
                end
            end
        end)

        local ok, err = coroutine.resume(thread)

        if not ok then
            WarnFastAttack("Failed to create RegisterHit thread: " .. tostring(err), 3)
            return nil
        end

        FastAttackController.HitThread = thread
        return thread
    end

    local function SendRegisterHit(primaryPart, extraTargets)
        if not primaryPart or not primaryPart.Parent then
            return false
        end

        local thread = FastAttackController.HitThread

        if not thread or coroutine.status(thread) == "dead" then
            thread = CreateHitThread()
        end

        if not thread then
            return false
        end

        local ok, err = coroutine.resume(thread, primaryPart, extraTargets or {})

        if not ok then
            FastAttackController.HitThread = nil
            WarnFastAttack("RegisterHit thread reset: " .. tostring(err), 3)
            return false
        end

        return true
    end

    local function CollectTargets(primaryMob)
        local character = LocalPlayer.Character
        local playerRoot = character and character:FindFirstChild("HumanoidRootPart")

        if not playerRoot or not IsAlive(primaryMob) then
            return nil, nil
        end

        local primaryRoot = GetRoot(primaryMob)
        local primaryPart = GetHitPart(primaryMob)

        if not primaryRoot or not primaryPart then
            return nil, nil
        end

        if (primaryRoot.Position - playerRoot.Position).Magnitude > FastAttackController.Distance then
            return nil, nil
        end

        local extras = {}
        local maxExtra = FastAttackController.MaxTargets - 1
        local primaryPosition = primaryRoot.Position
        local primaryName = primaryMob.Name

        for _, mob in ipairs(workspace.Enemies:GetChildren()) do
            if #extras >= maxExtra then
                break
            end

            if mob ~= primaryMob and mob.Name == primaryName and IsAlive(mob) then
                local mh = mob:FindFirstChildOfClass("Humanoid")
                if mh and mh.Health > 0 then
                    local root = GetRoot(mob)
                    if root and root.Parent then
                        if (root.Position - playerRoot.Position).Magnitude <= FastAttackController.Distance
                        and (
                            mob:GetAttribute("IsGrabbed") == true
                            or CollectionService:HasTag(mob, "Brought")
                            or CollectionService:HasTag(mob, "secondmob")
                            or (root.Position - primaryPosition).Magnitude <= FastAttackController.StackDistance
                        ) then
                            local hitPart = GetHitPart(mob)
                            if hitPart and hitPart.Parent then

                                local curH = mob:FindFirstChildOfClass("Humanoid")
                                if curH and curH.Health > 0 then
                                    extras[#extras + 1] = {mob, hitPart}
                                end
                            end
                        end
                    end
                end
            end
        end


        for i = #extras, 1, -1 do
            local m = extras[i][1]
            local h = m and m:FindFirstChildOfClass("Humanoid")
            if not m or not m.Parent or m.Parent ~= workspace.Enemies or not h or h.Health <= 0 then
                table.remove(extras, i)
            end
        end

        return primaryPart, extras
    end

    function AttackController:Attack(primaryMob)
        local now = os.clock()

        if now - FastAttackController.LastAttack < FastAttackController.AttackDelay then
            return false
        end

        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        if not character
        or not humanoid
        or humanoid.Health <= 0
        or not character:FindFirstChildOfClass("Tool") then
            return false
        end


        if not IsAlive(primaryMob) then
            return false
        end

        local primaryPart, extraTargets = CollectTargets(primaryMob)

        if not primaryPart or not primaryPart.Parent then
            return false
        end


        local primaryCheck = primaryMob:FindFirstChildOfClass("Humanoid")
        if not primaryCheck or primaryCheck.Health <= 0 then
            return false
        end

        FastAttackController.LastAttack = now

        local attackOk, attackErr = pcall(function()
            RegisterAttack:FireServer(FastAttackController.AttackCooldown)
        end)

        if not attackOk then
            WarnFastAttack("RegisterAttack failed: " .. tostring(attackErr), 3)
        end

        local hitOk = SendRegisterHit(primaryPart, extraTargets)

        if not hitOk then
            WarnFastAttack("No hit transport succeeded for " .. tostring(primaryMob.Name), 3)
        end

        return attackOk and hitOk
    end

    getgenv().KaitunFastAttack = FastAttackController
    getgenv().KaitunFastAttack.MultiTargetWithoutBuddha = true
    getgenv().KaitunFastAttack.TurboOptimized = true
    getgenv().KaitunFastAttack.VirtualRemote = true
end

CombatController = {
    BRING_ENABLED         = true,
    BRING_DISTANCE        = 350,
    BRING_MAX_MOBS        = 5,
    BRING_SCAN_DELAY      = 0.25,
    BRING_IDLE_TIMEOUT    = 2.5,
    BRING_FULL_HP_TIMEOUT = 10,
    MAX_ATTACK_DURATION   = 3,
    MAX_ATTACK_DURATION_2 = 60,
    ATTACK_HEIGHT         = 25,
    CurrentIndex          = 1,
}

SubmergedFarmData = {
    {
        min        = 2725,
        mon        = "Grand Devotee",
        questId    = "SubmergedQuest3",
        questLevel = 2,
        questCF    = CFrame.new(9640.08789, -1992.44507, 9613.65234, -0.957327187, 4.11991223e-08, 0.289006323, 1.5775445e-08, 1, -9.02985846e-08, -0.289006323, -8.18860855e-08, -0.957327187),
        monCF      = CFrame.new(9611.70508, -1993.47119, 9882.68848, -0.591375351, 4.14332426e-08, -0.806396425, 4.73774868e-08, 1, 1.66361875e-08, 0.806396425, -2.83668058e-08, -0.591375351),
    },
    {
        min        = 2700,
        mon        = "High Disciple",
        questId    = "SubmergedQuest3",
        questLevel = 1,
        questCF    = CFrame.new(9640.08789, -1992.44507, 9613.65234, -0.957327187, 4.11991223e-08, 0.289006323, 1.5775445e-08, 1, -9.02985846e-08, -0.289006323, -8.18860855e-08, -0.957327187),
        monCF      = CFrame.new(9750.41602, -1966.93884, 9753.36035, -0.749824047, 5.57797613e-08, -0.661637306, 2.03500754e-08, 1, 6.1243199e-08, 0.661637306, 3.24572511e-08, -0.749824047),
    },
    {
        min        = 2675,
        mon        = "Ocean Prophet",
        questId    = "SubmergedQuest2",
        questLevel = 2,
        questCF    = CFrame.new(10880.6855, -2086.20044, 10032.624, -0.321384728, 9.87648434e-08, -0.946948707, 7.13271007e-08, 1, 8.00902953e-08, 0.946948707, -4.18033075e-08, -0.321384728),
        monCF      = CFrame.new(11008.5195, -2007.72839, 10223.0791, -0.688615739, 2.33523378e-09, -0.725126445, 2.99292546e-09, 1, 3.78221315e-10, 0.725126445, -1.90980032e-09, -0.688615739),
    },
    {
        min        = 2625,
        mon        = "Coral Pirate",
        questId    = "SubmergedQuest1",
        questLevel = 2,
        questCF    = CFrame.new(10778.875, -2087.72437, 9265.18359, 0.934615612, -9.33109447e-08, -0.355659455, 9.17655143e-08, 1, -2.12154276e-08, 0.355659455, -1.28090019e-08, 0.934615612),
        monCF      = CFrame.new(10808.6006, -2030.36145, 9364.2334, -0.775185347, -0.0359364748, 0.6307109, 0.0615428537, 0.989336014, 0.132010356, -0.628728986, 0.141148239, -0.764707148),
    },
    {
        min        = 2600,
        mon        = "Reef Bandit",
        questId    = "SubmergedQuest1",
        questLevel = 1,
        questCF    = CFrame.new(10778.875, -2087.72437, 9265.18359, 0.934615612, -9.33109447e-08, -0.355659455, 9.17655143e-08, 1, -2.12154276e-08, 0.355659455, -1.28090019e-08, 0.934615612),
        monCF      = CFrame.new(11019.1318, -2146.06812, 9342.3916, -0.719955266, -1.74275385e-08, 0.69402045, 5.76556367e-08, 1, 8.49211546e-08, -0.69402045, 1.01153624e-07, -0.719955266),
    },
}

local function SubmergedFarm()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

    if not hrp then
        SetTask("MainTask", "Submerged: Waiting character")
        return
    end

    local e = nil

    for _, v in ipairs(SubmergedFarmData) do
        if (ScriptStorage.PlayerData.Level or 0) >= v.min then
            e = v
            break
        end
    end

    if not e then
        SetTask("MainTask", "Submerged: No data")
        return
    end

    if SeaIndex ~= 3 and LocalPlayer:GetAttribute("CurrentLocation") ~= "Submerged Island" then
        SetTask("MainTask", "Submerged: Travel Sea 3")
        RequestTravelZou("Submerged requires Sea 3")
        return
    end

    if (e.questCF.Position - hrp.Position).Magnitude > 10000 then
        SetTask("MainTask", "Submerged: Travel (" .. e.questId .. ")")
        GoToSubmergedIsland()
        return
    end

    local claimRaw = nil

    pcall(function()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local q  = pg and pg:FindFirstChild("Main") and pg.Main:FindFirstChild("Quest")

        if q and q.Visible then
            claimRaw = q.Container.QuestTitle.Title.Text
        end
    end)

    if claimRaw then
        if not string.find(claimRaw, e.mon) then
            SetTask("MainTask", "Submerged: Abandon wrong quest")
            pcall(function()
                Remotes.CommF_:InvokeServer("AbandonQuest")
            end)
            return
        end
    else
        pcall(function()
            Remotes.CommF_:InvokeServer("StartQuest", e.questId, e.questLevel)
        end)
    end

    SetTask("MainTask", "Submerged: " .. e.mon)
    TweenController.Create(e.monCF)
    CombatController.Attack(e.mon)
end

local function ExitSubmergedIsland()
    SetTask("MainTask", "Submerged: Leaving")

    local deadline = os.time() + 12

    repeat
        task.wait()
        TweenController.Create(SubmergedInsideCF)
    until CaculateDistance(SubmergedInsideCF) < 6 or os.time() > deadline

    pcall(function()
        local net = ReplicatedStorage.Modules.Net:FindFirstChild("RF/SubmarineTransportation")
        if net then
            net:InvokeServer("InitiateTeleport", "Tiki Outpost")
        end
    end)
end

local LastFound  = os.time()
local LastFire12 = 0

local function GetMobSpawnCFrame(mobOrName, referencePosition)
    local mobName = typeof(mobOrName) == "Instance"
        and mobOrName.Name or tostring(mobOrName or "")
    local positions = ScriptStorage.MobRegions[mobName]
        or ScriptStorage.MobRegions[mobName:gsub(" %p?Lv%.? %d+%p?", "")]

    if not positions or #positions == 0 then
        return nil
    end

    local nearestPosition = positions[1]

    if typeof(referencePosition) == "Vector3" then
        local nearestDistance = (nearestPosition - referencePosition).Magnitude

        for index = 2, #positions do
            local position = positions[index]
            local distance = (position - referencePosition).Magnitude

            if distance < nearestDistance then
                nearestPosition = position
                nearestDistance = distance
            end
        end
    end

    return CFrame.new(nearestPosition)
end

BringStates = setmetatable({}, { __mode = "k" })

local function isnetworkowner(part)
    if not part or not part:IsA("BasePart") then
        return false
    end

    local ok, receiveAge = pcall(function()
        return part.ReceiveAge
    end)

    return not ok or receiveAge == 0
end

local function IsMobAlive(mob)
    if not mob or not mob.Parent then
        return false
    end

    local humanoid = mob:FindFirstChild("Humanoid")
    local rootPart = mob:FindFirstChild("HumanoidRootPart")

    return humanoid ~= nil
        and rootPart ~= nil
        and humanoid.Health > 0
end

local function HasMobTag(mob, tag)
    if not mob then
        return false
    end

    local ok, result = pcall(function()
        return CollectionService:HasTag(mob, tag)
    end)

    return ok and result == true
end

local function AddMobTag(mob, tag)
    if not mob or HasMobTag(mob, tag) then
        return
    end

    pcall(function()
        CollectionService:AddTag(mob, tag)
    end)
end

local function RemoveMobTag(mob, tag)
    if not mob or not HasMobTag(mob, tag) then
        return
    end

    pcall(function()
        CollectionService:RemoveTag(mob, tag)
    end)
end

local function IsBossMob(mob)
    if not mob then
        return false
    end

    if mob:GetAttribute("IsBoss") == true then
        return true
    end

    local humanoid = mob:FindFirstChild("Humanoid")
    local displayName = humanoid and tostring(humanoid.DisplayName or "") or ""

    if string.find(string.lower(displayName), "boss", 1, true) then
        return true
    end

    if mob.Name == "Core"
    or BossesOrderLevel[mob.Name] ~= nil
    or SpecialBossesOrder[mob.Name] ~= nil then
        return true
    end

    return false
end

local function IsIgnoredBringMob(mob)
    if not IsMobAlive(mob) then
        return true
    end

    if mob:GetAttribute("IgnoreGrab") == true then
        return true
    end

    if (tonumber(mob:GetAttribute("FailureCount")) or 0) >= 3 then
        return true
    end

    return HasMobTag(mob, "Ignore")
end

local function SaveMobOldPosition(mob)
    local rootPart = mob and mob:FindFirstChild("HumanoidRootPart")

    if not rootPart or mob:GetAttribute("OldPosition") ~= nil then
        return
    end

    pcall(function()
        mob:SetAttribute("OldPosition", rootPart.Position)
    end)
end

local function CreateBringLock(rootPart)
    local lock = rootPart:FindFirstChild("lockmmb")

    if not lock then
        lock = Instance.new("BodyVelocity")
        lock.Name     = "lockmmb"
        lock.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        lock.P        = 1e5
        lock.Parent   = rootPart
    end

    lock.Velocity = Vector3.zero

    return lock
end

local function PrepareBroughtMob(mob, info)
    local humanoid = mob and mob:FindFirstChild("Humanoid")
    local rootPart = mob and mob:FindFirstChild("HumanoidRootPart")

    if not humanoid or not rootPart then
        return false
    end

    if not info.Initialized then
        info.Initialized           = true
        info.OriginalCanCollide    = rootPart.CanCollide
        info.OriginalPlatformStand = humanoid.PlatformStand
    end

    pcall(function()
        sethiddenproperty(
            rootPart,
            "NetworkOwnershipRule",
            Enum.NetworkOwnership.Manual
        )
    end)

    rootPart.CanCollide = false
    rootPart.AssemblyLinearVelocity  = Vector3.zero
    rootPart.AssemblyAngularVelocity = Vector3.zero
    humanoid.PlatformStand = true

    CreateBringLock(rootPart)

    return true
end

local function RestoreBroughtMob(mob, info, restorePosition, markFailure)
    if not mob then
        return
    end

    local humanoid = mob:FindFirstChild("Humanoid")
    local rootPart = mob:FindFirstChild("HumanoidRootPart")

    if rootPart then
        local lock = rootPart:FindFirstChild("lockmmb")

        if lock then
            pcall(function()
                lock:Destroy()
            end)
        end

        pcall(function()
            rootPart.AssemblyLinearVelocity  = Vector3.zero
            rootPart.AssemblyAngularVelocity = Vector3.zero
        end)

        if info and info.Initialized then
            pcall(function()
                rootPart.CanCollide = info.OriginalCanCollide
            end)
        end

        if restorePosition then
            local oldPosition = mob:GetAttribute("OldPosition")
            local referencePosition = typeof(oldPosition) == "Vector3"
                and oldPosition
                or rootPart.Position
            local spawnCFrame = GetMobSpawnCFrame(mob, referencePosition)

            if spawnCFrame or typeof(oldPosition) == "Vector3" then
                pcall(function()
                    rootPart.CFrame = spawnCFrame or CFrame.new(oldPosition)
                end)
            end
        end
    end

    if humanoid and info and info.Initialized then
        pcall(function()
            humanoid.PlatformStand = info.OriginalPlatformStand
        end)
    end

    RemoveMobTag(mob, "Brought")
    RemoveMobTag(mob, "secondmob")
    mob:SetAttribute("IsGrabbed", false)

    if markFailure then
        mob:SetAttribute(
            "FailureCount",
            (tonumber(mob:GetAttribute("FailureCount")) or 0) + 1
        )
        mob:SetAttribute("IgnoreGrab", true)
    end
end

local function StopBringState(target, state, restoreTarget, markTargetFailure)
    if not state or state.Cleaned then
        return
    end

    state.Cleaned = true
    state.Active  = false

    for mob, info in pairs(state.Brought) do
        RestoreBroughtMob(mob, info, false, false)
    end

    state.Brought = {}

    RemoveMobTag(target, "realmob")

    if restoreTarget and target then
        local rootPart = target:FindFirstChild("HumanoidRootPart")
        local oldPosition = target:GetAttribute("OldPosition")

        if rootPart then
            local referencePosition = typeof(oldPosition) == "Vector3"
                and oldPosition
                or rootPart.Position
            local spawnCFrame = GetMobSpawnCFrame(target, referencePosition)

            if spawnCFrame or typeof(oldPosition) == "Vector3" then
                pcall(function()
                    rootPart.CFrame = spawnCFrame or CFrame.new(oldPosition)
                    rootPart.CanCollide = false
                    rootPart.AssemblyLinearVelocity  = Vector3.zero
                    rootPart.AssemblyAngularVelocity = Vector3.zero
                end)
            end
        end
    end

    if markTargetFailure and target then
        target:SetAttribute(
            "FailureCount",
            (tonumber(target:GetAttribute("FailureCount")) or 0) + 1
        )
        target:SetAttribute("IgnoreGrab", true)
    end

    if BringStates[target] == state then
        BringStates[target] = nil
    end
end

function CombatController.ReleaseBring(target, restoreTarget, markTargetFailure)
    local state = target and BringStates[target]

    if state then
        StopBringState(
            target,
            state,
            restoreTarget == true,
            markTargetFailure == true
        )
    end
end

local function FindBringCandidates(target, anchorCFrame, state, noLimit)
    local result = {}
    local range  = noLimit and math.huge or CombatController.BRING_DISTANCE

    for _, mob in ipairs(workspace.Enemies:GetChildren()) do
        if mob ~= target
        and mob.Name == target.Name
        and not state.Brought[mob]
        and not HasMobTag(mob, "realmob")
        and not HasMobTag(mob, "Brought")
        and not IsIgnoredBringMob(mob) then
            local rootPart = mob:FindFirstChild("HumanoidRootPart")

            if rootPart and isnetworkowner(rootPart) then
                local distance = (rootPart.Position - anchorCFrame.Position).Magnitude

                if distance <= range then
                    result[#result + 1] = {
                        Mob      = mob,
                        Distance = distance,
                    }
                end
            end
        end
    end

    table.sort(result, function(a, b)
        return a.Distance < b.Distance
    end)

    return result
end

function CombatController.Grab(enemy, bringCFrame, noLimit)
    if CombatController.BRING_ENABLED ~= true then
        return false
    end

    if type(enemy) == "string" then
        enemy = CombatController.Search({ enemy })
    end

    if not IsMobAlive(enemy)
    or not enemy:IsDescendantOf(workspace.Enemies)
    or IsBossMob(enemy)
    or IsIgnoredBringMob(enemy)
    or LocalPlayer:GetAttribute("IslandRaiding") == true then
        return false
    end

    local enemyRootPart = enemy:FindFirstChild("HumanoidRootPart")

    if not enemyRootPart then
        return false
    end

    local state = BringStates[enemy]

    if state and state.Active and not state.Cleaned then
        state.LastTouch = os.clock()

        if typeof(bringCFrame) == "CFrame" then
            state.Anchor = bringCFrame
        end

        return true
    end

    SaveMobOldPosition(enemy)
    RemoveMobTag(enemy, "Brought")
    RemoveMobTag(enemy, "secondmob")
    AddMobTag(enemy, "realmob")

    state = {
        Active    = true,
        Cleaned   = false,
        Anchor    = typeof(bringCFrame) == "CFrame"
            and bringCFrame
            or enemyRootPart.CFrame,
        LastTouch = os.clock(),
        LastScan  = 0,
        NoLimit   = noLimit == true,
        Brought   = {},
    }

    BringStates[enemy] = state

    task.spawn(function()
        while state.Active
        and IsMobAlive(enemy)
        and not IsIgnoredBringMob(enemy)
        and os.clock() - state.LastTouch <= CombatController.BRING_IDLE_TIMEOUT do
            task.wait()

            local now = os.clock()
            local targetRoot = enemy:FindFirstChild("HumanoidRootPart")

            if not targetRoot
            or LocalPlayer:GetAttribute("IslandRaiding") == true then
                break
            end

            if isnetworkowner(targetRoot) then
                pcall(function()
                    targetRoot.CanCollide = false
                    targetRoot.AssemblyLinearVelocity  = Vector3.zero
                    targetRoot.AssemblyAngularVelocity = Vector3.zero
                    targetRoot.CFrame = state.Anchor
                end)
            else
                state.Anchor = targetRoot.CFrame
            end

            if now - state.LastScan >= CombatController.BRING_SCAN_DELAY then
                state.LastScan = now

                local currentCount = 0

                for mob in pairs(state.Brought) do
                    if IsMobAlive(mob) then
                        currentCount = currentCount + 1
                    end
                end

                if currentCount < CombatController.BRING_MAX_MOBS then
                    local candidates = FindBringCandidates(
                        enemy,
                        state.Anchor,
                        state,
                        state.NoLimit
                    )

                    for _, candidate in ipairs(candidates) do
                        if currentCount >= CombatController.BRING_MAX_MOBS then
                            break
                        end

                        local mob = candidate.Mob

                        SaveMobOldPosition(mob)
                        AddMobTag(mob, "Brought")
                        AddMobTag(mob, "secondmob")
                        mob:SetAttribute("IsGrabbed", true)

                        state.Brought[mob] = {
                            StartedAt = now,
                            Initialized = false,
                        }

                        currentCount = currentCount + 1
                    end
                end
            end

            for mob, info in pairs(state.Brought) do
                if not IsMobAlive(mob) or IsIgnoredBringMob(mob) then
                    RestoreBroughtMob(mob, info, false, false)
                    state.Brought[mob] = nil
                else
                    local humanoid = mob:FindFirstChild("Humanoid")
                    local rootPart = mob:FindFirstChild("HumanoidRootPart")

                    if humanoid and rootPart then
                        if now - info.StartedAt >= CombatController.BRING_FULL_HP_TIMEOUT
                        and humanoid.Health >= humanoid.MaxHealth then
                            RestoreBroughtMob(mob, info, true, true)
                            state.Brought[mob] = nil
                        elseif PrepareBroughtMob(mob, info) then
                            pcall(function()
                                rootPart.CFrame = state.Anchor
                            end)
                        end
                    end
                end
            end
        end

        StopBringState(enemy, state, false, false)
    end)

    return true
end

function CombatController.Search(mobTable)
    local lists  = {}
    local found  = false
    local anyMob = false

    for _, child in ipairs(GetMonAsSortedRange()) do
        if table.find(mobTable, child.Name)
        and child:FindFirstChild("Humanoid")
        and child.Humanoid.Health > 0 then
            anyMob = true

            if (child:GetAttribute("FailureCount") or 0) < 3 then
                found = true
                table.insert(lists, child)
            end
        end
    end

    if not found and anyMob then
        for _, child in ipairs(GetMonAsSortedRange()) do
            if table.find(mobTable, child.Name) then
                child:SetAttribute("FailureCount", 0)
                child:SetAttribute("IgnoreGrab", false)
            end
        end
    end

    table.sort(lists, function(a, b)
        local da = a:FindFirstChild("HumanoidRootPart")
            and math.floor(CaculateDistance(a.HumanoidRootPart.CFrame)) or 0
        local db = b:FindFirstChild("HumanoidRootPart")
            and math.floor(CaculateDistance(b.HumanoidRootPart.CFrame)) or 0
        return da < db
    end)

    if found then
        return lists[1]
    end

    for _, childName in ipairs(mobTable) do
        local mon2 = ReplicatedStorage:FindFirstChild(childName)
        if mon2 then
            return mon2
        end
    end
end

function CombatController.Attack(mobTable, nearbyHit, range, callback)
    pcall(sethiddenproperty, LocalPlayer, "SimulationRadius", math.huge)

    if type(mobTable) == "string" then
        mobTable = { mobTable }
    end

    if not mobTable then
        mobTable = {}
    end

    for _, child in ipairs(mobTable) do
        local childName = tostring(child)

        if BuyingMelee then
            return
        end

        if (childName == "Deandre" or childName == "Urban" or childName == "Diablo")
        and (os.time() - LastFire12) > 120 then
            LastFire12 = os.time()
            pcall(function()
                Remotes.CommF_:InvokeServer("EliteHunter")
            end)
        end

        local monResult = nil

        if nearbyHit then
            local mon    = GetMonAsSortedRange()[1]
            local monPos = mon and mon:FindFirstChild("HumanoidRootPart") and mon.HumanoidRootPart.Position

            if monPos and CaculateDistance(monPos) < range then
                monResult = mon
            end
        else
            monResult = CombatController.Search(mobTable)
        end

        if monResult then
            LastFound = os.time()

            local count    = 0
            local debounce = os.time()
            local count2   = 0

            while task.wait() do
                if _G.Stop then
                    return
                end

                local playerCharacter = LocalPlayer.Character
                local playerHumanoid = playerCharacter
                    and playerCharacter:FindFirstChildOfClass("Humanoid")

                if not playerHumanoid or playerHumanoid.Health <= 0
                or os.clock() < ScriptStorage.RespawnReadyAt then
                    CombatController.ReleaseBring(monResult, false, false)
                    return
                end

                local mobHumanoid = monResult:FindFirstChild("Humanoid")
                local mobHrp      = monResult:FindFirstChild("HumanoidRootPart")

                if not mobHumanoid or not mobHrp or mobHumanoid.Health <= 0 then
                    CombatController.ReleaseBring(monResult, false, false)
                    if monResult.Name == "Don Swan" then
                        local progress
                        for _ = 1, 8 do
                            progress = Remotes.CommF_:InvokeServer("ZQuestProgress", "Check")
                            if progress == 0 or progress == 1 then
                                break
                            end
                            task.wait(0.4)
                        end
                        Storage:Set("SwanDefeated", progress == 0 or progress == 1)
                        Storage:Save()
                        FunctionsHandler.ThirdSeaPuzzle:Set("CheckAt", 0)
                    end
                    break
                end

                local attackHeight = (tonumber(ScriptStorage.PlayerData.Level) or 0) < 100
                    and 35 or CombatController.ATTACK_HEIGHT
                local attackPosition = mobHrp.Position + Vector3.new(0, attackHeight, 0)

                TweenController.Create(attackPosition)

                if os.clock() < ScriptStorage.RespawnReadyAt then
                    return
                end

                if CaculateDistance(attackPosition) < 100 then
                    if callback then
                        callback()
                    end

                    CombatController.Grab(monResult, mobHrp.CFrame)

                    if monResult.Name ~= "Core" then
                        if (tonumber(ScriptStorage.PlayerData.Level) or 0) > 100
                        and count2 >= CombatController.MAX_ATTACK_DURATION_2
                        and mobHumanoid.Health - mobHumanoid.MaxHealth == 0 then
                            SetTask("SubTask", "Hop: Mob HP Stuck")
                            _G.Stop = true
                            ScriptStorage.Hop("Mob Health Stuck")
                            _G.Stop = false
                            return
                        end

                        if (monResult:GetAttribute("FailureCount") or 0) > 5 then
                            CombatController.ReleaseBring(monResult, true, true)
                            ScriptStorage.Hop("Failed to attack mob")
                            return
                        end

                        if count >= CombatController.MAX_ATTACK_DURATION
                        and mobHumanoid.Health - mobHumanoid.MaxHealth == 0 then
                            count = 0

                            SetTask("SubTask", "Reset stuck mob: " .. monResult.Name)
                            CombatController.ReleaseBring(monResult, true, true)
                            return
                        end
                    end

                    local masteryReady = EquipMeleeForProgress()

                    if ScriptStorage.MasteryTarget and not masteryReady then
                        return
                    end

                    AttackController:Attack(monResult)

                    if os.time() ~= debounce then
                        debounce = os.time()
                        count    = count + 1
                        count2   = count2 + 1
                    end

                    if count > 30 and monResult.Name ~= "Core" then
                        CombatController.ReleaseBring(monResult, false, false)
                        break
                    end
                else
                    return
                end
            end
        elseif not nearbyHit then
            if (os.time() - LastFound) > 120 then
                ScriptStorage.Hop("Attack timeout")
                return
            end

            local region = ScriptStorage.MobRegions[child]

            if not region then
                local inst = workspace.Enemies:FindFirstChild(child) or ReplicatedStorage:FindFirstChild(child)
                if inst then
                    region = { inst:GetPrimaryPartCFrame().p }
                end
            end

            if not region then
                return
            end

            if not region[CombatController.CurrentIndex] then
                CombatController.CurrentIndex = 1
            end

            local currentPos = region[CombatController.CurrentIndex]

            TweenController.Create(currentPos + Vector3.new(0, 35, 35))
            task.wait()

            if CaculateDistance(currentPos + Vector3.new(0, 35, 35)) < 15 then
                CombatController.CurrentIndex = CombatController.CurrentIndex + 1
            end

            task.wait()
        end
    end
end

FunctionsHandler = { Initalized = false }

setmetatable(FunctionsHandler, {
    __index = function(self, index)
        local raw = rawget(self, index)

        if raw then
            return raw
        end

        return {
            Register = function(conditional)
                if conditional == false then
                    return
                end

                local result = {
                    CacheListener = {},
                    RealCache     = {},
                    Methods       = {},
                    Constants     = {},
                    Events        = {},
                    Initalized    = true,
                }

                function result:RegisterMethod(name, fn)
                    self.Methods[name] = {
                        Name     = name,
                        Callback = fn,
                        Call = function(s, ...)
                            return s.Callback(...)
                        end,
                        Events = {},
                    }
                    return true
                end

                function result:Set(key, value)
                    self.CacheListener[key] = value
                    return value
                end

                function result:Get(key)
                    return self.Constants[key] or self.RealCache[key]
                end

                function result:AddVariableChangeListener(key, callback)
                    self.Events[key] = callback
                end

                result.CacheListener.__parent = result

                setmetatable(result.CacheListener, {
                    __newindex = function(t, key, value)
                        if t.__parent.Events[key] then
                            t.__parent.Events[key](key, value)
                        end
                        t.__parent.RealCache[key] = value
                    end,
                })

                FunctionsHandler[index] = result
            end,
            Initalized = false,
        }
    end,
})

QuestManager = {
    CurrentLevel        = 1,
    DoubleQuest         = true,
    CurrentQuests       = {},
    WasVisible          = false,
    LastCompletedAt     = 0,
    QuestStartedAt      = 0,
    SuppressCloseUntil  = 0,
    BlacklistedQuestIds = {
        BartiloQuest = 1,
        CitizenQuest = 1,
        Trainees     = 1,
        MarineQuest  = 1,
        ImpelQuest   = 1,
    },
}

local ok_quests, QuestsData = pcall(require, ReplicatedStorage:FindFirstChild("Quests"))
QuestManager.Quests = (ok_quests and QuestsData) or {}

local ok_guide, GuideModuleData = pcall(require, ReplicatedStorage:FindFirstChild("GuideModule"))

function QuestManager:Set(index, value)
    self[index] = value
end

function QuestManager:RefreshQuest()
    while not ScriptStorage.PlayerData.Level do
        task.wait(1)
    end

    local bestLevel = -1
    local bestId
    local bestData

    for questId, questDatas in pairs(QuestManager.Quests) do
        if not QuestManager.BlacklistedQuestIds[questId] then
            local eligible = {}
            local groupLevel = -1

            for index, quest in ipairs(questDatas) do
                local hasKillTask = false
                for _, amount in pairs(quest.Task or {}) do
                    if tonumber(amount) and tonumber(amount) > 1 then
                        hasKillTask = true
                        break
                    end
                end

                if hasKillTask and (quest.LevelReq or math.huge) <= ScriptStorage.PlayerData.Level then
                    eligible[#eligible + 1] = { Data = quest, Index = index }
                    groupLevel = math.max(groupLevel, tonumber(quest.LevelReq) or 0)
                end
            end

            if #eligible > 0 and groupLevel > bestLevel then
                table.sort(eligible, function(a, b)
                    return (a.Data.LevelReq or 0) > (b.Data.LevelReq or 0)
                end)
                bestLevel = groupLevel
                bestId = questId
                bestData = eligible
            end
        end
    end

    if not bestData then
        return
    end

    if self.CurrentQuestId ~= bestId then
        self.CurrentLevel = 1
    end

    self.CurrentQuestId = bestId
    self.CurrentQuests = bestData
    self.CurrentNpc = nil

    if ok_guide and GuideModuleData and GuideModuleData.Data and GuideModuleData.Data.NPCList then
        for _, v in pairs(GuideModuleData.Data.NPCList) do
            for _, level in pairs(v.Levels) do
                if level == bestData[1].Data.LevelReq then
                    self.CurrentNpc = v.CFrame
                end
            end
        end
    end
end

function QuestManager:GetCurrentQuest()
    local selected = self.CurrentQuests[self.CurrentLevel] or self.CurrentQuests[1]
    if not selected or not selected.Data then
        return
    end

    for name in pairs(selected.Data.Task or {}) do
        return name, self.CurrentNpc, self.CurrentQuestId, selected.Index, selected.Data.Name
    end
end

function QuestManager:MarkAsCompleted()
    local now = os.clock()
    if now - self.LastCompletedAt < 1 then
        return
    end
    self.LastCompletedAt = now
    if self.DoubleQuest and #self.CurrentQuests > 1 then
        self.CurrentLevel = self.CurrentLevel == 1 and 2 or 1
    else
        self.CurrentLevel = 1
    end
end

function QuestManager:ObserveCompletion()
    local visible = self:GetCurrentClaimQuest() ~= nil
    if self.WasVisible and not visible
    and os.clock() >= self.SuppressCloseUntil
    and os.clock() - self.QuestStartedAt > 1 then
        self:MarkAsCompleted()
    end
    self.WasVisible = visible
end

function QuestManager:GetCurrentClaimQuest()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")

    if not pg then
        return nil, nil
    end

    local main = pg:FindFirstChild("Main")

    if not main then
        return nil, nil
    end

    local questGui = main:FindFirstChild("Quest")

    if not questGui then
        return nil, nil
    end

    if not questGui.Visible then
        return nil, nil
    end

    local rawTitle = questGui.Container.QuestTitle.Title.Text
    local cleaned  = rawTitle:gsub("%s*Defeat%s*(%d*)%s*(.-)%s*%b()", "%2")

    if type(cleaned) == "string" then
        cleaned = cleaned:gsub("Military ", "Mil. ")
    end

    return cleaned, rawTitle
end

function QuestManager.AbandonQuest()
    QuestManager.SuppressCloseUntil = os.clock() + 2
    pcall(function()
        Remotes.CommF_:InvokeServer("AbandonQuest")
    end)
end

function QuestManager.StartQuest(questId, questLevel)
    local result = Remotes.CommF_:InvokeServer("StartQuest", questId, questLevel)
    QuestManager.QuestStartedAt = os.clock()
    QuestManager.WasVisible = true
    return result
end

Colors = { Currencies = { Level = "#00FF40", Beli = "#FF7800", Fragments = "#6600FF" } }

local function RefreshPlayerData()
    if not LocalPlayer:FindFirstChild("Data") then
        return
    end

    for _, child in ipairs(LocalPlayer.Data:GetChildren()) do
        pcall(function()
            ScriptStorage.PlayerData[child.Name] = child.Value
        end)
    end

    local currencies = ""

    for index, value in pairs(ScriptStorage.PlayerData) do
        local color = Colors.Currencies[index]

        if color then
            currencies = currencies
                .. '<font color="' .. color .. '">' .. index .. '</font>: ' .. value .. ' '
        end
    end

    SetText("Currencies", currencies)
end

RefreshInventory = function()
    ScriptStorage.Backpack = {}

    if not (_InvReady and _CfgModule and _SvcModule and _KeysModule) then
        return
    end

    local masteryMap = {}
    local configMap = {}

    local function GetConfig(id)
        if configMap[id] ~= nil then
            return configMap[id] or nil
        end

        local config = nil

        pcall(function()
            local result = _CfgModule.match(id)

            if result and result.asNullable then
                config = result:asNullable()
            elseif result and result.unwrap then
                config = result:unwrap()
            end
        end)

        configMap[id] = config or false
        return config
    end

    local function CacheItem(id, amount, forceOwned)
        local config = GetConfig(id)

        if not config then
            return
        end

        local index = config.Index or {}
        local display = config.Display or {}
        local debugLabel = index.DebugLabel
        local debugName = type(debugLabel) == "string"
            and (debugLabel:match("^(.-)%s*%[") or debugLabel)
            or nil
        local storageKey = index.StorageKey ~= "" and index.StorageKey or nil
        local displayName = display.Name ~= "" and display.Name or nil

        if NormalizeMeleeName(storageKey)
        or NormalizeMeleeName(debugName)
        or NormalizeMeleeName(displayName) then
            return
        end

        local category = display.Category or "Material"

        if forceOwned and category == "Blox Fruit" then
            return
        end

        local name = displayName or storageKey or debugName or tostring(id)
        local cacheKey = category == "Blox Fruit" and storageKey or name

        if not cacheKey or cacheKey == "" then
            return
        end

        local previous = ScriptStorage.Backpack[cacheKey]
        local mastery = masteryMap[id] or 0
        local count = tonumber(amount) or 1

        ScriptStorage.Backpack[cacheKey] = {
            Name = cacheKey,
            DisplayName = name,
            StorageKey = storageKey,
            Type = category,
            Mastery = math.max(previous and previous.Mastery or 0, mastery),
            Count = (previous and previous.Count or 0) + count,
            Value = tonumber(display.Value)
                or tonumber((config.Economy or {}).Value)
                or 0,
        }
    end

    pcall(function()
        for _, item in pairs(_SvcModule:GetItems(_KeysModule.MASTERY) or {}) do
            masteryMap[item.ItemId] = math.max(
                masteryMap[item.ItemId] or 0,
                tonumber(item.Value) or 0
            )
        end

        for _, item in pairs(_SvcModule:GetItems(_KeysModule.QUANTITY) or {}) do
            local amount = tonumber(item.Value) or 0

            if amount > 0 then
                CacheItem(item.ItemId, amount, false)
            end
        end

        for itemId, mastery in pairs(masteryMap) do
            if mastery > 0 then
                CacheItem(itemId, 1, true)
            end
        end

        if _KeysModule.IS_OWNED then
            for _, item in pairs(_SvcModule:GetItems(_KeysModule.IS_OWNED) or {}) do
                if item.Value == true or item.Value == 1 then
                    CacheItem(item.ItemId, 1, true)
                end
            end
        end
    end)

    pcall(RefreshMeleeData)
end

local function AddPoint()
    if not LocalPlayer:FindFirstChild("Data") then
        return
    end

    if not LocalPlayer.Data:FindFirstChild("Stats") then
        return
    end

    local pointsValue = {}

    for _, inst in ipairs(LocalPlayer.Data.Stats:GetChildren()) do
        if inst and inst:FindFirstChild("Level") then
            pointsValue[inst.Name] = inst.Level.Value
        end
    end

    if not pointsValue.Defense or not pointsValue.Melee or not pointsValue.Sword then
        return
    end

    local result = nil

    if pointsValue.Defense < MaxLevel
    and (pointsValue.Defense < (ScriptStorage.PlayerData.Level or 0) / 80
        or MaxLevel - pointsValue.Melee < 100) then
        result = "Defense"
    elseif pointsValue.Melee < MaxLevel then
        result = "Melee"
    else
        result = "Sword"
    end

    pcall(function()
        Remotes.CommF_:InvokeServer("AddPoint", result, 999)
    end)
end

local function RefreshMelees(returnOrSet)
    local current = ScriptStorage.CurrentMeleeData and ScriptStorage.CurrentMeleeData.Name
    local result  = nil

    if current and current ~= "" then
        local level = ScriptStorage.Melees[current]
        result = "Melee: " .. current .. (level and (" [Lv " .. level .. "]") or "")
    else
        result = "Melee: None"
    end

    if returnOrSet then
        return result
    end

    SetText("Melees", result)
end

local function MeleeCheck(child)
    if not (child and typeof(child) == "Instance" and child:IsA("Tool")) then
        return
    end

    if child.ToolTip == "Melee" then
        local meleeName = NormalizeMeleeName(child.Name) or child.Name

        if ScriptStorage.Connections.Melees then
            pcall(function()
                ScriptStorage.Connections.Melees:Disconnect()
            end)
        end

        ScriptStorage.CurrentMeleeData.Name = meleeName
        ScriptStorage.MeleeOwned[meleeName] = true

        local levelObj = child:FindFirstChild("Level")

        if levelObj then
            ScriptStorage.Connections.Melees = levelObj.Changed:Connect(function(value)
                ScriptStorage.Melees[meleeName] = tonumber(value) or 0
                RefreshMelees()
            end)

            ScriptStorage.Melees[meleeName] = tonumber(levelObj.Value) or 0
        end

        RefreshMelees()
    elseif string.find(tostring(child), "Fruit") then
        task.spawn(function()
            if table.find(ScriptStorage.IgnoreStoreFruits, child:GetAttribute("OriginalName")) then
                return
            end

            pcall(function()
                Remotes.CommF_:InvokeServer("StoreFruit", child:GetAttribute("OriginalName"), child)
            end)
        end)
    end
end

local LastIdling = os.time()

local function RegisterLocalPlayerEventsConnection()
    task.spawn(function()
        task.wait(3)

        local char = LocalPlayer.Character

        if char and not char:FindFirstChild("HasBuso") then
            pcall(function()
                Remotes.CommF_:InvokeServer("Buso")
            end)
        end
    end)

    for _, conn in pairs(ScriptStorage.Connections.LocalPlayer) do
        pcall(function()
            conn:Disconnect()
        end)
    end

    AwaitUntilPlayerLoaded(LocalPlayer)

    ScriptStorage.Connections.LocalPlayer["Melee"] =
        LocalPlayer.Character.ChildAdded:Connect(MeleeCheck)

    ScriptStorage.Connections.LocalPlayer["Fruit"] =
        LocalPlayer.Backpack.ChildAdded:Connect(MeleeCheck)

    for _, melee in ipairs(LocalPlayer.Backpack:GetChildren()) do
        MeleeCheck(melee)
    end

    ScriptStorage.Connections.LocalPlayer.PositionChecker =
        LocalPlayer.Character.HumanoidRootPart:GetPropertyChangedSignal("CFrame"):Connect(function()
            LastIdling = os.time()
        end)

    local pointsInst = LocalPlayer.Data:FindFirstChild("Points")

    if pointsInst then
        ScriptStorage.Connections.LocalPlayer.PointConnection =
            pointsInst:GetPropertyChangedSignal("Value"):Connect(function()
                AddPoint()
            end)
    end
end

local registrations = {
    "LocalPlayerController", "ExpRedeem", "LevelFarm", "Saber", "MeleesController",
    "SecondSeaPuzzle", "ColosseumPuzzle", "Trevor", "DonSwanTask",
    "ThirdSeaPuzzle", "Yama", "PirateRaid",
    "BossesTask", "SpecialBossesTask", "RandomFruit", "RaidController", "CollectDrops",
    "UtillyItemsActivitation", "SoulGuitar",
}

for _, name in ipairs(registrations) do
    FunctionsHandler[name]:Register()
end

FunctionsHandler.LocalPlayerController:RegisterMethod("EquipTool", function(tool)
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if not humanoid or humanoid.Health <= 0 then
        return
    end

    for _, item in ipairs(LocalPlayer.Backpack:GetChildren()) do
        if item:IsA("Tool")
        and item.Name ~= "Tool"
        and (item.Name == tostring(tool) or item.ToolTip == tool) then
            humanoid:EquipTool(item)
        end
    end
end)

ScriptStorage.MeleeEquipState = ScriptStorage.MeleeEquipState or {
    Target = nil,
    LastRemoteAt = 0,
}

ScriptStorage.FindExactMeleeTool = function(container, target)
    if not container or not target then
        return nil
    end

    local direct = container:FindFirstChild(target)

    if direct and direct:IsA("Tool") and direct.ToolTip == "Melee" then
        return direct
    end

    for _, item in ipairs(container:GetChildren()) do
        if item:IsA("Tool") and item.ToolTip == "Melee" then
            local meleeName = NormalizeMeleeName(item.Name) or item.Name

            if meleeName == target then
                return item
            end
        end
    end

    return nil
end

ScriptStorage.EquipExactMeleeTool = function(target)
    target = NormalizeMeleeName(target) or target

    if not target then
        return false
    end

    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if not humanoid or humanoid.Health <= 0 then
        return false
    end

    if ScriptStorage.FindExactMeleeTool(character, target) then
        return true
    end

    local tool = ScriptStorage.FindExactMeleeTool(LocalPlayer.Backpack, target)

    if not tool then
        return false
    end

    pcall(function()
        humanoid:UnequipTools()
        humanoid:EquipTool(tool)
    end)

    task.wait(0.05)

    return ScriptStorage.FindExactMeleeTool(LocalPlayer.Character, target) ~= nil
end

EquipMeleeForProgress = function()
    local target = NormalizeMeleeName(ScriptStorage.MasteryTarget) or ScriptStorage.MasteryTarget

    if not target or not OwnsMelee(target) then
        return false
    end

    if ScriptStorage.EquipExactMeleeTool(target) then
        return true
    end

    local profile = MeleePurchaseProfiles[target]

    if not profile or not profile.Buy then
        return false
    end

    if ScriptStorage.MeleeEquipState.Target ~= target then
        ScriptStorage.MeleeEquipState.Target = target
        ScriptStorage.MeleeEquipState.LastRemoteAt = 0
    end

    local targetCF = GetMeleeSellerTarget(target)

    if not targetCF then
        SetTask("MainTask", "Load Melee: " .. target)
        SetTask("SubTask", target .. ": waiting for " .. tostring(profile.Seller))
        return false
    end

    local distance = CaculateDistance(targetCF)

    if distance > 12 then
        SetTask("MainTask", "Load Melee: " .. target)
        SetTask("SubTask", target .. ": go to " .. tostring(profile.Seller))
        TweenController.Create(targetCF + Vector3.new(0, 2, 3))
        return false
    end

    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if root then
        pcall(function()
            root.CFrame = targetCF + Vector3.new(0, 2, 3)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
    end

    if os.clock() - ScriptStorage.MeleeEquipState.LastRemoteAt < 0.45 then
        return false
    end

    ScriptStorage.MeleeEquipState.LastRemoteAt = os.clock()
    SetTask("MainTask", "Load Melee: " .. target)
    SetTask("SubTask", target .. ": get from " .. tostring(profile.Seller))

    InvokeMeleeRemote(profile.Probe)
    InvokeMeleeRemote(profile.Buy)
    task.wait(0.3)
    pcall(RefreshInventory)
    pcall(RefreshMeleeData)

    return ScriptStorage.EquipExactMeleeTool(target)
end

ACTIVE_REDEEM_VERSION = "2026-08-07-STARTUP-ALL26-V4"

ActiveExpCodes = {
    "EASTEREXP",
    "LIGHTNINGABUSE",
    "KittGaming",
    "Sub2Fer999",
    "Enyu_is_Pro",
    "MagicBUS",
    "JCWK",
    "StarcodeHEO",
    "Bluxxy",
    "SUB2GAMERROBOT_EXP1",
    "Sub2NoobMaster123",
    "Sub2Daigrock",
    "Axiore",
    "TantaiGaming",
    "StrawHatMaine",
    "Sub2OfficialNoobie",
    "TheGreatAce",
    "Sub2CaptainMaui",
}

ActiveBonusCodes = {
    "Fudd10",
    "Fudd10_v2",
    "Chandler",
    "BIGNEWS",
}

ActiveStatResetCodes = {
    "KITT_RESET",
    "SUB2GAMERROBOT_RESET1",
    "Sub2UncleKizaru",
}

UncertainExpCodes = {
    "1LOSTADMIN ",
}

local function BuildRedeemCodeList()
    local result = {}
    local seen = {}

    local function append(list)
        for _, code in ipairs(list) do
            if type(code) == "string" and code ~= "" and not seen[code] then
                seen[code] = true
                result[#result + 1] = code
            end
        end
    end

    if Config.Settings.RedeemBonusCodes ~= false then
        append(ActiveBonusCodes)
    end

    if Config.Settings.RedeemStatResetCodes == true then
        append(ActiveStatResetCodes)
    end

    append(ActiveExpCodes)

    if Config.Settings.RedeemUncertainCodes == true then
        append(UncertainExpCodes)
    end

    return result
end

FunctionsHandler.ExpRedeem:RegisterMethod("Refresh", function()
    if Config.Settings.RedeemActiveCodes == false then
        return false
    end

    if (tonumber(ScriptStorage.PlayerData.Level) or 0) >= MaxLevel then
        return false
    end

    return Storage:Get("RedeemCodesVersion") ~= ACTIVE_REDEEM_VERSION
end)

FunctionsHandler.ExpRedeem:RegisterMethod("Start", function()
    local redeemRemote = ReplicatedStorage:FindFirstChild("Remotes")
        and ReplicatedStorage.Remotes:FindFirstChild("Redeem")

    if not redeemRemote then
        SetTask("SubTask", "Redeem remote not found; retrying later")
        return
    end

    local codes = BuildRedeemCodeList()
    local successCount = 0
    local attemptedCount = 0

    for index, code in ipairs(codes) do
        attemptedCount = attemptedCount + 1
        SetTask(
            "MainTask",
            "Redeem Code [" .. tostring(index) .. "/" .. tostring(#codes) .. "]: " .. code
        )

        local ok, response = pcall(function()
            return redeemRemote:InvokeServer(code)
        end)

        if ok then
            local message = string.lower(tostring(response or ""))

            if string.find(message, "succ", 1, true)
            or string.find(message, "redeemed", 1, true)
            or string.find(message, "success", 1, true) then
                successCount = successCount + 1
            end
        end

        task.wait(0.12)
    end

    Storage:Set("IsCodesRanOut", nil)
    Storage:Set("RedeemCodesVersion", ACTIVE_REDEEM_VERSION)
    Storage:Set("RedeemCodesAttempted", attemptedCount)
    Storage:Set("RedeemCodesSucceeded", successCount)
    Storage:Set("RedeemCodesFinishedAt", os.time())
    Storage:Save()

    SetTask(
        "MainTask",
        "Redeem completed: " .. tostring(attemptedCount) .. " codes attempted"
    )
    SetTask(
        "SubTask",
        "Successful/new codes: " .. tostring(successCount)
            .. " | EXP durations stack automatically"
    )
    task.wait(1)
end)

MeleeGoalText   = nil
LastTravel      = os.time()
GodHumanFlag    = false
BonesCooldown   = 0
ForceToRollBone = false

FunctionsHandler.LevelFarm:RegisterMethod("Refresh", function()
    local level = ScriptStorage.PlayerData.Level

    if not level then
        return 1
    end

    if level < 50 then
        return 1
    end

    if level < 80 then
        return 2
    end

    return 4
end)

FunctionsHandler.LevelFarm:RegisterMethod("Start", function(level)
    QuestManager:ObserveCompletion()

    if MeleeGoalText then
        local okGoal, goal = pcall(MeleeGoalText)

        if okGoal and goal then
            SetTask("SubTask", goal)
        end
    end

    do
        local lvl = ScriptStorage.PlayerData.Level or 0

        if lvl >= 2600
        and lvl < MaxLevel
        and not GodHumanFlag
        and not BuyingMelee
        and (SeaIndex == 3 or LocalPlayer:GetAttribute("CurrentLocation") == "Submerged Island") then
            SubmergedFarm()
            return
        end
    end

    do
        local meleePending = FunctionsHandler.MeleesController.Methods.Refresh:Call()
        local bones = (ScriptStorage.Backpack.Bones or { Count = 0 }).Count
        local levelNow = tonumber(ScriptStorage.PlayerData.Level) or 0

        if SeaIndex == 3
        and not meleePending
        and levelNow < MaxLevel
        and bones >= 50
        and os.time() > BonesCooldown
        and not ScriptStorage.Rolling then
            local _, _, state, message = Remotes.CommF_:InvokeServer("Bones", "Check")

            if tonumber(state or 1) == 0 then
                local parts = Split(message, ":")
                BonesCooldown = os.time()
                    + ((tonumber(parts[1]) or 0) * 60 + (tonumber(parts[2]) or 0)) * 60
            else
                Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1)
                task.wait(0.08)
                pcall(RefreshInventory)
            end
        end
    end

    if ForceToRollBone
    and (ScriptStorage.Tools["Hallow Essence"]
        or ScriptStorage.Tools["Fire Essence"]
        or ScriptStorage.Backpack["Fire Essence"]) then
        ForceToRollBone = false
    end

    if ForceToRollBone
    and not ScriptStorage.Tools["Hallow Essence"]
    and not ScriptStorage.Tools["Fire Essence"]
    and not ScriptStorage.Backpack["Fire Essence"]
    and not ScriptStorage.Enemies["Soul Reaper"] then
        if SeaIndex ~= 3 then
            SetTask("MainTask", "Soul Reaper: Travel Sea 3")
            RequestTravelZou("Soul Reaper requires Sea 3")
            return
        end

        local rollBones = (ScriptStorage.Backpack.Bones or { Count = 0 }).Count

        if rollBones < 50 then
            SetTask("MainTask", (ScriptStorage.RollFor or "Dragon Talon") .. ": Farm Bones")

            local claimQuest, rawQuest = QuestManager:GetCurrentClaimQuest()

            if claimQuest then
                if not string.find(rawQuest or "", "Demonic") then
                    QuestManager.AbandonQuest()
                    return
                end

                CombatController.Attack({ "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy" })
                return
            end

            local npcObj = ScriptStorage.NPCs["Haunted Castle Quest Giver 2"]
            local npcPos = npcObj and npcObj:GetModelCFrame()

            if npcPos then
                TweenController.Create(npcPos + Vector3.new(0, 5, 3))

                if CaculateDistance(npcPos) > 20 then
                    return
                end

                task.wait(0.3)
            end

            QuestManager.StartQuest("HauntedQuest2", 1)
            return
        end

        SetTask("MainTask", (ScriptStorage.RollFor or "Dragon Talon") .. ": Roll Bones")

        if os.time() > BonesCooldown
        and not ScriptStorage.Rolling
        and (ScriptStorage.Backpack.Bones or { Count = 0 }).Count >= 50 then
            ScriptStorage.Rolling = true

            task.spawn(function()
                for _ = 1, 25 do
                    if (ScriptStorage.Backpack.Bones or { Count = 0 }).Count < 50 then
                        break
                    end

                    local _, _, st, msg = Remotes.CommF_:InvokeServer("Bones", "Check")

                    if tonumber(st or 1) == 0 then
                        local p = Split(msg, ":")
                        BonesCooldown = os.time() + ((tonumber(p[1]) * 60) + tonumber(p[2])) * 60
                        break
                    end

                    Remotes.CommF_:InvokeServer("Bones", "Buy", 1, 1)
                    task.wait(0.08)
                    pcall(RefreshInventory)

                    if ScriptStorage.Tools["Hallow Essence"]
                    or ScriptStorage.Tools["Fire Essence"]
                    or ScriptStorage.Backpack["Fire Essence"] then
                        break
                    end
                end

                ScriptStorage.Rolling = false
            end)
        end

        SetTask("MainTask", (ScriptStorage.RollFor or "Dragon Talon") .. ": Farm + Roll Bone")
        CombatController.Attack({ "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy" })
        return
    end

    local playerLevel = ScriptStorage.PlayerData.Level

    if GodHumanFlag then
        local material = GetPendingGodhumanMaterial()

        if material then
            ScriptStorage.GodhumanReady = nil
            ScriptStorage.GodhumanProbeAt = 0

            local materialData = material.Data

            local targetSea = tonumber(materialData[2])

            if SeaIndex ~= targetSea then
                SetTask("MainTask", "Sea Travel | Godhuman: " .. material.Name)
                SetTask(
                    "SubTask",
                    "Farming " .. material.Name .. " ("
                        .. tostring(material.Have) .. "/"
                        .. tostring(material.Need) .. ")"
                )

                if targetSea == 2 then
                    RequestTravelDressrosa(
                        "Godhuman material: " .. material.Name,
                        "GodhumanMaterial",
                        material.Name
                    )
                elseif targetSea == 3 then
                    RequestTravelZou(
                        "Godhuman material: " .. material.Name,
                        "GodhumanMaterial",
                        true
                    )
                else
                    ReleaseSea2Purpose("GodhumanMaterial")
                    pcall(function()
                        Remotes.CommF_:InvokeServer("Travel" .. SeaIndexes[targetSea])
                    end)
                end

                return
            end

            if targetSea == 2 then
                ClaimSea2Purpose(
                    "GodhumanMaterial",
                    "Godhuman material: " .. material.Name,
                    material.Name
                )
            end

            SetTask("MainTask", "Godhuman Material: " .. material.Name)
            SetTask(
                "SubTask",
                "Farming " .. material.Name .. " ("
                    .. tostring(material.Have) .. "/"
                    .. tostring(material.Need) .. ")"
            )

            if playerLevel >= materialData[4][3] then
                local currentQuest, rawText = QuestManager:GetCurrentClaimQuest()

                if currentQuest then
                    local questMatches = false

                    for _, mobName in ipairs(materialData[3]) do
                        if string.find(rawText or "", mobName, 1, true) then
                            questMatches = true
                            break
                        end
                    end

                    if not questMatches then
                        QuestManager.AbandonQuest()
                        return
                    end

                    CombatController.Attack(materialData[3])
                    return
                end

                local npcData = materialData[4]
                local npcObj = ScriptStorage.NPCs[npcData[4]]
                local npcPos = npcObj and npcObj:GetModelCFrame()

                if npcPos then
                    TweenController.Create(npcPos + Vector3.new(0, 5, 3))

                    if CaculateDistance(npcPos) > 10 then
                        return
                    end

                    task.wait(0.3)
                end

                QuestManager.StartQuest(npcData[1], npcData[2])
                return
            end

            CombatController.Attack(materialData[3])
            return
        end

        local affordable, missingCurrency, missingAmount = CanAffordMelee(MeleePrices["Godhuman"])

        if not affordable then
            ScriptStorage.GodhumanReady = nil
            ScriptStorage.GodhumanProbeAt = 0
            GodHumanFlag = false
            SetTask(
                "SubTask",
                "Need " .. tostring(missingCurrency) .. " "
                    .. tostring(missingAmount) .. " for Godhuman"
            )
            return
        end

        if SeaIndex ~= 3 then
            SetTask("MainTask", "Godhuman: Travel Sea 3")
            RequestTravelZou(
                "Godhuman materials completed",
                "GodhumanMaterial",
                true
            )
            return true
        end

        SetTask("MainTask", "Buying Godhuman")

        local bought = BuyMeleeTween("Godhuman", FindNPC("Ancient Monk"))

        task.wait(0.3)
        pcall(RefreshInventory)
        pcall(RefreshMeleeData)

        if OwnsMelee("Godhuman") then
            ScriptStorage.Melees["Godhuman"] = GetMeleeMastery("Godhuman") or 0
            ScriptStorage.GodhumanReady = nil
            ScriptStorage.GodhumanProbeAt = 0
            GodHumanFlag = false
            RefreshMelees()
        elseif not bought then
            ScriptStorage.GodhumanReady = nil
            ScriptStorage.GodhumanProbeAt = 0
            GodHumanFlag = false
        end

        return true
    end

    if os.time() - LastTravel > 10 then
        LastTravel = os.time()

        if playerLevel >= 1500
        and SeaIndex == 2
        and not IsSea2PurposeActive() then
            local notWaiting = not Config.Settings.WaitToGetDarkFragment
                or ScriptStorage.Backpack["Dark Fragment"]

            if notWaiting then
                local progress = Remotes.CommF_:InvokeServer("ZQuestProgress", "Check")

                if progress == 1 then
                    local canTravel = Remotes.CommF_:InvokeServer("ZQuestProgress", "Zou")

                    if canTravel == 0 then
                        SetTask("MainTask", "Sea Travel: Third Sea")
                        RequestTravelZou("Automatic Sea 3 progression")
                        return
                    end
                end
            end
        elseif playerLevel >= 700 and SeaIndex == 1 then
            SetTask("MainTask", "Sea Travel: Second Sea")
            RequestTravelDressrosa("Automatic Second Sea progression")
            return
        end
    end

    if BuyingMelee then
        return
    end

    if level == 1 then
        SetTask("MainTask", "Level Farm Mode 1")
        CombatController.Attack("Sky Bandit")
    elseif level == 2 then
        SetTask("MainTask", "Level Farm Mode 2")
        CombatController.Attack("God's Guard")
    elseif level == 3 then
        SetTask("MainTask", "Level Farm Mode 3")
        CombatController.Attack({ "God's Guard", "Shanda", "Royal Soldier", "Royal Squad" })
    elseif level == 4 then
        local monName, npcPos, questId, questIndex, questTitle = QuestManager:GetCurrentQuest()

        if not monName then
            QuestManager:RefreshQuest()
            monName, npcPos, questId, questIndex, questTitle = QuestManager:GetCurrentQuest()
        end

        local curQuestId = questId or QuestManager.CurrentQuestId

        if curQuestId and string.find(curQuestId, "Submerged") then
            if LocalPlayer:GetAttribute("CurrentLocation") ~= "Submerged Island" then
                SetTask("MainTask", "Quest: Go Submerged Island (" .. curQuestId .. ")")
                GoToSubmergedIsland()
                return
            end
        end

        if not monName then
            local mob = GetMonAsSortedRange()[1]

            if mob then
                SetTask("MainTask", "Farming mob: " .. mob.Name)
                CombatController.Attack(mob.Name)
            else
                SetTask("MainTask", "Level Farm: search mob")
            end

            return
        end

        local claimQuest1 = QuestManager:GetCurrentClaimQuest()

        if claimQuest1 then
            if claimQuest1 ~= questTitle and claimQuest1 ~= (questTitle .. "s") then
                SetTask("MainTask", "Claiming quest: abandon wrong (" .. tostring(claimQuest1) .. ")")
                QuestManager.AbandonQuest()
                return
            end
        else
            if npcPos then
                SetTask("MainTask", "Claiming quest: go NPC (" .. (monName or "?") .. ")")
                TweenController.Create(npcPos + Vector3.new(0, 5, 3))

                if CaculateDistance(npcPos) > 10 then
                    return
                end

                task.wait(0.3)
            else
                SetTask("MainTask", "Claiming quest: " .. (monName or "?"))
            end

            QuestManager.StartQuest(questId, questIndex)
            task.wait(0.3)

            if not QuestManager:GetCurrentClaimQuest() then
                return
            end
        end

        SetTask("MainTask", "Farming mob: " .. (monName or "?"))

        CombatController.Attack(monName)
    end
end)

FunctionsHandler.Saber:RegisterMethod("Refresh", function()
    if not Config.Items.Saber then
        return
    end

    if SeaIndex ~= 1 then
        return
    end

    if ScriptStorage.Backpack.Saber then
        return
    end

    if (tonumber(ScriptStorage.PlayerData.Level) or 0) < 200 then
        return
    end

    local tasks = Remotes.CommF_:InvokeServer("ProQuestProgress")

    if not tasks then
        return
    end

    local result = nil

    for _, value in ipairs(tasks.Plates or {}) do
        if value == false then
            result = 1
            break
        end
    end

    if not result then
        if not tasks.UsedTorch then
            result = 2
        elseif not tasks.UsedCup then
            result = 3
        elseif not tasks.TalkedSon then
            result = 4
        elseif not tasks.KilledMob then
            result = 5
        elseif not tasks.UsedRelic then
            result = 6
        elseif not tasks.KilledShanks and ScriptStorage.Enemies["Saber Expert"] then
            result = 7
        end
    end

    FunctionsHandler.Saber:Set("CurrentProgressLevel", result)
    FunctionsHandler.Saber:Set("LastestRefreshSenque", os.time())

    return result
end)

FunctionsHandler.Saber:RegisterMethod("Start", function()
    ScriptStorage.NoTpBypass = true

    local progress    = FunctionsHandler.Saber:Get("CurrentProgressLevel")
    local lastRefresh = FunctionsHandler.Saber:Get("LastestRefreshSenque")

    if not progress then
        FunctionsHandler.Saber.Methods.Refresh:Call()
        return FunctionsHandler.Saber.Methods.Start:Call()
    elseif progress == 0 then
        return
    elseif os.time() - (lastRefresh or 0) > 60 then
        FunctionsHandler.Saber.Methods.Refresh:Call()
        return FunctionsHandler.Saber.Methods.Start:Call()
    end

    if progress == 1 then
        for _, plate in ipairs(workspace.Map.Jungle.QuestPlates:GetChildren()) do
            if plate:FindFirstChild("Button") then
                SetTask("MainTask", "Saber Quest: Touch Plate")

                repeat
                    task.wait()
                    TweenController.Create(plate.Button.CFrame)
                until CaculateDistance(plate.Button.CFrame) <= 20

                task.wait(0.3)
            end
        end
    elseif progress == 2 then
        SetTask("MainTask", "Saber Quest: Use Torch")
        Remotes.CommF_:InvokeServer("ProQuestProgress", "GetTorch")
        task.wait(0.3)
        Remotes.CommF_:InvokeServer("ProQuestProgress", "DestroyTorch")
    elseif progress == 3 then
        SetTask("MainTask", "Saber Quest: Help with Cup")
        Remotes.CommF_:InvokeServer("ProQuestProgress", "GetCup")

        if ScriptStorage.Tools.Cup then
            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Cup")
            task.wait(0.3)
            Remotes.CommF_:InvokeServer("ProQuestProgress", "FillCup", LocalPlayer.Character.Cup)
        end

        Remotes.CommF_:InvokeServer("ProQuestProgress", "SickMan")
    elseif progress == 4 then
        SetTask("MainTask", "Saber Quest: Get Information")
        Remotes.CommF_:InvokeServer("ProQuestProgress", "RichSon")
    elseif progress == 5 then
        SetTask("MainTask", "Saber Quest: Defeat Mob Leader")
        CombatController.Attack("Mob Leader")
    elseif progress == 6 then
        SetTask("MainTask", "Saber Quest: Place Relic")
        Remotes.CommF_:InvokeServer("ProQuestProgress", "RichSon")
        Remotes.CommF_:InvokeServer("ProQuestProgress", "PlaceRelic")
    elseif progress == 7 then
        SetTask("MainTask", "Saber Quest: Defeat Saber Expert")
        CombatController.Attack("Saber Expert")
    end
end)

pcall(function()
    Remotes.RefreshQuestPro.OnClientEvent:Connect(FunctionsHandler.Saber.Methods.Refresh.Callback)
end)

MeleeSea3 = {
    ["Electric Claw"] = true,
    ["Dragon Talon"]  = true,
    ["Godhuman"]      = true,
}

function GetMeleeMastery(name)

    if _InvReady and _SvcModule and _KeysModule and _ItemIdModule then
        local svcData = GetMeleeData(name)
        if svcData and (svcData.Mastery or 0) > 0 then
            return tonumber(svcData.Mastery) or 0
        end
    end
    local tool = ScriptStorage.Tools[name]
    local levelObj = tool and tool:FindFirstChild("Level")
    if levelObj then
        local mastery = tonumber(levelObj.Value) or 0
        ScriptStorage.Melees[name] = mastery
        ScriptStorage.MeleeOwned[name] = true
        return mastery
    end

    if ScriptStorage.MeleeOwned[name] then
        return tonumber(ScriptStorage.Melees[name]) or 0
    end

    return nil
end

function OwnsMelee(name)
    return ScriptStorage.Tools[name] ~= nil
        or ScriptStorage.MeleeOwned[name] == true
end

local function GetMeleeProgressTarget()
    if not ScriptStorage.MeleeInventoryReady then
        return nil
    end

    for _, melee in ipairs(MeleesTable) do
        local data = MeleePrices[melee]

        if data then
            if OwnsMelee(melee) then
                if melee ~= "Godhuman" then
                    local mastery = GetMeleeMastery(melee) or 0
                    local required = tonumber(data.NextLevelRequirement) or 0

                    if mastery < required then
                        return {
                            Name = melee,
                            Mode = "Mastery",
                            Mastery = mastery,
                            RequiredMastery = required,
                        }
                    end
                end
            else
                return {
                    Name = melee,
                    Mode = "Buy",
                }
            end
        end
    end

    return nil
end

local function ResolveSea2MeleeMissionFromData()
    if SeaIndex ~= 2 then
        return "NONE"
    end

    local mission = GetSea2MeleeMission()

    if not mission then
        return "NONE"
    end

    SetTask("MainTask", "Checking Melee Data")
    SetTask("SubTask", "Reading Moveset IS_OWNED / MASTERY / QUANTITY")

    if not RefreshMeleeData() then
        return "WAIT"
    end

    ScriptStorage.SeaMeleeDataCheckAt = os.clock()

    local target = GetMeleeProgressTarget()

    if target
    and target.Mode == "Buy"
    and Sea2MeleeTargets[target.Name] then
        if mission.GoalName ~= target.Name then
            mission = BeginSea2MeleeMission(target.Name) or mission
        end

        return "STAY", target
    end

    ClearSea2MeleeMission()
    return "RETURN", target
end

local function CommaNum(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local k

    repeat
        s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
    until k == 0

    return s
end

local function MissingCurrencyText(data, melee)
    local parts = {}

    for currency, required in pairs(data.Price or {}) do
        local have = tonumber(ScriptStorage.PlayerData[currency]) or 0

        if have < required then
            parts[#parts + 1] = currency .. ": " .. CommaNum(have) .. "/" .. CommaNum(required)
        end
    end

    if #parts == 0 then
        return "Ready to buy " .. melee
    end

    return "Farming Until Enough " .. table.concat(parts, " + ") .. " for " .. melee
end

function CanAffordMelee(data)
    if not data or not data.Price then
        return true
    end

    for currency, required in pairs(data.Price) do
        local have = ScriptStorage.PlayerData[currency]

        if not have or have < required then
            return false, currency, required
        end
    end

    return true
end

MeleeGoalText = function()
    if not Config.Items["OneClickFully"] then
        return nil
    end

    if GodHumanFlag then
        return nil
    end

    for _, melee in ipairs(MeleesTable) do
        local data = MeleePrices[melee]

        if data then
            if OwnsMelee(melee) then
                if melee ~= "Godhuman" then
                    local mastery = GetMeleeMastery(melee) or 0
                    if mastery < data.NextLevelRequirement then
                        return "Mastery " .. melee .. " (" .. mastery .. "/"
                            .. data.NextLevelRequirement .. ")"
                    end
                end
            else
                local afford = CanAffordMelee(data)

                if not afford then
                    local parts = {}

                    for currency, required in pairs(data.Price or {}) do
                        local have = ScriptStorage.PlayerData[currency] or 0
                        parts[#parts + 1] = currency .. " (" .. have .. "/" .. required .. ")"
                    end

                    return "Farming to buy " .. melee .. ": " .. table.concat(parts, "  ")
                end

                return "Unlocking " .. melee
            end
        end
    end

    return nil
end

DeferToUtility = {
    ["Electric Claw"] = true,
    ["Dragon Talon"]  = true,
}

local function IsDeathStepLibraryOpen()
    if SeaIndex ~= 2 then
        return false
    end

    local map = workspace:FindFirstChild("Map")
    local iceCastle = map and map:FindFirstChild("IceCastle")
    local hall = iceCastle and iceCastle:FindFirstChild("Hall")
    local libraryDoor = hall and hall:FindFirstChild("LibraryDoor")

    if not libraryDoor then
        return false
    end

    local keyhole = libraryDoor:FindFirstChild("Keyhole")
    local phoeyuDoor = libraryDoor:FindFirstChild("PhoeyuDoor")

    if not keyhole or not phoeyuDoor then
        ScriptStorage.UnlockedDeathStep = true
        return true
    end

    local blocking = false

    local function CheckPart(part)
        if part:IsA("BasePart")
        and part.CanCollide
        and part.Transparency < 0.95 then
            blocking = true
        end
    end

    if phoeyuDoor:IsA("BasePart") then
        CheckPart(phoeyuDoor)
    else
        for _, part in ipairs(phoeyuDoor:GetDescendants()) do
            CheckPart(part)

            if blocking then
                break
            end
        end
    end

    if not blocking then
        ScriptStorage.UnlockedDeathStep = true
        return true
    end

    return false
end

GatedProbe = {
    ["Death Step"] = {
        remote = "BuyDeathStep",
        ok     = { [1] = true, [2] = true },
        boss   = "Awakened Ice Admiral",
        key    = "Library Key",
        keyCF  = CFrame.new(6371.2001953125, 296.63433837890625, -6841.18115234375),
        unlock = "OpenLibrary",
    },
    ["Sharkman Karate"] = {
        remote = "BuySharkmanKarate",
        ok     = { [0] = true, [1] = true, [2] = true, [3] = true },
        boss   = "Tide Keeper",
        key    = "Water Key",
        keyCF  = CFrame.new(-2604.6958, 239.432526, -10315.1982, 0.0425701365, 0, -0.999093413, 0, 1, 0, 0.999093413, 0, 0.0425701365),
        unlock = "BuySharkmanKarate",
    },
}

UnlockProbeAt = {}

local function IsMeleeUnlocked(melee)
    if melee == "Death Step" and IsDeathStepLibraryOpen() then
        ScriptStorage.UnlockedDeathStep = true
        return true
    end

    if melee == "Sharkman Karate" then
        local ok, r = pcall(function()
            return Remotes.CommF_:InvokeServer("BuySharkmanKarate")
        end)

        if ok and type(r) == "string" and string.find(r, "keys") then
            return false
        end

        return true
    end

    local g = GatedProbe[melee]

    if not g then
        return true
    end

    local key = "Unlocked" .. (melee:gsub("%s+", ""))

    if ScriptStorage[key] then
        return true
    end

    if os.time() - (UnlockProbeAt[melee] or 0) < 4 then
        return false
    end

    UnlockProbeAt[melee] = os.time()

    local ok, r = pcall(function()
        return Remotes.CommF_:InvokeServer(g.remote, true)
    end)

    if ok and type(r) == "number" and g.ok[r] then
        ScriptStorage[key] = true
        return true
    end

    if melee == "Death Step" and IsDeathStepLibraryOpen() then
        ScriptStorage[key] = true
        return true
    end

    return false
end

local function MeleeSkipped(melee)
    local t = ScriptStorage.MeleeUnavailable and ScriptStorage.MeleeUnavailable[melee]

    if t and os.time() < t then
        return true
    end

    return false
end

FunctionsHandler.MeleesController:RegisterMethod("Refresh", function()
    ScriptStorage.MeleeNote     = nil
    ScriptStorage.MasteryTarget = nil

    if not Config.Items["OneClickFully"] then
        return
    end

    if not ScriptStorage.MeleeDataAt or os.clock() - ScriptStorage.MeleeDataAt > 1.5 then
        pcall(RefreshMeleeData)
    end

    if not ScriptStorage.MeleeInventoryReady then
        ScriptStorage.MeleeNote = "Waiting direct melee data"
        return true
    end

    if OwnsMelee("Godhuman") then
        return nil
    end

    if GodHumanFlag then
        return
    end

    for _, melee in ipairs(MeleesTable) do
        local data = MeleePrices[melee]

        if data then
            if OwnsMelee(melee) then
                local mastery = GetMeleeMastery(melee) or 0
                if melee ~= "Godhuman" and mastery < data.NextLevelRequirement then
                    ScriptStorage.MasteryTarget = melee
                    ScriptStorage.MeleeNote = "Mastery " .. melee .. " ("
                        .. mastery .. "/" .. data.NextLevelRequirement .. ")"

                    if not ScriptStorage.FindExactMeleeTool(LocalPlayer.Character, melee) then
                        return true
                    end

                    return false
                end
            elseif MeleeSkipped(melee) then
                ScriptStorage.MeleeNote = "Skipping " .. melee .. " (retry cooldown)"
                return false
            else
                if DeferToUtility[melee] then
                    if melee == "Dragon Talon"
                    and CanAffordMelee(data)
                    and not OwnsMelee("Dragon Talon") then
                        if not ScriptStorage.Tools["Fire Essence"]
                        and not ScriptStorage.Backpack["Fire Essence"] then
                            ForceToRollBone       = true
                            ScriptStorage.RollFor = "Dragon Talon"
                        end
                    end

                    return false
                end

                if GatedProbe[melee] then
                    local g = GatedProbe[melee]

                    if SeaIndex ~= 2 then
                        return true
                    end

                    if ScriptStorage.Tools[g.key] or ScriptStorage.Backpack[g.key] then
                        return true
                    end

                    local ready = nil

                    do
                        local ok, r = pcall(IsMeleeUnlocked, melee)
                        ready = ok and r
                    end

                    if not ready then
                        return true
                    end

                    if not CanAffordMelee(data) then
                        return false
                    end

                    return true
                end

                if melee == "Godhuman" then
                    local material = GetPendingGodhumanMaterial()

                    if material then
                        GodHumanFlag = true
                        ScriptStorage.GodhumanReady = nil
                        ScriptStorage.GodhumanProbeAt = 0
                        ScriptStorage.MeleeNote = "Farm Godhuman material "
                            .. material.Name .. " ("
                            .. tostring(material.Have) .. "/"
                            .. tostring(material.Need) .. ")"
                        return false
                    end
                end

                if CanAffordMelee(data) then
                    return true
                end

                ScriptStorage.MeleeNote = MissingCurrencyText(data, melee)

                return false
            end
        end
    end
end)

FunctionsHandler.MeleesController:RegisterMethod("Start", function()
    if BuyingMelee then
        return
    end

    if not Config.Items["OneClickFully"] then
        return
    end

    if OwnsMelee("Godhuman") then
        return
    end

    if not ScriptStorage.MeleeDataAt or os.clock() - ScriptStorage.MeleeDataAt > 1.5 then
        pcall(RefreshMeleeData)
    end

    if not ScriptStorage.MeleeInventoryReady then
        SetTask("MainTask", "Melee: Loading Data")
        SetTask("SubTask", "Waiting IS_OWNED + MASTERY + QUANTITY")
        return
    end

    SetTask("MainTask", "One Click Fully Melee")

    for _, melee in ipairs(MeleesTable) do
        local data = MeleePrices[melee]

        if not data then
            break
        end

        if OwnsMelee(melee) then
            local mastery = GetMeleeMastery(melee) or 0
            if melee ~= "Godhuman" and mastery < data.NextLevelRequirement then
                ScriptStorage.MasteryTarget = melee
                SetTask("SubTask", "Mastery " .. melee .. " ("
                    .. mastery .. "/" .. data.NextLevelRequirement .. ")")

                if not EquipMeleeForProgress() then
                    return
                end

                return
            end
        elseif MeleeSkipped(melee) then
            SetTask("SubTask", "Skipping " .. melee .. " (retry cooldown)")
            return
        else
            if melee == "Godhuman" then
                local material = GetPendingGodhumanMaterial()

                if material then
                    GodHumanFlag = true
                    ScriptStorage.GodhumanReady = nil
                    ScriptStorage.GodhumanProbeAt = 0
                    ScriptStorage.MeleeNote = "Farm Godhuman material "
                        .. material.Name .. " ("
                        .. tostring(material.Have) .. "/"
                        .. tostring(material.Need) .. ")"
                    SetTask("MainTask", "Godhuman Material: " .. material.Name)
                    SetTask("SubTask", ScriptStorage.MeleeNote)
                    return
                end
            end

            SetTask("MainTask", "Buying Melee: " .. melee)

            if DeferToUtility[melee] then
                return
            end

            if MeleeGoalText then
                local g = MeleeGoalText()
                if g then
                    SetTask("SubTask", g)
                end
            end

            if GatedProbe[melee] then
                local g = GatedProbe[melee]

                if SeaIndex ~= 2 then
                    local mission = BeginSea2MeleeMission(melee)

                    if not mission then
                        local purpose = GetSea2Purpose()
                        SetTask("MainTask", "Sea 2 Reserved")
                        SetTask("SubTask", "Holding Sea 2 for " .. Sea2PurposeText(purpose))
                        return
                    end

                    ScriptStorage.SeaMeleeDataCheckAt = 0
                    ScriptStorage.MeleeInventoryReady = false
                    SetTask("SubTask", melee .. ": Travel Sea 2")
                    RequestTravelDressrosa(
                        "Melee unlock/buy: " .. melee,
                        "Melee",
                        melee
                    )
                    return
                end

                local ready = melee == "Death Step" and IsDeathStepLibraryOpen() or nil

                if not ready then
                    local ok, r = pcall(IsMeleeUnlocked, melee)
                    ready = ok and r
                end

                if not ready then
                    if ScriptStorage.Tools[g.key] or ScriptStorage.Backpack[g.key] then
                        SetTask("MainTask", "Using " .. g.key)
                        FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call(g.key)

                        local deadline = os.time() + 12

                        repeat
                            task.wait()
                            TweenController.Create(g.keyCF)
                        until CaculateDistance(g.keyCF) < 5 or os.time() > deadline

                        if melee == "Death Step" then
                            pcall(function()
                                Remotes.CommF_:InvokeServer("OpenLibrary")
                            end)
                            task.wait(0.3)
                            UnlockProbeAt[melee] = 0
                            pcall(IsMeleeUnlocked, melee)
                        else
                            pcall(function()
                                Remotes.CommF_:InvokeServer("BuySharkmanKarate", true)
                            end)
                            pcall(function()
                                Remotes.CommF_:InvokeServer("BuySharkmanKarate")
                            end)
                        end

                        pcall(RefreshInventory)
                        return
                    end

                    local boss = ScriptStorage.Enemies[g.boss]

                    if boss and boss:FindFirstChild("Humanoid") and boss.Humanoid.Health > 0 then
                        SetTask("SubTask", melee .. ": Kill " .. g.boss)
                        CombatController.Attack(g.boss)
                    elseif tick() - (ScriptStorage.MeleeBossHopAt or 0) > 0.1 then
                        ScriptStorage.MeleeBossHopAt = tick()
                        SetTask("SubTask", melee .. ": Hop " .. g.boss)
                        HopViaBrowser()
                    end

                    return
                end

                if not CanAffordMelee(data) then
                    local _, cur, amt = CanAffordMelee(data)
                    SetTask("SubTask", "Need " .. tostring(cur) .. " " .. tostring(amt) .. " for " .. melee)
                    return
                end
            end

            local affordable, missingCurrency, missingAmount = CanAffordMelee(data)

            if not affordable then
                SetTask("SubTask", "Need " .. missingCurrency .. " " .. missingAmount .. " for " .. melee)
                return
            end

            if melee == "Godhuman" then
                local material = GetPendingGodhumanMaterial()

                if material then
                    GodHumanFlag = true
                    ScriptStorage.GodhumanReady = nil
                    ScriptStorage.GodhumanProbeAt = 0
                    SetTask(
                        "SubTask",
                        "Farm Godhuman material " .. material.Name .. " ("
                            .. tostring(material.Have) .. "/"
                            .. tostring(material.Need) .. ")"
                    )
                    return
                end
            end

            if MeleeSea3[melee] and SeaIndex ~= 3 then
                SetTask("SubTask", "Travel Sea 3 for " .. melee)
                RequestTravelZou(
                    melee .. " requires Sea 3",
                    melee == "Godhuman" and "GodhumanMaterial" or nil,
                    melee == "Godhuman"
                )
                return
            end

            if melee == "Godhuman" then

                local godAffordable, godMissingCurrency, godMissingAmount = CanAffordMelee(data)

                if not godAffordable then
                    SetTask(
                        "SubTask",
                        "Need " .. tostring(godMissingCurrency) .. " "
                            .. tostring(godMissingAmount) .. " for Godhuman"
                    )
                    return
                end

                local reached = BuyMeleeTween("Godhuman", FindNPC("Ancient Monk"))

                ScriptStorage.EquipExactMeleeTool("Godhuman")
                task.wait()

                if OwnsMelee("Godhuman") then
                    ScriptStorage.Melees["Godhuman"] = GetMeleeMastery("Godhuman") or 0
                    GodHumanFlag = false
                    RefreshMelees()
                elseif reached then
                    GodHumanFlag = true
                end

                return
            end

            SetTask("SubTask", "Buying " .. melee)
            data.Buy()

            task.wait(0.3)
            pcall(RefreshMeleeData)

            local confirmDeadline = os.time() + 3

            repeat
                task.wait(0.2)
                pcall(RefreshMeleeData)
            until OwnsMelee(melee) or os.time() > confirmDeadline

            if not OwnsMelee(melee) then
                local tries = (ScriptStorage.MeleeBuyTries or 0) + 1
                ScriptStorage.MeleeBuyTries = tries

                if tries >= 3 then
                    ScriptStorage.MeleeBuyTries    = 0
                    ScriptStorage.MeleeUnavailable = ScriptStorage.MeleeUnavailable or {}
                    ScriptStorage.MeleeUnavailable[melee] = os.time() + 60
                    SetTask("SubTask", "Buy failed x3, skip " .. melee .. " 60s")
                else
                    SetTask("SubTask", "Buy retry " .. tries .. "/3 " .. melee)
                end

                return
            end

            ScriptStorage.MeleeBuyTries = 0

            ScriptStorage.EquipExactMeleeTool(melee)
            task.wait()

            ScriptStorage.Melees[melee] = GetMeleeMastery(melee) or 0

            RefreshMelees()

            if GatedProbe[melee] and SeaIndex ~= 3 then
                ClearSea2MeleeMission()
                SetTask("SubTask", melee .. ": Bought - Back to Sea 3")
                RequestTravelZou(melee .. " bought in Sea 2")
            end

            return
        end
    end
end)

FunctionsHandler.SecondSeaPuzzle:RegisterMethod("Refresh", function()
    if (tonumber(ScriptStorage.PlayerData.Level) or 0) < 700 or SeaIndex ~= 1 then
        return
    end

    if FunctionsHandler.SecondSeaPuzzle:Get("IsCompleted") then
        return
    end

    local response = Remotes.CommF_:InvokeServer("DressrosaQuestProgress")

    if not response then
        return
    end

    local result = nil

    if not response.TalkedDetective then
        result = 1
    elseif not response.KilledIceBoss then
        result = 2
    else
        FunctionsHandler.SecondSeaPuzzle:Set("IsCompleted", true)
    end

    FunctionsHandler.SecondSeaPuzzle:Set("CurrentProgressLevel", result)

    return result
end)

FunctionsHandler.SecondSeaPuzzle:RegisterMethod("Start", function()
    local progress = FunctionsHandler.SecondSeaPuzzle:Get("CurrentProgressLevel")

    FunctionsHandler.SecondSeaPuzzle:Set("CurrentProgressLevel", nil)

    if not progress then
        FunctionsHandler.SecondSeaPuzzle.Methods.Refresh:Call()
        return FunctionsHandler.SecondSeaPuzzle.Methods.Start:Call()
    elseif progress == 1 then
        SetTask("MainTask", "Second Sea: Talk to Detective")
        Remotes.CommF_:InvokeServer("DressrosaQuestProgress", "Detective")
        task.wait(0.3)
        Remotes.CommF_:InvokeServer("DressrosaQuestProgress", "UseKey")
    elseif progress == 2 then
        SetTask("MainTask", "Second Sea: Defeat Ice Admiral")
        Remotes.CommF_:InvokeServer("DressrosaQuestProgress", "Detective")
        task.wait(0.3)
        Remotes.CommF_:InvokeServer("DressrosaQuestProgress", "UseKey")
        CombatController.Attack("Ice Admiral")
        RequestTravelDressrosa("Second Sea progression")
    end
end)

FunctionsHandler.ColosseumPuzzle:RegisterMethod("Refresh", function()
    if SeaIndex ~= 2 then
        return
    end

    if (tonumber(ScriptStorage.PlayerData.Level) or 0) < 850 then
        return
    end

    if ScriptStorage.Backpack["Warrior Helmet"] then
        return
    end

    local response = Remotes.CommF_:InvokeServer("BartiloQuestProgress")

    if not response then
        return
    end

    local result = nil

    if not response.KilledBandits then
        result = 1
    elseif not response.KilledSpring then
        if ScriptStorage.Enemies.Jeremy then
            result = 2
        end
    elseif not response.DidPlates then
        result = 3
    end

    FunctionsHandler.ColosseumPuzzle:Set("CurrentProgressLevel", result)

    return result
end)

FunctionsHandler.ColosseumPuzzle:RegisterMethod("Start", function()
    local progress = FunctionsHandler.ColosseumPuzzle:Get("CurrentProgressLevel")

    FunctionsHandler.ColosseumPuzzle:Set("CurrentProgressLevel", nil)

    if not progress then
        FunctionsHandler.ColosseumPuzzle.Methods.Refresh:Call()
        return FunctionsHandler.ColosseumPuzzle.Methods.Start:Call()
    elseif progress == 1 then
        SetTask("MainTask", "Bartilo: Defeat 50x Swan Pirate")

        local quest, rawText = QuestManager:GetCurrentClaimQuest()

        if quest then
            if not string.find(rawText or "", "50") then
                QuestManager.AbandonQuest()
            else
                CombatController.Attack("Swan Pirate")
            end
        else
            QuestManager.StartQuest("BartiloQuest", 1)
        end
    elseif progress == 2 then
        SetTask("MainTask", "Bartilo: Defeat Jeremy")
        CombatController.Attack("Jeremy")
    elseif progress == 3 then
        SetTask("MainTask", "Bartilo: Colosseum Puzzle")

        local target = CFrame.new(-1837.46, 44.29, 1656.20)

        if CaculateDistance(target) > 10 then
            TweenController.Create(target)
        else
            local hrp       = LocalPlayer.Character.HumanoidRootPart
            local positions = {
                CFrame.new(-1836, 11, 1714),       CFrame.new(-1850.49, 13.18, 1750.90),
                CFrame.new(-1858.87, 19.38, 1712.02), CFrame.new(-1803.94, 16.58, 1750.90),
                CFrame.new(-1858.56, 16.86, 1724.80), CFrame.new(-1869.54, 15.99, 1681.01),
                CFrame.new(-1800.10, 16.50, 1684.52), CFrame.new(-1819.26, 14.80, 1717.91),
                CFrame.new(-1813.52, 14.86, 1724.80),
            }

            for _, pos in ipairs(positions) do
                hrp.CFrame = pos
                task.wait(0.5)
            end
        end
    end
end)

FunctionsHandler.BossesTask:RegisterMethod("Refresh", function()
    if BuyingMelee then
        return
    end

    local boss = nil

    for _, bossName in ipairs(BossesOrder) do
        if (tonumber(ScriptStorage.PlayerData.Level) or 0) >= (BossesOrderLevel[bossName] or 9999) then
            local result = ScriptStorage.Enemies[bossName]

            if result and result:FindFirstChild("Humanoid") and result.Humanoid.Health > 0 then
                boss = result
                break
            end
        end
    end

    if boss and boss:FindFirstChild("HumanoidRootPart") then
        return boss
    end
end)

FunctionsHandler.BossesTask:RegisterMethod("Start", function(boss)
    if BuyingMelee then
        return
    end

    if boss then
        SetTask("MainTask", "Boss: " .. boss.Name)
        CombatController.Attack(tostring(boss), nil, nil, function() end)
    end
end)

FunctionsHandler.SpecialBossesTask:RegisterMethod("Refresh", function()
    if BuyingMelee then
        return
    end

    if ScriptStorage.RaidMovementLocked or LocalPlayer:GetAttribute("IslandRaiding") == true then
        return
    end

    local main = LocalPlayer:FindFirstChild("PlayerGui")
    main = main and main:FindFirstChild("Main")
    local hud = main and main:FindFirstChild("TopHUDList")
    local raidTimer = hud and hud:FindFirstChild("RaidTimer")
    if raidTimer and raidTimer.Visible then
        return
    end

    local boss = nil

    for bossName, levelReq in pairs(SpecialBossesOrder) do
        if (tonumber(ScriptStorage.PlayerData.Level) or 0) >= levelReq then
            local result = ScriptStorage.Enemies[bossName]

            if result and result:FindFirstChild("Humanoid") and result.Humanoid.Health > 0 then
                boss = result
                break
            end
        end
    end

    if boss and boss:FindFirstChild("HumanoidRootPart") then
        return boss
    end
end)

FunctionsHandler.SpecialBossesTask:RegisterMethod("Start", function(boss)
    if BuyingMelee then
        return
    end

    if boss then
        SetTask("MainTask", "Special Boss: " .. boss.Name)
        CombatController.Attack(tostring(boss))
    end
end)

RandomFruitState = {
    Busy = false,
    NextCheck = 0,
}

local function GetRandomFruitBox()
    local boxName = "DLCBoxData"

    pcall(function()
        local bannerController = require(ReplicatedStorage.Controllers.BannerClient)
        local banner = bannerController.TryGetBannerItemIfActiveAsync()

        if banner and type(banner.BoxName) == "string" and banner.BoxName ~= "" then
            boxName = banner.BoxName
        end
    end)

    return boxName
end

FunctionsHandler.RandomFruit:RegisterMethod("Refresh", function()
    if BuyingMelee or RandomFruitState.Busy
    or (tonumber(ScriptStorage.PlayerData.Level) or 0) < 50
    or os.clock() < RandomFruitState.NextCheck then
        return
    end

    RandomFruitState.NextCheck = os.clock() + 5

    local boxName = GetRandomFruitBox()
    local remote = ReplicatedStorage:FindFirstChild("Remotes")
    remote = remote and remote:FindFirstChild("CommF_")

    if not remote then
        return
    end

    local okCheck, _, level, cost = pcall(function()
        return remote:InvokeServer("Cousin", "Check", boxName)
    end)

    if not okCheck or (tonumber(level) or 0) < 50 or not tonumber(cost) then
        return
    end

    local okTime, ready = pcall(function()
        return remote:InvokeServer("Cousin", "CheckTime", boxName)
    end)

    if okTime and ready == true
    and (tonumber(ScriptStorage.PlayerData.Beli) or 0) >= math.max(500000, tonumber(cost)) then
        return {
            BoxName = boxName,
            Cost = tonumber(cost),
        }
    end
end)

FunctionsHandler.RandomFruit:RegisterMethod("Start", function(data)
    if RandomFruitState.Busy or type(data) ~= "table" then
        return
    end

    RandomFruitState.Busy = true
    RandomFruitState.NextCheck = os.clock() + 10

    SetTask("MainTask", "Random Fruit: Roll $" .. tostring(data.Cost or "?"))

    local remote = ReplicatedStorage:FindFirstChild("Remotes")
    remote = remote and remote:FindFirstChild("CommF_")
    local ok, result, detail = pcall(function()
        return remote:InvokeServer("Cousin", data.BoxName or "DLCBoxData")
    end)

    RandomFruitState.Busy = false

    if ok and result == 1 then
        RandomFruitState.NextCheck = os.clock() + 30
        SetTask("SubTask", "Random Fruit: Roll successful")
        task.wait(1)
        pcall(RefreshInventory)
    elseif result == 2 then
        SetTask("SubTask", "Random Fruit: Need $" .. tostring(detail or "more"))
    elseif result == 3 then
        SetTask("SubTask", "Random Fruit: Level requirement not met")
    else
        SetTask("SubTask", "Random Fruit: " .. tostring(result or "roll failed"))
    end
end)

RaidState = {
    Active     = false,
    Starting   = false,
    StartedAt  = 0,
    LastSeen   = 0,
    LastClick  = 0,
    BeliRetry  = 0,
    FruitRetry = 0,
    Timeout    = 900,
    Grace      = 20,
}

local function GetRaidMeleeNeed()
    if not Config.Items["OneClickFully"] then
        return nil
    end

    if OwnsMelee("Godhuman") then
        return nil
    end

    local fragments = tonumber(ScriptStorage.PlayerData.Fragments) or 0

    for _, melee in ipairs(MeleesTable) do
        local data = MeleePrices[melee]

        if data then
            if OwnsMelee(melee) then
                if melee ~= "Godhuman" then
                    local mastery = GetMeleeMastery(melee) or 0
                    local requiredMastery = tonumber(data.NextLevelRequirement) or 0

                    if mastery < requiredMastery then
                        return nil
                    end
                end
            else
                local requiredFragments = tonumber(data.Price and data.Price.Fragments) or 0

                if requiredFragments <= 0 or fragments >= requiredFragments then
                    return nil
                end

                return {
                    Name = melee,
                    HaveFragments = fragments,
                    RequiredFragments = requiredFragments,
                    MissingFragments = requiredFragments - fragments,
                }
            end
        end
    end

    return nil
end

local function ParseRaidCooldown(value)
    if typeof(value) ~= "string" then
        return nil
    end

    local hours, minutes = string.match(value, "(%d+):(%d+)%s+hours?")

    if hours and minutes then
        return tonumber(hours) * 3600 + tonumber(minutes) * 60 + 5
    end

    local minuteOnly = string.match(value, "(%d+)%s+minutes?")

    if minuteOnly then
        return tonumber(minuteOnly) * 60 + 5
    end

    local secondOnly = string.match(value, "(%d+)%s+seconds?")

    if secondOnly then
        return tonumber(secondOnly) + 2
    end

    return nil
end

FunctionsHandler.RaidController:RegisterMethod("RefreshRaidType", function()
    local ok, raids = pcall(function()
        return require(ReplicatedStorage.Raids).raids
    end)

    if not ok then
        FunctionsHandler.RaidController:Set("CurrentChip", "Flame")
        return
    end

    for _, raid in ipairs(raids) do
        if string.find(ScriptStorage.PlayerData.DevilFruit or "", raid) then
            FunctionsHandler.RaidController:Set("CurrentChip", raid)
            return
        end
    end

    FunctionsHandler.RaidController:Set("CurrentChip", "Flame")
end)

FunctionsHandler.RaidController:RegisterMethod("GetRaidableFruit", function()
    local prices = FunctionsHandler.RaidController:Get("RaidFruitPrices")
    local pricesAt = tonumber(FunctionsHandler.RaidController:Get("RaidFruitPricesAt")) or 0

    if type(prices) ~= "table" or os.clock() - pricesAt >= 60 then
        local ok, serverFruits = pcall(function()
            return Remotes.CommF_:InvokeServer("GetFruits")
        end)

        if ok and type(serverFruits) == "table" then
            local newPrices = {}

            for _, info in pairs(serverFruits) do
                if type(info) == "table"
                and info.Name
                and tonumber(info.Price)
                and tonumber(info.Price) > 0 then
                    newPrices[tostring(info.Name)] = tonumber(info.Price)
                end
            end

            if next(newPrices) then
                prices = newPrices
                FunctionsHandler.RaidController:Set("RaidFruitPrices", prices)
                FunctionsHandler.RaidController:Set("RaidFruitPricesAt", os.clock())
            end
        end
    end

    local selected, selectedPrice

    for _, fruit in pairs(ScriptStorage.Backpack) do
        if fruit.Type == "Blox Fruit"
        and (tonumber(fruit.Count) or 0) > 0 then
            local key = tostring(fruit.StorageKey or fruit.Name or "")
            local price = type(prices) == "table" and tonumber(prices[key]) or nil

            if price and price < 1000000
            and (not selectedPrice or price < selectedPrice) then
                selected = fruit
                selectedPrice = price
            end
        end
    end

    if selected then
        selected.RaidPrice = selectedPrice
    end

    return selected
end)

FunctionsHandler.RaidController:RegisterMethod("GetCurrentRaidIsland", function()
    local char = LocalPlayer.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")

    if not hrp then
        return nil
    end

    local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
    local locations   = worldOrigin and worldOrigin:FindFirstChild("Locations")

    if not locations then
        return nil
    end

    for _, num in ipairs({ 5, 4, 3, 2, 1 }) do
        local target  = "Island " .. num
        local nearest = nil
        local min     = math.huge

        for _, v in ipairs(locations:GetChildren()) do
            if v.Name == target then
                local dist = (v.Position - hrp.Position).Magnitude

                if dist < min then
                    min     = dist
                    nearest = v
                end
            end
        end

        if nearest and min <= 4500 then
            return nearest
        end
    end

    return nil
end)

local function RaidTimerVisible()
    local pg    = LocalPlayer:FindFirstChild("PlayerGui")
    local main  = pg and pg:FindFirstChild("Main")
    local hud   = main and main:FindFirstChild("TopHUDList")
    local timer = hud and hud:FindFirstChild("RaidTimer")
    local legacy = main and main:FindFirstChild("Timer")

    return (timer ~= nil and timer.Visible) or (legacy ~= nil and legacy.Visible)
end

FunctionsHandler.RaidController:RegisterMethod("HasChip", function()
    return ScriptStorage.Tools["Special Microchip"]
        or ScriptStorage.Backpack["Special Microchip"]
        or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Special Microchip"))
end)

local function RaidStopMotion(lock)
    ScriptStorage.RaidMovementLocked = lock == true

    if lock then
        TweenController.Cancel(true)
    end

    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if root and lock then
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
end

local function RaidMove(position, radius)
    RaidStopMotion(false)
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then
        return false
    end
    if (root.Position - position).Magnitude <= (radius or 15) then
        RaidStopMotion(false)
        return true
    end
    pcall(function()
        workspace:RequestStreamAroundAsync(position, 2)
    end)
    TweenController.Create(CFrame.new(position))
    return false
end

local function RaidDetector()
    local map = workspace:FindFirstChild("Map")
    if SeaIndex == 2 then
        local circle = map and map:FindFirstChild("CircleIsland")
        local summon = circle and circle:FindFirstChild("RaidSummon2")
        local button = summon and summon:FindFirstChild("Button")
        local main = button and button:FindFirstChild("Main")
        return main and main:FindFirstChildOfClass("ClickDetector"), main
    elseif SeaIndex == 3 then
        local castle = map and map:FindFirstChild("Boat Castle")
        local summon = castle and castle:FindFirstChild("RaidSummon2")
        local button = summon and summon:FindFirstChild("Button")
        local main = button and button:FindFirstChild("Main")
        return main and main:FindFirstChildOfClass("ClickDetector"), main
    end
end

FunctionsHandler.RaidController:RegisterMethod("Refresh", function()
    if RaidTimerVisible() then
        RaidState.Active = true
        RaidState.Starting = false
        RaidState.LastSeen = os.time()
        RaidState.StartedAt = RaidState.StartedAt > 0 and RaidState.StartedAt or os.time()
        RaidStopMotion(false)
        return true
    end

    if RaidState.Starting then
        if os.time() - RaidState.StartedAt <= 60 then
            return true
        end
        RaidState.Starting = false
        RaidState.StartedAt = 0
        RaidStopMotion(false)
    end

    if RaidState.Active then
        if os.time() - RaidState.LastSeen <= RaidState.Grace
        and os.time() - RaidState.StartedAt <= RaidState.Timeout then
            return true
        end
        RaidState.Active = false
        RaidState.StartedAt = 0
        RaidStopMotion(false)
    end

    local level = tonumber(ScriptStorage.PlayerData.Level) or 0
    if level < 1300 or SeaIndex == 1 then
        ScriptStorage.RaidMeleeNeed = nil
        return
    end

    local meleeNeed = GetRaidMeleeNeed()
    ScriptStorage.RaidMeleeNeed = meleeNeed

    if not meleeNeed then
        return
    end

    local chip = FunctionsHandler.RaidController.Methods.HasChip:Call()
    if chip then
        return true
    end

    local fruit = FunctionsHandler.RaidController.Methods.GetRaidableFruit:Call()
    local beli = tonumber(ScriptStorage.PlayerData.Beli) or 0

    if beli >= 100000 and os.clock() >= RaidState.BeliRetry then
        return "BeliChip"
    end

    if fruit and os.clock() >= RaidState.FruitRetry then
        return fruit
    end
end)

FunctionsHandler.RaidController:RegisterMethod("Start", function(mode)
    if not FunctionsHandler.RaidController:Get("CurrentChip") then
        FunctionsHandler.RaidController.Methods.RefreshRaidType:Call()
    end

    if RaidTimerVisible() then
        RaidState.Active = true
        RaidState.Starting = false
        RaidState.LastSeen = os.time()
        RaidStopMotion(false)

        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local island = FunctionsHandler.RaidController.Methods.GetCurrentRaidIsland:Call()
        local nearest, distance

        if root then
            distance = math.huge
            for _, mob in ipairs(workspace.Enemies:GetChildren()) do
                local humanoid = mob:FindFirstChildOfClass("Humanoid")
                local mobRoot = mob:FindFirstChild("HumanoidRootPart")
                if humanoid and humanoid.Health > 0 and mobRoot then
                    local d = (mobRoot.Position - root.Position).Magnitude
                    if d < distance and (not island or (mobRoot.Position - island.Position).Magnitude < 1200) then
                        nearest, distance = mob, d
                    end
                end
            end
        end

        if nearest then
            SetTask("MainTask", "Raid: " .. nearest.Name)
            CombatController.Attack(nearest.Name)
        elseif island then
            SetTask("MainTask", "Raid: Next Island")
            TweenController.Create(island.Position + Vector3.new(0, 100, 0))
        end
        return
    end

    local hasChip = FunctionsHandler.RaidController.Methods.HasChip:Call()

    if RaidState.Starting then
        if hasChip and os.clock() - RaidState.LastClick >= 3 then
            RaidState.Starting = false
            RaidStopMotion(false)
        else
            RaidStopMotion(true)
            SetTask("MainTask", "Raid: Waiting transition")
            return
        end
    end

    local meleeNeed = GetRaidMeleeNeed()
    ScriptStorage.RaidMeleeNeed = meleeNeed

    if not meleeNeed then
        RaidStopMotion(false)
        return
    end

    SetTask(
        "SubTask",
        "Raid for " .. meleeNeed.Name
            .. ": Fragments "
            .. tostring(meleeNeed.HaveFragments)
            .. "/"
            .. tostring(meleeNeed.RequiredFragments)
    )

    if not hasChip then
        if SeaIndex == 3 then
            local scientist = FindNPC("Mysterious Scientist")
            local npcRoot = scientist and (scientist:FindFirstChild("HumanoidRootPart") or (scientist:IsA("Model") and scientist.PrimaryPart) or scientist:FindFirstChildWhichIsA("BasePart"))
            local npcPosition = npcRoot and npcRoot.Position + Vector3.new(0, 0, 6) or Vector3.new(-5008.5127, 313.8530, -2817.0974)

            if not RaidMove(npcPosition, 25) then
                SetTask("MainTask", "Raid: Move to Mysterious Scientist")
                return
            end
        end

        local chipType = FunctionsHandler.RaidController:Get("CurrentChip") or "Flame"
        local beliCooldownText = nil

        if mode == "BeliChip"
        and (tonumber(ScriptStorage.PlayerData.Beli) or 0) >= 100000 then
            local physicalLeft = false

            for _, container in ipairs({
                LocalPlayer.Character,
                LocalPlayer:FindFirstChildOfClass("Backpack")
            }) do
                if container then
                    for _, tool in ipairs(container:GetChildren()) do
                        local originalName = tool:IsA("Tool")
                            and tool:GetAttribute("OriginalName")

                        if originalName and originalName ~= "" then
                            pcall(function()
                                Remotes.CommF_:InvokeServer(
                                    "StoreFruit",
                                    originalName,
                                    tool
                                )
                            end)
                        end
                    end
                end
            end

            task.wait(0.3)

            for _, container in ipairs({
                LocalPlayer.Character,
                LocalPlayer:FindFirstChildOfClass("Backpack")
            }) do
                if container then
                    for _, tool in ipairs(container:GetChildren()) do
                        if tool:IsA("Tool")
                        and tool:GetAttribute("OriginalName") then
                            physicalLeft = true
                            break
                        end
                    end
                end
            end

            if physicalLeft then
                RaidState.BeliRetry = os.clock() + 3
                SetTask("SubTask", "Raid: waiting for physical fruit storage")
                return
            end

            SetTask("MainTask", "Raid: Buy $100,000 chip")

            local selectOk, selectResult = pcall(function()
                return Remotes.CommF_:InvokeServer("RaidsNpc", "Select", chipType)
            end)

            if not selectOk then
                RaidState.BeliRetry = os.clock() + 3
                SetTask("SubTask", "Raid: chip request failed, retrying")
                return
            end

            if selectResult == 1 then
                RaidState.BeliRetry = os.clock() + 1
                local beliDeadline = os.clock() + 5

                repeat
                    task.wait(0.15)
                    pcall(RefreshInventory)
                    hasChip = FunctionsHandler.RaidController.Methods.HasChip:Call()
                until hasChip or os.clock() >= beliDeadline

                if not hasChip then
                    SetTask("SubTask", "Raid: purchase accepted, waiting for Special Microchip")
                    return
                end
            elseif selectResult == 0 then
                RaidState.BeliRetry = os.clock() + 10
                SetTask("SubTask", "Raid: server rejected chip purchase for level")
                return
            elseif typeof(selectResult) == "string" then
                beliCooldownText = tostring(selectResult)
                RaidState.BeliRetry = os.clock() + (ParseRaidCooldown(selectResult) or 30)
            else
                RaidState.BeliRetry = os.clock() + 3
                SetTask("SubTask", "Raid: unexpected chip response, retrying")
                return
            end
        end

        if not hasChip then
            local fruit = type(mode) == "table" and mode
                or FunctionsHandler.RaidController.Methods.GetRaidableFruit:Call()

            if not fruit
            or not tonumber(fruit.RaidPrice)
            or tonumber(fruit.RaidPrice) >= 1000000 then
                fruit = FunctionsHandler.RaidController.Methods.GetRaidableFruit:Call()
            end

            if not fruit
            or not tonumber(fruit.RaidPrice)
            or tonumber(fruit.RaidPrice) >= 1000000 then
                if beliCooldownText then
                    SetTask("SubTask", "Raid: Beli chip cooldown and no fruit under $1M")
                else
                    SetTask("SubTask", "No verified fruit under $1M for raid")
                end
                return
            end

            local loadKey = fruit.StorageKey or fruit.Name

            SetTask(
                "MainTask",
                "Raid: Fruit chip $" .. tostring(fruit.RaidPrice)
            )

            RaidState.FruitRetry = os.clock() + 12

            if not table.find(ScriptStorage.IgnoreStoreFruits, loadKey) then
                table.insert(ScriptStorage.IgnoreStoreFruits, loadKey)
            end

            pcall(function()
                Remotes.CommF_:InvokeServer("LoadFruit", loadKey)
            end)

            local toolName = FruitIdToName(loadKey)
            local loadDeadline = os.clock() + 6

            repeat
                task.wait(0.15)
            until ScriptStorage.Tools[toolName]
                or os.clock() >= loadDeadline

            local tradeOk, tradeResult = pcall(function()
                return Remotes.CommF_:InvokeServer("RaidsNpc", "Select", chipType)
            end)

            if tradeOk and tradeResult == 1 then
                local chipDeadline = os.clock() + 6

                repeat
                    task.wait(0.15)
                    pcall(RefreshInventory)
                    hasChip = FunctionsHandler.RaidController.Methods.HasChip:Call()
                until hasChip or os.clock() >= chipDeadline
            end

            local ignoreIndex = table.find(
                ScriptStorage.IgnoreStoreFruits,
                loadKey
            )

            if ignoreIndex then
                table.remove(ScriptStorage.IgnoreStoreFruits, ignoreIndex)
            end

            if not tradeOk or tradeResult ~= 1 then
                local physical = ScriptStorage.Tools[toolName]

                if physical then
                    pcall(function()
                        Remotes.CommF_:InvokeServer(
                            "StoreFruit",
                            loadKey,
                            physical
                        )
                    end)
                end

                if not tradeOk then
                    RaidState.FruitRetry = os.clock() + 3
                    SetTask("SubTask", "Raid: fruit trade request failed")
                elseif tradeResult == 0 then
                    RaidState.FruitRetry = os.clock() + 10
                    SetTask("SubTask", "Raid: server rejected fruit trade for level")
                elseif typeof(tradeResult) == "string" then
                    RaidState.FruitRetry = os.clock() + 5
                    SetTask("SubTask", "Raid: " .. tostring(tradeResult))
                else
                    RaidState.FruitRetry = os.clock() + 3
                    SetTask("SubTask", "Raid: unexpected fruit trade response")
                end

                return
            end

            if not hasChip then
                SetTask("SubTask", "Raid: fruit trade accepted, waiting for Special Microchip")
                return
            end
        end

        if not hasChip then
            SetTask("SubTask", "Raid chip not available")
            return
        end
    end

    local summonPosition = SeaIndex == 2
        and Vector3.new(-6438.74, 250.65, -4501.51)
        or Vector3.new(-5097.93, 316.45, -3142.67)

    local detector, main = RaidDetector()

    if SeaIndex == 3 then
        if detector and main and main:IsA("BasePart") then
            if not RaidMove(main.Position + Vector3.new(0, 3, 0), 12) then
                SetTask("MainTask", "Raid: Move to exact summon button")
                return
            end
        elseif not RaidMove(summonPosition, 18) then
            SetTask("MainTask", "Raid: Move to summon")
            return
        end
    end

    if not detector then
        pcall(function()
            workspace:RequestStreamAroundAsync(summonPosition, 2)
        end)
        SetTask("SubTask", "Loading exact RaidSummon2 button")
        return
    end

    RaidStopMotion(true)

    local accepted = false

    for attempt = 1, 3 do
        RaidState.LastClick = os.clock()
        SetTask(
            "MainTask",
            "Raid: Click RaidSummon2 [" .. tostring(attempt) .. "/3]"
        )

        pcall(function()
            fireclickdetector(detector)
        end)

        local acceptedDeadline = os.clock() + 3

        repeat
            task.wait(0.12)
            pcall(RefreshInventory)
            hasChip = FunctionsHandler.RaidController.Methods.HasChip:Call()
        until RaidTimerVisible()
            or not hasChip
            or os.clock() >= acceptedDeadline

        if RaidTimerVisible() or not hasChip then
            accepted = true
            break
        end

        task.wait(0.2)
    end

    if accepted then
        RaidState.Starting = true
        RaidState.StartedAt = os.time()
        SetTask("SubTask", "Raid click accepted; holding position")
    else
        RaidStopMotion(false)
        SetTask("SubTask", "Raid click not confirmed; retrying")
    end

end)

FunctionsHandler.CollectDrops:RegisterMethod("Refresh", function()
    if BuyingMelee then
        return
    end

    local fruitNames = {}

    for i in pairs(ScriptStorage.Backpack) do
        fruitNames[FruitIdToName(i)] = i
    end

    for _, fruit in ipairs(workspace:GetChildren()) do
        if string.find(fruit.Name, "Fruit")
        and not Players:FindFirstChild(fruit.Name)
        and fruit:FindFirstChild("Handle")
        and not fruitNames[tostring(fruit)]
        and not ScriptStorage.Backpack[FruitNameToId(tostring(fruit))] then
            FunctionsHandler.CollectDrops:Set("CurrentProgressLevel", fruit)
            return fruit
        end
    end
end)

FunctionsHandler.CollectDrops:RegisterMethod("Start", function()
    if BuyingMelee then
        return
    end

    local fruit = FunctionsHandler.CollectDrops:Get("CurrentProgressLevel")

    FunctionsHandler.CollectDrops:Set("CurrentProgressLevel", nil)

    if fruit then
        SetTask("MainTask", "Collecting Fruit: " .. tostring(fruit))
        local handle = fruit:FindFirstChild("Handle") or fruit:FindFirstChildWhichIsA("BasePart")
        if handle then
            TweenController.Create(handle.CFrame)
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root and (root.Position - handle.Position).Magnitude <= 12 and firetouchinterest then
                pcall(function()
                    firetouchinterest(root, handle, 0)
                    firetouchinterest(root, handle, 1)
                end)
            end
        end
    end
end)

SpecialItems = nil

FunctionsHandler.UtillyItemsActivitation:RegisterMethod("Refresh", function()
    if ScriptStorage.Tools["Hallow Essence"] then
        return "Hallow Essence"
    end

    if SeaIndex == 3 and not OwnsMelee("Dragon Talon")
    and (ScriptStorage.Tools["Fire Essence"] or ScriptStorage.Backpack["Fire Essence"]) then
        ForceToRollBone = false
        FunctionsHandler.UtillyItemsActivitation:Set("CurrentProgressLevel", "Uzoth")
        return "Uzoth"
    end

    if FunctionsHandler.Trevor:Get("IsCompleted") and not Storage:Get("SwanDefeated") then
        BossesOrderLevel["Don Swan"] = 1100
        if not table.find(BossesOrder, "Don Swan") then
            table.insert(BossesOrder, 1, "Don Swan")
        end
        if SeaIndex == 2 and (tonumber(ScriptStorage.PlayerData.Level) or 0) >= 1500
        and not ScriptStorage.Enemies["Don Swan"] then
            ScriptStorage.Hop("Hop for Don Swan")
        end
    end

    if not SpecialItems then
        SpecialItems = {}

        local removeList       = {}
        local iceAdmiralPassed = true

        if not ScriptStorage.Backpack.Rengoku then
            table.insert(SpecialItems, "Hidden Key")
            iceAdmiralPassed = false
        end

        if SeaIndex == 2 then
            local doorOpen = false

            pcall(function()
                doorOpen = IsDeathStepLibraryOpen()
            end)

            if not doorOpen then
                table.insert(SpecialItems, "Library Key")
                iceAdmiralPassed = false
            end
        end

        if iceAdmiralPassed then
            table.insert(removeList, "Awakened Ice Admiral")
        end

        local sharkResponse = not OwnsMelee("Sharkman Karate")
            and Remotes.CommF_:InvokeServer("BuySharkmanKarate", true)

        if sharkResponse == nil or typeof(sharkResponse) == "string" then
            table.insert(SpecialItems, "Water Key")
        else
            table.insert(removeList, "Tide Keeper")
        end

        local filtered = {}

        for _, name in ipairs(BossesOrderBase) do
            if not table.find(removeList, name) then
                table.insert(filtered, name)
            end
        end

        BossesOrder = filtered

    end

    for _, value in ipairs(SpecialItems) do
        if ScriptStorage.Tools[value] then
            FunctionsHandler.UtillyItemsActivitation:Set("CurrentProgressLevel", value)
            return value
        end
    end

    if not OwnsMelee("Electric Claw") then
        local ecData = MeleePrices["Electric Claw"]
        local electroMastery = GetMeleeMastery("Electro") or 0
        local electroNeed = 400

        if OwnsMelee("Electro") and electroMastery >= electroNeed then
            local able = ScriptStorage.ElectricClawStarted or CanAffordMelee(ecData)

            if able then
                if SeaIndex ~= 3 then
                    FunctionsHandler.UtillyItemsActivitation:Set("CurrentProgressLevel", "Travel Electric Claw")
                    return "Travel Electric Claw"
                end

                FunctionsHandler.UtillyItemsActivitation:Set("CurrentProgressLevel", "Previous Hero")
                return "Previous Hero"
            end

            ScriptStorage.MeleeNote = MissingCurrencyText(ecData, "Electric Claw")
        else
            ScriptStorage.MasteryTarget = "Electro"
            ScriptStorage.MeleeNote = "Electric Claw: Electric mastery ("
                .. tostring(electroMastery) .. "/" .. tostring(electroNeed) .. ")"
        end
    end

    if ScriptStorage.Tools["Red Key"] then
        FunctionsHandler.UtillyItemsActivitation:Set("CurrentProgressLevel", "Red Key")
        return "Red Key"
    end

    if SeaIndex == 3
    and not OwnsMelee("Dragon Talon") then
        if ScriptStorage.Tools["Fire Essence"] or ScriptStorage.Backpack["Fire Essence"] then
            ForceToRollBone = false
            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Fire Essence")
            FunctionsHandler.UtillyItemsActivitation:Set("CurrentProgressLevel", "Uzoth")
            return "Uzoth"
        end

        if os.time() - (ScriptStorage.DtProbeAt or 0) > 3 then
            ScriptStorage.DtProbeAt = os.time()

            local ok, r = pcall(function()
                return Remotes.CommF_:InvokeServer("BuyDragonTalon", true)
            end)

            ScriptStorage.DtFireGave = ok and r ~= nil and typeof(r) ~= "string"
        end

        if ScriptStorage.DtFireGave then
            ForceToRollBone = false
            if CanAffordMelee(MeleePrices["Dragon Talon"]) then
                FunctionsHandler.UtillyItemsActivitation:Set("CurrentProgressLevel", "Uzoth")
                return "Uzoth"
            end
            ScriptStorage.MeleeNote = MissingCurrencyText(
                MeleePrices["Dragon Talon"],
                "Dragon Talon"
            )
        end
    end
end)

FunctionsHandler.UtillyItemsActivitation:RegisterMethod("Start", function(itemType)
    if itemType == "Hallow Essence" then
        if SeaIndex ~= 3 then
            RequestTravelZou("Hallow Essence requires Sea 3")
            return
        end

        local map = workspace:FindFirstChild("Map")
        local castle = map and map:FindFirstChild("Haunted Castle")
        local summoner = castle and castle:FindFirstChild("Summoner")
        local detection = summoner and summoner:FindFirstChild("Detection")
        local target = detection and detection.CFrame or CFrame.new(-8932.86, 142.88, 6063.31)

        SetTask("MainTask", "Hallow Essence: Summon Soul Reaper")
        FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Hallow Essence")

        if CaculateDistance(target) > 12 then
            TweenController.Create(target * CFrame.new(0, 2.15, 0))
            return
        end

        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root and detection then
            root.CFrame = detection.CFrame * CFrame.new(0, 2.15, 0)
            if firetouchinterest then
                pcall(function()
                    firetouchinterest(root, detection, 0)
                    firetouchinterest(root, detection, 1)
                end)
            end
            local essence = character:FindFirstChild("Hallow Essence")
            if essence then
                essence:Activate()
            end
        end
    elseif itemType == "Hidden Key" then
        pcall(function()
            Remotes.CommF_:InvokeServer("OpenRengoku")
        end)
    elseif itemType == "Water Key" then
        FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Water Key")

        if LocalPlayer.Backpack:FindFirstChild("Water Key") then
            BuyMeleeTween("SharkmanKarate", FindNPC("Sharkman Teacher", true))
        end

        pcall(function()
            Remotes.CommF_:InvokeServer("BuySharkmanKarate", true)
        end)
        pcall(function()
            Remotes.CommF_:InvokeServer("BuySharkmanKarate")
        end)
    elseif itemType == "Library Key" then
        pcall(function()
            Remotes.CommF_:InvokeServer("OpenLibrary")
        end)
        ScriptStorage.UnlockedDeathStep = true
        UnlockProbeAt["Death Step"] = 0
        pcall(function()
            local door = workspace.Map.IceCastle.Hall.LibraryDoor:FindFirstChild("PhoeyuDoor")

            if door then
                door:Destroy()
            end
        end)
    elseif itemType == "Red Key" then
        pcall(function()
            Remotes.CommF_:InvokeServer("CakeScientist", "Check")
        end)

        if ScriptStorage.Tools["Red Key"] then
            ScriptStorage.Tools["Red Key"]:Destroy()
        end
    elseif itemType == "Travel Electric Claw" then
        SetTask("MainTask", "Electric Claw: Travel Sea 3")
        RequestTravelZou("Electric Claw requires Sea 3")
    elseif itemType == "Previous Hero" then
        SetTask("MainTask", "Buying Melee: Electric Claw")

        if OwnsMelee("Electric Claw") then
            ScriptStorage.ElectricClawStarted = nil
            return
        end

        local electroMastery = GetMeleeMastery("Electro") or 0

        if not OwnsMelee("Electro") or electroMastery < 400 then
            ScriptStorage.ElectricClawStarted = nil
            ScriptStorage.MasteryTarget = "Electro"
            SetTask(
                "SubTask",
                "Electric Claw: farm Electric mastery ("
                    .. tostring(electroMastery) .. "/400)"
            )
            EquipMeleeForProgress()
            return
        end

        local ecData = MeleePrices["Electric Claw"]
        local affordable, missingCurrency, missingAmount = CanAffordMelee(ecData)

        if not affordable then
            ScriptStorage.ElectricClawStarted = nil
            SetTask(
                "SubTask",
                "Electric Claw: need "
                    .. tostring(missingCurrency) .. " "
                    .. tostring(missingAmount)
            )
            return
        end

        local probeOk, probeResult = pcall(function()
            return Remotes.CommF_:InvokeServer("BuyElectricClaw", true)
        end)

        if not probeOk or probeResult == nil then
            ScriptStorage.ElectricClawStarted = nil
            SetTask("SubTask", "Electric Claw: probe failed, retry")
            return
        end

        if typeof(probeResult) == "string" then
            ScriptStorage.ElectricClawStarted = nil
            SetTask("SubTask", "Electric Claw: " .. tostring(probeResult))
            return
        end

        if probeResult == 3 then
            ScriptStorage.ElectricClawStarted = nil
            ScriptStorage.MasteryTarget = "Electro"
            SetTask("SubTask", "Electric Claw: Electric mastery is not 400 yet")
            EquipMeleeForProgress()
            return
        end

        if probeResult == 4 then
            SetTask("SubTask", "Electric Claw: start 30-second Mansion challenge")
            ScriptStorage.ElectricClawStarted = true

            local startedOk = pcall(function()
                Remotes.CommF_:InvokeServer("BuyElectricClaw", "Start")
            end)

            if not startedOk then
                ScriptStorage.ElectricClawStarted = nil
                SetTask("SubTask", "Electric Claw: cannot start challenge, retry")
                return
            end

            local mansionTarget = CFrame.new(-12548, 332.378, -7617)
            local mansionDeadline = os.clock() + 25

            SetTask("SubTask", "Electric Claw: bypass/tween to Mansion")

            repeat
                local character = LocalPlayer.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local root = character and character:FindFirstChild("HumanoidRootPart")

                if humanoid and humanoid.Health > 0 and root then
                    TweenController.Create(mansionTarget)
                end

                task.wait(0.1)
            until CaculateDistance(mansionTarget) <= 12
                or os.clock() >= mansionDeadline

            if CaculateDistance(mansionTarget) > 18 then
                ScriptStorage.ElectricClawStarted = nil
                SetTask("SubTask", "Electric Claw: failed to reach Mansion in time")
                return
            end

            task.wait(0.8)

            local checkOk, checkResult = pcall(function()
                return Remotes.CommF_:InvokeServer("BuyElectricClaw", true)
            end)

            if not checkOk or checkResult == 4 then
                ScriptStorage.ElectricClawStarted = nil
                SetTask("SubTask", "Electric Claw: challenge not confirmed, retry")
                return
            end
        end

        local npc = FindNPC("Previous Hero", true)

        SetTask("SubTask", "Electric Claw: return to Previous Hero")

        local reached = BuyMeleeTween("ElectricClaw", npc)

        if not reached then
            ScriptStorage.ElectricClawStarted = nil
            SetTask("SubTask", "Electric Claw: cannot reach Previous Hero, retry")
            return
        end

        task.wait(0.3)
        pcall(RefreshMeleeData)

        if OwnsMelee("Electric Claw") then
            ScriptStorage.ElectricClawStarted = nil
            ScriptStorage.MasteryTarget = nil
            ScriptStorage.EquipExactMeleeTool("Electric Claw")
            SetTask("SubTask", "Electric Claw: bought")
            RefreshMelees()
        else
            ScriptStorage.ElectricClawStarted = nil
            SetTask("SubTask", "Electric Claw: buy failed, retry")
        end
    elseif itemType == "Uzoth" then
        if OwnsMelee("Dragon Talon") then
            ForceToRollBone = false
            ScriptStorage.RollFor = nil
            return
        end

        local hasFireEssence = ScriptStorage.Tools["Fire Essence"]
            or ScriptStorage.Backpack["Fire Essence"]
        local deliveringFireEssence = hasFireEssence
            and not ScriptStorage.DtFireGave

        if not deliveringFireEssence then
            if not ScriptStorage.DtFireGave then
                local ok, result = pcall(function()
                    return Remotes.CommF_:InvokeServer("BuyDragonTalon", true)
                end)

                if ok and result ~= nil and typeof(result) ~= "string" then
                    ScriptStorage.DtFireGave = true
                else
                    ForceToRollBone = true
                    ScriptStorage.RollFor = "Dragon Talon"
                    SetTask("SubTask", "Dragon Talon: waiting for Fire Essence")
                    return
                end
            end

            if not ScriptStorage.DtFireGave then
                ForceToRollBone = true
                ScriptStorage.RollFor = "Dragon Talon"
                SetTask("SubTask", "Dragon Talon: waiting for Fire Essence")
                return
            end

            if not CanAffordMelee(MeleePrices["Dragon Talon"]) then
                ScriptStorage.MeleeNote = MissingCurrencyText(
                    MeleePrices["Dragon Talon"],
                    "Dragon Talon"
                )
                return
            end
        end

        ForceToRollBone = false
        ScriptStorage.RollFor = nil

        if deliveringFireEssence then
            SetTask("SubTask", "Dragon Talon: taking Fire Essence to Uzoth")
            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Fire Essence")
        else
            SetTask("SubTask", "Dragon Talon: moving to Uzoth to buy")
        end

        local uzoth = FindNPC("Uzoth", true)
        local uzothCFrame = GetMeleeSellerTarget("Dragon Talon", uzoth)

        if not uzothCFrame then
            SetTask("SubTask", "Dragon Talon: Uzoth target unavailable, retry")
            return
        end

        local moveDeadline = os.clock() + 20

        repeat
            local character = LocalPlayer.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local root = character and character:FindFirstChild("HumanoidRootPart")

            if humanoid and humanoid.Health > 0 and root then
                if deliveringFireEssence then
                    FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Fire Essence")
                end

                TweenController.Create(uzothCFrame + Vector3.new(0, 2, 3))
            end

            task.wait(0.15)
        until CaculateDistance(uzothCFrame) <= 10 or os.clock() >= moveDeadline

        if CaculateDistance(uzothCFrame) > 15 then
            SetTask("SubTask", "Dragon Talon: cannot reach Uzoth, retry")
            return
        end

        if deliveringFireEssence then
            FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Fire Essence")
            task.wait(0.2)
        end

        local probeOk, probeResult = pcall(function()
            return Remotes.CommF_:InvokeServer("BuyDragonTalon", true)
        end)
        local fireEssenceGiven = probeOk
            and probeResult ~= nil
            and typeof(probeResult) ~= "string"

        if fireEssenceGiven then
            ScriptStorage.DtFireGave = true
        end

        task.wait(0.35)
        pcall(RefreshInventory)

        if ScriptStorage.Tools["Dragon Talon"] or OwnsMelee("Dragon Talon") then
            ScriptStorage.EquipExactMeleeTool("Dragon Talon")
            ForceToRollBone = false
            ScriptStorage.RollFor = nil
            SetTask("SubTask", "Dragon Talon: already owned")
            RefreshMelees()
            return
        end

        if not fireEssenceGiven then
            if hasFireEssence then
                SetTask("SubTask", "Dragon Talon: Fire Essence delivery failed, retrying")
            else
                ForceToRollBone = true
                ScriptStorage.RollFor = "Dragon Talon"
                SetTask(
                    "SubTask",
                    "Dragon Talon: Fire Essence was not confirmed, finding another"
                )
            end

            if typeof(probeResult) == "string" then
                ScriptStorage.MeleeNote = tostring(probeResult)
            end

            return
        end

        if deliveringFireEssence then
            SetTask("SubTask", "Dragon Talon: Fire Essence delivered")
        end

        local buyOk, buyResult = pcall(function()
            return Remotes.CommF_:InvokeServer("BuyDragonTalon")
        end)

        task.wait(0.45)
        pcall(RefreshInventory)

        if ScriptStorage.Tools["Dragon Talon"] or OwnsMelee("Dragon Talon") then
            ScriptStorage.EquipExactMeleeTool("Dragon Talon")
            ForceToRollBone = false
            ScriptStorage.RollFor = nil
            SetTask("SubTask", "Dragon Talon: bought")
            RefreshMelees()
        elseif not buyOk then
            SetTask("SubTask", "Dragon Talon: buy remote failed, retry")
        elseif buyResult == 0 then
            SetTask("SubTask", "Dragon Talon: not enough Beli or Fragments")
        elseif buyResult == 2 then
            SetTask("SubTask", "Dragon Talon: already learned, refreshing inventory")
            pcall(RefreshMelees)
        elseif buyResult == 3 then
            ScriptStorage.MasteryTarget = "Dragon Claw"
            SetTask("SubTask", "Dragon Talon: Dragon Breath mastery is not 400")
        elseif typeof(buyResult) == "string" then
            SetTask("SubTask", "Dragon Talon: " .. tostring(buyResult))
        else
            SetTask("SubTask", "Dragon Talon: buy failed, retry")
        end

    end

    SpecialItems = nil
end)

FunctionsHandler.Trevor:RegisterMethod("GetFruit", function()
    local prices = FunctionsHandler.Trevor:Get("FruitPrices")
    local pricesAt = tonumber(FunctionsHandler.Trevor:Get("FruitPricesAt")) or 0

    if type(prices) ~= "table" or os.clock() - pricesAt >= 30 then
        local ok, serverFruits = pcall(function()
            return Remotes.CommF_:InvokeServer("GetFruits")
        end)

        if ok and type(serverFruits) == "table" then
            local newPrices = {}

            for _, info in pairs(serverFruits) do
                if type(info) == "table" and info.Name and tonumber(info.Price) then
                    newPrices[tostring(info.Name)] = tonumber(info.Price)
                end
            end

            if next(newPrices) then
                prices = newPrices
                FunctionsHandler.Trevor:Set("FruitPrices", prices)
                FunctionsHandler.Trevor:Set("FruitPricesAt", os.clock())
            end
        end
    end

    local selected = nil
    local selectedPrice = nil

    for _, fruit in pairs(ScriptStorage.Backpack) do
        if fruit.Type == "Blox Fruit" and (tonumber(fruit.Count) or 0) > 0 then
            local key = tostring(fruit.StorageKey or fruit.Name or "")
            local price = type(prices) == "table" and tonumber(prices[key]) or nil

            if price and price >= 1000000 and (not selectedPrice or price < selectedPrice) then
                selected = fruit
                selectedPrice = price
            end
        end
    end

    if selected then
        selected.TrevorPrice = selectedPrice
    end

    return selected
end)

FunctionsHandler.Trevor:RegisterMethod("Refresh", function()
    if FunctionsHandler.Trevor:Get("IsCompleted") then
        return
    end

    if os.time() - StartTime < 1 then
        return
    end

    if SeaIndex ~= 2 or (tonumber(ScriptStorage.PlayerData.Level) or 0) < 1500 then
        return
    end

    local result = Remotes.CommF_:InvokeServer("TalkTrevor", "1")

    if result == 0 then
        FunctionsHandler.Trevor:Set("IsCompleted", true)
        FunctionsHandler.Trevor:Set("Fruit", nil)
        FunctionsHandler.Trevor:Set("FruitHopAt", 0)
        return
    end

    local fruit = FunctionsHandler.Trevor.Methods.GetFruit:Call()

    if fruit then
        FunctionsHandler.Trevor:Set("Fruit", fruit)
        FunctionsHandler.Trevor:Set("FruitHopAt", 0)
        return fruit
    end

    local hopAt = tonumber(FunctionsHandler.Trevor:Get("FruitHopAt")) or 0

    if hopAt <= 0 then
        hopAt = os.clock() + 3
        FunctionsHandler.Trevor:Set("FruitHopAt", hopAt)
    end

    if os.clock() < hopAt then
        FunctionsHandler.Trevor:Set("Fruit", "__WAIT_TREVOR_FRUIT__")
        return "__WAIT_TREVOR_FRUIT__"
    end

    FunctionsHandler.Trevor:Set("Fruit", "__HOP_FOR_TREVOR_FRUIT__")
    return "__HOP_FOR_TREVOR_FRUIT__"
end)

FunctionsHandler.Trevor:RegisterMethod("Start", function()
    local fruit = FunctionsHandler.Trevor:Get("Fruit")

    FunctionsHandler.Trevor:Set("Fruit", nil)

    if fruit == "__WAIT_TREVOR_FRUIT__" then
        SetTask("MainTask", "Sea 3 Priority: Trevor")
        SetTask("SubTask", "Waiting for Fruit >= $1M")
        return
    end

    if fruit == "__HOP_FOR_TREVOR_FRUIT__" then
        FunctionsHandler.Trevor:Set("FruitHopAt", 0)
        SetTask("MainTask", "Sea 3 Priority: Trevor")
        SetTask("SubTask", "No Fruit >= $1M - hopping")
        ScriptStorage.Hop("Trevor: Find Fruit >= 1M")
        return
    end

    if not fruit then
        return
    end

    local loadKey = fruit.StorageKey or fruit.Name

    if not table.find(ScriptStorage.IgnoreStoreFruits, loadKey) then
        table.insert(ScriptStorage.IgnoreStoreFruits, loadKey)
    end

    pcall(function()
        Remotes.CommF_:InvokeServer("LoadFruit", loadKey)
    end)

    task.wait()

    FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call(FruitIdToName(loadKey))

    Remotes.CommF_:InvokeServer("TalkTrevor", "1")
    Remotes.CommF_:InvokeServer("TalkTrevor", "2")
    Remotes.CommF_:InvokeServer("TalkTrevor", "3")
    task.wait(0.3)

    local result = Remotes.CommF_:InvokeServer("TalkTrevor", "1")
    FunctionsHandler.Trevor:Set("IsCompleted", result == 0)

    if not FunctionsHandler.Trevor:Get("IsCompleted") then
        FunctionsHandler.Trevor:Set("FruitHopAt", os.clock() + 3)
    end
end)

FunctionsHandler.DonSwanTask:RegisterMethod("Refresh", function()
    if SeaIndex ~= 2 or (tonumber(ScriptStorage.PlayerData.Level) or 0) < 1500 then
        return
    end

    local progress = FunctionsHandler.ThirdSeaPuzzle:Get("Progress")

    if progress == 0 or progress == 1 then
        return
    end

    if not FunctionsHandler.Trevor:Get("IsCompleted") then
        return
    end

    local enemies = workspace:FindFirstChild("Enemies")
    local boss = enemies and enemies:FindFirstChild("Don Swan")
        or ReplicatedStorage:FindFirstChild("Don Swan")
    local humanoid = boss and boss:FindFirstChildOfClass("Humanoid")
    local root = boss and boss:FindFirstChild("HumanoidRootPart")

    if boss and humanoid and root and humanoid.Health > 0 then
        return boss
    end

    if os.time() - StartTime < 5 then
        return "WaitBoss"
    end

    return "Hop"
end)

FunctionsHandler.DonSwanTask:RegisterMethod("Start", function(action)
    if typeof(action) == "Instance" then
        SetTask("MainTask", "Sea 3 Priority: Don Swan")
        SetTask("SubTask", "Attacking Don Swan")
        CombatController.Attack("Don Swan")
        return
    end

    if action == "WaitBoss" then
        SetTask("MainTask", "Sea 3 Priority: Don Swan")
        SetTask("SubTask", "Waiting boss replication before hop")
        task.wait(0.25)
        return
    end

    if action == "Hop" then
        SetTask("MainTask", "Sea 3 Priority: Don Swan")
        SetTask("SubTask", "Don Swan not found - hopping")
        ScriptStorage.Hop("Hop for Don Swan")
    end
end)

FunctionsHandler.ThirdSeaPuzzle:RegisterMethod("Refresh", function()
    if (tonumber(ScriptStorage.PlayerData.Level) or 0) < 1500 or SeaIndex ~= 2 then
        return
    end

    if os.clock() - (FunctionsHandler.ThirdSeaPuzzle:Get("CheckAt") or 0) >= 2 then
        local progress = Remotes.CommF_:InvokeServer("ZQuestProgress", "Check")

        FunctionsHandler.ThirdSeaPuzzle:Set("Progress", progress)
        FunctionsHandler.ThirdSeaPuzzle:Set("CheckAt", os.clock())

        if progress == 1 then
            FunctionsHandler.ThirdSeaPuzzle:Set("State", "Travel")
        elseif progress == 0 then
            FunctionsHandler.ThirdSeaPuzzle:Set("State", "Puzzle")
        else
            FunctionsHandler.ThirdSeaPuzzle:Set("State", nil)
        end
    end

    return FunctionsHandler.ThirdSeaPuzzle:Get("State")
end)

FunctionsHandler.ThirdSeaPuzzle:RegisterMethod("Start", function(state)
    state = state or FunctionsHandler.ThirdSeaPuzzle:Get("State")

    if not state then
        return
    end

    if state == "Travel" then
        SetTask("MainTask", "Sea 3 Priority: Travel")
        SetTask("SubTask", "Checking Sea 3 access")

        local canTravel = Remotes.CommF_:InvokeServer("ZQuestProgress", "Zou")

        if canTravel == 0 then
            SetTask("SubTask", "Traveling to Sea 3")
            RequestTravelZou("Third Sea progression")
        else
            FunctionsHandler.ThirdSeaPuzzle:Set("CheckAt", 0)
        end

        return
    end

    if state ~= "Puzzle" then
        return
    end

    local beganAt = FunctionsHandler.ThirdSeaPuzzle:Get("BeganAt") or 0

    if beganAt == 0 then
        FunctionsHandler.ThirdSeaPuzzle:Set("BeganAt", os.time())
        SetTask("MainTask", "Sea 3 Priority: Third Sea Puzzle")
        SetTask("SubTask", "Starting rip_indra quest")
        Remotes.CommF_:InvokeServer("ZQuestProgress", "Begin")
        return
    end

    local enemies = workspace:FindFirstChild("Enemies")
    local indra = enemies and enemies:FindFirstChild("rip_indra")
    local humanoid = indra and indra:FindFirstChildOfClass("Humanoid")

    if indra and humanoid and humanoid.Health > 0 then
        SetTask("MainTask", "Sea 3 Priority: rip_indra")
        SetTask("SubTask", "Attacking rip_indra")
        CombatController.Attack("rip_indra")
        return
    end

    if os.time() - beganAt >= 30 then
        FunctionsHandler.ThirdSeaPuzzle:Set("BeganAt", os.time())
        SetTask("MainTask", "Sea 3 Priority: rip_indra")
        SetTask("SubTask", "rip_indra not found - hopping")
        ScriptStorage.Hop("Third Sea Puzzle")
    end
end)

FunctionsHandler.Yama:RegisterMethod("Refresh", function()
    if SeaIndex ~= 3 or ScriptStorage.Backpack.Yama then
        return
    end

    local checkedAt = FunctionsHandler.Yama:Get("CheckedAt") or 0
    if os.time() - checkedAt >= 10 then
        FunctionsHandler.Yama:Set("CheckedAt", os.time())
        local count = tonumber(Remotes.CommF_:InvokeServer("EliteHunter", "Progress")) or 0
        FunctionsHandler.Yama:Set("EliteCount", count)
    end

    return (FunctionsHandler.Yama:Get("EliteCount") or 0) >= 30
end)

FunctionsHandler.Yama:RegisterMethod("Start", function()
    local target = CFrame.new(5251.9, 37.18, 453.6)
    local map = workspace:FindFirstChild("Map")
    local waterfall = map and map:FindFirstChild("Waterfall")
    local katana = waterfall and waterfall:FindFirstChild("SealedKatana")
    local hitbox = katana and katana:FindFirstChild("Hitbox")
    local detector = hitbox and hitbox:FindFirstChildOfClass("ClickDetector")

    SetTask("MainTask", "Yama: Elite 30/30")

    if not detector then
        pcall(function()
            workspace:RequestStreamAroundAsync(target.Position, 2)
        end)
        TweenController.Create(target)
        return
    end

    local detectorCF = detector.Parent and detector.Parent:IsA("BasePart")
        and detector.Parent.CFrame or target

    if CaculateDistance(detectorCF) > 15 then
        TweenController.Create(detectorCF + Vector3.new(0, 3, 0))
        return
    end

    pcall(function()
        fireclickdetector(detector)
    end)
    task.wait(0.5)
    pcall(RefreshInventory)
end)

ScriptStorage.PirateRaidRuntime = ScriptStorage.PirateRaidRuntime or {
    CastlePosition = Vector3.new(-5543.53, 313.80, -2964.26),
    ActiveRadius = 900,
    Timeout = 120,
    TextConnections = setmetatable({}, { __mode = "k" }),
    Hooks = { Listeners = {} },
    LogCache = {},
}

function ScriptStorage.SetPirateRaidActive()
    if SeaIndex == 3 then
        FunctionsHandler.PirateRaid:Set("Senque", os.time())
    end
end

function ScriptStorage.ClearPirateRaidActive()
    FunctionsHandler.PirateRaid:Set("Senque", 0)
end

function ScriptStorage.GetPirateRaidEnemy()
    local enemies = workspace:FindFirstChild("Enemies")

    if not enemies then
        return nil
    end

    local runtime = ScriptStorage.PirateRaidRuntime
    local character = LocalPlayer.Character
    local playerRoot = character and character:FindFirstChild("HumanoidRootPart")
    local selected = nil
    local selectedDistance = math.huge

    for _, mon in ipairs(enemies:GetChildren()) do
        local humanoid = mon:FindFirstChildOfClass("Humanoid")
        local root = mon:FindFirstChild("HumanoidRootPart")

        if humanoid and humanoid.Health > 0 and root then
            local castleDistance = (root.Position - runtime.CastlePosition).Magnitude

            if castleDistance <= runtime.ActiveRadius then
                local distance = playerRoot
                    and (root.Position - playerRoot.Position).Magnitude
                    or castleDistance

                if distance < selectedDistance then
                    selected = mon
                    selectedDistance = distance
                end
            end
        end
    end

    return selected
end

FunctionsHandler.PirateRaid:RegisterMethod("Refresh", function()
    local senque = tonumber(FunctionsHandler.PirateRaid:Get("Senque")) or 0

    if senque <= 0 then
        return
    end

    if SeaIndex ~= 3 then
        ScriptStorage.ClearPirateRaidActive()
        return
    end

    if os.time() - senque > ScriptStorage.PirateRaidRuntime.Timeout then
        ScriptStorage.ClearPirateRaidActive()
        return
    end

    return true
end)

FunctionsHandler.PirateRaid:RegisterMethod("Start", function()
    if BuyingMelee then
        return
    end

    local mon = ScriptStorage.GetPirateRaidEnemy()

    if mon then
        SetTask("MainTask", "Pirate Raid: " .. mon.Name)
        CombatController.Attack(mon.Name)
        return
    end

    local castlePosition = ScriptStorage.PirateRaidRuntime.CastlePosition
    local distance = CaculateDistance(castlePosition)

    if distance > 80 then
        SetTask("MainTask", "Pirate Raid: Move")
        SetTask("SubTask", "Moving to Castle on the Sea")
        TweenController.Create(castlePosition)
        return
    end

    SetTask("MainTask", "Pirate Raid: Waiting")
    SetTask("SubTask", "Waiting for pirate enemies")
end)


SOUL_GUITAR_SWAMP_POS = Vector3.new(-10145, 147, 5955)
SOUL_GUITAR_SWAMP_TWEEN = CFrame.new(-10160, 170, 5930)
SOUL_GUITAR_ANCHOR = CFrame.new(SOUL_GUITAR_SWAMP_POS)
SoulGuitarLastHopAt = 0

local function HasSoulGuitar()
    return ScriptStorage.Backpack["Soul Guitar"] ~= nil
        or ScriptStorage.Backpack["Skull Guitar"] ~= nil
        or ScriptStorage.Tools["Soul Guitar"] ~= nil
        or ScriptStorage.Tools["Skull Guitar"] ~= nil
end

local function IsSoulGuitarEnabled()
    local a = Config.Configuration and Config.Configuration.GetSoulGuitar
    local b = Config.Items and Config.Items.SoulGuitar
    local enabled = a == true or b == true
    if not enabled then return false end
    return (tonumber(ScriptStorage.PlayerData.Level) or 0) >= 2500
end

local function CheckMoon()
    local tex = ((SeaIndex == 1 or SeaIndex == 3) and ((Lighting:FindFirstChild("Sky") and Lighting.Sky.MoonTextureId) or (Lighting:FindFirstChild("Space_Skybox") and Lighting.Space_Skybox.MoonTextureId)) or (SeaIndex == 2 and Lighting:FindFirstChild("FantasySky") and Lighting.FantasySky.MoonTextureId) or "")
    tex = tostring(tex):gsub("rbxassetid://", "http://www.roblox.com/asset/?id=")
    return ({
        ["http://www.roblox.com/asset/?id=15493317929"] = "Blue Moon",
        ["http://www.roblox.com/asset/?id=9709149431"] = "8/8",
        ["http://www.roblox.com/asset/?id=9709149052"] = "7/8",
        ["http://www.roblox.com/asset/?id=9709143733"] = "6/8",
        ["http://www.roblox.com/asset/?id=9709150401"] = "5/8",
        ["http://www.roblox.com/asset/?id=9709135895"] = "4/8",
        ["http://www.roblox.com/asset/?id=9709150086"] = "2/8",
        ["http://www.roblox.com/asset/?id=9709139597"] = "1/8",
        ["http://www.roblox.com/asset/?id=9709149680"] = "0/8",
    })[tex] or "nil"
end

local function GetHauntedCastleCFrame()
    local map = workspace:FindFirstChild("Map")
    local castle = map and map:FindFirstChild("Haunted Castle")
    if castle and castle.GetPivot then
        local ok, cf = pcall(function() return castle:GetPivot() end)
        if ok and typeof(cf) == "CFrame" then return cf end
    end
    local origin = workspace:FindFirstChild("_WorldOrigin")
    local loc = origin and origin:FindFirstChild("Locations") and origin.Locations:FindFirstChild("Haunted Castle")
    if loc and loc:IsA("BasePart") then return loc.CFrame end
    return CFrame.new(-9513, 142, 5828)
end

local function FindGravestone()
    local w = workspace:FindFirstChild("NPCs")
    local g = w and w:FindFirstChild("Gravestone")
    if g then return g end
    local r = ReplicatedStorage:FindFirstChild("NPCs")
    return r and r:FindFirstChild("Gravestone") or nil
end

local function CountLivingZombieAtAnchor(radius)
    radius = radius or 60
    local params = OverlapParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    local enemiesFolder = workspace:FindFirstChild("Enemies")
    if not enemiesFolder then return 0 end
    params.FilterDescendantsInstances = {enemiesFolder}
    local parts = workspace:GetPartBoundsInRadius(SOUL_GUITAR_SWAMP_POS, radius, params)
    local seen = {}
    local count = 0
    for _, part in ipairs(parts) do
        if part.Name == "HumanoidRootPart" and part.Parent and part.Parent.Name == "Living Zombie" then
            local mob = part.Parent
            if not seen[mob] and IsMobAlive(mob) and not IsIgnoredBringMob(mob) then
                seen[mob] = true
                count = count + 1
            end
        end
    end
    return count, seen
end

local function FindNearestLivingZombie(dist)
    dist = dist or math.huge
    local best, bestDist = nil, math.huge
    for _, mob in ipairs(workspace.Enemies:GetChildren()) do
        if mob.Name == "Living Zombie" and IsMobAlive(mob) and not IsIgnoredBringMob(mob) then
            local hrp = mob:FindFirstChild("HumanoidRootPart")
            if hrp and isnetworkowner(hrp) then
                local d = CaculateDistance(hrp.CFrame)
                if d < bestDist and d <= dist then
                    best, bestDist = mob, d
                end
            end
        end
    end
    return best
end

local function HasAnyLivingZombieNear(dist)
    dist = dist or 200
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    for _, mob in ipairs(workspace.Enemies:GetChildren()) do
        if mob.Name == "Living Zombie" and IsMobAlive(mob) then
            local mhrp = mob:FindFirstChild("HumanoidRootPart")
            if mhrp and (mhrp.Position - hrp.Position).Magnitude <= dist then
                return true
            end
        end
    end
    return false
end

FunctionsHandler.SoulGuitar:RegisterMethod("Refresh", function()
    if not IsSoulGuitarEnabled() then return nil end
    if HasSoulGuitar() then return nil end
    if SeaIndex ~= 3 then return nil end
    local ok, soul = pcall(function() return Remotes.CommF_:InvokeServer("GuitarPuzzleProgress", "Check") end)
    if not ok then return nil end
    if soul and soul.Pipes then return "Buy" end

    return soul
end)

FunctionsHandler.SoulGuitar:RegisterMethod("Start", function(soul)
    if not IsSoulGuitarEnabled() then return end
    if HasSoulGuitar() then return end
    local isBuy = soul == "Buy"
    if not isBuy and type(soul) ~= "table" and soul ~= nil then return end

    if soul == nil then
        local moon = CheckMoon()
        local clock = Lighting.ClockTime
        local isFull = moon == "8/8" or moon == "Blue Moon"

        if LocalPlayer:GetAttribute("CurrentLocation") ~= "Haunted Castle" then
            SetTask("MainTask", "Soul Guitar: Travel Haunted Castle")
            SetTask("SubTask", "Pray step - moving to Haunted Castle")
            TweenController.Create(GetHauntedCastleCFrame() * CFrame.new(0, 325, 350))
            return
        end
        if not (isFull and (clock >= 12 or clock < 6)) then
            if os.clock() - SoulGuitarLastHopAt > 15 then
                SoulGuitarLastHopAt = os.clock()
                SetTask("SubTask", "Hop for Full Moon (" .. tostring(moon) .. ")")
                ScriptStorage.Hop("SoulGuitar Full Moon")
            end
            return
        end
        pcall(function() require(ReplicatedStorage:WaitForChild("DialogueController")):Close() end)
        local g = FindGravestone()
        local gh = g and g:FindFirstChild("HumanoidRootPart")
        if g and gh then
            local d = CaculateDistance(gh.CFrame)
            if d > 10 then
                SetTask("MainTask", "Soul Guitar: Pray")
                SetTask("SubTask", "Moving to Gravestone (" .. moon .. ")")
                TweenController.Create(gh.CFrame)
                return
            else
                SetTask("SubTask", "Praying at Gravestone")
                pcall(function() Remotes.CommF_:InvokeServer("gravestoneEvent", 2, true) end)
                task.wait(0.6)
                return
            end
        else
            SetTask("SubTask", "Gravestone not found - waiting")
            return
        end
    end

    if isBuy then
        SetTask("MainTask", "Soul Guitar: Buy")
        SetTask("SubTask", "Buying Soul Guitar")
        pcall(function() Remotes.CommF_:InvokeServer("soulGuitarBuy") end)
        task.wait(0.6)
        return
    end
    if LocalPlayer:GetAttribute("CurrentLocation") ~= "Haunted Castle" then
        SetTask("MainTask", "Soul Guitar: Travel Haunted Castle")
        TweenController.Create(GetHauntedCastleCFrame() * CFrame.new(0, 325, 350))
        return
    end
    pcall(function() require(ReplicatedStorage:WaitForChild("DialogueController")):Close() end)
    if soul.Swamp == nil or soul.Swamp == false then
        SetTask("MainTask", "Soul Guitar: Swamp")

        TweenController.Create(SOUL_GUITAR_SWAMP_TWEEN)

        local bringStart = os.clock()
        local timeout = 45
        local gotSix = false
        while os.clock() - bringStart < timeout do
            if HasSoulGuitar() then return end

            local ok2, cur = pcall(function() return Remotes.CommF_:InvokeServer("GuitarPuzzleProgress", "Check") end)
            if ok2 and cur and cur.Swamp then gotSix = true break end
            local cnt = CountLivingZombieAtAnchor(60)
            SetTask("SubTask", "Swamp gather 6/6: " .. tostring(cnt) .. "/6")
            if cnt >= 6 then gotSix = true break end
            local z = FindNearestLivingZombie(600)
            if z then
                local hrp = z:FindFirstChild("HumanoidRootPart")
                local hum = z:FindFirstChildOfClass("Humanoid")
                if hrp and hum then
                    pcall(function() hum.WalkSpeed = 100 end)
                    CombatController.Grab(z, SOUL_GUITAR_ANCHOR)
                end
            else

                task.wait(0.4)
            end
            task.wait(0.15)
        end
        if not gotSix then
            local cnt = CountLivingZombieAtAnchor(60)
            if cnt < 6 then
                SetTask("SubTask", "Swamp only " .. cnt .. "/6 - retry/hop soon")
                if os.clock() - SoulGuitarLastHopAt > 40 and cnt <= 2 then
                    SoulGuitarLastHopAt = os.clock()
                    ScriptStorage.Hop("SoulGuitar Swamp stuck")
                end
                return
            end
        end

        SetTask("SubTask", "Swamp kill phase")
        local killDeadline = os.clock() + 90
        while os.clock() < killDeadline do
            if HasSoulGuitar() then return end
            local ok3, cur3 = pcall(function() return Remotes.CommF_:InvokeServer("GuitarPuzzleProgress", "Check") end)
            if ok3 and cur3 and cur3.Swamp then break end
            if not HasAnyLivingZombieNear(200) then break end
            local target = FindNearestLivingZombie(350)
            if not target then

                local _, seen = CountLivingZombieAtAnchor(65)
                for mob in pairs(seen) do target = mob break end
            end
            if not target then task.wait(0.3) break end
            local mhrp = target:FindFirstChild("HumanoidRootPart")
            local mhum = target:FindFirstChildOfClass("Humanoid")
            if not mhrp or not mhum or mhum.Health <= 0 then task.wait(0.1) else
                local attackPos = mhrp.Position + Vector3.new(0, 30, 0)
                TweenController.Create(CFrame.new(attackPos))

                CombatController.Grab(target, SOUL_GUITAR_ANCHOR)
                if FunctionsHandler.LocalPlayerController and FunctionsHandler.LocalPlayerController.Methods.EquipTool then
                    pcall(function() FunctionsHandler.LocalPlayerController.Methods.EquipTool:Call("Melee") end)
                end
                AttackController:Attack(target)
                task.wait()
            end
        end

        task.wait(0.5)
        return
    elseif soul.Gravestones == nil or soul.Gravestones == false then
        SetTask("MainTask", "Soul Guitar: Gravestones")
        SetTask("SubTask", "Clicking placards")
        local ok, err = pcall(function()
            local map = workspace:FindFirstChild("Map")
            local castle = map and map:FindFirstChild("Haunted Castle")
            if not castle then return end
            for i, side in ipairs({2,2,1,2,1,1,1}) do
                local placard = castle:FindFirstChild("Placard" .. i)
                if placard then
                    local part = placard:FindFirstChild(side == 1 and "Left" or "Right")
                    local cd = part and part:FindFirstChildOfClass("ClickDetector")
                    if cd then fireclickdetector(cd) task.wait(0.15) end
                end
            end
        end)
        if not ok then warn("[SoulGuitar Gravestones] " .. tostring(err)) end
        task.wait(0.5)
        return
    elseif soul.Ghost == nil or soul.Ghost == false then
        SetTask("MainTask", "Soul Guitar: Ghost")
        SetTask("SubTask", "Triggering Ghost")
        pcall(function() Remotes.CommF_:InvokeServer("GuitarPuzzleProgress", "Ghost") end)
        task.wait(0.6)
        return
    elseif soul.Trophies == nil or soul.Trophies == false then
        SetTask("MainTask", "Soul Guitar: Trophies")
        SetTask("SubTask", "Rotating tablet")
        pcall(function()
            local m = workspace.Map["Haunted Castle"].Tablet
            local t = workspace.Map["Haunted Castle"].Trophies.Quest
            for i, v in ipairs({1,3,4,7,10}) do
                local sm = m:FindFirstChild("Segment"..v)
                local tp = t:FindFirstChild("Trophy"..i)
                if sm and tp and tp:FindFirstChild("Handle") then
                    local ry = tp.Handle.Rotation.Y
                    local targetZ = ry == 0 and -90 or ry == 90 and 180 or nil
                    if targetZ then
                        local tries = 0
                        repeat
                            local line = sm:FindFirstChild("Line")
                            if line and line.Rotation.Z ~= targetZ then
                                local cd = sm:FindFirstChildOfClass("ClickDetector")
                                if cd then fireclickdetector(cd) end
                            else break end
                            task.wait(0.15) tries = tries + 1
                        until (sm:FindFirstChild("Line") and sm.Line.Rotation.Z == targetZ) or tries > 20
                    end
                end
            end
            for _, v in ipairs(m:GetChildren()) do
                local id = tonumber(v.Name:match("%d+"))
                if id and not table.find({1,3,4,7,10}, id) and v:FindFirstChild("Line") then
                    if v.Line.Rotation.Z ~= 0 then
                        local tries = 0
                        repeat
                            local cd = v:FindFirstChildOfClass("ClickDetector")
                            if cd then fireclickdetector(cd) end
                            task.wait(0.15) tries = tries + 1
                        until v.Line.Rotation.Z == 0 or tries > 20
                    end
                end
            end
        end)
        task.wait(0.5)
        return
    elseif soul.Pipes == nil or soul.Pipes == false then
        SetTask("MainTask", "Soul Guitar: Pipes")
        SetTask("SubTask", "Fixing pipes")
        pcall(function()
            local lab = workspace.Map["Haunted Castle"]["Lab Puzzle"].ColorFloor.Model
            local targets = {1,1,2,4,1,3,1,2,1,4}
            local colorMap = {["Really black"]=1, ["Dusty Rose"]=2, ["Parsley green"]=3, ["Storm blue"]=4}
            for i = 1, 10 do
                local part = lab:FindFirstChild("Part"..i)
                if part then
                    local cur = colorMap[tostring(part.BrickColor)] or 1
                    local need = targets[i]
                    local clicks = (need - cur) % 4
                    for _ = 1, clicks do
                        local cd = part:FindFirstChildWhichIsA("ClickDetector")
                        if cd then fireclickdetector(cd) task.wait(0.12) end
                    end
                end
            end
        end)
        task.wait(0.5)
        return
    end
end)

RegisterLocalPlayerEventsConnection()

LocalPlayer.CharacterAdded:Connect(function(character)
    ScriptStorage.RespawnReadyAt = math.max(ScriptStorage.RespawnReadyAt, os.clock() + 1)
    TweenController.Cancel(true)
    character:WaitForChild("HumanoidRootPart")
    BuyingMelee = false
    ScriptStorage.RaidMovementLocked = false
    if not (RaidState.Starting and os.clock() - RaidState.LastClick < 60) then
        RaidState.Starting = false
    end
    if not RaidTimerVisible() then
        RaidState.Active = false
    end
    RegisterLocalPlayerEventsConnection()
end)

getgenv().NotificationCallBack = function(content)
    for pattern, callback in pairs(ScriptStorage.PirateRaidRuntime.Hooks.Listeners) do
        if string.find(string.lower(content), string.lower(pattern)) then
            callback(content)
        end
    end
end

function ScriptStorage.PirateRaidRuntime.Hooks:Register(pattern, callback)
    self.Listeners[pattern] = callback
end

ScriptStorage.PirateRaidRuntime.Hooks:Register("been spotted approaching", function()
    ScriptStorage.SetPirateRaidActive()
end)

ScriptStorage.PirateRaidRuntime.Hooks:Register("pirates are raiding castle", function()
    ScriptStorage.SetPirateRaidActive()
end)

ScriptStorage.PirateRaidRuntime.Hooks:Register("job completed", function()
    ScriptStorage.ClearPirateRaidActive()
end)

ScriptStorage.PirateRaidRuntime.Hooks:Register("level up", function()
    AddPoint()
end)

ScriptStorage.PirateRaidRuntime.Hooks:Register("defeated the raid with", function()
    if (tonumber(ScriptStorage.PlayerData.Level) or 0) >= MaxLevel then
        pcall(function()
            Remotes.CommF_:InvokeServer("Awakener", "Awaken")
        end)
    end
end)

ScriptStorage.PirateRaidRuntime.Hooks:Register("quest completed", function()
    QuestManager:RefreshQuest()
    task.wait()

    if not QuestManager:GetCurrentClaimQuest() then
        QuestManager:MarkAsCompleted()
    end
end)

function ScriptStorage.ProcessPirateRaidText(content)
    local lower = string.lower(tostring(content or ""))

    if string.find(lower, "been spotted approaching", 1, true)
    or string.find(lower, "pirates are raiding castle", 1, true) then
        ScriptStorage.SetPirateRaidActive()
        return
    end

    if string.find(lower, "good job", 1, true)
    and string.find(lower, "pirate", 1, true) then
        ScriptStorage.ClearPirateRaidActive()
        return
    end
    if string.find(lower, "pirates have been defeated", 1, true)
    or string.find(lower, "raid has ended", 1, true)
    or string.find(lower, "raid ended", 1, true)
    or string.find(lower, "castle is safe", 1, true) then
        ScriptStorage.ClearPirateRaidActive()
        return
    end
end

function ScriptStorage.WatchPirateRaidTextObject(object)
    local runtime = ScriptStorage.PirateRaidRuntime

    if runtime.TextConnections[object] then
        return
    end

    if not object:IsA("TextLabel")
    and not object:IsA("TextButton")
    and not object:IsA("TextBox") then
        return
    end

    ScriptStorage.ProcessPirateRaidText(object.Text)

    runtime.TextConnections[object] = object:GetPropertyChangedSignal("Text"):Connect(function()
        ScriptStorage.ProcessPirateRaidText(object.Text)
    end)
end

pcall(function()
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")

    for _, object in ipairs(playerGui:GetDescendants()) do
        ScriptStorage.WatchPirateRaidTextObject(object)
    end

    playerGui.DescendantAdded:Connect(ScriptStorage.WatchPirateRaidTextObject)
end)

pcall(function()
    game:GetService("TextChatService").MessageReceived:Connect(function(message)
        ScriptStorage.ProcessPirateRaidText(message and message.Text or "")
    end)
end)

pcall(function()
    local oldNotif

    oldNotif = hookfunction(
        require(ReplicatedStorage.Notification).new,
        function(a, b)
            local text = tostring(tostring(a or "") .. tostring(b or ""))
            getgenv().NotificationCallBack(text)
            return oldNotif(a, b)
        end
    )
end)

SetText("MainTextLabel", "Loading...")

task.spawn(function()
    pcall(RefreshPlayerData)
    pcall(AddPoint)
    pcall(function()
        QuestManager:RefreshQuest()
    end)
    pcall(RefreshInventory)
    pcall(function()
        if FunctionsHandler.ExpRedeem.Methods.Refresh:Call() then
            FunctionsHandler.ExpRedeem.Methods.Start:Call()
        end
    end)

    pcall(function()
        local CommE = ReplicatedStorage:FindFirstChild("Remotes")
            and ReplicatedStorage.Remotes:FindFirstChild("CommE")

        if CommE then
            CommE.OnClientEvent:Connect(function(...)
                local data = { ... }

                if string.find(data[1] or "", "Item") then
                    pcall(RefreshInventory)
                end
            end)
        end
    end)

    local tdifPath = ".tdif-" .. LocalPlayer.Name

    if not isfile(tdifPath) then
        writefile(tdifPath, "0")
    end

    OldSessionTime = tonumber(readfile(tdifPath)) or 0

    pcall(function()
        LocalPlayer.Idled:Connect(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end)

    SetText("MainTextLabel", "Ready!")
end)

task.spawn(function()
    local lastTimeSave = 0

    while task.wait(0.5) do
        if not _G.Stop then
            local char = LocalPlayer.Character

            if char and char:FindFirstChild("Humanoid") then
                if char.Humanoid.Sit then
                    char.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end

            pcall(RefreshPlayerData)
            local elapsed      = os.time() - StartTime
            local totalElapsed = elapsed + OldSessionTime

            if os.time() - lastTimeSave >= 30 then
                lastTimeSave = os.time()
                pcall(writefile, ".tdif-" .. LocalPlayer.Name, tostring(totalElapsed))
            end

            SetText("LiveTime",
                "Time: " .. DispTime(totalElapsed, true) .. " | Session: " .. DispTime(elapsed, true))
        end
    end
end)

logCache = {}

SetTask("MainTask", "n/a")
SetTask("SubTask",  "n/a")

local function RefreshTasksData()
    ScriptStorage.NoTpBypass = nil

    if _G.Stop then
        return
    end

    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if not humanoid or humanoid.Health <= 0
    or not character:FindFirstChild("HumanoidRootPart")
    or os.clock() < ScriptStorage.RespawnReadyAt then
        LastIdling = os.time()
        SetTask("MainTask", "Waiting character respawn")
        return
    end

    if (tonumber(ScriptStorage.PlayerData.Level) or 0) >= MaxLevel
    and OwnsMelee("Godhuman") then
        LastIdling = os.time()
        SetTask("MainTask", "COMPLETED: Level 2800 + Godhuman")
        SetTask("SubTask", "All target tasks completed")
        return
    end

    if BuyingMelee then
        return
    end

    if LocalPlayer:GetAttribute("CurrentLocation") == "Submerged Island" then
        local lvl = ScriptStorage.PlayerData.Level or 0

        if lvl < 2600 or lvl >= MaxLevel then
            LastIdling = os.time()
            ExitSubmergedIsland()
            return
        end
    end

    local activeTasks = TasksOrder
    local playerLevel = tonumber(ScriptStorage.PlayerData.Level) or 0
    local sea2MeleeMission = GetSea2MeleeMission()
    local sea2Purpose = GetSea2Purpose()
    local materialPriority, materialGoal = GetGodhumanMaterialPriority()

    if SeaIndex == 2 and not sea2Purpose then
        local soulGoal = ScriptStorage.SoulGuitarMaterialGoal
        local waitDarkFragment = Config.Settings.WaitToGetDarkFragment == true
            and IsSoulGuitarEnabled()
            and not HasSoulGuitar()
            and CheckMaterial("Dark Fragment") < 1
            and not ScriptStorage.Tools["Dark Fragment"]

        if soulGoal or waitDarkFragment then
            ClaimSea2Purpose(
                "SoulGuitar",
                "Soul Guitar material farm",
                tostring(soulGoal or "Dark Fragment")
            )
            sea2Purpose = GetSea2Purpose()
        end
    end

    if sea2Purpose
    and sea2Purpose.Owner == "SoulGuitar" then
        local autoDarkFragmentDone = sea2Purpose.Goal == "Dark Fragment"
            and not ScriptStorage.SoulGuitarMaterialGoal
            and (CheckMaterial("Dark Fragment") >= 1
                or ScriptStorage.Tools["Dark Fragment"] ~= nil)

        if HasSoulGuitar()
        or not IsSoulGuitarEnabled()
        or autoDarkFragmentDone then
            ReleaseSea2Purpose("SoulGuitar")
            sea2Purpose = GetSea2Purpose()
        end
    end

    if SeaIndex == 2
    and sea2Purpose
    and sea2Purpose.Owner == "GodhumanMaterial"
    and not materialPriority then
        ReleaseSea2Purpose("GodhumanMaterial")
        sea2Purpose = GetSea2Purpose()
    end

    if Config.Items["OneClickFully"] and not ScriptStorage.MeleeInventoryReady then
        activeTasks = { "MeleesController" }
        ScriptStorage.MeleeNote = "Waiting direct melee data"
        SetTask("MainTask", "Melee: Loading Data")
        SetTask("SubTask", "Waiting melee data before sea travel")
    elseif SeaIndex == 2
    and sea2Purpose
    and sea2Purpose.Owner == "SoulGuitar" then
        activeTasks = Sea2SoulGuitarTasks
        ScriptStorage.MeleeNote = nil
        SetTask("MainTask", "Soul Guitar Sea 2")
        SetTask("SubTask", "Holding Sea 2 for " .. Sea2PurposeText(sea2Purpose))
    elseif SeaIndex == 2 and sea2MeleeMission then
        local decision, freshTarget = ResolveSea2MeleeMissionFromData()

        if decision == "WAIT" then
            LastIdling = os.time()
            return
        end

        if decision == "RETURN" then
            LastIdling = os.time()
            SetTask("MainTask", "Melee Data Checked")
            RequestTravelZou("Sea 2 melee data completed")
            return
        end

        if decision == "STAY" then
            activeTasks = Sea2MeleeTasks
            ScriptStorage.MeleeNote = nil
            SetTask("MainTask", "Sea 2 Melee Mission")
            SetTask(
                "SubTask",
                "Confirmed from data: buy " .. tostring(freshTarget and freshTarget.Name or sea2MeleeMission.GoalName)
            )
        end
    elseif SeaIndex == 2
    and sea2Purpose
    and sea2Purpose.Owner == "GodhumanMaterial" then
        activeTasks = { "MeleesController", "LevelFarm" }
        ScriptStorage.MeleeNote = "Holding Sea 2 for " .. Sea2PurposeText(sea2Purpose)
        SetTask("MainTask", "Godhuman Material Priority")
        SetTask("SubTask", ScriptStorage.MeleeNote)
    elseif materialPriority and materialGoal then
        activeTasks = { "MeleesController", "LevelFarm" }
        ScriptStorage.MeleeNote = "Farm Godhuman material "
            .. materialGoal.Name .. " ("
            .. tostring(materialGoal.Have) .. "/"
            .. tostring(materialGoal.Need) .. ")"
        SetTask("MainTask", "Godhuman Material Priority")
        SetTask("SubTask", ScriptStorage.MeleeNote)
    elseif SeaIndex == 2 and playerLevel >= 1500 and not sea2Purpose then
        activeTasks = OpenSea3Tasks
        ScriptStorage.MeleeNote = nil
        SetTask("MainTask", "Sea 3 Priority")
    end

    for _, taskName in ipairs(activeTasks) do
        local task1 = FunctionsHandler[taskName]

        if task1.Initalized then
            local refreshMethod = task1.Methods.Refresh
            local startMethod   = task1.Methods.Start

            if refreshMethod then
                local okRefresh, refreshValue = pcall(refreshMethod.Call, refreshMethod)

                if not okRefresh then
                    SetText("DebugLine",
                        "Err R " .. taskName .. ": " .. string.sub(tostring(refreshValue), 1, 90))
                    refreshValue = nil
                end

                if refreshValue ~= nil and refreshValue ~= false then
                    SetText("DebugLine", taskName)
                    LastIdling = os.time()

                    local okStart, startErr = pcall(startMethod.Call, startMethod, refreshValue)

                    if not okStart then
                        SetText("DebugLine",
                            "Err S " .. taskName .. ": " .. string.sub(tostring(startErr), 1, 90))
                    end

                    if ScriptStorage.MeleeNote then
                        SetText("Task2", "Task: " .. ScriptStorage.MeleeNote)
                    end

                    return
                end
            end
        elseif not logCache[taskName] then
            logCache[taskName] = true
        end
    end

    SetTask("MainTask", "Idle - no task matched")

    if ScriptStorage.MeleeNote then
        SetText("Task2", "Task: " .. ScriptStorage.MeleeNote)
    else
        SetTask("SubTask", "Waiting conditions")
    end
end

ScriptStorage.StopSetAt = ScriptStorage.StopSetAt or 0

while task.wait() do
    if _G.Stop then
        if ScriptStorage.StopSetAt == 0 then
            ScriptStorage.StopSetAt = os.time()
        elseif os.time() - ScriptStorage.StopSetAt > 8 then
            _G.Stop = false
            BuyingMelee = false
            ScriptStorage.StopSetAt = 0
        end
    else
        ScriptStorage.StopSetAt = 0
    end

    if Config.Configuration.HopWhenIdle
    and LastIdling
    and os.time() - LastIdling > 200 then
        SetTask("MainTask", "Idle timeout - hopping")
        LastIdling = os.time()
        HopViaBrowser()
        task.wait(3)
    end

    xpcall(RefreshTasksData, function(response)
        warn("[debug] Error:", response)
        return response
    end)
end

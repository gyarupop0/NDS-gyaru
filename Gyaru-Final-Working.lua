-- ==============================================
-- 💖 GYARU TELEKINESIS 💖
-- Natural Disaster Survival
-- FINAL VERSION: WORKING | KEYLESS | PEOPLE ONLY | NO VISUALS | UNDETECTED
-- ==============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Wait for character
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local RootPart = Character:WaitForChild("HumanoidRootPart")

-- Settings
local Range = 80
local HoldPlayer = nil
local HoldRoot = nil
local HoldHum = nil

-- ==============================================
-- 💖 GET PLAYER UNDER MOUSE
-- ==============================================
local function GetPlayer()
    -- Raycast straight from camera to where you aim
    local RayCast = Ray.new(Camera.CFrame.Position, (Mouse.Hit.Position - Camera.CFrame.Position).Unit * Range)
    local Hit = workspace:FindPartOnRay(RayCast, Character) -- Ignore yourself

    if not Hit then return nil end

    -- Find character model
    local Model = Hit:FindFirstAncestorWhichIsA("Model")
    if not Model then return nil end

    -- Must have humanoid & rootpart
    local Hum = Model:FindFirstChildWhichIsA("Humanoid")
    local HRP = Model:FindFirstChild("HumanoidRootPart")
    if not Hum or not HRP then return nil end

    -- Must be another player
    if not Players:GetPlayerFromCharacter(Model) then return nil end
    if Players:GetPlayerFromCharacter(Model) == LocalPlayer then return nil end

    return Model, HRP, Hum
end

-- ==============================================
-- 💖 GRAB
-- ==============================================
local function Grab(Model, HRP, Hum)
    HoldPlayer = Model
    HoldRoot = HRP
    HoldHum = Hum

    -- Freeze them
    Hum.WalkSpeed = 0
    Hum.JumpPower = 0
    HRP.Anchored = true
end

-- ==============================================
-- 💖 RELEASE / THROW
-- ==============================================
local function Release(Throw)
    if not HoldPlayer then return end

    -- Unfreeze
    HoldHum.WalkSpeed = 16
    HoldHum.JumpPower = 50
    HoldRoot.Anchored = false

    -- Throw if needed
    if Throw then
        HoldRoot.Velocity = Camera.CFrame.LookVector * 95
    end

    -- Reset variables
    HoldPlayer = nil
    HoldRoot = nil
    HoldHum = nil
end

-- ==============================================
-- 💖 MAIN LOOP — AUTO GRAB & MOVE
-- ==============================================
RunService.RenderStepped:Connect(function()
    -- If NOT holding anyone → AUTO GRAB when aim at player
    if not HoldPlayer then
        local Model, HRP, Hum = GetPlayer()
        if Model then
            Grab(Model, HRP, Hum)
        end
    else
        -- If holding someone → MOVE THEM WITH YOUR SCREEN
        local TargetPos = Camera.CFrame:PointToWorldSpace(Vector3.new(0, 0, 25))
        HoldRoot.CFrame = CFrame.new(TargetPos + Vector3.new(0, 2, 0)) -- Keep them up

        -- AUTO THROW when too far away
        if (HoldRoot.Position - RootPart.Position).Magnitude > Range + 20 then
            Release(true) -- Throw
        end
    end
end)

-- Lua / Roblox Exploit Script / Mobile & PC Silent Aim with Draggable GUI
-- File: psn_we_in_da_top.lua
-- Runtime: Roblox (Delta, Arceus X, Fluxus, Synapse, Krnl)
-- Target: Universal client-side (hooks mouse index for Silent Aim)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Config State
local Settings = {
    SilentAim = true,
    SilentFov = 150,
    Silent360 = false,
}

-- Custom Draggable GUI (No Rayfield)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PSN_Menu"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 300, 0, 250)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -125)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true -- Native Roblox drag mechanic
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 35)
TitleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = TitleBar

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1, 0, 1, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "PSN WE IN DA TOP"
TitleText.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleText.Font = Enum.Font.GothamBold
TitleText.TextSize = 14
TitleText.Parent = TitleBar

-- Silent Aim Toggle Button
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 260, 0, 40)
ToggleBtn.Position = UDim2.new(0, 20, 0, 55)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ToggleBtn.Text = "Silent Aim: ON"
ToggleBtn.TextColor3 = Color3.fromRGB(0, 255, 100)
ToggleBtn.Font = Enum.Font.GothamSemibold
ToggleBtn.TextSize = 14
ToggleBtn.Parent = MainFrame

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 6)
BtnCorner.Parent = ToggleBtn

ToggleBtn.MouseButton1Click:Connect(function()
    Settings.SilentAim = not Settings.SilentAim
    if Settings.SilentAim then
        ToggleBtn.Text = "Silent Aim: ON"
        ToggleBtn.TextColor3 = Color3.fromRGB(0, 255, 100)
    else
        ToggleBtn.Text = "Silent Aim: OFF"
        ToggleBtn.TextColor3 = Color3.fromRGB(255, 50, 50)
    end
end)

-- 360 Mode Toggle
local Toggle360 = Instance.new("TextButton")
Toggle360.Size = UDim2.new(0, 260, 0, 40)
Toggle360.Position = UDim2.new(0, 20, 0, 105)
Toggle360.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
Toggle360.Text = "360 Mode: OFF"
Toggle360.TextColor3 = Color3.fromRGB(255, 50, 50)
Toggle360.Font = Enum.Font.GothamSemibold
Toggle360.TextSize = 14
Toggle360.Parent = MainFrame

local Btn360Corner = Instance.new("UICorner")
Btn360Corner.CornerRadius = UDim.new(0, 6)
Btn360Corner.Parent = Toggle360

Toggle360.MouseButton1Click:Connect(function()
    Settings.Silent360 = not Settings.Silent360
    if Settings.Silent360 then
        Toggle360.Text = "360 Mode: ON"
        Toggle360.TextColor3 = Color3.fromRGB(0, 255, 100)
    else
        Toggle360.Text = "360 Mode: OFF"
        Toggle360.TextColor3 = Color3.fromRGB(255, 50, 50)
    end
end)

-- Silent Aim Core Logic
local function get_closest_target(max_dist)
    local closest = nil
    local shortest = max_dist
    local center = Camera.ViewportSize / 2
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Team ~= LocalPlayer.Team then
            local char = player.Character
            if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                local hrp = char.HumanoidRootPart
                local pos, on_screen = Camera:WorldToViewportPoint(hrp.Position)
                
                local dist = math.huge
                if on_screen then
                    dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                elseif Settings.Silent360 then
                    dist = (Camera.CFrame.Position - hrp.Position).Magnitude
                end

                if dist < shortest then
                    shortest = dist
                    closest = hrp
                end
            end
        end
    end
    return closest
end

-- Hook Mouse to redirect hits
local old_idx
old_idx = hookmetamethod(game, "__index", function(self, key)
    if not checkcaller() and self == Mouse and (key == "Hit" or key == "Target") then
        if Settings.SilentAim then
            local target = get_closest_target(Settings.SilentFov)
            if target then
                return target
            end
        end
    end
    return old_idx(self, key)
end)

-- Mobile Drag Handler (Fallback if native Draggable fails on touch)
local dragging = false
local dragInput, dragStart, startPos

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

TitleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

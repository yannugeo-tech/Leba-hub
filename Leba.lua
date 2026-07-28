local Fluent = loadstring(game:HttpGet("https://github.com"))()
local SaveManager = loadstring(game:HttpGet("https://githubusercontent.com"))()
local InterfaceManager = loadstring(game:HttpGet("https://githubusercontent.com"))()

local Window = Fluent:CreateWindow({
    Title = "Roblox External GUI",
    SubTitle = "by Developer",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.Insert
})

local Tabs = {
    Main = Window:AddTab({ Title = "Main", Icon = "home" }),
    Rage = Window:AddTab({ Title = "Ragebot", Icon = "crosshair" }),
    Misc = Window:AddTab({ Title = "Misc", Icon = "box" }),
    Settings = Window:AddTab({ Title = "Config System", Icon = "settings" })
}

local Options = Fluent.Options

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local EspObjects = {}

do
    Tabs.Main:AddParagraph({ Title = "Visuals", Content = "" })
    local EspToggle = Tabs.Main:AddToggle("EspEnable", { Title = "ESP Master Switch", Default = false })
    local EspBoxToggle = Tabs.Main:AddToggle("EspBox", { Title = "Draw 2D Box", Default = false })
    local EspNameToggle = Tabs.Main:AddToggle("EspName", { Title = "Draw Name", Default = false })

    Tabs.Main:AddParagraph({ Title = "Legit Aimbot", Content = "" })
    local AimToggle = Tabs.Main:AddToggle("AimbotEnable", { Title = "Aimbot Master Switch", Default = false })
    local AimFovSlider = Tabs.Main:AddSlider("AimbotFov", {
        Title = "Aim FOV",
        Description = "Field of View for Aimbot",
        Default = 90,
        Min = 1,
        Max = 180,
        Rounding = 1
    })

    Tabs.Rage:AddParagraph({ Title = "Ragebot Exploits", Content = "" })
    local RageToggle = Tabs.Rage:AddToggle("RageEnable", { Title = "Ragebot Master Switch", Default = false })
    local SilentToggle = Tabs.Rage:AddToggle("RageSilent", { Title = "Silent Aim", Default = false })
    local AutowallToggle = Tabs.Rage:AddToggle("RageAutowall", { Title = "Auto Wall", Default = false })

    Tabs.Misc:AddParagraph({ Title = "Movement", Content = "" })
    local FlyToggle = Tabs.Misc:AddToggle("FlyEnable", { Title = "Fly Hack", Default = false })
    local NoclipToggle = Tabs.Misc:AddToggle("NoclipEnable", { Title = "Noclip", Default = false })
    local SpeedSlider = Tabs.Misc:AddSlider("MovementSpeed", {
        Title = "Speed Modifier",
        Description = "Adjust movement velocity multiplier",
        Default = 1,
        Min = 1,
        Max = 10,
        Rounding = 1
    })

    Tabs.Misc:AddParagraph({ Title = "Additional Features", Content = "" })
    local BhopToggle = Tabs.Misc:AddToggle("Bunnyhop", { Title = "Auto Bunnyhop", Default = false })
    local RecoilToggle = Tabs.Misc:AddToggle("NoRecoil", { Title = "No Recoil", Default = false })
end

local function CreateEsp(player)
    if player == LocalPlayer then return end
    
    local box = Drawing.new("Square")
    box.Visible = false
    box.Color = Color3.fromRGB(255, 255, 255)
    box.Thickness = 1
    box.Filled = false

    local name = Drawing.new("Text")
    name.Visible = false
    name.Color = Color3.fromRGB(255, 255, 255)
    name.Size = 14
    name.Center = true
    name.Outline = true

    EspObjects[player] = { Box = box, Name = name }
end

local function RemoveEsp(player)
    if EspObjects[player] then
        EspObjects[player].Box:Remove()
        EspObjects[player].Name:Remove()
        EspObjects[player] = nil
    end
end

for _, p in ipairs(Players:GetPlayers()) do CreateEsp(p) end
Players.PlayerAdded:Connect(CreateEsp)
Players.PlayerRemoving:Connect(RemoveEsp)

RunService.RenderStepped:Connect(function()
    for player, drawings in pairs(EspObjects) do
        local character = player.Character
        local rootPart = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        if Options.EspEnable.Value and rootPart and humanoid and humanoid.Health > 0 then
            local pos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
            
            if onScreen then
                local sizeHeight = (Camera:WorldToViewportPoint(rootPart.Position + Vector3.new(0, 3, 0)).Y - Camera:WorldToViewportPoint(rootPart.Position - Vector3.new(0, 3.5, 0)).Y)
                local sizeWidth = sizeHeight / 1.8

                if Options.EspBox.Value then
                    drawings.Box.Size = Vector2.new(sizeWidth, sizeHeight)
                    drawings.Box.Position = Vector2.new(pos.X - sizeWidth / 2, pos.Y - sizeHeight / 2)
                    drawings.Box.Visible = true
                else
                    drawings.Box.Visible = false
                end

                if Options.EspName.Value then
                    drawings.Name.Text = player.Name
                    drawings.Name.Position = Vector2.new(pos.X, (pos.Y - sizeHeight / 2) - 16)
                    drawings.Name.Visible = true
                else
                    drawings.Name.Visible = false
                end
            else
                drawings.Box.Visible = false
                drawings.Name.Visible = false
            end
        else
            drawings.Box.Visible = false
            drawings.Name.Visible = false
        end
    end
end)

local function GetClosestPlayer()
    local closestTarget = nil
    local shortestDistance = math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChildOfClass("Humanoid") and player.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
            local rootPart = player.Character.HumanoidRootPart
            local pos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
            
            if onScreen then
                local mousePos = UserInputService:GetMouseLocation()
                local distance = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
                
                local maxFov = Options.AimbotFov and Options.AimbotFov.Value or 90
                if distance < shortestDistance and distance <= maxFov then
                    closestTarget = rootPart
                    shortestDistance = distance
                end
            end
        end
    end
    return closestTarget
end

RunService.RenderStepped:Connect(function()
    if Options.AimbotEnable.Value and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local target = GetClosestPlayer()
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end
    end

    if Options.RageEnable.Value then
        local target = GetClosestPlayer()
        if target then
            if Options.RageSilent.Value then
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
            else
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
            end
        end
    end

    local char = LocalPlayer.Character
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                if Options.NoclipEnable.Value or Options.FlyEnable.Value then
                    part.CanCollide = false
                end
            end
        end
        
        if Options.FlyEnable.Value and char:FindFirstChild("HumanoidRootPart") then
            local rpart = char.HumanoidRootPart
            local speed = Options.MovementSpeed.Value * 50
            local velocity = Vector3.new(0, 0, 0)

            if UserInputService:IsKeyDown(Enum.KeyCode.W) then velocity = velocity + Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then velocity = velocity - Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then velocity = velocity - Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then velocity = velocity + Camera.CFrame.RightVector end
            
            rpart.Velocity = velocity * speed
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if Options.Bunnyhop and Options.Bunnyhop.Value then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({})

InterfaceManager:SetFolder("RobloxDeveloperProject")
SaveManager:SetFolder("RobloxDeveloperProject/configs")
SaveManager:BuildContextSection(Tabs.Settings)

Window:SelectTab(1)

Fluent:Notify({
    Title = "Menu System Initialized",
    Content = "Press INSERT to toggle the user interface.",
    Duration = 5
})

SaveManager:LoadAutoloadConfig()

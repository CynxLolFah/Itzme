-- [[ Enhanced Kill Aura v2.0 @ dsc.gg/6vms ]]
-- Fixed and completed version

local Rayfield, Window;
local Players = game:GetService("Players");
local RunService = game:GetService("RunService");
local ReplicatedStorage = game:GetService("ReplicatedStorage");
local LocalPlayer = Players.LocalPlayer;

-- Load Rayfield UI
local success, err = pcall(function()
    Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)

if not success then
    warn("Failed to load Rayfield: " .. tostring(err))
    return
end

-- Create Window
Window = Rayfield:CreateWindow({
    Name = "Godmode v2.0",
    LoadingTitle = "Loading Script Hub...",
    LoadingSubtitle = "Animica Scripts",
    ConfigurationSaving = {
        Enabled = false
    }
})

local Main = Window:CreateTab("Main", 4483362458)
Main:CreateSection("Main Cheats")

-- Variables for connections (so we can clean them up)
local GodmodeConnection = nil
local ProtectionConnection = nil
local KillAuraConnection = nil

-- Godmode Toggle (Fast Consume)
Main:CreateToggle({
    Name = "Godmode",
    CurrentValue = false,
    Flag = "GodmodeToggle",
    Callback = function(Value)
        if Value then
            GodmodeConnection = task.spawn(function()
                local Consume = ReplicatedStorage:WaitForChild("Systems"):WaitForChild("ActionsSystem"):WaitForChild("Network"):WaitForChild("Consume")
                while Value do
                    for i = 1, 20 do
                        pcall(function()
                            Consume:InvokeServer(i)
                        end)
                    end
                    task.wait(0.03)
                end
            end)
            Rayfield:Notify({
                Duration = 3,
                Title = "Godmode Enabled",
                Content = "Ultra-fast consume spam active."
            })
        else
            -- Cleanup happens via the loop condition, but we could add explicit cleanup here
            Rayfield:Notify({
                Duration = 3,
                Title = "Godmode Disabled",
                Content = "Consume spam stopped."
            })
        end
    end
})

-- Protection Toggle (No Fall/Drown/Lava Damage)
Main:CreateToggle({
    Name = "No Fall Damage / No Drown / No Lava",
    CurrentValue = false,
    Flag = "NoFallDrownToggle",
    Callback = function(Value)
        if Value then
            local Network = ReplicatedStorage:WaitForChild("Systems"):WaitForChild("CombatSystem"):WaitForChild("Network")
            
            -- Store original remotes to restore later if needed
            local FallDamage = Network:FindFirstChild("FallDamage")
            local DrownDamage = Network:FindFirstChild("DrownDamage")
            local EnteredLava = Network:FindFirstChild("EnteredLava")
            
            -- Replace with dummy events that do nothing
            if FallDamage then
                local Dummy = Instance.new("RemoteEvent")
                Dummy.Name = "FallDamage"
                Dummy.Parent = Network
                FallDamage:Destroy()
            end
            
            if DrownDamage then
                local Dummy = Instance.new("RemoteEvent")
                Dummy.Name = "DrownDamage"
                Dummy.Parent = Network
                DrownDamage:Destroy()
            end
            
            if EnteredLava then
                local Dummy = Instance.new("RemoteEvent")
                Dummy.Name = "EnteredLava"
                Dummy.Parent = Network
                EnteredLava:Destroy()
            end
            
            -- Health lock loop
            ProtectionConnection = RunService.Heartbeat:Connect(function()
                local Character = LocalPlayer.Character
                if not Character then return end
                
                local Humanoid = Character:FindFirstChild("Humanoid")
                if not Humanoid then return end
                
                if Humanoid.MaxHealth ~= 100 then
                    Humanoid.MaxHealth = 100
                end
                if

local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Window = WindUI:CreateWindow({
    Title = "vexari",
    Icon = "door-open", -- lucide icon. optional
    Author = "เขตความรุนแรง", -- optional
})

local main = Window:Section({
    Title = "หลัก",
    Icon = "house",
    Opened = true,
})

local vis = main:Tab({
    Title = "ตาทิพย์",
    Icon = "tab", -- optional
    Locked = false,
})

--
--
--
--

-- ==========================================
-- Team ESP Logic
-- ==========================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local EspEnabled = false

local function updateESP()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local head = plr.Character:FindFirstChild("Head")
            
            if plr.Team and head then
                local teamColor = plr.TeamColor.Color
                local esp = head:FindFirstChild("TeamESP")
                
                if not esp then
                    esp = Instance.new("BillboardGui")
                    esp.Name = "TeamESP"
                    esp.Size = UDim2.new(0, 150, 0, 40)
                    esp.StudsOffset = Vector3.new(0, 3, 0)
                    esp.AlwaysOnTop = true -- มองทะลุกำแพง
                    esp.Parent = head
                    
                    local label = Instance.new("TextLabel")
                    label.Name = "Label"
                    label.Size = UDim2.new(1, 0, 1, 0)
                    label.BackgroundTransparency = 1
                    label.Font = Enum.Font.GothamBold
                    label.TextSize = 16
                    label.TextStrokeTransparency = 0
                    label.Parent = esp
                end
                
                local label = esp:FindFirstChild("Label")
                if label then
                    label.Text = "[" .. plr.Team.Name .. "] " .. plr.Name
                    label.TextColor3 = teamColor
                    label.TextStrokeColor3 = Color3.new(teamColor.R * 0.3, teamColor.G * 0.3, teamColor.B * 0.3)
                end
            else
                if head and head:FindFirstChild("TeamESP") then
                    head.TeamESP:Destroy()
                end
            end
        end
    end
end

RunService.RenderStepped:Connect(function()
    if EspEnabled then
        pcall(updateESP) 
    end
end)

local function clearAllESP()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr.Character and plr.Character:FindFirstChild("Head") then
            local esp = plr.Character.Head:FindFirstChild("TeamESP")
            if esp then esp:Destroy() end
        end
    end
end

-- ==========================================
-- Toggle
-- ==========================================
vis:Toggle({
    Title = "esp",
    Desc = "มองทะลุ",
    Value = false,
    Callback = function(state)
        EspEnabled = state
        if state then
            updateESP()
        else
            clearAllESP()
        end
    end
})

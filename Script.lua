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

local com = main:Tab({
    Title = "ต่อสู้",
    Icon = "bird", -- optional
    Locked = false,
})

--
--
--
--

-- ==========================================
-- Logic: Team ESP + Charm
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
                
                -- 1. สร้างข้อความ ESP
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
                
                -- 2. สร้าง Charm (Highlight ตัวละคร)
                local highlight = plr.Character:FindFirstChild("TeamHighlight")
                if not highlight then
                    highlight = Instance.new("Highlight")
                    highlight.Name = "TeamHighlight"
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- มองทะลุกำแพง
                    highlight.Parent = plr.Character
                end
                
                highlight.FillColor = teamColor
                highlight.OutlineColor = teamColor
                highlight.FillTransparency = 0.8 -- ตัวโปร่งใส 80%
                highlight.OutlineTransparency = 0 -- ขอบทึบ
                
            else
                -- ถ้าไม่มีทีมให้ลบออก
                if head and head:FindFirstChild("TeamESP") then head.TeamESP:Destroy() end
                if plr.Character:FindFirstChild("TeamHighlight") then plr.Character.TeamHighlight:Destroy() end
            end
        end
    end
end

-- อัปเดตตลอดเวลา (Real-time)
RunService.RenderStepped:Connect(function()
    if EspEnabled then
        pcall(updateESP) 
    end
end)

-- ลบ ESP ทั้งหมดเมื่อปิด
local function clearAllESP()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr.Character then
            if plr.Character:FindFirstChild("TeamHighlight") then plr.Character.TeamHighlight:Destroy() end
            if plr.Character:FindFirstChild("Head") and plr.Character.Head:FindFirstChild("TeamESP") then plr.Character.Head.TeamESP:Destroy() end
        end
    end
end

-- ==========================================
-- Toggle (เอาไปวางใน Section ของพี่)
-- ==========================================
vis:Toggle({
    Title = "Team ESP + Charm",
    Desc = "มองทะลุกำแพง + เรืองแสงตามสีทีม",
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

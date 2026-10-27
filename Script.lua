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

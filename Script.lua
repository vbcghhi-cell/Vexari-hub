local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Window = WindUI:CreateWindow({
    Title = "vexari",
    Icon = "door-open", -- lucide icon. optional
    Author = "who", -- optional
})

local main = Window:Section({
    Title = "หลัก",
    Icon = "house",
    Opened = true,
})

local m = Window:Tab({
    Title = "ทั่วไป",
    Icon = "tab", -- optional
    Locked = false,
})

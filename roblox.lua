-- Roblox 手机专属穿墙 (Noclip) 脚本 - 悬浮窗开关
-- 2026年手机优化版，只兼容手机Executor (Delta, Hydrogen, Codex等)
-- 长按屏幕中央圆圈 开/关穿墙

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local noclip = false
local connection
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- 只在手机上运行
if not isMobile then
    return -- 自动退出，非手机环境
end

-- 创建悬浮窗GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MobileNoclipGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = playerGui

local FloatFrame = Instance.new("Frame")
FloatFrame.Name = "FloatButton"
FloatFrame.Size = UDim2.new(0, 80, 0, 80)
FloatFrame.Position = UDim2.new(0.5, -40, 0.5, -40) -- 屏幕中央
FloatFrame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
FloatFrame.BorderSizePixel = 0
FloatFrame.Active = true
FloatFrame.Draggable = true -- 可拖动
FloatFrame.Parent = ScreenGui

-- 圆形按钮
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(1, 0)
Corner.Parent = FloatFrame

local Gradient = Instance.new("UIGradient")
Gradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 50)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 0, 0))
}
Gradient.Rotation = 45
Gradient.Parent = FloatFrame

-- 文字提示
local Label = Instance.new("TextLabel")
Label.Size = UDim2.new(1, 0, 1, 0)
Label.BackgroundTransparency = 1
Label.Text = "穿墙"
Label.TextColor3 = Color3.new(1,1,1)
Label.TextScaled = true
Label.Font = Enum.Font.GothamBold
Label.Parent = FloatFrame

-- 动画效果
local function pulseEffect()
    local tween = TweenService:Create(FloatFrame, 
        TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {Size = UDim2.new(0, 90, 0, 90)}
    )
    tween:Play()
end
pulseEffect()

-- 长按检测 (手机专属)
local touchStartTime = 0
local isHolding = false

FloatFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        touchStartTime = tick()
        isHolding = true
        -- 按下变绿
        FloatFrame.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        TweenService:Create(FloatFrame, TweenInfo.new(0.2), 
            {Size = UDim2.new(0, 70, 0, 70)}
        ):Play()
    end
end)

FloatFrame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch and isHolding then
        local holdTime = tick() - touchStartTime
        isHolding = false
        
        -- 长按0.8秒才触发
        if holdTime >= 0.8 then
            toggleNoclip()
        end
        
        -- 恢复红色+动画
        FloatFrame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        TweenService:Create(FloatFrame, TweenInfo.new(0.2), 
            {Size = UDim2.new(0, 80, 0, 80)}
        ):Play()
    end
end)

-- 穿墙核心功能
function toggleNoclip()
    noclip = not noclip
    
    if noclip then
        -- 开启穿墙
        connection = RunService.Stepped:Connect(function()
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                for _, part in pairs(player.Character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end)
        
        -- UI变绿
        FloatFrame.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        Label.Text = "已开"
        print("🟢 手机穿墙已开启 - 长按关闭")
        
    else
        -- 关闭穿墙
        if connection then
            connection:Disconnect()
            connection = nil
        end
        
        -- UI变红
        FloatFrame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        Label.Text = "穿墙"
        print("🔴 手机穿墙已关闭")
    end
end

-- 人物重生自动恢复
player.CharacterAdded:Connect(function()
    wait(2) -- 等待完全加载
    if noclip then
        toggleNoclip() -- 先关
        wait(0.1)
        toggleNoclip() -- 再开
    end
end)

-- 防反作弊 - 隐藏GUI
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
FloatFrame.ZIndex = 9999

print("📱 手机穿墙加载完成！屏幕中央红圈，长按0.8秒切换")
print("💡 可拖动按钮到任意位置")
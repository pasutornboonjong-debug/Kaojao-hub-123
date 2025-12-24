-- Kaojao Hub V3.4 (Updated Fly Script)
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local ToggleUIBtn = Instance.new("TextButton", ScreenGui)

ScreenGui.Parent = game.CoreGui
ScreenGui.Name = "KaojaoHubV3_4"
ScreenGui.ResetOnSpawn = false

-- [ ปุ่มเปิดเมนู 40x40 สีรุ้ง ]
task.spawn(function()
    while true do
        for i = 0, 1, 0.005 do
            ToggleUIBtn.BackgroundColor3 = Color3.fromHSV(i, 0.8, 1)
            task.wait()
        end
    end
end)

ToggleUIBtn.Name = "ToggleUI"
ToggleUIBtn.Size = UDim2.new(0, 40, 0, 40)
ToggleUIBtn.Position = UDim2.new(0.02, 0, 0.2, 0)
ToggleUIBtn.Text = "KJ"
ToggleUIBtn.TextColor3 = Color3.new(1, 1, 1)
ToggleUIBtn.Font = Enum.Font.GothamBold
ToggleUIBtn.TextSize = 12
ToggleUIBtn.ZIndex = 10
Instance.new("UICorner", ToggleUIBtn).CornerRadius = UDim.new(1, 0)

-- [ หน้าเมนูหลัก ]
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.Position = UDim2.new(0.5, -110, 0.5, -180)
MainFrame.Size = UDim2.new(0, 220, 0, 380) 
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = false
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 15)

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 45)
Title.Text = "KAOJAO HUB V3.4"
Title.TextColor3 = Color3.fromRGB(255, 170, 0)
Title.BackgroundTransparency = 1
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold

local function createBtn(text, pos)
    local btn = Instance.new("TextButton", MainFrame)
    btn.Size = UDim2.new(0.85, 0, 0, 38)
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Text = text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    Instance.new("UICorner", btn)
    return btn
end

local function createBox(placeholder, pos)
    local box = Instance.new("TextBox", MainFrame)
    box.Size = UDim2.new(0.85, 0, 0, 32)
    box.Position = pos
    box.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    box.TextColor3 = Color3.new(1, 1, 1)
    box.PlaceholderText = placeholder
    box.Text = ""
    box.Font = Enum.Font.Gotham
    box.TextSize = 14
    Instance.new("UICorner", box)
    return box
end

-- [ สร้างปุ่ม ]
local AimbotBtn = createBtn("Visible Lock: OFF", UDim2.new(0.075, 0, 0.13, 0))
local ESPBtn = createBtn("ESP Name: OFF", UDim2.new(0.075, 0, 0.25, 0))
local NoclipBtn = createBtn("Noclip: OFF", UDim2.new(0.075, 0, 0.37, 0))
local FlyBtn = createBtn("Fly Script: LOAD", UDim2.new(0.075, 0, 0.49, 0))

local SpeedBox = createBox("Set Speed (16)", UDim2.new(0.075, 0, 0.65, 0))
local JumpBox = createBox("Set Jump (50)", UDim2.new(0.075, 0, 0.77, 0))
local InfJumpBtn = createBtn("Inf Jump: OFF", UDim2.new(0.075, 0, 0.88, 0))

-- [ ตัวแปรและระบบการทำงาน ]
local aimbotEnabled, espEnabled, noclipEnabled, infJumpEnabled = false, false, false, false
local walkSpeedValue, jumpPowerValue = 16, 50
local lp = game.Players.LocalPlayer
local camera = game.Workspace.CurrentCamera

-- ฟังก์ชันเช็คการมองเห็น (Visible Check)
local function isVisible(targetPart)
    local origin = camera.CFrame.Position
    local direction = (targetPart.Position - origin).Unit * (targetPart.Position - origin).Magnitude
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {lp.Character, camera}
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local result = game.Workspace:Raycast(origin, direction, rayParams)
    return result == nil or result.Instance:IsDescendantOf(targetPart.Parent)
end

local function getClosestPlayer()
    local closestDist = math.huge
    local target = nil
    for _, p in pairs(game.Players:GetPlayers()) do
        if p ~= lp and p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            local head = p.Character.Head
            local pos, onScreen = camera:WorldToViewportPoint(head.Position)
            if onScreen and isVisible(head) then
                local dist = (Vector2.new(pos.X, pos.Y) - Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)).Magnitude
                if dist < closestDist then closestDist = dist; target = head end
            end
        end
    end
    return target
end

-- [ ระบบปุ่มคลิก ]
ToggleUIBtn.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible end)

AimbotBtn.MouseButton1Click:Connect(function()
    aimbotEnabled = not aimbotEnabled
    AimbotBtn.Text = aimbotEnabled and "Visible Lock: ON" or "Visible Lock: OFF"
    AimbotBtn.BackgroundColor3 = aimbotEnabled and Color3.fromRGB(200, 0, 0) or Color3.fromRGB(50, 50, 50)
end)

ESPBtn.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    ESPBtn.Text = espEnabled and "ESP: ON" or "ESP: OFF"
    ESPBtn.BackgroundColor3 = espEnabled and Color3.fromRGB(0, 170, 120) or Color3.fromRGB(50, 50, 50)
    if not espEnabled then
        for _, p in pairs(game.Players:GetPlayers()) do
            if p.Character and p.Character:FindFirstChild("Head") then
                local e = p.Character.Head:FindFirstChild("KaojaoESP")
                if e then e:Destroy() end
            end
        end
    end
end)

NoclipBtn.MouseButton1Click:Connect(function()
    noclipEnabled = not noclipEnabled
    NoclipBtn.Text = noclipEnabled and "Noclip: ON" or "Noclip: OFF"
    NoclipBtn.BackgroundColor3 = noclipEnabled and Color3.fromRGB(255, 85, 0) or Color3.fromRGB(50, 50, 50)
end)

-- ปุ่ม Fly เรียกใช้ Link ใหม่ตามคำขอ
FlyBtn.MouseButton1Click:Connect(function()
    FlyBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-Fly-gui-v3-30439"))()
    task.wait(0.5)
    FlyBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
end)

InfJumpBtn.MouseButton1Click:Connect(function()
    infJumpEnabled = not infJumpEnabled
    InfJumpBtn.Text = infJumpEnabled and "Inf Jump: ON" or "Inf Jump: OFF"
    InfJumpBtn.BackgroundColor3 = infJumpEnabled and Color3.fromRGB(150, 0, 255) or Color3.fromRGB(50, 50, 50)
end)

SpeedBox.FocusLost:Connect(function(enter) if enter then walkSpeedValue = tonumber(SpeedBox.Text) or 16 end end)
JumpBox.FocusLost:Connect(function(enter) if enter then jumpPowerValue = tonumber(JumpBox.Text) or 50 end end)

-- [ ลูปการทำงาน ]
game:GetService("RunService").RenderStepped:Connect(function()
    local char = lp.Character
    local hum = char and char:FindFirstChild("Humanoid")
    
    if aimbotEnabled then
        local target = getClosestPlayer()
        if target then camera.CFrame = CFrame.new(camera.CFrame.Position, target.Position) end
    end
    
    if hum then
        hum.WalkSpeed = walkSpeedValue
        hum.JumpPower = jumpPowerValue
        hum.UseJumpPower = true
    end

    if noclipEnabled and char then
        for _, v in pairs(char:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end
    end

    if espEnabled then
        for _, p in pairs(game.Players:GetPlayers()) do
            if p ~= lp and p.Character and p.Character:FindFirstChild("Head") then
                local head = p.Character.Head
                local esp = head:FindFirstChild("KaojaoESP") or Instance.new("BillboardGui", head)
                if not head:FindFirstChild("KaojaoESP") then
                    esp.Name = "KaojaoESP"; esp.AlwaysOnTop = true; esp.Size = UDim2.new(0,100,0,50); esp.StudsOffset = Vector3.new(0,3,0)
                    local l = Instance.new("TextLabel", esp); l.Name = "L"; l.BackgroundTransparency = 1; l.Size = UDim2.new(1,0,1,0); l.Font = Enum.Font.GothamBold; l.TextSize = 12; l.TextColor3 = Color3.new(1,1,1); l.TextStrokeTransparency = 0
                end
                local dist = math.floor((lp.Character.Head.Position - head.Position).Magnitude)
                esp.L.Text = p.Name .. "\n[" .. dist .. "m]"
            end
        end
    end
end)

game:GetService("UserInputService").JumpRequest:Connect(function()
    if infJumpEnabled and lp.Character and lp.Character:FindFirstChildOfClass("Humanoid") then
        lp.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
    end
end)

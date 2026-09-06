--// Rayfield GUI - Advanced Script
--// Game Reference: kaojaooo.lua & kaojaooo_201839.lua
--// Features: Character, Aimbot + ESP, Auto Farm (Fishing), Settings

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

--// Load Rayfield
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "KAOJAO HUB | Premium",
   LoadingTitle = "KAOJAO HUB",
   LoadingSubtitle = "by Advanced Scripter",
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "KaojaoHub",
      FileName = "Config"
   },
   Discord = {
      Enabled = true,
      Invite = "yourdiscord",
      RememberJoins = true
   },
   KeySystem = false
})

--// ========================
--// VARIABLES & CONFIG
--// ========================
local Config = {
   Aimbot = {
      Enabled = false,
      FOV = 50,
      ShowFOV = true,
      Wallbang = false,
      Smoothness = 0.15,
      MaxDistance = 1000,
      LockPart = "Head",
      TeamCheck = false
   },
   ESP = {
      Enabled = false,
      ShowName = true,
      ShowDistance = true,
      ShowTool = true,
      MaxDistance = 2000,
      TeamCheck = false
   },
   Farm = {
      Enabled = false,
      Job = "Fishing",
      VehicleType = "Car",
      BaitAmount = 10,
      FishAmount = 10,
      SelectedRod = "FishingRodRegular",
      AutoBuyBait = true
   },
   Character = {
      WalkSpeed = 16,
      JumpPower = 50,
      NoClip = false,
      GodMode = false
   }
}

--// ESP Storage
local ESPObjects = {}
local AimbotTarget = nil
local FOVCircle = Drawing.new("Circle")
FOVCircle.Visible = false
FOVCircle.Thickness = 1.5
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Transparency = 0.7
FOVCircle.Filled = false
FOVCircle.NumSides = 64

--// ========================
--// UTILITY FUNCTIONS
--// ========================
local function GetCharacter(player)
   return player and player.Character
end

local function GetHumanoid(player)
   local char = GetCharacter(player)
   return char and char:FindFirstChildOfClass("Humanoid")
end

local function GetRootPart(player)
   local char = GetCharacter(player)
   return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"))
end

local function GetHead(player)
   local char = GetCharacter(player)
   return char and char:FindFirstChild("Head")
end

local function IsAlive(player)
   local hum = GetHumanoid(player)
   return hum and hum.Health > 0
end

local function GetToolName(player)
   local char = GetCharacter(player)
   if not char then return "None" end
   local tool = char:FindFirstChildOfClass("Tool")
   if tool then return tool.Name end
   return "None"
end

local function GetDistance(player)
   local myRoot = GetRootPart(LocalPlayer)
   local theirRoot = GetRootPart(player)
   if not myRoot or not theirRoot then return math.huge end
   return (myRoot.Position - theirRoot.Position).Magnitude
end

local function IsTeammate(player)
   if not Config.Aimbot.TeamCheck then return false end
   return player.Team == LocalPlayer.Team
end

local function IsVisible(targetPart)
   if Config.Aimbot.Wallbang then return true end
   local origin = Camera.CFrame.Position
   local direction = (targetPart.Position - origin).Unit * (targetPart.Position - origin).Magnitude
   local raycastParams = RaycastParams.new()
   raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
   raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
   local result = Workspace:Raycast(origin, direction, raycastParams)
   if result then
      return result.Instance:IsDescendantOf(targetPart.Parent)
   end
   return true
end

--// ========================
--// ESP SYSTEM
--// ========================
local function CreateESP(player)
   if player == LocalPlayer then return end
   if ESPObjects[player] then return end

   local billboard = Instance.new("BillboardGui")
   billboard.Name = "KaojaoESP"
   billboard.AlwaysOnTop = true
   billboard.Size = UDim2.new(0, 200, 0, 60)
   billboard.StudsOffset = Vector3.new(0, 3, 0)
   billboard.ResetOnSpawn = false

   local nameLabel = Instance.new("TextLabel")
   nameLabel.Name = "Name"
   nameLabel.BackgroundTransparency = 1
   nameLabel.Size = UDim2.new(1, 0, 0.35, 0)
   nameLabel.Position = UDim2.new(0, 0, 0, 0)
   nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
   nameLabel.TextStrokeTransparency = 0
   nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
   nameLabel.Font = Enum.Font.GothamBold
   nameLabel.TextSize = 12
   nameLabel.Parent = billboard

   local distLabel = Instance.new("TextLabel")
   distLabel.Name = "Distance"
   distLabel.BackgroundTransparency = 1
   distLabel.Size = UDim2.new(1, 0, 0.35, 0)
   distLabel.Position = UDim2.new(0, 0, 0.35, 0)
   distLabel.TextColor3 = Color3.fromRGB(0, 255, 150)
   distLabel.TextStrokeTransparency = 0
   distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
   distLabel.Font = Enum.Font.GothamBold
   distLabel.TextSize = 10
   distLabel.Parent = billboard

   local toolLabel = Instance.new("TextLabel")
   toolLabel.Name = "Tool"
   toolLabel.BackgroundTransparency = 1
   toolLabel.Size = UDim2.new(1, 0, 0.35, 0)
   toolLabel.Position = UDim2.new(0, 0, 0.7, 0)
   toolLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
   toolLabel.TextStrokeTransparency = 0
   toolLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
   toolLabel.Font = Enum.Font.GothamBold
   toolLabel.TextSize = 10
   toolLabel.Parent = billboard

   billboard.Parent = game:GetService("CoreGui")
   ESPObjects[player] = {
      Billboard = billboard,
      NameLabel = nameLabel,
      DistLabel = distLabel,
      ToolLabel = toolLabel
   }
end

local function RemoveESP(player)
   if ESPObjects[player] then
      ESPObjects[player].Billboard:Destroy()
      ESPObjects[player] = nil
   end
end

local function UpdateESP()
   for player, objects in pairs(ESPObjects) do
      if not player.Parent or not IsAlive(player) then
         RemoveESP(player)
         continue
      end

      local head = GetHead(player)
      if not head then
         objects.Billboard.Enabled = false
         continue
      end

      local dist = GetDistance(player)
      if dist > Config.ESP.MaxDistance then
         objects.Billboard.Enabled = false
         continue
      end

      if Config.ESP.TeamCheck and IsTeammate(player) then
         objects.Billboard.Enabled = false
         continue
      end

      objects.Billboard.Adornee = head
      objects.Billboard.Enabled = Config.ESP.Enabled

      if Config.ESP.ShowName then
         objects.NameLabel.Text = player.Name
         objects.NameLabel.Visible = true
      else
         objects.NameLabel.Visible = false
      end

      if Config.ESP.ShowDistance then
         objects.DistLabel.Text = string.format("[%.1f m]", dist)
         objects.DistLabel.Visible = true
      else
         objects.DistLabel.Visible = false
      end

      if Config.ESP.ShowTool then
         objects.ToolLabel.Text = "Tool: " .. GetToolName(player)
         objects.ToolLabel.Visible = true
      else
         objects.ToolLabel.Visible = false
      end
   end
end

--// ========================
--// AIMBOT SYSTEM
--// ========================
local function GetClosestPlayerToMouse()
   local closestPlayer = nil
   local shortestDistance = math.huge
   local mousePos = UserInputService:GetMouseLocation()

   for _, player in ipairs(Players:GetPlayers()) do
      if player == LocalPlayer then continue end
      if not IsAlive(player) then continue end
      if IsTeammate(player) then continue end

      local head = GetHead(player)
      if not head then continue end

      local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
      if not onScreen then continue end

      local distFromMouse = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
      if distFromMouse > Config.Aimbot.FOV then continue end

      local distFromChar = GetDistance(player)
      if distFromChar > Config.Aimbot.MaxDistance then continue end

      if not IsVisible(head) then continue end

      if distFromMouse < shortestDistance then
         shortestDistance = distFromMouse
         closestPlayer = player
      end
   end
   return closestPlayer
end

local function AimAt(target)
   if not target then return end
   local char = GetCharacter(target)
   if not char then return end

   local targetPart = char:FindFirstChild(Config.Aimbot.LockPart)
   if not targetPart then return end

   local targetPos = targetPart.Position
   local cameraCF = Camera.CFrame
   local targetCF = CFrame.new(cameraCF.Position, targetPos)

   Camera.CFrame = cameraCF:Lerp(targetCF, Config.Aimbot.Smoothness)
end

--// ========================
--// FARM SYSTEM (FISHING)
--// ========================
local FishingSpots = {
   Vector3.new(0, 0, 0),
   Vector3.new(100, 0, 100),
   Vector3.new(-100, 0, 100)
}

local ShopLocation = Vector3.new(0, 0, 0)
local BestFishingSpot = Vector3.new(0, 0, 0)

local function GetVehicleModel(vehicleType)
   local itemsFolder = ReplicatedStorage:WaitForChild("Items")
   if not itemsFolder then return nil end

   if vehicleType == "Car" then
      local carFolder = itemsFolder:WaitForChild("car")
      local vehicles = {"Civic", "CivicX", "C8", "ATV"}
      for _, vName in ipairs(vehicles) do
         local model = carFolder:FindFirstChild(vName)
         if model then return model end
      end
   elseif vehicleType == "Motorcycle" then
      local bikeFolder = itemsFolder:WaitForChild("bike")
      local bikes = {"DirtBike", "EScooter"}
      for _, bName in ipairs(bikes) do
         local model = bikeFolder:FindFirstChild(bName)
         if model then return model end
      end
   end
   return nil
end

local function HasItem(itemName)
   local backpack = LocalPlayer:FindFirstChild("Backpack")
   local char = LocalPlayer.Character
   if backpack and backpack:FindFirstChild(itemName) then return true end
   if char and char:FindFirstChild(itemName) then return true end
   return false
end

local function EquipItem(itemName)
   local backpack = LocalPlayer:FindFirstChild("Backpack")
   if backpack and backpack:FindFirstChild(itemName) then
      local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
      if hum then
         hum:EquipTool(backpack:FindFirstChild(itemName))
      end
   end
end

local function MoveToPosition(targetPos, speed)
   local char = LocalPlayer.Character
   if not char then return end
   local hrp = char:FindFirstChild("HumanoidRootPart")
   if not hrp then return end

   local distance = (hrp.Position - targetPos).Magnitude
   local duration = distance / (speed or 50)

   local tween = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
      CFrame = CFrame.new(targetPos)
   })
   tween:Play()
   tween.Completed:Wait()
end

local function SpawnVehicle(vehicleType)
   local vehicleModel = GetVehicleModel(vehicleType)
   if not vehicleModel then
      Rayfield:Notify({
         Title = "Farm System",
         Content = "à¹à¸¡à¹à¸à¸à¹à¸¡à¹à¸à¸¥à¸£à¸: " .. vehicleType,
         Duration = 3
      })
      return nil
   end

   local clone = vehicleModel:Clone()
   local char = LocalPlayer.Character
   if char then
      local hrp = char:FindFirstChild("HumanoidRootPart")
      if hrp then
         if clone.PrimaryPart then
            clone:SetPrimaryPartCFrame(hrp.CFrame * CFrame.new(0, 5, -10))
         else
            local firstPart = clone:FindFirstChildOfClass("Part") or clone:FindFirstChildOfClass("MeshPart")
            if firstPart then
               firstPart.CFrame = hrp.CFrame * CFrame.new(0, 5, -10)
            end
         end
         clone.Parent = Workspace
         return clone
      end
   end
   return nil
end

local function DriveToPosition(vehicle, targetPos)
   if not vehicle then return end
   local chassis = vehicle:FindFirstChild("Chassis") or vehicle:FindFirstChildOfClass("Part")
   if not chassis then return end

   local distance = (chassis.Position - targetPos).Magnitude
   local duration = distance / 60

   local tween = TweenService:Create(chassis, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
      CFrame = CFrame.new(targetPos)
   })
   tween:Play()
   tween.Completed:Wait()
end

local function DoFishingFarm()
   if not Config.Farm.Enabled then return end

   local char = LocalPlayer.Character
   if not char then return end

   local hasRod = false
   local rodName = nil
   local rods = {"FishingRodUltimate", "FishingRodPro", "FishingRodAdvanced", "FishingRodRegular"}
   for _, r in ipairs(rods) do
      if HasItem(r) then
         hasRod = true
         rodName = r
         break
      end
   end

   local vehicle = Workspace:FindFirstChild(LocalPlayer.Name .. "_FarmVehicle")
   if not vehicle then
      vehicle = SpawnVehicle(Config.Farm.VehicleType)
      if vehicle then
         vehicle.Name = LocalPlayer.Name .. "_FarmVehicle"
      end
   end

   if not hasRod then
      if vehicle then
         DriveToPosition(vehicle, ShopLocation)
      else
         MoveToPosition(ShopLocation, 50)
      end
      task.wait(2)
   end

   if vehicle then
      DriveToPosition(vehicle, BestFishingSpot)
   else
      MoveToPosition(BestFishingSpot, 50)
   end

   if rodName then
      EquipItem(rodName)
      task.wait(1)
      for i = 1, Config.Farm.FishAmount do
         if not Config.Farm.Enabled then break end
         local rod = char:FindFirstChildOfClass("Tool")
         if rod and rod:FindFirstChild("RemoteEvent") then
            rod.RemoteEvent:FireServer("Cast")
            task.wait(2)
            rod.RemoteEvent:FireServer("Reel")
         end
         task.wait(1.5)
      end
   end
end

--// ========================
--// CHARACTER TAB
--// ========================
local CharacterTab = Window:CreateTab("à¹à¸¡à¸à¸¹à¸à¸±à¸§à¸¥à¸°à¸à¸£", 4483362458)

CharacterTab:CreateSection("à¸£à¸°à¸à¸à¸à¸±à¸§à¸¥à¸°à¸à¸£")

CharacterTab:CreateSlider({
   Name = "à¸à¸§à¸²à¸¡à¹à¸£à¹à¸§à¹à¸à¸à¸²à¸£à¹à¸à¸´à¸ (WalkSpeed)",
   Range = {16, 300},
   Increment = 1,
   Suffix = "Speed",
   CurrentValue = 16,
   Flag = "WalkSpeedSlider",
   Callback = function(Value)
      Config.Character.WalkSpeed = Value
      local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
      if hum then
         hum.WalkSpeed = Value
      end
   end,
})

CharacterTab:CreateSlider({
   Name = "à¸à¸¥à¸±à¸à¸à¸£à¸°à¹à¸à¸ (JumpPower)",
   Range = {50, 300},
   Increment = 1,
   Suffix = "Power",
   CurrentValue = 50,
   Flag = "JumpPowerSlider",
   Callback = function(Value)
      Config.Character.JumpPower = Value
      local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
      if hum then
         hum.JumpPower = Value
      end
   end,
})

CharacterTab:CreateToggle({
   Name = "NoClip (à¹à¸à¸´à¸à¸à¸°à¸¥à¸¸)",
   CurrentValue = false,
   Flag = "NoClipToggle",
   Callback = function(Value)
      Config.Character.NoClip = Value
   end,
})

CharacterTab:CreateSection("à¹à¸à¸´à¸£à¹à¸à¹à¸§à¸­à¸£à¹")

CharacterTab:CreateButton({
   Name = "à¸à¸±à¸à¸¥à¸­à¸à¸¥à¸´à¸à¸à¹à¹à¸à¸´à¸à¹à¸à¸´à¸£à¹à¸à¹à¸§à¸­à¸£à¹",
   Callback = function()
      local link = "roblox://placeId=" .. game.PlaceId .. "&gameInstanceId=" .. game.JobId
      if setclipboard then
         setclipboard(link)
      end
      Rayfield:Notify({
         Title = "Server Link",
         Content = "à¸à¸±à¸à¸¥à¸­à¸à¸¥à¸´à¸à¸à¹à¹à¸à¸´à¸£à¹à¸à¹à¸§à¸­à¸£à¹à¹à¸¥à¹à¸§!",
         Duration = 3
      })
   end,
})

CharacterTab:CreateButton({
   Name = "à¸£à¸µà¸à¸­à¸¢à¹à¸à¸´à¸£à¹à¸à¹à¸§à¸­à¸£à¹à¸à¸µà¹ (Rejoin)",
   Callback = function()
      game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
   end,
})

CharacterTab:CreateButton({
   Name = "à¹à¸à¸´à¸£à¹à¸à¹à¸§à¸­à¸£à¹à¸®à¸­à¸ (Server Hop)",
   Callback = function()
      local Http = game:GetService("HttpService")
      local TPS = game:GetService("TeleportService")
      local Api = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
      local function ListServers(cursor)
         local Raw = game:HttpGet(Api .. ((cursor and "&cursor="..cursor) or ""))
         return Http:JSONDecode(Raw)
      end
      local Servers = ListServers()
      local Server = Servers.data[math.random(1, #Servers.data)]
      TPS:TeleportToPlaceInstance(game.PlaceId, Server.id, LocalPlayer)
   end,
})

--// ========================
--// AIMBOT + ESP TAB
--// ========================
local AimbotTab = Window:CreateTab("à¹à¸¡à¸à¸¹à¹à¸­à¸¡à¸à¸­à¸", 4483362458)

AimbotTab:CreateSection("à¸£à¸°à¸à¸à¹à¸­à¸¡à¸à¸­à¸")

AimbotTab:CreateToggle({
   Name = "à¹à¸à¸´à¸à¹à¸à¹à¸à¸²à¸à¹à¸­à¸¡à¸à¸­à¸",
   CurrentValue = false,
   Flag = "AimbotToggle",
   Callback = function(Value)
      Config.Aimbot.Enabled = Value
   end,
})

AimbotTab:CreateToggle({
   Name = "à¹à¸ªà¸à¸à¸§à¸ FOV",
   CurrentValue = true,
   Flag = "ShowFOVToggle",
   Callback = function(Value)
      Config.Aimbot.ShowFOV = Value
      FOVCircle.Visible = Value and Config.Aimbot.Enabled
   end,
})

AimbotTab:CreateSlider({
   Name = "à¸à¸à¸²à¸à¸§à¸ FOV",
   Range = {10, 800},
   Increment = 1,
   Suffix = "px",
   CurrentValue = 50,
   Flag = "FOVSlider",
   Callback = function(Value)
      Config.Aimbot.FOV = Value
   end,
})

AimbotTab:CreateSlider({
   Name = "à¸à¸§à¸²à¸¡à¸à¸¸à¹à¸¡à¸à¸§à¸¥ (Smoothness)",
   Range = {0.01, 1},
   Increment = 0.01,
   Suffix = "",
   CurrentValue = 0.15,
   Flag = "SmoothnessSlider",
   Callback = function(Value)
      Config.Aimbot.Smoothness = 1 - Value
   end,
})

AimbotTab:CreateSlider({
   Name = "à¸£à¸°à¸¢à¸°à¸à¸²à¸£à¸¥à¹à¸­à¸à¸ªà¸¹à¸à¸ªà¸¸à¸",
   Range = {50, 5000},
   Increment = 10,
   Suffix = "m",
   CurrentValue = 1000,
   Flag = "AimbotMaxDistSlider",
   Callback = function(Value)
      Config.Aimbot.MaxDistance = Value
   end,
})

AimbotTab:CreateDropdown({
   Name = "à¸à¸¸à¸à¸¥à¹à¸­à¸à¹à¸à¹à¸²",
   Options = {"Head", "Torso", "HumanoidRootPart"},
   CurrentOption = "Head",
   Flag = "LockPartDropdown",
   Callback = function(Option)
      Config.Aimbot.LockPart = Option
   end,
})

AimbotTab:CreateToggle({
   Name = "à¸¢à¸´à¸à¸à¸°à¸¥à¸¸à¸à¸³à¹à¸à¸ (Wallbang)",
   CurrentValue = false,
   Flag = "WallbangToggle",
   Callback = function(Value)
      Config.Aimbot.Wallbang = Value
   end,
})

AimbotTab:CreateToggle({
   Name = "à¸à¸£à¸§à¸à¸ªà¸­à¸à¸à¸µà¸¡ (Team Check)",
   CurrentValue = false,
   Flag = "AimbotTeamCheck",
   Callback = function(Value)
      Config.Aimbot.TeamCheck = Value
   end,
})

AimbotTab:CreateSection("à¸£à¸°à¸à¸ ESP")

AimbotTab:CreateToggle({
   Name = "à¹à¸à¸´à¸à¹à¸à¹à¸à¸²à¸ ESP",
   CurrentValue = false,
   Flag = "ESPToggle",
   Callback = function(Value)
      Config.ESP.Enabled = Value
      if Value then
         for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
               CreateESP(player)
            end
         end
      else
         for player, _ in pairs(ESPObjects) do
            RemoveESP(player)
         end
      end
   end,
})

AimbotTab:CreateToggle({
   Name = "à¹à¸ªà¸à¸à¸à¸·à¹à¸­à¸à¸¹à¹à¹à¸¥à¹à¸",
   CurrentValue = true,
   Flag = "ESPNameToggle",
   Callback = function(Value)
      Config.ESP.ShowName = Value
   end,
})

AimbotTab:CreateToggle({
   Name = "à¹à¸ªà¸à¸à¸£à¸°à¸¢à¸°à¸à¸²à¸",
   CurrentValue = true,
   Flag = "ESPDistToggle",
   Callback = function(Value)
      Config.ESP.ShowDistance = Value
   end,
})

AimbotTab:CreateToggle({
   Name = "à¹à¸ªà¸à¸à¸­à¸¸à¸à¸à¸£à¸à¹à¸à¸µà¹à¸à¸·à¸­ (Tool)",
   CurrentValue = true,
   Flag = "ESPToolToggle",
   Callback = function(Value)
      Config.ESP.ShowTool = Value
   end,
})

AimbotTab:CreateSlider({
   Name = "à¸£à¸°à¸¢à¸° ESP à¸ªà¸¹à¸à¸ªà¸¸à¸",
   Range = {100, 10000},
   Increment = 50,
   Suffix = "m",
   CurrentValue = 2000,
   Flag = "ESPMaxDistSlider",
   Callback = function(Value)
      Config.ESP.MaxDistance = Value
   end,
})

--// ========================
--// FARM TAB
--// ========================
local FarmTab = Window:CreateTab("à¹à¸¡à¸à¸¹à¸à¸²à¸£à¹à¸¡", 4483362458)

FarmTab:CreateSection("à¸­à¸²à¸à¸µà¸à¸à¸à¸à¸¥à¸²")

FarmTab:CreateDropdown({
   Name = "à¹à¸¥à¸·à¸­à¸à¸­à¸²à¸à¸µà¸",
   Options = {"Fishing", "Farming", "Mining"},
   CurrentOption = "Fishing",
   Flag = "JobDropdown",
   Callback = function(Option)
      Config.Farm.Job = Option
   end,
})

FarmTab:CreateDropdown({
   Name = "à¹à¸¥à¸·à¸­à¸à¸¢à¸²à¸à¸à¸²à¸«à¸à¸°",
   Options = {"Car", "Motorcycle"},
   CurrentOption = "Car",
   Flag = "VehicleDropdown",
   Callback = function(Option)
      Config.Farm.VehicleType = Option
   end,
})

FarmTab:CreateDropdown({
   Name = "à¹à¸¥à¸·à¸­à¸à¹à¸à¹à¸à¸à¸à¸à¸¥à¸²",
   Options = {"FishingRodRegular", "FishingRodAdvanced", "FishingRodPro", "FishingRodUltimate"},
   CurrentOption = "FishingRodRegular",
   Flag = "RodDropdown",
   Callback = function(Option)
      Config.Farm.SelectedRod = Option
   end,
})

FarmTab:CreateSlider({
   Name = "à¸à¸³à¸à¸§à¸à¹à¸«à¸¢à¸·à¹à¸­à¸à¸µà¹à¸à¸·à¹à¸­",
   Range = {1, 100},
   Increment = 1,
   Suffix = "ea",
   CurrentValue = 10,
   Flag = "BaitAmountSlider",
   Callback = function(Value)
      Config.Farm.BaitAmount = Value
   end,
})

FarmTab:CreateSlider({
   Name = "à¸à¸³à¸à¸§à¸à¸à¸¥à¸²à¸à¸µà¹à¸à¸",
   Range = {1, 100},
   Increment = 1,
   Suffix = "ea",
   CurrentValue = 10,
   Flag = "FishAmountSlider",
   Callback = function(Value)
      Config.Farm.FishAmount = Value
   end,
})

FarmTab:CreateToggle({
   Name = "à¹à¸à¸´à¸à¸à¸²à¸£à¹à¸¡à¸à¸à¸à¸¥à¸²à¸­à¸±à¸à¹à¸à¸¡à¸±à¸à¸´",
   CurrentValue = false,
   Flag = "AutoFarmToggle",
   Callback = function(Value)
      Config.Farm.Enabled = Value
      if Value then
         Rayfield:Notify({
            Title = "Farm System",
            Content = "à¹à¸£à¸´à¹à¸¡à¸à¸²à¸£à¹à¸¡à¸à¸à¸à¸¥à¸²à¸­à¸±à¸à¹à¸à¸¡à¸±à¸à¸´...",
            Duration = 3
         })
      end
   end,
})

FarmTab:CreateButton({
   Name = "à¸à¸·à¹à¸­à¹à¸«à¸¢à¸·à¹à¸­à¸à¸±à¸à¸à¸µ",
   Callback = function()
      Rayfield:Notify({
         Title = "Farm System",
         Content = "à¸à¸³à¸¥à¸±à¸à¸à¸·à¹à¸­à¹à¸«à¸¢à¸·à¹à¸­ " .. Config.Farm.BaitAmount .. " à¸à¸´à¹à¸...",
         Duration = 3
      })
   end,
})

FarmTab:CreateButton({
   Name = "à¹à¸à¸¢à¸±à¸à¸à¸¸à¸à¸à¸à¸à¸¥à¸²à¸à¸±à¸à¸à¸µ",
   Callback = function()
      MoveToPosition(BestFishingSpot, 80)
   end,
})

--// ========================
--// SETTINGS TAB
--// ========================
local SettingsTab = Window:CreateTab("à¸à¸±à¹à¸à¸à¹à¸²", 4483362458)

SettingsTab:CreateSection("à¸à¸²à¸£à¸à¸±à¹à¸à¸à¹à¸²à¸à¸±à¹à¸§à¹à¸")

SettingsTab:CreateKeybind({
   Name = "à¸à¸¸à¹à¸¡à¹à¸à¸´à¸/à¸à¸´à¸ UI",
   CurrentKeybind = "RightShift",
   HoldToInteract = false,
   Flag = "ToggleUIKeybind",
   Callback = function(Keybind)
      Rayfield:ToggleUI()
   end,
})

SettingsTab:CreateButton({
   Name = "à¸£à¸µà¹à¸à¹à¸à¸à¸²à¸£à¸à¸±à¹à¸à¸à¹à¸²",
   Callback = function()
      Rayfield:Destroy()
      task.wait(0.5)
      loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
   end,
})

SettingsTab:CreateButton({
   Name = "à¸à¸´à¸à¸ªà¸à¸£à¸´à¸à¸à¹ (Destroy UI)",
   Callback = function()
      Rayfield:Destroy()
      FOVCircle:Remove()
      for player, _ in pairs(ESPObjects) do
         RemoveESP(player)
      end
   end,
})

SettingsTab:CreateSection("à¸à¹à¸­à¸¡à¸¹à¸¥")

SettingsTab:CreateParagraph({
   Title = "KAOJAO HUB",
   Content = "à¸ªà¸à¸£à¸´à¸à¸à¹à¸à¸£à¸µà¹à¸¡à¸µà¸¢à¸¡à¸ªà¸³à¸«à¸£à¸±à¸à¹à¸à¸¡à¸à¸µà¹\nVersion: 1.0.0\nMade with Rayfield UI"
})

--// ========================
--// CONNECTIONS & LOOPS
--// ========================
Players.PlayerAdded:Connect(function(player)
   if Config.ESP.Enabled and player ~= LocalPlayer then
      CreateESP(player)
   end
end)

Players.PlayerRemoving:Connect(function(player)
   RemoveESP(player)
end)

RunService.RenderStepped:Connect(function()
   if Config.Aimbot.Enabled and Config.Aimbot.ShowFOV then
      FOVCircle.Visible = true
      FOVCircle.Position = UserInputService:GetMouseLocation()
      FOVCircle.Radius = Config.Aimbot.FOV
   else
      FOVCircle.Visible = false
   end

   if Config.Aimbot.Enabled then
      if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
         local target = GetClosestPlayerToMouse()
         if target then
            AimAt(target)
         end
      end
   end

   if Config.ESP.Enabled then
      UpdateESP()
   end

   if Config.Character.NoClip and LocalPlayer.Character then
      for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
         if part:IsA("BasePart") then
            part.CanCollide = false
         end
      end
   end
end)

spawn(function()
   while true do
      task.wait(1)
      if Config.Farm.Enabled and Config.Farm.Job == "Fishing" then
         pcall(DoFishingFarm)
      end
   end
end)

spawn(function()
   while true do
      task.wait(0.1)
      local char = LocalPlayer.Character
      if char then
         local hum = char:FindFirstChildOfClass("Humanoid")
         if hum then
            if hum.WalkSpeed ~= Config.Character.WalkSpeed and Config.Character.WalkSpeed ~= 16 then
               hum.WalkSpeed = Config.Character.WalkSpeed
            end
            if hum.JumpPower ~= Config.Character.JumpPower and Config.Character.JumpPower ~= 50 then
               hum.JumpPower = Config.Character.JumpPower
            end
         end
      end
   end
end)

Rayfield:Notify({
   Title = "KAOJAO HUB",
   Content = "à¹à¸«à¸¥à¸à¸ªà¸à¸£à¸´à¸à¸à¹à¸ªà¸³à¹à¸£à¹à¸à¹à¸¥à¹à¸§! à¸à¸£à¹à¸­à¸¡à¹à¸à¹à¸à¸²à¸",
   Duration = 5
})

Rayfield:LoadConfiguration()


local player = game.Players.LocalPlayer
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

-- Персонаж и гуманоид
local function getCharacter()
	return player.Character or player.CharacterAdded:Wait()
end

local function getHumanoid(char)
	return char:WaitForChild("Humanoid")
end

local char = getCharacter()
local humanoid = getHumanoid(char)

player.CharacterAdded:Connect(function(newChar)
	char = newChar
	humanoid = getHumanoid(char)
end)

---------------------------------------------------------
-- Загрузка Rayfield UI
---------------------------------------------------------
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Custom Hub | Enhanced",
   LoadingTitle = "Загрузка скрипта...",
   LoadingSubtitle = "by You",
   ConfigurationSaving = {
      Enabled = false,
      FolderName = nil, 
      FileName = "CustomHub"
   },
   Discord = {
      Enabled = false,
      Invite = "noinvitelink", 
      RememberJoins = true 
   },
   KeySystem = false, 
})

-- Вкладки с красивыми иконками (используются Lucide Icons)
local MoveTab = Window:CreateTab("Передвижение", "person-standing")
local VisualTab = Window:CreateTab("Визуалы", "eye")
local PlayerTab = Window:CreateTab("Игроки", "users")
local MiscTab = Window:CreateTab("Сервер / Разное", "server")
local NewTab = Window:CreateTab("Новое", "sparkles")

Rayfield:Notify({
   Title = "Скрипт загружен",
   Content = "Добро пожаловать в обновленный GUI!",
   Duration = 5,
   Image = "check",
})

---------------------------------------------------------
-- ВИЗУАЛЫ (ESP) [Оригинальная логика сохранена]
---------------------------------------------------------
local espOn = false

local function createESP(plr)
    if plr ~= player and plr.Character and plr.Character:FindFirstChild("Head") then
        local head = plr.Character.Head
        if not head:FindFirstChild("ESP") then
            local bb = Instance.new("BillboardGui")
            bb.Name = "ESP"
            bb.Size = UDim2.new(0, 100, 0, 20)
            bb.AlwaysOnTop = true
            bb.Adornee = head
            bb.Parent = head

            local lbl = Instance.new("TextLabel", bb)
            lbl.Size = UDim2.new(1, 0, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.TextColor3 = Color3.fromRGB(255, 0, 0)
            lbl.TextStrokeTransparency = 0.3
            lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
            lbl.Text = plr.Name
            lbl.TextScaled = true
        end
    end
end

local function removeESP(plr)
    if plr.Character and plr.Character:FindFirstChild("Head") then
        local esp = plr.Character.Head:FindFirstChild("ESP")
        if esp then esp:Destroy() end
    end
end

local function updateESP()
    for _, plr in pairs(game.Players:GetPlayers()) do
        if espOn then
            createESP(plr)
        else
            removeESP(plr)
        end
    end
end

VisualTab:CreateToggle({
   Name = "Включить ESP",
   CurrentValue = false,
   Flag = "ESPToggle", 
   Callback = function(Value)
        espOn = Value
        updateESP()
   end,
})

game.Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        if espOn then
            task.wait(1)
            createESP(plr)
        end
    end)
end)

---------------------------------------------------------
-- ПЕРЕДВИЖЕНИЕ (Noclip, WalkSpeed, JumpPower, Fly)
---------------------------------------------------------
local noclip = false

MoveTab:CreateToggle({
   Name = "Noclip",
   CurrentValue = false,
   Flag = "NoclipToggle",
   Callback = function(Value)
        noclip = Value
   end,
})

RunService.Stepped:Connect(function()
    if noclip and char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end)

MoveTab:CreateSlider({
   Name = "Скорость ходьбы (WalkSpeed)",
   Range = {16, 500},
   Increment = 1,
   Suffix = "Speed",
   CurrentValue = 16,
   Flag = "WalkSpeedSlider", 
   Callback = function(Value)
        if humanoid then humanoid.WalkSpeed = Value end
   end,
})

MoveTab:CreateSlider({
   Name = "Сила прыжка (JumpPower)",
   Range = {50, 500},
   Increment = 1,
   Suffix = "Power",
   CurrentValue = 50,
   Flag = "JumpPowerSlider", 
   Callback = function(Value)
        if humanoid then humanoid.JumpPower = Value end
   end,
})

-- Оригинальный полет (кнопка F сохранена, плюс добавлен бинд в UI)
local flying = false
local flyForce
local flySpeed = 50

local FlyToggle = MoveTab:CreateKeybind({
   Name = "Полет (Нажми F)",
   CurrentKeybind = "F",
   HoldToInteract = false,
   Flag = "FlyBind",
   Callback = function(Keybind)
        flying = not flying
        local char = player.Character
        if flying and char then
            local humanoidRootPart = char:FindFirstChild("HumanoidRootPart")
            if humanoidRootPart then
                flyForce = Instance.new("BodyVelocity")
                flyForce.Name = "FlyForce"
                flyForce.MaxForce = Vector3.new(40000, 40000, 40000)
                flyForce.Velocity = Vector3.new(0, 0, 0)
                flyForce.Parent = humanoidRootPart
                
                if char:FindFirstChild("Humanoid") then
                    char.Humanoid.PlatformStand = true
                end
            end
        else
            if flyForce then
                flyForce:Destroy()
                flyForce = nil
            end
            if char and char:FindFirstChild("Humanoid") then
                char.Humanoid.PlatformStand = false
            end
        end
   end,
})

UIS.InputChanged:Connect(function(input)
    if flying and flyForce and input.UserInputType == Enum.UserInputType.Keyboard then
        local direction = Vector3.new(0, 0, 0)
        
        if UIS:IsKeyDown(Enum.KeyCode.W) then direction = direction + (workspace.CurrentCamera.CFrame.LookVector * flySpeed) end
        if UIS:IsKeyDown(Enum.KeyCode.S) then direction = direction - (workspace.CurrentCamera.CFrame.LookVector * flySpeed) end
        if UIS:IsKeyDown(Enum.KeyCode.A) then direction = direction - (workspace.CurrentCamera.CFrame.RightVector * flySpeed) end
        if UIS:IsKeyDown(Enum.KeyCode.D) then direction = direction + (workspace.CurrentCamera.CFrame.RightVector * flySpeed) end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then direction = direction + Vector3.new(0, flySpeed, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then direction = direction - Vector3.new(0, flySpeed, 0) end
        
        flyForce.Velocity = direction
    end
end)

---------------------------------------------------------
-- ИГРОКИ (Телепорт)
---------------------------------------------------------
local function getPlayerNames()
    local list = {}
    for _, plr in pairs(game.Players:GetPlayers()) do
        if plr ~= player then
            table.insert(list, plr.Name)
        end
    end
    return list
end

local TPDropdown = PlayerTab:CreateDropdown({
   Name = "Телепорт к игроку",
   Options = getPlayerNames(),
   CurrentOption = {"Выбрать игрока"},
   MultipleOptions = false,
   Flag = "TPDropdown", 
   Callback = function(Option)
        local targetName = Option[1]
        local targetPlr = game.Players:FindFirstChild(targetName)
        if targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart") and player.Character then
            player.Character:MoveTo(targetPlr.Character.HumanoidRootPart.Position + Vector3.new(2, 0, 2))
        end
   end,
})

PlayerTab:CreateButton({
   Name = "Обновить список игроков",
   Callback = function()
        TPDropdown:Refresh(getPlayerNames())
   end,
})

---------------------------------------------------------
-- СЕРВЕР И РАЗНОЕ (Rejoin, Server Hop, Kick)
---------------------------------------------------------
MiscTab:CreateButton({
   Name = "Перезайти (Rejoin)",
   Callback = function()
        TeleportService:Teleport(game.PlaceId, player)
   end,
})

MiscTab:CreateButton({
   Name = "Сменить сервер (Server Hop)",
   Callback = function()
        local servers = {}
        local success, result = pcall(function()
            return HttpService:JSONDecode(game:HttpGet(string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)))
        end)
        
        if success and result and result.data then
            for _, s in ipairs(result.data) do
                if s.playing < s.maxPlayers and s.id ~= game.JobId then
                    table.insert(servers, s.id)
                end
            end
            if #servers > 0 then
                local randomServer = servers[math.random(1, #servers)]
                TeleportService:TeleportToPlaceInstance(game.PlaceId, randomServer, player)
            else
                Rayfield:Notify({Title = "Ошибка", Content = "Свободных серверов нет", Duration = 3})
            end
        else
            Rayfield:Notify({Title = "Ошибка", Content = "Ошибка подключения", Duration = 3})
        end
   end,
})

MiscTab:CreateButton({
   Name = "Кикнуть себя",
   Callback = function()
        player:Kick("Вы кикнули себя через GUI")
   end,
})

MiscTab:CreateButton({
   Name = "Уничтожить интерфейс (Destroy GUI)",
   Callback = function()
        Rayfield:Destroy()
   end,
})

---------------------------------------------------------
-- 🌟 НОВЫЕ ФУНКЦИИ (Добавлено по твоей просьбе)
---------------------------------------------------------
local infJump = false
UIS.JumpRequest:Connect(function()
    if infJump and humanoid then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

NewTab:CreateToggle({
   Name = "Бесконечный прыжок (Inf Jump)",
   CurrentValue = false,
   Flag = "InfJumpToggle",
   Callback = function(Value)
        infJump = Value
   end,
})

local origAmbient = game.Lighting.Ambient
local origOutdoor = game.Lighting.OutdoorAmbient
local origBrightness = game.Lighting.Brightness

NewTab:CreateToggle({
   Name = "Яркий свет (FullBright)",
   CurrentValue = false,
   Flag = "FullBrightToggle",
   Callback = function(Value)
        if Value then
            game.Lighting.Ambient = Color3.new(1, 1, 1)
            game.Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
            game.Lighting.Brightness = 2
        else
            game.Lighting.Ambient = origAmbient
            game.Lighting.OutdoorAmbient = origOutdoor
            game.Lighting.Brightness = origBrightness
        end
   end,
})

NewTab:CreateSlider({
   Name = "Гравитация",
   Range = {0, 500},
   Increment = 1,
   Suffix = "Gravity",
   CurrentValue = math.floor(workspace.Gravity),
   Flag = "GravitySlider", 
   Callback = function(Value)
        workspace.Gravity = Value
   end,
})

NewTab:CreateSlider({
   Name = "Поле зрения (FOV)",
   Range = {70, 120},
   Increment = 1,
   Suffix = "FOV",
   CurrentValue = 70,
   Flag = "FOVSlider", 
   Callback = function(Value)
        workspace.CurrentCamera.FieldOfView = Value
   end,
})

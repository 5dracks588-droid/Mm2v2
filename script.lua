local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Murder Mystery 2",
   LoadingTitle = "MM2 Target Hub",
   LoadingSubtitle = "Desenvolvido por Gemini",
   ConfigurationSaving = {Enabled = false}
 })

-- Serviços Principais
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Variáveis de Controle (Aimbot)
local AimbotEnabled = false
local TargetType = "Murderer"
local FovVisible = false
local FovSize = 100

-- Variáveis de Controle (ESP)
local EspEnabled = false
local GunEspEnabled = false

-- Criando o Círculo do FOV (Vermelho e Fixo)
local FOVCircle = Drawing.new("Circle")
FOVCircle.Color = Color3.fromRGB(255, 0, 0)
FOVCircle.Thickness = 2
FOVCircle.Transparency = 1
FOVCircle.Filled = false
FOVCircle.Visible = false

-- Função de identificação instantânea de papéis
local function GetPlayerRole(player)
    if not player then return "Innocent" end
    
    if player:FindFirstChild("PlayerData") and player.PlayerData:FindFirstChild("Role") then
        return player.PlayerData.Role.Value
    end
    
    local backpack = player:FindFirstChild("Backpack")
    local char = player.Character
    if (backpack and backpack:FindFirstChild("Knife")) or (char and char:FindFirstChild("Knife")) then
        return "Murderer"
    elseif (backpack and backpack:FindFirstChild("Gun")) or (char and char:FindFirstChild("Gun")) then
        return "Sheriff"
    end
    
    return "Innocent"
end

-- Função para achar o alvo do Aimbot
local function GetClosestPlayerToCenter()
    local closestPlayer = nil
    local shortestDistance = FovSize
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            local role = GetPlayerRole(p)
            if role == TargetType then
                local pos, onScreen = Camera:WorldToViewportPoint(p.Character.Head.Position)
                if onScreen then
                    local distance = (Vector2.new(pos.X, pos.Y) - screenCenter).Magnitude
                    if distance < shortestDistance then
                        closestPlayer = p.Character.Head
                        shortestDistance = distance
                    end
                end
            end
        end
    end
    return closestPlayer
end

-- Função para localizar a arma dropada no mapa
local function FindDroppedGun()
    local gun = workspace:FindFirstChild("GunDrop")
    if gun then return gun end
    
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name == "GunDrop" or (obj:IsA("Model") and obj:FindFirstChild("GunDrop")) then
            return obj:FindFirstChild("GunDrop") or obj
        end
    end
    return nil
end

-- Loop de Atualização Geral (Aimbot, ESP e Arma Dropada)
RunService.RenderStepped:Connect(function()
    -- Atualização do FOV
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    FOVCircle.Position = screenCenter
    FOVCircle.Radius = FovSize
    FOVCircle.Visible = FovVisible

    -- Lógica do Aimbot
    if AimbotEnabled then
        local target = GetClosestPlayerToCenter()
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end
    end

    -- Lógica do ESP de Jogadores (Apenas Contorno)
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChild("HumanoidRootPart") then
            local char = p.Character
            local role = GetPlayerRole(p)
            
            local teamColor = Color3.fromRGB(0, 255, 0) -- Verde (Innocent)
            if role == "Murderer" then 
                teamColor = Color3.fromRGB(255, 0, 0) -- Vermelho
            elseif role == "Sheriff" then 
                teamColor = Color3.fromRGB(0, 0, 255) -- Azul
            end

            if EspEnabled and char.Humanoid.Health > 0 then
                local highlight = char:FindFirstChild("ESP_Highlight") or Instance.new("Highlight", char)
                highlight.Name = "ESP_Highlight"
                highlight.FillTransparency = 1 
                highlight.OutlineColor = teamColor 
                highlight.OutlineTransparency = 0
                highlight.Enabled = true

                local gui = char:FindFirstChild("ESP_Gui") or Instance.new("BillboardGui", char)
                gui.Name = "ESP_Gui"
                gui.AlwaysOnTop = true
                gui.Size = UDim2.new(0, 200, 0, 60)
                gui.Adornee = char.Head
                gui.ExtentsOffset = Vector3.new(0, 3, 0)

                local label = gui:FindFirstChild("TextLabel") or Instance.new("TextLabel", gui)
                label.BackgroundTransparency = 1
                label.Size = UDim2.new(1, 0, 1, 0)
                label.Font = Enum.Font.SourceSansBold
                label.TextSize = 14
                label.TextColor3 = teamColor
                label.TextStrokeTransparency = 0 
                
                -- Ajustado para refletir a distância visual real do ambiente
                local distanceInStuds = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")) and (LocalPlayer.Character.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude or 0
                local distanceCalculated = math.floor(distanceInStuds)

                label.Text = p.Name .. "\n" .. role .. "\n" .. tostring(distanceCalculated) .. " m"
                label.Parent = gui
                gui.Parent = char
            else
                if char:FindFirstChild("ESP_Highlight") then char.ESP_Highlight:Destroy() end
                if char:FindFirstChild("ESP_Gui") then char.ESP_Gui:Destroy() end
            end
        end
    end

    -- Lógica do ESP da Arma Dropada (Amarela)
    local gunDrop = FindDroppedGun()
    if gunDrop and GunEspEnabled then
        local targetPart = gunDrop:IsA("BasePart") and gunDrop or gunDrop:FindFirstChildWhichIsA("BasePart")
        
        if targetPart then
            local gunHighlight = gunDrop:FindFirstChild("Gun_Highlight") or Instance.new("Highlight", gunDrop)
            gunHighlight.Name = "Gun_Highlight"
            gunHighlight.FillColor = Color3.fromRGB(255, 255, 0) -- Amarelo
            gunHighlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            gunHighlight.FillTransparency = 0.5
            gunHighlight.OutlineTransparency = 0
            gunHighlight.Enabled = true

            local gunGui = gunDrop:FindFirstChild("Gun_Gui") or Instance.new("BillboardGui", gunDrop)
            gunGui.Name = "Gun_Gui"
            gunGui.AlwaysOnTop = true
            gunGui.Size = UDim2.new(0, 200, 0, 40)
            gunGui.Adornee = targetPart
            gunGui.ExtentsOffset = Vector3.new(0, 2, 0)

            local gunLabel = gunGui:FindFirstChild("TextLabel") or Instance.new("TextLabel", gunGui)
            gunLabel.BackgroundTransparency = 1
            gunLabel.Size = UDim2.new(1, 0, 1, 0)
            gunLabel.Font = Enum.Font.SourceSansBold
            gunLabel.TextSize = 16
            gunLabel.TextColor3 = Color3.fromRGB(255, 255, 0) -- Amarelo
            gunLabel.TextStrokeTransparency = 0
            
            -- Ajustado para refletir a distância visual real do ambiente
            local distanceInStuds = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")) and (LocalPlayer.Character.HumanoidRootPart.Position - targetPart.Position).Magnitude or 0
            local distanceCalculated = math.floor(distanceInStuds)
            
            gunLabel.Text = "Arma Dropada\n" .. tostring(distanceCalculated) .. " m"
            gunLabel.Parent = gunGui
            gunGui.Parent = gunDrop
        end
    else
        for _, obj in ipairs(workspace:GetChildren()) do
            if obj.Name == "GunDrop" or (obj:IsA("Model") and obj.Name == "GunDrop") then
                if obj:FindFirstChild("Gun_Highlight") then obj.Gun_Highlight:Destroy() end
                if obj:FindFirstChild("Gun_Gui") then obj.Gun_Gui:Destroy() end
            end
        end
    end
end)

-- Abas do Menu
local AimbotTab = Window:CreateTab("Aimbot", 4483362458)
local EspTab = Window:CreateTab("Visual (ESP)", 4483362458)

-- Configurações da Aba Aimbot
AimbotTab:CreateToggle({
   Name = "Ativar Aimbot",
   CurrentValue = false,
   Callback = function(Value) AimbotEnabled = Value end,
})

AimbotTab:CreateDropdown({
   Name = "Focar em:",
   Options = {"Murderer", "Sheriff", "Innocent"},
   CurrentOption = {"Murderer"},
   MultipleOptions = false,
   Callback = function(Option) TargetType = Option[1] end,
})

AimbotTab:CreateToggle({
   Name = "Ativar Círculo FOV",
   CurrentValue = false,
   Callback = function(Value) FovVisible = Value end,
})

AimbotTab:CreateSlider({
   Name = "Tamanho do FOV",
   Range = {30, 500},
   Increment = 5,
   CurrentValue = 100,
   Callback = function(Value) FovSize = Value end,
})

-- Configurações da Aba ESP
EspTab:CreateToggle({
   Name = "Ativar ESP Jogadores (Contorno)",
   CurrentValue = false,
   Callback = function(Value) EspEnabled = Value end,
})

EspTab:CreateToggle({
   Name = "Ativar ESP Arma Dropada",
   CurrentValue = false,
   Callback = function(Value) GunEspEnabled = Value end,
})


-- Aimbot e Hitbox Script Avançado para Roblox

-- Configurações
local AimbotEnabled = true
local HitboxEnabled = true
local HitboxSize = Vector3.new(10, 10, 10)  -- Tamanho do hitbox (ajuste conforme necessário)
local SmoothAimSpeed = 5  -- Velocidade do smooth aim
local PredictionTime = 0.1  -- Tempo de predição de movimento (em segundos)
local PriorityTargets = {}  -- Lista de nomes de jogadores para priorizar

-- Função para encontrar o jogador mais próximo
local function findClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = math.huge

    for _, player in ipairs(game.Players:GetPlayers()) do
        if player ~= game.Players.LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local distance = (player.Character.HumanoidRootPart.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).magnitude
            if distance < shortestDistance then
                closestPlayer = player
                shortestDistance = distance
            end
        end
    end

    return closestPlayer, shortestDistance
end

-- Função para predizer a posição do jogador
local function predictPlayerPosition(player)
    if player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        local velocity = player.Character.HumanoidRootPart.Velocity
        local predictedPosition = player.Character.HumanoidRootPart.Position + (velocity * PredictionTime)
        return predictedPosition
    end
    return nil
end

-- Função para ajustar a câmera para o jogador alvo com smooth aim
local function smoothAimAtPlayer(targetPosition)
    local camera = workspace.CurrentCamera
    local currentCFrame = camera.CFrame
    local lookVector = (targetPosition - currentCFrame.Position).unit
    local newCFrame = CFrame.new(currentCFrame.Position, currentCFrame.Position + lookVector)
    camera.CFrame = currentCFrame:Lerp(newCFrame, SmoothAimSpeed * game:GetService("RunService").RenderStepped.DeltaTime)
end

-- Função para expandir o hitbox do jogador alvo
local function expandHitbox(player)
    if player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        local hitbox = Instance.new("SelectionBox")
        hitbox.Adornee = player.Character.HumanoidRootPart
        hitbox.Size = HitboxSize
        hitbox.Parent = player.Character
    end
end

-- Função para priorizar alvos específicos
local function prioritizeTargets()
    for _, player in ipairs(game.Players:GetPlayers()) do
        if table.find(PriorityTargets, player.Name) then
            return player
        end
    end
    return nil
end

-- Loop principal
game:GetService("RunService").RenderStepped:Connect(function()
    if AimbotEnabled then
        local priorityPlayer = prioritizeTargets()
        local targetPlayer = priorityPlayer or findClosestPlayer()
        local targetPosition = predictPlayerPosition(targetPlayer)
        if targetPosition then
            smoothAimAtPlayer(targetPosition)
        end
    end

    if HitboxEnabled then
        local closestPlayer, _ = findClosestPlayer()
        expandHitbox(closestPlayer)
    end
end)

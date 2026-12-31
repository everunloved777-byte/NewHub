-- Script | SUBSTITUI o seu script antigo de overhead
-- Mantenha dentro dele: o "Overhead" e a pasta "Badges"
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

---------------------------------------------------------------- CONFIGURAÇÕES
local GamePassVip = 1697430780
local Youtubers = { "" }
local Developers = { "Suesa186", "cleytindopao136495" }
local VipGratuito = { "Suesa186", "cleytindopao136495" }
----------------------------------------------------------------

local OverheadTemplate = script:WaitForChild("Overhead")
local BadgesFolder = script:WaitForChild("Badges")
local OverheadEvents = ReplicatedStorage:WaitForChild("OverheadEvents")
local deviceEvent = OverheadEvents:WaitForChild("Device")
local afkEvent = OverheadEvents:WaitForChild("AFK")

local playerPlatforms, playerAFK = {}, {}

local function temVip(player)
	if table.find(VipGratuito, player.Name) then return true end
	local ok, tem = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, GamePassVip)
	end)
	return ok and tem
end

local function addBadge(frame, nome)
	local badge = nome and BadgesFolder:FindFirstChild(nome)
	if badge and not frame:FindFirstChild(nome) then badge:Clone().Parent = frame end
end

local function sequencia(cor, vip)
	if not vip then return ColorSequence.new(cor) end
	local branco = Color3.new(1, 1, 1)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, cor), ColorSequenceKeypoint.new(0.33, cor),
		ColorSequenceKeypoint.new(0.46, branco), ColorSequenceKeypoint.new(0.49, branco),
		ColorSequenceKeypoint.new(0.64, cor), ColorSequenceKeypoint.new(1, cor),
	})
end

local function rgbVip(gradient)
	local hue, conexao = 0, nil
	conexao = RunService.Heartbeat:Connect(function(dt)
		if not gradient:IsDescendantOf(game) then conexao:Disconnect() return end
		hue = (hue + dt * 0.08) % 1
		gradient.Color = sequencia(Color3.fromHSV(hue, 0.45, 0.75), true)
	end)
	gradient.Offset = Vector2.new(0, -9)
	TweenService:Create(gradient, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1),
		{ Offset = Vector2.new(0, 9) }):Play()
end

-- O material original fica guardado na própria peça, então nunca se perde
local function material(parte, afk)
	if not parte:IsA("BasePart") or parte:FindFirstAncestorOfClass("Tool") then return end
	local original = parte:GetAttribute("MaterialOriginal")
	if afk then
		if not original then parte:SetAttribute("MaterialOriginal", parte.Material.Name) end
		parte.Material = Enum.Material.ForceField
	elseif original then
		parte.Material = Enum.Material[original]
		parte:SetAttribute("MaterialOriginal", nil)
	end
end

local function aplicarAFK(player)
	local character = player.Character
	if not character then return end
	local afk = playerAFK[player] == true
	for _, parte in ipairs(character:GetDescendants()) do material(parte, afk) end

	local head = character:FindFirstChild("Head")
	local overhead = head and head:FindFirstChild("Overhead")
	if not overhead then return end
	local label, badges = overhead:FindFirstChild("AFK"), overhead:FindFirstChild("Badges")
	if label then label.Visible = afk end
	if badges then badges.Visible = not afk end
end

local function montar(player, character)
	local head = character:WaitForChild("Head")
	local leaderstats = player:WaitForChild("leaderstats")
	local overhead = OverheadTemplate:Clone()
	overhead.Adornee = head
	overhead.Parent = head

	local nomeLabel = overhead:WaitForChild("Player")
	local patenteLabel = overhead:WaitForChild("Patente")
	local divisaoLabel = overhead:WaitForChild("Divisão")
	local badges = overhead:WaitForChild("Badges")
	overhead:WaitForChild("AFK").Visible = false

	local function ligar(label, valor)
		label.Text = valor.Value
		local c = valor.Changed:Connect(function(v) label.Text = v end)
		label.Destroying:Connect(function() c:Disconnect() end)
	end
	ligar(patenteLabel, leaderstats:WaitForChild("Patente"))
	ligar(divisaoLabel, leaderstats:WaitForChild("Divisão"))

	local gradient = nomeLabel:FindFirstChildOfClass("UIGradient")
	-- atributos vêm do EBSistema (disfarce)
	local nome = player:GetAttribute("EB_Nome") or player.Name
	local vip = player:GetAttribute("EB_Elite")
	if vip == nil then vip = temVip(player) end
	nomeLabel.Text = (vip and "[ELITE] @" or "@") .. nome
	if gradient then
		if vip then
			rgbVip(gradient)
		else
			local function pintar() gradient.Color = sequencia(player.TeamColor.Color, false) end
			pintar()
			local c = player:GetPropertyChangedSignal("TeamColor"):Connect(pintar)
			gradient.Destroying:Connect(function() c:Disconnect() end)
		end
	end

	task.spawn(function()
		local limite = os.clock() + 15
		while not playerPlatforms[player] and os.clock() < limite do task.wait(0.2) end
		if vip then addBadge(badges, "Vip") end
		local dev = player:GetAttribute("EB_Dev")
		if dev == nil then dev = table.find(Developers, player.Name) ~= nil end
		if dev then addBadge(badges, "Developer") end
		if nome == player.Name and table.find(Youtubers, player.Name) then addBadge(badges, "Youtuber") end
		addBadge(badges, playerPlatforms[player])
	end)

	if playerAFK[player] then aplicarAFK(player) end
end

afkEvent.OnServerEvent:Connect(function(player, afk)
	playerAFK[player] = afk == true
	aplicarAFK(player)
end)

deviceEvent.OnServerEvent:Connect(function(player, plataforma)
	if type(plataforma) == "string" then playerPlatforms[player] = plataforma end
end)

local function personagem(player, character)
	character.DescendantAdded:Connect(function(parte)
		if playerAFK[player] then task.defer(material, parte, true) end
	end)
	montar(player, character)
end

local function entrou(player)
	player.CharacterAdded:Connect(function(character) personagem(player, character) end)
	if player.Character then task.spawn(personagem, player, player.Character) end

	-- refaz a tag quando o disfarce muda
	player:GetAttributeChangedSignal("EB_Visual"):Connect(function()
		local character = player.Character
		local head = character and character:FindFirstChild("Head")
		local antigo = head and head:FindFirstChild("Overhead")
		if antigo then
			antigo:Destroy()
			montar(player, character)
		end
	end)
end

Players.PlayerAdded:Connect(entrou)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(entrou, p) end

Players.PlayerRemoving:Connect(function(player)
	playerPlatforms[player], playerAFK[player] = nil, nil
end)

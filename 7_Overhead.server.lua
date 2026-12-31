-- Script | SUBSTITUI o seu script antigo de overhead
-- Mantenha dentro dele: o "Overhead" e a pasta "Badges"
local DataStoreService = game:GetService("DataStoreService")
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

local playerPlatforms, playerAFK, materiais = {}, {}, {}
local teamStore = DataStoreService:GetDataStore("TeamData")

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

local function aplicarAFK(player)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	local overhead = head and head:FindFirstChild("Overhead")
	if not overhead then return end
	local afk = playerAFK[player] == true
	local label, badges = overhead:FindFirstChild("AFK"), overhead:FindFirstChild("Badges")
	if label then label.Visible = afk end
	if badges then badges.Visible = not afk end

	materiais[player] = materiais[player] or setmetatable({}, { __mode = "k" })
	for _, parte in ipairs(character:GetDescendants()) do
		if parte:IsA("BasePart") then
			if afk then
				materiais[player][parte] = materiais[player][parte] or parte.Material
				parte.Material = Enum.Material.ForceField
			elseif materiais[player][parte] then
				parte.Material = materiais[player][parte]
				materiais[player][parte] = nil
			end
		end
	end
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
	local vip = temVip(player)
	nomeLabel.Text = (vip and "[ELITE] @" or "@") .. player.Name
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
		if table.find(Developers, player.Name) then addBadge(badges, "Developer") end
		if table.find(Youtubers, player.Name) then addBadge(badges, "Youtuber") end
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

local function entrou(player)
	player.CharacterAdded:Connect(function(character) montar(player, character) end)
	if player.Character then task.spawn(montar, player, player.Character) end

	-- restaura o time salvo (times de divisão são conferidos pelo EBSistema)
	local ok, salvo = pcall(function() return teamStore:GetAsync(player.UserId) end)
	if ok and salvo then
		player.TeamColor = BrickColor.new(salvo)
		player:LoadCharacter()
	end
	player:GetPropertyChangedSignal("TeamColor"):Connect(function()
		pcall(function() teamStore:SetAsync(player.UserId, player.TeamColor.Name) end)
	end)
end

Players.PlayerAdded:Connect(entrou)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(entrou, p) end

Players.PlayerRemoving:Connect(function(player)
	pcall(function() teamStore:SetAsync(player.UserId, player.TeamColor.Name) end)
	playerPlatforms[player], playerAFK[player], materiais[player] = nil, nil, nil
end)

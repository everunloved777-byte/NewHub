-- ModuleScript | Nome: EBDados | Local: ServerScriptService
-- Fonte da verdade: o servidor. O leaderstats é só um espelho.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local C = require(ReplicatedStorage:WaitForChild("EBConfig"))
local Whitelist = require(script.Parent:WaitForChild("Whitelist"))

local store = DataStoreService:GetDataStore("EB_Perfis_v1")
local storeAntigo = DataStoreService:GetDataStore("LeaderstatsData")

local D = { perfis = {}, disfarces = {}, aoMudar = {} } -- disfarce vale só neste servidor

function D.EhCriador(player)
	if game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId then
		return true
	end
	return table.find(Whitelist.Criadores, player.Name) ~= nil
end

local function tentar(fn)
	for i = 1, 3 do
		local ok, res = pcall(fn)
		if ok then return true, res end
		warn("[EB] DataStore:", res)
		task.wait(i)
	end
	return false
end

local function copiar(t)
	if type(t) ~= "table" then return t end
	local novo = {}
	for k, v in pairs(t) do novo[k] = copiar(v) end
	return novo
end

function D.Salvar(player)
	local perfil = D.perfis[player]
	if not perfil then return end -- nunca salva por cima se não carregou
	local foto = copiar(perfil)
	tentar(function()
		store:UpdateAsync("u_" .. player.UserId, function() return foto end)
	end)
end

local function aplicarRegras(player, perfil)
	if D.EhCriador(player) then
		perfil.patente = "CR"
		for _, d in ipairs(C.Divisoes) do
			perfil.divisoes[d] = { cargo = "CRIADOR_DA", cdpFim = 0 }
		end
	elseif perfil.patente == "CR" or not C.Existe(perfil.patente) then
		perfil.patente = "CI"
	end
end

-- Prefixo do time em que o jogador deve estar (considera o disfarce)
function D.Lotacao(player)
	local perfil, v = D.perfis[player], D.disfarces[player]
	local patente, div
	if v then
		patente, div = v.patente, v.div
	else
		patente = perfil.patente
		if perfil.lotacao and perfil.divisoes[perfil.lotacao] then div = perfil.lotacao end
	end
	if patente ~= "CI" and div then return div end
	return C.TimeDaPatente(patente)
end

function D.AplicarTime(player)
	if not D.perfis[player] then return end
	local time = C.Time(D.Lotacao(player))
	if time and player.Team ~= time then
		player.Neutral = false
		player.Team = time
	end
end

-- Atualiza leaderstats, atributos visuais e o nome do boneco
function D.Espelhar(player)
	local perfil = D.perfis[player]
	local ls = player:FindFirstChild("leaderstats")
	if not perfil or not ls then return end
	local v = D.disfarces[player]

	ls.Patente.Value = C.Nome(v and v.patente or perfil.patente)

	-- Divisão mostra só a do time em que a pessoa está agora
	local div, cargo = D.Lotacao(player), nil
	if v then
		if v.div == div then cargo = v.cargo end
	elseif perfil.divisoes[div] then
		cargo = perfil.divisoes[div].cargo
	end
	ls["Divisão"].Value = cargo and C.NomeDiv(div, cargo) or "N/A"

	local nome = v and v.nome or player.Name
	player:SetAttribute("EB_Nome", nome)
	player:SetAttribute("EB_Foto", v and v.foto or player.UserId)
	player:SetAttribute("EB_Elite", v and v.elite)
	player:SetAttribute("EB_Dev", v and v.dev)
	player:SetAttribute("EB_Visual", nome .. "|" .. tostring(v and v.elite) .. "|" .. tostring(v and v.dev))

	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.DisplayName = v and v.nome or player.DisplayName end
end

function D.Carregar(player)
	if D.perfis[player] then return true end

	local ok, dados = tentar(function() return store:GetAsync("u_" .. player.UserId) end)
	if not ok then return false end

	if not dados then
		-- Primeira vez: todos começam como civil. Só o dinheiro antigo é aproveitado.
		local okAntigo, dinheiro = tentar(function()
			return storeAntigo:GetAsync(player.UserId .. "_Dinheiro")
		end)
		if not okAntigo then return false end
		dados = { patente = "CI", cdpFim = 0, divisoes = {}, dinheiro = dinheiro or "500" }
	end
	dados.divisoes = dados.divisoes or {}
	dados.cdpFim = dados.cdpFim or 0

	if not player.Parent then return false end
	aplicarRegras(player, dados)
	D.perfis[player] = dados

	local ls = player:WaitForChild("leaderstats", 30)
	if ls then
		ls.Dinheiro.Value = tostring(dados.dinheiro)
		-- outros scripts do servidor continuam podendo mudar o dinheiro
		ls.Dinheiro.Changed:Connect(function(v) dados.dinheiro = v end)
		D.AplicarTime(player)
		D.Espelhar(player)
	end
	D.Salvar(player)
	return true
end

-- Chame depois de qualquer mudança de patente/divisão
function D.Mudou(player)
	local perfil = D.perfis[player]
	if not perfil then return end
	if perfil.lotacao and not perfil.divisoes[perfil.lotacao] then perfil.lotacao = nil end
	D.AplicarTime(player)
	D.Espelhar(player)
	for _, fn in ipairs(D.aoMudar) do task.spawn(fn, player) end
	task.spawn(D.Salvar, player)
end

function D.CriarLeaderstats(player)
	if player:FindFirstChild("leaderstats") then return end
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	for _, info in ipairs({ {"Patente", C.Nome("CI")}, {"Divisão", "N/A"}, {"Dinheiro", "500"} }) do
		local v = Instance.new("StringValue")
		v.Name, v.Value = info[1], info[2]
		v.Parent = ls
	end
	ls.Parent = player
end

Players.PlayerRemoving:Connect(function(player)
	D.Salvar(player)
	D.perfis[player] = nil
	D.disfarces[player] = nil
end)

game:BindToClose(function()
	local pendentes = 0
	for player in pairs(D.perfis) do
		pendentes += 1
		task.spawn(function()
			D.Salvar(player)
			pendentes -= 1
		end)
	end
	local inicio = os.clock()
	while pendentes > 0 and os.clock() - inicio < 25 do task.wait(0.2) end
end)

return D

-- ModuleScript | Nome: EBDados | Local: ServerScriptService
-- Fonte da verdade: o servidor. O leaderstats é só um espelho.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local C = require(ReplicatedStorage:WaitForChild("EBConfig"))
local Whitelist = require(script.Parent:WaitForChild("Whitelist"))

local store = DataStoreService:GetDataStore("EB_Perfis_v1")
local storeAntigo = DataStoreService:GetDataStore("LeaderstatsData")

local D = { perfis = {}, aoMudar = {} }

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

-- Atualiza leaderstats e atributos a partir do perfil
function D.Espelhar(player)
	local perfil = D.perfis[player]
	local ls = player:FindFirstChild("leaderstats")
	if not perfil or not ls then return end

	ls.Patente.Value = C.Nome(perfil.patente)

	local div = C.DivisaoDoTime(player.Team)
	if not (div and perfil.divisoes[div]) then
		div = nil
		for _, d in ipairs(C.Divisoes) do
			if perfil.divisoes[d] then div = d break end
		end
	end
	ls["Divisão"].Value = div and C.NomeDiv(div, perfil.divisoes[div].cargo) or "N/A"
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
		D.Espelhar(player)
	end
	D.Salvar(player)
	return true
end

-- Chame depois de qualquer mudança de patente/divisão
function D.Mudou(player)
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

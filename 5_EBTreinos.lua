-- ModuleScript | Nome: EBTreinos | Local: ServerScriptService
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MessagingService = game:GetService("MessagingService")
local MemoryStoreService = game:GetService("MemoryStoreService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local C = require(ReplicatedStorage:WaitForChild("EBConfig"))
local D = require(script.Parent:WaitForChild("EBDados"))

local mapa = MemoryStoreService:GetHashMap("EB_Treinos_v1")
local TOPICO = "EB_Anuncio"

local T = {
	avisos = {},      -- anúncios recebidos neste servidor
	atual = nil,      -- dados do treino, se ESTE servidor for de treino
	notas = {},       -- [userId] = {Parkour=0, ..., aprovado=false}
	aoAnunciar = nil, -- definido pelo EBSistema
}

local function ler(chave)
	local ok, v = pcall(function() return mapa:GetAsync(chave) end)
	if ok then return v end
	return nil
end

function T.PodeEntrar(player, info)
	local perfil = D.perfis[player]
	if not perfil then return false, "Seus dados ainda não carregaram." end
	if player.UserId == info.hostId then return true end
	if perfil.patente == "CR" or perfil.patente == "SCR" then return true end
	local cat = C.CategoriaDe(perfil.patente)
	if not cat or not table.find(info.categorias, cat) then
		return false, "Sua categoria não participa deste " .. info.tipo .. "."
	end
	if info.tipo == "TAF" and not perfil.divisoes[info.divisao] then
		return false, "Você não faz parte da divisão " .. info.divisao .. "."
	end
	return true
end

local function teleportar(player, info)
	D.Salvar(player)
	local opcoes = Instance.new("TeleportOptions")
	opcoes.ReservedServerId = info.servidor
	local ok, erro = pcall(function()
		TeleportService:TeleportAsync(info.placeId, { player }, opcoes)
	end)
	if not ok then
		warn("[EB] Teleporte:", erro)
		return false, "Falha no teleporte (não funciona dentro do Studio)."
	end
	return true, "Teleportando..."
end

function T.Criar(player, tipo, categorias, divisao)
	local perfil = D.perfis[player]
	if tipo ~= "Treino" and tipo ~= "TAF" then return false, "Tipo inválido." end

	local minimo = C.Indice(C.MinCriarTreino)
	if tipo == "Treino" or C.TafExigePatenteDeTreino then
		if C.Indice(perfil.patente) < minimo then
			return false, "Precisa ser " .. C.Nome(C.MinCriarTreino) .. " ou superior."
		end
	end
	if tipo == "TAF" then
		local m = perfil.divisoes[divisao]
		if not m or C.IndiceDiv(m.cargo) < C.IndiceDiv(C.MinDivTreino) then
			return false, "Precisa ser Subcomandante ou superior na divisão."
		end
	else
		divisao = nil
	end

	if type(categorias) ~= "table" or #categorias < 1 or #categorias > 3 then
		return false, "Escolha de 1 a 3 categorias."
	end
	local minhaCat = C.CategoriaDe(perfil.patente) or 0
	if perfil.patente == "CR" or perfil.patente == "SCR" then minhaCat = #C.Categorias end
	local limpas = {}
	for _, i in ipairs(categorias) do
		if type(i) ~= "number" or not C.Categorias[i] then return false, "Categoria inválida." end
		if i > minhaCat then return false, "Você não pode escolher categoria acima da sua." end
		if not table.find(limpas, i) then table.insert(limpas, i) end
	end

	local placeId = C.PlaceTreino ~= 0 and C.PlaceTreino or game.PlaceId
	-- o mesmo ID sempre leva ao mesmo servidor reservado
	local servidor = HttpService:GenerateGUID(false)

	local info = {
		tipo = tipo, categorias = limpas, divisao = divisao,
		hostId = player.UserId, hostNome = player.Name,
		servidor = servidor, placeId = placeId, origem = game.PlaceId,
	}

	-- Código de 4 dígitos único entre todos os servidores (reserva atômica)
	local codigo
	for _ = 1, 25 do
		local tentativa = string.format("%04d", math.random(0, 9999))
		local reservado = false
		pcall(function()
			mapa:UpdateAsync("COD_" .. tentativa, function(antigo)
				if antigo then reservado = false return nil end
				reservado = true
				return info
			end, C.DuracaoCodigo)
		end)
		if reservado then codigo = tentativa break end
	end
	if not codigo then return false, "Não consegui gerar o código. Tente de novo." end

	info.codigo = codigo
	local okS = pcall(function()
		mapa:SetAsync("COD_" .. codigo, info, C.DuracaoCodigo)
		mapa:SetAsync("SRV_" .. servidor, info, C.DuracaoCodigo)
	end)
	if not okS then return false, "Erro ao registrar o treino." end

	pcall(function()
		MessagingService:PublishAsync(TOPICO, {
			codigo = codigo, tipo = tipo, divisao = divisao,
			categorias = limpas, host = player.Name,
		})
	end)

	local ok, msg = teleportar(player, info)
	return ok, "Código " .. codigo .. ". " .. msg
end

function T.Entrar(player, codigo)
	if type(codigo) ~= "string" or not codigo:match("^%d%d%d%d$") then
		return false, "O código tem 4 números."
	end
	local info = ler("COD_" .. codigo)
	if not info then return false, "Código não encontrado ou expirado." end
	local pode, motivo = T.PodeEntrar(player, info)
	if not pode then return false, motivo end
	return teleportar(player, info)
end

function T.EhHost(player)
	return T.atual ~= nil and T.atual.hostId == player.UserId
end

function T.Pontuar(player, alvo, criterio, delta)
	if not T.EhHost(player) then return false, "Só o instrutor." end
	if not alvo or alvo == player then return false, "Jogador inválido." end
	local nota = T.notas[alvo.UserId] or { aprovado = false }
	if criterio == "aprovado" then
		nota.aprovado = not nota.aprovado
	elseif table.find(C.Criterios, criterio) and (delta == 1 or delta == -1) then
		nota[criterio] = math.clamp((nota[criterio] or 0) + delta, 0, 10)
	else
		return false, "Critério inválido."
	end
	T.notas[alvo.UserId] = nota
	return true, "Nota registrada."
end

function T.Expulsar(player, alvo)
	if not T.EhHost(player) then return false, "Só o instrutor." end
	if not alvo or alvo == player or D.EhCriador(alvo) then return false, "Jogador inválido." end
	T.notas[alvo.UserId] = nil
	alvo:Kick("Você foi removido do " .. T.atual.tipo .. " pelo instrutor.")
	return true, "Jogador removido."
end

local function apagar()
	if not T.atual then return end
	pcall(function() mapa:RemoveAsync("COD_" .. T.atual.codigo) end)
	pcall(function() mapa:RemoveAsync("SRV_" .. game.PrivateServerId) end)
end

function T.Encerrar(player)
	if not T.EhHost(player) then return false, "Só o instrutor." end
	apagar()
	for _, p in ipairs(Players:GetPlayers()) do D.Salvar(p) end
	local ok = pcall(function()
		TeleportService:TeleportAsync(T.atual.origem, Players:GetPlayers())
	end)
	return ok, ok and "Encerrando..." or "Falha ao teleportar."
end

task.spawn(function()
	local ok, erro = pcall(function()
		MessagingService:SubscribeAsync(TOPICO, function(msg)
			local aviso = msg.Data
			aviso.expira = os.time() + C.DuracaoAviso
			table.insert(T.avisos, aviso)
			if T.aoAnunciar then T.aoAnunciar(aviso) end
		end)
	end)
	if not ok then warn("[EB] MessagingService:", erro) end
end)

-- Este é um servidor reservado de treino?
if game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0 then
	task.spawn(function()
		T.atual = ler("SRV_" .. game.PrivateServerId)
	end)
	game:BindToClose(apagar)
end

return T

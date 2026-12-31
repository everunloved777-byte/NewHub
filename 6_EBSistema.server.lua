-- Script | Nome: EBSistema | Local: ServerScriptService
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local Teams = game:GetService("Teams")

local C = require(ReplicatedStorage:WaitForChild("EBConfig"))
local D = require(script.Parent:WaitForChild("EBDados"))
local T = require(script.Parent:WaitForChild("EBTreinos"))
local Whitelist = require(script.Parent:WaitForChild("Whitelist"))
local AcessoLogs = require(script.Parent:WaitForChild("AcessoLogs"))

local function remoto(classe, nome)
	local r = Instance.new(classe)
	r.Name = nome
	r.Parent = ReplicatedStorage
	return r
end
local acao = remoto("RemoteFunction", "EBAcao")
local evento = remoto("RemoteEvent", "EBEvento")

local logs = {} -- só deste servidor
local TOOL = "Tablet EB"

---------------------------------------------------------------- permissões
local function temPainel(p) return D.EhCriador(p) or table.find(Whitelist.Painel, p.Name) ~= nil end

local function vePainelLogs(p)
	local perfil = D.perfis[p]
	if not perfil then return false end
	return perfil.patente == "CR" or perfil.patente == "SCR" or table.find(AcessoLogs, p.Name) ~= nil
end

local function ehChefe(p) return D.perfis[p] and D.perfis[p].patente == "CR" end

---------------------------------------------------------------- tablet
local function criarTool()
	local tool = Instance.new("Tool")
	tool.Name = TOOL
	tool.CanBeDropped = false
	tool.ToolTip = "Terminal do Exército Brasileiro"
	tool.Grip = CFrame.new(0, -0.3, 0)
	local h = Instance.new("Part")
	h.Name = "Handle"
	h.Size = Vector3.new(1.4, 1, 0.12)
	h.Color = Color3.fromRGB(32, 38, 24)
	h.Material = Enum.Material.Metal
	h.CanCollide = false
	h.Massless = true
	h.Parent = tool
	return tool
end

local function atualizarTool(player)
	local perfil = D.perfis[player]
	local mochila = player:FindFirstChildOfClass("Backpack")
	if not perfil or not mochila then return end
	local deve = perfil.patente ~= "CI" or temPainel(player) or vePainelLogs(player)
	local tem = mochila:FindFirstChild(TOOL) or (player.Character and player.Character:FindFirstChild(TOOL))
	if deve and not tem then
		criarTool().Parent = mochila
	elseif not deve and tem then
		tem:Destroy()
	end
end

---------------------------------------------------------------- divisões e times
local function timePadrao()
	for _, nome in ipairs(C.TimesPadrao) do
		local t = Teams:FindFirstChild(nome)
		if t then return t end
	end
	for _, t in ipairs(Teams:GetTeams()) do
		if not C.DivisaoDoTime(t) and t.AutoAssignable then return t end
	end
	return nil
end

local function irParaTime(player, time)
	if time then
		player.Neutral = false
		player.Team = time
	else
		player.Team = nil
		player.Neutral = true
	end
end

local function conferirTime(player)
	local perfil = D.perfis[player]
	if not perfil then return end
	local div = C.DivisaoDoTime(player.Team)
	if div and not perfil.divisoes[div] then
		irParaTime(player, timePadrao())
	end
	D.Espelhar(player)
end

local function timeDaDivisao(div)
	for _, t in ipairs(Teams:GetTeams()) do
		if C.DivisaoDoTime(t) == div then return t end
	end
	return nil
end

---------------------------------------------------------------- utilidades
local function avisar(player, texto)
	evento:FireClient(player, "toast", texto)
end

local function filtrar(autor, texto)
	if type(texto) ~= "string" then return nil end
	texto = texto:sub(1, 150):match("^%s*(.-)%s*$")
	if #texto < 4 then return nil end
	local ok, res = pcall(function()
		return TextService:FilterStringAsync(texto, autor.UserId):GetNonChatStringForBroadcastAsync()
	end)
	return ok and res or nil
end

local function registrar(autor, alvoNome, tipo, de, para, motivo)
	table.insert(logs, 1, {
		hora = os.time(), autor = autor.Name, alvo = alvoNome,
		tipo = tipo, de = de, para = para, motivo = motivo,
	})
	if #logs > 200 then table.remove(logs) end
end

local function jogador(userId)
	return type(userId) == "number" and Players:GetPlayerByUserId(userId) or nil
end

local function definirPatente(alvo, sigla, comCdp)
	local perfil = D.perfis[alvo]
	perfil.patente = sigla
	perfil.cdpFim = comCdp and (os.time() + C.Patente(sigla).cdp) or 0
	D.Mudou(alvo)
end

---------------------------------------------------------------- ações
local A = {}

function A.recrutar(p, d)
	local alvo = jogador(d.alvo)
	if not alvo or alvo == p or not D.perfis[alvo] then return false, "Jogador inválido." end
	if C.Indice(D.perfis[p].patente) < C.Indice(C.MinRecrutar) then return false, "Sem permissão." end
	if D.perfis[alvo].patente ~= "CI" then return false, "Ele já faz parte do EB." end
	local motivo = filtrar(p, d.motivo)
	if not motivo then return false, "Escreva um motivo (mínimo 4 letras)." end
	if not D.perfis[alvo] or D.perfis[alvo].patente ~= "CI" then return false, "Estado mudou, tente de novo." end
	definirPatente(alvo, "REC", true)
	registrar(p, alvo.Name, "RECRUTAMENTO", C.Nome("CI"), C.Nome("REC"), motivo)
	avisar(alvo, "Bem-vindo ao Exército Brasileiro, recruta!")
	return true, alvo.Name .. " agora é recruta."
end

function A.promover(p, d)
	local alvo = jogador(d.alvo)
	if not alvo or not D.perfis[alvo] then return false, "Jogador inválido." end
	if alvo == p then return false, "Você não pode se promover." end
	local motivo = filtrar(p, d.motivo)
	if not motivo then return false, "Escreva um motivo (mínimo 4 letras)." end
	-- validações depois do filtro (ele demora e o estado pode mudar)
	local meu, dele = D.perfis[p], D.perfis[alvo]
	if not meu or not dele then return false, "Jogador saiu." end
	local eu, atual = C.Indice(meu.patente), C.Indice(dele.patente)
	if eu < C.Indice(C.MinPromover) then return false, "Sem permissão." end
	if dele.patente == "CI" then return false, "Ele precisa ser recrutado primeiro." end
	local nova = C.Patentes[atual + 1]
	if not nova or atual + 1 >= eu then return false, "Só é possível promover até abaixo da sua patente." end
	if nova.sigla == "SCR" or nova.sigla == "CR" then return false, "Patente protegida." end
	if dele.cdpFim > os.time() then return false, "Ele ainda está em CDP." end
	local antes = C.Nome(dele.patente)
	definirPatente(alvo, nova.sigla, true)
	registrar(p, alvo.Name, "PROMOÇÃO", antes, C.Nome(nova.sigla), motivo)
	avisar(alvo, "Promovido a " .. C.Nome(nova.sigla) .. ". Motivo: " .. motivo)
	return true, "Promoção realizada."
end

-- PAINEL WHITELIST: modo = "setar" | "rebaixar" | "exilar"
function A.painel(p, d)
	if not temPainel(p) then return false, "Sem permissão." end
	local alvo = jogador(d.alvo)
	if not alvo or not D.perfis[alvo] then return false, "Jogador inválido." end
	if alvo == p then return false, "Você não pode alterar a própria patente." end
	local motivo = filtrar(p, d.motivo)
	if not motivo then return false, "Escreva um motivo (mínimo 4 letras)." end
	local perfil = D.perfis[alvo]
	if not perfil or not D.perfis[p] then return false, "Jogador saiu." end
	if D.EhCriador(alvo) or perfil.patente == "CR" or (perfil.patente == "SCR" and not D.EhCriador(p)) then
		return false, "Patente protegida."
	end
	local antes, novo = C.Nome(perfil.patente), nil
	if d.modo == "setar" then
		if not C.Existe(d.patente) or d.patente == "CR" or d.patente == "CI" then return false, "Patente inválida." end
		if d.patente == "SCR" and not D.EhCriador(p) then return false, "Só o criador pode dar SCR." end
		if not C.WhitelistIgnoraCDP and C.Indice(d.patente) > C.Indice(perfil.patente) and perfil.cdpFim > os.time() then
			return false, "Ele ainda está em CDP."
		end
		novo = d.patente
		definirPatente(alvo, novo, C.Indice(novo) > C.Indice(perfil.patente))
	elseif d.modo == "rebaixar" then
		local i = C.Indice(perfil.patente)
		if i <= C.Indice("REC") then return false, "Para tirar do EB use Exilar." end
		novo = C.Patentes[i - 1].sigla
		definirPatente(alvo, novo, false)
	elseif d.modo == "exilar" then
		if perfil.patente == "CI" then return false, "Ele já é civil." end
		novo = "CI"
		perfil.divisoes = {}
		definirPatente(alvo, novo, false)
		conferirTime(alvo)
	else
		return false, "Ação inválida."
	end
	registrar(p, alvo.Name, d.modo:upper(), antes, C.Nome(novo), motivo)
	avisar(alvo, "Sua patente agora é " .. C.Nome(novo) .. ". Motivo: " .. motivo)
	return true, "Feito."
end

-- Painel whitelist: definir cargo em divisão (é assim que nascem os primeiros líderes)
function A.painelDivisao(p, d)
	if not temPainel(p) then return false, "Sem permissão." end
	local alvo = jogador(d.alvo)
	if not alvo or alvo == p or not D.perfis[alvo] then return false, "Jogador inválido." end
	if D.EhCriador(alvo) then return false, "Protegido." end
	local atualM = D.perfis[alvo].divisoes[d.div]
	if atualM and C.IndiceDiv(atualM.cargo) >= C.IndiceDiv("CRIADOR") and not D.EhCriador(p) then
		return false, "Cargo protegido."
	end
	if not table.find(C.Divisoes, d.div) then return false, "Divisão inválida." end
	local motivo = filtrar(p, d.motivo)
	if not motivo then return false, "Escreva um motivo (mínimo 4 letras)." end
	local perfil = D.perfis[alvo]
	if not perfil then return false, "Jogador saiu." end
	local m = perfil.divisoes[d.div]
	local antes = m and C.NomeDiv(d.div, m.cargo) or "N/A"
	local depois = "N/A"
	if d.cargo == "REMOVER" then
		perfil.divisoes[d.div] = nil
	else
		local i = C.IndiceDiv(d.cargo)
		if i == 0 or d.cargo == "CRIADOR_DA" then return false, "Cargo inválido." end
		if i >= C.IndiceDiv("CRIADOR") and not D.EhCriador(p) then return false, "Só o criador pode dar esse cargo." end
		if perfil.patente == "CI" then return false, "Ele precisa ser militar." end
		perfil.divisoes[d.div] = { cargo = d.cargo, cdpFim = 0 }
		depois = C.NomeDiv(d.div, d.cargo)
	end
	D.Mudou(alvo)
	conferirTime(alvo)
	registrar(p, alvo.Name, "DIVISÃO", antes, depois, motivo)
	return true, "Feito."
end

function A.divAceitar(p, d)
	local alvo = jogador(d.alvo)
	if not alvo or alvo == p then return false, "Jogador inválido." end
	local motivo = filtrar(p, d.motivo)
	if not motivo then return false, "Escreva um motivo (mínimo 4 letras)." end
	local meu, dele = D.perfis[p], D.perfis[alvo]
	if not meu or not dele then return false, "Jogador saiu." end
	local m = meu.divisoes[d.div]
	if not m or C.IndiceDiv(m.cargo) < C.IndiceDiv(C.MinDivAceitar) then return false, "Sem permissão." end
	if dele.patente == "CI" then return false, "Só militares entram em divisão." end
	if dele.divisoes[d.div] then return false, "Ele já está na divisão." end
	dele.divisoes[d.div] = { cargo = "CANDIDATO", cdpFim = 0 }
	local t = timeDaDivisao(d.div)
	if t then irParaTime(alvo, t) end
	D.Mudou(alvo)
	registrar(p, alvo.Name, "ENTRADA", "N/A", C.NomeDiv(d.div, "CANDIDATO"), motivo)
	avisar(alvo, "Você entrou na divisão " .. d.div .. ".")
	return true, "Entrada aceita."
end

function A.divPromover(p, d)
	local alvo = jogador(d.alvo)
	if not alvo or alvo == p then return false, "Você não pode se promover." end
	local motivo = filtrar(p, d.motivo)
	if not motivo then return false, "Escreva um motivo (mínimo 4 letras)." end
	local meu, dele = D.perfis[p], D.perfis[alvo]
	if not meu or not dele then return false, "Jogador saiu." end
	local m, a = meu.divisoes[d.div], dele.divisoes[d.div]
	if not m or C.IndiceDiv(m.cargo) < C.IndiceDiv(C.MinDivPromover) then return false, "Sem permissão." end
	if not a then return false, "Ele não está na divisão." end
	local i = C.IndiceDiv(a.cargo) + 1
	local nova = C.CargosDivisao[i]
	if not nova or i >= C.IndiceDiv(m.cargo) then return false, "Só é possível promover até abaixo do seu cargo." end
	if a.cdpFim > os.time() then return false, "Ele ainda está em CDP na divisão." end
	local antes = C.NomeDiv(d.div, a.cargo)
	dele.divisoes[d.div] = { cargo = nova.id, cdpFim = os.time() + nova.cdp }
	D.Mudou(alvo)
	registrar(p, alvo.Name, "PROMOÇÃO DIV", antes, C.NomeDiv(d.div, nova.id), motivo)
	avisar(alvo, "Promovido a " .. C.NomeDiv(d.div, nova.id))
	return true, "Promoção realizada."
end

function A.divSair(p, d)
	local perfil = D.perfis[p]
	if not perfil.divisoes[d.div] then return false, "Você não está nessa divisão." end
	if D.EhCriador(p) then return false, "O criador não sai das divisões." end
	perfil.divisoes[d.div] = nil
	if C.DivisaoDoTime(p.Team) == d.div then irParaTime(p, timePadrao()) end
	D.Mudou(p)
	return true, "Você saiu da divisão " .. d.div .. "."
end

function A.ban(p, d)
	if not ehChefe(p) then return false, "Só o Criador do Exército." end
	if type(d.nome) ~= "string" or #d.nome < 3 or #d.nome > 20 then return false, "Nick inválido." end
	local ok, id = pcall(function() return Players:GetUserIdFromNameAsync(d.nome) end)
	if not ok then return false, "Jogador não encontrado." end
	if id == p.UserId then return false, "Você não pode banir a si mesmo." end
	if game.CreatorType == Enum.CreatorType.User and id == game.CreatorId then
		return false, "Não é possível banir um criador."
	end
	for _, nick in ipairs(Whitelist.Criadores) do
		if nick:lower() == d.nome:lower() then return false, "Não é possível banir um criador." end
	end

	if d.desfazer then
		local okU, erro = pcall(function()
			Players:UnbanAsync({ UserIds = { id }, ApplyToUniverse = true })
		end)
		if not okU then warn("[EB] Unban:", erro) return false, "Falha ao desbanir." end
		registrar(p, d.nome, "DESBAN", "BANIDO", "LIBERADO", "-")
		return true, d.nome .. " desbanido."
	end

	local motivo = filtrar(p, d.motivo)
	if not motivo then return false, "Escreva um motivo (mínimo 4 letras)." end
	local okB, erro = pcall(function()
		Players:BanAsync({
			UserIds = { id },
			ApplyToUniverse = true,
			Duration = -1,
			DisplayReason = motivo,
			PrivateReason = "Black list por " .. p.Name,
			ExcludeAltAccounts = false,
		})
	end)
	if not okB then warn("[EB] Ban:", erro) return false, "Falha ao banir (ative BanningEnabled em Players)." end
	registrar(p, d.nome, "BLACK LIST", "-", "BANIDO", motivo)
	return true, d.nome .. " foi banido."
end

function A.treinoCriar(p, d) return T.Criar(p, d.tipo, d.categorias, d.div) end
function A.treinoEntrar(p, d) return T.Entrar(p, d.codigo) end
function A.pontuar(p, d) return T.Pontuar(p, jogador(d.alvo), d.criterio, d.delta) end
function A.expulsar(p, d) return T.Expulsar(p, jogador(d.alvo)) end
function A.encerrar(p) return T.Encerrar(p) end

---------------------------------------------------------------- estado enviado ao tablet
local function estado(p)
	local agora = os.time()
	local lista = {}
	for _, pl in ipairs(Players:GetPlayers()) do
		local perfil = D.perfis[pl]
		if perfil then
			local divs = {}
			for nome, m in pairs(perfil.divisoes) do
				divs[nome] = { cargo = m.cargo, cdp = math.max(0, m.cdpFim - agora) }
			end
			table.insert(lista, {
				id = pl.UserId, nome = pl.Name, patente = perfil.patente, divs = divs,
				cdp = math.max(0, perfil.cdpFim - agora),
				nota = T.EhHost(p) and T.notas[pl.UserId] or nil,
			})
		end
	end

	local avisos = {}
	for i = #T.avisos, 1, -1 do
		local a = T.avisos[i]
		if a.expira < agora then table.remove(T.avisos, i) else table.insert(avisos, a) end
	end

	return {
		eu = p.UserId,
		jogadores = lista,
		avisos = avisos,
		painel = temPainel(p),
		chefe = ehChefe(p),
		criador = D.EhCriador(p),
		logs = vePainelLogs(p) and logs or nil,
		host = T.EhHost(p),
	}
end

---------------------------------------------------------------- entrada única, com anti-spam
local ultimo = {}

acao.OnServerInvoke = function(player, nome, dados)
	if not D.perfis[player] then return { ok = false, msg = "Carregando seus dados..." } end
	if nome == "estado" then return estado(player) end
	if type(nome) ~= "string" or not A[nome] then return { ok = false, msg = "Ação inválida." } end
	if ultimo[player] and os.clock() - ultimo[player] < 0.4 then
		return { ok = false, msg = "Aguarde um instante." }
	end
	ultimo[player] = os.clock()
	local certo, ok, msg = pcall(A[nome], player, type(dados) == "table" and dados or {})
	if not certo then
		warn("[EB]", nome, ok)
		return { ok = false, msg = "Erro no servidor. Veja o Output." }
	end
	return { ok = ok, msg = msg }
end

T.aoAnunciar = function(aviso) evento:FireAllClients("anuncio", aviso) end
table.insert(D.aoMudar, function(player)
	atualizarTool(player)
	evento:FireAllClients("atualizar")
end)

---------------------------------------------------------------- entrada e saída
local function entrou(player)
	D.CriarLeaderstats(player)
	player.CharacterAdded:Connect(function()
		task.wait(0.5)
		atualizarTool(player)
	end)
	player:GetPropertyChangedSignal("Team"):Connect(function() conferirTime(player) end)

	if not D.Carregar(player) then
		if player.Parent then player:Kick("Não foi possível carregar seus dados. Entre novamente.") end
		return
	end
	conferirTime(player)
	atualizarTool(player)

	if game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0 then
		local limite = os.clock() + 10
		while not T.atual and os.clock() < limite do task.wait(0.5) end
		if T.atual then
			local pode, motivo = T.PodeEntrar(player, T.atual)
			if not pode then player:Kick(motivo) return end
			atualizarTool(player)
		end
	end
	evento:FireAllClients("atualizar")
end

Players.PlayerAdded:Connect(entrou)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(entrou, p) end

Players.PlayerRemoving:Connect(function(p)
	ultimo[p] = nil
	task.defer(function() evento:FireAllClients("atualizar") end)
end)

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
	tool.Grip = CFrame.new(-0.65, -0.5, 0.08) -- tela virada para quem segura

	local function peca(nome, tamanho, pos, cor, material)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color = nome, tamanho, cor
		p.Material = material or Enum.Material.Metal
		p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
		p.CFrame = CFrame.new(pos)
		p.Parent = tool
		return p
	end

	local oliva, preto = Color3.fromRGB(58, 68, 38), Color3.fromRGB(18, 18, 16)
	local ouro = Color3.fromRGB(203, 167, 68)
	local corpo = peca("Handle", Vector3.new(1.8, 1.2, 0.14), Vector3.zero, oliva)

	local function solda(p)
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = corpo, p, p
		return p
	end

	local tela = solda(peca("Tela", Vector3.new(1.54, 0.96, 0.02), Vector3.new(0, 0, -0.08),
		Color3.fromRGB(12, 18, 10), Enum.Material.SmoothPlastic))
	for _, x in ipairs({ -0.86, 0.86 }) do
		for _, y in ipairs({ -0.56, 0.56 }) do
			solda(peca("Protetor", Vector3.new(0.22, 0.22, 0.22), Vector3.new(x, y, 0), preto, Enum.Material.SmoothPlastic))
		end
	end
	solda(peca("Botao", Vector3.new(0.05, 0.22, 0.07), Vector3.new(0.92, 0.18, 0), preto))
	solda(peca("Botao", Vector3.new(0.05, 0.14, 0.07), Vector3.new(0.92, -0.1, 0), preto))
	solda(peca("Antena", Vector3.new(0.09, 0.36, 0.09), Vector3.new(-0.64, 0.76, 0), preto))
	solda(peca("Camera", Vector3.new(0.07, 0.07, 0.02), Vector3.new(0, 0.54, -0.08), preto, Enum.Material.Glass))
	solda(peca("Led", Vector3.new(0.05, 0.05, 0.02), Vector3.new(0.16, 0.54, -0.08),
		Color3.fromRGB(90, 255, 110), Enum.Material.Neon))

	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.CanvasSize = Vector2.new(308, 192)
	sg.LightInfluence = 0
	sg.Parent = tela
	local function linha(texto, y, altura, cor, fonte)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Position, l.Size = UDim2.fromOffset(0, y), UDim2.new(1, 0, 0, altura)
		l.Text, l.TextColor3, l.Font, l.TextScaled = texto, cor, fonte, true
		l.Parent = sg
	end
	linha("★", 14, 60, ouro, Enum.Font.GothamBold)
	linha("EXÉRCITO BRASILEIRO", 80, 34, Color3.fromRGB(232, 229, 213), Enum.Font.Oswald)
	linha("TERMINAL TÁTICO", 118, 22, ouro, Enum.Font.GothamBold)
	linha("BRAÇO FORTE, MÃO AMIGA", 154, 16, Color3.fromRGB(130, 160, 100), Enum.Font.RobotoMono)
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

---------------------------------------------------------------- times
local function conferirTime(player)
	if not D.perfis[player] then return end
	D.AplicarTime(player)
	D.Espelhar(player)
end

for _, prefixo in ipairs({ C.TimeEB, C.TimeOficiais, C.TimeCivil, table.unpack(C.Divisoes) }) do
	if not C.Time(prefixo) then warn("[EB] Falta o Team começando com [" .. prefixo .. "]") end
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
		if not m then perfil.lotacao = d.div end
		perfil.divisoes[d.div] = { cargo = d.cargo, cdpFim = 0 }
		depois = C.NomeDiv(d.div, d.cargo)
	end
	D.Mudou(alvo)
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
	dele.lotacao = d.div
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
function A.comando(p, d) return T.Comando(p, d.cmd, d.modo, d.marcados) end
function A.encerrar(p)
	if T.EhHost(p) then T.SoltarTodos() end
	return T.Encerrar(p)
end

function A.treinosAtivos(p)
	if not T.EhProtegido(p) then return false, "Só Desenvolvedor para cima." end
	local ok, lista = T.Listar()
	return ok, ok and (#lista .. " treino(s) aberto(s).") or "Não consegui atualizar a lista.", lista
end

---------------------------------------------------------------- lotação (onde aparecer)
local ultimaTroca = {}

local function recarregar(p)
	task.spawn(function()
		local ok, erro = pcall(function() p:LoadCharacterAsync() end)
		if not ok then warn("[EB] LoadCharacter:", erro) end
	end)
end

function A.lotacao(p, d)
	local perfil = D.perfis[p]
	if D.disfarces[p] then return false, "Tire o disfarce antes de trocar." end
	if T.congelados[p.UserId] then return false, "Você está congelado." end
	if ultimaTroca[p] and os.clock() - ultimaTroca[p] < 8 then return false, "Espere alguns segundos." end
	if d.div ~= "EB" and not perfil.divisoes[d.div] then return false, "Você não faz parte dessa divisão." end
	ultimaTroca[p] = os.clock()
	if d.div == "EB" then perfil.lotacao = nil else perfil.lotacao = d.div end
	D.Mudou(p)
	recarregar(p)
	return true, "Lotação definida."
end

local function opcoesDeEntrada(p)
	local perfil = D.perfis[p]
	local base = C.TimeDaPatente(perfil.patente)
	local time = C.Time(base)
	local opcoes = { { id = "EB", nome = time and time.Name or base } }
	if perfil.patente ~= "CI" then
		for _, d in ipairs(C.Divisoes) do
			local m = perfil.divisoes[d]
			if m then
				local t = C.Time(d)
				table.insert(opcoes, { id = d, nome = t and t.Name or d, cargo = C.NomeDiv(d, m.cargo) })
			end
		end
	end
	return { pronto = true, patente = C.Nome(perfil.patente), opcoes = opcoes }
end

---------------------------------------------------------------- disfarce (só Criador do Exército)
local function aplicarSkin(p)
	local v = D.disfarces[p]
	local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	if v and v.desc and hum then
		local ok, erro = pcall(function() hum:ApplyDescriptionAsync(v.desc) end)
		if not ok then warn("[EB] Skin:", erro) end
		D.Espelhar(p)
	end
end

function A.disfarce(p, d)
	if not ehChefe(p) then return false, "Só o Criador do Exército." end
	local nome = p.Name
	if type(d.nome) == "string" and d.nome ~= "" then
		if #d.nome < 3 or #d.nome > 20 or not d.nome:match("^[%w_ ]+$") then
			return false, "Nome: 3 a 20 letras, números, espaço ou _."
		end
		for _, outro in ipairs(Players:GetPlayers()) do
			local baixo = d.nome:lower()
			if outro ~= p and (outro.Name:lower() == baixo or outro.DisplayName:lower() == baixo) then
				return false, "Não use o nome de alguém que está no servidor."
			end
		end
		local ok, filtrado = pcall(function()
			return TextService:FilterStringAsync(d.nome, p.UserId):GetNonChatStringForBroadcastAsync()
		end)
		if not ok or filtrado ~= d.nome then return false, "Esse nome foi bloqueado pelo filtro." end
		nome = d.nome
	end
	if not C.Existe(d.patente) then return false, "Escolha a patente." end
	local div, cargo = nil, nil
	if d.div and d.div ~= "EB" then
		if not table.find(C.Divisoes, d.div) then return false, "Divisão inválida." end
		if C.IndiceDiv(d.cargo) == 0 then return false, "Escolha o cargo na divisão." end
		div, cargo = d.div, d.cargo
	end

	local foto, desc = p.UserId, nil
	if type(d.skin) == "string" and d.skin ~= "" then
		local ok = pcall(function()
			foto = Players:GetUserIdFromNameAsync(d.skin)
			desc = Players:GetHumanoidDescriptionFromUserIdAsync(foto)
		end)
		if not ok or not desc then return false, "Não achei a skin desse jogador." end
	end

	if not D.perfis[p] then return false, "Tente de novo." end
	local tinhaSkin = D.disfarces[p] and D.disfarces[p].desc
	D.disfarces[p] = {
		nome = nome, patente = d.patente, div = div, cargo = cargo,
		elite = d.elite == true, dev = d.dev == true, foto = foto, desc = desc,
	}
	D.Mudou(p)
	if desc then
		task.spawn(aplicarSkin, p)
	elseif tinhaSkin then
		recarregar(p)
	end
	return true, "Disfarce ativado neste servidor."
end

function A.disfarceTirar(p)
	if not D.disfarces[p] then return false, "Você não está disfarçado." end
	D.disfarces[p] = nil
	D.Mudou(p)
	recarregar(p)
	return true, "Disfarce removido."
end

---------------------------------------------------------------- estado enviado ao tablet
local function estado(p)
	local agora = os.time()
	local lista = {}
	for _, pl in ipairs(Players:GetPlayers()) do
		local perfil = D.perfis[pl]
		if perfil then
			local v = pl ~= p and D.disfarces[pl] or nil -- os outros só veem o disfarce
			local j = {
				id = pl.UserId, nome = pl.Name, foto = pl.UserId, patente = perfil.patente,
				divs = {}, cdp = math.max(0, perfil.cdpFim - agora),
			}
			if v then
				j.nome, j.foto, j.patente, j.cdp = v.nome, v.foto, v.patente, 0
				if v.div then j.divs[v.div] = { cargo = v.cargo, cdp = 0 } end
			else
				for nome, m in pairs(perfil.divisoes) do
					j.divs[nome] = { cargo = m.cargo, cdp = math.max(0, m.cdpFim - agora) }
				end
			end
			if T.EhHost(p) then
				j.nota = T.notas[pl.UserId]
				j.gelo = T.congelados[pl.UserId] == true
				j.protegido = T.EhProtegido(pl)
			end
			table.insert(lista, j)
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
		dev = T.EhProtegido(p),
		disfarcado = D.disfarces[p] ~= nil,
		lotacao = D.Lotacao(p),
	}
end

---------------------------------------------------------------- entrada única, com anti-spam
local ultimo = {}

acao.OnServerInvoke = function(player, nome, dados)
	if not D.perfis[player] then return { ok = false, msg = "Carregando seus dados..." } end
	if nome == "estado" then return estado(player) end
	if nome == "entrada" then return opcoesDeEntrada(player) end
	if type(nome) ~= "string" or not A[nome] then return { ok = false, msg = "Ação inválida." } end
	if ultimo[player] and os.clock() - ultimo[player] < 0.4 then
		return { ok = false, msg = "Aguarde um instante." }
	end
	ultimo[player] = os.clock()
	dados = type(dados) == "table" and dados or {}
	local alvo = jogador(dados.alvo)
	if alvo and alvo ~= player and D.disfarces[alvo] then
		return { ok = false, msg = "Não é possível alterar este jogador." }
	end
	local certo, ok, msg, extra = pcall(A[nome], player, dados)
	if not certo then
		warn("[EB]", nome, ok)
		return { ok = false, msg = "Erro no servidor. Veja o Output." }
	end
	return { ok = ok, msg = msg, dados = extra }
end

T.aoAnunciar = function(aviso) evento:FireAllClients("anuncio", aviso) end
table.insert(D.aoMudar, function(player)
	atualizarTool(player)
	evento:FireAllClients("atualizar")
end)

---------------------------------------------------------------- entrada e saída
local function entrou(player)
	D.CriarLeaderstats(player)
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("HumanoidRootPart", 10)
		task.wait(0.5)
		atualizarTool(player)
		D.Espelhar(player)
		T.AplicarGelo(player)
	end)
	player.CharacterAppearanceLoaded:Connect(function() aplicarSkin(player) end)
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
	ultimo[p], ultimaTroca[p] = nil, nil
	if T.EhHost(p) then T.SoltarTodos() end
	T.congelados[p.UserId] = nil
	task.defer(function() evento:FireAllClients("atualizar") end)
end)

-- LocalScript | Nome: TabletCliente | Local: StarterPlayer > StarterPlayerScripts
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local C = require(ReplicatedStorage:WaitForChild("EBConfig"))
local acao = ReplicatedStorage:WaitForChild("EBAcao")
local evento = ReplicatedStorage:WaitForChild("EBEvento")
local player = Players.LocalPlayer

local COR = {
	casco = Color3.fromRGB(38, 44, 28), borracha = Color3.fromRGB(12, 13, 10), tela = Color3.fromRGB(16, 19, 13),
	lateral = Color3.fromRGB(22, 26, 17), cartao = Color3.fromRGB(32, 38, 25), farda = Color3.fromRGB(68, 84, 43),
	ouro = Color3.fromRGB(203, 167, 68), texto = Color3.fromRGB(232, 229, 213),
	fraco = Color3.fromRGB(148, 153, 128), perigo = Color3.fromRGB(150, 48, 36), ok = Color3.fromRGB(94, 168, 82),
}

---------------------------------------------------------------- construtores
local function novo(classe, props, pai)
	local o = Instance.new(classe)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = pai
	return o
end
local function canto(o, r) novo("UICorner", { CornerRadius = UDim.new(0, r or 6) }, o) return o end
local function borda(o, cor, e)
	novo("UIStroke", { Color = cor, Thickness = e or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
	return o
end
local function rotulo(props, pai)
	local base = {
		BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 13,
		TextColor3 = COR.texto, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
	}
	for k, v in pairs(props) do base[k] = v end
	return novo("TextLabel", base, pai)
end
local function foto(id, tam, pai, pos)
	local img = novo("ImageLabel", {
		Size = UDim2.fromOffset(tam, tam), Position = pos or UDim2.new(), BackgroundColor3 = COR.farda,
		Image = "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150",
	}, pai)
	canto(img, tam // 2)
	borda(img, COR.ouro, 2)
	return img
end

---------------------------------------------------------------- aparelho
local gui = novo("ScreenGui", { Name = "TabletEB", ResetOnSpawn = false, DisplayOrder = 10, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))

local tablet = canto(novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	BackgroundColor3 = COR.casco, Visible = false,
}, gui), 26)
borda(tablet, COR.borracha, 5)
local escala = novo("UIScale", {}, tablet)
for _, p in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
	canto(novo("Frame", {
		AnchorPoint = Vector2.new(p[1], p[2]), Position = UDim2.new(p[1], (p[1] == 0) and -7 or 7, p[2], (p[2] == 0) and -7 or 7),
		Size = UDim2.fromOffset(44, 44), BackgroundColor3 = COR.borracha, BorderSizePixel = 0,
	}, tablet), 14)
end
canto(novo("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 5), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = COR.borracha }, tablet), 4)

local camera = workspace.CurrentCamera
local function ajustar()
	local v = camera.ViewportSize
	local w, h = math.clamp(v.X - 30, 540, 860), math.clamp(v.Y - 70, 330, 500)
	tablet.Size = UDim2.fromOffset(w, h)
	escala.Scale = math.min(1, (v.X - 24) / w, (v.Y - 56) / h)
end
camera:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar)
ajustar()

local tela = canto(novo("Frame", {
	Position = UDim2.fromOffset(16, 16), Size = UDim2.new(1, -32, 1, -32),
	BackgroundColor3 = COR.tela, ClipsDescendants = true,
}, tablet), 10)

-- barra de status
local topo = novo("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = COR.farda, BorderSizePixel = 0 }, tela)
novo("Frame", { Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = COR.ouro, BorderSizePixel = 0 }, topo)
rotulo({ Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.6, 0, 1, 0), Text = "★ EXÉRCITO BRASILEIRO", Font = Enum.Font.Oswald, TextSize = 20 }, topo)
local relogio = rotulo({ Position = UDim2.new(1, -190, 0, 0), Size = UDim2.fromOffset(140, 40), Font = Enum.Font.RobotoMono, TextXAlignment = Enum.TextXAlignment.Right }, topo)
local fechar = canto(novo("TextButton", {
	Position = UDim2.new(1, -38, 0, 5), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = COR.perigo,
	Text = "X", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = COR.texto,
}, topo))

-- lateral
local lateral = novo("Frame", { Position = UDim2.fromOffset(0, 40), Size = UDim2.new(0, 168, 1, -40), BackgroundColor3 = COR.lateral, BorderSizePixel = 0 }, tela)
local cartaoEu = novo("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1 }, lateral)
foto(player.UserId, 40, cartaoEu, UDim2.fromOffset(9, 9))
rotulo({ Position = UDim2.fromOffset(56, 11), Size = UDim2.new(1, -60, 0, 18), Text = player.Name, Font = Enum.Font.GothamBold, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd }, cartaoEu)
local minhaSigla = rotulo({ Position = UDim2.fromOffset(56, 29), Size = UDim2.new(1, -60, 0, 18), TextColor3 = COR.ouro, TextSize = 12 }, cartaoEu)

local function rolagem(props, pai)
	local base = {
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = COR.ouro,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
	}
	for k, v in pairs(props) do base[k] = v end
	local r = novo("ScrollingFrame", base, pai)
	novo("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, r)
	novo("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 9), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8) }, r)
	return r
end
local menu = rolagem({ Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 1, -58) }, lateral)
local corpo = rolagem({ Position = UDim2.fromOffset(174, 46), Size = UDim2.new(1, -178, 1, -50) }, tela)

-- login
local login = novo("Frame", { Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 1, -40), BackgroundColor3 = COR.tela, BorderSizePixel = 0, ZIndex = 5 }, tela)
local caixa = canto(novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(400, 210), BackgroundColor3 = COR.cartao,
}, login), 10)
borda(caixa, COR.farda, 2)
foto(player.UserId, 84, caixa, UDim2.fromOffset(22, 26))
local ola = rotulo({ Position = UDim2.fromOffset(124, 32), Size = UDim2.new(1, -136, 0, 28), Font = Enum.Font.Oswald, TextSize = 24, TextTruncate = Enum.TextTruncate.AtEnd }, caixa)
local olaPatente = rotulo({ Position = UDim2.fromOffset(124, 62), Size = UDim2.new(1, -136, 0, 40), TextColor3 = COR.ouro, TextWrapped = true }, caixa)
rotulo({ Position = UDim2.fromOffset(0, 122), Size = UDim2.new(1, 0, 0, 22), Text = "Entrar no tablet?", TextXAlignment = Enum.TextXAlignment.Center, TextSize = 15 }, caixa)
local function botaoLogin(t, x, cor)
	return canto(novo("TextButton", { Position = UDim2.new(x, 0, 0, 156), Size = UDim2.new(0.42, 0, 0, 38), BackgroundColor3 = cor, Text = t, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = COR.texto }, caixa))
end
local sim = botaoLogin("SIM", 0.05, COR.farda)
local nao = botaoLogin("NÃO", 0.53, COR.perigo)

local aviso = canto(novo("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 34), Size = UDim2.new(0.8, 0, 0, 50),
	BackgroundColor3 = COR.farda, Font = Enum.Font.GothamBold, TextSize = 13, TextWrapped = true,
	TextColor3 = COR.texto, Visible = false, ZIndex = 20,
}, gui), 6)
borda(aviso, COR.ouro, 2)

local versaoAviso = 0
local function mostrar(t, segundos)
	versaoAviso += 1
	local v = versaoAviso
	aviso.Text, aviso.Visible = t, true
	task.delay(segundos or 4, function()
		if v == versaoAviso then aviso.Visible = false end
	end)
end

---------------------------------------------------------------- estado
local S, recebidoEm, logado = nil, 0, false
local aba = "Início"
local sel = { motivo = "", codigo = "", nick = "", tipo = "Treino", cats = {}, marcados = {}, modo = "todos",
	dNome = "", dSkin = "", dElite = false, dDev = false, dPatente = "CI", dDiv = "EB", dCargo = "PRACA" }
local contadores = {}
local ordem = 0
local desenhar

local function eu()
	for _, j in ipairs(S.jogadores) do
		if j.id == S.eu then return j end
	end
	return nil
end

local function atualizar()
	local ok, res = pcall(function() return acao:InvokeServer("estado") end)
	if ok and res and res.jogadores then
		S, recebidoEm = res, os.clock()
		if not logado and eu() then olaPatente.Text = C.Nome(eu().patente) end -- patente real
		if tablet.Visible then desenhar() end
	elseif ok and res and res.msg then
		mostrar(res.msg)
	end
end

local function enviar(nome, dados, quieto)
	local ok, res = pcall(function() return acao:InvokeServer(nome, dados) end)
	if ok and res then
		if not quieto then mostrar(res.msg or "Feito.") end
		if res.ok then sel.motivo = "" end
	else
		mostrar("Sem resposta do servidor.")
	end
	atualizar()
	return ok and res or nil
end

local function tempo(seg)
	if seg <= 0 then return "CDP LIBERADA" end
	return string.format("%02d:%02d:%02d", seg // 3600, (seg % 3600) // 60, seg % 60)
end

---------------------------------------------------------------- componentes
local function proxima() ordem += 1 return ordem end

local function texto(t, cor, tam, fonte, pai)
	return rotulo({
		LayoutOrder = proxima(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		Text = t, TextWrapped = true, TextColor3 = cor or COR.texto, TextSize = tam or 13, Font = fonte or Enum.Font.Gotham,
	}, pai or corpo)
end

local function titulo(t)
	local f = novo("Frame", { LayoutOrder = proxima(), Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 }, corpo)
	novo("Frame", { Position = UDim2.fromOffset(0, 8), Size = UDim2.fromOffset(4, 18), BackgroundColor3 = COR.ouro, BorderSizePixel = 0 }, f)
	rotulo({ Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -12, 0, 26), Text = t, Font = Enum.Font.Oswald, TextSize = 18 }, f)
end

local function botao(t, fn, cor, marcado, pai)
	local b = canto(novo("TextButton", {
		LayoutOrder = proxima(), Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = cor or COR.farda,
		Text = t, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = COR.texto, TextWrapped = true,
	}, pai or corpo))
	if marcado then borda(b, COR.ouro, 2) end
	b.Activated:Connect(fn)
	return b
end

local function confirmar(t, fn, cor, pai)
	local armado, b = false, nil
	b = botao(t, function()
		if armado then fn() return end
		armado = true
		b.Text = "TOQUE DE NOVO"
		task.delay(3, function()
			if b.Parent then armado = false b.Text = t end
		end)
	end, cor or COR.perigo, false, pai)
end

local function grade(colunas, altura)
	local f = novo("Frame", { LayoutOrder = proxima(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, corpo)
	novo("UIGridLayout", { CellSize = UDim2.new(1 / colunas, -5, 0, altura or 34), CellPadding = UDim2.fromOffset(5, 5), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	return f
end

-- opções em que só uma fica marcada
local function opcoes(colunas, lista, chave, nomear)
	local g = grade(colunas)
	for _, v in ipairs(lista) do
		botao(nomear and nomear(v) or v, function() sel[chave] = v desenhar() end,
			sel[chave] == v and COR.farda or COR.cartao, sel[chave] == v, g)
	end
end

local function azulejo(pai, legenda, valor, cor)
	local f = canto(novo("Frame", { LayoutOrder = proxima(), BackgroundColor3 = COR.cartao }, pai))
	rotulo({ Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -14, 0, 16), Text = legenda, TextColor3 = COR.fraco, TextSize = 11 }, f)
	return rotulo({ Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -14, 0, 28), Text = valor, TextColor3 = cor or COR.texto, Font = Enum.Font.RobotoMono, TextSize = 17, TextTruncate = Enum.TextTruncate.AtEnd }, f)
end

local function campo(chave, dica)
	local c = canto(novo("TextBox", {
		LayoutOrder = proxima(), Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = COR.borracha,
		Text = sel[chave], PlaceholderText = dica, ClearTextOnFocus = false, Font = Enum.Font.Gotham,
		TextSize = 13, TextColor3 = COR.texto, PlaceholderColor3 = COR.fraco,
	}, corpo))
	borda(c, COR.farda)
	c:GetPropertyChangedSignal("Text"):Connect(function() sel[chave] = c.Text end)
end

local function fichaJogador(j, sub, marcado, fn, pai)
	local b = botao("", fn, COR.cartao, marcado, pai)
	foto(j.foto, 30, b, UDim2.fromOffset(6, 7))
	rotulo({ Position = UDim2.fromOffset(44, 5), Size = UDim2.new(1, -48, 0, 17), Text = j.nome, Font = Enum.Font.GothamBold, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd }, b)
	rotulo({ Position = UDim2.fromOffset(44, 22), Size = UDim2.new(1, -48, 0, 16), Text = sub, TextColor3 = COR.ouro, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd }, b)
end

local function escolherJogador(filtro, info)
	local g = grade(2, 44)
	local achou = false
	for _, j in ipairs(S.jogadores) do
		if j.id ~= S.eu and filtro(j) then
			achou = true
			fichaJogador(j, info and info(j) or C.Nome(j.patente), sel.alvo == j.id, function() sel.alvo = j.id desenhar() end, g)
		end
	end
	if not achou then texto("Nenhum jogador disponível neste servidor.", COR.fraco) end
end

local function minhasDivisoes(minimo)
	local lista, j = {}, eu()
	for _, d in ipairs(C.Divisoes) do
		if j.divs[d] and C.IndiceDiv(j.divs[d].cargo) >= C.IndiceDiv(minimo) then table.insert(lista, d) end
	end
	return lista
end

local function nomesCategorias(indices)
	local t = {}
	for _, i in ipairs(indices) do table.insert(t, C.Categorias[i].nome) end
	return table.concat(t, ", ")
end

---------------------------------------------------------------- abas
local Abas = {}

Abas["Início"] = function()
	local j = eu()
	titulo(C.Nome(j.patente))
	local g = grade(3, 58)
	table.insert(contadores, { label = azulejo(g, "Próxima promoção", "", COR.ok), seg = j.cdp })
	azulejo(g, "No servidor", #Players:GetPlayers() .. " pessoas")
	local atual = player.Team and player.Team.Name or "Sem time"
	azulejo(g, "Aparecendo em", atual)

	local minhas = minhasDivisoes("CANDIDATO")
	if #minhas > 0 then
		titulo("Minhas divisões")
		for _, d in ipairs(minhas) do
			local m = j.divs[d]
			local gd = grade(2, 44)
			table.insert(contadores, { label = azulejo(gd, C.NomeDiv(d, m.cargo), "", COR.ok), seg = m.cdp })
			if not S.criador then
				confirmar("SAIR DA DIVISÃO " .. d, function() enviar("divSair", { div = d }) end, COR.perigo, gd)
			end
		end
		titulo("Trocar onde aparecer")
		texto("Você renasce no time escolhido.", COR.fraco, 12)
		local gl = grade(3)
		local lista = { "EB" }
		for _, d in ipairs(minhas) do table.insert(lista, d) end
		for _, id in ipairs(lista) do
			local nome = id == "EB" and (C.Indice(j.patente) >= C.Indice(C.MinTimeOficiais) and "Oficiais" or "EB") or id
			botao(nome, function() enviar("lotacao", { div = id }) end, COR.cartao,
				S.lotacao == id or (id == "EB" and S.lotacao == C.TimeDaPatente(j.patente)), gl)
		end
	end

	titulo("Efetivo por time")
	for _, t in ipairs(Teams:GetTeams()) do
		local nomes = {}
		for _, p in ipairs(t:GetPlayers()) do table.insert(nomes, p:GetAttribute("EB_Nome") or p.Name) end
		texto(t.Name .. "  |  " .. #nomes, t.TeamColor.Color, 13, Enum.Font.GothamBold)
		if #nomes > 0 then texto(table.concat(nomes, ", "), COR.fraco, 12) end
	end
end

Abas["Recrutar"] = function()
	titulo("Recrutamento de civis")
	escolherJogador(function(j) return j.patente == "CI" end)
	campo("motivo", "Motivo do recrutamento")
	botao("RECRUTAR", function() enviar("recrutar", { alvo = sel.alvo, motivo = sel.motivo }) end)
end

Abas["Promover"] = function()
	local meu = C.Indice(eu().patente)
	titulo("Promover uma patente")
	escolherJogador(function(j) return j.patente ~= "CI" and C.Indice(j.patente) + 1 < meu end,
		function(j) return C.Nome(j.patente) .. (j.cdp > 0 and " (CDP)" or "") end)
	campo("motivo", "Motivo da promoção")
	botao("PROMOVER", function() enviar("promover", { alvo = sel.alvo, motivo = sel.motivo }) end)
end

Abas["Divisão"] = function()
	titulo("Comando de divisão")
	local lista = minhasDivisoes(C.MinDivAceitar)
	if not table.find(lista, sel.div) then sel.div = lista[1] end
	opcoes(4, lista, "div")
	local d = sel.div
	local cargo = eu().divs[d].cargo
	local promove = C.IndiceDiv(cargo) >= C.IndiceDiv(C.MinDivPromover)

	titulo("Fora da divisão (para aceitar)")
	escolherJogador(function(j) return j.patente ~= "CI" and not j.divs[d] end)
	if promove then
		titulo("Membros (para promover)")
		escolherJogador(function(j) return j.divs[d] ~= nil and C.IndiceDiv(j.divs[d].cargo) + 1 < C.IndiceDiv(cargo) end,
			function(j) return C.CargoDiv(j.divs[d].cargo).nome .. (j.divs[d].cdp > 0 and " (CDP)" or "") end)
	end
	campo("motivo", "Motivo")
	botao("ACEITAR NA DIVISÃO", function() enviar("divAceitar", { alvo = sel.alvo, div = d, motivo = sel.motivo }) end)
	if promove then
		botao("PROMOVER NA DIVISÃO", function() enviar("divPromover", { alvo = sel.alvo, div = d, motivo = sel.motivo }) end)
	end
end

local function carregarAtivos()
	local r = enviar("treinosAtivos", {}, true)
	if r and r.dados then sel.ativos = r.dados desenhar() end
end

Abas["Treinos"] = function()
	if S.dev then
		titulo("Todos os treinos abertos")
		botao("ATUALIZAR LISTA", carregarAtivos, COR.cartao)
		if not sel.ativos then texto("Toque em atualizar para ver.", COR.fraco)
		elseif #sel.ativos == 0 then texto("Nenhum treino aberto agora.", COR.fraco) end
		for _, a in ipairs(sel.ativos or {}) do
			botao("ENTRAR | " .. a.tipo .. (a.divisao and (" " .. a.divisao) or "") .. " de " .. a.host .. " | " .. nomesCategorias(a.categorias),
				function() enviar("treinoEntrar", { codigo = a.codigo }) end)
		end
	end

	titulo("Avisos de treino e TAF")
	if #S.avisos == 0 then texto("Nenhum aviso ativo. Se tiver um código, digite abaixo.", COR.fraco) end
	for _, a in ipairs(S.avisos) do
		botao(a.tipo .. (a.divisao and (" " .. a.divisao) or "") .. " | código " .. a.codigo .. " | " .. a.host .. " | " .. nomesCategorias(a.categorias),
			function() sel.codigo = a.codigo desenhar() end, COR.cartao)
	end
	campo("codigo", "Código de 4 números")
	botao("ENTRAR NO SERVIDOR", function() enviar("treinoEntrar", { codigo = sel.codigo }) end)

	local j = eu()
	local divs = minhasDivisoes(C.MinDivTreino)
	local podeTreino = C.Indice(j.patente) >= C.Indice(C.MinCriarTreino)
	local podeTaf = #divs > 0 and (podeTreino or not C.TafExigePatenteDeTreino)
	if not (podeTreino or podeTaf) then return end

	titulo("Criar treino")
	if not podeTreino then sel.tipo = "TAF" end
	if not podeTaf then sel.tipo = "Treino" end
	local tipos = {}
	if podeTreino then table.insert(tipos, "Treino") end
	if podeTaf then table.insert(tipos, "TAF") end
	opcoes(2, tipos, "tipo")
	if sel.tipo == "TAF" then
		if not table.find(divs, sel.div) then sel.div = divs[1] end
		opcoes(4, divs, "div")
	end
	texto("Escolha até 3 categorias:", COR.fraco)
	local max = C.CategoriaDe(j.patente) or 0
	if j.patente == "CR" or j.patente == "SCR" then max = #C.Categorias end
	local gc = grade(2)
	for i = 1, max do
		local pos = table.find(sel.cats, i)
		botao(C.Categorias[i].nome, function()
			if pos then table.remove(sel.cats, pos)
			elseif #sel.cats < 3 then table.insert(sel.cats, i)
			else mostrar("Máximo de 3 categorias.") end
			desenhar()
		end, pos and COR.farda or COR.cartao, pos ~= nil, gc)
	end
	confirmar("CRIAR E IR PARA O SERVIDOR", function()
		enviar("treinoCriar", { tipo = sel.tipo, categorias = sel.cats, div = sel.div })
	end, COR.farda)
end

Abas["Instrutor"] = function()
	titulo("Comandos do instrutor")
	local nomes = { todos = "TODOS", so = "SÓ MARCADOS", menos = "MENOS MARCADOS" }
	opcoes(3, { "todos", "so", "menos" }, "modo", function(v) return nomes[v] end)
	local function comando(cmd)
		enviar("comando", { cmd = cmd, modo = sel.modo, marcados = sel.marcados })
	end
	local g = grade(4, 40)
	botao("CONGELAR", function() comando("congelar") end, COR.farda, false, g)
	botao("SOLTAR", function() comando("soltar") end, COR.farda, false, g)
	botao("CHAMAR", function() comando("chamar") end, COR.farda, false, g)
	confirmar("KICK", function() comando("expulsar") end, COR.perigo, g)
	texto("Toque no jogador para marcar. Desenvolvedor+ não é congelado nem expulso.", COR.fraco, 12)

	titulo("Recrutas do treino")
	for _, j in ipairs(S.jogadores) do
		if j.id ~= S.eu then
			local n = j.nota or {}
			local pos = table.find(sel.marcados, j.id)
			local sub = C.Nome(j.patente) .. (j.protegido and " | protegido" or "") .. (j.gelo and " | CONGELADO" or "") .. (n.aprovado and " | APROVADO" or "")
			local gj = grade(1, 44)
			fichaJogador(j, sub, pos ~= nil, function()
				if pos then table.remove(sel.marcados, pos) else table.insert(sel.marcados, j.id) end
				desenhar()
			end, gj)
			local gn = grade(2)
			for _, crit in ipairs(C.Criterios) do
				local linha = novo("Frame", { LayoutOrder = proxima(), BackgroundTransparency = 1 }, gn)
				botao("-", function() enviar("pontuar", { alvo = j.id, criterio = crit, delta = -1 }, true) end, COR.cartao, false, linha).Size = UDim2.new(0, 34, 1, 0)
				rotulo({ Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -76, 1, 0), Text = crit .. ": " .. (n[crit] or 0), TextXAlignment = Enum.TextXAlignment.Center }, linha)
				local mais = botao("+", function() enviar("pontuar", { alvo = j.id, criterio = crit, delta = 1 }, true) end, COR.cartao, false, linha)
				mais.Size, mais.Position = UDim2.new(0, 34, 1, 0), UDim2.new(1, -34, 0, 0)
			end
			botao(n.aprovado and "REMOVER APROVAÇÃO" or "APROVAR", function() enviar("pontuar", { alvo = j.id, criterio = "aprovado" }) end)
		end
	end
	texto("Depois de aprovar, promova na aba Promover (ou Divisão, no TAF).", COR.fraco)
	confirmar("ENCERRAR TREINO", function() enviar("encerrar", {}) end)
end

Abas["Disfarce"] = function()
	titulo("Disfarce" .. (S.disfarcado and " (ativo)" or ""))
	texto("Vale neste servidor. O menu do Roblox (Esc) ainda mostra sua conta real.", COR.fraco, 12)
	campo("dNome", "Novo nome (vazio = o seu)")
	campo("dSkin", "Nick de quem você quer a skin (vazio = a sua)")
	local g = grade(2)
	botao("ELITE: " .. (sel.dElite and "SIM" or "NÃO"), function() sel.dElite = not sel.dElite desenhar() end, sel.dElite and COR.farda or COR.cartao, sel.dElite, g)
	botao("DESENVOLVEDOR: " .. (sel.dDev and "SIM" or "NÃO"), function() sel.dDev = not sel.dDev desenhar() end, sel.dDev and COR.farda or COR.cartao, sel.dDev, g)

	titulo("Patente que vai aparecer")
	local siglas = {}
	for _, p in ipairs(C.Patentes) do table.insert(siglas, p.sigla) end
	opcoes(6, siglas, "dPatente")
	texto(C.Nome(sel.dPatente), COR.ouro)

	titulo("Onde aparecer")
	local lugares = { "EB" }
	for _, d in ipairs(C.Divisoes) do table.insert(lugares, d) end
	opcoes(5, lugares, "dDiv", function(v) return v == "EB" and "EB/OF/CI" or v end)
	if sel.dDiv ~= "EB" then
		local cargos = {}
		for _, c in ipairs(C.CargosDivisao) do table.insert(cargos, c.id) end
		opcoes(3, cargos, "dCargo", function(v) return (C.CargoDiv(v).nome:gsub("{SIGLA}", sel.dDiv)) end)
	end
	botao("APLICAR DISFARCE", function()
		enviar("disfarce", { nome = sel.dNome, skin = sel.dSkin, elite = sel.dElite, dev = sel.dDev,
			patente = sel.dPatente, div = sel.dDiv, cargo = sel.dCargo })
	end)
	confirmar("TIRAR DISFARCE", function() enviar("disfarceTirar", {}) end)
end

Abas["Whitelist"] = function()
	titulo("Painel whitelist")
	escolherJogador(function() return true end)
	campo("motivo", "Motivo (obrigatório)")

	titulo("Setar patente")
	local siglas = {}
	for _, p in ipairs(C.Patentes) do
		if p.sigla ~= "CI" and p.sigla ~= "CR" and (p.sigla ~= "SCR" or S.criador) then table.insert(siglas, p.sigla) end
	end
	opcoes(5, siglas, "patente")
	local function painel(modo)
		enviar("painel", { modo = modo, alvo = sel.alvo, patente = sel.patente, motivo = sel.motivo })
	end
	botao("SETAR " .. (sel.patente and C.Nome(sel.patente) or "(escolha acima)"), function() painel("setar") end)
	local g = grade(2)
	confirmar("REBAIXAR UMA", function() painel("rebaixar") end, COR.perigo, g)
	confirmar("EXILAR DO EB", function() painel("exilar") end, COR.perigo, g)

	titulo("Cargo em divisão")
	if not table.find(C.Divisoes, sel.div) then sel.div = C.Divisoes[1] end
	opcoes(4, C.Divisoes, "div")
	local cargos = {}
	for _, c in ipairs(C.CargosDivisao) do
		if c.id ~= "CRIADOR_DA" and (c.id ~= "CRIADOR" or S.criador) then table.insert(cargos, c.id) end
	end
	table.insert(cargos, "REMOVER")
	opcoes(3, cargos, "cargo", function(v) return v == "REMOVER" and "REMOVER" or C.CargoDiv(v).nome end)
	confirmar("APLICAR NA DIVISÃO " .. sel.div, function()
		enviar("painelDivisao", { alvo = sel.alvo, div = sel.div, cargo = sel.cargo, motivo = sel.motivo })
	end, COR.farda)
end

Abas["Logs"] = function()
	titulo("Registros deste servidor")
	if #S.logs == 0 then texto("Nada registrado ainda.", COR.fraco) end
	for _, l in ipairs(S.logs) do
		texto(os.date("%H:%M", l.hora) .. "  " .. l.tipo .. "  " .. l.autor .. " > " .. l.alvo, COR.ouro, 13, Enum.Font.GothamBold)
		texto(l.de .. " para " .. l.para .. "\nMotivo: " .. l.motivo, COR.texto, 12)
	end
end

Abas["Black List"] = function()
	titulo("Black list (banimento permanente)")
	campo("nick", "Nick exato do jogador")
	campo("motivo", "Motivo")
	confirmar("BANIR DO JOGO", function() enviar("ban", { nome = sel.nick, motivo = sel.motivo }) end)
	confirmar("DESBANIR", function() enviar("ban", { nome = sel.nick, desfazer = true }) end, COR.farda)
end

local ICONES = { ["Início"] = "🏠", Recrutar = "➕", Promover = "⬆️", ["Divisão"] = "🎖️", Treinos = "🎯",
	Instrutor = "📋", Whitelist = "🛡️", Logs = "📜", Disfarce = "🎭", ["Black List"] = "⛔" }

local function abasVisiveis()
	local j = eu()
	local i = C.Indice(j.patente)
	local lista = { "Início" }
	local function add(n, cond) if cond then table.insert(lista, n) end end
	add("Recrutar", i >= C.Indice(C.MinRecrutar))
	add("Promover", i >= C.Indice(C.MinPromover))
	add("Divisão", #minhasDivisoes(C.MinDivAceitar) > 0)
	add("Treinos", i > 1)
	add("Instrutor", S.host)
	add("Whitelist", S.painel)
	add("Logs", S.logs ~= nil)
	add("Disfarce", S.chefe)
	add("Black List", S.chefe)
	return lista
end

desenhar = function()
	if not logado or not S or not eu() then return end
	local posicao = corpo.CanvasPosition
	for _, pai in ipairs({ menu, corpo }) do
		for _, f in ipairs(pai:GetChildren()) do
			if f:IsA("GuiObject") then f:Destroy() end
		end
	end
	contadores, ordem = {}, 0
	local lista = abasVisiveis()
	if not table.find(lista, aba) then aba = "Início" end
	for _, nome in ipairs(lista) do
		local b = botao("  " .. ICONES[nome] .. "  " .. nome, function()
			aba, sel.alvo, sel.motivo = nome, nil, ""
			desenhar()
			corpo.CanvasPosition = Vector2.zero
		end, aba == nome and COR.farda or COR.lateral, aba == nome, menu)
		b.TextXAlignment = Enum.TextXAlignment.Left
	end
	minhaSigla.Text = eu().patente
	Abas[aba]()
	task.defer(function() corpo.CanvasPosition = posicao end)
end

---------------------------------------------------------------- abrir, login e fechar
local function esconder()
	tablet.Visible, logado = false, false
end

local function abrir()
	logado = false
	login.Visible = true
	ola.Text = "Olá, " .. player.Name
	local ls = player:FindFirstChild("leaderstats")
	olaPatente.Text = ls and ls.Patente.Value or ""
	tablet.Visible = true
	tablet.Position = UDim2.fromScale(0.5, 0.62)
	TweenService:Create(tablet, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
	task.spawn(atualizar)
end

local function guardar()
	esconder()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum:UnequipTools() end
end

sim.Activated:Connect(function()
	logado, login.Visible, aba = true, false, "Início"
	desenhar()
	atualizar()
end)
nao.Activated:Connect(guardar)
fechar.Activated:Connect(guardar)

local function personagem(char)
	esconder()
	char.ChildAdded:Connect(function(o)
		if o:IsA("Tool") and o.Name == "Tablet EB" then abrir() end
	end)
	char.ChildRemoved:Connect(function(o)
		if o.Name == "Tablet EB" then esconder() end
	end)
end
player.CharacterAdded:Connect(personagem)
if player.Character then personagem(player.Character) end

evento.OnClientEvent:Connect(function(tipo, dado)
	if tipo == "toast" then
		mostrar(dado, 6)
	elseif tipo == "anuncio" then
		mostrar("📢 " .. dado.tipo .. (dado.divisao and (" " .. dado.divisao) or "") .. " aberto por " .. dado.host
			.. ". Código: " .. dado.codigo, C.DuracaoBanner)
	end
	-- não redesenha enquanto a pessoa está digitando
	if tipo ~= "toast" and tablet.Visible and not UserInputService:GetFocusedTextBox() then atualizar() end
end)

task.spawn(function()
	while true do
		if tablet.Visible then
			relogio.Text = os.date("%H:%M")
			if S then
				local passou = math.floor(os.clock() - recebidoEm)
				for _, c in ipairs(contadores) do
					if c.label.Parent then c.label.Text = tempo(c.seg - passou) end
				end
			end
		end
		task.wait(0.5)
	end
end)

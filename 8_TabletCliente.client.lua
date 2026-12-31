-- LocalScript | Nome: TabletCliente | Local: StarterPlayer > StarterPlayerScripts
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Teams = game:GetService("Teams")

local C = require(ReplicatedStorage:WaitForChild("EBConfig"))
local acao = ReplicatedStorage:WaitForChild("EBAcao")
local evento = ReplicatedStorage:WaitForChild("EBEvento")
local player = Players.LocalPlayer

local COR = {
	casco = Color3.fromRGB(14, 16, 11), tela = Color3.fromRGB(23, 27, 19),
	painel = Color3.fromRGB(34, 40, 27), farda = Color3.fromRGB(62, 76, 40),
	ouro = Color3.fromRGB(203, 167, 68), texto = Color3.fromRGB(232, 229, 213),
	fraco = Color3.fromRGB(150, 154, 130), perigo = Color3.fromRGB(146, 48, 38),
}

---------------------------------------------------------------- construtores
local function novo(classe, props, pai)
	local o = Instance.new(classe)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = pai
	return o
end
local function canto(o, r) novo("UICorner", { CornerRadius = UDim.new(0, r or 3) }, o) return o end
local function borda(o, cor, e)
	novo("UIStroke", { Color = cor, Thickness = e or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end

local gui = novo("ScreenGui", { Name = "TabletEB", ResetOnSpawn = false, DisplayOrder = 10 }, player:WaitForChild("PlayerGui"))

local tablet = canto(novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(760, 460), BackgroundColor3 = COR.casco, Visible = false,
}, gui), 18)
borda(tablet, COR.farda, 3)
local escala = novo("UIScale", {}, tablet)

local camera = workspace.CurrentCamera
local function ajustar()
	local v = camera.ViewportSize
	-- no celular o tablet encolhe o tamanho antes de encolher as letras
	local w, h = math.clamp(v.X - 16, 480, 760), math.clamp(v.Y - 60, 300, 460)
	tablet.Size = UDim2.fromOffset(w, h)
	escala.Scale = math.min(1, (v.X - 12) / w, (v.Y - 48) / h)
end
camera:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar)
ajustar()

local tela = canto(novo("Frame", {
	Position = UDim2.fromOffset(12, 12), Size = UDim2.new(1, -24, 1, -24), BackgroundColor3 = COR.tela,
}, tablet), 8)

local topo = canto(novo("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = COR.farda }, tela), 8)
novo("Frame", { Position = UDim2.new(0, 0, 1, -3), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = COR.ouro, BorderSizePixel = 0 }, topo)
novo("TextLabel", {
	Position = UDim2.fromOffset(14, 5), Size = UDim2.new(0.6, 0, 0, 24), BackgroundTransparency = 1,
	Text = "★ EXÉRCITO BRASILEIRO", Font = Enum.Font.Oswald, TextSize = 22,
	TextColor3 = COR.texto, TextXAlignment = Enum.TextXAlignment.Left,
}, topo)
local identidade = novo("TextLabel", {
	Position = UDim2.fromOffset(14, 30), Size = UDim2.new(1, -70, 0, 18), BackgroundTransparency = 1,
	Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = COR.ouro,
	TextXAlignment = Enum.TextXAlignment.Left, Text = "",
}, topo)
local fechar = canto(novo("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, -2), Size = UDim2.fromOffset(34, 34),
	BackgroundColor3 = COR.casco, Text = "X", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = COR.texto,
}, topo))

local menu = novo("ScrollingFrame", {
	Position = UDim2.fromOffset(8, 64), Size = UDim2.new(0, 150, 1, -72), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
}, tela)
novo("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, menu)

local corpo = novo("ScrollingFrame", {
	Position = UDim2.fromOffset(166, 64), Size = UDim2.new(1, -174, 1, -72), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = COR.ouro,
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
}, tela)
novo("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, corpo)
novo("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2) }, corpo)

local aviso = canto(novo("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.new(0.8, 0, 0, 52),
	BackgroundColor3 = COR.farda, Font = Enum.Font.GothamBold, TextSize = 14, TextWrapped = true,
	TextColor3 = COR.texto, Visible = false, ZIndex = 20,
}, gui), 6)
borda(aviso, COR.ouro, 2)

local versaoAviso = 0
local function mostrar(texto, segundos)
	versaoAviso += 1
	local v = versaoAviso
	aviso.Text, aviso.Visible = texto, true
	task.delay(segundos or 4, function()
		if v == versaoAviso then aviso.Visible = false end
	end)
end

---------------------------------------------------------------- estado
local S, recebidoEm = nil, 0
local aba = "Início"
local sel = { alvo = nil, patente = nil, div = nil, cargo = nil, cats = {}, tipo = "Treino", motivo = "", codigo = "", nick = "" }
local contadores = {} -- textos de CDP que atualizam sozinhos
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
		if tablet.Visible then desenhar() end
	elseif ok and res and res.msg then
		mostrar(res.msg)
	end
end

local function enviar(nome, dados)
	local ok, res = pcall(function() return acao:InvokeServer(nome, dados) end)
	if ok and res then
		mostrar(res.msg or "Feito.")
		if res.ok then sel.motivo = "" end
	else
		mostrar("Sem resposta do servidor.")
	end
	atualizar()
end

local function tempo(seg)
	if seg <= 0 then return "CDP LIBERADA" end
	return string.format("CDP: %02d:%02d:%02d", seg // 3600, (seg % 3600) // 60, seg % 60)
end

---------------------------------------------------------------- componentes
local function proxima() ordem += 1 return ordem end

local function texto(t, cor, tam, fonte)
	return novo("TextLabel", {
		LayoutOrder = proxima(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Text = t, TextWrapped = true, Font = fonte or Enum.Font.Gotham,
		TextSize = tam or 13, TextColor3 = cor or COR.texto, TextXAlignment = Enum.TextXAlignment.Left,
	}, corpo)
end
local function titulo(t) return texto(t, COR.ouro, 18, Enum.Font.Oswald) end

local function botao(t, fn, cor, marcado, pai)
	local b = canto(novo("TextButton", {
		LayoutOrder = proxima(), Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = cor or COR.farda,
		Text = t, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = COR.texto, TextWrapped = true,
	}, pai or corpo))
	if marcado then borda(b, COR.ouro, 2) end
	b.Activated:Connect(fn)
	return b
end

-- botão que pede um segundo toque para confirmar
local function confirmar(t, fn, cor)
	local armado = false
	local b
	b = botao(t, function()
		if armado then fn() return end
		armado = true
		b.Text = "TOQUE DE NOVO PARA CONFIRMAR"
		task.delay(3, function()
			if b.Parent then armado = false b.Text = t end
		end)
	end, cor or COR.perigo)
end

local function grade(colunas)
	local f = novo("Frame", {
		LayoutOrder = proxima(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, corpo)
	novo("UIGridLayout", {
		CellSize = UDim2.new(1 / colunas, -5, 0, 32), CellPadding = UDim2.fromOffset(5, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, f)
	return f
end

local function campo(chave, dica)
	local c = canto(novo("TextBox", {
		LayoutOrder = proxima(), Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = COR.casco,
		Text = sel[chave], PlaceholderText = dica, ClearTextOnFocus = false, Font = Enum.Font.Gotham,
		TextSize = 13, TextColor3 = COR.texto, PlaceholderColor3 = COR.fraco,
	}, corpo))
	borda(c, COR.farda)
	c:GetPropertyChangedSignal("Text"):Connect(function() sel[chave] = c.Text end)
end

local function escolherJogador(filtro, rotulo)
	local g = grade(2)
	local achou = false
	for _, j in ipairs(S.jogadores) do
		if j.id ~= S.eu and filtro(j) then
			achou = true
			botao(j.nome .. " | " .. (rotulo and rotulo(j) or j.patente), function()
				sel.alvo = j.id
				desenhar()
			end, COR.painel, sel.alvo == j.id, g)
		end
	end
	if not achou then texto("Nenhum jogador disponível neste servidor.", COR.fraco) end
end

---------------------------------------------------------------- abas
local Abas = {}

Abas["Início"] = function()
	local j = eu()
	titulo(C.Nome(j.patente))
	table.insert(contadores, { label = texto("", COR.texto, 15, Enum.Font.RobotoMono), seg = j.cdp })

	for _, d in ipairs(C.Divisoes) do
		local m = j.divs[d]
		if m then
			titulo(C.NomeDiv(d, m.cargo))
			table.insert(contadores, { label = texto("", COR.fraco, 13, Enum.Font.RobotoMono), seg = m.cdp })
			if not S.criador then
				confirmar("SAIR DA DIVISÃO " .. d, function() enviar("divSair", { div = d }) end)
			end
		end
	end

	titulo("Efetivo no servidor: " .. #Players:GetPlayers())
	for _, t in ipairs(Teams:GetTeams()) do
		local nomes = {}
		for _, p in ipairs(t:GetPlayers()) do table.insert(nomes, p.Name) end
		texto(t.Name .. ": " .. #nomes, t.TeamColor.Color, 14, Enum.Font.GothamBold)
		if #nomes > 0 then texto(table.concat(nomes, ", "), COR.fraco, 12) end
	end
	local sem = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if not p.Team then sem += 1 end
	end
	if sem > 0 then texto("Sem time: " .. sem, COR.fraco) end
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
	escolherJogador(function(j)
		return j.patente ~= "CI" and C.Indice(j.patente) + 1 < meu
	end, function(j) return j.patente .. (j.cdp > 0 and " (CDP)" or "") end)
	campo("motivo", "Motivo da promoção")
	botao("PROMOVER", function() enviar("promover", { alvo = sel.alvo, motivo = sel.motivo }) end)
end

local function seletorDivisao(lista)
	if not table.find(lista, sel.div) then sel.div = lista[1] end
	local g = grade(4)
	for _, d in ipairs(lista) do
		botao(d, function() sel.div = d desenhar() end, COR.painel, sel.div == d, g)
	end
end

local function minhasDivisoes(minimo)
	local lista, j = {}, eu()
	for _, d in ipairs(C.Divisoes) do
		if j.divs[d] and C.IndiceDiv(j.divs[d].cargo) >= C.IndiceDiv(minimo) then
			table.insert(lista, d)
		end
	end
	return lista
end

Abas["Divisão"] = function()
	titulo("Comando de divisão")
	seletorDivisao(minhasDivisoes(C.MinDivAceitar))
	local d = sel.div
	local cargo = eu().divs[d].cargo

	titulo("Aceitar entrada")
	escolherJogador(function(j) return j.patente ~= "CI" and not j.divs[d] end)
	if C.IndiceDiv(cargo) >= C.IndiceDiv(C.MinDivPromover) then
		titulo("Promover na divisão")
		escolherJogador(function(j)
			return j.divs[d] ~= nil and C.IndiceDiv(j.divs[d].cargo) + 1 < C.IndiceDiv(cargo)
		end, function(j)
			return C.CargoDiv(j.divs[d].cargo).nome .. (j.divs[d].cdp > 0 and " (CDP)" or "")
		end)
	end
	campo("motivo", "Motivo")
	botao("ACEITAR NA DIVISÃO", function() enviar("divAceitar", { alvo = sel.alvo, div = d, motivo = sel.motivo }) end)
	if C.IndiceDiv(cargo) >= C.IndiceDiv(C.MinDivPromover) then
		botao("PROMOVER NA DIVISÃO", function() enviar("divPromover", { alvo = sel.alvo, div = d, motivo = sel.motivo }) end)
	end
end

Abas["Treinos"] = function()
	titulo("Avisos de treino e TAF")
	if #S.avisos == 0 then texto("Nenhum aviso ativo. Se você tem um código, digite abaixo.", COR.fraco) end
	for _, a in ipairs(S.avisos) do
		local cats = {}
		for _, i in ipairs(a.categorias) do table.insert(cats, C.Categorias[i].nome) end
		botao(a.tipo .. (a.divisao and (" " .. a.divisao) or "") .. " | código " .. a.codigo .. " | " .. a.host
			.. " | " .. table.concat(cats, ", "), function() sel.codigo = a.codigo desenhar() end, COR.painel)
	end
	campo("codigo", "Código de 4 números")
	botao("ENTRAR NO SERVIDOR", function() enviar("treinoEntrar", { codigo = sel.codigo }) end)

	local j = eu()
	local divs = minhasDivisoes(C.MinDivTreino)
	local podeTreino = C.Indice(j.patente) >= C.Indice(C.MinCriarTreino)
	local podeTaf = #divs > 0 and (podeTreino or not C.TafExigePatenteDeTreino)
	if not (podeTreino or podeTaf) then return end

	titulo("Criar treino")
	local g = grade(2)
	if podeTreino then botao("TREINO (patente)", function() sel.tipo = "Treino" desenhar() end, COR.painel, sel.tipo == "Treino", g) end
	if podeTaf then botao("TAF (divisão)", function() sel.tipo = "TAF" desenhar() end, COR.painel, sel.tipo == "TAF", g) end
	if not podeTreino then sel.tipo = "TAF" end
	if not podeTaf then sel.tipo = "Treino" end
	if sel.tipo == "TAF" then seletorDivisao(divs) end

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
		end, COR.painel, pos ~= nil, gc)
	end
	confirmar("CRIAR E IR PARA O SERVIDOR", function()
		enviar("treinoCriar", { tipo = sel.tipo, categorias = sel.cats, div = sel.div })
	end, COR.farda)
end

Abas["Instrutor"] = function()
	titulo("Painel do instrutor")
	for _, j in ipairs(S.jogadores) do
		if j.id ~= S.eu then
			local n = j.nota or {}
			texto(j.nome .. " | " .. j.patente .. (n.aprovado and " | APROVADO" or ""), n.aprovado and COR.ouro or COR.texto, 14, Enum.Font.GothamBold)
			for _, crit in ipairs(C.Criterios) do
				local g = grade(3)
				botao("-1", function() enviar("pontuar", { alvo = j.id, criterio = crit, delta = -1 }) end, COR.painel, false, g)
				botao(crit .. ": " .. (n[crit] or 0), function() end, COR.casco, false, g)
				botao("+1", function() enviar("pontuar", { alvo = j.id, criterio = crit, delta = 1 }) end, COR.painel, false, g)
			end
			botao(n.aprovado and "REMOVER APROVAÇÃO" or "APROVAR", function() enviar("pontuar", { alvo = j.id, criterio = "aprovado" }) end)
			confirmar("EXPULSAR " .. j.nome, function() enviar("expulsar", { alvo = j.id }) end)
		end
	end
	texto("Depois de aprovar, promova na aba Promover (ou Divisão, no caso de TAF).", COR.fraco)
	confirmar("ENCERRAR TREINO", function() enviar("encerrar") end)
end

Abas["Whitelist"] = function()
	titulo("Painel whitelist")
	escolherJogador(function() return true end)
	campo("motivo", "Motivo (obrigatório)")

	titulo("Setar patente")
	local g = grade(4)
	for _, p in ipairs(C.Patentes) do
		if p.sigla ~= "CI" and p.sigla ~= "CR" and (p.sigla ~= "SCR" or S.criador) then
			botao(p.sigla, function() sel.patente = p.sigla desenhar() end, COR.painel, sel.patente == p.sigla, g)
		end
	end
	local function painel(modo)
		enviar("painel", { modo = modo, alvo = sel.alvo, patente = sel.patente, motivo = sel.motivo })
	end
	botao("SETAR " .. (sel.patente and C.Nome(sel.patente) or "(escolha acima)"), function() painel("setar") end)
	confirmar("REBAIXAR UMA PATENTE", function() painel("rebaixar") end)
	confirmar("EXILAR DO EB (volta a civil)", function() painel("exilar") end)

	titulo("Cargo em divisão")
	seletorDivisao(C.Divisoes)
	local gd = grade(3)
	for _, c in ipairs(C.CargosDivisao) do
		if c.id ~= "CRIADOR_DA" and (c.id ~= "CRIADOR" or S.criador) then
			botao(c.nome, function() sel.cargo = c.id desenhar() end, COR.painel, sel.cargo == c.id, gd)
		end
	end
	botao("REMOVER DA DIVISÃO", function() sel.cargo = "REMOVER" desenhar() end, COR.painel, sel.cargo == "REMOVER", gd)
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
	add("Black List", S.chefe)
	return lista
end

desenhar = function()
	if not S or not eu() then return end
	local rolagem = corpo.CanvasPosition
	for _, pai in ipairs({ menu, corpo }) do
		for _, f in ipairs(pai:GetChildren()) do
			if f:IsA("GuiObject") then f:Destroy() end
		end
	end
	contadores, ordem = {}, 0
	local lista = abasVisiveis()
	if not table.find(lista, aba) then aba = "Início" end
	for _, nome in ipairs(lista) do
		botao(nome, function()
			aba, sel.alvo, sel.motivo = nome, nil, ""
			corpo.CanvasPosition = Vector2.zero
			desenhar()
		end, aba == nome and COR.farda or COR.painel, aba == nome, menu)
	end
	identidade.Text = player.Name .. "   " .. C.Nome(eu().patente)
	Abas[aba]()
	task.defer(function() corpo.CanvasPosition = rolagem end)
end

---------------------------------------------------------------- abrir / fechar / eventos
local function abrir()
	tablet.Visible = true
	atualizar()
end

fechar.Activated:Connect(function()
	tablet.Visible = false
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum:UnequipTools() end
end)

local function personagem(char)
	tablet.Visible = false
	char.ChildAdded:Connect(function(o)
		if o:IsA("Tool") and o.Name == "Tablet EB" then abrir() end
	end)
	char.ChildRemoved:Connect(function(o)
		if o.Name == "Tablet EB" then tablet.Visible = false end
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
	if tipo ~= "toast" and tablet.Visible and not game:GetService("UserInputService"):GetFocusedTextBox() then
		atualizar()
	end
end)

task.spawn(function()
	while true do
		if tablet.Visible and S then
			local passou = math.floor(os.clock() - recebidoEm)
			for _, c in ipairs(contadores) do
				if c.label.Parent then c.label.Text = tempo(c.seg - passou) end
			end
		end
		task.wait(0.5)
	end
end)

-- LocalScript | Nome: ListaJogadores | Local: StarterPlayer > StarterPlayerScripts
-- Substitui a lista padrão do Roblox (que não permite trocar o nome no disfarce)
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local Teams = game:GetService("Teams")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")

local player = Players.LocalPlayer

task.spawn(function()
	for _ = 1, 20 do
		if pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false) end) then break end
		task.wait(0.5)
	end
end)

local function novo(classe, props, pai)
	local o = Instance.new(classe)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = pai
	return o
end

local gui = novo("ScreenGui", { Name = "ListaEB", ResetOnSpawn = false, DisplayOrder = 5 }, player:WaitForChild("PlayerGui"))
local botao = novo("TextButton", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 4), Size = UDim2.fromOffset(90, 26),
	BackgroundColor3 = Color3.fromRGB(23, 27, 19), Text = "★ Efetivo", Font = Enum.Font.GothamBold,
	TextSize = 12, TextColor3 = Color3.fromRGB(203, 167, 68),
}, gui)
novo("UICorner", {}, botao)

local tela = workspace.CurrentCamera.ViewportSize
local quadro = novo("ScrollingFrame", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 34),
	Size = UDim2.new(0, math.min(440, tela.X - 16), 0.55, 0), BackgroundColor3 = Color3.fromRGB(14, 16, 11),
	BackgroundTransparency = 0.15, BorderSizePixel = 0, ScrollBarThickness = 3,
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = tela.X > 900,
}, gui)
novo("UICorner", {}, quadro)
novo("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, quadro)

local function alternar() quadro.Visible = not quadro.Visible end
botao.Activated:Connect(alternar)
UserInputService.InputBegan:Connect(function(input, usado)
	if not usado and input.KeyCode == Enum.KeyCode.Tab then alternar() end
end)

local COLUNAS = { { 0, 0.26 }, { 0.27, 0.32 }, { 0.6, 0.27 }, { 0.87, 0.13 } }

local function linha(ordem, textos, cor, fonte)
	local f = novo("Frame", { LayoutOrder = ordem, Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1 }, quadro)
	for i, t in ipairs(textos) do
		novo("TextLabel", {
			Position = UDim2.new(COLUNAS[i][1], 6, 0, 0), Size = UDim2.new(#textos == 1 and 1 or COLUNAS[i][2], -6, 1, 0),
			BackgroundTransparency = 1, Text = t, TextColor3 = cor, Font = fonte, TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)
	end
end

local function valor(p, nome)
	local ls = p:FindFirstChild("leaderstats")
	local v = ls and ls:FindFirstChild(nome)
	return v and v.Value or "..."
end

local anterior = ""
local function atualizar()
	local grupos, assinatura = {}, {}
	local lista = Teams:GetTeams()
	table.insert(lista, false) -- quem está sem time
	for _, t in ipairs(lista) do
		local membros = {}
		local doTime = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Team == (t or nil) then table.insert(doTime, p) end
		end
		local nomeTime = t and t.Name or "Sem time"
		for _, p in ipairs(doTime) do
			local dados = { p:GetAttribute("EB_Nome") or p.Name, valor(p, "Patente"), valor(p, "Divisão"), "$" .. valor(p, "Dinheiro") }
			table.insert(membros, dados)
			table.insert(assinatura, nomeTime .. table.concat(dados))
		end
		if #membros > 0 then
			table.insert(grupos, { nome = nomeTime, cor = t and t.TeamColor.Color or Color3.fromRGB(170, 170, 170), membros = membros })
		end
	end
	local nova = table.concat(assinatura)
	if nova == anterior then return end
	anterior = nova

	for _, f in ipairs(quadro:GetChildren()) do
		if f:IsA("Frame") then f:Destroy() end
	end
	local n = 0
	for _, g in ipairs(grupos) do
		n += 1
		linha(n, { g.nome .. "  (" .. #g.membros .. ")" }, g.cor, Enum.Font.GothamBold)
		for _, dados in ipairs(g.membros) do
			n += 1
			linha(n, dados, Color3.fromRGB(232, 229, 213), Enum.Font.Gotham)
		end
	end
end

-- nome do disfarce também no chat
TextChatService.OnIncomingMessage = function(mensagem)
	local origem = mensagem.TextSource
	local p = origem and Players:GetPlayerByUserId(origem.UserId)
	local nome = p and p:GetAttribute("EB_Nome")
	if not nome or nome == p.Name then return nil end
	local props = Instance.new("TextChatMessageProperties")
	props.PrefixText = nome .. ":"
	return props
end

while true do
	if quadro.Visible then atualizar() end
	task.wait(1)
end

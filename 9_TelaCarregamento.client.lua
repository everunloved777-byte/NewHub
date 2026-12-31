-- LocalScript | Nome: TelaCarregamento | Local: ReplicatedFirst
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local OURO, TEXTO = Color3.fromRGB(203, 167, 68), Color3.fromRGB(232, 229, 213)
local OLIVA, FUNDO = Color3.fromRGB(62, 76, 40), Color3.fromRGB(14, 16, 11)

local function novo(classe, props, pai)
	local o = Instance.new(classe)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = pai
	return o
end

local gui = novo("ScreenGui", { Name = "Carregamento", IgnoreGuiInset = true, DisplayOrder = 100, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling },
	player:WaitForChild("PlayerGui"))
local fundo = novo("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = FUNDO, BorderSizePixel = 0 }, gui)
ReplicatedFirst:RemoveDefaultLoadingScreen()

local centro = novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0.85, 0, 0.9, 0), BackgroundTransparency = 1,
}, fundo)
novo("UISizeConstraint", { MaxSize = Vector2.new(520, 520) }, centro)

local function rotulo(t, y, h, cor, fonte)
	return novo("TextLabel", {
		Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, h), BackgroundTransparency = 1,
		Text = t, TextColor3 = cor, Font = fonte, TextScaled = true,
	}, centro)
end
rotulo("★", 0.02, 0.14, OURO, Enum.Font.GothamBold)
rotulo("EXÉRCITO BRASILEIRO", 0.17, 0.09, TEXTO, Enum.Font.Oswald)
local status = rotulo("Carregando o jogo...", 0.29, 0.045, OURO, Enum.Font.Gotham)

local trilho = novo("Frame", { Position = UDim2.fromScale(0.05, 0.37), Size = UDim2.new(0.9, 0, 0, 8), BackgroundColor3 = OLIVA, BorderSizePixel = 0 }, centro)
local barra = novo("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = OURO, BorderSizePixel = 0 }, trilho)
local function progresso(x)
	TweenService:Create(barra, TweenInfo.new(0.2), { Size = UDim2.fromScale(x, 1) }):Play()
end

-- 1) carrega o jogo
if not game:IsLoaded() then game.Loaded:Wait() end
progresso(0.2)

local assets = {}
for _, servico in ipairs({ workspace, ReplicatedStorage, game:GetService("StarterGui") }) do
	for _, o in ipairs(servico:GetDescendants()) do
		if o:IsA("Decal") or o:IsA("Sound") or o:IsA("MeshPart") or o:IsA("SpecialMesh")
			or o:IsA("ImageLabel") or o:IsA("ImageButton") then
			table.insert(assets, o)
		end
	end
end
local inicio = os.clock()
for i = 1, #assets, 20 do
	if os.clock() - inicio > 25 then break end -- não prende o jogador por um asset quebrado
	pcall(function()
		ContentProvider:PreloadAsync({ table.unpack(assets, i, math.min(i + 19, #assets)) })
	end)
	progresso(0.2 + 0.65 * math.min(1, (i + 19) / #assets))
	status.Text = "Carregando itens " .. math.min(i + 19, #assets) .. "/" .. #assets
end

-- 2) espera os dados do jogador
status.Text = "Carregando seus dados..."
local acao = ReplicatedStorage:WaitForChild("EBAcao")
local info
repeat
	local ok, r = pcall(function() return acao:InvokeServer("entrada") end)
	if ok and r and r.pronto then info = r else task.wait(1) end
until info
progresso(1)

local function fechar()
	local t = TweenService:Create(fundo, TweenInfo.new(0.6), { GroupTransparency = 1 })
	t:Play()
	t.Completed:Wait()
	gui:Destroy()
end

local entrando = false
local function entrar(id)
	if entrando then return end
	entrando = true
	status.Text = "Entrando..."
	local ok, r = pcall(function() return acao:InvokeServer("lotacao", { div = id }) end)
	if ok and r and r.ok then
		task.wait(1)
		fechar()
	else
		status.Text = (ok and r and r.msg) or "Falhou. Toque de novo."
		entrando = false
	end
end

-- 3) escolhe onde aparecer (só se tiver divisão)
if #info.opcoes == 1 then
	entrar(info.opcoes[1].id)
	task.wait(3)
	if gui.Parent then fechar() end
	return
end

status.Text = info.patente .. ": onde você quer aparecer?"
local lista = novo("ScrollingFrame", {
	Position = UDim2.fromScale(0, 0.43), Size = UDim2.fromScale(1, 0.57), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 4, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
}, centro)
novo("UIListLayout", { Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center }, lista)
for _, op in ipairs(info.opcoes) do
	local b = novo("TextButton", {
		Size = UDim2.new(0.94, 0, 0, 48), BackgroundColor3 = OLIVA, Font = Enum.Font.GothamBold,
		TextSize = 14, TextColor3 = TEXTO, TextWrapped = true,
		Text = op.nome .. (op.cargo and ("\n" .. op.cargo) or ""),
	}, lista)
	novo("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	novo("UIStroke", { Color = OURO, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	b.Activated:Connect(function() entrar(op.id) end)
end

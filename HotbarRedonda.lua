-- LocalScript: coloque em StarterPlayer > StarterPlayerScripts
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local ARREDONDAMENTO = UDim.new(1, 0) -- círculo; use UDim.new(0, 12) para cantos suaves
local TAMANHO = 60

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- esconde a hotbar padrão
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

local antiga = playerGui:FindFirstChild("HotbarRedonda")
if antiga then antiga:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "HotbarRedonda"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local barra = Instance.new("Frame")
barra.AnchorPoint = Vector2.new(0.5, 1)
barra.Position = UDim2.new(0.5, 0, 1, -12)
barra.Size = UDim2.new(1, 0, 0, TAMANHO)
barra.BackgroundTransparency = 1
barra.Parent = gui

local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 8)
layout.Parent = barra

local ferramentas = {}

local function alternar(tool)
	local char = player.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end

	if tool.Parent == char then
		humanoid:UnequipTools()
	else
		humanoid:EquipTool(tool)
	end
end

local function criarBotao(tool, indice)
	local botao = Instance.new("TextButton")
	botao.Size = UDim2.fromOffset(TAMANHO, TAMANHO)
	botao.LayoutOrder = indice
	botao.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	botao.BackgroundTransparency = 0.2
	botao.Text = ""

	local canto = Instance.new("UICorner")
	canto.CornerRadius = ARREDONDAMENTO
	canto.Parent = botao

	local borda = Instance.new("UIStroke")
	borda.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	borda.Thickness = 3
	borda.Color = Color3.fromRGB(0, 170, 255)
	borda.Enabled = tool.Parent == player.Character
	borda.Parent = botao

	local conteudo
	if tool.TextureId ~= "" then
		conteudo = Instance.new("ImageLabel")
		conteudo.Image = tool.TextureId
	else
		conteudo = Instance.new("TextLabel")
		conteudo.Text = tool.Name
		conteudo.TextColor3 = Color3.new(1, 1, 1)
		conteudo.TextScaled = true
		conteudo.Font = Enum.Font.GothamBold
	end
	conteudo.AnchorPoint = Vector2.new(0.5, 0.5)
	conteudo.Position = UDim2.fromScale(0.5, 0.55)
	conteudo.Size = UDim2.fromScale(0.65, 0.5)
	conteudo.BackgroundTransparency = 1
	conteudo.Parent = botao

	if indice <= 10 then
		local numero = Instance.new("TextLabel")
		numero.Size = UDim2.new(1, 0, 0, 14)
		numero.Position = UDim2.fromOffset(0, 3)
		numero.BackgroundTransparency = 1
		numero.Text = tostring(indice % 10)
		numero.TextColor3 = Color3.new(1, 1, 1)
		numero.TextSize = 12
		numero.Font = Enum.Font.GothamBold
		numero.Parent = botao
	end

	botao.Activated:Connect(function()
		alternar(tool)
	end)
	botao.Parent = barra
end

local function atualizar()
	local mochila = player:FindFirstChildOfClass("Backpack")
	local char = player.Character

	-- remove as que sumiram
	for i = #ferramentas, 1, -1 do
		local pai = ferramentas[i].Parent
		if not pai or (pai ~= mochila and pai ~= char) then
			table.remove(ferramentas, i)
		end
	end

	-- adiciona as novas, mantendo a ordem
	local function adicionar(local_)
		if not local_ then return end
		for _, item in local_:GetChildren() do
			if item:IsA("Tool") and not table.find(ferramentas, item) then
				table.insert(ferramentas, item)
			end
		end
	end
	adicionar(mochila)
	adicionar(char)

	for _, filho in barra:GetChildren() do
		if filho:IsA("TextButton") then filho:Destroy() end
	end
	for i, tool in ferramentas do
		criarBotao(tool, i)
	end
end

local function observar(container)
	container.ChildAdded:Connect(function() task.defer(atualizar) end)
	container.ChildRemoved:Connect(function() task.defer(atualizar) end)
	task.defer(atualizar)
end

player.ChildAdded:Connect(function(filho)
	if filho:IsA("Backpack") then observar(filho) end
end)
player.CharacterAdded:Connect(observar)

local mochila = player:FindFirstChildOfClass("Backpack")
if mochila then observar(mochila) end
if player.Character then observar(player.Character) end

-- teclas 1 a 9 e 0
local teclas = {
	Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five,
	Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight, Enum.KeyCode.Nine, Enum.KeyCode.Zero,
}

local conexao = UserInputService.InputBegan:Connect(function(input, processado)
	if processado then return end
	local indice = table.find(teclas, input.KeyCode)
	if indice and ferramentas[indice] then
		alternar(ferramentas[indice])
	end
end)

gui.Destroying:Connect(function()
	conexao:Disconnect()
end)

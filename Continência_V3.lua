local TweenService = game:GetService("TweenService")
local tool = script.Parent
tool.RequiresHandle = false

local POSE = {
	Right = {148, 35},
	Left = {-55, 45, Vector3.new(0, -0.25, 0.2)},
}

local CABEZA = 15

local info = TweenInfo.new(0.25, Enum.EasingStyle.Sine)
local soldas = {}
local cuello, cuelloOriginal, giroCabeza

local function soltar()
	for solda, junta in pairs(soldas) do
		junta.Enabled = true
		solda:Destroy()
	end
	soldas = {}

	if cuello then
		giroCabeza:Cancel()
		cuello.C0 = cuelloOriginal
		cuello = nil
	end
end

tool.Equipped:Connect(function()
	print("Pose: Saludo")
	soltar()
	local torso = tool.Parent:FindFirstChild("Torso")
	if not torso then
		warn("No se encontró Torso: el avatar tiene que ser R6")
		return
	end

	for lado, datos in pairs(POSE) do
		local nome = lado .. " Shoulder"
		local junta = torso:FindFirstChild(nome)
		if junta then
			local solda = Instance.new("Weld")
			solda.Name = "Pose " .. nome
			solda.Part0 = junta.Part0
			solda.Part1 = junta.Part1
			solda.C0 = junta.C0
			solda.C1 = junta.C1
			solda.Parent = torso
			junta.Enabled = false
			soldas[solda] = junta

			local sinal = -1
			if lado == "Right" then sinal = 1 end
			local giro = CFrame.Angles(math.rad(datos[1]), 0, 0)
				* CFrame.Angles(0, 0, math.rad(-datos[2] * sinal))
			local posicao = junta.C0.Position + (datos[3] or Vector3.zero)
			local alvo = CFrame.new(posicao) * giro * junta.C0.Rotation

			TweenService:Create(solda, info, {C0 = alvo}):Play()
		end
	end

	cuello = torso:FindFirstChild("Neck")
	if cuello then
		cuelloOriginal = cuello.C0
		local alvo = CFrame.new(cuelloOriginal.Position)
			* CFrame.Angles(math.rad(-CABEZA), 0, 0)
			* cuelloOriginal.Rotation
		giroCabeza = TweenService:Create(cuello, info, {C0 = alvo})
		giroCabeza:Play()
	end
end)

tool.Unequipped:Connect(soltar)

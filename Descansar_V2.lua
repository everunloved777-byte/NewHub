local TweenService = game:GetService("TweenService")
local tool = script.Parent
tool.RequiresHandle = false

local POSE = {
	Right = {-48, 52, Vector3.new(0, -0.2, 0.1)},
	Left = {-58, 55, Vector3.new(0, -0.3, 0.35)},
}

local info = TweenInfo.new(0.25, Enum.EasingStyle.Sine)
local soldas = {}

local function soltar()
	for solda, junta in pairs(soldas) do
		junta.Enabled = true
		solda:Destroy()
	end
	soldas = {}
end

tool.Equipped:Connect(function()
	print("Pose: Descanso")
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
end)

tool.Unequipped:Connect(soltar)

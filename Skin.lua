local Players = game:GetService("Players")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "CopiarSkin"
gui.ResetOnSpawn = false
gui.Parent = (gethui and gethui()) or player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(230, 150)
frame.Position = UDim2.new(0.5, -115, 0.15, 0)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.Active = true
frame.Draggable = true

local function criar(classe, y, altura, texto)
	local o = Instance.new(classe, frame)
	o.Size = UDim2.new(1, -20, 0, altura)
	o.Position = UDim2.fromOffset(10, y)
	o.Text = texto
	o.TextSize = 14
	o.TextWrapped = true
	o.TextColor3 = Color3.new(1, 1, 1)
	o.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
	return o
end

local caixa = criar("TextBox", 10, 30, "")
caixa.PlaceholderText = "Nome de usuário"
caixa.ClearTextOnFocus = false
local botao = criar("TextButton", 45, 30, "Copiar skin")
local status = criar("TextLabel", 80, 60, "")

local CLASSES = {"Accessory", "Shirt", "Pants", "ShirtGraphic", "BodyColors", "CharacterMesh"}
local function ehRoupa(o)
	for _, c in ipairs(CLASSES) do
		if o:IsA(c) then return true end
	end
	return false
end

local function acharAttachment(char, nome)
	for _, parte in ipairs(char:GetChildren()) do
		if parte:IsA("BasePart") then
			local a = parte:FindFirstChild(nome)
			if a and a:IsA("Attachment") then return a end
		end
	end
end

local function colocar(char, o)
	local head = char:FindFirstChild("Head")
	if o:IsA("Decal") then
		if not head then return end
		local antiga = head:FindFirstChild("face")
		if antiga then antiga:Destroy() end
		o.Name = "face"
		o.Parent = head
	elseif o:IsA("Accessory") then
		local handle = o:FindFirstChild("Handle")
		if not handle then return end
		for _, j in ipairs(handle:GetChildren()) do
			if j:IsA("Weld") then j:Destroy() end
		end
		handle.CanCollide, handle.Massless, handle.Anchored = false, true, false
		local a0 = handle:FindFirstChildOfClass("Attachment")
		local a1 = a0 and acharAttachment(char, a0.Name)
		local alvo = a1 and a1.Parent or head
		if not alvo then return end
		local weld = Instance.new("Weld")
		weld.Name = "AccessoryWeld"
		weld.Part0, weld.Part1 = handle, alvo
		if a1 then
			weld.C0, weld.C1 = a0.CFrame, a1.CFrame
		end
		o.Parent = char
		weld.Parent = handle
	elseif ehRoupa(o) then
		o.Parent = char
	end
end

local function limpar(char)
	for _, o in ipairs(char:GetChildren()) do
		if ehRoupa(o) then o:Destroy() end
	end
end

local function copiarDoServidor(char, alvo)
	local outro = alvo.Character
	limpar(char)
	for _, o in ipairs(outro:GetChildren()) do
		if ehRoupa(o) then colocar(char, o:Clone()) end
	end
	local h = outro:FindFirstChild("Head")
	local face = h and h:FindFirstChild("face")
	if face then colocar(char, face:Clone()) end
end

local function copiarDeFora(char, nome)
	local id = Players:GetUserIdFromNameAsync(nome)
	local info = Players:GetCharacterAppearanceInfoAsync(id)
	local itens = {}
	for _, asset in ipairs(info.assets) do
		local ok, objs = pcall(function()
			return game:GetObjects("rbxassetid://" .. asset.id)
		end)
		if ok then
			for _, o in ipairs(objs) do table.insert(itens, o) end
		end
	end
	assert(#itens > 0, "Nenhum item carregou")
	limpar(char)
	for _, o in ipairs(itens) do colocar(char, o) end
	pcall(function()
		local c = info.bodyColors
		local bc = Instance.new("BodyColors")
		bc.HeadColor = BrickColor.new(c.headColorId)
		bc.TorsoColor = BrickColor.new(c.torsoColorId)
		bc.LeftArmColor = BrickColor.new(c.leftArmColorId)
		bc.RightArmColor = BrickColor.new(c.rightArmColorId)
		bc.LeftLegColor = BrickColor.new(c.leftLegColorId)
		bc.RightLegColor = BrickColor.new(c.rightLegColorId)
		bc.Parent = char
	end)
end

botao.Activated:Connect(function()
	status.Text = "Copiando..."
	local ok, erro = pcall(function()
		local char = player.Character
		assert(char, "Seu personagem não carregou")
		local nome = caixa.Text:gsub("[%s@]", "")
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character and (p.Name:lower() == nome:lower() or p.DisplayName:lower() == nome:lower()) then
				copiarDoServidor(char, p)
				return
			end
		end
		copiarDeFora(char, nome)
	end)
	status.Text = ok and "Pronto!" or tostring(erro)
end)

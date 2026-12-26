local saida = {}
local function add(t)
	if #saida < 200 then table.insert(saida, t) end
end

local function detalhes(o)
	local t = o.ClassName .. " | " .. o:GetFullName()
	if o:IsA("Animation") then t ..= " | " .. o.AnimationId end
	if o:IsA("Sound") then t ..= " | " .. o.SoundId end
	if o:IsA("ValueBase") then t ..= " | " .. tostring(o.Value) end
	for k, v in pairs(o:GetAttributes()) do
		t ..= " | " .. k .. "=" .. tostring(v)
	end
	return t
end

local function tabela(t, prefixo, nivel)
	for k, v in pairs(t) do
		add(prefixo .. tostring(k) .. " = " .. tostring(v))
		if type(v) == "table" and nivel < 3 then
			tabela(v, prefixo .. "  ", nivel + 1)
		end
	end
end

for _, o in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
	local n = o.Name:lower():gsub("%A", "")
	if n:find("rockin") or n:find("broomofd") then
		add(detalhes(o))
		for _, f in ipairs(o:GetDescendants()) do
			add("  " .. detalhes(f))
		end
		if o:IsA("ModuleScript") then
			local ok, dados = pcall(require, o)
			if ok and type(dados) == "table" then tabela(dados, "  ", 1) end
		end
	end
end

local texto = #saida > 0 and table.concat(saida, "\n") or "Nada encontrado"
print(texto)
pcall(setclipboard, texto)
game:GetService("StarterGui"):SetCore("SendNotification", {
	Title = "Busca pronta",
	Text = #saida .. " linhas copiadas"
})

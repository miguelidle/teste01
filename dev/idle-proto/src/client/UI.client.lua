-- LocalScript: StarterPlayerScripts.UI
-- Versao robusta: so depende de Remotes, GameConfig, CombatMath, Items e Quests.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Remotes = require(ReplicatedStorage:WaitForChild("Remotes"))
local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local CombatMath = require(ReplicatedStorage:WaitForChild("CombatMath"))
local Items = require(ReplicatedStorage:WaitForChild("Items"))
local Quests = require(ReplicatedStorage:WaitForChild("Quests"))

print("[UI] iniciando")

local C = {
	bg = Color3.fromRGB(15, 17, 24),
	panel = Color3.fromRGB(24, 27, 37),
	panel2 = Color3.fromRGB(33, 37, 50),
	panel3 = Color3.fromRGB(46, 52, 69),
	text = Color3.fromRGB(233, 237, 246),
	dim = Color3.fromRGB(146, 155, 174),
	accent = Color3.fromRGB(120, 200, 255),
	good = Color3.fromRGB(120, 220, 150),
	warn = Color3.fromRGB(255, 200, 110),
	bad = Color3.fromRGB(255, 120, 120),
	dark = Color3.fromRGB(18, 20, 27),
}

local function mk(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	inst.Parent = parent
	return inst
end

local function label(parent, size, pos, text, textSize, color)
	local l = mk("TextLabel", {
		Size = size, Position = pos, BackgroundTransparency = 1,
		Text = text or "", TextSize = textSize or 12,
		TextColor3 = color or C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true, Font = Enum.Font.Code,
	}, parent)
	return l
end

local function button(parent, size, pos, text, textSize)
	local b = mk("TextButton", {
		Size = size, Position = pos, BackgroundColor3 = C.panel2,
		Text = text or "", TextColor3 = C.text, TextSize = textSize or 12,
		Font = Enum.Font.Code, AutoButtonColor = true,
		BorderSizePixel = 0, TextWrapped = true,
	}, parent)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
	return b
end

local function clear(frame)
	for _, child in ipairs(frame:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
end

local function contrast(color)
	local lum = 0.2126 * color.R + 0.7152 * color.G + 0.0722 * color.B
	if lum > 0.55 then return C.dark end
	return Color3.fromRGB(250, 252, 255)
end

-- ================= shell =================
local gui = mk("ScreenGui", {
	Name = "IdleProto", ResetOnSpawn = false, IgnoreGuiInset = true,
}, playerGui)

local root = mk("Frame", {
	Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.bg, BorderSizePixel = 0,
}, gui)

local top = mk("Frame", {
	Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = C.panel, BorderSizePixel = 0,
}, root)

local lblStage = label(top, UDim2.new(0, 400, 0, 30), UDim2.new(0, 16, 0, 18), "FASE 1", 24, C.text)
local lblSub = label(top, UDim2.new(0, 420, 0, 14), UDim2.new(0, 18, 0, 48), "", 9, C.accent)

local lblStats = label(top, UDim2.new(0, 320, 0, 14), UDim2.new(1, -340, 0, 10), "", 10, C.dim)
lblStats.TextXAlignment = Enum.TextXAlignment.Right

local lblMode = mk("TextLabel", {
	Position = UDim2.new(1, -118, 0, 24), Size = UDim2.new(0, 104, 0, 22),
	BackgroundColor3 = C.panel2, BorderSizePixel = 0,
	Text = "MANUAL", TextColor3 = C.text, TextSize = 10,
	Font = Enum.Font.Code,
}, top)
mk("UICorner", { CornerRadius = UDim.new(0, 5) }, lblMode)

local nav = mk("Frame", {
	Position = UDim2.new(0, 12, 0, 72), Size = UDim2.new(0, 128, 1, -84),
	BackgroundColor3 = C.panel, BorderSizePixel = 0,
}, root)
mk("UICorner", { CornerRadius = UDim.new(0, 8) }, nav)

local content = mk("Frame", {
	Position = UDim2.new(0, 150, 0, 72), Size = UDim2.new(1, -162, 1, -84),
	BackgroundTransparency = 1,
}, root)

local errBar = mk("Frame", {
	Position = UDim2.new(0, 12, 1, -52), Size = UDim2.new(1, -24, 0, 40),
	BackgroundColor3 = Color3.fromRGB(92, 26, 34), BorderSizePixel = 0,
	Visible = false, ZIndex = 50,
}, root)
mk("UICorner", { CornerRadius = UDim.new(0, 6) }, errBar)
local errText = label(errBar, UDim2.new(1, -16, 1, -8), UDim2.new(0, 8, 0, 4), "", 11,
	Color3.fromRGB(255, 200, 200))
errText.ZIndex = 51

local toast = mk("Frame", {
	Size = UDim2.new(0, 420, 0, 56), Position = UDim2.new(0.5, -210, 0, 70),
	BackgroundColor3 = C.accent, BorderSizePixel = 0, Visible = false, ZIndex = 40,
}, root)
mk("UICorner", { CornerRadius = UDim.new(0, 8) }, toast)
local toastTitle = label(toast, UDim2.new(1, -20, 0, 20), UDim2.new(0, 10, 0, 6), "", 14, C.dark)
local toastSub = label(toast, UDim2.new(1, -20, 0, 24), UDim2.new(0, 10, 0, 26), "", 10, C.dark)
toastTitle.ZIndex = 41
toastSub.ZIndex = 41

local function flash(title, sub, color)
	toast.BackgroundColor3 = color or C.accent
	toastTitle.Text = title or ""
	toastSub.Text = sub or ""
	toast.Visible = true
	task.delay(3, function()
		if toastTitle.Text == (title or "") then toast.Visible = false end
	end)
end

-- ================= estado =================
local snapshot = nil
local currentTab = "COMBATE"
local viewWorld = 1
local refresh
local setTab

local tabFrames = {}
local navButtons = {}

local function inLoadout(id)
	if not snapshot then return false end
	for _, e in ipairs(snapshot.loadout) do
		if e == id then return true end
	end
	return false
end

local function currentLoadout()
	local list = {}
	if snapshot then
		for _, id in ipairs(snapshot.loadout) do table.insert(list, id) end
	end
	return list
end

local function toggle(id)
	if not snapshot then return end
	local list = currentLoadout()
	local limit = snapshot.loadoutLimit or GameConfig.MaxSlots

	for i, existing in ipairs(list) do
		if existing == id then
			table.remove(list, i)
			local ok, err = Remotes.EquipPerks:InvokeServer(list)
			if not ok then flash("Nao deu", tostring(err), C.bad) end
			return
		end
	end

	if #list >= limit then table.remove(list, #list) end
	table.insert(list, id)
	local ok, err = Remotes.EquipPerks:InvokeServer(list)
	if not ok then flash("Nao deu", tostring(err), C.bad) end
end

local function equipBest()
	if not snapshot or snapshot.active then
		flash("Espere", "Nao da para trocar o time agora.", C.warn)
		return
	end

	local limit = snapshot.loadoutLimit or GameConfig.MaxSlots
	local field = GameConfig.Fields[snapshot.field.id]
	local scored = {}

	for id, tier in pairs(snapshot.unlocked or {}) do
		local def = GameConfig.Perks[id]
		if def then
			local t = math.clamp(tier, 1, #def.power)
			local value = def.power[t]
				* (1 + GameConfig.TrainingBonus * ((snapshot.training or {})[id] or 0))
				* (1 + GameConfig.BondBonus * ((snapshot.bond or {})[id] or 0))
				* CombatMath.TypeMultVs(def.type, snapshot.enemyTypes)
				* (1 + CombatMath.FieldBonusFor(snapshot.world, field, def.type))
			table.insert(scored, { id = id, value = value })
		end
	end

	if #scored == 0 then
		flash("Nada para equipar", "Nenhuma criatura liberada.", C.bad)
		return
	end

	table.sort(scored, function(a, b) return a.value > b.value end)

	local list = {}
	for i = 1, math.min(limit, #scored) do
		table.insert(list, scored[i].id)
	end

	local ok, err = Remotes.EquipPerks:InvokeServer(list)
	if ok then
		flash("Melhor time equipado", tostring(#list) .. " criaturas", C.good)
	else
		flash("Nao deu", tostring(err), C.bad)
	end
end

-- ================= abas =================
local TABS = {
	{ id = "COMBATE", text = "Combate" },
	{ id = "MAPA", text = "Mapa" },
	{ id = "TIPOS", text = "Tipos" },
	{ id = "CRIATURAS", text = "Criaturas" },
	{ id = "LOJA", text = "Loja" },
	{ id = "MOCHILA", text = "Mochila" },
	{ id = "MISSOES", text = "Missoes" },
}

for i, def in ipairs(TABS) do
	tabFrames[def.id] = mk("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false,
	}, content)

	local b = button(nav, UDim2.new(1, -16, 0, 34), UDim2.new(0, 8, 0, 8 + (i - 1) * 38),
		def.text, 13)
	b.MouseButton1Click:Connect(function()
		if setTab then setTab(def.id) end
	end)
	navButtons[def.id] = b
end

-- ================= COMBATE =================
local combatTab = tabFrames.COMBATE

local cLeft = mk("Frame", {
	Size = UDim2.new(0.46, -6, 1, 0), BackgroundColor3 = C.panel, BorderSizePixel = 0,
}, combatTab)
mk("UICorner", { CornerRadius = UDim.new(0, 8) }, cLeft)

local cRight = mk("Frame", {
	Position = UDim2.new(0.46, 2, 0, 0), Size = UDim2.new(0.54, -2, 1, 0),
	BackgroundColor3 = C.panel, BorderSizePixel = 0,
}, combatTab)
mk("UICorner", { CornerRadius = UDim.new(0, 8) }, cRight)

local lblCombatStage = label(cLeft, UDim2.new(1, -24, 0, 22), UDim2.new(0, 12, 0, 10), "", 18)
local lblCombatWorld = label(cLeft, UDim2.new(1, -24, 0, 14), UDim2.new(0, 12, 0, 34), "", 10, C.accent)
local lblField = label(cLeft, UDim2.new(1, -24, 0, 44), UDim2.new(0, 12, 0, 54), "", 9, C.dim)

local lblPower = label(cLeft, UDim2.new(1, -24, 0, 16), UDim2.new(0, 12, 0, 106), "", 13, C.accent)
local lblRequired = label(cLeft, UDim2.new(1, -24, 0, 16), UDim2.new(0, 12, 0, 126), "", 13, C.bad)
local lblOdds = label(cLeft, UDim2.new(1, -24, 0, 40), UDim2.new(0, 12, 0, 148), "", 11, C.text)

local btnStart = button(cLeft, UDim2.new(1, -24, 0, 36), UDim2.new(0, 12, 0, 196), "INICIAR FASE", 14)
local btnBest = button(cLeft, UDim2.new(1, -24, 0, 30), UDim2.new(0, 12, 0, 240), "EQUIPAR MELHOR TIME", 11)

local MODES = { "MANUAL", "AUTO", "LOOP" }
local modeButtons = {}
for i, modeName in ipairs(MODES) do
	local b = button(cLeft, UDim2.new(1 / 3, -6, 0, 26),
		UDim2.new((i - 1) / 3, 2, 0, 282), modeName, 9)
	b.MouseButton1Click:Connect(function()
		local ok, err = Remotes.SetMode:InvokeServer(modeName)
		if not ok then flash("Nao deu", tostring(err), C.bad) end
	end)
	modeButtons[modeName] = b
end

local lblLog = label(cLeft, UDim2.new(1, -24, 1, -330), UDim2.new(0, 12, 0, 324), "", 9, C.dim)

local lblTimeTitle = label(cRight, UDim2.new(1, -24, 0, 16), UDim2.new(0, 12, 0, 10), "SEU TIME", 10, C.dim)
local slotBox = mk("Frame", {
	Position = UDim2.new(0, 12, 0, 30), Size = UDim2.new(1, -24, 0, 56), BackgroundTransparency = 1,
}, cRight)

local lblEnemyTitle = label(cRight, UDim2.new(1, -24, 0, 16), UDim2.new(0, 12, 0, 100), "INIMIGO DA FASE", 10, C.dim)
local lblEnemy = label(cRight, UDim2.new(1, -24, 0, 50), UDim2.new(0, 12, 0, 118), "", 15, C.text)
local lblEnemyInfo = label(cRight, UDim2.new(1, -24, 0, 40), UDim2.new(0, 12, 0, 172), "", 9, C.dim)

local lblFendaTitle = label(cRight, UDim2.new(1, -24, 0, 16), UDim2.new(0, 12, 0, 222), "EVENTOS GUARDADOS", 10, C.dim)
local fendaBox = mk("Frame", {
	Position = UDim2.new(0, 12, 0, 240), Size = UDim2.new(1, -24, 0, 90), BackgroundTransparency = 1,
}, cRight)

local btnReset = button(cRight, UDim2.new(0, 130, 0, 24), UDim2.new(1, -142, 1, -34), "reset", 9)
btnReset.TextColor3 = C.bad
btnReset.MouseButton1Click:Connect(function()
	Remotes.DevReset:FireServer()
end)

-- ================= MAPA =================
local mapTab = tabFrames.MAPA

local lblMapTitle = label(mapTab, UDim2.new(1, -8, 0, 20), UDim2.new(0, 4, 0, 0), "MUNDOS", 15)
local lblMapHint = label(mapTab, UDim2.new(1, -8, 0, 14), UDim2.new(0, 4, 0, 22), "", 10, C.dim)

local worldRow = mk("Frame", {
	Position = UDim2.new(0, 4, 0, 42), Size = UDim2.new(1, -8, 0, 46), BackgroundTransparency = 1,
}, mapTab)

local lblWorldInfo = label(mapTab, UDim2.new(1, -8, 0, 90), UDim2.new(0, 4, 0, 96), "", 10, C.text)

local stageBox = mk("Frame", {
	Position = UDim2.new(0, 4, 0, 148), Size = UDim2.new(1, -8, 1, -148), BackgroundTransparency = 1,
}, mapTab)

-- ================= TIPOS =================
local typesTab = tabFrames.TIPOS

label(typesTab, UDim2.new(1, -8, 0, 20), UDim2.new(0, 4, 0, 0), "TIPOS", 15)
label(typesTab, UDim2.new(1, -8, 0, 16), UDim2.new(0, 4, 0, 22),
	"Forte x1.60, fraco x0.65. Passe o mouse para ver as listas.", 10, C.dim)

local typeBox = mk("Frame", {
	Position = UDim2.new(0, 4, 0, 46), Size = UDim2.new(1, -8, 1, -46), BackgroundTransparency = 1,
}, typesTab)

do
	local CW, CH = 0.2, 92
	for index, typeId in ipairs(GameConfig.TypeOrder) do
		local col = (index - 1) % 5
		local row = math.floor((index - 1) / 5)
		local color = CombatMath.TypeColor(typeId)

		local card = mk("Frame", {
			Position = UDim2.new(col * CW, 4, 0, row * (CH + 6) + 4),
			Size = UDim2.new(CW, -8, 0, CH),
			BackgroundColor3 = C.panel, BorderSizePixel = 0,
		}, typeBox)
		mk("UICorner", { CornerRadius = UDim.new(0, 8) }, card)
		mk("Frame", { Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = color, BorderSizePixel = 0 }, card)

		label(card, UDim2.new(1, -10, 0, 18), UDim2.new(0, 6, 0, 8),
			CombatMath.TypeName(typeId), 12, color)

		local beats, loses = {}, {}
		for _, t in ipairs(CombatMath.StrongAgainstList(typeId)) do
			table.insert(beats, CombatMath.TypeName(t))
		end
		for _, t in ipairs(CombatMath.WeakTo(typeId)) do
			table.insert(loses, CombatMath.TypeName(t))
		end

		label(card, UDim2.new(1, -10, 0, 30), UDim2.new(0, 6, 0, 28),
			"vence: " .. (#beats > 0 and table.concat(beats, ", ") or "ninguem"), 8, C.good)
		label(card, UDim2.new(1, -10, 0, 40), UDim2.new(0, 6, 0, 58),
			"teme: " .. (#loses > 0 and table.concat(loses, ", ") or "ninguem"), 8, C.bad)
	end
end

-- ================= CRIATURAS =================
local creaturesTab = tabFrames.CRIATURAS

local lblCreTitle = label(creaturesTab, UDim2.new(1, -8, 0, 20), UDim2.new(0, 4, 0, 0), "CRIATURAS", 15)
local lblCreHint = label(creaturesTab, UDim2.new(1, -8, 0, 14), UDim2.new(0, 4, 0, 22), "", 10, C.dim)

local btnCreBest = button(creaturesTab, UDim2.new(0, 150, 0, 24),
	UDim2.new(1, -154, 0, 22), "MELHOR TIME", 10)
btnCreBest.BackgroundColor3 = C.good
btnCreBest.TextColor3 = C.dark
btnCreBest.MouseButton1Click:Connect(function() equipBest() end)

local creScroll = mk("ScrollingFrame", {
	Position = UDim2.new(0, 4, 0, 52), Size = UDim2.new(1, -8, 1, -52),
	BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 5, ScrollBarImageColor3 = C.accent,
	CanvasSize = UDim2.new(0, 0, 0, 0),
}, creaturesTab)

-- ================= LOJA / MOCHILA / MISSOES =================
local shopTab = tabFrames.LOJA
label(shopTab, UDim2.new(1, -8, 0, 20), UDim2.new(0, 4, 0, 0), "LOJA", 15)
local lblGold = label(shopTab, UDim2.new(1, -8, 0, 14), UDim2.new(0, 4, 0, 22), "", 10, C.dim)
local shopBox = mk("Frame", {
	Position = UDim2.new(0, 4, 0, 44), Size = UDim2.new(1, -8, 1, -44), BackgroundTransparency = 1,
}, shopTab)

local bagTab = tabFrames.MOCHILA
label(bagTab, UDim2.new(1, -8, 0, 20), UDim2.new(0, 4, 0, 0), "MOCHILA", 15)
label(bagTab, UDim2.new(1, -8, 0, 14), UDim2.new(0, 4, 0, 22),
	"Usar prepara o efeito para a proxima batalha.", 10, C.dim)
local bagBox = mk("Frame", {
	Position = UDim2.new(0, 4, 0, 44), Size = UDim2.new(1, -8, 1, -44), BackgroundTransparency = 1,
}, bagTab)

local questTab = tabFrames.MISSOES
label(questTab, UDim2.new(1, -8, 0, 20), UDim2.new(0, 4, 0, 0), "MISSOES E CONQUISTAS", 15)
local questBox = mk("Frame", {
	Position = UDim2.new(0, 4, 0, 42), Size = UDim2.new(1, -8, 1, -42), BackgroundTransparency = 1,
}, questTab)

-- ================= RENDER: COMBATE =================
local function renderCombat()
	if not snapshot then return end

	local bossTag = ""
	if snapshot.isBoss then bossTag = "  ·  CHEFE"
	elseif snapshot.isMini then bossTag = "  ·  MINI" end

	lblCombatStage.Text = "FASE " .. tostring(snapshot.stage) .. bossTag
	lblCombatWorld.Text = snapshot.world.name
	lblField.Text = "campo: " .. snapshot.field.name .. " - " .. snapshot.field.desc

	local total = snapshot.team.total
	local required = snapshot.required

	lblPower.Text = "seu time: " .. math.floor(total)
	lblRequired.Text = "exigido: " .. math.floor(required)

	local preview = snapshot.preview or {}
	local chance = preview.winChance or 1
	local odds = preview.odds or "-"
	local pct = math.floor(chance * 100 + 0.5)

	if total >= required then
		lblOdds.Text = string.format("vitoria provavel %d%% (%s)  ·  folga %d",
			pct, odds, math.floor(total - required))
		lblOdds.TextColor3 = C.good
	else
		lblOdds.Text = string.format("faltam %d  ·  VIRADA %d%% (%s)",
			math.floor(required - total), pct, odds)
		lblOdds.TextColor3 = (pct >= 15) and C.warn or C.bad
	end

	if snapshot.active then
		btnStart.Text = "COMBATENDO..."
	else
		btnStart.Text = (total >= required) and "INICIAR FASE" or "TENTAR MESMO ASSIM"
	end

	for _, modeName in ipairs(MODES) do
		local b = modeButtons[modeName]
		if snapshot.mode == modeName then
			b.BackgroundColor3 = C.accent
			b.TextColor3 = C.dark
		else
			b.BackgroundColor3 = C.panel2
			b.TextColor3 = C.text
		end
	end

	clear(slotBox)
	local limit = snapshot.loadoutLimit or GameConfig.MaxSlots
	for i = 1, limit do
		local id = snapshot.loadout[i]
		local b = button(slotBox, UDim2.new(1 / limit, -4, 1, 0),
			UDim2.new((i - 1) / limit, 2, 0, 0), "", 9)
		if id then
			local def = GameConfig.Perks[id]
			local tier = snapshot.unlocked[id] or 1
			local color = CombatMath.TypeColor(def.type)
			b.BackgroundColor3 = color
			b.TextColor3 = contrast(color)
			b.Text = def.evolve[tier] or def.name
			b.MouseButton1Click:Connect(function() toggle(id) end)
		else
			b.Text = "vazio"
			b.TextColor3 = C.dim
		end
	end

	local enemyColor = CombatMath.TypeColor(snapshot.enemyTypes[1])
	lblEnemy.Text = snapshot.enemyTypeName
	lblEnemy.TextColor3 = enemyColor

	local lines = {}
	for _, d in ipairs(snapshot.team.details or {}) do
		local def = GameConfig.Perks[d.id]
		local tag = (d.bucket == "STRONG" and "FORTE")
			or (d.bucket == "WEAK" and "FRACO") or "neutro"
		table.insert(lines, string.format("%s %d -> %d %s",
			(def and def.name) or d.id, d.power, math.floor(d.value), tag))
	end
	lblEnemyInfo.Text = table.concat(lines, "\n")

	clear(fendaBox)
	if #snapshot.fenda == 0 then
		label(fendaBox, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, 0),
			"nenhum evento guardado", 9, C.dim)
	else
		for i, entry in ipairs(snapshot.fenda) do
			local b = button(fendaBox, UDim2.new(1, 0, 0, 26), UDim2.new(0, 0, 0, (i - 1) * 30),
				string.format("Evento %d - fase %d", i, entry.stageNumber), 9)
			b.BackgroundColor3 = C.warn
			b.TextColor3 = C.dark
			b.MouseButton1Click:Connect(function()
				Remotes.EnterFenda:FireServer(i)
			end)
		end
	end

	if #snapshot.log > 0 then
		local tail = {}
		for i = math.max(1, #snapshot.log - 6), #snapshot.log do
			table.insert(tail, "- " .. snapshot.log[i])
		end
		lblLog.Text = table.concat(tail, "\n")
	else
		lblLog.Text = "o historico comeca quando voce joga"
	end
end

-- ================= RENDER: MAPA =================
local function renderMap()
	if not snapshot then return end
	clear(worldRow)
	clear(stageBox)

	lblMapHint.Text = string.format("liberado: fase %d de %d  ·  modo %s",
		snapshot.maxStage, snapshot.totalStages, snapshot.mode)

	for i, w in ipairs(snapshot.worlds) do
		local unlocked = snapshot.maxStage >= w.firstStage
		local b = button(worldRow, UDim2.new(0, 90, 1, 0), UDim2.new(0, (i - 1) * 94, 0, 0),
			w.id .. " " .. w.short, 9)
		if i == viewWorld then
			b.BackgroundColor3 = C.accent
			b.TextColor3 = C.dark
		elseif not unlocked then
			b.BackgroundColor3 = C.panel
			b.TextColor3 = C.dim
		else
			b.BackgroundColor3 = C.panel2
		end
		if unlocked then
			b.MouseButton1Click:Connect(function()
				viewWorld = i
				renderMap()
			end)
		end
	end

	local world = snapshot.worlds[viewWorld]
	lblWorldInfo.Text = string.format("%s  ·  tipos: %s\nregra: %s\nrecomendado: %s",
		world.name, table.concat(world.typeNames, ", "), world.ruleText,
		table.concat(world.recommendNames, ", "))

	local first = world.firstStage
	local CW, CH = 0.2, 70
	for s = first, first + GameConfig.StagesPerWorld - 1 do
		local info = snapshot.stages[s]
		if info then
			local col = (s - first) % 5
			local row = math.floor((s - first) / 5)
			local color = CombatMath.TypeColor(info.types[1])

			local node = button(stageBox, UDim2.new(CW, -6, 0, CH),
				UDim2.new(col * CW, 3, 0, row * (CH + 6) + 3), "", 9)
			node.TextXAlignment = Enum.TextXAlignment.Left
			if info.beaten then node.BackgroundColor3 = C.panel3 end

			mk("Frame", {
				Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = color, BorderSizePixel = 0,
			}, node)

			local status = info.beaten and "vencida" or (info.unlocked and "liberada" or "bloqueada")
			local tag = info.boss and " CHEFE" or (info.mini and " MINI" or "")

			label(node, UDim2.new(1, -10, 1, -6), UDim2.new(0, 5, 0, 8),
				string.format("F%d %s%s\n%s  exige %d",
					s, CombatMath.TypeName(info.types[1]), tag, status, info.required),
				9, info.unlocked and C.text or C.dim)

			if s == snapshot.stage then
				mk("UIStroke", { Color = C.accent, Thickness = 2 }, node)
			end

			if info.unlocked then
				node.MouseButton1Click:Connect(function()
					local ok = Remotes.SelectStage:InvokeServer(s)
					if ok and setTab then setTab("COMBATE") end
				end)
			end
		end
	end
end

-- ================= RENDER: CRIATURAS =================
local function renderCreatures()
	if not snapshot then return end
	clear(creScroll)

	local owned, total = 0, 0
	for _ in pairs(GameConfig.Perks) do total = total + 1 end
	for _ in pairs(snapshot.unlocked or {}) do owned = owned + 1 end
	lblCreHint.Text = string.format("%d de %d especies  ·  clique em EQUIPAR ou TREINAR",
		owned, total)

	local COLS = 4
	local CW = 0.25
	local CH = 104

	local index = 0
	for _, def in ipairs(GameConfig.Perks) do
		index = index + 1
	end

	local list = {}
	for id, def in pairs(GameConfig.Perks) do
		table.insert(list, def)
	end
	table.sort(list, function(a, b) return a.id < b.id end)

	creScroll.CanvasSize = UDim2.new(0, 0, 0, math.ceil(#list / COLS) * CH + 10)

	for i, def in ipairs(list) do
		local col = (i - 1) % COLS
		local row = math.floor((i - 1) / COLS)

		local tier = snapshot.unlocked[def.id]
		local equipped = inLoadout(def.id)
		local typeColor = CombatMath.TypeColor(def.type)
		local rarity = GameConfig.Rarity[def.rarity] or GameConfig.Rarity.COMUM

		local card = mk("Frame", {
			Position = UDim2.new(col * CW, 4, 0, row * CH + 4),
			Size = UDim2.new(CW, -8, 0, CH - 8),
			BackgroundColor3 = equipped and C.panel3 or C.panel,
			BorderSizePixel = 0,
		}, creScroll)
		mk("UICorner", { CornerRadius = UDim.new(0, 8) }, card)
		mk("Frame", { Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = typeColor,
			BorderSizePixel = 0 }, card)

		local title = "???"
		if tier then title = def.evolve[tier] or def.name end

		label(card, UDim2.new(1, -68, 0, 16), UDim2.new(0, 8, 0, 10), title, 12,
			tier and rarity.color or C.dim)
		label(card, UDim2.new(1, -68, 0, 14), UDim2.new(0, 8, 0, 26),
			CombatMath.TypeName(def.type) .. " - " .. rarity.name, 8, C.dim)

		if tier then
			label(card, UDim2.new(1, -68, 0, 16), UDim2.new(0, 8, 0, 42),
				"forca " .. tostring(CombatMath.CreaturePower(snapshot, def, tier)), 11, C.text)

			local equip = button(card, UDim2.new(0.5, -10, 0, 22), UDim2.new(0, 8, 1, -28),
				equipped and "REMOVER" or "EQUIPAR", 8)
			if equipped then
				equip.BackgroundColor3 = C.accent
				equip.TextColor3 = C.dark
			end
			equip.MouseButton1Click:Connect(function() toggle(def.id) end)

			local train = button(card, UDim2.new(0.5, -10, 0, 22), UDim2.new(0.5, 2, 1, -28),
				"TREINAR", 8)
			train.BackgroundColor3 = C.warn
			train.TextColor3 = C.dark
			train.MouseButton1Click:Connect(function()
				local ok, err = Remotes.Train:InvokeServer(def.id)
				if not ok then flash("Treino falhou", tostring(err), C.bad) end
			end)
		else
			label(card, UDim2.new(1, -16, 0, 40), UDim2.new(0, 8, 0, 44),
				"bloqueada", 9, C.dim)
		end
	end
end

-- ================= RENDER: LOJA =================
local function renderShop()
	if not snapshot then return end
	clear(shopBox)
	lblGold.Text = "seu ouro: " .. math.floor(snapshot.gold)

	for i, id in ipairs(Items.Order) do
		local def = Items.Catalog[id]
		local y = (i - 1) * 84

		local card = mk("Frame", {
			Position = UDim2.new(0, 0, 0, y), Size = UDim2.new(1, 0, 0, 76),
			BackgroundColor3 = C.panel, BorderSizePixel = 0,
		}, shopBox)
		mk("UICorner", { CornerRadius = UDim.new(0, 8) }, card)

		label(card, UDim2.new(1, -160, 0, 18), UDim2.new(0, 12, 0, 8), def.name, 13)
		label(card, UDim2.new(1, -160, 0, 28), UDim2.new(0, 12, 0, 28), def.desc, 9, C.dim)
		label(card, UDim2.new(1, -160, 0, 16), UDim2.new(0, 12, 0, 56),
			string.format("%d ouro  ·  tem %d", def.price,
				(snapshot.items or {})[id] or 0), 9, C.warn)

		local buy = button(card, UDim2.new(0, 130, 0, 30), UDim2.new(1, -142, 0.5, -15),
			"COMPRAR", 11)
		buy.MouseButton1Click:Connect(function()
			local ok, err = Remotes.BuyItem:InvokeServer(id, 1)
			if ok then
				flash("Comprou", def.name, C.good)
			else
				flash("Nao deu", tostring(err), C.bad)
			end
		end)
	end
end

-- ================= RENDER: MOCHILA =================
local function renderBag()
	if not snapshot then return end
	clear(bagBox)

	local any = false
	for i, id in ipairs(Items.Order) do
		local count = (snapshot.items or {})[id] or 0
		if count > 0 then
			any = true
			local def = Items.Catalog[id]
			local card = mk("Frame", {
				Position = UDim2.new(0, 0, 0, (i - 1) * 76), Size = UDim2.new(1, 0, 0, 68),
				BackgroundColor3 = C.panel, BorderSizePixel = 0,
			}, bagBox)
			mk("UICorner", { CornerRadius = UDim.new(0, 8) }, card)

			label(card, UDim2.new(1, -150, 0, 18), UDim2.new(0, 12, 0, 8),
				string.format("%s  x%d", def.name, count), 13)
			label(card, UDim2.new(1, -150, 0, 26), UDim2.new(0, 12, 0, 28), def.desc, 9, C.dim)

			local use = button(card, UDim2.new(0, 120, 0, 30), UDim2.new(1, -132, 0.5, -15),
				"USAR", 11)
			use.MouseButton1Click:Connect(function()
				local ok, err = Remotes.UseItem:InvokeServer(id)
				if ok then
					flash("Preparado", def.name, C.good)
				else
					flash("Nao deu", tostring(err), C.bad)
				end
			end)
		end
	end

	if not any then
		label(bagBox, UDim2.new(1, 0, 0, 30), UDim2.new(0, 0, 0, 0),
			"mochila vazia - compre itens na Loja", 10, C.dim)
	end
end

-- ================= RENDER: MISSOES =================
local function renderQuests()
	if not snapshot then return end
	clear(questBox)

	local progress = (snapshot.quests and snapshot.quests.progress) or {}
	local claimed = (snapshot.quests and snapshot.quests.claimed) or {}

	local y = 0
	for _, q in ipairs(Quests.Daily) do
		local done = progress[q.id] or 0
		local isClaimed = claimed[q.id] == true
		local complete = done >= q.target

		local card = mk("Frame", {
			Position = UDim2.new(0, 0, 0, y), Size = UDim2.new(1, 0, 0, 56),
			BackgroundColor3 = C.panel, BorderSizePixel = 0,
		}, questBox)
		mk("UICorner", { CornerRadius = UDim.new(0, 8) }, card)

		label(card, UDim2.new(1, -150, 0, 18), UDim2.new(0, 12, 0, 8), q.label, 12)
		label(card, UDim2.new(1, -150, 0, 16), UDim2.new(0, 12, 0, 30),
			string.format("%d/%d  ·  %d ouro", done, q.target, q.gold), 9, C.dim)

		local txt = isClaimed and "RESGATADA" or (complete and "RESGATAR" or "em curso")
		local b = button(card, UDim2.new(0, 130, 0, 28), UDim2.new(1, -142, 0.5, -14), txt, 10)
		if complete and not isClaimed then
			b.BackgroundColor3 = C.good
			b.TextColor3 = C.dark
			b.MouseButton1Click:Connect(function()
				local ok, err = Remotes.ClaimQuest:InvokeServer(q.id)
				if not ok then flash("Nao deu", tostring(err), C.bad) end
			end)
		else
			b.TextColor3 = C.dim
		end

		y = y + 62
	end

	y = y + 8
	label(questBox, UDim2.new(1, 0, 0, 16), UDim2.new(0, 0, 0, y), "CONQUISTAS", 11, C.dim)
	y = y + 22

	for _, a in ipairs(snapshot.achievements or {}) do
		local card = mk("Frame", {
			Position = UDim2.new(0, 0, 0, y), Size = UDim2.new(1, 0, 0, 40),
			BackgroundColor3 = C.panel, BorderSizePixel = 0,
		}, questBox)
		mk("UICorner", { CornerRadius = UDim.new(0, 8) }, card)

		label(card, UDim2.new(1, -20, 0, 14), UDim2.new(0, 12, 0, 6),
			a.name .. " - " .. a.desc, 10, a.claimed and C.good or C.text)
		label(card, UDim2.new(1, -20, 0, 14), UDim2.new(0, 12, 0, 22),
			string.format("%d/%d  ·  +%d ouro", a.progress, a.target, a.gold), 9, C.dim)

		y = y + 44
	end
end

-- ================= refresh =================
local RENDERERS = {
	COMBATE = renderCombat,
	MAPA = renderMap,
	CRIATURAS = renderCreatures,
	LOJA = renderShop,
	MOCHILA = renderBag,
	MISSOES = renderQuests,
}

refresh = function()
	if not snapshot then return end

	local owned, total = 0, 0
	for _ in pairs(GameConfig.Perks) do total = total + 1 end
	for _ in pairs(snapshot.unlocked or {}) do owned = owned + 1 end

	local bossTag = ""
	if snapshot.isBoss then bossTag = "  ·  CHEFE"
	elseif snapshot.isMini then bossTag = "  ·  MINI" end

	lblStage.Text = "FASE " .. tostring(snapshot.stage)
	lblSub.Text = snapshot.world.name .. bossTag
	lblStats.Text = string.format("Nv %d  ·  %d ouro  ·  %d/%d",
		snapshot.level, math.floor(snapshot.gold), owned, total)

	lblMode.Text = snapshot.mode
	if snapshot.mode == "AUTO" then
		lblMode.BackgroundColor3 = C.good
		lblMode.TextColor3 = C.dark
	elseif snapshot.mode == "LOOP" then
		lblMode.BackgroundColor3 = C.accent
		lblMode.TextColor3 = C.dark
	else
		lblMode.BackgroundColor3 = C.panel2
		lblMode.TextColor3 = C.text
	end

	local fn = RENDERERS[currentTab]
	if not fn then return end

	local ok, err = pcall(fn)
	if ok then
		errBar.Visible = false
	else
		errBar.Visible = true
		errText.Text = "ERRO em " .. currentTab .. ": " .. tostring(err)
		warn("[UI] " .. tostring(err))
	end
end

setTab = function(id)
	currentTab = id
	for tabId, frame in pairs(tabFrames) do
		frame.Visible = (tabId == id)
	end
	for tabId, btn in pairs(navButtons) do
		if tabId == id then
			btn.BackgroundColor3 = C.accent
			btn.TextColor3 = C.dark
		else
			btn.BackgroundColor3 = C.panel2
			btn.TextColor3 = C.text
		end
	end
	refresh()
end

-- ================= entrada de dados =================
local function onSnapshot(snap)
	snapshot = snap
	refresh()
end

Remotes.Sync.OnClientEvent:Connect(onSnapshot)

btnStart.MouseButton1Click:Connect(function()
	Remotes.StartStage:FireServer(false)
end)

btnBest.MouseButton1Click:Connect(function() equipBest() end)

if setTab then setTab("COMBATE") end

task.spawn(function()
	local ok, snap = pcall(function()
		return Remotes.GetState:InvokeServer()
	end)
	if ok and snap then
		onSnapshot(snap)
		print("[UI] estado recebido")
	else
		warn("[UI] falha ao pedir estado: " .. tostring(snap))
	end
end)

print("[UI] pronto")
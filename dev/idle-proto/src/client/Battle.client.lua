-- LocalScript: StarterPlayerScripts.Battle
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

local Remotes = require(ReplicatedStorage:WaitForChild("Remotes"))
local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local CombatMath = require(ReplicatedStorage:WaitForChild("CombatMath"))

local SpriteFX
do
	local ok, mod = pcall(function()
		return require(script.Parent:WaitForChild("SpriteFX", 5))
	end)
	if ok and type(mod) == "table" then
		SpriteFX = mod
	else
		warn("[Battle] SpriteFX nao encontrado. O palco roda sem desenhos.")
	end
end

local W, H = 660, 270

local C = {
	text = Color3.fromRGB(232, 236, 245),
	dim = Color3.fromRGB(150, 158, 176),
	good = Color3.fromRGB(140, 240, 170),
	bad = Color3.fromRGB(255, 140, 140),
	warn = Color3.fromRGB(255, 210, 140),
}

local function mk(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	inst.Parent = parent
	return inst
end

local gui = mk("ScreenGui", {
	Name = "BattleView",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 10,
}, player:WaitForChild("PlayerGui"))

local arena = mk("Frame", {
	Size = UDim2.fromOffset(W, H),
	Position = UDim2.new(0.5, -W / 2, 1, -(H + 14)),
	BackgroundColor3 = Color3.fromRGB(17, 20, 27),
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 20,
}, gui)
mk("UICorner", { CornerRadius = UDim.new(0, 14) }, arena)
mk("UIStroke", { Color = Color3.fromRGB(52, 60, 80), Thickness = 1 }, arena)

local stripe = mk("Frame", {
	Size = UDim2.new(1, 0, 0, 4),
	BackgroundColor3 = Color3.fromRGB(255, 120, 110),
	BorderSizePixel = 0,
	ZIndex = 21,
}, arena)
mk("UICorner", { CornerRadius = UDim.new(0, 6) }, stripe)

local floorLine = mk("Frame", {
	Position = UDim2.new(0, 22, 1, -42),
	Size = UDim2.new(1, -44, 0, 1),
	BackgroundColor3 = Color3.fromRGB(40, 48, 66),
	BorderSizePixel = 0,
	ZIndex = 21,
}, arena)
mk("UICorner", { CornerRadius = UDim.new(0, 1) }, floorLine)

local lblTitle = mk("TextLabel", {
	Position = UDim2.fromOffset(16, 10),
	Size = UDim2.fromOffset(560, 18),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = Color3.fromRGB(200, 208, 226),
	TextSize = 12,
	Font = Enum.Font.Code,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 24,
}, arena)

local function makeBar(x)
	local bg = mk("Frame", {
		Position = UDim2.fromOffset(x, 72),
		Size = UDim2.fromOffset(232, 12),
		BackgroundColor3 = Color3.fromRGB(38, 43, 58),
		BorderSizePixel = 0,
		ZIndex = 21,
	}, arena)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, bg)
	local fill = mk("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(120, 200, 255),
		BorderSizePixel = 0,
		ZIndex = 22,
	}, bg)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, fill)
	return fill
end

local heroBar = makeBar(26)
local enemyBar = makeBar(W - 258)

local heroName = mk("TextLabel", {
	Position = UDim2.fromOffset(26, 50),
	Size = UDim2.fromOffset(232, 16),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = Color3.fromRGB(120, 200, 255),
	TextSize = 12,
	Font = Enum.Font.Code,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 24,
}, arena)

local enemyName = mk("TextLabel", {
	Position = UDim2.fromOffset(W - 258, 50),
	Size = UDim2.fromOffset(232, 16),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 120, 110),
	TextSize = 12,
	Font = Enum.Font.Code,
	TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 24,
}, arena)

local _vsLabel = mk("TextLabel", {
	Position = UDim2.new(0.5, -30, 0, 64),
	Size = UDim2.fromOffset(60, 20),
	BackgroundTransparency = 1,
	Text = "VS",
	TextColor3 = Color3.fromRGB(105, 115, 138),
	TextSize = 16,
	Font = Enum.Font.Code,
	ZIndex = 24,
}, arena)

local resultCard = mk("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 110),
	Size = UDim2.fromOffset(470, 54),
	BackgroundColor3 = Color3.fromRGB(14, 16, 22),
	BackgroundTransparency = 0.06,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 28,
}, arena)
mk("UICorner", { CornerRadius = UDim.new(0, 10) }, resultCard)
mk("UIStroke", { Color = Color3.fromRGB(60, 70, 92), Thickness = 1 }, resultCard)
local lblResult = mk("TextLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 16,
	Font = Enum.Font.Code,
	ZIndex = 29,
}, resultCard)

local fight = nil

local function popText(text, color, x, y)
	local l = mk("TextLabel", {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(110, 22),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = color,
		TextSize = 17,
		Font = Enum.Font.Code,
		ZIndex = 30,
	}, arena)
	TweenService:Create(l, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = l.Position - UDim2.fromOffset(0, 44),
		TextTransparency = 1,
	}):Play()
	task.delay(0.75, function()
		if l.Parent then l:Destroy() end
	end)
end

local function clearFight()
	if fight then
		if fight.heroSprite then fight.heroSprite:Destroy() end
		if fight.enemySprite then fight.enemySprite:Destroy() end
	end
	fight = nil
end

local function finishFight(expected)
	if not fight or fight ~= expected or fight.done then return end
	fight.done = true

	local win = fight.outcome == "WIN"
	resultCard.Visible = true

	if win then
		if fight.tag == "CRITICO" then
			lblResult.Text = "VITORIA CRITICA"
			lblResult.TextColor3 = C.good
			resultCard.BackgroundColor3 = Color3.fromRGB(26, 62, 44)
		elseif fight.tag == "INIMIGO_ERROU" then
			lblResult.Text = "VITORIA  ·  O INIMIGO ERROU"
			lblResult.TextColor3 = C.warn
			resultCard.BackgroundColor3 = Color3.fromRGB(60, 48, 20)
		else
			lblResult.Text = "VITORIA"
			lblResult.TextColor3 = C.good
			resultCard.BackgroundColor3 = Color3.fromRGB(26, 62, 44)
		end
		if fight.enemySprite then fight.enemySprite:Lose() end
		if fight.heroSprite then fight.heroSprite:Win() end
	else
		if fight.tag == "FALHA_DO_TIME" then
			lblResult.Text = "DERROTA  ·  SEU TIME FALHOU"
		else
			lblResult.Text = string.format("DERROTA  ·  faltaram %d",
				math.floor(math.max(0, fight.required - fight.total)))
		end
		lblResult.TextColor3 = C.bad
		resultCard.BackgroundColor3 = Color3.fromRGB(62, 26, 30)
		if fight.heroSprite then fight.heroSprite:Lose() end
		if fight.enemySprite then fight.enemySprite:Win() end
	end

	local this = fight
	task.delay(2.2, function()
		if fight == this then
			resultCard.Visible = false
			arena.Visible = false
			clearFight()
		end
	end)
end

local function startFight(active, snap)
	local key = string.format("%d_%.1f_%.1f", active.stageNumber or 0,
		active.total or 0, active.required or 0)
	if fight and fight.key == key then return end

	clearFight()

	local heroId, heroDef, heroTier = nil, nil, 1
	local enemyId, enemyDef = nil, nil

	if snap then
		if snap.loadout and snap.loadout[1] then
			heroId = snap.loadout[1]
			heroDef = GameConfig.Perks[heroId]
			heroTier = (snap.unlocked and snap.unlocked[heroId]) or 1
		end
		if snap.pity and snap.pity[1] then
			enemyId = snap.pity[1].id
			enemyDef = GameConfig.Perks[enemyId]
		end
	end

	local enemyType = (active.enemyTypes and active.enemyTypes[1]) or "NORMAL"
	local enemyColor = CombatMath.TypeColor(enemyType)
	local heroColor = (heroDef and CombatMath.TypeColor(heroDef.type))
		or Color3.fromRGB(120, 200, 255)

	stripe.BackgroundColor3 = enemyColor
	heroBar.BackgroundColor3 = heroColor
	enemyBar.BackgroundColor3 = enemyColor
	heroName.TextColor3 = heroColor
	enemyName.TextColor3 = enemyColor

	local heroSprite = nil
	local enemySprite = nil

	if SpriteFX then
		heroSprite = SpriteFX.create(arena, {
			id = heroId, def = heroDef, tier = heroTier,
			color = heroColor, size = 150, zindex = 23,
			position = UDim2.fromOffset(185, H - 42),
		})
		enemySprite = SpriteFX.create(arena, {
			id = enemyId, def = enemyDef, tier = 1,
			color = enemyColor, size = 150, zindex = 23,
			position = UDim2.fromOffset(W - 185, H - 42),
		})
	end

	local prefix = active.fromFenda and "EVENTO GUARDADO" or "FASE"
	lblTitle.Text = string.format("%s %d  ·  inimigo %s", prefix,
		active.stageNumber or 0, CombatMath.EnemyTypeName(active.enemyTypes or {}))

	heroName.Text = string.format("%s  %d", (heroDef and heroDef.name) or "SEU TIME",
		math.floor(active.total or 0))
	enemyName.Text = string.format("%s  %d", (enemyDef and enemyDef.name) or "INIMIGO",
		math.floor(active.required or 0))

	heroBar.Size = UDim2.fromScale(1, 1)
	enemyBar.Size = UDim2.fromScale(1, 1)
	resultCard.Visible = false
	lblResult.Text = ""

	fight = {
		key = key,
		start = os.clock(),
		duration = math.max(1.2, active.remaining or 4),
		outcome = active.outcome or "WIN",
		tag = active.rngTag or "NORMAL",
		total = math.max(1, active.total or 1),
		required = math.max(1, active.required or 1),
		done = false,
		turn = 0,
		lastHit = 0,
		heroSprite = heroSprite,
		enemySprite = enemySprite,
	}

	arena.Visible = true
end

RunService.RenderStepped:Connect(function()
	if not fight then return end

	local now = os.clock()
	local pct = math.clamp((now - fight.start) / fight.duration, 0, 1)
	local win = fight.outcome == "WIN"

	local enemyLeft = win and (1 - pct) or math.max(0.45, 1 - pct * 0.5)
	local heroLeft = win and (1 - pct * 0.12) or (1 - pct * 0.95)

	enemyBar.Size = UDim2.fromScale(math.clamp(enemyLeft, 0, 1), 1)
	heroBar.Size = UDim2.fromScale(math.clamp(heroLeft, 0, 1), 1)

	if not fight.done and now - fight.lastHit > 0.62 then
		fight.lastHit = now
		fight.turn += 1

		if fight.turn % 2 == 1 then
			if fight.heroSprite then
				task.spawn(function() fight.heroSprite:Attack(26) end)
			end
			task.wait(0.09)
			if fight.enemySprite then
				task.spawn(function() fight.enemySprite:Hurt() end)
			end
			popText("-" .. tostring(math.max(4, math.floor(fight.total * 0.06))),
				C.warn, W * 0.68 + math.random(-14, 14), 128)
		else
			if fight.enemySprite then
				task.spawn(function() fight.enemySprite:Attack(-26) end)
			end
			task.wait(0.09)
			if fight.heroSprite then
				task.spawn(function() fight.heroSprite:Hurt() end)
			end
			popText("-" .. tostring(math.max(4, math.floor(fight.required * 0.05))),
				C.bad, W * 0.24 + math.random(-14, 14), 128)
		end
	end

	if pct >= 1 and not fight.done then
		finishFight(fight)
	end
end)

Remotes.Sync.OnClientEvent:Connect(function(snap)
	if snap and snap.active then
		startFight(snap.active, snap)
	elseif fight and not fight.done then
		resultCard.Visible = false
		arena.Visible = false
		clearFight()
	end
end)
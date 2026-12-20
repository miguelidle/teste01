-- Script: ServerScriptService.Emergency
-- Versao autossuficiente: depende so de GameConfig, CombatMath, Items e Quests.
-- Nao usa DataService, EconomyService, Achievements nem Remotes.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local CombatMath = require(ReplicatedStorage:WaitForChild("CombatMath"))
local Items = require(ReplicatedStorage:WaitForChild("Items"))
local Quests = require(ReplicatedStorage:WaitForChild("Quests"))

print("[Emergency] iniciando")

local function ensure(class, name)
	local found = ReplicatedStorage:FindFirstChild(name)
	if found then return found end
	local inst = Instance.new(class)
	inst.Name = name
	inst.Parent = ReplicatedStorage
	return inst
end

local R = {}
R.GetState = ensure("RemoteFunction", "RF_GetState")
R.EquipPerks = ensure("RemoteFunction", "RF_EquipPerks")
R.SelectStage = ensure("RemoteFunction", "RF_SelectStage")
R.SetMode = ensure("RemoteFunction", "RF_SetMode")
R.BuyItem = ensure("RemoteFunction", "RF_BuyItem")
R.UseItem = ensure("RemoteFunction", "RF_UseItem")
R.ClaimQuest = ensure("RemoteFunction", "RF_ClaimQuest")
R.Train = ensure("RemoteFunction", "RF_Train")
R.StartStage = ensure("RemoteEvent", "RE_StartStage")
R.EnterFenda = ensure("RemoteEvent", "RE_EnterFenda")
R.Sync = ensure("RemoteEvent", "RE_Sync")
R.Reset = ensure("RemoteEvent", "RE_DevReset")

print("[Emergency] remotes prontos")

local ACH = {
	{ id = "W1", name = "Primeira vitoria", desc = "Venca 1 fase", kind = "wins", target = 1, gold = 50 },
	{ id = "C1", name = "Primeira captura", desc = "Capture 1 criatura", kind = "captures", target = 1, gold = 80 },
	{ id = "L5", name = "Veterano", desc = "Chegue ao nivel 5", kind = "level", target = 5, gold = 100 },
	{ id = "S5", name = "Colecionador", desc = "Tenha 5 especies", kind = "species", target = 5, gold = 150 },
}

local profiles = {}
local states = {}

local function newProfile()
	local unlocked, loadout = {}, {}
	for _, id in ipairs(GameConfig.StarterCreatures) do
		unlocked[id] = 1
		table.insert(loadout, id)
	end
	return {
		gold = 300, xp = 0, level = 1,
		stage = 1, maxStage = 1, mode = "MANUAL",
		unlocked = unlocked, loadout = loadout,
		training = {}, bond = {}, captured = {}, beaten = {},
		items = {}, boosts = {}, log = {}, fenda = {},
		stats = { wins = 0, losses = 0, captures = 0, boss = 0, trainings = 0 },
		achievements = {},
		quests = { progress = {}, claimed = {} },
	}
end

local function stateOf(player)
	if not states[player.UserId] then
		states[player.UserId] = { active = nil, token = 0, streak = 0 }
	end
	return states[player.UserId]
end

local function pushLog(profile, msg)
	table.insert(profile.log, msg)
	while #profile.log > 8 do table.remove(profile.log, 1) end
end

local function entriesFor(profile, limit)
	local entries = {}
	for i = 1, math.min(#profile.loadout, limit) do
		local id = profile.loadout[i]
		local def = GameConfig.Perks[id]
		if def and profile.unlocked[id] then
			local tier = math.clamp(profile.unlocked[id], 1, #def.power)
			table.insert(entries, {
				id = id, tier = tier, def = def,
				power = CombatMath.CreaturePower(profile, def, tier),
			})
		end
	end
	return entries
end

local function achProgress(profile, a)
	if a.kind == "wins" then return profile.stats.wins end
	if a.kind == "captures" then return profile.stats.captures end
	if a.kind == "level" then return profile.level end
	if a.kind == "species" then
		local n = 0
		for _ in pairs(profile.unlocked) do n += 1 end
		return n
	end
	return 0
end

local function snapshotOf(player)
	local profile = profiles[player.UserId]
	if not profile then return nil end

	local stage = profile.stage
	local worldIndex = CombatMath.WorldIndexForStage(stage)
	local world = GameConfig.Worlds[worldIndex]
	local limit = CombatMath.LoadoutLimit(world)
	local fieldId = CombatMath.FieldForStage(stage)
	local enemyTypes = CombatMath.EnemyTypesForStage(stage)
	local team = CombatMath.EvaluateTeam(entriesFor(profile, limit), enemyTypes,
		fieldId, world, profile.level, {})
	local required = CombatMath.RequiredPower(stage)
	local chance = CombatMath.WinChance(team.total, required)
	local field = GameConfig.Fields[fieldId]
	local state = stateOf(player)

	local worlds = {}
	for i, w in ipairs(GameConfig.Worlds) do
		local tn, rn = {}, {}
		for _, t in ipairs(w.types) do table.insert(tn, CombatMath.TypeName(t)) end
		for _, t in ipairs(w.recommend) do table.insert(rn, CombatMath.TypeName(t)) end
		worlds[i] = {
			index = i, id = w.id, name = w.name, short = w.short,
			types = w.types, typeNames = tn,
			bossType = w.bossType, bossTypeName = CombatMath.TypeName(w.bossType),
			dualBoss = w.dualBoss, rule = w.rule, ruleText = w.ruleText,
			recommend = w.recommend, recommendNames = rn,
			firstStage = CombatMath.FirstStageOfWorld(i),
		}
	end

	local stages = {}
	for s = 1, GameConfig.TotalStages do
		stages[s] = {
			stage = s,
			types = CombatMath.EnemyTypesForStage(s),
			required = CombatMath.RequiredPower(s),
			beaten = profile.beaten[tostring(s)] == true,
			unlocked = s <= profile.maxStage,
			boss = CombatMath.IsBoss(s),
			mini = CombatMath.IsMiniBoss(s),
		}
	end

	local trainingCost = {}
	for id in pairs(profile.unlocked) do
		local lvl = profile.training[id] or 0
		trainingCost[id] = math.floor(GameConfig.TrainingCost * (GameConfig.TrainingGrowth ^ lvl))
	end

	local achievements = {}
	for _, a in ipairs(ACH) do
		table.insert(achievements, {
			id = a.id, name = a.name, desc = a.desc, target = a.target,
			progress = math.min(a.target, achProgress(profile, a)),
			claimed = profile.achievements[a.id] == true,
			gold = a.gold,
		})
	end

	return {
		level = profile.level, xp = profile.xp,
		xpNext = CombatMath.XPRequired(profile.level),
		gold = profile.gold, stage = stage, maxStage = profile.maxStage,
		mode = profile.mode, gameModeName = "HISTORIA", hasInfinite = false,
		totalStages = GameConfig.TotalStages,
		worldIndex = worldIndex, world = worlds[worldIndex],
		worlds = worlds, stages = stages,
		isBoss = CombatMath.IsBoss(stage), isMini = CombatMath.IsMiniBoss(stage),
		field = { id = field.id, name = field.name, desc = field.desc },
		enemyTypes = enemyTypes, enemyTypeName = CombatMath.EnemyTypeName(enemyTypes),
		required = required,
		team = { total = team.total, raw = team.raw, details = team.details },
		preview = {
			winChance = chance, odds = CombatMath.OddsLabel(chance),
			ratio = team.total / math.max(1, required),
		},
		loadoutLimit = limit, pity = {},
		unlocked = profile.unlocked, training = profile.training, bond = profile.bond,
		trainingCost = trainingCost, loadout = profile.loadout,
		captured = profile.captured, log = profile.log,
		items = profile.items, boosts = profile.boosts,
		quests = profile.quests, stats = profile.stats,
		achievements = achievements, fenda = profile.fenda,
		active = state.active and {
			stageNumber = state.active.stage,
			remaining = math.max(0, state.active.endsAt - os.clock()),
			duration = state.active.duration,
			outcome = state.active.result.outcome,
			rngTag = state.active.result.rngTag,
			winChance = state.active.result.winChance,
			required = state.active.result.required,
			total = state.active.result.team.total,
			enemyTypes = state.active.result.enemyTypes,
			fromFenda = false,
		} or nil,
	}
end

local function sync(player)
	local snap = snapshotOf(player)
	if snap then R.Sync:FireClient(player, snap) end
end

local startStage

local function resolve(player, token)
	local state = stateOf(player)
	local active = state.active
	if not active or active.token ~= token then return end

	local profile = profiles[player.UserId]
	if not profile then state.active = nil; return end

	local result = active.result
	local stage = active.stage
	local won = result.outcome == "WIN"
	local key = tostring(stage)

	local base = math.floor(GameConfig.Rewards.goldBase * (GameConfig.Rewards.goldGrowth ^ (stage - 1)))
	local gold = math.floor(base * (won and 1 or GameConfig.Rewards.lossFactor))
	profile.gold += gold
	profile.xp += math.floor(GameConfig.Rewards.xpBase * (GameConfig.Rewards.xpGrowth ^ (stage - 1)))

	while profile.xp >= CombatMath.XPRequired(profile.level) do
		profile.xp -= CombatMath.XPRequired(profile.level)
		profile.level += 1
		pushLog(profile, "Subiu para o nivel " .. profile.level)
	end

	if won then
		profile.stats.wins += 1
		profile.beaten[key] = true
		state.streak = 0

		if profile.mode ~= "LOOP" and stage < GameConfig.TotalStages then
			profile.stage = stage + 1
		end
		profile.maxStage = math.max(profile.maxStage, math.min(GameConfig.TotalStages, stage + 1))

		local wildId = CombatMath.RollWild(result.enemyTypes[1])
		if wildId and math.random() < 0.55 then
			local owned = profile.unlocked[wildId] or 0
			profile.unlocked[wildId] = math.min(3, owned + 1)
			profile.captured[wildId] = (profile.captured[wildId] or 0) + 1
			profile.stats.captures += 1
			pushLog(profile, "Capturou " .. wildId)
		end
	else
		profile.stats.losses += 1
		state.streak += 1
		pushLog(profile, string.format("Derrota na fase %d, tentando de novo", stage))
	end

	if won and result.rngTag == "CRITICO" then
		pushLog(profile, "Vitoria critica na fase " .. stage)
	end

	state.active = nil
	sync(player)

	if profile.mode ~= "MANUAL" then
		local wait = 1.4 + math.min(4, state.streak)
		task.delay(wait, function()
			if player.Parent then startStage(player) end
		end)
	end
end

startStage = function(player)
	local profile = profiles[player.UserId]
	if not profile then return end
	local state = stateOf(player)
	if state.active then return end

	local world = CombatMath.WorldForStage(profile.stage)
	local limit = CombatMath.LoadoutLimit(world)
	local entries = entriesFor(profile, limit)
	if #entries == 0 then
		pushLog(profile, "Nenhuma criatura equipada")
		sync(player)
		return
	end

	local boosts = {}
	for id, n in pairs(profile.boosts) do
		if n > 0 then boosts[id] = n end
	end
	profile.boosts = {}

	local result = CombatMath.Simulate(profile.stage, profile.level, entries, boosts)
	local duration = math.max(1, result.duration)

	state.token += 1
	local token = state.token

	state.active = {
		token = token, stage = profile.stage, result = result,
		duration = duration, endsAt = os.clock() + duration,
	}

	sync(player)

	task.delay(duration, function()
		if player.Parent then resolve(player, token) end
	end)
end

-- ===== remotes =====
R.GetState.OnServerInvoke = function(player)
	return snapshotOf(player)
end

R.EquipPerks.OnServerInvoke = function(player, list)
	local profile = profiles[player.UserId]
	if not profile then return false, "sem perfil" end
	if stateOf(player).active then return false, "batalha em andamento" end

	local clean = {}
	for _, id in ipairs(list or {}) do
		if profile.unlocked[id] and #clean < GameConfig.MaxSlots then
			table.insert(clean, id)
		end
	end
	if #clean == 0 then return false, "time vazio" end

	profile.loadout = clean
	sync(player)
	return true, nil
end

R.SelectStage.OnServerInvoke = function(player, stage)
	local profile = profiles[player.UserId]
	if not profile then return false, "sem perfil" end
	if stateOf(player).active then return false, "batalha em andamento" end

	stage = math.floor(tonumber(stage) or 0)
	if stage < 1 or stage > GameConfig.TotalStages then return false, "fase invalida" end
	if stage > profile.maxStage then return false, "fase bloqueada" end

	profile.stage = stage
	stateOf(player).streak = 0
	sync(player)
	return true, nil
end

R.SetMode.OnServerInvoke = function(player, mode)
	local profile = profiles[player.UserId]
	if not profile then return false, "sem perfil" end
	if mode ~= "MANUAL" and mode ~= "AUTO" and mode ~= "LOOP" then
		return false, "modo invalido"
	end
	profile.mode = mode
	stateOf(player).streak = 0
	sync(player)
	return true, nil
end

R.BuyItem.OnServerInvoke = function(player, itemId, qty)
	local profile = profiles[player.UserId]
	if not profile then return false, "sem perfil" end
	local def = Items.Catalog[itemId]
	if not def then return false, "item invalido" end

	qty = math.clamp(math.floor(tonumber(qty) or 1), 1, 9)
	local total = def.price * qty
	if profile.gold < total then return false, "ouro insuficiente" end

	profile.gold -= total
	profile.items[itemId] = (profile.items[itemId] or 0) + qty
	sync(player)
	return true, nil
end

R.UseItem.OnServerInvoke = function(player, itemId)
	local profile = profiles[player.UserId]
	if not profile then return false, "sem perfil" end
	local have = profile.items[itemId] or 0
	if have < 1 then return false, "voce nao tem esse item" end

	profile.items[itemId] = have - 1
	if profile.items[itemId] <= 0 then profile.items[itemId] = nil end
	profile.boosts[itemId] = math.min(5, (profile.boosts[itemId] or 0) + 1)
	sync(player)
	return true, nil
end

R.Train.OnServerInvoke = function(player, id)
	local profile = profiles[player.UserId]
	if not profile then return false, "sem perfil" end
	local def = GameConfig.Perks[id]
	if not def then return false, "criatura invalida" end
	if not profile.unlocked[id] then return false, "criatura bloqueada" end

	local lvl = profile.training[id] or 0
	if lvl >= GameConfig.TrainingMax then return false, "treino no maximo" end

	local cost = math.floor(GameConfig.TrainingCost * (GameConfig.TrainingGrowth ^ lvl))
	if profile.gold < cost then
		return false, string.format("faltam %d de ouro", cost - math.floor(profile.gold))
	end

	profile.gold -= cost
	profile.training[id] = lvl + 1
	profile.stats.trainings += 1
	sync(player)
	return true, nil
end

R.ClaimQuest.OnServerInvoke = function(player, questId)
	local profile = profiles[player.UserId]
	if not profile then return false, "sem perfil" end

	local quest
	for _, q in ipairs(Quests.Daily) do
		if q.id == questId then quest = q end
	end
	if not quest then return false, "missao invalida" end
	if profile.quests.claimed[questId] then return false, "ja resgatada" end
	if (profile.quests.progress[questId] or 0) < quest.target then return false, "incompleta" end

	profile.quests.claimed[questId] = true
	profile.gold += quest.gold
	sync(player)
	return true, nil
end

R.StartStage.OnServerEvent:Connect(function(player)
	startStage(player)
end)

R.EnterFenda.OnServerEvent:Connect(function() end)

R.Reset.OnServerEvent:Connect(function(player)
	profiles[player.UserId] = newProfile()
	states[player.UserId] = { active = nil, token = 0, streak = 0 }
	sync(player)
end)

local function join(player)
	profiles[player.UserId] = newProfile()
	states[player.UserId] = { active = nil, token = 0, streak = 0 }

	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	local gold = Instance.new("IntValue")
	gold.Name = "Gold"; gold.Value = 0; gold.Parent = folder
	folder.Parent = player

	print("[Emergency] perfil criado para " .. player.Name)
	sync(player)
end

Players.PlayerAdded:Connect(join)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(join, p)
end

print("[Emergency] pronto")
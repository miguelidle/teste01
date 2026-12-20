-- ModuleScript: ReplicatedStorage.CombatMath
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))

local CombatMath = {}

-- ===== TIPOS =====
function CombatMath.TypeName(id)
	local t = GameConfig.Types[id]
	return t and t.name or tostring(id)
end

function CombatMath.TypeColor(id)
	local t = GameConfig.Types[id]
	return t and t.color or Color3.fromRGB(150, 150, 150)
end

function CombatMath.TypeMult(attacker, defender)
	for _, t in ipairs(GameConfig.StrongAgainst[attacker] or {}) do
		if t == defender then return GameConfig.TypeMult.STRONG end
	end
	for _, t in ipairs(GameConfig.StrongAgainst[defender] or {}) do
		if t == attacker then return GameConfig.TypeMult.WEAK end
	end
	return GameConfig.TypeMult.NEUTRAL
end

function CombatMath.TypeMultVs(attacker, defenderTypes)
	local sum, n = 0, 0
	for _, d in ipairs(defenderTypes) do
		sum += CombatMath.TypeMult(attacker, d)
		n += 1
	end
	return sum / math.max(1, n)
end

function CombatMath.BucketOf(mult)
	if mult > 1.05 then return "STRONG" end
	if mult < 0.95 then return "WEAK" end
	return "NEUTRAL"
end

function CombatMath.StrongAgainstList(typeId)
	return GameConfig.StrongAgainst[typeId] or {}
end

function CombatMath.WeakTo(typeId)
	local out = {}
	for _, other in ipairs(GameConfig.TypeOrder) do
		for _, target in ipairs(GameConfig.StrongAgainst[other] or {}) do
			if target == typeId then
				table.insert(out, other)
				break
			end
		end
	end
	return out
end

-- ===== MUNDOS =====
function CombatMath.WorldIndexForStage(stageNumber)
	local w = math.floor((stageNumber - 1) / GameConfig.StagesPerWorld) + 1
	return math.clamp(w, 1, #GameConfig.Worlds)
end

function CombatMath.WorldForStage(stageNumber)
	return GameConfig.Worlds[CombatMath.WorldIndexForStage(stageNumber)]
end

function CombatMath.FirstStageOfWorld(index)
	return (index - 1) * GameConfig.StagesPerWorld + 1
end

function CombatMath.StageInWorld(stageNumber)
	return ((stageNumber - 1) % GameConfig.StagesPerWorld) + 1
end

function CombatMath.IsBoss(stageNumber)
	return CombatMath.StageInWorld(stageNumber) == GameConfig.StagesPerWorld
end

function CombatMath.IsMiniBoss(stageNumber)
	return CombatMath.StageInWorld(stageNumber) == math.floor(GameConfig.StagesPerWorld / 2)
end

function CombatMath.EnemyTypesForStage(stageNumber)
	local world = CombatMath.WorldForStage(stageNumber)
	local pos = CombatMath.StageInWorld(stageNumber)

	if CombatMath.IsBoss(stageNumber) then
		if world.dualBoss then
			return { world.bossType, world.types[1] }
		end
		return { world.bossType }
	end
	if CombatMath.IsMiniBoss(stageNumber) then
		return { world.types[2] }
	end
	return { world.types[((pos - 1) % #world.types) + 1] }
end

function CombatMath.EnemyTypeName(types)
	local names = {}
	for _, t in ipairs(types) do table.insert(names, CombatMath.TypeName(t)) end
	return table.concat(names, " + ")
end

function CombatMath.FieldForStage(stageNumber)
	local cycle = GameConfig.FieldCycle
	return cycle[((stageNumber - 1) % #cycle) + 1]
end

function CombatMath.RequiredPower(stageNumber)
	local world = CombatMath.WorldForStage(stageNumber)
	local mult = 1
	if CombatMath.IsBoss(stageNumber) then
		mult = GameConfig.Power.bossMult
	elseif CombatMath.IsMiniBoss(stageNumber) then
		mult = GameConfig.Power.miniBossMult
	end
	local p = GameConfig.Power.base
		* (GameConfig.Power.growth ^ (stageNumber - 1))
		* (world.powerMult or 1)
		* mult
	return math.floor(p)
end

function CombatMath.XPRequired(level)
	return math.floor(50 * (level ^ 1.35))
end

function CombatMath.LoadoutLimit(world)
	if world and world.rule == "TRIO" then return 3 end
	return GameConfig.MaxSlots
end

function CombatMath.FieldBonusFor(world, field, typeId)
	if not field or not field.bonus then return 0 end
	local base = field.bonus[typeId] or 0
	if world and world.rule == "FIELD_DOUBLE" then base *= 2 end
	return base
end

-- ===== CRIATURAS =====
function CombatMath.CreaturePower(profile, def, tier)
	local base = def.power[tier] or def.power[1]
	local training = (profile and profile.training and profile.training[def.id]) or 0
	local bond = (profile and profile.bond and profile.bond[def.id]) or 0
	return math.floor(base * (1 + GameConfig.TrainingBonus * training) * (1 + GameConfig.BondBonus * bond))
end

function CombatMath.ValidateLoadout(profile, loadoutIds, limit)
	limit = limit or GameConfig.MaxSlots
	if type(loadoutIds) ~= "table" then return nil, "loadout invalido" end

	local entries, seen = {}, {}
	for i = 1, math.min(#loadoutIds, limit) do
		local id = loadoutIds[i]
		if type(id) ~= "string" then return nil, "id invalido no slot " .. i end

		local def = GameConfig.Perks[id]
		if not def then return nil, "criatura desconhecida: " .. id end
		if seen[id] then return nil, "criatura duplicada: " .. id end
		seen[id] = true

		local unlocked = (profile.unlocked and profile.unlocked[id]) or 0
		if unlocked < 1 then return nil, "criatura bloqueada: " .. id end

		local tier = math.clamp(unlocked, 1, #def.power)
		table.insert(entries, {
			id = id, tier = tier, def = def,
			power = CombatMath.CreaturePower(profile, def, tier),
		})
	end

	return entries, nil
end

function CombatMath.EvaluateTeam(entries, enemyTypes, fieldId, world, level, boosts)
	local field = GameConfig.Fields[fieldId]
	local raw, effective = 0, 0
	local details, hasStrong = {}, false

	for _, e in ipairs(entries) do
		local mult = CombatMath.TypeMultVs(e.def.type, enemyTypes)
		local bucket = CombatMath.BucketOf(mult)
		if bucket == "STRONG" then hasStrong = true end

		local fieldBonus = CombatMath.FieldBonusFor(world, field, e.def.type)
		local value = e.power * mult * (1 + fieldBonus)

		raw += e.power
		effective += value

		table.insert(details, {
			id = e.id, type = e.def.type, power = e.power,
			mult = mult, bucket = bucket, fieldBonus = fieldBonus, value = value,
		})
	end

	local levelMult = 1 + GameConfig.LevelPowerBonus * math.max(0, (level or 1) - 1)
	local boostMult = 1 + (((boosts and boosts.TONICO) or 0) * 0.15)

	return {
		raw = raw, effective = effective,
		levelMult = levelMult, boostMult = boostMult,
		total = effective * levelMult * boostMult,
		hasStrong = hasStrong, details = details,
	}
end

-- ===== RNG =====
function CombatMath.WinChance(total, required)
	local ratio = total / math.max(1, required)
	if ratio >= 1 then
		return 1 - GameConfig.RNG.playerFailChance
	end
	local chance = (ratio - GameConfig.RNG.upsetMinRatio) * GameConfig.RNG.upsetSlope
	return math.clamp(chance, GameConfig.RNG.upsetFloor, GameConfig.RNG.upsetCap)
end

function CombatMath.OddsLabel(winChance)
	if winChance >= 0.97 then return "GARANTIDO" end
	if winChance >= 0.70 then return "TRANQUILO" end
	if winChance >= 0.35 then return "ARRISCADO" end
	if winChance >= 0.10 then return "DIFICIL" end
	return "QUASE IMPOSSIVEL"
end

function CombatMath.RollOutcome(total, required)
	local ratio = total / math.max(1, required)
	local winChance = CombatMath.WinChance(total, required)
	local won = math.random() < winChance

	local tag
	if won then
		if ratio >= 1 then
			if math.random() < GameConfig.RNG.critChance then
				tag = "CRITICO"
			else
				tag = "NORMAL"
			end
		else
			if math.random() < GameConfig.RNG.enemyMissWeight then
				tag = "INIMIGO_ERROU"
			else
				tag = "CRITICO"
			end
		end
	else
		if ratio >= 1 then
			tag = "FALHA_DO_TIME"
		else
			tag = "DERROTA"
		end
	end

	return won, tag, winChance, ratio
end

-- ===== SIMULACAO =====
function CombatMath.Simulate(stageNumber, level, entries, boosts)
	local world = CombatMath.WorldForStage(stageNumber)
	local fieldId = CombatMath.FieldForStage(stageNumber)
	local enemyTypes = CombatMath.EnemyTypesForStage(stageNumber)
	local required = CombatMath.RequiredPower(stageNumber)
	local team = CombatMath.EvaluateTeam(entries, enemyTypes, fieldId, world, level, boosts)

	local won, tag, winChance, ratio = CombatMath.RollOutcome(team.total, required)
	local outcome = won and "WIN" or "LOSS"

	local duration
	if won then
		duration = math.clamp(24 / math.max(0.8, ratio), 5, 24)
	else
		duration = 12
	end

	return {
		outcome = outcome, duration = duration, ratio = ratio,
		required = required, winChance = winChance, rngTag = tag,
		enemyTypes = enemyTypes, fieldId = fieldId,
		worldIndex = CombatMath.WorldIndexForStage(stageNumber),
		team = team,
	}
end

-- ===== CAPTURA =====
function CombatMath.RarityOf(id)
	local def = GameConfig.Perks[id]
	return (def and def.rarity) or "COMUM"
end

function CombatMath.RollWild(enemyType)
	local pool = GameConfig.WildPools[enemyType]
	if not pool or #pool == 0 then return nil end
	if #pool == 1 then return pool[1] end

	local total = 0
	for _, id in ipairs(pool) do
		local r = GameConfig.Rarity[CombatMath.RarityOf(id)] or GameConfig.Rarity.COMUM
		total += r.weight
	end

	local roll = math.random() * total
	local acc = 0
	for _, id in ipairs(pool) do
		local r = GameConfig.Rarity[CombatMath.RarityOf(id)] or GameConfig.Rarity.COMUM
		acc += r.weight
		if roll <= acc then return id end
	end
	return pool[#pool]
end

function CombatMath.CaptureChance(stageNumber, ratio, hasStrong, bonus, rarityId)
	local cfg = GameConfig.Capture
	local world = CombatMath.WorldForStage(stageNumber)
	local rarity = GameConfig.Rarity[rarityId] or GameConfig.Rarity.COMUM

	local chance = cfg.baseChance + (bonus or 0)
	if hasStrong then chance += cfg.advantageBonus end
	if ratio >= cfg.overpowerRatio then chance += cfg.overpowerBonus end
	if CombatMath.IsBoss(stageNumber) then chance -= cfg.bossPenalty end
	if world.rule == "CAPTURE_BOOST" then chance += 0.20 end

	return math.clamp(chance * rarity.chanceMult, 0.02, cfg.maxChance)
end

function CombatMath.OfflineGain(ratePerSec, lastLogin, nowServer)
	if type(lastLogin) ~= "number" or lastLogin <= 0 or lastLogin > nowServer then
		return 0
	end
	local delta = math.clamp(nowServer - lastLogin, 0, GameConfig.Offline.CapSeconds)
	return math.max(0, ratePerSec) * delta * GameConfig.Offline.Factor
end

return CombatMath
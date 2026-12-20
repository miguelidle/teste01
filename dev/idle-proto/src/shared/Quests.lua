-- ModuleScript: ReplicatedStorage.Quests
local Quests = {}

Quests.Daily = {
	{ id = "VENCER_5", kind = "win", target = 5,
	  label = "Venca 5 fases", gold = 150, items = { TONICO = 1 } },
	{ id = "CAPTURAR_2", kind = "capture", target = 2,
	  label = "Capture 2 criaturas", gold = 120, items = { ISCA = 2 } },
	{ id = "CHEFE_1", kind = "boss", target = 1,
	  label = "Venca 1 chefe", gold = 250, items = { AMULETO = 1 } },
}

Quests.ById = {}
for _, q in ipairs(Quests.Daily) do
	Quests.ById[q.id] = q
end

function Quests.Today()
	return os.date("!%Y-%m-%d")
end

return Quests
-- ModuleScript: ReplicatedStorage.Achievements
local Achievements = {}

Achievements.List = {
	{ id = "PRIMEIRO_PASSO", name = "Primeiro passo", desc = "Venca 1 fase",
	  kind = "wins", target = 1, gold = 60, item = "ISCA", qty = 1 },
	{ id = "CAPTURADOR", name = "Capturador", desc = "Capture 1 criatura",
	  kind = "captures", target = 1, gold = 80 },
	{ id = "COLECAO_5", name = "Colecionador", desc = "Tenha 5 especies",
	  kind = "species", target = 5, gold = 150, item = "TONICO", qty = 1 },
	{ id = "COLECAO_10", name = "Naturalista", desc = "Tenha 10 especies",
	  kind = "species", target = 10, gold = 300 },
	{ id = "COLECAO_18", name = "Enciclopedia", desc = "Tenha 18 especies",
	  kind = "species", target = 18, gold = 800, item = "TONICO", qty = 3 },
	{ id = "NIVEL_5", name = "Veterano", desc = "Chegue ao nivel 5",
	  kind = "level", target = 5, gold = 120 },
	{ id = "TREINO_1", name = "Treinador", desc = "Treine 1 vez",
	  kind = "trainings", target = 1, gold = 100 },
	{ id = "EVOLUCAO_1", name = "Evolucao", desc = "Faca 1 criatura evoluir",
	  kind = "evolutions", target = 1, gold = 180, item = "ISCA", qty = 2 },
	{ id = "CHEFE_1", name = "Matador de chefe", desc = "Venca 1 chefe",
	  kind = "bosses", target = 1, gold = 200, item = "AMULETO", qty = 1 },
	{ id = "CHEFE_6", name = "Mestre dos mundos", desc = "Venca 6 chefes",
	  kind = "bosses", target = 6, gold = 1000 },
	{ id = "MUNDO_2", name = "Alem da vila", desc = "Alcance o mundo 2",
	  kind = "world", target = 2, gold = 250 },
	{ id = "OURO_1000", name = "Bolso cheio", desc = "Ganhe 1000 de ouro",
	  kind = "goldEarned", target = 1000, gold = 300 },
}

Achievements.ById = {}
for _, a in ipairs(Achievements.List) do
	Achievements.ById[a.id] = a
end

return Achievements
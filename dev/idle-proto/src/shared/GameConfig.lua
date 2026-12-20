-- ModuleScript: ReplicatedStorage.GameConfig
local GameConfig = {}

-- Salvamento real: troque para true SOMENTE depois de publicar o jogo.
GameConfig.USE_DATASTORE = false
GameConfig.ProfileVersion = 3
GameConfig.StagesPerWorld = 10
GameConfig.MaxSlots = 4

GameConfig.GameModeName = "HISTORIA"
GameConfig.HasInfinite = false

-- ===== REGRAS DE FORCA =====
GameConfig.TypeMult = { STRONG = 1.60, WEAK = 0.65, NEUTRAL = 1.00 }
GameConfig.LevelPowerBonus = 0.04
GameConfig.TrainingBonus = 0.12
GameConfig.TrainingMax = 5
GameConfig.TrainingCost = 45
GameConfig.TrainingGrowth = 1.6
GameConfig.BondBonus = 0.02
GameConfig.BondMax = 10

GameConfig.Power = {
	base = 140,
	growth = 1.05,
	bossMult = 1.10,
	miniBossMult = 1.06,
}

-- ===== RNG DRAMATICO =====
GameConfig.RNG = {
	critChance = 0.10,
	critGoldBonus = 0.15,
	playerFailChance = 0.03,
	upsetMinRatio = 0.50,
	upsetSlope = 0.90,
	upsetFloor = 0.01,
	upsetCap = 0.45,
	enemyMissWeight = 0.45,
}

-- ===== TIPOS =====
GameConfig.TypeOrder = {
	"FOGO", "AGUA", "PLANTA", "ELETRICO", "PEDRA", "VOADOR",
	"GELO", "ACO", "NORMAL", "LUTADOR", "FADA", "FANTASMA",
	"SOMBRIO", "PSIQUICO", "TERRA", "VENENOSO", "DRAGAO", "INSETO",
}

GameConfig.Types = {
	FOGO     = { name = "Fogo",     color = Color3.fromRGB(235, 110, 80) },
	AGUA     = { name = "Agua",     color = Color3.fromRGB(80, 150, 235) },
	PLANTA   = { name = "Planta",   color = Color3.fromRGB(95, 185, 110) },
	ELETRICO = { name = "Eletrico", color = Color3.fromRGB(240, 200, 70) },
	PEDRA    = { name = "Pedra",    color = Color3.fromRGB(185, 165, 125) },
	VOADOR   = { name = "Voador",   color = Color3.fromRGB(150, 195, 230) },
	GELO     = { name = "Gelo",     color = Color3.fromRGB(150, 220, 230) },
	ACO      = { name = "Aco",      color = Color3.fromRGB(175, 185, 200) },
	NORMAL   = { name = "Normal",   color = Color3.fromRGB(196, 190, 178) },
	LUTADOR  = { name = "Lutador",  color = Color3.fromRGB(200, 90, 70) },
	FADA     = { name = "Fada",     color = Color3.fromRGB(235, 150, 200) },
	FANTASMA = { name = "Fantasma", color = Color3.fromRGB(140, 115, 190) },
	SOMBRIO  = { name = "Sombrio",  color = Color3.fromRGB(120, 115, 135) },
	PSIQUICO = { name = "Psiquico", color = Color3.fromRGB(225, 110, 160) },
	TERRA    = { name = "Terra",    color = Color3.fromRGB(190, 150, 100) },
	VENENOSO = { name = "Venenoso", color = Color3.fromRGB(165, 105, 190) },
	DRAGAO   = { name = "Dragao",   color = Color3.fromRGB(120, 110, 235) },
	INSETO   = { name = "Inseto",   color = Color3.fromRGB(165, 190, 80) },
}

GameConfig.StrongAgainst = {
	FOGO     = { "ACO", "GELO", "INSETO", "PLANTA" },
	AGUA     = { "FOGO", "TERRA", "PEDRA" },
	PLANTA   = { "AGUA", "PEDRA", "TERRA" },
	ELETRICO = { "AGUA", "VOADOR" },
	PEDRA    = { "FOGO", "GELO", "INSETO", "VOADOR" },
	VOADOR   = { "INSETO", "LUTADOR", "PLANTA" },
	GELO     = { "DRAGAO", "PLANTA", "TERRA", "VOADOR" },
	ACO      = { "FADA", "GELO", "PEDRA" },
	NORMAL   = {},
	LUTADOR  = { "ACO", "GELO", "NORMAL", "PEDRA", "SOMBRIO" },
	FADA     = { "DRAGAO", "LUTADOR", "SOMBRIO" },
	FANTASMA = { "FANTASMA", "PSIQUICO" },
	SOMBRIO  = { "FANTASMA", "PSIQUICO" },
	PSIQUICO = { "LUTADOR", "VENENOSO" },
	TERRA    = { "ACO", "ELETRICO", "FOGO", "PEDRA", "VENENOSO" },
	VENENOSO = { "FADA", "PLANTA" },
	DRAGAO   = { "DRAGAO" },
	INSETO   = { "PLANTA", "PSIQUICO", "SOMBRIO" },
}

-- ===== RARIDADE E PITY =====
GameConfig.RarityOrder = { "COMUM", "RARO", "EPICO", "LENDARIO" }

GameConfig.Rarity = {
	COMUM = { name = "Comum", weight = 100, chanceMult = 1.00, pity = 4,
		gold = 15, dropChance = 0.10, color = Color3.fromRGB(200, 205, 215) },
	RARO = { name = "Raro", weight = 45, chanceMult = 0.70, pity = 8,
		gold = 40, dropChance = 0.25, color = Color3.fromRGB(110, 180, 255) },
	EPICO = { name = "Epico", weight = 18, chanceMult = 0.45, pity = 14,
		gold = 90, dropChance = 0.45, color = Color3.fromRGB(190, 130, 255) },
	LENDARIO = { name = "Lendario", weight = 6, chanceMult = 0.25, pity = 20,
		gold = 220, dropChance = 0.80, color = Color3.fromRGB(255, 190, 90) },
}

-- ===== CAMPOS =====
GameConfig.Fields = {
	ABERTO = { id = "ABERTO", name = "Campo Aberto",
		desc = "Sem efeito. Vale a forca pura do time.", bonus = {} },
	SOLO_SECO = { id = "SOLO_SECO", name = "Solo Seco",
		desc = "Pedra, Terra e Fogo ganham +20% de forca.",
		bonus = { PEDRA = 0.20, TERRA = 0.20, FOGO = 0.20 } },
	COURACA = { id = "COURACA", name = "Couraca",
		desc = "Aco, Lutador e Fogo ganham +20% de forca.",
		bonus = { ACO = 0.20, LUTADOR = 0.20, FOGO = 0.20 } },
	TEMPESTADE = { id = "TEMPESTADE", name = "Tempestade",
		desc = "Eletrico, Voador e Agua ganham +20% de forca.",
		bonus = { ELETRICO = 0.20, VOADOR = 0.20, AGUA = 0.20 } },
}

GameConfig.FieldCycle = { "ABERTO", "SOLO_SECO", "COURACA", "TEMPESTADE" }

-- ===== MUNDOS =====
GameConfig.Worlds = {
	{ id = "M1", name = "Vila Mirabem", short = "VILA",
	  types = { "NORMAL", "PLANTA", "AGUA" }, bossType = "AGUA", dualBoss = false,
	  rule = "NONE", ruleText = "Sem regra especial. Mundo de aprendizado.",
	  recommend = { "FOGO", "ELETRICO", "LUTADOR" },
	  powerMult = 1.00, rewardMult = 1.00 },
	{ id = "M2", name = "Forja Cinzenta", short = "FORJA",
	  types = { "FOGO", "PEDRA", "ACO" }, bossType = "ACO", dualBoss = false,
	  rule = "TITHE", ruleText = "Exigencia +20%, mas a recompensa sobe 40%.",
	  recommend = { "AGUA", "TERRA", "LUTADOR" },
	  powerMult = 1.20, rewardMult = 1.40 },
	{ id = "M3", name = "Bosque Oco", short = "BOSQUE",
	  types = { "INSETO", "VOADOR", "ELETRICO" }, bossType = "INSETO", dualBoss = false,
	  rule = "TRIO", ruleText = "Voce leva apenas 3 criaturas para a batalha.",
	  recommend = { "PEDRA", "TERRA", "GELO" },
	  powerMult = 1.00, rewardMult = 1.15 },
	{ id = "M4", name = "Ermo de Gelo", short = "ERMO",
	  types = { "GELO", "TERRA", "LUTADOR" }, bossType = "GELO", dualBoss = false,
	  rule = "FIELD_DOUBLE", ruleText = "Bonus de campo vale o dobro aqui.",
	  recommend = { "ACO", "PLANTA", "PSIQUICO" },
	  powerMult = 1.00, rewardMult = 1.20 },
	{ id = "M5", name = "Ruinas de Nevoa", short = "RUINAS",
	  types = { "VENENOSO", "PSIQUICO", "FANTASMA" }, bossType = "FANTASMA", dualBoss = false,
	  rule = "CAPTURE_BOOST", ruleText = "Chance de captura +20% em todas as fases.",
	  recommend = { "SOMBRIO", "TERRA", "INSETO" },
	  powerMult = 1.00, rewardMult = 1.25 },
	{ id = "M6", name = "Cume do Dragao", short = "CUME",
	  types = { "SOMBRIO", "FADA", "DRAGAO" }, bossType = "DRAGAO", dualBoss = true,
	  rule = "DUAL_BOSS", ruleText = "O chefe tem dois tipos ao mesmo tempo.",
	  recommend = { "FADA", "GELO", "INSETO" },
	  powerMult = 1.10, rewardMult = 1.60 },
}

GameConfig.TotalStages = #GameConfig.Worlds * GameConfig.StagesPerWorld

-- ===== CRIATURAS =====
GameConfig.Perks = {
	FAGULHO = { id = "FAGULHO", name = "Fagulho", type = "FOGO", rarity = "COMUM",
		evolve = { "Fagulho", "Brasar", "Brasar Supremo" }, role = "DANO",
		power = { 62, 95, 145 }, label = "Bate forte e direto. Nao ajuda em mais nada." },
	CINZEL = { id = "CINZEL", name = "Cinzel", type = "FOGO", rarity = "RARO",
		evolve = { "Cinzel", "Cinzela", "Cinzelar" }, role = "QUEIMA",
		power = { 70, 105, 160 }, label = "Queima devagar. Otimo contra Planta, Gelo e Aco." },

	GOTIN = { id = "GOTIN", name = "Gotin", type = "AGUA", rarity = "COMUM",
		evolve = { "Gotin", "Gotal", "Gotimar" }, role = "EQUILIBRIO",
		power = { 60, 92, 140 }, label = "Equilibrado. Nunca e a pior escolha." },
	MARULHO = { id = "MARULHO", name = "Marulho", type = "AGUA", rarity = "RARO",
		evolve = { "Marulho", "Marulhao", "Maremoto" }, role = "AREA",
		power = { 68, 102, 156 }, label = "Onda larga. Apaga Fogo e desgasta Pedra e Terra." },

	BROTIM = { id = "BROTIM", name = "Brotim", type = "PLANTA", rarity = "COMUM",
		evolve = { "Brotim", "Brotara", "Brotao" }, role = "SUPORTE",
		power = { 48, 72, 108 }, label = "Forca baixa, mas segura o time em fase longa." },
	CIPRESTE = { id = "CIPRESTE", name = "Cipreste", type = "PLANTA", rarity = "RARO",
		evolve = { "Cipreste", "Cipralto", "Cipreano" }, role = "QUEBRA",
		power = { 66, 100, 152 }, label = "Raizes quebram Pedra e seguram Agua." },

	ZAPIM = { id = "ZAPIM", name = "Zapim", type = "ELETRICO", rarity = "COMUM",
		evolve = { "Zapim", "Zapara", "Zapolar" }, role = "CADENCIA",
		power = { 58, 88, 132 }, label = "Faisca veloz. Frita Agua e Voador." },
	TROVOAR = { id = "TROVOAR", name = "Trovoar", type = "ELETRICO", rarity = "EPICO",
		evolve = { "Trovoar", "Trovejante", "Trovorax" }, role = "DANO",
		power = { 78, 116, 172 }, label = "Trem de carga. So Terra segura ele." },

	SEIXIM = { id = "SEIXIM", name = "Seixim", type = "PEDRA", rarity = "COMUM",
		evolve = { "Seixim", "Seixao", "Seixolito" }, role = "TANQUE",
		power = { 52, 80, 120 }, label = "Duro de derrubar. Bom contra Fogo, Gelo e Inseto." },
	PEDROURO = { id = "PEDROURO", name = "Pedrouro", type = "PEDRA", rarity = "RARO",
		evolve = { "Pedrouro", "Pedralta", "Pedrocosmo" }, role = "DANO",
		power = { 72, 108, 164 }, label = "Peso bruto. Apanha de Agua e Planta." },

	BRISEL = { id = "BRISEL", name = "Brisel", type = "VOADOR", rarity = "COMUM",
		evolve = { "Brisel", "Brisante", "Brisgalio" }, role = "CADENCIA",
		power = { 58, 88, 132 }, label = "Leve e rapido. Corta Planta, Inseto e Lutador." },
	VENDAVAL = { id = "VENDAVAL", name = "Vendaval", type = "VOADOR", rarity = "EPICO",
		evolve = { "Vendaval", "Vendavil", "Vendarras" }, role = "DANO",
		power = { 76, 114, 170 }, label = "Rajada forte. Teme Eletrico, Gelo e Pedra." },

	GELEU = { id = "GELEU", name = "Geleu", type = "GELO", rarity = "COMUM",
		evolve = { "Geleu", "Gelezo", "Gelelito" }, role = "CONTROLE",
		power = { 56, 84, 126 }, label = "Congela Planta, Terra e Voador." },
	NEVASCO = { id = "NEVASCO", name = "Nevasco", type = "GELO", rarity = "EPICO",
		evolve = { "Nevasco", "Nevasca", "Nevascor" }, role = "AREA",
		power = { 74, 112, 168 }, label = "Nevasca larga. Fogo e Lutador derretem ele." },

	FERROLHO = { id = "FERROLHO", name = "Ferrolho", type = "ACO", rarity = "COMUM",
		evolve = { "Ferrolho", "Ferrolhao", "Ferrolitro" }, role = "TANQUE",
		power = { 54, 82, 124 }, label = "Blindado. Corta Fada, Gelo e Pedra." },
	LAMINO = { id = "LAMINO", name = "Lamino", type = "ACO", rarity = "RARO",
		evolve = { "Lamino", "Laminor", "Laminax" }, role = "DANO",
		power = { 70, 106, 162 }, label = "Lamina afiada. Fogo e Lutador entortam ele." },

	BICHANO = { id = "BICHANO", name = "Bichano", type = "NORMAL", rarity = "COMUM",
		evolve = { "Bichano", "Bichanao", "Bichanaz" }, role = "CORINGA",
		power = { 58, 88, 134 }, label = "Sem vantagem, mas quase sem fraqueza." },

	BRIGAO = { id = "BRIGAO", name = "Brigao", type = "LUTADOR", rarity = "RARO",
		evolve = { "Brigao", "Brigalhao", "Brigantao" }, role = "DANO",
		power = { 72, 108, 164 }, label = "Cinco tipos caem na mao dele." },

	LUMIM = { id = "LUMIM", name = "Lumim", type = "FADA", rarity = "EPICO",
		evolve = { "Lumim", "Lumiar", "Luminar" }, role = "MISTICO",
		power = { 76, 114, 170 }, label = "Derruba Dragao, Lutador e Sombrio." },

	VISAGEM = { id = "VISAGEM", name = "Visagem", type = "FANTASMA", rarity = "EPICO",
		evolve = { "Visagem", "Visagante", "Visagor" }, role = "ASSOMBRO",
		power = { 74, 112, 168 }, label = "Passa por Psiquico e Fantasma. Teme Sombrio." },

	ESCURIM = { id = "ESCURIM", name = "Escurim", type = "SOMBRIO", rarity = "EPICO",
		evolve = { "Escurim", "Escural", "Escuridao" }, role = "EMBOSCADA",
		power = { 74, 112, 168 }, label = "Caca Fantasma e Psiquico. Fada caca ele." },

	VIGIA = { id = "VIGIA", name = "Vigia", type = "PSIQUICO", rarity = "RARO",
		evolve = { "Vigia", "Vidente", "Clarividente" }, role = "MENTE",
		power = { 68, 104, 158 }, label = "Dobra Lutador e Venenoso." },

	TATUZIM = { id = "TATUZIM", name = "Tatuzim", type = "TERRA", rarity = "COMUM",
		evolve = { "Tatuzim", "Tatuzao", "Tatuzorro" }, role = "ESCAVADOR",
		power = { 60, 90, 138 }, label = "O unico que segura Eletrico de verdade." },

	VENIM = { id = "VENIM", name = "Venim", type = "VENENOSO", rarity = "COMUM",
		evolve = { "Venim", "Venonho", "Peconhento" }, role = "TOXICO",
		power = { 58, 88, 132 }, label = "Envenena Fada e Planta." },

	DRAQUIM = { id = "DRAQUIM", name = "Draquim", type = "DRAGAO", rarity = "LENDARIO",
		evolve = { "Draquim", "Draconte", "Dracorei" }, role = "LENDARIO",
		power = { 96, 140, 210 }, label = "Maior forca do jogo. So Dragao, Gelo e Fada encostam." },

	BESOURIM = { id = "BESOURIM", name = "Besourim", type = "INSETO", rarity = "COMUM",
		evolve = { "Besourim", "Besourao", "Besourastro" }, role = "ENXAME",
		power = { 56, 86, 128 }, label = "Roi Planta, Psiquico e Sombrio." },
}

GameConfig.StarterCreatures = { "GOTIN", "CINZEL", "BROTIM", "SEIXIM" }

GameConfig.UnlockOrder = {
	"BRISEL", "ZAPIM", "GELEU", "BICHANO", "BRIGAO", "LUMIM",
	"VISAGEM", "ESCURIM", "VIGIA", "TATUZIM", "VENIM", "DRAQUIM",
	"BESOURIM", "PEDROURO", "TROVOAR", "MARULHO", "CIPRESTE",
	"FERROLHO", "NEVASCO", "FAGULHO", "VENDAVAL", "LAMINO",
}

GameConfig.WildPools = {
	FOGO     = { "FAGULHO", "CINZEL" },
	AGUA     = { "GOTIN", "MARULHO" },
	PLANTA   = { "BROTIM", "CIPRESTE" },
	ELETRICO = { "ZAPIM", "TROVOAR" },
	PEDRA    = { "SEIXIM", "PEDROURO" },
	VOADOR   = { "BRISEL", "VENDAVAL" },
	GELO     = { "GELEU", "NEVASCO" },
	ACO      = { "FERROLHO", "LAMINO" },
	NORMAL   = { "BICHANO" },
	LUTADOR  = { "BRIGAO" },
	FADA     = { "LUMIM" },
	FANTASMA = { "VISAGEM" },
	SOMBRIO  = { "ESCURIM" },
	PSIQUICO = { "VIGIA" },
	TERRA    = { "TATUZIM" },
	VENENOSO = { "VENIM" },
	DRAGAO   = { "DRAQUIM" },
	INSETO   = { "BESOURIM" },
}

GameConfig.Capture = {
	baseChance = 0.30,
	advantageBonus = 0.35,
	overpowerBonus = 0.15,
	overpowerRatio = 1.5,
	bossPenalty = 0.30,
	maxChance = 0.95,
}

GameConfig.Rewards = {
	goldBase = 20, goldGrowth = 1.08,
	xpBase = 16,   xpGrowth = 1.10,
	lossFactor = 0.25,
	replayGold = 0.60,
	replayXp = 0.40,
	fendaChance = 0.12,
	fendaBossChance = 0.50,
	fendaMax = 3,
	fendaRewardMult = 1.5,
}

GameConfig.Offline = { CapSeconds = 8 * 3600, Factor = 0.50 }

return GameConfig
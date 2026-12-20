-- ModuleScript: ReplicatedStorage.Items
local Items = {}

Items.Order = { "TONICO", "ISCA", "AMULETO" }

Items.Catalog = {
	TONICO = { id = "TONICO", name = "Tonico de Forca", kind = "BOOST",
		price = 90, stack = 9, desc = "+15% de forca do time na proxima batalha." },
	ISCA = { id = "ISCA", name = "Isca Doce", kind = "BOOST",
		price = 60, stack = 9, desc = "+25% de chance de captura na proxima batalha." },
	AMULETO = { id = "AMULETO", name = "Amuleto Dourado", kind = "BOOST",
		price = 120, stack = 9, desc = "+20% de ouro na proxima batalha." },
}

Items.DropPool = { "ISCA", "TONICO", "AMULETO" }

return Items
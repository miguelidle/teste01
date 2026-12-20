-- ModuleScript: ReplicatedStorage.SpriteConfig
local SpriteConfig = {}

-- COLE OS IDS AQUI. Uma linha por especie:
--   ESPECIE  id_forma1  id_forma2  id_forma3
-- 0 = sem arte (usa o substituto colorido)
-- Com apenas o primeiro numero, as tres formas usam o mesmo desenho.

SpriteConfig.Paste = [[
GOTIN 126034516965689 97844493849313 84873398373490
CINZEL 83279522470520 112953020716600 125766213666014
MARULHO 77526410334391 97946864207940 123571484196028
BROTIM 126137662116743 125602640824638 0
CIPRESTE 83915860533814 110954664137343 105708441815139
FAGULHO 109107617481439 93755396831325 0
ZAPIM 126640964629260 0 0
TROVOAR 0 0 0
SEIXIM 98134736513867 0 0
PEDROURO 106597191875004 135610329269431 84269732405775
BRISEL 80499920752738 0 0
VENDAVAL 0 0 0
GELEU 116943209389857 112153670350779 131017591003529
NEVASCO 0 0 0
FERROLHO 109107617481439 109971729704157 99253730267036
LAMINO 123503902427521 83254074776485 94258275202225
BICHANO 83302733416653 0 0
BRIGAO 121673989827444d 0 0
LUMIM 91970075512041 0 0
VISAGEM 135267740895421 0 0
ESCURIM 132735660277156 0 0
VIGIA 92880480426060 0 0
TATUZIM 84439329843875 0 0
VENIM 128250478053274 0 0
DRAQUIM 0 0 0
BESOURIM 0 0 0
]]

SpriteConfig.Forms = {}

local function toImage(token)
	local digits = tostring(token or ""):gsub("[^%d]", "")
	if digits == "" then return nil end
	local number = tonumber(digits)
	if not number or number <= 0 then return nil end
	return "rbxassetid://" .. digits
end

for line in string.gmatch(SpriteConfig.Paste, "[^\r\n]+") do
	local tokens = {}
	for word in string.gmatch(line, "%S+") do
		table.insert(tokens, word)
	end
	if #tokens > 0 then
		local id = string.upper(tokens[1])
		local forms = {}
		for i = 2, 4 do
			forms[i - 1] = toImage(tokens[i])
		end
		SpriteConfig.Forms[id] = forms
	end
end

--- Imagem da forma pedida. Se faltar, usa a anterior. Se nada tiver, devolve nil.
function SpriteConfig.ImageFor(speciesId, tier)
	if type(speciesId) ~= "string" then return nil end
	local forms = SpriteConfig.Forms[speciesId]
	if not forms then return nil end

	local want = math.clamp(math.floor(tonumber(tier) or 1), 1, 3)
	for i = want, 1, -1 do
		if forms[i] then return forms[i] end
	end
	return nil
end

function SpriteConfig.HasArt(speciesId, tier)
	return SpriteConfig.ImageFor(speciesId, tier) ~= nil
end

return SpriteConfig
-- Woordenbank. Elk woord kent zijn eigen vormen, zodat "de" en "het" altijd kloppen.
-- { id, kaal, onbepaald, bepaald }
Words = {}

Words.cats = { "dier", "ding", "eten", "plek", "geluid" }

local bank = {
	dier = {
		{ "inktvis", "inktvis", "een inktvis", "de inktvis" },
		{ "eend", "eend", "een eend", "de eend" },
		{ "flamingo", "flamingo", "een flamingo", "de flamingo" },
		{ "luiaard", "luiaard", "een luiaard", "de luiaard" },
		{ "trex", "T-rex", "een T-rex", "de T-rex" },
		{ "slak", "slak", "een slak", "de slak" },
		{ "pinguin", "pinguïn", "een pinguïn", "de pinguïn" },
		{ "olifant", "olifant", "een olifant", "de olifant" },
		{ "eenhoorn", "eenhoorn", "een eenhoorn", "de eenhoorn" },
		{ "egel", "egel", "een egel", "de egel" },
		{ "kikker", "kikker", "een kikker", "de kikker" },
		{ "krab", "krab", "een krab", "de krab" },
		{ "kip", "kip", "een kip", "de kip" },
		{ "lama", "lama", "een lama", "de lama" },
	},
	ding = {
		{ "stofzuiger", "stofzuiger", "een stofzuiger", "de stofzuiger" },
		{ "ontstopper", "ontstopper", "een ontstopper", "de ontstopper" },
		{ "onderbroek", "onderbroek", "een onderbroek", "de onderbroek" },
		{ "badkuip", "badkuip", "een badkuip", "de badkuip" },
		{ "trompet", "trompet", "een trompet", "de trompet" },
		{ "toverstaf", "toverstaf", "een toverstaf", "de toverstaf" },
		{ "ladder", "ladder", "een ladder", "de ladder" },
		{ "paraplu", "paraplu", "een paraplu", "de paraplu" },
		{ "sokken", "stinksok", "een stinksok", "de stinksok" },
		{ "knuffelbeer", "knuffelbeer", "een knuffelbeer", "de knuffelbeer" },
		{ "bezem", "bezem", "een bezem", "de bezem" },
		{ "wcrol", "wc-rol", "een wc-rol", "de wc-rol" },
		{ "magneet", "magneet", "een magneet", "de magneet" },
		{ "hoed", "hoge hoed", "een hoge hoed", "de hoge hoed" },
		{ "tandenborstel", "tandenborstel", "een tandenborstel", "de tandenborstel" },
	},
	eten = {
		{ "pizza", "pizza", "een pizza", "de pizza" },
		{ "pannenkoeken", "pannenkoeken", "een stapel pannenkoeken", "de stapel pannenkoeken" },
		{ "spaghetti", "spaghetti", "een bord spaghetti", "de spaghetti" },
		{ "taart", "taart", "een taart", "de taart" },
		{ "ijsje", "ijsje", "een ijsje", "het ijsje" },
		{ "broccoli", "broccoli", "een stronk broccoli", "de broccoli" },
		{ "kaas", "kaas", "een blok kaas", "de kaas" },
		{ "donut", "donut", "een donut", "de donut" },
		{ "banaan", "banaan", "een banaan", "de banaan" },
		{ "popcorn", "popcorn", "een bak popcorn", "de popcorn" },
		{ "aardappel", "aardappel", "een aardappel", "de aardappel" },
		{ "wafel", "wafel", "een wafel", "de wafel" },
		{ "augurk", "augurk", "een augurk", "de augurk" },
		{ "lolly", "lolly", "een lolly", "de lolly" },
	},
	plek = {
		{ "maan", "maan", "een maan", "de maan" },
		{ "wc", "wc", "een wc", "de wc" },
		{ "vulkaan", "vulkaan", "een vulkaan", "de vulkaan" },
		{ "vuurtoren", "vuurtoren", "een vuurtoren", "de vuurtoren" },
		{ "tent", "tent", "een tent", "de tent" },
		{ "eiland", "eiland", "een eiland", "het eiland" },
		{ "school", "school", "een school", "de school" },
		{ "circus", "circus", "een circus", "het circus" },
		{ "glijbaan", "glijbaan", "een glijbaan", "de glijbaan" },
		{ "lift", "lift", "een lift", "de lift" },
		{ "kermis", "reuzenrad", "een reuzenrad", "het reuzenrad" },
		{ "bus", "bus", "een bus", "de bus" },
	},
	geluid = {
		{ "prrrt", "PRRRT", "een PRRRT", "de PRRRT" },
		{ "boing", "BOING", "een BOING", "de BOING" },
		{ "toet", "TOEOEOET", "een TOEOEOET", "de TOEOEOET" },
		{ "kukeleku", "KUKELEKU", "een KUKELEKU", "de KUKELEKU" },
		{ "boem", "BOEM", "een BOEM", "de BOEM" },
		{ "tring", "TRRRING", "een TRRRING", "de TRRRING" },
		{ "hatsjoe", "HATSJOE", "een HATSJOE", "de HATSJOE" },
		{ "boeh", "BOEH", "een BOEH", "de BOEH" },
		{ "miauw", "MIAUW", "een MIAUW", "de MIAUW" },
		{ "plons", "PLONS", "een PLONS", "de PLONS" },
		{ "zoem", "ZZZZOEM", "een ZZZZOEM", "de ZZZZOEM" },
	},
}

Words.all, Words.byId, Words.byCat = {}, {}, {}
for _, cat in ipairs(Words.cats) do
	Words.byCat[cat] = {}
	for _, r in ipairs(bank[cat]) do
		local w = { id = r[1], w = r[2], een = r[3], de = r[4], cat = cat, icon = r[1] }
		if cat == "geluid" then w.sound = w.id end
		Words.all[#Words.all + 1] = w
		Words.byId[w.id] = w
		table.insert(Words.byCat[cat], w)
	end
end

-- Eigen opname met de microfoon.
function Words.own(file)
	return { id = "eigen", w = "jouw geluid", een = "jouw geluid", de = "jouw geluid", cat = "geluid", icon = "microfoon", sound = "eigen", file = file }
end

-- ---------------------------------------------------------------- getypte woorden

local function set(s)
	local t = {}
	for w in s:gmatch("%S+") do t[w] = true end
	return t
end

-- Veelgebruikte het-woorden uit kindermonden; de rest gokken we op "de" (klopt meestal).
local HET = set [[huis paard schaap varken konijn kasteel schip boek bed raam dak bos strand water vuur ijs
	brood ei fruit snoep zwembad ziekenhuis museum park speelgoed spook monster skelet zwaard schild goud zand
	gras hooi hout dier insect vliegtuig ruimteschip station plein dorp land hotel restaurant kussen laken
	glas bord mes blik touw net oor oog been hoofd haar gezicht hart kind meisje licht podium stadion feest
	cadeau potlood krijt papier toilet riool moeras oerwoud heelal universum internet gebouw kantoor]]

-- Eindigt op een meervouds-uitgang maar is enkelvoud.
local ENKEL = set [[varken kussen laken deken toren wagen haven oven keuken examen teken wapen regen molen kuiken
	veulen lichaam wonen garen ijzeren gordijnen hersens circus bus moeras gras jas das vos bos]]

local function looksPlural(w)
	if ENKEL[w] then return false end
	for e in pairs(ENKEL) do
		if #e > 4 and #w > #e and w:sub(-#e) == e then return false end -- vuurtoren, kinderwagen
	end
	return w:match("[eo][rlnm]s$") ~= nil or w:match("[ij]es$") ~= nil or w:match("%a%a%aen$") ~= nil
end

-- Maakt van een getypt woord een volwaardig verhaalwoord.
function Words.fromTyped(text, expected)
	local t = text:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", ""):lower()
	for _, art in ipairs { "een ", "de ", "het " } do
		if t:sub(1, #art) == art and #t > #art then t = t:sub(#art + 1) end
	end
	for _, w in ipairs(Words.all) do
		if w.w:lower() == t or w.id == t then return w end
	end
	local w = { id = "typ:" .. t, w = t, cat = expected, typed = true }
	local last = t:match("(%S+)$") or t
	if expected == "geluid" then
		w.w = t:upper()
		w.een, w.de = "een " .. w.w, "de " .. w.w
	elseif t == "kaka" or t == "poep" then
		w.een, w.de = "een hoop " .. t, "de " .. t
	elseif looksPlural(last) then
		-- "een emmer spijkers" blijft enkelvoud, dus elke zin blijft kloppen
		w.een, w.de = "een emmer " .. t, "de emmer " .. t
	else
		local het = HET[last] or last:match("%a[^aeiou%s]je$")
		w.een, w.de = "een " .. t, (het and "het " or "de ") .. t
	end
	return w
end

-- Rol met keuzes: zes die passen, twee verdwaalde. Juist die twee geven de beste verhalen.
function Words.reel(cat, used, rnd)
	rnd = rnd or math.random
	local function draw(pool, n, out)
		local p = {}
		for _, w in ipairs(pool) do if not used[w.id] then p[#p + 1] = w end end
		for _ = 1, math.min(n, #p) do out[#out + 1] = table.remove(p, rnd(#p)) end
	end
	local out, others = {}, {}
	draw(Words.byCat[cat], 6, out)
	for _, w in ipairs(Words.all) do
		if w.cat ~= cat and w.cat ~= "geluid" then others[#others + 1] = w end
	end
	draw(others, 2, out)
	for i = #out, 2, -1 do
		local j = rnd(i)
		out[i], out[j] = out[j], out[i]
	end
	return out
end

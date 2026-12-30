-- lua5.4 tests/compare_builtin.lua > relay/vergelijk-ingebouwd.json
-- Ingebouwde helft van de vergelijking met de AI-verteller. Opnieuw draaien als tales.lua verandert.
for _, f in ipairs { "words", "tales", "story" } do dofile("Source/" .. f .. ".lua") end
math.randomseed(11)
-- thema, vorm, en per categorie het woord dat het kind geeft. Soms past het niet, net als bij echte kinderen.
local rondes = {
	{ 1, 1, "stofzuiger", "de wc", "prrrt", "spijkers", "taart" },
	{ 2, 2, "olifant", "school", "boem", "sokken", "kaka" },
	{ 3, 3, "oma", "vulkaan", "hatsjoe", "onderbroek", "pannenkoeken" },
	{ 4, 4, "kip", "zwembad", "miauw", "ladder", "spaghetti" },
	{ 1, 2, "dinosaurus", "maan", "boing", "fiets", "ijsje" },
	{ 2, 3, "tandenborstel", "kelder", "toet", "magneet", "broccoli" },
	{ 3, 4, "haai", "supermarkt", "aap", "kussen", "modder" },
	{ 4, 1, "juf", "speeltuin", "kukeleku", "wc-rol", "popcorn" },
	{ 1, 4, "slak", "neus", "plons", "trampoline", "kaas" },
	{ 2, 1, "scheet", "vuurtoren", "miauw", "knikker", "pizza" },
}
local function js(v)
	if type(v) == "string" then return '"' .. v:gsub("\\", "\\\\"):gsub('"', '\\"') .. '"' end
	local out = {}
	if v[1] then for i, x in ipairs(v) do out[i] = js(x) end return "[" .. table.concat(out, ",") .. "]" end
	local keys = {}
	for k in pairs(v) do keys[#keys + 1] = k end
	table.sort(keys)
	for i, k in ipairs(keys) do out[i] = js(k) .. ":" .. js(v[k]) end
	return "{" .. table.concat(out, ",") .. "}"
end
local function word(t, cat)
	for _, w in ipairs(Words.all) do if w.w:lower() == t then return w end end
	return Words.fromTyped(t, cat)
end
local all = {}
for _, r in ipairs(rondes) do
	local woorden = { dier = r[3], plek = r[4], geluid = r[5], ding = r[6], eten = r[7] }
	-- beide kanten dezelfde schrijfwijze, anders verraadt die wie de AI is
	local vorm = {}
	for cat, t in pairs(woorden) do vorm[cat] = word(t, cat) woorden[cat] = vorm[cat].w end
	local s = Story.new(Tales.themes[r[1]], Tales.shapes[r[2]])
	local o = { theme = s.theme.id, shape = s.shape.id, opening = s:plain(), question = s.vraag, expected = s.cat, woorden = woorden, beurten = {} }
	repeat
		local vraag, w = s.vraag, vorm[s.cat]
		s:accept(w)
		local klaar = s:nextLocal()
		o.beurten[#o.beurten + 1] = { vraag = (vraag:gsub("%*", "")), woord = w.w, tekst = (s.parts[#s.parts].text:gsub("%*", "")) }
	until klaar
	all[#all + 1] = js(o)
end
print("[\n" .. table.concat(all, ",\n") .. "\n]")

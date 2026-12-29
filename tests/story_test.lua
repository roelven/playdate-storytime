-- lua5.4 tests/story_test.lua   (vanuit de hoofdmap)
for _, f in ipairs { "words", "guard", "tales", "story", "loud" } do dofile("Source/" .. f .. ".lua") end
math.randomseed(7)
local n = 0
local function check(c, m) n = n + 1; if not c then error(m, 2) end end

-- Elke combinatie van thema en vorm, met passende, verdwaalde, getypte en eigen woorden
local longest, longestEnd, longestQ = 0, 0, 0
for _, th in ipairs(Tales.themes) do for _, sh in ipairs(Tales.shapes) do for round = 1, 300 do
	local s = Story.new(th, sh)
	local dead = round % 3 == 0 and math.random(5) or 99
	for t = 1, Story.MAX do
		local cat = s.cat
		check(Words.byCat[cat], "categorie " .. tostring(cat))
		check(s.vraag and #s.vraag > 0, "vraag")
		longestQ = math.max(longestQ, #s.vraag)
		local reel = Words.reel(cat, s.used)
		check(#reel == 8, "rol heeft " .. #reel)
		for _, w in ipairs(reel) do check(not s.used[w.id], "dubbel " .. w.id) end
		local w = reel[math.random(8)]
		if round % 7 == 0 then w = Words.fromTyped(({ "spijkers", "tante Sjaan", "kaka", "Kasteel", "vuurtorens" })[t], cat) end
		if round % 11 == 0 and cat == "geluid" then w = Words.own("x") end
		s:accept(w)
		local done
		if t >= dead then done = s:nextLoose(w) else done = s:nextLocal() end
		check(done == (t == Story.MAX), "einde op beurt " .. t)
	end
	for i, p in ipairs(s.parts) do
		check(not p.text:find("[{}]"), "gat in: " .. p.text)
		check(select(2, p.text:gsub("%*", "")) % 2 == 0, "sterretjes: " .. p.text)
		check(not p.text:find("^%l"), "kleine letter: " .. p.text)
		local bare = p.text:gsub("%*", "")
		check(not bare:find("[^%.][%.!%?] %l"), "kleine letter na punt: " .. bare)
		if i == #s.parts then longestEnd = math.max(longestEnd, #bare) else longest = math.max(longest, #bare) end
	end
	-- elk woord komt terug in het slot
	if sh.id ~= "x" and dead == 99 then
		local e = s.parts[#s.parts].text
		for _, w in ipairs(s.words) do
			check(w.id == "eigen" or e:lower():find(w.w:lower(), 1, true), w.w .. " mist in slot: " .. e)
		end
	end
end end end

-- Lidwoorden en meervoud
local function f(t, cat) local w = Words.fromTyped(t, cat or "ding"); return w.een .. "|" .. w.de end
for t, want in pairs {
	spijkers = "een emmer spijkers|de emmer spijkers", huis = "een huis|het huis", hondje = "een hondje|het hondje",
	varken = "een varken|het varken", vuurtorens = "een emmer vuurtorens|de emmer vuurtorens",
	["een dinosaurus"] = "een dinosaurus|de dinosaurus", kinderwagen = "een kinderwagen|de kinderwagen",
	ijsje = "een ijsje|het ijsje", schoenen = "een emmer schoenen|de emmer schoenen", bus = "een bus|de bus", kaka = "een hoop kaka|de kaka",
} do check(f(t) == want, t .. " -> " .. f(t)) end
check(Words.fromTyped("Stofzuiger", "dier").icon == "stofzuiger", "getypt woord vindt plaatje")

-- Filter
local lines = {}
for l in io.lines("Source/data/blocklist.txt") do lines[#lines + 1] = l end
Guard.load(lines)
for _, w in ipairs { "kaka", "poep", "scheet", "stofzuiger", "eikel", "hoera", "kuttelkop", "pikdonker", "schoenen", "T-rex", "pinguïn", "etering", "opa's bril" } do
	check(Guard.clean(w), "onterecht geblokkeerd: " .. w)
end
for _, w in ipairs { "kut", "K U T", "f.u.c.k", "kank3r", "klootzakken", "0612345678", "", "   ", ("a"):rep(30), "h1tler" } do
	check(not Guard.clean(w), "had geblokkeerd moeten zijn: " .. w)
end
for _, w in ipairs(Words.all) do check(Guard.clean(w.w), "bank geblokkeerd: " .. w.w) end

-- Alle plaatjes bestaan in beide maten
local function img(id) for _, d in ipairs { 64, 96 } do local h = io.open("Source/images/i" .. d .. "/" .. id .. ".png"); check(h, "plaatje mist: " .. id); h:close() end end
for _, w in ipairs(Words.all) do img(w.icon) end
for _, t in ipairs(Tales.themes) do img(t.icon) img(t.heldIcon) end
for _, t in ipairs(Tales.themes) do for _, d in ipairs { "held", "bg" } do local h = io.open("Source/images/" .. d .. "/" .. t.id .. ".png"); check(h, "tekening mist: " .. d .. "/" .. t.id); h:close() end end

-- Live
local s = Story.new(Tales.themes[1], Tales.shapes[1])
s:accept(Words.fromTyped("Tractor", "dier"))
check(not s:nextLive { text = "Een tractor kwam binnen.", question = "Waar?", next = "plek", icon = "bus" }, "live door")
check(s.parts[2].text == "Een *tractor* kwam binnen." and s.words[1].icon == "bus" and s.cat == "plek", "live tekst")
s:accept(Words.byId.maan)
check(s:nextLive { text = "Einde bij de maan.", ending = true }, "live vroeg einde")

-- Opname harder zetten
local function pda(amp, len, dc)
	local t = {}
	for i = 1, 44100 do t[i] = ("<h"):pack(math.floor((i < len and math.sin(i * .06) * amp or 0) + (dc or 0))) end
	return "Playdate AUD" .. ("<I3B"):pack(44100, 2) .. table.concat(t)
end
local function peak(b) local p = 0 for i = 17, #b - 1, 2 do p = math.max(p, math.abs((("<h"):unpack(b, i)))) end return p end
for _, amp in ipairs { 1200, 5000, 20000, 32000 } do
	local out = Loud.process(pda(amp, 20000, 300))
	check(#out > 88000 and out:sub(1, 16) == pda(1, 1):sub(1, 16), "kop of lengte")
	check(peak(out) > 27000 and peak(out) <= 32767, "piek bij " .. amp .. ": " .. peak(out))
end
check(not Loud.process(pda(0, 1)), "stilte blijft met rust")
check(not Loud.process("RIFF" .. ("x"):rep(400)), "onbekend bestand blijft met rust")

print(("ok: %d controles. Langste stuk %d, slot %d, vraag %d tekens"):format(n, longest, longestEnd, longestQ))
if arg[1] == "lees" then
	for i, sh in ipairs(Tales.shapes) do
		local s = Story.new(Tales.themes[i], sh)
		for t = 1, 5 do s:accept(Words.reel(s.cat, s.used)[math.random(8)]); s:nextLocal() end
		print("\n[" .. sh.naam .. "]\n" .. s:plain())
	end
end

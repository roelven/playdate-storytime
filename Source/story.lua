-- Verhaalmotor. Pure Lua, zonder Playdate-functies, zodat tests/ hem los kan draaien.
Story = {}
Story.__index = Story
Story.MAX = 5

local function upper(s)
	-- eerste letter, ook na een aanhalingsteken
	return (s:gsub("^([\"']*)(%l)", function(q, c) return q .. c:upper() end, 1))
end

-- idem, voorbij een sterretje
local function upper2(s) return (s:gsub("^(%*?)(%l)", function(a, c) return a .. c:upper() end, 1)) end

local function form(word, f)
	if f == "roep" then
		if word.id == "eigen" then return "(jouw geluid!)" end
		return "\"" .. upper(word.w) .. "!\""
	end
	return word[f]
end

function Story.new(theme, shape, rnd)
	local s = setmetatable({}, Story)
	s.theme, s.shape, s.rnd = theme, shape, rnd or math.random
	s.words, s.used = {}, {}
	s.parts = {} -- { text=, word= }
	s.turn = 0
	s.mode = "lokaal"
	local o = shape.open
	s:add(s:fill(s:pick(o.t)))
	s.cat, s.vraag = o.cat, s:fill(o.vraag)
	return s
end

function Story:pick(t) return t[self.rnd(#t)] end

-- Vult sjabloon in. Woorden van het kind krijgen *sterretjes*, die de tekstweergave vet maakt.
function Story:fill(tpl, x)
	local out = tpl:gsub("{([^}]+)}", function(key)
		local idx, f = key:match("^(%w):(%a+)$")
		if idx then
			local word = idx == "x" and x or self.words[tonumber(idx)]
			assert(word, "geen woord voor " .. key)
			local lf = f:lower()
			local t = form(word, lf)
			assert(t, "geen vorm " .. key)
			if f ~= lf then t = upper(t) end
			return "*" .. t .. "*"
		end
		if key == "lijst" then
			local l = {}
			for i, w in ipairs(self.words) do l[i] = "*" .. w.de .. "*" end
			local last = table.remove(l)
			return upper2(#l > 0 and (table.concat(l, ", ") .. " en " .. last) or last)
		end
		local lk = key:lower()
		local t = self.theme.v[lk]
		assert(t, "onbekend: " .. key)
		return key ~= lk and upper(t) or t
	end)
	return out
end

function Story:add(text, word)
	self.parts[#self.parts + 1] = { text = text, word = word }
end

function Story:accept(word)
	self.turn = self.turn + 1
	self.words[self.turn] = word
	self.used[word.id] = true
end

-- Woord toch terugnemen (de relay vond het niet geschikt).
function Story:reject()
	self.used[self.words[self.turn].id] = nil
	self.words[self.turn] = nil
	self.turn = self.turn - 1
end

function Story:surprise(word)
	if word.typed or word.cat == self.cat then return "" end
	return self:fill(self:pick(Tales.verrast[self.cat]), word)
end

-- Volgende stuk uit de ingebouwde verhalen. Geeft true terug bij het slot.
function Story:nextLocal()
	local word = self.words[self.turn]
	local pre = self:surprise(word)
	if self.mode == "los" then return self:nextLoose(word) end
	if self.turn >= Story.MAX then
		-- het laatste woord krijgt eerst zijn eigen reactie
		self:add(pre .. self:fill(self:pick(self.shape.slot)), word)
		self.cat, self.vraag = nil, nil
		return true
	end
	local beat = self.shape[self.turn]
	self:add(pre .. self:fill(self:pick(beat.t)), word)
	self.cat, self.vraag = beat.cat, self:fill(beat.vraag)
	return false
end

-- Vangnet als de relay halverwege uitvalt.
function Story:nextLoose(word)
	self.mode = "los"
	local text = self:fill(Tales.los[self.cat], word)
	if self.turn >= Story.MAX then
		self:add(text .. " " .. self:fill(Tales.losSlot), word)
		self.cat, self.vraag = nil, nil
		return true
	end
	self:add(text, word)
	self.gehad = self.gehad or {}
	self.gehad[self.cat] = true
	for _, c in ipairs { "plek", "dier", "geluid", "ding", "eten" } do
		if not self.gehad[c] then self.cat = c break end
	end
	self.vraag = Tales.losVraag[self.cat]
	return false
end

-- Antwoord van de relay verwerken.
function Story:nextLive(r)
	local word = self.words[self.turn]
	self.mode = "live"
	if r.icon and Words.byId[r.icon] and word.typed then word.icon = r.icon end
	self:add(Story.highlight(r.text, word), word)
	if r.ending then
		self.cat, self.vraag = nil, nil
		return true
	end
	self.gehad = self.gehad or {}
	if self.cat then self.gehad[self.cat] = true end
	self.cat, self.vraag = r.next, r.question
	return false
end

-- Zet het woord van het kind vet in vrije tekst.
function Story.highlight(text, word)
	text = text:gsub("%*", "")
	local a, b = text:lower():find(word.w:lower(), 1, true)
	if not a then return text end
	return text:sub(1, a - 1) .. "*" .. text:sub(a, b) .. "*" .. text:sub(b + 1)
end

function Story:plain()
	local t = {}
	for i, p in ipairs(self.parts) do t[i] = (p.text:gsub("%*", "")) end
	return table.concat(t, " ")
end

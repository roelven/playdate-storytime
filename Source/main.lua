import "CoreLibs/graphics"
import "CoreLibs/keyboard"
import "CoreLibs/ui"
import "words"
import "guard"
import "tales"
import "story"
import "loud"
import "audio"
import "ui"
import "live"
import "shelf"

local gfx <const> = playdate.graphics
playdate.display.setRefreshRate(30)
math.randomseed(playdate.getSecondsSinceEpoch())

do
	local lines, f = {}, playdate.file.open("data/blocklist.txt")
	if f then
		local l = f:readline()
		while l do lines[#lines + 1] = l l = f:readline() end
		f:close()
	end
	Guard.load(lines)
end

State = {}      -- schermen
Now = nil       -- naam van het huidige scherm
Book = nil      -- { theme, parts, story? }
local cur, t = nil, 0

function go(name, ...)
	Now, cur, t = name, State[name], 0
	UI.resetSteps()
	if cur.enter then cur:enter(...) end
end

-- ---------------------------------------------------------------- titel
State.title = {
	enter = function(s) s.sel, s.ang = 1, 0 end,
	update = function(s)
		local n = #Shelf.books() > 0 and 2 or 1
		local c = Input.crank()
		s.ang = s.ang + (c ~= 0 and c or 1)
		if n == 2 and (Input.left() or Input.right()) then s.sel = 3 - s.sel Audio.tick() end
		gfx.clear()
		UI.center(UI.big, "De Verhalenmachine", 0)
		UI.machine(22, 90, s.ang, "blij", t)
		for i, label in ipairs { "Nieuw verhaal", "Boekenkast" } do
			if i <= n then
				local y = 84 + (i - 1) * 54
				UI.panel(218, y, 170, 42)
				if s.sel == i then
					gfx.setColor(gfx.kColorBlack) gfx.fillRoundRect(218, y, 170, 42, 8)
					gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
				end
				UI.center(UI.bold, label, y + 4, 303)
				gfx.setImageDrawMode(gfx.kDrawModeCopy)
			end
		end
		UI.hint("A", "Start", 262, 206)
		local ai = Live.status()
		gfx.setClipRect(0, 214, 254, 26)
		UI.small:drawText("v" .. playdate.metadata.version .. (ai and "  " .. ai or ""), 8, 218)
		gfx.clearClipRect()
		if Input.a() then Audio.pick() go(s.sel == 1 and "theme" or "shelf") end
	end,
}

-- ---------------------------------------------------------------- keuzerol
-- Eén rol voor thema's, woorden en boeken: draaien, A drukken, klaar.
local STAP <const> = 116
local function reel(s, items, title, bg, draw, label, solo)
	local d = UI.steps()
	if d ~= 0 then s.sel = (s.sel - 1 + d) % #items + 1 s.slide = d * STAP Audio.tick() end
	s.slide = (s.slide or 0) * .6
	gfx.clear()
	UI.screen(bg)
	UI.centerWrap(UI.bold, title, 0, 388, 66)
	UI.panel(134, 64, 132, 112)
	if solo then gfx.setClipRect(136, 66, 128, 108) end
	for off = -2, 2 do
		if off == 0 or #items > math.abs(off) then
			local i = (s.sel - 1 + off) % #items + 1
			local x = 200 + off * STAP + s.slide
			local big = math.abs(x - 200) < 50
			draw(items[i], x, big and 160 or 146, big and 96 or 64)
		end
	end
	gfx.clearClipRect()
	UI.center(UI.big, label(items[s.sel]), 170)
end

State.theme = {
	enter = function(s) s.sel, s.slide = math.random(#Tales.themes), 0 Live.wake() end,
	update = function(s)
		reel(s, Tales.themes, "Waar gaat het verhaal over?", "thema",
			function(it, x, y, size) UI.icon(it.icon, size):draw(x - size / 2, y - size) end,
			function(it) return it.naam end)
		UI.hint("A", "Kies", 262, 212)
		if Live.available and Live.wanted then UI.font:drawText("AI-verteller aan", 62, 207) end
		if Input.b() then Audio.back() go("title") return end
		if Input.a() then
			Audio.pick()
			local shape
			repeat shape = Tales.shapes[math.random(#Tales.shapes)] until shape ~= s.last
			s.last = shape
			local st = Story.new(Tales.themes[s.sel], shape)
			Live.begin()
			Book = { theme = st.theme, parts = st.parts, story = st }
			go("tell", 1)
		end
	end,
}

-- ---------------------------------------------------------------- vertellen
State.tell = {
	enter = function(s, idx)
		s.idx = idx
		s.part = Book.parts[idx]
		s.pages = UI.layout(s.part.text, 380)
		s.page, s.n = 1, 0
		s.words = {}
		for i = 1, idx do if Book.parts[i].word then s.words[#s.words + 1] = Book.parts[i].word end end
		s.sounded = false
	end,
	update = function(s)
		local page = s.pages[s.page]
		local full = s.n >= page.n
		if not full then
			local before = s.n // 1
			-- de tekst komt vanzelf; draaien maakt hem alleen sneller
			s.n = math.min(page.n, s.n + math.min(.9 + math.abs(Input.crank()) * .13, 3))
			if Input.a() then s.n = page.n end
			if s.n // 1 > before then s.speak = (s.speak or 0) + 1 end
		end
		gfx.clear()
		UI.scene(Book.theme, s.words, t, t)
		local last = UI.drawPage(page, s.n // 1, 10, 115)
		if not full and s.speak and s.speak >= 3 and last and last:match("%a") then
			s.speak = 0
			Audio.babble(last:byte(), 260)
		end
		if not s.sounded and s.part.word and t == 14 then
			s.sounded = true
			if s.part.word.sound then Audio.word(s.part.word) else Audio.pop() end
		end
		if full then
			if t % 30 < 20 then
				gfx.setColor(gfx.kColorBlack) gfx.fillCircleAtPoint(386, 226, 11)
				gfx.setImageDrawMode(gfx.kDrawModeFillWhite) UI.center(UI.bold, "A", 209, 386) gfx.setImageDrawMode(gfx.kDrawModeCopy)
			end
			if s.wasFull and Input.a() then s:next() return end
		end
		s.wasFull = full
		if Input.b() and s.page > 1 then s.page, s.n = s.page - 1, 0 s.wasFull = false end
	end,
	next = function(s)
		if s.page < #s.pages then s.page, s.n, s.wasFull = s.page + 1, 0, false return end
		local st = Book.story
		if st and s.idx == #Book.parts and st.vraag then go("ask")
		elseif s.idx < #Book.parts then go("tell", s.idx + 1)
		else go("fin") end
	end,
}

-- ---------------------------------------------------------------- woord kiezen
local TYP <const> = { id = "_typ", w = "Zelf typen", icon = "toetsenbord" }
local REC <const> = { id = "_rec", w = "Zelf doen!", icon = "microfoon" }

State.ask = {
	enter = function(s)
		local st = Book.story
		s.items = Words.reel(st.cat, st.used)
		if st.cat == "geluid" then table.insert(s.items, 2, REC) end
		s.items[#s.items + 1] = TYP
		s.sel, s.slide = 1, 0
	end,
	update = function(s)
		local st = Book.story
		local before = s.sel
		reel(s, s.items, st.vraag, "kies", function(w, x, y, size) UI.word(w, x, y, size) end, function(w) return w.w end)
		if s.sel ~= before then Audio.word(s.items[s.sel]) end
		UI.hint("A", "Kies", 268, 212)
		UI.hint("B", "Andere", 60, 212)
		if Input.b() then Audio.gulp() s:enter() return end
		if Input.a() then
			local w = s.items[s.sel]
			if w == TYP then go("typ") elseif w == REC then go("record") else Audio.pick() go("grind", w) end
		end
	end,
}

-- ---------------------------------------------------------------- zelf typen
State.typ = {
	enter = function(s)
		s.done, s.text = nil, nil
		playdate.keyboard.setCapitalizationBehavior(playdate.keyboard.kCapitalizationNormal)
		playdate.keyboard.keyboardWillHideCallback = function(ok)
			-- nu bewaren: na het dichtschuiven wist CoreLibs de tekst
			s.done, s.text = ok and "ok" or "stop", playdate.keyboard.text
		end
		playdate.keyboard.show("")
	end,
	update = function(s)
		gfx.clear()
		UI.screen("typen")
		local w = playdate.keyboard.left()
		local text = s.text or playdate.keyboard.text
		if #text > 20 then text = text:sub(1, 20) if not s.done then playdate.keyboard.text = text end end
		gfx.setFont(UI.bold)
		gfx.drawTextInRect(UI.sanitize(Book.story.vraag), 10, 6, math.max(60, w - 20), 96)
		UI.panel(10, 104, math.max(60, w - 20), 46)
		local room = math.max(60, w - 20) - 28
		gfx.setClipRect(16, 106, room + 14, 42)
		UI.bold:drawText(text .. (t % 20 < 10 and "_" or ""), 18 + math.min(0, room - UI.bold:getTextWidth(text)), 108)
		gfx.clearClipRect()
		if s.done and not playdate.keyboard.isVisible() then
			if s.done == "stop" or not text:match("%S") then go("ask") return end
			local clean = Guard.clean(text)
			if not clean then go("sneeze") return end
			go("grind", Words.fromTyped(clean, Book.story.cat))
		end
	end,
}

-- De machine niest een stout woord weg: geen preek, wel een grap.
State.sneeze = {
	enter = function(s)
		s.w = nil
		for _, w in ipairs(Words.reel(Book.story.cat, Book.story.used)) do
			if w.cat == Book.story.cat then s.w = w end
		end
		Audio.sneeze()
	end,
	update = function(s)
		gfx.clear()
		UI.machine(115 + (t > 14 and t < 26 and math.random(-4, 4) or 0), 78, 0, t < 40 and "nies" or "opgelucht", t)
		if t > 14 and t < 40 then UI.puff(108 - (t - 14) * 4, 122, 2) end
		UI.center(UI.big, t < 40 and "HA... HATSJOE!" or "Oeps! Nu is het:", 0)
		if t >= 40 then UI.center(UI.big, s.w.w, 196) end
		if t > 110 or (t > 50 and Input.a()) then go("grind", s.w) end
	end,
}

-- ---------------------------------------------------------------- eigen geluid
local REC_SEC <const> = 2
State.record = {
	enter = function(s) s.phase, s.sample = "klaar", nil end,
	update = function(s)
		gfx.clear()
		UI.screen("opname")
		UI.center(UI.big, "Maak een gek geluid!", 4)
		UI.icon("microfoon", 96):draw(152, 56)
		if s.phase == "klaar" then
			UI.hint("A", "Opnemen", 216, 212) UI.hint("B", "Terug", 58, 212)
			if Input.b() then go("ask") return end
			if Input.a() then
				if Audio.record(REC_SEC, function(smp) s.sample = smp end) then s.phase, t = "opname", 0 else s.phase = "mis" end
			end
		elseif s.phase == "opname" then
			local l = Audio.level()
			gfx.setColor(gfx.kColorBlack)
			for i = 1, 3 do if l * 4 > i * .5 then gfx.setLineWidth(3) gfx.drawCircleAtPoint(200, 100, 46 + i * 12) end end
			gfx.drawRect(60, 180, 280, 18)
			gfx.fillRect(60, 180, 280 * math.min(1, t / (REC_SEC * 30)), 18)
			if s.sample then s.phase, s.step, s.klaar, t = "harder", Audio.louder(s.sample), nil, 0
			elseif t > REC_SEC * 30 + 90 then s.phase = "mis" end
		elseif s.phase == "harder" then
			UI.center(UI.bold, "Even harder zetten" .. ("."):rep(t // 8 % 4), 170)
			if not s.klaar then
				local r, gain, why = s.step()
				if r then
					s.klaar, s.sample = true, r
					if gain then s.note = ("%.1f keer harder gezet"):format(gain):gsub("%.", ",")
					elseif why == "stil" then s.note = "Ik hoorde bijna niks..."
					else s.note = "Niet harder gezet (" .. why .. ")" end
				end
			elseif t > 30 then
				s.phase = "luister"
				Audio.word({ sample = s.sample })
			end
		elseif s.phase == "luister" then
			UI.center(UI.bold, "Is dit hem?", 152)
			UI.center(UI.small, s.note, 184)
			UI.hint("A", "Ja!", 280, 212) UI.hint("B", "Nog een keer", 58, 212)
			if Input.b() then s:enter() return end
			if Input.a() then
				local w = Words.own()
				w.sample = s.sample
				go("grind", w)
			end
		else
			UI.center(UI.bold, "De microfoon doet het niet.", 170)
			UI.hint("A", "Oké", 280, 212)
			if Input.a() then go("ask") end
		end
	end,
}

-- ---------------------------------------------------------------- malen
-- Het kind draait de machine aan, daarna maalt hij zelf verder. Verbergt meteen de wachttijd van de AI-verteller.
local TURNS <const> = 900   -- tweeënhalve slag
local WORK <const> = 50     -- zo lang maalt de machine minstens zelf, in beeldjes
State.grind = {
	enter = function(s, w)
		local st = Book.story
		s.w, s.p, s.ang, s.idle, s.work = w, 0, 0, 0, nil
		st:accept(w)
		if Live.on then
			Live.ask {
				turn = st.turn, max = Story.MAX, theme = st.theme.id, shape = st.shape.id,
				opening = (st.parts[1].text:gsub("%*", "")), expected = st.cat, question = st.vraag,
				word = w.id == "eigen" and "een zelfgemaakt gek geluid" or w.w, typed = w.typed or false,
			}
		else
			Live.skip()
		end
		Audio.gulp()
	end,
	update = function(s)
		local c = math.abs(Input.crank())
		if Input.a() then c = c + 90 end      -- kapotte zwengel? A drukken werkt ook
		if s.work then
			s.work = s.work + 1
			c = 26
		else
			s.idle = c == 0 and s.idle + 1 or 0
			if t > 12 then s.p = math.min(TURNS, s.p + c) end
			if s.p >= TURNS then s.work = 0 Audio.pick() end
		end
		local before = s.ang // 45
		s.ang = s.ang + c
		if s.ang // 45 ~= before then Audio.grind(s.p / TURNS) end

		gfx.clear()
		local fall = math.min(1, t / 12)
		UI.machine(115, 98, s.ang, "kauw", t, s.work and .9 + math.random() * .1 or s.p / TURNS * .9)
		if s.p < TURNS * .35 then
			gfx.setClipRect(0, 0, 400, 71)     -- achter de voorrand van de trechter
			UI.word(s.w, 190, 20 + fall * 44 + s.p / TURNS * 180, 64)
			gfx.clearClipRect()
		end
		if s.work then
			UI.center(UI.bold, s.work >= WORK and "Hij denkt na..." or "Hij doet het!", 210)
		else
			UI.font:drawText("Draaien maar!", 8, 212)
			gfx.setColor(gfx.kColorBlack) gfx.setLineWidth(2)
			gfx.drawRoundRect(170, 218, 122, 14, 6)
			gfx.fillRoundRect(170, 218, 122 * s.p / TURNS, 14, 6)
			if Input.docked() or s.idle > 40 then playdate.ui.crankIndicator:draw() end
		end
		if s.work and s.work >= WORK then s:finish() end
	end,
	finish = function(s)
		local st = Book.story
		if st.mode == "live" or Live.on or Live.busy then
			local r = Live.poll()
			if not r then return end
			if r.bad then st:reject() go("sneeze") return end
			if r.fail then
				-- eerste beurt: het gewone verhaal past nog precies; later: losse stukken
				if st.mode == "live" then st:nextLoose(s.w) else st:nextLocal() end
			else
				st:nextLive(r)
			end
		else
			st:nextLocal()
		end
		Audio.ding()
		go("tell", #Book.parts)
	end,
}

-- ---------------------------------------------------------------- einde
State.fin = {
	enter = function(s)
		s.words = {}
		for _, p in ipairs(Book.parts) do if p.word then s.words[#s.words + 1] = p.word end end
		if Book.story then
			Book.title = Book.theme.v.held .. " en " .. s.words[1].de
			s.vraag = true      -- een nieuw verhaal: het kind kiest of het de kast in gaat
		else
			s.vraag = false
		end
		s.kop = "Einde!"
		Book.story = nil
		Audio.fanfare()
	end,
	update = function(s)
		gfx.clear()
		UI.screen("einde")
		for i = 0, 24 do -- confetti
			local x, y = (i * 67 + t) % 400, (i * 41 + t * (2 + i % 3)) % 240
			gfx.setColor(gfx.kColorBlack)
			if i % 2 == 0 then gfx.fillRect(x, y, 5, 5) else gfx.drawCircleAtPoint(x, y, 3) end
		end
		UI.plate(106, 4, 188, 44)
		UI.center(UI.big, s.kop, 4)
		UI.centerWrap(UI.bold, Book.title, 52, 390, 56)
		-- optocht
		local all = { false }     -- de held voorop
		for _, w in ipairs(s.words) do all[#all + 1] = w end
		local span = math.max(400, #all * 72) + 72
		for i, w in ipairs(all) do
			local x = (t * 1.5 + 400 - i * 72) % span - 36
			local y = 178 - math.abs(math.sin(t / 5 + i)) * 10
			if w then UI.word(w, x, y, 64) else UI.hero(Book.theme, x, y) end
		end
		UI.panel(4, 202, 392, 36)
		local a, b = t > 20 and Input.a(), t > 20 and Input.b()
		if s.vraag then
			UI.hint("A", "Bewaren", 14, 208)
			UI.hint("B", "Niet bewaren", 196, 208)
			if a then
				Shelf.save(Book)
				Audio.ding()
				s.vraag, s.kop, t = false, "In de kast!", 0
			elseif b then
				Audio.back()
				s.vraag, t = false, 0
			end
		else
			local kast = #Shelf.books() > 0
			UI.hint("A", "Nog een!", 14, 208)
			UI.hint("B", kast and "Boekenkast" or "Naar begin", 196, 208)
			if a then Audio.pick() go("theme") elseif b then Audio.back() go(kast and "shelf" or "title") end
		end
	end,
}

-- ---------------------------------------------------------------- boekenkast
State.shelf = {
	enter = function(s) s.sel, s.slide = 1, 0 end,
	update = function(s)
		local books = Shelf.books()
		reel(s, books, "Boekenkast", "kast",
			function(b, x, y, size)
				local w = b.parts[2] and b.parts[2].word
				if w then UI.word(w, x, y, size) end
			end,
			function() return "" end, true)
		local title = books[s.sel].title
		local w = UI.bold:getTextWidth(title) + 24
		UI.panel(200 - w / 2, 180, w, 32)
		UI.center(UI.bold, title, 180)
		UI.hint("A", "Lees", 284, 214) UI.hint("B", "Terug", 52, 214)
		if Input.b() then Audio.back() go("title") return end
		if Input.a() then
			Audio.pick()
			Book = Shelf.open(books[s.sel])
			go("tell", 1)
		end
	end,
}

-- ----------------------------------------------------------------
local menu = playdate.getSystemMenu()
menu:addMenuItem("Naar begin", function()
	if Now == "typ" then playdate.keyboard.hide() end
	Book = nil
	go("title")
end)
if Live.available then
	menu:addCheckmarkMenuItem("AI-verteller", true, function(v) Live.wanted = v if not v then Live.on = false end end)
end

go("title")

function playdate.update()
	t = t + 1
	cur:update()
	Audio.update()
end

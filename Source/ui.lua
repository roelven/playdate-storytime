import "CoreLibs/graphics"
import "CoreLibs/ui"
local gfx <const> = playdate.graphics
UI = {}

UI.font = gfx.font.new("fonts/Andika")
UI.bold = gfx.font.new("fonts/Andika-Bold")
UI.big = gfx.font.new("fonts/Andika-Big")
UI.small = gfx.font.new("fonts/Andika-Small")
UI.LINE = 27
UI.ROWS = 4

local cache = {}
function UI.icon(id, size)
	local k = "images/i" .. size .. "/" .. id
	if cache[k] == nil then cache[k] = gfx.image.new(k) or false end
	return cache[k]
end

-- Knoppen achter één laagje, zodat de testrobot in tests/ kan meespelen.
Input = {
	a = function() return playdate.buttonJustPressed(playdate.kButtonA) end,
	b = function() return playdate.buttonJustPressed(playdate.kButtonB) end,
	left = function() return playdate.buttonJustPressed(playdate.kButtonLeft) or playdate.buttonJustPressed(playdate.kButtonUp) end,
	right = function() return playdate.buttonJustPressed(playdate.kButtonRight) or playdate.buttonJustPressed(playdate.kButtonDown) end,
	crank = function() return (playdate.getCrankChange()) end,
	docked = function() return playdate.isCrankDocked() end,
}

local acc = 0
-- Stapjes voor de keuzerol: 40 graden per plaatje, voor kleine handen.
function UI.steps()
	local n = 0
	if Input.right() then n = 1 elseif Input.left() then n = -1 end
	acc = acc + Input.crank()
	while acc >= 40 do acc = acc - 40 n = n + 1 end
	while acc <= -40 do acc = acc + 40 n = n - 1 end
	return n
end
function UI.resetSteps() acc = 0 end

local UTF <const> = "[%z\1-\127\194-\244][\128-\191]*"

-- Typografie die niet in het font zit terugbrengen tot wat er wel in zit.
function UI.sanitize(s)
	for from, to in pairs {
		["\u{201C}"] = '"', ["\u{201D}"] = '"', ["\u{201E}"] = '"', ["\u{2018}"] = "'", ["\u{2019}"] = "'",
		["\u{2013}"] = "-", ["\u{2014}"] = "-", ["\n"] = " ",
	} do
		s = s:gsub(from, to)
	end
	return s
end

-- Verdeelt tekst met *vet* in regels en pagina's: regel = { {tekst, vet}, ... }
function UI.layout(text, width)
	local lines, line, x, bold = {}, {}, 0, false
	local space = UI.font:getTextWidth(" ")
	for chunk in UI.sanitize(text):gmatch("%S+") do
		-- een woord kan deels vet zijn: *taart*!
		local runs, w = {}, 0
		local rest = chunk
		while #rest > 0 do
			local star = rest:find("*", 1, true)
			local piece = star and rest:sub(1, star - 1) or rest
			if #piece > 0 then
				local pw = (bold and UI.bold or UI.font):getTextWidth(piece)
				runs[#runs + 1] = { piece, bold, pw }
				w = w + pw
			end
			if star then bold = not bold rest = rest:sub(star + 1) else rest = "" end
		end
		if x > 0 and x + space + w > width then
			lines[#lines + 1] = line
			line, x = {}, 0
		end
		if x > 0 then line[#line + 1] = { " ", false, space } x = x + space end
		for _, r in ipairs(runs) do line[#line + 1] = r end
		x = x + w
	end
	if #line > 0 then lines[#lines + 1] = line end
	local pages = {}
	for i, l in ipairs(lines) do
		local p = (i - 1) // UI.ROWS + 1
		pages[p] = pages[p] or { n = 0 }
		table.insert(pages[p], l)
		for _, r in ipairs(l) do
			r.chars = {}
			for c in r[1]:gmatch(UTF) do r.chars[#r.chars + 1] = c end
			pages[p].n = pages[p].n + #r.chars
		end
	end
	return pages
end

-- Tekent de eerste n letters van een pagina; geeft de laatste letter terug.
function UI.drawPage(page, n, x0, y0)
	local last
	for i, l in ipairs(page) do
		local x = x0
		for _, r in ipairs(l) do
			if n <= 0 then return last end
			local f = r[2] and UI.bold or UI.font
			if n >= #r.chars then
				f:drawText(r[1], x, y0 + (i - 1) * UI.LINE)
				last = r.chars[#r.chars]
			else
				f:drawText(table.concat(r.chars, "", 1, n), x, y0 + (i - 1) * UI.LINE)
				last = r.chars[n]
			end
			n = n - #r.chars
			x = x + r[3]
		end
	end
	return last
end

function UI.center(font, text, y, x)
	font:drawTextAligned(UI.sanitize(text), x or 200, y, kTextAlignment.center)
end

-- Gecentreerd, en over meer regels als het moet
function UI.centerWrap(font, text, y, width, h)
	gfx.setFont(font)
	local tw, th = gfx.getTextSizeForMaxWidth(UI.sanitize(text), width)
	UI.plate(200 - tw / 2 - 4, y, tw + 8, th)
	gfx.drawTextInRect(UI.sanitize(text), 200 - width / 2, y, width, h or 80, nil, "...", kTextAlignment.center)
end

-- Wit vlak achter tekst, zodat die leesbaar blijft op een tekening
function UI.plate(x, y, w, h)
	gfx.setColor(gfx.kColorWhite)
	gfx.fillRoundRect(x, y, w, h, 6)
end

-- Knophint: zwart rondje met letter, plus tekst
function UI.hint(letter, text, x, y)
	UI.plate(x - 3, y - 2, 38 + UI.font:getTextWidth(text), 28)
	gfx.setColor(gfx.kColorBlack)
	gfx.fillCircleAtPoint(x + 12, y + 12, 12)
	gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
	UI.bold:drawTextAligned(letter, x + 12, y - 5, kTextAlignment.center)
	gfx.setImageDrawMode(gfx.kDrawModeCopy)
	UI.font:drawText(text, x + 30, y - 5)
	return 30 + UI.font:getTextWidth(text)
end

function UI.panel(x, y, w, h)
	gfx.setColor(gfx.kColorWhite)
	gfx.fillRoundRect(x, y, w, h, 8)
	gfx.setColor(gfx.kColorBlack)
	gfx.setLineWidth(2)
	gfx.drawRoundRect(x, y, w, h, 8)
end

-- Plaatje van een woord; een getypt woord zonder plaatje krijgt een bordje met pootjes en ogen.
function UI.word(w, cx, bottom, size)
	local img = w.icon and UI.icon(w.icon, size)
	if img then
		img:draw(cx - size / 2, bottom - size)
		return
	end
	local f = size == 96 and UI.bold or UI.small
	local label = (w.w or "?"):lower()
	local tw = f:getTextWidth(label)
	if tw > 106 then f = UI.small tw = f:getTextWidth(label) end
	local bw = math.max(48, math.min(tw + 14, size == 96 and 120 or 72))
	local top = bottom - 46
	gfx.setColor(gfx.kColorBlack)
	gfx.setLineWidth(3)
	gfx.drawLine(cx - 10, bottom - 14, cx - 12, bottom - 2)
	gfx.drawLine(cx + 10, bottom - 14, cx + 12, bottom - 2)
	gfx.drawLine(cx - 12, bottom - 2, cx - 18, bottom - 2)
	gfx.drawLine(cx + 12, bottom - 2, cx + 18, bottom - 2)
	UI.panel(cx - bw / 2, top, bw, 32)
	gfx.setClipRect(cx - bw / 2 + 2, top, bw - 4, 32)
	if tw + 8 > bw then f:drawText(label, cx - bw / 2 + 5, top + (f == UI.small and 7 or 0)) else f:drawTextAligned(label, cx, top + (f == UI.small and 7 or 0), kTextAlignment.center) end
	gfx.clearClipRect()
	for _, dx in ipairs { -8, 8 } do
		gfx.setColor(gfx.kColorWhite) gfx.fillCircleAtPoint(cx + dx, top - 4, 7)
		gfx.setColor(gfx.kColorBlack) gfx.drawCircleAtPoint(cx + dx, top - 4, 7)
		gfx.fillCircleAtPoint(cx + dx + 1, top - 3, 3)
	end
end

-- Tekeningen uit art/, gesneden door tools/cut_art.sh
local function art(path)
	local k = "images/" .. path
	if cache[k] == nil then cache[k] = gfx.image.new(k) or false end
	assert(cache[k], "tekening mist: " .. path)
	return cache[k]
end

-- Een heel scherm als achtergrond
function UI.screen(name) art("bg/scherm-" .. name):draw(0, 0) end

function UI.hero(theme, cx, bottom) art("held/" .. theme.id):draw(cx - 32, bottom - 64) end

-- De Verhalenmachine zelf. mood: "blij" | "kauw" | "nies" | "opgelucht"; druk = stand van de meter, 0 tot 1
local MONDEN <const> = { "mond-kauw1", "mond-kauw2", "mond-kauw3", "mond-kauw2" }
function UI.machine(x, y, ang, mood, t, druk)
	if mood == "kauw" then x = x + math.sin(ang / 20) * 2 end
	x, y = math.floor(x + 1.5), y - 36
	art("machine/romp"):draw(x, y)
	art("machine/tandwiel-groot"):drawRotated(x + 86, y + 78, ang)
	art("machine/tandwiel-klein"):drawRotated(x + 93, y + 105, -ang * 1.5)
	-- meter
	local w = math.rad(-120 + 240 * (druk or .15 + .05 * math.sin(t / 7)))
	gfx.setColor(gfx.kColorBlack) gfx.setLineWidth(1)
	gfx.drawLine(x + 70, y + 102, x + 70 + math.sin(w) * 5, y + 102 - math.cos(w) * 5)
	-- gezicht
	local ogen = mood == "nies" and "knijp" or mood == "opgelucht" and "blij" or t % 110 < 5 and "dicht" or "open"
	art("machine/ogen-" .. ogen):draw(x + 31, y + 60)
	if mood == "nies" then art("machine/mond-nies"):draw(x + 35, y + 84)
	elseif mood == "kauw" then
		local m = art("machine/" .. MONDEN[ang // 60 % 4 + 1])
		m:draw(x + 45 - m:getSize() // 2, y + 84)
	else art("machine/mond-lach"):draw(x + 35, y + 84) end
	-- zwengel: van opzij gezien draait de arm in een smalle ellips, het handvat wijst altijd naar rechts
	local a = math.rad(ang)
	local hx, hy = x + 134, y + 78
	local gx, gy = hx + 7 * math.cos(a), hy - 24 * math.cos(a)
	gx = gx + 5 * math.sin(a)
	gfx.setLineCapStyle(gfx.kLineCapStyleRound)
	gfx.setColor(gfx.kColorBlack) gfx.setLineWidth(7) gfx.drawLine(hx, hy, gx, gy)
	gfx.setColor(gfx.kColorWhite) gfx.setLineWidth(4) gfx.drawLine(hx, hy, gx, gy)
	gfx.setLineCapStyle(gfx.kLineCapStyleButt)
	gfx.setColor(gfx.kColorWhite) gfx.fillCircleAtPoint(hx, hy, 5)
	gfx.setColor(gfx.kColorBlack) gfx.setLineWidth(1) gfx.drawCircleAtPoint(hx, hy, 5) gfx.fillCircleAtPoint(hx, hy, 2)
	art("machine/handvat"):draw(gx, gy - 6)
end

-- Nieswolkje dat links uit de machine vliegt
function UI.puff(x, y, scale) art("machine/wolkje"):drawScaled(x, y, -scale, scale) end

-- ------------------------------------------------------------------ achtergronden
local H <const> = 112

-- Toneel: held links, daarnaast alle gekozen woorden die al in het verhaal zitten.
function UI.scene(theme, words, t, popT)
	art("bg/" .. theme.id):draw(0, 0)
	UI.hero(theme, 34, H - 6 - math.abs(math.sin(t / 9)) * 5)
	for i, w in ipairs(words) do
		local hop = math.abs(math.sin(t / 9 + i * 1.3)) * 3
		if i == #words and popT < 14 then hop = (14 - popT) ^ 2 * .5 end -- valt het verhaal in
		UI.word(w, 35 + i * 66, H - 6 - hop, 64)
	end
	gfx.setColor(gfx.kColorBlack)
	gfx.setLineWidth(2)
	gfx.drawLine(0, H, 400, H)
end

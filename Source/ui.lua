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
	gfx.drawTextInRect(UI.sanitize(text), 200 - width / 2, y, width, h or 80, nil, "...", kTextAlignment.center)
end

-- Knophint: zwart rondje met letter, plus tekst
function UI.hint(letter, text, x, y)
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

local function gear(cx, cy, r, teeth, ang)
	local pts = {}
	for i = 0, teeth * 4 - 1 do
		local rr = (i % 4 < 2) and r or r * .76
		local a = math.rad(ang) + (i + .5) * math.pi / (teeth * 2)
		pts[#pts + 1] = cx + math.cos(a) * rr
		pts[#pts + 1] = cy + math.sin(a) * rr
	end
	gfx.setColor(gfx.kColorWhite)
	gfx.fillPolygon(table.unpack(pts))
	gfx.setColor(gfx.kColorBlack)
	gfx.setLineWidth(2)
	gfx.drawPolygon(table.unpack(pts))
	gfx.fillCircleAtPoint(cx, cy, r * .25)
end

-- De Verhalenmachine zelf. mood: "blij" | "kauw" | "nies"
function UI.machine(x, y, ang, mood, t)
	local shake = mood == "kauw" and math.sin(ang / 20) * 2 or 0
	x = x + shake
	-- trechter
	gfx.setColor(gfx.kColorWhite) gfx.fillPolygon(x + 34, y - 34, x + 116, y - 34, x + 92, y + 4, x + 58, y + 4)
	gfx.setColor(gfx.kColorBlack) gfx.setLineWidth(3) gfx.drawPolygon(x + 34, y - 34, x + 116, y - 34, x + 92, y + 4, x + 58, y + 4)
	-- poten en romp
	gfx.fillRect(x + 18, y + 104, 14, 10) gfx.fillRect(x + 118, y + 104, 14, 10)
	gfx.setColor(gfx.kColorWhite) gfx.fillRoundRect(x, y, 150, 106, 14)
	gfx.setColor(gfx.kColorBlack) gfx.drawRoundRect(x, y, 150, 106, 14)
	gear(x + 158, y + 34, 22, 8, ang)
	gear(x + 158, y + 72, 15, 6, -ang * 1.45)
	-- gezicht
	local blink = t % 110 < 5
	for _, ex in ipairs { 48, 100 } do
		if mood == "nies" then
			gfx.drawLine(x + ex - 9, y + 26, x + ex + 7, y + 34) gfx.drawLine(x + ex - 9, y + 42, x + ex + 7, y + 34)
		elseif blink then
			gfx.drawLine(x + ex - 10, y + 34, x + ex + 10, y + 34)
		else
			gfx.setColor(gfx.kColorWhite) gfx.fillCircleAtPoint(x + ex, y + 34, 13)
			gfx.setColor(gfx.kColorBlack) gfx.drawCircleAtPoint(x + ex, y + 34, 13)
			local look = mood == "kauw" and ang * 2 or ang / 3
			gfx.fillCircleAtPoint(x + ex + math.cos(math.rad(look)) * 5, y + 34 + math.sin(math.rad(look)) * 5, 5)
		end
	end
	if mood == "kauw" then
		local o = math.abs(math.sin(math.rad(ang))) * 14 + 4
		gfx.fillRoundRect(x + 50, y + 74 - o / 2, 50, o, 6)
	elseif mood == "nies" then
		gfx.fillCircleAtPoint(x + 75, y + 72, 13)
	else
		gfx.drawArc(x + 75, y + 56, 24, 110, 250)
	end
end

-- ------------------------------------------------------------------ achtergronden
local H <const> = 112
local function at(id, size, x, bottom)
	local i = UI.icon(id, size)
	if i then i:draw(x, bottom - size) end
end
local function ground(dither)
	gfx.setColor(gfx.kColorBlack)
	gfx.setDitherPattern(dither, gfx.image.kDitherTypeBayer8x8)
	gfx.fillRect(0, H - 14, 400, 14)
	gfx.setColor(gfx.kColorBlack)
	gfx.setLineWidth(2)
	gfx.drawLine(0, H - 14, 400, H - 14)
end
local backs = {
	bos = function()
		for i, x in ipairs { 58, 118, 196, 262, 330 } do at(i % 2 == 0 and "t_bos" or "den", i % 2 == 0 and 64 or 96, x, H - 10) end
		ground(.7)
		at("wolk", 64, 4, 52)
	end,
	ruimte = function()
		gfx.setColor(gfx.kColorBlack) gfx.fillRect(0, 0, 400, H)
		gfx.setColor(gfx.kColorWhite)
		for i = 0, 40 do gfx.fillCircleAtPoint((i * 97) % 400, (i * 53) % 88, i % 7 == 0 and 2 or 1) end
		at("planeet", 64, 296, 66)
		gfx.fillEllipseInRect(-60, H - 26, 520, 80)
	end,
	piraten = function()
		at("zeilboot", 64, 312, 78) at("wolk", 64, 120, 54)
		gfx.setColor(gfx.kColorBlack) gfx.setLineWidth(2)
		for r = 0, 1 do for x = 0, 400, 20 do gfx.drawArc(x + r * 10, H - 40 + r * 10, 10, 100, 260) end end
		gfx.setColor(gfx.kColorWhite) gfx.fillRect(0, H - 22, 400, 22)
		gfx.setColor(gfx.kColorBlack) gfx.drawLine(0, H - 22, 400, H - 22) gfx.drawLine(0, H - 11, 400, H - 11)
		for x = 30, 400, 70 do gfx.drawLine(x, H - 22, x, H - 11) gfx.drawLine(x + 35, H - 11, x + 35, H) end
	end,
	draak = function()
		at("kasteel", 96, 290, H - 8) at("wolk", 64, 150, 56) at("wolk", 64, 60, 44)
		ground(.6)
	end,
}
local backCache = {}
function UI.backdrop(id)
	if not backCache[id] then
		local img = gfx.image.new(400, H, gfx.kColorWhite)
		gfx.pushContext(img)
		backs[id]()
		gfx.popContext()
		backCache[id] = img
	end
	backCache[id]:draw(0, 0)
end

-- Toneel: held links, daarnaast alle gekozen woorden die al in het verhaal zitten.
function UI.scene(theme, words, t, popT)
	UI.backdrop(theme.id)
	UI.icon(theme.heldIcon, 64):draw(2, H - 72 - math.abs(math.sin(t / 9)) * 5)
	for i, w in ipairs(words) do
		local hop = math.abs(math.sin(t / 9 + i * 1.3)) * 3
		if i == #words and popT < 14 then hop = (14 - popT) ^ 2 * .5 end -- valt het verhaal in
		UI.word(w, 35 + i * 66, H - 6 - hop, 64)
	end
	gfx.setColor(gfx.kColorBlack)
	gfx.setLineWidth(2)
	gfx.drawLine(0, H, 400, H)
end

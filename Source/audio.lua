-- Alle geluiden komen uit synths; alleen "jouw geluid" is een opname.
import "CoreLibs/object"
local snd <const> = playdate.sound
Audio = {}

local synths = {}
for _, w in ipairs { "square", "triangle", "sine", "sawtooth", "noise" } do
	local kind = snd["kWave" .. w:sub(1, 1):upper() .. w:sub(2)]
	synths[w] = {}
	for i = 1, 3 do
		local s = snd.synth.new(kind)
		s:setADSR(0.004, 0.05, 0.6, 0.05)
		synths[w][i] = s
	end
end
local turn, queue = 0, {}

local function note(wave, freq, len, vol)
	turn = turn % 3 + 1
	synths[wave][turn]:playNote(freq, vol or 0.3, len)
end

-- { wachttijd-in-frames, golf, toonhoogte, lengte, volume }
local function seq(list)
	local at = 0
	for _, n in ipairs(list) do
		at = at + n[1]
		queue[#queue + 1] = { at = at, n = n }
	end
end

function Audio.update()
	for i = #queue, 1, -1 do
		local q = queue[i]
		q.at = q.at - 1
		if q.at <= 0 then
			table.remove(queue, i)
			note(q.n[2], q.n[3], q.n[4], q.n[5])
		end
	end
end

function Audio.tick() note("square", 900, 0.01, 0.12) end
function Audio.pick() seq { { 0, "triangle", 523, .08 }, { 3, "triangle", 784, .14 } } end
function Audio.back() note("triangle", 260, .1) end
function Audio.pop() seq { { 0, "sine", 300, .04 }, { 1, "sine", 520, .04 }, { 1, "sine", 880, .06 } } end
function Audio.gulp() seq { { 0, "sine", 500, .06, .5 }, { 2, "sine", 330, .06, .5 }, { 2, "sine", 180, .12, .5 } } end
function Audio.grind(p) note("sawtooth", 70 + p * 90 + math.random(20), .03, .14) end
function Audio.ding() seq { { 0, "sine", 1318, .3 }, { 4, "sine", 1760, .5 } } end
function Audio.sneeze() seq { { 0, "noise", 900, .1, .1 }, { 5, "noise", 1400, .15, .15 }, { 8, "noise", 500, .4, .6 }, { 0, "square", 160, .2, .3 } } end
function Audio.fanfare()
	seq { { 0, "square", 523, .1, .2 }, { 4, "square", 523, .1, .2 }, { 4, "square", 523, .1, .2 }, { 4, "square", 698, .3, .2 },
		{ 0, "triangle", 440, .3 }, { 10, "square", 659, .12, .2 }, { 5, "square", 698, .12, .2 }, { 5, "square", 880, .6, .2 }, { 0, "triangle", 698, .6 } }
end

-- Brabbelstem: elke letter een toon, zodat de verteller klinkt alsof hij praat.
function Audio.babble(byte, base)
	note("triangle", base * (1 + (byte % 9) * 0.07), .035, .22)
end

local function glide(wave, a, b, steps, vol, wobble)
	local l = {}
	for i = 0, steps - 1 do
		local f = a + (b - a) * i / (steps - 1)
		if wobble and i % 2 == 1 then f = f * wobble end
		l[#l + 1] = { i == 0 and 0 or 1, wave, f, .05, vol }
	end
	return l
end

local words = {
	prrrt = function() seq(glide("sawtooth", 120, 48, 18, .5, 1.35)) end,
	boing = function() seq(glide("sine", 180, 760, 6, .5)) seq { { 7, "sine", 420, .06, .5 }, { 2, "sine", 640, .06, .4 }, { 2, "sine", 460, .06, .3 }, { 2, "sine", 600, .06, .2 } } end,
	toet = function() seq { { 0, "sawtooth", 233, .5, .25 }, { 0, "square", 349, .5, .15 } } end,
	kukeleku = function() seq { { 0, "square", 440, .1, .2 }, { 4, "square", 587, .1, .2 }, { 4, "square", 440, .1, .2 }, { 4, "square", 880, .35, .25 }, { 9, "square", 660, .2, .15 } } end,
	boem = function() seq { { 0, "noise", 200, .25, .6 }, { 0, "sine", 80, .3, .8 }, { 2, "sine", 50, .4, .8 } } end,
	tring = function() local l = {} for i = 1, 12 do l[i] = { 2, "sine", i % 2 == 0 and 1568 or 2093, .06, .3 } end seq(l) end,
	hatsjoe = Audio.sneeze,
	boeh = function() seq(glide("triangle", 330, 180, 16, .5, 1.06)) end,
	miauw = function() seq(glide("sawtooth", 420, 820, 7, .2)) seq { { 8, "sawtooth", 760, .1, .2 }, { 3, "sawtooth", 600, .1, .2 }, { 3, "sawtooth", 430, .15, .15 } } end,
	plons = function() seq { { 0, "sine", 700, .04, .5 }, { 1, "sine", 250, .1, .6 }, { 1, "noise", 1200, .2, .25 }, { 6, "sine", 500, .04, .3 }, { 3, "sine", 800, .04, .2 } } end,
	zoem = function() seq(glide("sawtooth", 150, 190, 20, .25, 1.05)) end,
}

local playing -- vasthouden, anders ruimt de garbage collector hem op
function Audio.word(w)
	if not w then return end
	if w.sample or w.file then
		if not w.sample then w.sample = snd.sample.new(w.file) end
		if w.sample then
			playing = snd.sampleplayer.new(w.sample)
			playing:play()
		end
	elseif w.sound and words[w.sound] then
		words[w.sound]()
	end
end

-- Opnemen. Moet vanuit playdate.update() worden aangeroepen (toestemmingsvenster).
Audio.recording = false
function Audio.record(seconds, done)
	local buf = snd.sample.new(seconds, snd.kFormat16bitMono)
	if not buf then return false end
	local ok = snd.micinput.recordToSample(buf, function(s)
		Audio.recording = false
		snd.micinput.stopListening()
		done(s)
	end, "Om jouw gekke geluid in het verhaal te stoppen. Het blijft op deze Playdate.")
	Audio.recording = ok and true or false
	if ok then snd.micinput.startListening() end
	return Audio.recording
end

-- Maakt een opname even hard als de spelgeluiden. Geeft een functie die per beeldje een stukje doet
-- en aan het eind de sample teruggeeft, plus hoeveel keer harder of waarom het niet lukte.
function Audio.louder(sample)
	local path <const>, file <const> = "geluid/nieuw", "geluid/nieuw.pda"
	local co = coroutine.create(function()
		playdate.file.mkdir("geluid")
		playdate.file.delete(file)
		-- De SDK belooft geen antwoord van save(), dus kijken we of het bestand er echt staat.
		sample:save(file)
		local size = playdate.file.getSize(file) or 0
		local f = size > 0 and playdate.file.open(file, playdate.file.kFileRead)
		if not f then return sample, nil, "opslaan" end
		local got, have = {}, 0
		while have < size do
			local part = f:read(math.min(16384, size - have))
			if not part or #part == 0 then break end
			got[#got + 1], have = part, have + #part
			coroutine.yield()
		end
		f:close()
		if have < size then return sample, nil, "lezen" end
		local out, gain = Loud.process(table.concat(got), coroutine.yield)
		if not out then return sample, nil, gain end
		playdate.file.delete(file)
		f = playdate.file.open(file, playdate.file.kFileWrite)
		if not f then return sample, nil, "schrijven" end
		for i = 1, #out, 16384 do f:write(out:sub(i, i + 16383)) coroutine.yield() end
		f:close()
		if playdate.file.getSize(file) ~= #out then return sample, nil, "schrijven" end
		local new = snd.sample.new(path)
		if not new then return sample, nil, "laden" end
		return new, gain
	end)
	return function()
		local ok, r, gain, why = coroutine.resume(co)
		if not ok then print("harder zetten mislukt: " .. tostring(r)) return sample, nil, "fout" end
		if coroutine.status(co) == "dead" then return r, gain, why end
	end
end
function Audio.level() return snd.micinput.getLevel() or 0 end

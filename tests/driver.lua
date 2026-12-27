-- Testrobot: speelt het spel in de Simulator en bewaart schermfoto's.
-- Wordt door tests/simulate.sh in een kopie van Source geplakt; zit nooit in het echte spel.
local OUT <const> = "@OUT@"
local MODE <const> = "@MODE@"
local TYP <const> = MODE == "typ" or MODE == "live" or MODE == "uitval" or MODE == "toetsen"
local press, crank, n, shots, seen = nil, 0, 0, 0, {}
Input.a = function() return press == "a" end
Input.b = function() return press == "b" end
Input.left = function() return press == "left" end
Input.right = function() return press == "right" end
Input.crank = function() return crank end
local docked = false
Input.docked = function() return docked end

local log, sent = {}, {}
local function say(s) log[#log + 1] = s end
local function shot(name)
	shots = shots + 1
	if name == "vertel" and Live.why then say("live gestopt: " .. Live.why) Live.why = nil end
	playdate.simulator.writeToFile(playdate.graphics.getDisplayImage(), ("%s/%02d-%s.png"):format(OUT, shots, name))
end
local function finish(ok)
	say(ok and "KLAAR" or "MISLUKT")
	playdate.datastore.write({ log = log, sent = sent }, "robot")
	playdate.simulator.exit()
end

local typed = { "spijkers", "kut", "kaka", "tractor", "maan" }
local asks, stories, last, since, typeStep = 0, 0, nil, 0, 0
if TYP and MODE ~= "toetsen" then
	-- toetsenbord vervangen: echte crank-invoer kan de robot niet nabootsen
	playdate.keyboard.show = function() typeStep = typeStep + 1 playdate.keyboard.text = typed[(typeStep - 1) % #typed + 1] playdate.keyboard.keyboardWillHideCallback(true) end
	playdate.keyboard.left = function() return 220 end
	playdate.keyboard.isVisible = function() return since < 12 end
end
-- De Simulator heeft internet naar Panic nodig om "verbonden" te zijn. Daarom hier een nep-verbinding
-- met dezelfde methodes; de verzoeken gaan mee in het log en worden door relay/replay.mjs nagespeeld.
if MODE == "live" or MODE == "uitval" then
	local order = { "plek", "geluid", "ding", "eten" }
	playdate.network.setEnabled = function() end
	playdate.network.http = { new = function()
		local c, body, status, at, onData, onDone, step = {}, "", 0, nil, nil, nil, nil
		function c:setConnectTimeout() end
		function c:setRequestCallback(f) onData = f end
		function c:setRequestCompleteCallback(f) onDone = f end
		function c:close() end
		function c:getError() return nil end
		function c:getResponseStatus() return status end
		function c:getBytesAvailable() return math.min(#body, 64) end
		function c:read(k) local r = body:sub(1, k) body = body:sub(k + 1) return r end
		function c:post(path, headers, data)
			assert(path == "/v1/turn" and headers.Authorization == "Bearer mock")
			local q = json.decode(data)
			sent[#sent + 1] = q
			if q.word == "tractor" then status, body = 422, '{"error":"woord"}'
			elseif MODE == "uitval" and q.turn == 3 then status, body = 502, '{"error":"stuk"}'
			else
				status = 200
				local last = q.turn == q.max
				body = json.encode { text = "Kijk, daar kwam " .. q.word .. " aangewandeld! \"Hallo, \u{E9}\u{E9}n keer,\" zei " .. q.word .. ".",
					question = not last and "Wat vindt " .. q.word .. " daarvan?" or nil, next = not last and order[q.turn] or nil,
					icon = q.word == "spijkers" and "ladder" or nil, ending = last or nil }
			end
			step = n + 130 -- langer dan het draaien duurt: test ook "Hij denkt na..."
			return true
		end
		function c:tick() if step and n >= step then step = nil if onData then onData() end onDone() end end
		conns = c
		return c
	end }
end
local recorded, grinds = false, 0
playdate.display.setRefreshRate(MODE == "toetsen" and 30 or 0) -- zo snel als het kan
local real = playdate.update
function playdate.update()
	n = n + 1
	press, crank = nil, 0
	if Now ~= last then last, since = Now, 0 else since = since + 1 end
	if Now == "title" and since == 20 then shot("titel") press = "a"
	elseif Now == "theme" then
		if since == 5 then press = "right" elseif since == 20 then shot("thema") press = "a" end
	elseif Now == "tell" then
		-- zonder draaien moet de tekst vanzelf komen
		if since == 8 and State.tell.n < 6 then say("tekst komt niet vanzelf") return finish(false) end
		if since % 18 == 17 then shot("vertel") press = "a" end
		if since % 18 == 9 then press = "a" end
	elseif Now == "ask" then
		if since == 2 and TYP then press = "left" end
		if (since == 6 or since == 8 and recorded) and not TYP then crank = 45 end
		if since == 20 then asks = asks + 1 shot("kies") press = "a" end
	elseif Now == "typ" then if since == 5 or MODE == "toetsen" and since % 100 == 99 then shot("typ") end
	elseif Now == "sneeze" then if since == 20 or since == 70 then shot("nies") end
	elseif Now == "record" then
		if State.record.note ~= lastNote then lastNote = State.record.note say("opname: " .. lastNote) end
		if since == 5 then shot("opname") recorded = true press = MODE == "opname" and "a" or "b" end
		if since > 5 and since % 60 == 0 then shot("opname") press = "a" end
	elseif Now == "grind" and MODE == "toetsen" then
		say("getypt: " .. Book.story.words[1].w)
		return finish(true)
	elseif Now == "grind" and grinds == 0 then
		-- zwengel ingeklapt en niks doen: dan mag de machine niet vanzelf beginnen
		docked = true
		if since == 60 then shot("wacht") end
		if since == 80 then
			if State.grind.p ~= 0 then say("maalt vanzelf") return finish(false) end
			docked, grinds = false, 1
		end
	elseif Now == "grind" then crank = 20 if since == 8 or since == 90 then shot("maal") end
	elseif Now == "fin" and MODE == "typ" and since > 60 then
		-- niet bewaren: dan moet de kast leeg blijven
		if since == 61 then press = "b" elseif since == 90 then
			shot("niet-bewaard")
			if #Shelf.books() ~= 0 then say("toch bewaard") return finish(false) end
			return finish(true)
		end
	elseif Now == "fin" and since == 90 then
		shot("bewaard")
		if #Shelf.books() ~= 1 then say("niet bewaard") return finish(false) end
		press = "b"
	elseif Now == "fin" and since == 60 then
		shot("einde") stories = stories + 1
		for _, p in ipairs(Book.parts) do say(p.text) end
		say("live: " .. tostring(Live.on))
		if #Shelf.books() ~= 0 then say("bewaard zonder te vragen") return finish(false) end
		if MODE ~= "typ" then press = "a" end
	elseif Now == "shelf" and since == 20 then
		shot("kast")
		return finish(true)
	end
	if conns then conns:tick() end
	real()
	if n > 4000 then finish(false) end
end

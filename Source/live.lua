-- Optionele AI-verteller via onze eigen relay. Zonder data/relay.json bestaat deze hele laag niet.
local net <const> = playdate.network
Live = { wanted = true, on = false, busy = false }

local TIMEOUT_MS <const> = 20000
local cfg = playdate.file.exists("data/relay.json") and json.decodeFile("data/relay.json") or nil
Live.available = cfg ~= nil and net ~= nil

local conn, sid, body, started, result

-- Zet wifi vast aan terwijl het kind een thema kiest (kan tien seconden duren).
-- Lukt dat niet, dan slaan we de relay over en hoeft niemand te wachten.
local netErr
function Live.wake()
	netErr = nil
	if Live.available and Live.wanted then net.setEnabled(true, function(err) netErr = err end) end
end

-- Eén regel voor het beginscherm: hoe ging het de laatste keer? Zonder AI-verteller nil.
function Live.status()
	if not Live.available then return nil end
	if not Live.wanted then return "AI uit" end
	if Live.why then return "AI: " .. Live.why end
	return Live.worked and "AI werkt" or "AI aan"
end

-- Vraagt zo nodig toestemming, dus alleen vanuit playdate.update().
function Live.begin()
	Live.on, Live.busy, Live.why, Live.worked = false, false, nil, false
	if not (Live.available and Live.wanted) then return end
	if netErr then Live.why = "geen wifi: " .. netErr return end
	conn = net.http.new(cfg.host, cfg.port, cfg.ssl, "Zo kan de Verhalenmachine nieuwe verhalen verzinnen.")
	if not conn then Live.why = "geen toestemming" return end
	conn:setConnectTimeout(8)
	sid = string.format("%x%x", playdate.getSecondsSinceEpoch(), math.random(0x7fffffff))
	Live.on = true
end

local function finish(r)
	if not Live.busy then return end
	Live.busy = false
	result = r or { fail = true }
	if not r then Live.on = false end -- één fout: rest van het verhaal lokaal, geen gehaper
	conn:close()
end

local function drain()
	local n = conn:getBytesAvailable()
	while n and n > 0 do
		local d = conn:read(n)
		if not d or #d == 0 then break end
		body = body .. d
		n = conn:getBytesAvailable()
	end
end

function Live.ask(req)
	req.sid = sid
	body, result, Live.busy = "", nil, true
	started = playdate.getCurrentTimeMilliseconds()
	conn:setRequestCallback(drain)
	conn:setRequestCompleteCallback(function()
		drain()
		local ok, r = pcall(json.decode, body)
		if conn:getResponseStatus() == 200 and ok and type(r) == "table" and type(r.text) == "string"
			and (r.ending or (Words.byCat[r.next] and type(r.question) == "string")) then
			Live.worked = true
			finish(r)
		elseif conn:getResponseStatus() == 422 then
			finish({ bad = true }) -- woord geweigerd, relay zelf is prima
		else
			Live.why = "antwoord " .. tostring(conn:getResponseStatus()) .. " " .. tostring(conn:getError())
			finish(nil)
		end
	end)
	local ok, err = conn:post("/v1/turn", { ["Content-Type"] = "application/json", ["Authorization"] = "Bearer " .. cfg.token }, json.encode(req))
	if not ok then Live.why = "post " .. tostring(err) finish(nil) end
end

-- Beurt zonder relay: oud antwoord mag niet blijven hangen.
function Live.skip() result = { fail = true } end

-- nil = nog bezig, anders { text, question, next, ending, icon } { bad = true } of { fail = true }
function Live.poll()
	if Live.busy and playdate.getCurrentTimeMilliseconds() - started > TIMEOUT_MS then Live.why = "te traag" finish(nil) end
	return result
end

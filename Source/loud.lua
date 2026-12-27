-- Zet een opname zo hard als de spelgeluiden. Pure Lua, zodat tests/ hem los kan draaien.
-- Werkt op de bytes van een .pda-bestand: "Playdate AUD", 3 bytes samplefrequentie, 1 byte formaat, dan 16-bits mono.
Loud = {}
local HEAD <const> = 16
local MONO16 <const> = 2
local N <const> = 128                -- samples per hap
local FMT <const> = "<" .. ("h"):rep(N)
local WINDOW <const> = 16            -- happen per meetvenster (ca. 46 ms)
local TARGET <const> = .35 * 32767   -- gewenste sterkte van het hardste stukje
local PEAK <const> = .95 * 32767
local KNEE <const> = .7 * 32767      -- daarboven zacht afronden in plaats van kraken
local MAX_GAIN <const> = 30          -- stilte blijft stilte, geen orkaan van ruis
local SILENT <const> = 60

-- pause wordt af en toe aangeroepen, zodat het scherm blijft bewegen. Geeft nil en de reden terug als het niet kan.
function Loud.process(bytes, pause)
	pause = pause or function() end
	if bytes:sub(1, 12) ~= "Playdate AUD" or bytes:byte(16) ~= MONO16 then return nil, "formaat" end
	local blocks = (#bytes - HEAD) // (N * 2)
	if blocks == 0 then return nil, "leeg" end

	-- meten: hoogste piek en hardste venster, zonder gelijkspanning van de microfoon
	local total = 0
	for b = 0, blocks - 1, 4 do
		local v = { FMT:unpack(bytes, HEAD + 1 + b * N * 2) }
		for i = 1, N, 4 do total = total + v[i] end
		if b % 64 == 0 then pause() end
	end
	local dc = total / (((blocks - 1) // 4 + 1) * (N // 4))
	local peak, loudest, sum = 0, 0, 0
	for b = 0, blocks - 1 do
		local v = { FMT:unpack(bytes, HEAD + 1 + b * N * 2) }
		for i = 1, N do
			local x = v[i] - dc
			if x < 0 then x = -x end
			if x > peak then peak = x end
			sum = sum + x * x
		end
		if b % WINDOW == WINDOW - 1 or b == blocks - 1 then
			loudest = math.max(loudest, math.sqrt(sum / ((b % WINDOW + 1) * N)))
			sum = 0
		end
		if b % 32 == 31 then pause() end
	end
	if peak < SILENT then return nil, "stil" end

	local gain = math.min(MAX_GAIN, math.max(PEAK / peak, TARGET / loudest))
	local room = 32767 - KNEE
	local out = { bytes:sub(1, HEAD) }
	for b = 0, blocks - 1 do
		local v = { FMT:unpack(bytes, HEAD + 1 + b * N * 2) }
		for i = 1, N do
			local x = (v[i] - dc) * gain
			if x > KNEE then local o = x - KNEE x = KNEE + room * o / (o + room)
			elseif x < -KNEE then local o = -x - KNEE x = -KNEE - room * o / (o + room) end
			v[i] = x // 1 | 0
		end
		out[#out + 1] = FMT:pack(table.unpack(v))
		if b % 32 == 31 then pause() end
	end
	return table.concat(out), gain
end

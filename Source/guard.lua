-- Lokale woordfilter. Werkt zonder internet; de relay gebruikt dezelfde lijst.
Guard = {}

local whole, part = {}, {}

function Guard.load(lines)
	whole, part = {}, {}
	for _, l in ipairs(lines) do
		l = l:gsub("%s+$", "")
		if l ~= "" and l:sub(1, 1) ~= "#" then
			if l:sub(1, 1) == "~" then part[#part + 1] = l:sub(2) else whole[l] = true end
		end
	end
end

local LEET = { ["0"] = "o", ["1"] = "i", ["3"] = "e", ["4"] = "a", ["5"] = "s", ["7"] = "t", ["@"] = "a", ["$"] = "s" }

-- Geeft een schoon woord terug, of nil als de machine moet niezen.
function Guard.clean(text)
	local shown = (text or ""):gsub("[^%w%s%-'\128-\255]", ""):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
	if shown == "" or #shown > 24 then return nil, "leeg" end
	if shown:match("%d%d%d%d") then return nil, "nummer" end -- geen telefoonnummers of postcodes
	local norm = text:lower():gsub("[013457@$]", LEET)
	local squeezed = norm:gsub("[^%a]", "")
	if whole[squeezed] then return nil, "stout" end
	for w in norm:gmatch("%a+") do if whole[w] then return nil, "stout" end end
	for _, p in ipairs(part) do if squeezed:find(p, 1, true) then return nil, "stout" end end
	return shown
end

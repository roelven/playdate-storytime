-- Boekenkast: de laatste twintig verhalen, met plaatjes en eigen geluiden.
Shelf = {}
local MAX <const> = 20
local data = playdate.datastore.read("boeken") or { nr = 0, books = {} }

function Shelf.books() return data.books end

function Shelf.save(book)
	data.nr = data.nr + 1
	local b = { nr = data.nr, title = book.title, theme = book.theme.id, parts = {} }
	for i, p in ipairs(book.parts) do
		local w = p.word
		local sw
		if w then
			sw = { w = w.w, icon = w.icon, sound = w.sound, file = w.file }
			if w.sample and not w.file then
				playdate.file.mkdir("geluid")
				local path = "geluid/" .. data.nr .. "-" .. i
				w.sample:save(path .. ".pda")
				sw.file = path
			end
		end
		b.parts[i] = { text = p.text, word = sw }
	end
	table.insert(data.books, 1, b)
	while #data.books > MAX do
		local old = table.remove(data.books)
		for _, p in ipairs(old.parts) do
			if p.word and p.word.file then playdate.file.delete(p.word.file .. ".pda") end
		end
	end
	playdate.datastore.write(data, "boeken")
end

function Shelf.open(b)
	local book = { title = b.title, parts = b.parts }
	for _, t in ipairs(Tales.themes) do if t.id == b.theme then book.theme = t end end
	return book
end

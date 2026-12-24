-- Alle verhaalteksten. {1:een} = eerste woord met lidwoord, {1:de}, {1:w} kaal, {3:roep} = uitgeroepen.
-- {held}, {baas} enz. komen uit het thema. Hoofdletter in de naam ({Held}, {1:Een}) = hoofdletter in de tekst.
Tales = {}

Tales.themes = {
	{ id = "bos", naam = "Het bos", icon = "t_bos", heldIcon = "vos",
		v = { held_vol = "Flap de vos", held = "Flap", waar = "in het bos", baas = "burgemeester Das",
			schat = "de Gouden Dennenappel", groep = "de eekhoorns" } },
	{ id = "ruimte", naam = "De ruimte", icon = "t_ruimte", heldIcon = "robot",
		v = { held_vol = "Bliep de robot", held = "Bliep", waar = "in de ruimte", baas = "kapitein Komeet",
			schat = "de Glimmende Maansteen", groep = "de marsmannetjes" } },
	{ id = "piraten", naam = "Piraten", icon = "t_piraten", heldIcon = "papegaai",
		v = { held_vol = "Koko de papegaai", held = "Koko", waar = "op het piratenschip", baas = "kapitein Kniekous",
			schat = "de Geheime Schatkaart", groep = "de piraten" } },
	{ id = "draak", naam = "De draak", icon = "t_draak", heldIcon = "draak",
		v = { held_vol = "Smeul de draak", held = "Smeul", waar = "in het kasteel", baas = "koning Wiebel",
			schat = "de Koninklijke Kroon", groep = "de ridders" } },
}

-- Reactie als een woord niet in het hokje past. Verbaasd en blij, nooit verbeterend.
Tales.verrast = {
	dier = {
		"{x:Een}?! \"Vandaag ben ik een dier,\" zei {x:de}. \"Morgen zien we wel weer.\" ",
		"{Held} wreef in z'n ogen. {x:Een}! Met pootjes! ",
	},
	ding = {
		"{x:Een}?! {Held} keek drie keer. Ja hoor, {x:een}! ",
		"\"Dat meen je niet,\" zei {held}. \"{x:Een}! Precies wat we nodig hadden.\" ",
	},
	eten = {
		"{x:Een}? \"Knapperig!\" zei {held}, met volle mond. ",
		"In de keuken keek de kok even gek. {x:Een}? Maar toen pakte de kok vrolijk een pan. ",
	},
	plek = {
		"{x:De}?! Daar was nog nooit iemand op vakantie geweest. Tot vandaag! ",
		"\"{x:De}? Ik weet een sluipweg,\" zei {held}. ",
	},
	geluid = { "" },
}

Tales.shapes = {
	{ id = "zoektocht", naam = "De grote zoektocht",
		open = { cat = "dier", vraag = "Wie helpt er zoeken?", t = {
			"{Held_vol} werd wakker {waar} en schrok zich een hoedje. {Schat} was weg!",
			"Er was paniek {waar}! {Held_vol} zocht onder elk bed en in elke laars. {Schat} was verdwenen.",
		} },
		{ cat = "plek", vraag = "Waar gaan ze zoeken?", t = {
			"{1:Een} kwam meteen aangerend. \"Ik heb een supersterke neus,\" zei {1:de}. \"Alleen ligt die nog thuis.\"",
			"{1:Een} stak een vinger op. \"Ik kan heel goed zoeken,\" zei {1:de}. \"Vinden is meer iets voor anderen.\"",
		} },
		{ cat = "geluid", vraag = "Welk gek geluid maken ze?", t = {
			"Samen gingen ze naar {2:de}. Daar zat een deurtje met een briefje: GAAT ALLEEN OPEN BIJ EEN GEK GELUID.",
			"Ze reisden op hun sokken naar {2:de}. Daar stond een deurtje dat zei: \"Ik ga pas open als ik moet lachen.\"",
		} },
		{ cat = "ding", vraag = "Wat ligt er achter het deurtje?", t = {
			"{Held} haalde diep adem en deed: {3:roep} Het deurtje moest zo lachen dat het vanzelf openvloog.",
			"{3:Roep} klonk het, heel hard. Het deurtje gierde van het lachen en viel om. Open is open!",
		} },
		{ cat = "eten", vraag = "Wat maakt {baas} lekker warm?", t = {
			"Daar lag {4:een}! En daarachter zat {baas}, met {schat} op het hoofd. \"Sorry, ik had koude oren.\"",
			"Ze vonden {4:een}. Er bewoog iets... het was {baas}! \"Ik had {schat} even geleend. Als muts.\"",
		} },
		slot = {
			"{Held} gaf {baas} {5:een}. Veel warmer dan {schat}! Daarna was er feest bij {2:de}. {1:De} danste met {4:de}, en iedereen deed nog één keer: {3:roep}",
			"{Baas} kreeg {5:een} en had het nooit meer koud. {1:De} vond eindelijk die supersterke neus terug, in {4:de}. En bij {2:de} hoor je nog elke avond: {3:roep}",
		} },

	{ id = "omslag", naam = "De omgekeerde dag",
		open = { cat = "ding", vraag = "Wat komt er voorbijvliegen?", t = {
			"{Held_vol} vond {waar} een knop. Er stond op: NIET DRUKKEN. Oeps. Floep! Alles werd andersom.",
			"{Held_vol} nieste {waar} zo hard dat de hele wereld omklapte. Floep! Alles werd andersom.",
		} },
		{ cat = "dier", vraag = "Wie is nu opeens de baas?", t = {
			"Er viel {1:een} naar boven. Ja, naar boven! {Groep} zwaaiden {1:de} vrolijk uit.",
			"{1:Een} vloog voorbij, achterstevoren. \"Goedemorgen!\" riep {1:de}. Het was al avond.",
		} },
		{ cat = "eten", vraag = "Wat eet iedereen op z'n kop?", t = {
			"{2:Een} was nu de baas. {Baas} moest {2:de} een voetmassage geven. Met een lepel.",
			"{2:Een} zat op de grote stoel met een kroontje op. {Baas} moest de stoel zijn.",
		} },
		{ cat = "geluid", vraag = "Hoe zeg je nu 'hallo'?", t = {
			"Iedereen ging op z'n kop staan en at {3:een}. \"Smaakt naar maandag,\" zei {held}.",
			"Bij het ontbijt, midden in de nacht, was er {3:een}. {Groep} aten het met hun tenen.",
		} },
		{ cat = "plek", vraag = "Wat bleef er ondersteboven staan?", t = {
			"'Hallo' was nu: {4:roep} De wereld kreeg er de slappe lach van en klapte weer terug. Bijna helemaal...",
			"Iedereen begroette elkaar met: {4:roep} Dat was zo gek dat de wereld weer goed ging staan. Op één ding na...",
		} },
		slot = {
			"Alleen {5:de} bleef ondersteboven. Prima, vond {held}. Elke week gaan ze erheen, met {3:een} in een tas. {2:De} is er nog steeds de baas, {1:de} vliegt een rondje, en iedereen zegt netjes: {4:roep}",
			"{5:De} staat nog altijd op z'n kop. {2:De} verkoopt er kaartjes, {1:de} hangt aan de vloer, en wie binnenkomt krijgt {3:een}. Je moet alleen wel eerst netjes groeten: {4:roep}",
		} },

	{ id = "raadsel", naam = "Het kietelmysterie",
		open = { cat = "ding", vraag = "Welk spoor vindt {held}?", t = {
			"Raar! Elke nacht kietelde iemand {groep} onder hun voeten. {Held_vol} pakte een vergrootglas.",
			"{Groep} konden al dagen niet slapen. Iemand kietelde hun tenen! {Held_vol} ging op onderzoek uit.",
		} },
		{ cat = "plek", vraag = "Waar gaat het spoor heen?", t = {
			"Een spoor! Op de grond lag {1:een}. {Held} bekeek {1:de} van heel dichtbij. \"Zeer verdacht.\"",
			"Aha! Midden op de grond lag {1:een}, nog warm. \"Hier is geslopen,\" fluisterde {held}.",
		} },
		{ cat = "geluid", vraag = "Welk geluid klinkt daar?", t = {
			"Het spoor ging naar {2:de}. Daar brandde licht en er klonk gegiechel. En toen nog iets...",
			"{Held} sloop op z'n tenen naar {2:de}. Het was er doodstil... nou ja, bijna.",
		} },
		{ cat = "dier", vraag = "Wie komt er tevoorschijn?", t = {
			"{3:Roep} {Held} sprong van schrik in de armen van {baas}. Die at net koekjes. Overal kruimels!",
			"{3:Roep} \"Dat was mijn buik,\" zei {baas}, die stiekem mee was geslopen. Maar er bewoog nóg iemand!",
		} },
		{ cat = "eten", vraag = "Wat is de hoofdprijs?", t = {
			"Het was {4:een}! \"Betrapt,\" zuchtte {4:de}. \"Ik oefen voor het wereldkampioenschap kietelen.\"",
			"Daar stond {4:een}, met een veertje. \"Morgen is de grote kietelwedstrijd,\" zei {4:de}. \"Ik wil zo graag winnen!\"",
		} },
		slot = {
			"{4:De} won! De hoofdprijs was {5:een}, en {held} kreeg de helft. {1:De} hangt nu in een lijstje bij {2:de}. En als je daar 's avonds goed luistert, hoor je zachtjes: {3:roep}",
			"{Held} hielp mee oefenen en {4:de} werd kampioen. Ze deelden {5:een} bij {2:de}, met {1:de} als tafel. {Groep} juichten het hardst van allemaal: {3:roep}",
		} },

	{ id = "verteller", naam = "De machine is in de war",
		open = { cat = "eten", vraag = "Wat had {held} op het hoofd?", t = {
			"Er was eens een sok die Henk heette... o nee, verkeerd verhaal! Er was eens {held_vol}, {waar}. Ik ben in de war. Help je me?",
			"Er was eens... eh... wacht, ik heb m'n tandwielen verkeerd om. Ha, {held_vol}! {Waar}! Maar hoe ging het ook alweer?",
		} },
		{ cat = "dier", vraag = "Met wie ging {held} voetballen?", t = {
			"{Held} droeg {1:een} als hoed. Ja, dat weet ik zeker. Het drupte een beetje.",
			"O ja! {Held} had {1:een} op het hoofd. Heel modern. {Groep} wilden er allemaal ook één.",
		} },
		{ cat = "ding", vraag = "En wat was de bal?", t = {
			"{Held} voetbalde tegen {2:een}. Het werd drie tegen paars. Klopt dat? Ja, dat klopt.",
			"{2:Een} stond in het doel. Of nee, {2:de} wás het doel. Heel handig allemaal.",
		} },
		{ cat = "plek", vraag = "Waar kwam de bal terecht?", t = {
			"De bal was {3:een}. {2:De} gaf er een enorme zwieper aan. Daar ging {3:de}! Ver, ver, ver weg...",
			"Ze speelden met {3:een}, want de echte bal was jarig. {Held} schoot, en {3:de} vloog zo de wolken in.",
		} },
		{ cat = "geluid", vraag = "Welk geluid kwam eruit?", t = {
			"{3:De} landde precies bij {4:de}. Doelpunt! {Baas} was de scheidsrechter en blies op een fluitje...",
			"Plof! {3:De} lag bij {4:de}. {Groep} juichten en {baas} blies heel hard op een toeter...",
		} },
		slot = {
			"{5:Roep} Iedereen had gewonnen! {Held} deelde {1:de} uit, {2:de} tilde {3:de} op als beker, en bij {4:de} was het feest tot het ontbijt. Zo ging het echt. Denk ik.",
			"{5:Roep} Dat betekent: feest! {2:De} maakte een ererondje om {4:de}, {3:de} kreeg een medaille en {held} at de hoed op. Dag {1:w}! En ik? Ik ben niks meer in de war. Geloof ik.",
		} },
}

-- Losse stukken voor als internet halverwege wegvalt: passen achter elk verhaal.
Tales.los = {
	dier = "Daar was {x:een}! {x:De} maakte een radslag, een buiging en een heel klein foutje. Iedereen klapte.",
	ding = "Opeens lag daar {x:een}. {Held} gebruikte {x:de} als skateboard. Dat ging verrassend goed.",
	eten = "Tijd voor een pauze! Iedereen kreeg {x:een}. {Held} bewaarde een stukje achter het oor, voor later.",
	plek = "En hup, daar gingen ze naar {x:de}. {Held} zwaaide naar iedereen. Zelfs naar de muur.",
	geluid = "{x:Roep} klonk het in de verte. {Groep} deden het meteen na. Heel vals, heel vrolijk.",
}
Tales.losVraag = {
	dier = "Wie komt daar aan?", ding = "Wat ligt daar?", eten = "Wat eten ze?",
	plek = "Waar gaan ze heen?", geluid = "Wat hoor je daar?",
}
Tales.losSlot = "En zo kwam alles goed. {lijst}: ze pasten allemaal op één grote groepsfoto. {Held} stond er een beetje wazig op, van het lachen."

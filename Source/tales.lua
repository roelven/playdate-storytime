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

-- Elk stuk heeft een reden: er is een probleem, het woord helpt of stoort, en daar volgt de volgende vraag uit.
-- Laat het eind van een stuk dus vertellen waaróm de machine iets wil weten.
Tales.shapes = {
	{ id = "zoektocht", naam = "De grote zoektocht",
		open = { cat = "dier", vraag = "Wie helpt er zoeken?", t = {
			"{Held_vol} werd wakker {waar} en schrok zich een hoedje. {Schat} was weg! Zoeken in je eentje duurt veel te lang.",
			"Er was paniek {waar}! {Schat} was verdwenen. {Held_vol} keek onder elk bed, maar had hulp nodig.",
		} },
		{ cat = "plek", vraag = "Waar gaan ze zoeken?", t = {
			"{1:Een} kwam meteen aangerend. \"Ik heb een supersterke neus,\" zei {1:de}. \"En ik ruik {schat}! Heel ver weg.\"",
			"{1:Een} stak een vinger op. \"Kijk, voetstappen!\" zei {1:de}. \"Als we die volgen, vinden we de dief.\"",
		} },
		{ cat = "geluid", vraag = "Welk gek geluid maken ze?", t = {
			"Dus gingen ze naar {2:de}. Daar glom iets achter een deurtje! Op een briefje stond: GAAT ALLEEN OPEN BIJ EEN GEK GELUID.",
			"Zo kwamen ze bij {2:de}. Achter een deurtje glom iets. \"Ik ga pas open als ik moet lachen,\" zei het deurtje.",
		} },
		{ cat = "ding", vraag = "Wat glom er achter het deurtje?", t = {
			"{Held} haalde diep adem en deed: {3:roep} Het deurtje moest zo lachen dat het vanzelf openvloog.",
			"{3:Roep} klonk het, heel hard. Het deurtje gierde van het lachen en viel om. Open is open!",
		} },
		{ cat = "eten", vraag = "Welk hapje maakt {baas} warm?", t = {
			"Daar glom {4:een}! En erachter zat {baas}, met {schat} op het hoofd. \"Sorry, ik had het zo koud. Ik zocht een muts.\"",
			"Het was niet {schat}, maar {4:een}! Toen bewoog er iets. {Baas}, rillend van de kou, met {schat} als muts!",
		} },
		slot = {
			"{Held} gaf {baas} {5:een}. Veel warmer dan een muts! Zo kreeg iedereen {schat} terug. Er was feest bij {2:de}, {1:de} danste met {4:de}, en het deurtje riep: {3:roep}",
			"{Baas} nam {5:een} en had het nooit meer koud. {Schat} was terug! {1:De} kreeg {4:de} als beloning. En bij {2:de} doet het deurtje nog elke avond: {3:roep}",
		} },

	{ id = "omslag", naam = "De omgekeerde dag",
		open = { cat = "ding", vraag = "Wat viel er omhoog?", t = {
			"{Held_vol} vond {waar} een grote knop. NIET DRUKKEN, stond erop. {Held} drukte toch. Floep! De wereld draaide om, en alles viel omhoog.",
			"\"Wat doet deze knop?\" vroeg {held_vol} {waar}. Klik. Floep! Boven werd onder en onder werd boven. Alles viel omhoog!",
		} },
		{ cat = "dier", vraag = "Wie klimt er naar de knop?", t = {
			"{1:Een} viel omhoog en bleef aan een wolk hangen. De knop hing er vlak naast. Iemand moest erheen, om de wereld terug te draaien!",
			"Daar ging {1:een}, zo de lucht in! En de knop ging mee. \"Oeps,\" zei {held}. \"Iemand moet die knop nog een keer indrukken.\"",
		} },
		{ cat = "eten", vraag = "Welk hapje gooien ze omhoog?", t = {
			"{2:Een} kon het best klimmen van iedereen. Maar halverwege knorde er een buik. \"Zonder hapje kom ik niet verder!\" riep {2:de}.",
			"{2:Een} klom hoger en hoger, tot vlak bij de knop. \"Ik heb honger,\" riep {2:de}. \"Met een lege buik kan ik niet drukken!\"",
		} },
		{ cat = "geluid", vraag = "Wat is het geheime geluid?", t = {
			"{Held} gooide {3:een} omhoog. Hap, op! {2:De} drukte op de knop. Niks. Er stond nog iets op: MAAK EERST HET GEHEIME GELUID.",
			"{3:Een} vloog omhoog, precies in de mond van {2:de}. Nu de knop! Maar die zei: \"Eerst het geheime geluid, alsjeblieft.\"",
		} },
		{ cat = "plek", vraag = "Welke plek bleef ondersteboven?", t = {
			"{4:Roep} riep iedereen tegelijk. Floep! De wereld draaide terug en alles plofte op z'n plek. Maar één plek deed niet mee...",
			"{4:Roep} \"Dank je,\" zei de knop. Floep! Boven was weer boven. Alleen was de knop één plek vergeten...",
		} },
		slot = {
			"{5:De} staat nog altijd op z'n kop. Iedereen wil het zien! {2:De} geeft er klimles, {1:de} hangt aan de vloer en je krijgt er {3:een}. En de knop? Die doet nu alleen nog maar: {4:roep}",
			"{5:De} bleef voor altijd ondersteboven. {Held} vond het prachtig. Elke week gaan ze erheen, met {2:de}, {1:de} en {3:een} in een tas. En wie op de knop drukt, hoort alleen nog: {4:roep}",
		} },

	{ id = "raadsel", naam = "Het kietelmysterie",
		open = { cat = "ding", vraag = "Welk spoor vindt {held}?", t = {
			"Raar! Elke nacht kietelde iemand {groep} onder hun voeten. Wie deed dat? {Held_vol} pakte een vergrootglas en zocht een spoor.",
			"{Groep} konden al dagen niet slapen. Iemand kietelde hun tenen! {Held_vol} wilde weten wie, en zocht naar een spoor.",
		} },
		{ cat = "plek", vraag = "Waar gaan de veertjes heen?", t = {
			"Naast het bed lag {1:een}. \"Die heeft de kietelaar laten liggen,\" zei {held}. Er liep een rij veertjes naar buiten.",
			"Aha! Onder het bed lag {1:een}, vol kietelveertjes. Buiten lagen er nog meer. {Held} liep erachteraan.",
		} },
		{ cat = "geluid", vraag = "Welk geluid klinkt daar?", t = {
			"De veertjes gingen naar {2:de}. Daar moest de kietelaar zijn! {Held} hield een oor tegen de muur en luisterde.",
			"{Held} sloop achter de veertjes aan, tot bij {2:de}. Er brandde licht. Binnen maakte iemand geluid...",
		} },
		{ cat = "dier", vraag = "Wie is de kietelaar?", t = {
			"{3:Roep} Zo klinkt iemand die z'n eigen voeten kietelt! {Held} trok met een zwaai het gordijn open. Betrapt!",
			"{3:Roep} {Held} schrok ervan en viel zo naar binnen. \"Betrapt!\" riep {held}. De kietelaar draaide zich om.",
		} },
		{ cat = "eten", vraag = "Wat is de lekkere prijs?", t = {
			"Het was {4:een}! \"Morgen is de kietelwedstrijd,\" zei {4:de}. \"Daarom oefen ik. Je kunt zoiets lekkers winnen!\"",
			"Daar zat {4:een}, met een veertje. \"Sorry,\" zei {4:de}. \"Ik oefen voor de kietelwedstrijd. De prijs is zo lekker!\"",
		} },
		slot = {
			"{4:De} won! De prijs was {5:een}, en {groep} kregen de helft, omdat ze zo goed gelachen hadden. {1:De} hangt nu in een lijstje bij {2:de}. En wie daar gekieteld wordt, roept: {3:roep}",
			"{Groep} hielpen met oefenen, overdag. {4:De} werd kampioen! Ze deelden {5:een} bij {2:de}, met {1:de} als tafel. En 's nachts? Toen sliep iedereen. Je hoorde alleen nog: {3:roep}",
		} },

	{ id = "verteller", naam = "De machine is in de war",
		open = { cat = "dier", vraag = "Tegen wie speelde {held}?", t = {
			"Ik ga vertellen over een voetbalwedstrijd {waar}, met {held_vol}. Maar mijn tandwielen zitten verkeerd om! Ik ben alles vergeten. Help je me?",
			"Er was eens... eh... een voetbalwedstrijd! {Waar}! {Held_vol} deed mee. Maar er zit een sok in mijn hoofd en ik weet de rest niet meer. Jij wel?",
		} },
		{ cat = "ding", vraag = "Wat namen ze als bal?", t = {
			"O ja, tegen {1:een}! {1:De} had de sokken al aan. Maar de bal was lek. Dus namen ze iets anders. Wat was het ook alweer?",
			"Natuurlijk, {1:een}! Dat wist ik best. Bijna. Ze wilden beginnen, maar de echte bal was jarig en had vrij.",
		} },
		{ cat = "plek", vraag = "Waar kwam die terecht?", t = {
			"Ja, {2:een}! {1:De} gaf er een enorme trap tegen. Daar ging {2:de}, over het doel, over de wolken, ver weg...",
			"Klopt, ze speelden met {2:een}. {Held} schoot zo hard dat {2:de} helemaal uit beeld vloog. Waarheen? Dat ben ik kwijt.",
		} },
		{ cat = "geluid", vraag = "Hoe klonk het fluitje?", t = {
			"{2:De} landde bij {3:de}. Dat telt als doelpunt! Dat weet ik zeker. Denk ik. {Baas} blies op het fluitje, maar er kwam een raar geluid uit.",
			"Plof! {2:De} lag bij {3:de}. Doelpunt! De wedstrijd was klaar, dus {baas} blies op het fluitje. Maar dat fluitje was stuk.",
		} },
		{ cat = "eten", vraag = "Wat kregen de winnaars?", t = {
			"{4:Roep} Dat betekent: afgelopen, iedereen heeft gewonnen! De beker was zoek. Dus kregen ze iets lekkers.",
			"{4:Roep} Iedereen moest zo lachen dat niemand meer wist wie er gewonnen had. Allemaal dus! Tijd voor de prijs.",
		} },
		slot = {
			"{5:Een} voor alle winnaars! {Held} en {1:de} namen samen de eerste hap, {2:de} kreeg een medaille, en bij {3:de} was het feest. {Baas} floot nog één keer: {4:roep} Zo ging het echt. Denk ik.",
			"Het was {5:een}! {1:De} deelde uit, {held} maakte een ererondje om {3:de}, en {2:de} mocht als beker mee naar huis. {4:Roep} deed het fluitje. En ik? Ik ben niks meer in de war. Geloof ik.",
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

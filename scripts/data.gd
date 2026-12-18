extends RefCounted
## Static content for Hidden Ones: The Pane Room.
## Story, cast, six chapters, twenty-four sliding-glass boards and two endings.

const LEVELS_PER_CHAPTER := 4
const TOTAL_LEVELS := 24
const OPEN_NEEDED := 4
const GRID := 3
const CELLS := 9
const BLANK := 0

const STORE_COPY := {
	"tagline": "Nine panes. One window. One storm.",
	"line": "A story-rich sliding-glass mystery",
}

const CHARACTERS := {
	"cecily": {
		"name": "CECILY WARD",
		"role": "Glass restorer · Tobias's daughter",
		"coat": Color(0.15, 0.30, 0.34),
		"skin": Color(0.94, 0.78, 0.65),
		"hair": Color(0.42, 0.20, 0.12),
		"hat": Color(0.64, 0.42, 0.20),
		"color": Color(0.95, 0.80, 0.55),
	},
	"thomas": {
		"name": "THOMAS PELL",
		"role": "Sexton of St. Orison's",
		"coat": Color(0.21, 0.24, 0.28),
		"skin": Color(0.86, 0.69, 0.57),
		"hair": Color(0.78, 0.78, 0.74),
		"hat": Color(0.15, 0.21, 0.24),
		"color": Color(0.72, 0.82, 0.90),
	},
	"maud": {
		"name": "MAUD ALDER",
		"role": "Chapter-house archivist",
		"coat": Color(0.32, 0.18, 0.31),
		"skin": Color(0.95, 0.82, 0.70),
		"hair": Color(0.15, 0.12, 0.13),
		"hat": Color(0.26, 0.21, 0.24),
		"color": Color(0.92, 0.68, 0.86),
	},
	"tobias": {
		"name": "TOBIAS WARD",
		"role": "Stained-glass master · Cecily's father",
		"coat": Color(0.19, 0.19, 0.17),
		"skin": Color(0.89, 0.73, 0.60),
		"hair": Color(0.57, 0.55, 0.51),
		"hat": Color(0.24, 0.20, 0.15),
		"color": Color(0.90, 0.74, 0.48),
	},
}

const ENDINGS := {
	"open": {
		"title": "REVEAL THE WINDOW",
		"sub": "The glass tells what the ledger could not.",
		"body": "At first light Cecily sets the last pane and opens the west doors. The Mercy Light fills the nave with blue, amber and old gold, and every figure in the crowd can read the leaded ribbon at its foot: what was given for the poor, and what was taken from them. She carries the 1891 account down the steps and reads it aloud without raising her voice. By noon the parish council has voted to cut a new plaque: Tobias Ward, glasswright, who kept the poor's gift whole. Thomas rings the bell until the whole of Hallow Reach is awake. The window stays open to the sea wind, and for the first time in nine years the chapel does not feel empty.",
	},
	"seal": {
		"title": "SEAL THE WINDOW",
		"sub": "The light is whole. The silence stays.",
		"body": "Cecily fits the final pane at dawn and stands a long time in the coloured light. Then she closes the west doors, returns the 1891 account to its lead box and locks the pane room behind her. The parish keeps its old story and its clean walls; Thomas nods once and says nothing. Hallow Reach wakes to a whole window and a quiet chapel. Only those who count the nine panes of the twenty-fourth light will ever see the small golden seal hidden among its lead lines: a gift given, a theft witnessed, a truth held in glass until someone chooses to open the doors again.",
	},
}

const CHAPTERS := [
	{
		"num": "I",
		"title": "The West Porch",
		"room": "St. Orison's Chapel · 9:10 p.m.",
		"tint": Color(0.18, 0.28, 0.38),
		"accent": Color(0.95, 0.78, 0.46),
		"intro": [
			["narrator", "October 1897. The gale has torn the boarding from the west window of St. Orison's, and Cecily Ward arrives at the porch with rain in her collar and her father's glass knife in her case."],
			["cecily", "Nine years away, and the chapel still smells of tallow and stone. The Mercy Light is open to the sky. Someone has been keeping its loose panes in order."],
			["thomas", "Your father set nine panes to a light, twenty-four lights to the window. When the great glass came down, I gathered what the wind spared. I never knew which pane went where."],
			["cecily", "Then we begin where he began, Mr. Pell. In each light, eight panes and one gap. Slide them true, one light at a time, and the window will remember."],
		],
		"choice": {
			"prompt": "Thomas holds the lantern over the first nine loose panes. He can still bolt the porch and send for the churchwardens, or open the pane room and let you work.",
			"left": {
				"label": "OPEN THE PANE ROOM",
				"desc": "Take the key tonight and restore the Mercy Light before the parish wakes. Your father's work deserves to be seen whole.",
			},
			"right": {
				"label": "LEAVE IT BOLTED",
				"desc": "Let the storm have the night and call the glaziers at dawn. No Ward has touched this window in nine years.",
			},
		},
		"outro": {
			"open": [
				["thomas", "The key is cut to the old brass lock. Your father made me swear never to force it — only to turn it when someone came who could read the panes."],
				["cecily", "Then I had better read them. Nine to a light, and the gap tells the others where to go."],
			],
			"seal": [
				["thomas", "We will bolt the door, then, and I will keep watch on the gale. The loose panes do not mind a night in the dark."],
				["cecily", "No. If I walk away from an open window in this rain I will not sleep. Unbolt it, Mr. Pell. I will begin in the porch."],
			],
		},
	},
	{
		"num": "II",
		"title": "The Glass Loft",
		"room": "Above the nave · 9:50 p.m.",
		"tint": Color(0.16, 0.31, 0.34),
		"accent": Color(0.88, 0.72, 0.44),
		"intro": [
			["cecily", "The loft is just as he left it. The cutting bench, the grozing iron, and a row of charcoal cartoons pinned above it. Each one is the Mercy Light."],
			["thomas", "He worked up here the summer the window was raised. Some nights I brought him supper and he would not hear the bell for the Angelus."],
			["maud", "Miss Ward? Maud Alder, chapter-house archive. Mr. Pell sent word you had come. I think you should see the subscription book before you go higher."],
			["maud", "The parish raised four hundred pounds for this window in 1891. The account says your father received every shilling."],
		],
		"choice": {
			"prompt": "Maud holds the open ledger beside the cutting bench. A page has been cut from the binding, and a loose receipt lies in the gutter.",
			"left": {
				"label": "READ THE RECEIPT",
				"desc": "Compare the loose receipt with the subscription entries. If the numbers disagree, you want to know before the window is whole.",
			},
			"right": {
				"label": "TRUST THE WORK",
				"desc": "Set the old accounts aside. The glass itself is evidence enough, and the storm will not wait for bookkeeping.",
			},
		},
		"outro": {
			"open": [
				["cecily", "The receipt is in my father's hand. 'Received of the Mercy Fund, three hundred and sixty pounds, for glass and leading.' But the ledger says the fund paid the sea-wall contract that same week."],
				["maud", "Then one of those entries is false. I do not say which. Come to the chapter house when the next four lights are set, and we will open the chest together."],
			],
			"seal": [
				["cecily", "Put the receipt away, Miss Alder. I came to set glass, not to audit the parish."],
				["maud", "As you wish. But a window is a poor place to hide an account. If your father signed that receipt, someone made sure his name would carry it."],
			],
		},
	},
	{
		"num": "III",
		"title": "The Chapter House",
		"room": "The archive room · 10:40 p.m.",
		"tint": Color(0.24, 0.22, 0.37),
		"accent": Color(0.90, 0.74, 0.54),
		"intro": [
			["maud", "The chapter chest has not been opened since Canon Rooke retired. I have the key because I am the one who remembers where the key is kept."],
			["cecily", "Here is the subscription book. Four hundred pounds pledged by farmers, fishermen and the women's guild. And here are the workhouse bills for the new sea wall, paid the same month."],
			["thomas", "The sea wall was the council's business. What has it to do with the chapel window?"],
			["maud", "Everything, Mr. Pell. The churchwardens paid the sea wall out of the Mercy Fund. Three hundred and sixty pounds. Then they entered a receipt in Tobias Ward's name to cover the hole."],
		],
		"choice": {
			"prompt": "Maud's hand rests on the subscription book. Her predecessor — her uncle — signed the sea-wall requisition.",
			"left": {
				"label": "COPY THE ACCOUNT",
				"desc": "Write out the true figures in Cecily's notebook. Whatever the parish did, the record should survive this night.",
			},
			"right": {
				"label": "CLOSE THE BOOK",
				"desc": "Leave the ledger in the chest. Canon Rooke is dead, and his niece should not be made to carry his shame before dawn.",
			},
		},
		"outro": {
			"open": [
				["maud", "Copy it cleanly, then. Every figure, every date, every signature. I will attest the hand is my uncle's."],
				["cecily", "Thank you. My father signed a lie to buy glass for a poor parish. I want to know what he bought with the truth."],
			],
			"seal": [
				["maud", "Then we close the chest together. I will not pretend the page is innocent, but a storm is a bad time to put a dead man on trial."],
				["cecily", "Keep the key where it can be found again, Miss Alder. When the last pane is set, I may ask you for it."],
			],
		},
	},
	{
		"num": "IV",
		"title": "The Bell Stair",
		"room": "The tower stair · 11:30 p.m.",
		"tint": Color(0.22, 0.26, 0.33),
		"accent": Color(0.86, 0.78, 0.58),
		"intro": [
			["thomas", "Mind the seventh step. It has been loose since the night the window fell. I was below when I heard the crash, and your father ran past me up these stairs."],
			["cecily", "He ran toward the bells? Why would a man run deeper into the tower when his window was breaking?"],
			["thomas", "He rang the alarm. The fishing fleet was still outside Hallow Reach with the first of the gale coming in. Six boats came home because he climbed these stairs."],
			["narrator", "On the landing hangs a brass plaque: IN MEMORY OF THE MERCY LIGHT, SHATTERED BY THE HAND OF ITS MAKER. Below it, a coat still hangs from a peg."],
		],
		"choice": {
			"prompt": "The warning bell rope brushes Cecily's shoulder. Below, the first lamps are moving in the village street.",
			"left": {
				"label": "LET THE BELL SPEAK",
				"desc": "Ring the bell and wake Hallow Reach. Tell the parish the window is being restored tonight and they should come at dawn.",
			},
			"right": {
				"label": "STILL THE BELL",
				"desc": "Keep the tower silent until the work is done. A half-restored window will only feed the old stories.",
			},
		},
		"outro": {
			"open": [
				["thomas", "I will ring it at the first stripe of dawn. Let the whole town come up the hill and look at what your father actually made."],
				["cecily", "And I will take this plaque down before they arrive. It has called him a vandal for nine years. It can wait in the porch."],
			],
			"seal": [
				["cecily", "Leave the bell. I do not want a crowd for witness when I still do not know what my father was doing that night."],
				["thomas", "As you say. But that coat on the peg is his. He never came back up for it, and I never had the heart to move it."],
			],
		},
	},
	{
		"num": "V",
		"title": "The Lead Vault",
		"room": "Below the chapter house · 12:20 a.m.",
		"tint": Color(0.27, 0.20, 0.21),
		"accent": Color(0.88, 0.68, 0.42),
		"intro": [
			["maud", "The lead vault is under the chapter floor. The river has found its way into the stones tonight — the water is over the second step."],
			["cecily", "There is his tin box on the shelf. Father's mark, still on the lid. A receipt, a page of figures, and a letter folded small as a wafer."],
			["tobias", "If you are reading this, Cecily, the window has come down and I have not stayed to explain it. I signed the false receipt for Canon Rooke. I did not take the money, but I took the shame, because he said the parish would lose its chapel rather than have the warden's theft exposed."],
			["tobias", "I broke no glass. I rang the bell and I climbed the west end to lash the frame; the wind took it before I reached the rail. Set all twenty-four lights true and read the last one. I hid the true account in its lead."],
		],
		"choice": {
			"prompt": "The vault water is rising over the third step. Tobias's letter is in Cecily's hand; the lead box can be carried up or left on the shelf.",
			"left": {
				"label": "CARRY THE LETTER UP",
				"desc": "Bring the tin box and the letter into the pane room. The truth belongs beside the glass that hides it.",
			},
			"right": {
				"label": "LEAVE IT IN THE VAULT",
				"desc": "Set the box back on its shelf. Your father chose to be buried under this silence; you did not come to dig him up.",
			},
		},
		"outro": {
			"open": [
				["maud", "I will carry the box. My family put that lie in his hand. The least I can do is keep it dry."],
				["cecily", "Then we climb to the pane room. Twenty-four lights, and the last one is not only glass."],
			],
			"seal": [
				["cecily", "Leave it. The vault has kept his secret nine years; it can keep it one night more."],
				["maud", "The water will not trouble the tin, not yet. But I think he wanted you to read it. Some letters are written to be found even when we are afraid of them."],
			],
		},
	},
	{
		"num": "VI",
		"title": "The Pane Room",
		"room": "At the head of the west end · 1:10 a.m.",
		"tint": Color(0.17, 0.25, 0.32),
		"accent": Color(0.96, 0.80, 0.50),
		"intro": [
			["narrator", "The pane room stands directly behind the great window, a wooden gallery open to the storm. Twenty-three lights glow along the walls; the last lies in nine pieces across the layout table."],
			["thomas", "The tide is past the lower mark. The whole of Hallow Reach will wake to high water, and the chapel west end is the one thing above the street they can see."],
			["maud", "The account agrees to the last pane, Cecily. The ribbon in the twenty-fourth light was cut from your father's own design. When you set it true, it will name the sum and the hand that took it."],
			["tobias", "A window is not a witness unless someone opens the shutters. You have set the panes, Cecily. Now decide what the morning is to see."],
		],
		"choice": {
			"prompt": "The last pane waits in its gap. Outside the open west end the storm is turning east, and the first grey light is showing over the roofs.",
			"left": {
				"label": "REVEAL THE WINDOW",
				"desc": "Open the west doors, read the account aloud and let the parish see the Mercy Light whole — and read what its lead ribbon says.",
			},
			"right": {
				"label": "SEAL THE WINDOW",
				"desc": "Close the west doors and lock the pane room. Keep the restored window and its hidden account for those who already know.",
			},
		},
		"outro": {
			"open": [
				["narrator", "Cecily lifts the latch and throws the west doors wide. The storm has passed; the great window catches the first cold light like a held breath."],
				["thomas", "Look at it! Blue and gold clean through to the cobbles. They can see it from the harbour steps!"],
				["maud", "Then let them read it. Every word in the lead ribbon, and every name in the book. I will stand beside it."],
			],
			"seal": [
				["narrator", "Cecily turns the last pane home with a soft click of lead, then draws the west doors shut and drops the iron bar."],
				["cecily", "It is whole. That is enough for tonight. What the glass remembers can wait for hands that are ready to read it."],
			],
		},
	},
]

const SCENES := [
	{"name": "The Broken Boarding", "line": ["narrator", "The gale has torn the boards from the west window. Rain crosses the nave in long silver threads, and loose panes glint in a crate by the porch."]},
	{"name": "The Red Glove", "line": ["cecily", "A glass-cutter's glove under the bench, stamped T.W. in red ink. He always left it where the light would find it."]},
	{"name": "Nine To A Light", "line": ["thomas", "Nine panes to a light, twenty-four lights to the window. When the great glass came down I gathered what the wind spared."]},
	{"name": "The First Sill", "line": ["cecily", "Eight panes and one gap. Slide them alongside the gap until every pane sits in its own place. Let us begin."]},
	{"name": "The Cutting Bench", "line": ["cecily", "The loft is just as he left it. Grozing pliers, cams of lead, a block of beeswax, and chalk dust silver on the boards."]},
	{"name": "The Charcoal Cartoon", "line": ["narrator", "A full-size drawing of the Mercy Light is pinned above the bench. Every face is tender and particular, as though he had known them all."]},
	{"name": "The Carnauba Stick", "line": ["cecily", "A stick of burnishing wax beside the cartoon, worn to the shape of his thumb. He kept his glass the way other men kept ledgers."]},
	{"name": "Maud's Ledger", "line": ["maud", "Miss Ward? Maud Alder, chapter-house archive. Before you go higher, you should see what the subscription book says about your father."]},
	{"name": "The Subscription Book", "line": ["maud", "Four hundred pounds for a window to the glory of God and the comfort of the poor. Its pages were cut with a straight edge."]},
	{"name": "The Sea-Wall Bills", "line": ["cecily", "Paid to the council for the new sea wall — three hundred and sixty pounds. The same week my father signed for glass."]},
	{"name": "The Missing Receipt", "line": ["maud", "The loose receipt carries his hand exactly. But the ink of the sum sits oddly, as though written over a faint line."]},
	{"name": "The Canon's Desk", "line": ["narrator", "Canon Rooke's desk, swept bare. Only a brass seal and a thin layer of dust, like a held breath."]},
	{"name": "The Bell Rope", "line": ["thomas", "He rang the alarm that night. Six boats came home through the gale because he climbed these stairs when everyone else was staring at broken glass."]},
	{"name": "The Brass Plaque", "line": ["narrator", "IN MEMORY OF THE MERCY LIGHT, SHATTERED BY THE HAND OF ITS MAKER. The letters are cut deep, and polished bright by nine years of fingers."]},
	{"name": "The Hook And The Coat", "line": ["thomas", "His coat has hung on that peg since the storm. I told myself he would come back up for it. He never did."]},
	{"name": "The Hundred Steps", "line": ["cecily", "A hundred and twelve steps to the bell chamber. With every pane I set, the tower seems a little less cold."]},
	{"name": "The Lead Vault", "line": ["narrator", "Under the chapter floor, the river moves through the dark. Rows of lead cames wait in racks like cold books."]},
	{"name": "The Tide Mark", "line": ["maud", "The water is over the third step. If it reaches the shelves we will have to carry the boxes up one at a time."]},
	{"name": "The Tin Box", "line": ["cecily", "His mark on the lid. Inside: a receipt, a page of figures, and a letter folded very small, as if he hoped it might be overlooked."]},
	{"name": "The Last Letter", "line": ["tobias", "I signed the false receipt because Rooke said the parish would lose its chapel. I broke no glass. Set all twenty-four lights true, and the last one will show what was hidden."]},
	{"name": "The Twenty-Four Lights", "line": ["narrator", "Behind the great window, the pane room glows with twenty-three restored lights. The last lies loose in nine pieces on the table, as if waiting."]},
	{"name": "The Upright Frame", "line": ["cecily", "The lead frame is true and square. It wants only the last pane in its place; the catch is warm under my hand."]},
	{"name": "The Storm Turns East", "line": ["thomas", "Hear it? The rain has stopped rattling the slates. The storm is turning east, and the harbour lights are still burning."]},
	{"name": "The Pane Room", "line": ["narrator", "One gap remains in the last light. Beyond the open west end, the roofs of Hallow Reach fade from black to grey, and the morning waits to be let in."]},
]

## Nine-pane starting states for the 24 lights. Each digit is one pane:
## 1..8 are the numbered glass panes, 0 is the empty socket. Row-major order.
## Every board is reachable from the solved state 123456780; PAR_MOVES is
## the true shortest solution length in single-pane slides.
const START_STATES := [
	"413725086", "413725806", "120753846", "412083765",
	"102753846", "530216478", "305146728", "730216548",
	"420516738", "136074582", "346128075", "561423708",
	"734210586", "160372458", "412083657", "168307542",
	"435217086", "578230146", "168274053", "608237514",
	"734156208", "742605318", "728014536", "587236041",
]

const PAR_MOVES := [6, 7, 8, 9, 9, 10, 11, 12, 12, 13, 14, 15, 15, 16, 17, 18, 18, 19, 20, 21, 21, 22, 23, 24]


static func speaker_name(sid: String) -> String:
	if sid == "narrator":
		return "THE PANE ROOM"
	if CHARACTERS.has(sid):
		return str(CHARACTERS[sid]["name"])
	return sid.to_upper()


static func speaker_color(sid: String) -> Color:
	if sid == "narrator":
		return Color(0.82, 0.84, 0.78)
	if CHARACTERS.has(sid):
		return CHARACTERS[sid]["color"]
	return Color(0.9, 0.9, 0.85)


static func chapter(i: int) -> Dictionary:
	return CHAPTERS[clampi(i, 0, CHAPTERS.size() - 1)]


static func scene(ci: int, li: int) -> Dictionary:
	var idx := clampi(ci, 0, CHAPTERS.size() - 1) * LEVELS_PER_CHAPTER + clampi(li, 0, LEVELS_PER_CHAPTER - 1)
	var raw: Dictionary = SCENES[idx]
	return {
		"seed": idx + 1,
		"name": str(raw["name"]),
		"line": raw["line"],
		"start": str(START_STATES[idx]),
		"par": int(PAR_MOVES[idx]),
		"index": idx,
	}


static func scene_global_index(ci: int, li: int) -> int:
	return clampi(ci, 0, CHAPTERS.size() - 1) * LEVELS_PER_CHAPTER + clampi(li, 0, LEVELS_PER_CHAPTER - 1)


static func palette_for(ci: int) -> Dictionary:
	var ch: Dictionary = chapter(ci)
	return {"tint": ch["tint"], "accent": ch["accent"], "index": clampi(ci, 0, CHAPTERS.size() - 1)}

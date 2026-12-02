# Campaign log

Year 1 of a recorded 25-turn run. For each of the four rulers it gives the prompt, the choice and reason from the JSON reply, and the orders sent to the game. Parthia is the human faction and only ends its turns.

## Year 1

### Rome: Lucius Julius Libo

**Prompt:**

> A new year begins, and you are asked what Rome should do about war and peace, and where its army should go.
> 
> Rome is at war with Etruscan League.
> 
> The enemy cities nearest your main army: Velathri (Etruscan League), Ariminum (Etruscan League), Alalia (Etruscan League).
> 
> What you know of the lands around you (as they stood when the campaign began, changed only by what you have been told since): Rome holds Roma, Neapolis, Cosentia, Brundisium. Etruscan League holds Ariminum, Velathri next to your lands. By land the lands of these rulers touch: Macedon and Epirus. By land the lands of these rulers do not touch: Rome and Carthage; Rome and Macedon; Rome and Epirus; Carthage and Macedon; Carthage and Epirus.
> 
> Before you choose, keep in mind:
> How you are, in a choice like this:
> - A defeat does not make you want revenge; you judge coolly.
> - Once you have chosen a war, you hold to it while it can still be won; a war that drags on for years with no battle, or keeps costing you battles, you will end.
> 
> What you know of the places named below:
> - From your own memory, about Velathri: Rome holds Roma, Neapolis, Cosentia in Bruttium and Brundisium in Calabria. Rome is at war with the Etruscan League, which holds Velathri, Ariminum and Alalia on Corsica.
> - From your own memory, about Ariminum: Rome holds Roma, Neapolis, Cosentia in Bruttium and Brundisium in Calabria. Rome is at war with the Etruscan League, which holds Velathri, Ariminum and Alalia on Corsica.
> 
> Two choices this year.
> 
> 1. War and peace (choose one):
> - Declare war on Epirus.
> - Declare war on Syracuse.
> - Declare war on Carthage.
> - No new war and no peace this year.
> - Declare war on Macedon.
> - Seek peace with Etruscan League.
> 
> 2. Your army (choose one):
> - March your army on Velathri (Etruscan League) (about two turns' march).
> - Take Velathri from Etruscan League (about two turns' march).
> - Guard Roma, one of your own cities.
> - Guard Neapolis, one of your own cities.
> - Keep your armies on defense at home this year (no offensive target).
> - Take Ariminum from Etruscan League (about four turns' march).
> 
> Answer in JSON: war_and_peace (one option from list 1, copied exactly), army (one option from list 2, copied exactly), why (one or two sentences, only facts you were told), message (one sentence to the other ruler if your war-and-peace choice sends one, else empty). Your army choice must fit your war-and-peace choice.

**Choice:** No new war and no peace this year. March your army on Velathri (Etruscan League) (about two turns' march).

**Reason:** Rome must press the war against the Etruscan League to secure our borders, but we must not risk a costly engagement immediately.

**Orders sent to the game:** t1 rom_rome march rom_italia_etruria army=5 turns=2

### Carthage: Hannibal

**Prompt:**

> A new year begins, and you are asked what Carthage should do about war and peace, and where its army should go.
> 
> Carthage is at war with Turdetani.
> 
> The enemy cities nearest your main army: Kartuba (Turdetani).
> 
> What you know of the lands around you (as they stood when the campaign began, changed only by what you have been told since): Carthage holds Carthago, Ibossim, Qart Hadasht, Karalis, Lilybaeum. Nova Carthago holds Gadira, Iol next to your lands. Arevaci holds Numantia next to your lands. Edetani holds Arse next to your lands. Libya holds Thapsus next to your lands. By land the lands of these rulers touch: Macedon and Epirus. By land the lands of these rulers do not touch: Rome and Carthage; Rome and Macedon; Rome and Epirus; Carthage and Macedon; Carthage and Epirus.
> 
> Before you choose, keep in mind:
> How you are, in a choice like this:
> - You would rather gamble on a bold war than wait for a sure peace, but you see no glory in a war you cannot reach or win.
> - Once you have chosen a war, you hold to it while it can still be won; a war that drags on for years with no battle, or keeps costing you battles, you will end.
> 
> What you know of the places named below:
> - From your own memory, about Syracusae: Hiero II holds Syracusae and trades with Rome and with Pyrrhus.
> 
> Two choices this year.
> 
> 1. War and peace (choose one):
> - Seek peace with Turdetani.
> - Declare war on Rome.
> - Declare war on Macedon.
> - No new war and no peace this year.
> - Declare war on Arevaci.
> - Declare war on Syracuse.
> - Declare war on Edetani.
> 
> 2. Your army (choose one):
> - March your army on Kartuba (Turdetani) (about 6 turns' march).
> - March your army on Syracusae (Syracuse) (across the sea, about 8 turns' march) - only together with a war on Syracuse.
> - Guard Carthago, one of your own cities.
> - March your army on Arse (Edetani) (about four turns' march) - only together with a war on Edetani.
> - Guard Qart Hadasht, one of your own cities.
> - Take Kartuba from Turdetani (about 6 turns' march).
> - Keep your armies on defense at home this year (no offensive target).
> 
> Answer in JSON: war_and_peace (one option from list 1, copied exactly), army (one option from list 2, copied exactly), why (one or two sentences, only facts you were told), message (one sentence to the other ruler if your war-and-peace choice sends one, else empty). Your army choice must fit your war-and-peace choice.

**Choice:** Declare war on Rome. Guard Carthago, one of your own cities.

**Reason:** Rome is the greatest danger, and I must watch it closely while securing our strongholds. A bold stroke against Rome requires careful preparation, not a rash march.

**Orders sent to the game:** t1 rom_carthage allow_war rom_rome, t1 rom_carthage declare_war rom_rome, t1 rom_carthage block_peace rom_rome, t1 rom_carthage guard rom_africa_zeugitana

### Macedon: Antigonos II Gonatas, son of Demetrius

**Prompt:**

> A new year begins, and you are asked what Macedon should do about war and peace, and where its army should go.
> 
> Macedon is at war with Tylis.
> 
> The enemy cities nearest your main army: Antheia (Tylis).
> 
> What you know of the lands around you (as they stood when the campaign began, changed only by what you have been told since): Macedon holds Pella, Pulpudeva. Epirus holds Apollonia, Larissa next to your lands. Ardiaei holds Epidamnos next to your lands. Odrysian Kingdom holds Odessos next to your lands. Triballi holds Navissos next to your lands. By land the lands of these rulers touch: Macedon and Epirus. By land the lands of these rulers do not touch: Rome and Carthage; Rome and Macedon; Rome and Epirus; Carthage and Macedon; Carthage and Epirus.
> 
> Before you choose, keep in mind:
> How you are, in a choice like this:
> - You would rather gamble on a bold war than wait for a sure peace, but you see no glory in a war you cannot reach or win.
> - You hate waiting; a year spent doing nothing galls you.
> - When an enemy beats your army, you want to strike back.
> 
> What you know of the places named below:
> - Troizen or Antheia or Oraia: a town in the Peloponnese.
> 
> Two choices this year.
> 
> 1. War and peace (choose one):
> - Declare war on Triballi.
> - No new war and no peace this year.
> - Declare war on Odrysian Kingdom.
> - Declare war on Ardiaei.
> - Seek peace with Tylis.
> - Declare war on Epirus.
> - Declare war on Carthage.
> - Declare war on Rome.
> 
> 2. Your army (choose one):
> - March your army on Epidamnos (Ardiaei) (about 8 turns' march) - only together with a war on Ardiaei.
> - Keep your armies on defense at home this year (no offensive target).
> - March your army on Antheia (Tylis) (about five turns' march).
> - Guard Pulpudeva, one of your own cities.
> - March your army on Navissos (Triballi) (about four turns' march) - only together with a war on Triballi.
> - March your army on Larissa (Epirus) (about three turns' march) - only together with a war on Epirus.
> - Guard Pella, one of your own cities.
> - Take Antheia from Tylis (about five turns' march).
> - March your army on Odessos (Odrysian Kingdom) (about five turns' march) - only together with a war on Odrysian Kingdom.
> 
> Answer in JSON: war_and_peace (one option from list 1, copied exactly), army (one option from list 2, copied exactly), why (one or two sentences, only facts you were told), message (one sentence to the other ruler if your war-and-peace choice sends one, else empty). Your army choice must fit your war-and-peace choice.

**Choice:** Seek peace with Tylis. Keep your armies on defense at home this year (no offensive target).

**Reason:** I must not let the current conflict with Tylis drag on, and I need to gather strength after Pyrrhus's blow. A bold charge now would be reckless given my recent losses.

**Orders sent to the game:** t1 rom_macedon allow_peace rom_tylis, t1 rom_macedon make_peace rom_tylis, t1 rom_macedon block_war rom_tylis, t1 rom_macedon hold

### Epirus: Pyrrhus, son of Aeacides

**Prompt:**

> A new year begins, and you are asked what Epirus should do about war and peace, and where its army should go.
> 
> Epirus is at war with Sparta.
> 
> The enemy cities nearest your main army: Sparta (Sparta).
> 
> What you know of the lands around you (as they stood when the campaign began, changed only by what you have been told since): Epirus holds Apollonia, Larissa. Ardiaei holds Epidamnos next to your lands. Athens holds Athenai next to your lands. Macedon holds Pella next to your lands. By land the lands of these rulers touch: Macedon and Epirus. By land the lands of these rulers do not touch: Rome and Carthage; Rome and Macedon; Rome and Epirus; Carthage and Macedon; Carthage and Epirus.
> 
> Before you choose, keep in mind:
> How you are, in a choice like this:
> - You would rather gamble on a bold war than wait for a sure peace, but you see no glory in a war you cannot reach or win.
> - You hate waiting; a year spent doing nothing galls you.
> - You like to have friends among the other rulers.
> 
> What you know of the places named below:
> - From your own memory, about Brundisium: Rome holds Roma, Neapolis, Cosentia in Bruttium and Brundisium in Calabria. Rome is at war with the Etruscan League, which holds Velathri, Ariminum and Alalia on Corsica.
> - From your own memory, about Sparta: Antigonos II Gonatas, son of Demetrius, holds Pella, and Pulpudeva in Thrace. He protects Athens, is allied with Sparta, and is at war with Tylis.
> - From your own memory, about Pella: Antigonos II Gonatas, son of Demetrius, holds Pella, and Pulpudeva in Thrace. He protects Athens, is allied with Sparta, and is at war with Tylis.
> 
> Two choices this year.
> 
> 1. War and peace (choose one):
> - Declare war on Rome.
> - Declare war on Macedon.
> - No new war and no peace this year.
> - Seek peace with Sparta.
> - Declare war on Athens.
> - Declare war on Ardiaei.
> 
> 2. Your army (choose one):
> - March your army on Brundisium (Rome) (across the sea, about three turns' march) - only together with a war on Rome.
> - Take Sparta from Sparta (about 6 turns' march).
> - March your army on Pella (Macedon) (about 7 turns' march) - only together with a war on Macedon.
> - Keep your armies on defense at home this year (no offensive target).
> - March your army on Sparta (Sparta) (about 6 turns' march).
> - March your army on Epidamnos (Ardiaei) (about four turns' march) - only together with a war on Ardiaei.
> - March your army on Athenai (Athens) (about three turns' march) - only together with a war on Athens.
> 
> Answer in JSON: war_and_peace (one option from list 1, copied exactly), army (one option from list 2, copied exactly), why (one or two sentences, only facts you were told), message (one sentence to the other ruler if your war-and-peace choice sends one, else empty). Your army choice must fit your war-and-peace choice.

**Choice:** Seek peace with Sparta. Keep your armies on defense at home this year (no offensive target).

**Reason:** I have little treasury remaining from the western wars, and a protracted war with Sparta risks depleting what little I have left. A year of rest allows me to rebuild before seeking glory again.

**Orders sent to the game:** t1 rom_epirus allow_peace rom_sparta, t1 rom_epirus make_peace rom_sparta, t1 rom_epirus block_war rom_sparta, t1 rom_epirus hold

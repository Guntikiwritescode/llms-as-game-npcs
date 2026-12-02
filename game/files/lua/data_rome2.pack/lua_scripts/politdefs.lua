----------------------------------------------------------------------------------------------------------------------
-- EVENTS
----------------------------------------------------------------------------------------------------------------------
MilitaryVictory = eventDef {
	id = "MilitaryVictory",
}

MilitaryDefeat = eventDef {
	id = "MilitaryDefeat",
}

WarBegin = eventDef {
	id = "WarBegin",

	params = {
		"faction_id",
	},
}

WarEnd = eventDef {
	id = "WarEnd",

	params = {
		"faction_id",
	},
}

CityWon = eventDef {
	id = "CityWon",

	params = {
		"city_id",
	},
}

CityLost = eventDef {
	id = "CityLost",

	params = {
		"city_id",
	},
}

AgentAction = eventDef {
	id = "AgentAction",
}

TradeAgreementSet = eventDef {
	id = "TradeAgreementSet",

	params = {
		"faction_id",	
	},
}

TradeAgreementCancel = eventDef {
	id = "TradeAgreementCancel",

	params = {
		"faction_id",	
	},
}

CultureWon = eventDef {
	id = "CultureWon",

	params = {
		"province_id",
	},
}

CultureLost = eventDef {
	id = "CultureLost",

	params = {
		"province_id",
	},
}

RelationGood = eventDef {
	id = "RelationGood",

	params = {
		"faction_id",	
	},
}

RelationBad = eventDef {
	id = "RelationBad",

	params = {
		"faction_id",	
	},
}

SurplusFoodHave = eventDef {
	id = "SurplusFoodHave",
}

SurplusFoodHaveNot = eventDef {
	id = "SurplusFoodHaveNot",
}

ProvinceWealthy = eventDef {
	id = "ProvinceWealthy",

	params = {
		"province_id",
	},
}

ProvinceWealthyNot = eventDef {
	id = "ProvinceWealthyNot",

	params = {
		"province_id",
	},
}

TaxesLevelAboveAdd = eventDef {
	id = "TaxesLevelAboveAdd",
}

TaxesLevelAboveSub = eventDef {
	id = "TaxesLevelAboveSub",
}

EnemyArmyAdd = eventDef {
	id = "EnemyArmyAdd",
}

EnemyArmySub = eventDef {
	id = "EnemyArmySub",
}

RulingPowerAbove = eventDef {
	id = "RulingPowerAbove",
}

RulingPowerUnder = eventDef {
	id = "RulingPowerUnder",
}

LeaderTraitEvent1 = eventDef {
	id = "LeaderTraitEvent1",
}

LeaderTraitEvent1Not = eventDef {
	id = "LeaderTraitEvent1Not",
}

LeaderTraitEvent2 = eventDef {
	id = "LeaderTraitEvent2",
}

LeaderTraitEvent2Not = eventDef {
	id = "LeaderTraitEvent2Not",
}

PartyLeaderBattleDead = eventDef {
	id = "PartyLeaderBattleDead",

	params = {
		"party_name",
	},
}

PartyGeneralBattleDead = eventDef {
	id = "PartyGeneralBattleDead",

	params = {
		"party_name",
	},
}

PartyGeneralBattleHeroicWin = eventDef {
	id = "PartyGeneralBattleHeroicWin",

	params = {
		"party_name",
	},
}

PartyGeneralBattleNormalWin = eventDef {
	id = "PartyGeneralBattleNormalWin",

	params = {
		"party_name",
	},
}

PartyGeneralBattlePyrrhicWin = eventDef {
	id = "PartyGeneralBattlePyrrhicWin",

	params = {
		"party_name",
	},
}

PartyMemeberSecurePromotion = eventDef {
	id = "PartyMemeberSecurePromotion",

	params = {
		"party_name",
	},
}

ModifierImperiumLevel = eventDef {
	id = "ModifierImperiumLevel",

	params = {
		"level",
	},
}
----------------------------------------------------------------------------------------------------------------------
-- TRAITS
----------------------------------------------------------------------------------------------------------------------

--	ACTION KEYS
--	**************************************
-- 	action_power = +/- value,
-- 	action_support = +/- value,
-- 	action_(min/max) = -/+ value,
--	action_expire = turns count,
--	action_(power/support)_step = +/- value,
--
--	EVENT KEYS
--	**************************************
-- 	action_del_event = {
-- 		action_event_id = event_id,
--	}
--
--	action_if_(exist/not_exist) = {
--		action_event_id = event_id,
--		action_event_for_turns = turns count
--	},
--
-- 	event_expire = turns count
--
--	event_delete_on_execute = true,
--
--	event_unique = true - ignore second event with same id and same params if exist
--
--	event_replace_noparams = true - delete previous events with same id (params no matters)
--
--	event_internal = true - do not expose to users

Militarist = traitDef {
	id = "Militarist",

	eventDefs = {
		MilitaryVictory = inherit(MilitaryVictory) {
			action_support = 2,
			action_max = 10,

			event_expire = 5,
		},

		MilitaryDefeat = inherit(MilitaryDefeat) {
			action_support = -1,
			action_min = -5,

			event_expire = 5,
		},
	},
}

Pacifist = traitDef {
	id = "Pacifist",

	eventDefs = {
		Pacifist = eventDef {
			id = "Pacifist",
			event_internal = true,

			action_if_not_exist = {
				action_event_id = "WarBegin",
				action_support = 15,
			},
		},

		WarBegin = inherit(WarBegin) {
			action_support = -5,
			action_min = -15,

			event_unique = true,
			event_expire = 5,
		},

		WarEnd = inherit(WarEnd) {
			event_delete_on_execute = true,

			action_del_event = {
				action_event_id = "WarBegin",
			},
		},
	},
}

Expansionist = traitDef {
	id = "Expansionist",

	eventDefs = {
		CityWon = inherit(CityWon) {
			action_support = 10,
			action_max = 20,

			event_unique = true,
			event_expire = 5,

			action_del_event = {
				action_event_id = "CityLost",
			},
		},

		CityLost = inherit(CityLost) {
			action_support = -10,
			action_min = -20,

			event_unique = true,
			event_expire = 5,

			action_del_event = {
				action_event_id = "CityWon",
			},
		},
	},
}

Subversive = traitDef {
	id = "Subversive",

	eventDefs = {
		Subversive = eventDef {
			id = "Subversive", 
			event_internal = true,

			action_if_not_exist = {
				action_event_id = "AgentAction",
				action_event_for_turns = 2,

				action_support = -2,

				action_expire = 5,
			},
		},

		AgentAction = inherit(AgentAction) {
			action_support = 1,
			action_max = 4,

			event_expire = 5,
		}
	}
}

Mercantile = traitDef {
	id = "Mercantile",

	eventDefs = {
		TradeAgreementSet = inherit(TradeAgreementSet) {
			action_support = 1,
			action_max = 10,

			event_unique = true,
		},

		TradeAgreementCancel = inherit(TradeAgreementCancel) {
			event_delete_on_execute = true,

			action_del_event = {
				action_event_id = "TradeAgreementSet",
			},
		}

	}
}

Traditionalist = traitDef {
	id = "Traditionalist",

	eventDefs = {
		CultureWon = inherit(CultureWon) {
			action_support = 1,

			event_unique = true,
		},

		CultureLost = inherit(CultureLost) {
			event_delete_on_execute = true,

			action_del_event = {
				action_event_id = "CultureWon",
			},

		},
	},
}

Xenophobe = traitDef {
	id = "Xenophobe",

	eventDefs = {
		CultureLost = inherit(CultureLost) {
			action_support = -1,

			event_unique = true,
		},

		CultureWon = inherit(CultureWon) {
			event_delete_on_execute = true,

			action_del_event = {
				action_event_id = "CultureLost",
			},
		},
	},
}

Diplomat = traitDef {
	id = "Diplomat",

	eventDefs = {
		RelationGood = inherit(RelationGood) {
			action_support = 1,

			event_unique = true,

			action_del_event = {
				action_event_id = "RelationBad",
			},
		},

		RelationBad = inherit(RelationBad) {
			action_support = -1,
			event_unique = true,

			action_del_event = {
				action_event_id = "RelationGood",
			},
		},
	},
}

Agriculturalist = traitDef {
	id = "Agriculturalist ",

	eventDefs = {
		SurplusFoodHave = inherit(SurplusFoodHave) {
			action_support = 5,

			event_unique = true,
		},

		SurplusFoodHaveNot = inherit(SurplusFoodHaveNot) {
			event_delete_on_execute = true,

			action_del_event = {
				action_event_id = "HaveSurplusFood",
			},
		},
	},
}

Mogul = traitDef {
	id = "Mogul",

	eventDefs = {
		ProvinceWealthy = inherit(ProvinceWealthy) {
			action_support = 2,

			event_unique = true,
		},

		ProvinceWealthyNot = inherit(ProvinceWealthyNot) {
			event_delete_on_execute = true,

			action_del_event = {
				action_event_id = "ProvinceWealthy",
			},

		},
	},
}

Populist = traitDef {
	id = "Populist",

	eventDefs = {
		TaxesLevelAboveAdd = inherit(TaxesLevelAboveAdd) {
			action_support = -10,
		},

		TaxesLevelAboveSub = inherit(TaxesLevelAboveSub) {
			event_delete_on_execute = true,

			action_del_event = {
				action_event_id = "TaxesLevelAboveAdd",
			},

		},
	},
}

Patriot = traitDef {
	id = "Patriot",

	eventDefs = {
		EnemyArmyAdd = inherit(EnemyArmyAdd) {
			action_support = -5,
			action_min = -20,
		},

		EnemyArmySub = inherit(EnemyArmySub) {
			event_delete_on_execute = true,

			action_del_event = {
				action_event_id = "EnemyArmyAdd",
			},

		},
	},
}

ThristForPower  = traitDef {
	id = "ThristForPower",

	eventDefs = {
		RulingPowerAbove = inherit(RulingPowerAbove) {
			action_support = -10,

			event_unique = true,
		},

		RulingPowerUnder = inherit(RulingPowerUnder) {
			event_delete_on_execute = true,

			action_del_event = {
				action_event_id = "RulingPowerAbove",
			},

		},
	},
}

----------------------------------------------------------------------------------------------------------------------
-- LEADER TRAITS
----------------------------------------------------------------------------------------------------------------------

LeaderTrait_1  = traitDef {
	id = "LeaderTrait_1",
	type = "leader",

	eventDefs = {
		LeaderTraitEvent1 = inherit(LeaderTraitEvent1) {
			action_support = 5,

			event_unique = true,
		},

		LeaderTraitEvent1Not = inherit(LeaderTraitEvent1Not) {
			event_delete_on_execute = true,

			action_del_event = {
				action_event_id = "LeaderTraitEvent1",
			},

		},
	},
}

LeaderTrait_2  = traitDef {
	id = "LeaderTrait_2",
	type = "leader",

	eventDefs = {
		LeaderTraitEvent2 = inherit(LeaderTraitEvent2) {
			action_support = 7,

			event_unique = true,
		},

		LeaderTraitEvent2Not = inherit(LeaderTraitEvent2Not) {
			event_delete_on_execute = true,

			action_del_event = {
				action_event_id = "LeaderTraitEvent2",
			},

		},
	},
}

----------------------------------------------------------------------------------------------------------------------
-- GLOBAL TRAIT
----------------------------------------------------------------------------------------------------------------------

GlobalTrait = traitDef {
	id = "GlobalTrait",
	type = "global",

 	eventDefs = {
 		-- MODIFIERS for all parties
		ModifierImperiumLevel = inherit(ModifierImperiumLevel) {
			action_per_level = {
				["1"] = { action_support =  20,	action_expire = 1 },
				["2"] = { action_support =  10,	action_expire = 1 },
				["3"] = { action_support =  5,	action_expire = 1 },
				["4"] = { action_support =  0,	action_expire = 1 },
				["5"] = { action_support = -5,	action_expire = 1 },
				["6"] = { action_support = -10,	action_expire = 1 },
				["7"] = { action_support = -20,	action_expire = 1 },
				["8"] = { action_support = -30,	action_expire = 1 },
			},
			
			event_unique = true,
			event_replace_noparams = true,
		},

 		-- EVENTS with patrty_id param
		PartyLeaderBattleDead = inherit(PartyLeaderBattleDead) {
			action_per_party = {
				own_party = {
					action_support = -20,
					action_support_step = 2,
				},
			},
			event_delete_on_execute = true,
		},

		PartyGeneralBattleDead = inherit(PartyGeneralBattleDead) {
			action_per_party = {
				own_party = {
					action_support = -10,
					action_support_step = 2,
				},
			},
			event_delete_on_execute = true,
		},

		PartyGeneralBattleHeroicWin = inherit(PartyGeneralBattleHeroicWin) {
			action_per_party = {
				own_party = {
					action_support = 5,
					action_expire = 5,
				},
			},
			event_delete_on_execute = true,
		},

		PartyGeneralBattleNormalWin = inherit(PartyGeneralBattleNormalWin) {
			action_per_party = {
				own_party = {
					action_support = 2,
					action_expire = 5,
				},
			},
			event_delete_on_execute = true,
		},

		PartyGeneralBattlePyrrhicWin = inherit(PartyGeneralBattlePyrrhicWin) {
			action_per_party = {
				own_party = {
					action_support = 3,
					action_expire = 5,
				},
			},
			event_delete_on_execute = true,
		},

		PartyMemeberSecurePromotion = inherit(PartyMemeberSecurePromotion) {
			action_per_party = {
				own_party = {
					action_support = 10,
				},

				other_party = {
					action_support = -5,
				},
			},
			event_expire = 5,
		},
	},
}

POLIT.printl("POLITICAL DEFS - loaded.")
POLIT_TRAITS_DEFS = {
--#####################################################
--polit_trait_militarist
--#####################################################
  polit_trait_militarist = {
    antitraits = { "polit_trait_pacifist" },
    cap_per_turn = 6,
    events = {
      FactionBattleVictory = {
        modifier = {
          start = 2,
          delta = 0,
          limit = 0,
          turns = 3,
        }
      },
    },
  },
--#####################################################
--polit_trait_pacifist
--#####################################################    
  polit_trait_pacifist = {
    antitraits = { "polit_trait_militarist", "polit_trait_expansionist" },
    cap = -15,
    evaluate = function(faction, party_id)
      local loyalty_per_faction = -5
      return loyalty_per_faction * faction:num_factions_in_war_with()
    end,
  },
--#####################################################
--polit_trait_expansionist
--#####################################################
  polit_trait_expansionist = {
    antitraits = { "polit_trait_pacifist" },
    cap_per_turn = 10,
    events = {
      GarrisonOccupiedEvent = {
        modifier = {
          start = 5,
          delta = 0,
          limit = 0,
          turns = 2,
        }
      },
    },
  },
--#####################################################
--polit_trait_subversive
--#####################################################
  polit_trait_subversive = {
    cap_per_turn = 4,
    modifier = {
      start = 1,
      delta = 0,
      limit = 0,
      turns = 5,
    },
    events = {
      CharacterCharacterTargetAction = {},
      CharacterGarrisonTargetAction = {},
    },
  },
--#####################################################
--polit_trait_mercantile
--#####################################################
  polit_trait_mercantile = {
  	antitraits = { "polit_trait_xenophile" },
    cap = 10,
    evaluate = function(faction, party_id)
      local loyalty_per_faction = 1
      return loyalty_per_faction * faction:num_trade_agreements()
    end,
  },
--#####################################################
--polit_trait_traditionalist
--#####################################################
  polit_trait_traditionalist = {
    antitraits = { "polit_trait_bigot" },
    evaluate = function(faction, party_id)
      local loyalty_per_province = 1

      local num_player_culture_dominant_provinces = 0
      local state_religion = faction:state_religion()
      local province_religion_map = POLIT.faction_province_to_dominant_religion(faction)
      for _, v in pairs(province_religion_map) do
        if v == state_religion then
          num_player_culture_dominant_provinces = num_player_culture_dominant_provinces + 1
        end
      end

      return loyalty_per_province * num_player_culture_dominant_provinces
    end,
  },
--#####################################################
--polit_trait_bigot
--#####################################################
  polit_trait_bigot = {
    antitraits = { "polit_trait_traditionalist" },
    evaluate = function(faction, party_id)
      local loyalty_per_province = -1

      local num_player_culture_non_dominant_provinces = 0
      local state_religion = faction:state_religion()
      local province_religion_map = POLIT.faction_province_to_dominant_religion(faction)
      for _, v in pairs(province_religion_map) do
        if v ~= state_religion then
          num_player_culture_non_dominant_provinces = num_player_culture_non_dominant_provinces + 1
        end
      end

      return loyalty_per_province * num_player_culture_non_dominant_provinces
    end,
  },
--#####################################################
--polit_trait_diplomat
--#####################################################
  polit_trait_diplomat = {
    evaluate = function(faction, party_id)
      local add_relation = 100
      local sub_relation = -100
      local loyalty_mod_add = 1
      local loyalty_mod_sub = -1
      
      local res = 0
      local faction_attitudes = faction:faction_attitudes()
      for k, v in pairs(faction_attitudes) do
        if v >= add_relation then
          res = res + loyalty_mod_add
        elseif v <= sub_relation then
          res = res + loyalty_mod_sub
        end
      end

      return res
    end,
  },
--#####################################################
--polit_trait_agriculturalist
--#####################################################
  polit_trait_agriculturalist = {
    evaluate = function(faction, party_id)
      local loyalty_for_food_surplus = 5
      
      if faction:total_food() > 0 then
        return loyalty_for_food_surplus
      end
      return 0
    end,
  },
--#####################################################
--polit_trait_mogul
--#####################################################
  polit_trait_mogul = {
    --is_applicable = function() return true end,
    evaluate = function(faction, party_id)
      local loyalty_per_province_wealth = 2
      local province_min_wealth_required = 5000

      local province_wealth_map = POLIT.faction_province_to_wealth(faction)
      
      local res = 0
      for k, v in pairs(province_wealth_map) do
        if v >= province_min_wealth_required then
          res = res + loyalty_per_province_wealth
        end
      end

      return res
    end,
  },
--#####################################################
--polit_trait_populist
--#####################################################
  polit_trait_populist = {
    evaluate = function(faction, party_id)
      local loyalty_mod_per_tax_level_above_avarage = -10
      local avarage_tax_level = 2

      local tax_category = faction:tax_category()
      if tax_category > avarage_tax_level then
        return (tax_category - avarage_tax_level) * loyalty_mod_per_tax_level_above_avarage
      end

      return 0
    end,
  },
--#####################################################
--polit_trait_patriot
--#####################################################
  polit_trait_patriot = {
    cap = -20,
    evaluate = function(faction, party_id)
      local loyalty_per_army = -5
      return faction:num_enemy_trespassing_armies() * loyalty_per_army
    end,
  },
--#####################################################
--polit_trait_thirst_for_power
--#####################################################
  polit_trait_thirst_for_power = {
    evaluate = function(faction, party_id)
      local loyalty_for_lower_influence = -10
      
      local parties = faction:politics():get_parties()
      if not parties or #parties == 0 then
        out.ting("WARNING: parties size in polit_trait_thirst_for_power.evaluate() is 0")
        return 0
      end

      local ruling_party = parties[1]
      if not ruling_party then
        out.ting("WARNING: ruling party in polit_trait_thirst_for_power.evaluate() is nil")
        return 0
      end
     
      if party_id == ruling_party.name then
        return 0
      end

      for k, v in pairs(parties) do
        if party_id == v.name then
          if v.power < ruling_party.power then
            return loyalty_for_lower_influence
          end
          break
        end
      end

      return 0 
    end,
  },
  
-- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
--
--          polit traits like/dislike culture(s)/subculture(s)    
--
-- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

--#####################################################
--polit_trait_likes_barbarians
--#####################################################
  polit_trait_likes_barbarians = {
    antitraits = { "polit_trait_hates_barbarians", "polit_trait_xenophobe", "polit_trait_xenophile" },
    cap = 10,

    is_applicable = function(faction)
      if faction:model():campaign_name("main_greek") or faction:model():campaign_name("main_invasion")  then
        return false
      end
      
      return true
    end,

    evaluate = function(faction, party_id)
      local culture_id = "rom_Barbarian"
      local loyalty_per_faction = 2

      return loyalty_per_faction * POLIT.treaty_details_get_factions_count(faction:treaty_details(), culture_id)
    end,
  },
--#####################################################
--polit_trait_likes_easterners
--#####################################################
  polit_trait_likes_easterners = {
    antitraits = { "polit_trait_hates_easterners", "polit_trait_xenophobe", "polit_trait_xenophile" },
    cap = 10,

    is_applicable = function(faction)
      if faction:model():campaign_name("main_greek") or faction:model():campaign_name("main_invasion") then
        return false
      end
      
      return true
    end,

    evaluate = function(faction, party_id)
      local culture_id = "rom_Eastern"
      local loyalty_per_faction = 2

      return loyalty_per_faction * POLIT.treaty_details_get_factions_count(faction:treaty_details(), culture_id)
    end,
  },
--#####################################################
--polit_trait_likes_greeks
--#####################################################
  polit_trait_likes_greeks = {
    antitraits = { "polit_trait_hates_greeks", "polit_trait_xenophobe", "polit_trait_xenophile" },
    cap = 10,
    
    is_applicable = function(faction)
      if faction:model():campaign_name("main_3c") or faction:model():campaign_name("main_greek") or faction:model():campaign_name("main_invasion") then
        return false
      end

      return true
    end,

    evaluate = function(faction, party_id)
      local culture_id = "rom_Hellenistic"
      local loyalty_per_faction = 2

      return loyalty_per_faction * POLIT.treaty_details_get_factions_count(faction:treaty_details(), culture_id)
    end,
  },
--#####################################################
--polit_trait_likes_romans
--#####################################################
  polit_trait_likes_romans = {
    antitraits = { "polit_trait_hates_romans", "polit_trait_xenophobe", "polit_trait_xenophile" },
    cap = 10,

    is_applicable = function(faction)
      if faction:model():campaign_name("main_greek") or faction:culture() == "rom_Roman" or faction:model():campaign_name("main_invasion") then
        return false
      end
      
      return true
    end,

    evaluate = function(faction, party_id)
      local culture_id = "rom_Roman"
      local loyalty_per_treaty = 2

      return loyalty_per_treaty * POLIT.treaty_details_get_treaties_count(faction:treaty_details(), culture_id)
    end,
  },


--#####################################################
--polit_trait_hates_barbarians
--#####################################################
  polit_trait_hates_barbarians = {
    antitraits = { "polit_trait_likes_barbarians", "polit_trait_xenophile", "polit_trait_xenophobe" },
    cap = -10,

    is_applicable = function(faction)
      if faction:model():campaign_name("main_greek") or faction:model():campaign_name("main_invasion") then
        return false
      end
      
      return true
    end,

    evaluate = function(faction, party_id)
      local culture_id = "rom_Barbarian"
      local loyalty_per_faction = -2

      return loyalty_per_faction * POLIT.treaty_details_get_factions_count(faction:treaty_details(), culture_id)
    end,
  },
--#####################################################
--polit_trait_hates_easterners
--#####################################################
  polit_trait_hates_easterners = {
    antitraits = { "polit_trait_likes_easterners", "polit_trait_xenophile", "polit_trait_xenophobe" },
    cap = -10,

    is_applicable = function(faction)
      if faction:model():campaign_name("main_greek") or faction:model():campaign_name("main_invasion") then
        return false
      end
      
      return true
    end,

    evaluate = function(faction, party_id)
      local culture_id = "rom_Eastern"
      local loyalty_per_faction = -2

      return loyalty_per_faction * POLIT.treaty_details_get_factions_count(faction:treaty_details(), culture_id)
    end,
  },
--#####################################################
--polit_trait_hates_greeks
--#####################################################
  polit_trait_hates_greeks = {
    antitraits = { "polit_trait_likes_greeks", "polit_trait_xenophile", "polit_trait_xenophobe" },
    cap = -10,

    is_applicable = function(faction)
      if faction:model():campaign_name("main_3c") or faction:model():campaign_name("main_greek") or faction:culture() == "rom_Hellenistic" or faction:model():campaign_name("main_invasion") then
        return false
      end
      
      return true
    end,

    evaluate = function(faction, party_id)
      local culture_id = "rom_Hellenistic"
      local loyalty_per_faction = -2

      return loyalty_per_faction * POLIT.treaty_details_get_factions_count(faction:treaty_details(), culture_id)
    end,
  },
--#####################################################
--polit_trait_hates_romans
--#####################################################
  polit_trait_hates_romans = {
    antitraits = { "polit_trait_likes_romans", "polit_trait_xenophile", "polit_trait_xenophobe" },
    cap = -10,

    is_applicable = function(faction)
      if faction:model():campaign_name("main_greek") or faction:culture() == "rom_Roman" or faction:model():campaign_name("main_invasion") then
        return false
      end
      
      return true
    end,

    evaluate = function(faction, party_id)
      local culture_id = "rom_Roman"
      local loyalty_per_treaty = -2

      return loyalty_per_treaty * POLIT.treaty_details_get_treaties_count(faction:treaty_details(), culture_id)
    end,
  },

--#####################################################
--polit_trait_xenophobe
--#####################################################
  polit_trait_xenophobe = {
    antitraits = { "polit_trait_xenophile", "polit_trait_likes_romans", "polit_trait_likes_greeks", "polit_trait_likes_easterners", "polit_trait_likes_barbarians", "polit_trait_hates_barbarians", "polit_trait_hates_easterners", "polit_trait_hates_greeks", "polit_trait_hates_romans"},
    cap = -10,
    evaluate = function(faction, party_id)
      local loyalty_per_faction = -2

      return loyalty_per_faction * POLIT.treaty_details_get_factions_count(faction:treaty_details(), nil)
    end,
  },
--#####################################################
--polit_trait_xenophile
--#####################################################
  polit_trait_xenophile = {
    antitraits = { "polit_trait_xenophobe", "polit_trait_mercantile", "polit_trait_hates_barbarians", "polit_trait_hates_easterners", "polit_trait_hates_greeks", "polit_trait_hates_romans", "polit_trait_likes_romans", "polit_trait_likes_greeks", "polit_trait_likes_easterners", "polit_trait_likes_barbarians" },
    cap = 10,
    evaluate = function(faction, party_id)
      local loyalty_per_faction = 2

      return loyalty_per_faction * POLIT.treaty_details_get_factions_count(faction:treaty_details(), nil)
    end,
  },

-- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
--
--          common polit traits
--
-- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

--#####################################################
--polit_trait_common_party_leader_dies_in_battle
--#####################################################
  polit_trait_common_party_leader_dies_in_battle = {
    is_common = true,
    modifier = {
      start = -30,
      delta = 3,
      limit = 0,
      turns = 10,
    },
    events = {
      CharacterGeneralDiedInBattle = {
        condition = function(context, party_id)
          local char_party_id, is_leader = context:character():get_political_party_id()

          --out.ting("CharacterGeneralDiedInBattle: " .. context:character():faction():name() .. " ->".. context:character():get_forename() .. ", party = " .. tostring(char_party_id) .. ", is_leader = " .. tostring(is_leader))
          return char_party_id == party_id and is_leader
        end,
      },
    },
  },
--#####################################################
--polit_trait_common_general_dies_in_battle
--#####################################################
  polit_trait_common_general_dies_in_battle = {
    is_common = true,
    modifier = {
      start = -15,
      delta = 3,
      limit = 0,
      turns = 5,
    },
    events = {
      CharacterGeneralDiedInBattle = {
        condition = function(context, party_id)
          local char_party_id, is_leader = context:character():get_political_party_id()

          --out.ting("CharacterGeneralDiedInBattle: " .. context:character():faction():name() .. " ->".. context:character():get_forename() .. ", party = " .. tostring(char_party_id) .. ", is_leader = " .. tostring(is_leader))
          return char_party_id == party_id and not is_leader
        end,
      },
    },
  },
--#####################################################
--polit_trait_common_general_is_sitting_idle
--#####################################################
--  polit_trait_common_general_is_sitting_idle = {
--    is_common = true,
--    evaluate = function(faction, party_id)
--      local min_turns = 10
--      local loyalty_mod_per_general = -5
--
--      local military_force_list = faction:military_force_list()
--      local num_military_forces = military_force_list:num_items()
--      if num_military_forces == 0 then
--        return 0 
--      end
      --
--      local res = 0
--      for i = 0, num_military_forces - 1 do
--        local military_force = military_force_list:item_at(i)
--        if military_force:has_general() then
--          local general = military_force:general_character()
--          if general:turns_without_battle_in_home_lands() >= min_turns then
--            local char_party_id, is_leader = general:get_political_party_id()
--            if char_party_id == party_id then
--              res = res + 1
--            end
--          end
--        end
--      end
--
--      return res * loyalty_mod_per_general
--    end,
--  },
--#####################################################
--polit_trait_common_general_wins_a_battle
--#####################################################
  polit_trait_common_general_wins_a_battle = {
    is_common = true,
    modifier_heroic_victory = {
      start = 5,
      delta = 0,
      limit = 0,
      turns = 5,
    },
    modifier_close_victory = {
      start = 2,
      delta = 0,
      limit = 0,
      turns = 5,
    },
    modifier_decisive_victory = {
      start = 2,
      delta = 0,
      limit = 0,
      turns = 5,
    },
    modifier_pyrrhic_victory = {
      start = 3,
      delta = 0,
      limit = 0,
      turns = 5,
    },

    modifier = function(context, party_id, trait)
      local model = context:character():model()
      local pending_battle = model:pending_battle()
      local key = "modifier_" .. pending_battle:attacker_battle_result()
      if trait[key] then
        --out.ting(key .. " applied")
        return trait[key]
      end
      
      key = "modifier_" .. pending_battle:defender_battle_result()
      if trait[key] then
        --out.ting(key .. " applied")
        return trait[key]
      end

      out.ting("polit_trait_common_general_wins_a_battle: victory type not found")
      return nil
    end,
    condition = function(context, party_id)
      local character = context:character()
      local char_party_id, is_leader = character:get_political_party_id()
      local won_battle = character:won_battle()
      --out.ting("polit_trait_common_general_wins_a_battle condition check: " .. context:character():faction():name() .. " ->".. context:character():get_forename() .. ", party = " .. tostring(char_party_id) .. ", won_battle = " .. tostring(won_battle))
      return char_party_id == party_id and won_battle
    end,
    events = {
      CharacterGeneralDiedInBattle = {},
      CharacterCompletedBattle = {},
      CharacterParticipatedAsSecondaryGeneralInBattle = {},
    },
  },

--#####################################################
--polit_trait_common_imperium_level
--#####################################################
  polit_trait_common_imperium_level = {
    is_common = true,
    evaluate = function(faction, party_id)
      local loyalty_mod_per_imperium_level_default = {
        30,
        25,
        20,
        10,
        0,
        -5,
        -10,
        -15
      }

      local loyalty_mod_per_imperium_level_invasion = {
		20,
        10,
        0,
        -5,
        -10,
        -15
      }

      local loyalty_mod_per_imperium_level = loyalty_mod_per_imperium_level_default
      if faction:model():campaign_name("main_invasion") then
        loyalty_mod_per_imperium_level = loyalty_mod_per_imperium_level_invasion
      end

      local imperium_level = faction:imperium_level() + 1
      if imperium_level > #loyalty_mod_per_imperium_level then
        imperium_level = #loyalty_mod_per_imperium_level
      end

      return loyalty_mod_per_imperium_level[imperium_level]
    end,
  },
--#####################################################
--polit_trait_common_won_civil_war
--#####################################################
  polit_trait_common_won_civil_war = {
    is_common = true,
    modifier = {
      start = 60,
      delta = -2,
      limit = 0,
      turns = 30,
    },
    events = {
      FactionCivilWarEnd = {}
    },
  },
--#####################################################
--polit_trait_common_overcame_secession
--#####################################################
  polit_trait_common_overcame_secession = {
    is_common = true,
    modifier = {
      start = 40,
      delta = -2,
      limit = 0,
      turns = 20,
    },
    events = {
      FactionSecessionEnd = {}
    },
  },
--#####################################################
--polit_trait_common_government_type
--#####################################################
  polit_trait_common_government_type = {
    is_common = true,
    evaluate = function(faction, party_id)
      -- handled by effect_bundle (z_faction)
      return 0
    end,
  },
--#####################################################
--polit_trait_common_reforming_a_government
--#####################################################
  polit_trait_common_reforming_a_government = {
    is_common = true,
    modifier_empire = {
      start = -30,
      delta = 3,
      limit = 0,
      turns = 10,
    },
    modifier_other = {
      start = -20,
      delta = 2,
      limit = 0,
      turns = 10,
    },
    tooltip_params = function(self, faction, tbl_optional)
      return tbl_optional and tbl_optional.government_type and tbl_optional.government_type == 1 and self.modifier_empire or self.modifier_other
    end,
    modifier = function(context, party_id, self)
      local faction = context:faction()
      return faction:politics():get_current_politics_government_type() == 1 and self.modifier_empire or self.modifier_other
    end,
    events = {
      FactionPoliticsGovernmentTypeChanged = {}
    },
  },
--#####################################################
--polit_trait_common_difficulty_level
--#####################################################
  polit_trait_common_difficulty_level = {
    is_common = true,
    evaluate = function(faction, party_id)
      local loyalty_mod_per_difficulty = {
        10,   -- easy (1)
        0,    -- normal (0)
        -15,  -- hard (-1)
        -25,  -- very hard (-2)
        -25,  -- legendary (-3)
      }
      return loyalty_mod_per_difficulty[2 - faction:difficulty_level()] or 0
    end,
  },
}

-- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
--
--          POLITICAL ACTIONS
--
-- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

POLIT_ACTION_DEFS = {

--#####################################################
--polit_action_assassinate
--#####################################################
  polit_action_assassinate = {

    modifier_targeted_party_member_party = {
      start = -5,
      delta = 0,
      limit = 0,
      turns = 2,
    },
    
    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local result = {}
      local pref = "modifier_target_party_"
      for k,v in pairs( self.modifier_targeted_party_member_party) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local target_character = context:character()
      local char_party_id, is_leader = target_character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end

      local result = {}

      result[char_party_id] = self.modifier_targeted_party_member_party
      
      return result
    end,

    events = {
      CharacterPoliticalAssassination = {},
    },
  },

--#####################################################
--polit_action_get_into_position
--#####################################################
  polit_action_get_into_position = {
    modifier_dot = {
      start = -2,
      delta = 0,
      limit = 0,
      turns = 2,
    },

    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local char_party_id, is_leader = character:get_political_party_id()
      if char_party_id ~= parties[1].name then
        -- when selected non ruling party member
        -- his loyalty is handled by cursus honorum trait level effects
        return {}
      end

      local result = {}
      local pref = "modifier_other_parties_"
      for k,v in pairs(self.modifier_dot) do
        result[pref..k] = v
      end

      return result
    end,
    
    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local character = context:character()
      local char_party_id, is_leader = character:get_political_party_id()
      
      if char_party_id ~= parties[1].name then
        -- when selected non ruling party member
        -- his loyalty is handled by cursus honorum trait level effects
        return
      end

      -- if action target is ruling party member add some dot
      local result = {}
      for i = 2, #parties do
        result[parties[i].name] = self.modifier_dot
      end
      return result
    end,

    events = {
      CharacterPoliticalPromotion = {},
    },
  },

--#####################################################
--polit_action_bribe
--#####################################################
  polit_action_bribe = {
    modifier_dot = {
      start = -10,
      delta = 0,
      limit = 0,
      turns = 5,
    },

    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local char_party_id, is_leader = character:get_political_party_id()
      local result = {}
      local pref = "modifier_target_party_"
      for k,v in pairs(self.modifier_dot) do
        result[pref..k] = v
      end

      return result
    end,
    
    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local character = context:character()
      local char_party_id, is_leader = character:get_political_party_id()
      
      local result = {}
      result[char_party_id] = self.modifier_dot
      return result
    end,

    events = {
      CharacterPoliticalBribe = {},
    },
  },

----#####################################################
----polit_action_adopt
----#####################################################
--  polit_action_adopt = {
--    modifier_dot = {
--      start = -10,
--      delta = 0,
--      limit = 0,
--      turns = 5,
--    },
--
--    tooltip_params = function(self, character)
--      
--      local parties = character:faction():politics():get_parties()
--      local num_parties = #parties
--      if not parties or #parties == 0 then
--        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
--        return {}
--      end
--
--      local char_party_id, is_leader = character:get_political_party_id()
--      local result = {}
--      local pref = "modifier_target_party_"
--      for k,v in pairs(self.modifier_dot) do
--        result[pref..k] = v
--      end
--
--      return result
--    end,
--    
--    get_modifiers = function(self, event_id, context, faction)
--      local parties = faction:politics():get_parties()
--      local num_parties = #parties
--      if not parties or #parties == 0 then
--        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
--        return
--      end
--
--      local character = context:character()
--      local char_party_id, is_leader = character:get_political_party_id()
--      
--      local result = {}
--      result[char_party_id] = self.modifier_dot
--      return result
--    end,
--
--    events = {
--      CharacterPoliticalAdoption = {},
--    },
--  },
--#####################################################
--polit_action_embezzle_funds
--#####################################################
  polit_action_embezzle_funds = {
    modifier_dot = {
      start = -3,
      delta = 0,
      limit = 0,
      turns = 4,
    },

    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local char_party_id, is_leader = character:get_political_party_id()
      if char_party_id ~= parties[1].name then
        return {}
      end

      local result = {}
      local pref = "modifier_other_parties_"
      for k,v in pairs(self.modifier_dot) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local character = context:character()
      local char_party_id, is_leader = character:get_political_party_id()
      
      if char_party_id ~= parties[1].name then 
        return
      end

      -- if action target is ruling party member add some dot
      local result = {}
      for i = 2, #parties do
        result[parties[i].name] = self.modifier_dot
      end
      return result
    end,

    events = {
      CharacterPoliticalEmbezzleFunds = {},
    },
  },
--#####################################################
--polit_action_organize_games
--#####################################################
  polit_action_organize_games = {

    -- when selected non ruling party member
    -- modifier will be applied only for his party
    modifier_non_ruling_party_member_party = {
      start = 5,
      delta = 0,
      limit = 0,
      turns = 5,
    },
    -- when selected ruling party member
    -- modifier will be applied for other parties
    modifier_ruling_party_member_other_parties = {
      start = -2,
      delta = 0,
      limit = 0,
      turns = 5,
    },

    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local char_party_id, is_leader = character:get_political_party_id()
      
      local result = {}
      if char_party_id ~= parties[1].name then
        local pref = "modifier_target_party_"
        for k,v in pairs( self.modifier_non_ruling_party_member_party) do
          result[pref..k] = v
        end
      else
        local pref = "modifier_other_parties_"
        for k,v in pairs( self.modifier_ruling_party_member_other_parties) do
          result[pref..k] = v
        end
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local character = context:character()
      local char_party_id, is_leader = character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end
      
      local result = {}

      if char_party_id ~= parties[1].name then
        -- when selected non ruling party member
        -- modifier will be applied only for his party
        result[char_party_id] = self.modifier_non_ruling_party_member_party
      else
        -- when selected ruling party member
        -- modifier will be applied for other parties
        for i = 2, #parties do
          result[parties[i].name] = self.modifier_ruling_party_member_other_parties
        end
      end
      return result
    end,

    events = {
      CharacterPoliticalOrganizeGames = {},
    },
  },
--#####################################################
--polit_action_send_emissary
--#####################################################
  polit_action_send_emissary = {

    -- when selected non ruling party member
    -- modifier will be applied only for his party
    modifier_non_ruling_party_member_party = {
      start = 5,
      delta = 0,
      limit = 0,
      turns = 5,
    },
    -- when selected ruling party member
    -- modifier will be applied for other parties
    modifier_ruling_party_member_other_parties = {
      start = -2,
      delta = 0,
      limit = 0,
      turns = 5,
    },

    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local char_party_id, is_leader = character:get_political_party_id()
      
      local result = {}
      if char_party_id ~= parties[1].name then
        local pref = "modifier_target_party_"
        for k,v in pairs( self.modifier_non_ruling_party_member_party) do
          result[pref..k] = v
        end
      else
        local pref = "modifier_other_parties_"
        for k,v in pairs( self.modifier_ruling_party_member_other_parties) do
          result[pref..k] = v
        end
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local character = context:character()
      local char_party_id, is_leader = character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end
      
      local result = {}

      if char_party_id ~= parties[1].name then
        -- when selected non ruling party member
        -- modifier will be applied only for his party
        result[char_party_id] = self.modifier_non_ruling_party_member_party
      else
        -- when selected ruling party member
        -- modifier will be applied for other parties
        for i = 2, #parties do
          result[parties[i].name] = self.modifier_ruling_party_member_other_parties
        end
      end
      return result
    end,

    events = {
      CharacterPoliticalSendEmissary = {},
    },
  },
--#####################################################
--polit_action_send_diplomat
--#####################################################
  polit_action_send_diplomat = {

    -- when selected non ruling party member
    -- modifier will be applied only for his party
    modifier_non_ruling_party_member_party = {
      start = 5,
      delta = 0,
      limit = 0,
      turns = 4,
    },
    -- when selected ruling party member
    -- modifier will be applied for other parties
    modifier_ruling_party_member_other_parties = {
      start = -2,
      delta = 0,
      limit = 0,
      turns = 4,
    },

    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local char_party_id, is_leader = character:get_political_party_id()
      
      local result = {}
      if char_party_id ~= parties[1].name then
        local pref = "modifier_target_party_"
        for k,v in pairs( self.modifier_non_ruling_party_member_party) do
          result[pref..k] = v
        end
      else
        local pref = "modifier_other_parties_"
        for k,v in pairs( self.modifier_ruling_party_member_other_parties) do
          result[pref..k] = v
        end
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local character = context:character()
      local char_party_id, is_leader = character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end
      
      local result = {}

      if char_party_id ~= parties[1].name then
        -- when selected non ruling party member
        -- modifier will be applied only for his party
        result[char_party_id] = self.modifier_non_ruling_party_member_party
      else
        -- when selected ruling party member
        -- modifier will be applied for other parties
        for i = 2, #parties do
          result[parties[i].name] = self.modifier_ruling_party_member_other_parties
        end
      end
      return result
    end,

    events = {
      CharacterPoliticalSendDiplomat = {},
    },
  },

--#####################################################
--polit_action_send_gift
--#####################################################
  polit_action_send_gift = {

    modifier_targeted_party_member_party = {
      start = 2,
      delta = 0,
      limit = 0,
      turns = 4,
    },
    
    tooltip_params = function(self, character)
      
      local result = {}
      local pref = "modifier_target_party_"
      for k,v in pairs( self.modifier_targeted_party_member_party) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local target_character = context:target_character()
      local char_party_id, is_leader = target_character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end

      local result = {}

      result[char_party_id] = self.modifier_targeted_party_member_party
      
      return result
    end,

    events = {
      CharacterPoliticalSendGift = {},
    },
  },

--#####################################################
--polit_action_divorce
--#####################################################
  polit_action_divorce = {

    modifier_targeted_party_member_party = {
      start = -10,
      delta = 0,
      limit = 0,
      turns = 4,
    },
    
    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      if not character:has_spouse() then
        return {}
      end

      local char_party_id, is_leader = character:spouse():get_political_party_id()
      if char_party_id == "" then
        return {}
      end

      if char_party_id == parties[1].name then
        return {}
      end

      local result = {}
      local pref = "modifier_target_party_"
      for k,v in pairs( self.modifier_targeted_party_member_party) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local target_character = context:spouse()
      local char_party_id, is_leader = target_character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end

      local result = {}

      result[char_party_id] = self.modifier_targeted_party_member_party
      
      return result
    end,

    events = {
      CharacterPoliticalDivorce = {},
    },
  },


--#####################################################
--polit_action_praise
--#####################################################
  polit_action_praise = {

    modifier_targeted_party_member_party = {
      start = 3,
      delta = 0,
      limit = 0,
      turns = 3,
    },
    
    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local result = {}
      local pref = "modifier_target_party_"
      for k,v in pairs( self.modifier_targeted_party_member_party) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local target_character = context:target_character()
      local char_party_id, is_leader = target_character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end

      local result = {}

      result[char_party_id] = self.modifier_targeted_party_member_party
      
      return result
    end,

    events = {
      CharacterPoliticalPraise = {},
    },
  },


--#####################################################
--polit_action_flirt
--#####################################################
  polit_action_flirt = {

    modifier_targeted_party_member_party = {
      start = 2,
      delta = 0,
      limit = 0,
      turns = 2,
    },
    
    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local result = {}
      local pref = "modifier_target_party_"
      for k,v in pairs( self.modifier_targeted_party_member_party) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local target_character = context:target_character()
      local char_party_id, is_leader = target_character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end

      local result = {}

      result[char_party_id] = self.modifier_targeted_party_member_party
      
      return result
    end,

    events = {
      CharacterPoliticalFlirt = {},
    },
  },

--#####################################################
--polit_action_entice
--#####################################################
  polit_action_entice = {

    modifier_targeted_party_member_party = {
      start = -8,
      delta = 0,
      limit = 0,
      turns = 2,
    },
    
    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local result = {}
      local pref = "modifier_target_party_"
      for k,v in pairs( self.modifier_targeted_party_member_party) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local target_character = context:target_character()
      local char_party_id, is_leader = target_character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end

      local result = {}

      result[char_party_id] = self.modifier_targeted_party_member_party
      
      return result
    end,

    events = {
      CharacterPoliticalEntice = {},
    },
  },

--#####################################################
--polit_action_insult
--#####################################################
  polit_action_insult = {

    modifier_targeted_party_member_party = {
      start = -5,
      delta = 0,
      limit = 0,
      turns = 2,
    },
    
    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local result = {}
      local pref = "modifier_target_party_"
      for k,v in pairs( self.modifier_targeted_party_member_party) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local target_character = context:target_character()
      local char_party_id, is_leader = target_character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end

      local result = {}

      result[char_party_id] = self.modifier_targeted_party_member_party
      
      return result
    end,

    events = {
      CharacterPoliticalInsult = {},
    },
  },

--#####################################################
--polit_action_spread_rumours
--#####################################################
  polit_action_spread_rumours = {

    modifier_targeted_party_member_party = {
      start = -3,
      delta = 0,
      limit = 0,
      turns = 4,
    },
    
    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local result = {}
      local pref = "modifier_target_party_"
      for k,v in pairs( self.modifier_targeted_party_member_party) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local target_character = context:target_character()
      local char_party_id, is_leader = target_character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end

      local result = {}

      result[char_party_id] = self.modifier_targeted_party_member_party
      
      return result
    end,

    events = {
      CharacterPoliticalRumours = {},
    },
  },

--#####################################################
--polit_action_political_marriage
--#####################################################
  polit_action_political_marriage = {

    modifier_targeted_party_member_party = {
      start = 2,
      delta = 0,
      limit = 0,
      turns = 4,
    },
    
    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local result = {}
      local pref = "modifier_target_party_"
      for k,v in pairs( self.modifier_targeted_party_member_party) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local target_character = context:spouse()
      local char_party_id, is_leader = target_character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end

      local result = {}

      result[char_party_id] = self.modifier_targeted_party_member_party
      
      return result
    end,

    events = {
      CharacterPoliticalActionPoliticalMariage = {},
    },
  },

--#####################################################
--polit_action_gather_support
--#####################################################
  polit_action_gather_support = {
    modifier_dot = {
      start = -2,
      delta = 0,
      limit = 0,
      turns = 4,
    },

    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local char_party_id, is_leader = character:get_political_party_id()
      if char_party_id ~= parties[1].name then
        return {}
      end

      local result = {}
      local pref = "modifier_other_parties_"
      for k,v in pairs(self.modifier_dot) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local character = context:character()
      local char_party_id, is_leader = character:get_political_party_id()
      
      if char_party_id ~= parties[1].name then 
        return
      end

      -- if action target is ruling party member add some dot
      local result = {}
      for i = 2, #parties do
        result[parties[i].name] = self.modifier_dot
      end
      return result
    end,

    events = {
      CharacterPoliticalGatherSupport = {},
    },
  },

--#####################################################
--polit_action_suicide
--#####################################################
  polit_action_suicide = {
    modifier_dot = {
      start = 2,
      delta = 0,
      limit = 0,
      turns = 4,
    },

    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local char_party_id, is_leader = character:get_political_party_id()
      if char_party_id ~= parties[1].name then
        return {}
      end

      local result = {}
      local pref = "modifier_other_parties_"
      for k,v in pairs(self.modifier_dot) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local character = context:character()
      local char_party_id, is_leader = character:get_political_party_id()
      
      if char_party_id ~= parties[1].name then 
        return
      end

      -- if action target is ruling party member add some dot
      local result = {}
      for i = 2, #parties do
        result[parties[i].name] = self.modifier_dot
      end
      return result
    end,

    events = {
      CharacterPoliticalSuicide = {},
    },
  },

--#####################################################
--polit_action_secure_loyalty
--#####################################################
  polit_action_secure_loyalty = {

    modifier_targeted_party_member_party = {
      start = 2,
      delta = 0,
      limit = 0,
      turns = 3,
    },
    
    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local result = {}
      local pref = "modifier_target_party_"
      for k,v in pairs( self.modifier_targeted_party_member_party) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local target_character = context:target_character()
      local char_party_id, is_leader = target_character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end

      local result = {}

      result[char_party_id] = self.modifier_targeted_party_member_party
      
      return result
    end,

    events = {
      CharacterPoliticalSecureLoyalty = {},
    },
  },

--#####################################################
--polit_action_party_secure_loyalty
--#####################################################
  polit_action_party_secure_loyalty = {

    modifier = {
      start = 10,
      delta = 0,
      limit = 0,
      turns = 5,
    },
    
    tooltip_params = function(self, character)
      
      local result = {}
      local pref = "modifier_target_party_"
      for k,v in pairs( self.modifier) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local character = context:character()
      local char_party_id, is_leader = character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end
      
      local result = {}
      result[char_party_id] = self.modifier
      return result
    end,

    events = {
      CharacterPoliticalPartySecureLoyalty = {},
    },
  },

--#####################################################
--polit_action_provoke
--#####################################################
  polit_action_provoke = {

    modifier_targeted_party_member_party = {
      start = -3,
      delta = 0,
      limit = 0,
      turns = 3,
    },
    
    tooltip_params = function(self, character)
      
      local parties = character:faction():politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return {}
      end

      local result = {}
      local pref = "modifier_target_party_"
      for k,v in pairs( self.modifier_targeted_party_member_party) do
        result[pref..k] = v
      end

      return result
    end,

    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local target_character = context:target_character()
      local char_party_id, is_leader = target_character:get_political_party_id()
      
      if char_party_id == "" then
        return
      end

      local result = {}

      result[char_party_id] = self.modifier_targeted_party_member_party
      
      return result
    end,

    events = {
      CharacterPoliticalProvoke = {},
    },
  },

--#####################################################
--polit_action_party_provoke
--#####################################################
  polit_action_party_provoke = {
    get_modifiers = function(self, event_id, context, faction)
      return
    end,

    events = {
      CharacterPoliticalPartyProvoke = {},
    },
  },
--#####################################################
--polit_action_party_purge
--#####################################################
  polit_action_party_purge = {


    modifier_target_party = {
      start = -20,
      delta = 0,
      limit = 0,
      turns = 10,
    },

    modifier_other_parties = {
      start = -10,
      delta = 0,
      limit = 0,
      turns = 5,
    },

    tooltip_params = function(self, character)
      local result = {}
      local pref = "modifier_target_party_"
      for k,v in pairs(self.modifier_target_party) do
        result[pref..k] = v
      end

      pref = "modifier_other_parties_"
      for k,v in pairs(self.modifier_other_parties) do
        result[pref..k] = v
      end

      return result
    end,
    
    get_modifiers = function(self, event_id, context, faction)
      local parties = faction:politics():get_parties()
      local num_parties = #parties
      if not parties or #parties == 0 then
        --out.ting("WARNING - parties = " .. tostring(parties) .. "")
        return
      end

      local character = context:character()
      local char_party_id, is_leader = character:get_political_party_id()
      
      local result = {}
      for i = 2, #parties do
        if char_party_id == parties[i].name then
          result[parties[i].name] = self.modifier_target_party
        else
          result[parties[i].name] = self.modifier_other_parties
        end
      end
      
      return result
    end,

    events = {
      CharacterPoliticalPartyPurge = {},
    },
  },
}
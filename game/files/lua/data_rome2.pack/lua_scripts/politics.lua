require "data.lua_scripts.politics_trait_defs"

POLIT = {
  traits = POLIT_TRAITS_DEFS,
  actions = POLIT_ACTION_DEFS,
  events_filter = {},
  actions_events_filter = {},
}


-- populate traits filter
for trait, v in pairs(POLIT.traits) do
  --out.ting("//m_traits.insert(\"".. trait .."\");")
  if v.events then
    for ev, _ in pairs(v.events) do
      POLIT.events_filter[ev] = true
    end
  end
end


-- populate actions filter
for action, v in pairs(POLIT.actions) do
  --out.ting("//m_traits.insert(\"".. trait .."\");")
  if v.events then
    for ev, _ in pairs(v.events) do
      if not POLIT.actions_events_filter[ev] then
        POLIT.actions_events_filter[ev] = {action}
      else
        table.insert(POLIT.actions_events_filter[ev], action)
      end
    end
  end
end


POLIT.diplomatic_treaty_types = {
  current_treaty_vassal_of_player = true,
  current_treaty_client_of_player = true,
  current_treaty_at_war = false,
  current_treaty_defensive_alliance = true,
  current_treaty_military_alliance = true,
  current_treaty_trade_agreement = true,
  current_treaty_non_aggression_pact = true,
  current_treaty_giving_soft_military_access_turns = true,
  current_treaty_trade_embargoed = false,
  current_treaty_embargoing_trade = false,
}


--function Trait.is_applicable()
--	return true
--end


--function political_trait_mogul.is_applicable()
--  return faction:name("rome")
--end


--function political_trait_mogul.evaluate(faction, party_id)
--  local sum = 0
--  for i = 0, faction:province_count() do
--    sum = sum + (faction:province(i).income > 5000 and 5 or 0)
--  end
--  return sum
--end


--traits = {}
--
--traits.blah =
--{
--  events = {
--    CharacterRankUp = {
--      condition = function(context),
--      modifier = { start, delta, limit, turns },
--    },
--  }
--}

function POLIT.on_event(faction, trait_id, party, event_id, context)
  --out.ting("POLIT.on_event: " .. trait_id .. " , " .. event_id)
  local party_id = party.name
  local trait = POLIT.traits[trait_id]
  if not trait then
    out.ting("Trait " .. trait_id .. " not defined")
    return
  end
  if not trait.events then 
    --out.ting("trait.events not found")
    return 
  end
  
  for k,v in pairs(trait.events) do
    local condition = v.condition or trait.condition
    --out.ting("check cond fo event: " .. event_id .. " <-> " .. k)
    if event_id == k and (not condition or condition(context, party_id)) then
      local modifier = v.modifier or trait.modifier
      if type(modifier) == "function" then
        modifier = modifier(context, party_id, trait)
      end
      
      out.ting(event_id .. " triggered for " .. trait_id .. " : faction " .. faction:name() .. ", party " .. party_id)
      if modifier then
        faction:politics_party_add_loyalty_modifier(party_id, trait_id, modifier.start, modifier.delta or 0, modifier.limit, modifier.turns, 0)
      end
    end
  end
end


function POLIT.action_on_event(event_id, context, faction)
  local action_defs = POLIT.actions_events_filter[event_id]
  if not action_defs then
    return
  end

  for k, action_id in pairs(action_defs) do
    local action = POLIT.actions[action_id]
    local parties_modifiers_to_apply = action:get_modifiers(event_id, context, faction)
    if parties_modifiers_to_apply then
      for party_id, modifier in pairs(parties_modifiers_to_apply) do
         out.ting(event_id .. " triggered for action " .. action_id .. " : faction " .. faction:name() .. ", party " .. party_id)
        faction:politics_party_add_loyalty_modifier(party_id, action_id, modifier.start, modifier.delta or 0, modifier.limit, modifier.turns, 1)
      end
    end
  end

end


function POLIT.dispatch_event(event_id, context)

  local faction
  

  if event_id == "GarrisonOccupiedEvent" or
     string.sub(event_id,1,string.len("Character")) == "Character"
  then
    faction = context:character():faction()
  else
    faction = context:faction()
  end

  if POLIT.actions_events_filter[event_id] then
    POLIT.action_on_event(event_id, context, faction)
  end

  if not POLIT.events_filter[event_id] then 
    return 
  end


  local parties = faction:politics():get_parties()
  local num_parties = #parties--parties:num_items()
  --local faction_id = faction:name()
  
  --out.ting("num_parties = " .. tostring(num_parties))
  --for _, party in pairs(parties) do
  --  out.ting("party_name = " .. party.name)
  --end

  if not parties or #parties == 0 then
    --out.ting("WARNING - parties = " .. tostring(parties) .. "")
    return
  end

  for _, party in pairs(parties) do
    local traits = party.traits
    if not traits or #traits == 0 then
      out.ting("WARNING - traits = " .. tostring(traits))
    else
      for _, trait_id in pairs(traits) do
        --out.ting("POLIT.on_event")
        POLIT.on_event(faction, trait_id, party, event_id, context)
      end
    end
  end
end


------------------------------------------------------------
--
--                    functions called from C
--
------------------------------------------------------------
function POLIT_traits_are_antitraits(trait_1_id, trait_2_id)
  -- This gets called only once, during loading, then the results are cached in C++ and used from there.
  local trait_1 = POLIT_TRAITS_DEFS[trait_1_id]
  local trait_2 = POLIT_TRAITS_DEFS[trait_2_id]
  local find = function(table, value) for i, v in ipairs(table) do if v == value then return true end end return false end
  return trait_1 and trait_1.antitraits and find(trait_1.antitraits, trait_2_id) or trait_2 and trait_2.antitraits and find(trait_2.antitraits, trait_1_id) or false
end

function POLIT_trait_is_evaluable(trait_id)
  return POLIT.traits[trait_id] and POLIT.traits[trait_id].evaluate ~= nil or false
end

function POLIT_trait_is_common(trait_id)
  return POLIT.traits[trait_id] and POLIT.traits[trait_id].is_common and true or false
end

function POLIT_trait_evaluate(trait_id, party_id, faction)
  if POLIT_trait_is_evaluable(trait_id) then
    return POLIT.traits[trait_id].evaluate(faction, party_id)
  end
  return 0
end

function POLIT_trait_is_applicable(trait_id, faction)
  local trait = POLIT.traits[trait_id]
  if trait == nil then return false, false end                             -- Incorrect trait_id (exists in db but not in Lua)
  return trait.is_applicable == nil or trait.is_applicable(faction), POLIT_trait_is_common(trait_id) -- Call the trait's applicability check if available, and is it common or not
end


function POLIT_trait_get_cap(trait_id)
  return POLIT.traits[trait_id] and POLIT.traits[trait_id].cap or 0
end

function POLIT_trait_get_cap_per_turn(trait_id)
  return POLIT.traits[trait_id] and POLIT.traits[trait_id].cap_per_turn or 0
end

function POLIT_get_action_tooltip_params(action_id, character)
  local result = {}
  local action = POLIT.actions[action_id]
  if action == nil then
    return result
  end

  if not action.tooltip_params then
    return result
  end

  if type(action.tooltip_params) == "function" then
    result = action.tooltip_params(action, character)
  else
    result = action.tooltip_params
  end

  if type(result) == "table" then
    return result
  end

  return {}
end

function POLIT_get_trait_tooltip_params(trait_id, faction, tbl_optional)
  local result = {}
  local trait = POLIT.traits[trait_id]
  if trait == nil then
    return result
  end

  if not trait.tooltip_params then
    return result
  end

  if type(trait.tooltip_params) == "function" then
    result = trait.tooltip_params(trait, faction, tbl_optional)
  else
    result = trait.tooltip_params
  end

  if type(result) == "table" then
    return result
  end

  return {}
end

------------------------------------------------------------
--
--                    helper functions
--
------------------------------------------------------------

function POLIT.faction_province_to_dominant_religion(faction)
  local res = {}
  local region_list = faction:region_list()
  local num_regions = region_list:num_items()
  for i = 0, num_regions - 1 do
    local region = region_list:item_at(i)
    if not res[region:province_name()] then
      res[region:province_name()] = region:majority_religion()
    end
  end

  return res
end

function POLIT.faction_province_to_wealth(faction)
  local res = {}
  local region_list = faction:region_list()
  local num_regions = region_list:num_items()
  for i = 0, num_regions - 1 do
    local region = region_list:item_at(i)
    if not res[region:province_name()] then
      res[region:province_name()] = region:tax_income()
    else
      res[region:province_name()] = res[region:province_name()] + region:tax_income()
    end
  end

  return res
end

function POLIT.treaty_details_get_factions_count(treaty_details, culture_id)
  local count = 0
  --out.ting("POLIT.treaty_details_get_factions_count")
  --POLIT.dumpTbl(treaty_details)
  for f, details in pairs(treaty_details) do
    if not culture_id or details.culture == culture_id then
      for k, treaty in ipairs(details) do
        if POLIT.diplomatic_treaty_types[treaty] then
          count = count + 1
          break
        end
      end
    end
  end

  return count
end

function POLIT.treaty_details_get_treaties_count(treaty_details, culture_id)
  local count = 0
  for f, details in pairs(treaty_details) do
    if not culture_id or details.culture == culture_id then
      for k, treaty in ipairs(details) do
        if POLIT.diplomatic_treaty_types[treaty] then
          count = count + 1
        end
      end
    end
  end

  return count
end

function POLIT.dumpTbl(tbl, level, internal)
  if not level then level = 0 end
  for k, v in pairs(tbl) do
    if type(v) == "table" then
      out.ting(string.rep("  ",level)..k.." = {")
      POLIT.dumpTbl(v, level + 1, true)
    elseif type(v) ~= "function" then
      out.ting(string.rep("  ",level)..k.." = "..tostring(v))
    end
  end
  if internal then
    out.ting(string.rep("  ", level - 1).."}")
  end
end

out.ting("politics.lua loaded")
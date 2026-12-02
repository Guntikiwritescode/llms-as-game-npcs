-- Create environment, depending on prototype project / real game
POLIT = {}

--Prototype
if PRINT ~= nil then
	POLIT.print = PRINT
	POLIT.printl = PRINTL
	POLIT.register_def = REGISTER_DEF
	POLIT.do_file = function(file)
	   local str = debug.getinfo(2, "S").source:sub(2)
	   dofile(str:match("(.*/)")..file..".lua")
	end
--Real game
else
	-- data
	--POLIT.all_faction_data - table per faction, containing:
	--POLIT.all_faction_data[faction].events -> current events
	--POLIT.all_faction_data[faction].state -> current state
	POLIT.all_faction_data = {}

	POLIT.print = function(str)
		out.ting(str)
	end
	POLIT.printl = function(str)
		out.ting(str.."\n")
	end
	POLIT.register_def = function(type, def)
		out.ting("REGISTER_DEF: (" .. type .. "), id: " .. def.id)
	end
	POLIT.do_file = function(file)
		local cfile = "data.lua_scripts.".. file
		out.ting("Doing file: " .. cfile)
		require(cfile)
	end

	--
	POLIT.add_parties = function(faction)
		local parties = faction:politics():get_parties()
		for pi, pv in ipairs(parties) do
			local apevent = {}
			apevent["party_add"] = pv
			POLIT.on_event(faction, apevent)
		end
	end

	POLIT.init_faction = function(faction)
		-- initialize faction
		if not POLIT.all_faction_data[faction] then
			local faction_data = {}

			faction_data.events = {}
			faction_data.state = {}

			POLIT.all_faction_data[faction] = faction_data

			-- add initial parties
			POLIT.add_parties(faction)
		end
		
	end

	-- Exported functions
	POLIT.on_turn_end = function(faction)
		--
		POLIT.init_faction(faction)

		-- save state
		POLIT.all_faction_data[faction].state = onEndTurn(POLIT.all_faction_data[faction].events, POLIT.all_faction_data[faction].state)

		--reset events
		POLIT.all_faction_data[faction].events = {}
		return POLIT.all_faction_data[faction].state
	end

	--
	POLIT.on_event = function(faction, event)
		--
		POLIT.init_faction(faction)

		if not POLIT.all_faction_data[faction].events then
			POLIT.all_faction_data[faction].events = {}
		end

		-- append
		POLIT.all_faction_data[faction].events[#POLIT.all_faction_data[faction].events + 1] = event
	end
end

function deepCopy(tbl)
  local result = {}
  setmetatable(result, getmetatable(tbl))
  for k, v in pairs(tbl) do
    if type(v) == "table" then
      result[k] = deepCopy(v)
    else
      result[k] = v
    end
  end
  return result
end

function merge(base, add)
  for k,v in pairs(add) do
    if type(v) == "table" then
      if not base[k] or type(base[k]) ~= "table" then base[k] = {} end
      merge(base[k], v)
    else
      base[k] = v
    end
  end
end

function setBase(tbl, base)
  setmetatable(tbl, {
    __index = function(table, index)
    local value = rawget(table, index)
    if value ~= nil then return value end
    return base[index]
  end})

  return tbl
end

function inherit(base)
  return function(tbl)
    return setBase(tbl, base)
  end
end

function getFirst(tbl)
  for k,v in pairs(tbl) do
    return k,v
  end
end

function dumpTbl(tbl, level, internal)
  if not level then level = 0 end
  for k, v in pairs(tbl) do
    if type(v) == "table" then
      POLIT.printl(string.rep("  ",level)..k.." = {")
      dumpTbl(v, level + 1, true)
    elseif type(v) ~= "function" then
      POLIT.printl(string.rep("  ",level)..k.." = "..tostring(v))
    end
  end
  if internal then
    POLIT.printl(string.rep("  ", level - 1).."}")
  end
end


POLIT.do_file("PolitSys")
POLIT.do_file("PolitDefs")


-- local turn_events = {
--  { 
--    party_add = {
--      name = "THE PARTY 1",
--      power = 100,
--      support = 100,
--      traits = {
--        "Militarist",
--        "Expansionist",
--        "Subversive",
--      },
--    },
--  },

--  { 
--    CityWon = {
--      city_id = "Sofia",
--    },
--  },

--  { 
--    CityWon = {
--      city_id = "Pernik",
--    },
--  },

-- }
-- onEndTurn(turn_events, {})





-- local turn_state = {
--   {
--     id = "party_1",
--     name = "THE PARTY 1",
--     power = 100,
--     support = 120,

--     traits = {
--       Expansionist = {
--         events = {
--           {
--             event_unique = true,
--             id = "CityWon",
--             event_expire = 4,
--             event_for_each = {
--               action_support = 10,
--               action_max = 20,
--             },
--             params = {
--               city_id = "Sofia",
--             },
--           },

--           {
--             event_unique = true,
--             id = "CityWon",
--             event_expire = 4,
--             event_for_each = {
--               action_support = 10,
--               action_max = 20,
--             },
--             params = {
--               city_id = "Pernik",
--             },
--           },
--         },
--       },
--       Militarist = {},
--       Subversive = {},
--     },
--   },  
-- }
-- onEndTurn({}, turn_state)


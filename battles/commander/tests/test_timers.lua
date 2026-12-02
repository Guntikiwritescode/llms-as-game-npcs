-- The game's timer manager on a fake engine clock: a callback error stops all callbacks unless BC.protect_timers is on; the watchdog re-arms a dead manager.
-- Usage: lua test_timers.lua game/files/lua/data.pack/script/_lib/lib_timer_manager.lua battle.lua
local LIB, BATTLE = arg[1], arg[2]
local LOG = {}
local fails, oks = 0, 0
local function check(c, m) if c then oks = oks + 1 else fails = fails + 1; print("FAIL " .. m) end end

local function fresh_engine(drop_on_error)

  local E = { now = 0, timers = {} }
  E.battle = {
    register_singleshot_timer = function(self, name, t) E.timers[name] = { t = t, due = E.now + t, rep = false } end,
    register_repeating_timer = function(self, name, t) E.timers[name] = { t = t, due = E.now + t, rep = true } end,
    unregister_timer = function(self, name) E.timers[name] = nil end,
  }
  function E.run(ms)
    local stop = E.now + ms
    while E.now < stop do
      E.now = E.now + 10
      local due = {}
      for name, tm in pairs(E.timers) do if tm.due <= E.now then due[#due + 1] = name end end
      table.sort(due)
      for _, name in ipairs(due) do
        local tm = E.timers[name]
        if tm then
          if tm.rep then tm.due = E.now + math.max(tm.t, 10) else E.timers[name] = nil end
          local ok, err = pcall(_G[name])
          if not ok then LOG[#LOG + 1] = "ENGINE saw error in " .. name .. ": " .. tostring(err); if drop_on_error then E.timers[name] = nil end end
        end
      end
    end
  end
  return E
end
local function load_lib(E)
  __timer_manager = nil; timestamp_tick = 0; time_increment_ms = 100
  __lib_type_battle, __lib_type_frontend, __game_mode = 1, 2, 1
  TYPE_TIMER_MANAGER = "timer_manager"
  function is_function(x) return type(x) == "function" end
  function is_number(x) return type(x) == "number" end
  function is_battlemanager(x) return true end
  function script_error(m) LOG[#LOG + 1] = "SCRIPT_ERROR " .. m end
  out = { ting = function() end }
  dofile(LIB)
  local bm = { battle = E.battle }
  return timer_manager:new(bm)
end

local E = fresh_engine(true); local tm = load_lib(E)
local n_ours, n_bad = 0, 0
tm:repeat_callback(function() n_ours = n_ours + 1 end, 1000, "BC_snap")
tm:repeat_callback(function() n_bad = n_bad + 1; if n_bad == 3 then error("unit read gave a function") end end, 500, "Rout_Manager")
E.run(10000)
check(n_ours <= 2, "game's manager: our callback stops after another's error (" .. n_ours .. " calls in 10 s)")

E = fresh_engine(true); tm = load_lib(E)
bm = { }
BB = { build_id = "test" }
local env_ok, err = pcall(dofile, BATTLE)
if not env_ok then print("battle.lua load: " .. tostring(err)) end
BC.log = function(m) LOG[#LOG + 1] = m end
n_ours, n_bad = 0, 0
check(BC.protect_timers() == true, "protect_timers finds the game's manager")
tm:repeat_callback(function() n_ours = n_ours + 1 end, 1000, "BC_snap")
tm:repeat_callback(function() n_bad = n_bad + 1; if n_bad == 3 then tm:callback(function() end, 1, "new_first"); error("unit read gave a function") end end, 500, "Rout_Manager")
E.run(10000)
check(n_ours >= 9, "protected: ours goes on after the error (" .. n_ours .. " calls in 10 s)")
check(n_bad >= 18, "protected: the failing callback repeats too (" .. n_bad .. ")")
local seen = false
for _, l in ipairs(LOG) do if string.find(l, "TIMER ERROR 1 in callback 'Rout_Manager'", 1, true) then seen = true end end
check(seen, "protected: TIMER ERROR line names the callback")

local before = n_ours
E.timers["timer_manager_tick_callback"] = nil
tm.timer_list["timer_manager_tick_callback"] = true
E.run(10000)
check(n_ours - before >= 5, "watchdog: callbacks resume after the manager's timer died (" .. (n_ours - before) .. " calls in 10 s)")
local rearm = false
for _, l in ipairs(LOG) do if string.find(l, "TIMERS re-armed", 1, true) then rearm = true end end
check(rearm, "watchdog: TIMERS re-armed line")
print(string.format("timers: %d ok, %d fail", oks, fails))
os.exit(fails == 0 and 0 or 1)

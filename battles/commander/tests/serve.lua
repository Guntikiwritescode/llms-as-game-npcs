-- The fake game with battle.lua, driven line by line from stdin (by loop.py).
-- Usage: lua serve.lua battle.lua GAME_IO/ SPEC.lua [seed]
-- Commands: RUN <secs> | STATE | KILLGEN <side> | BREAK | PLANNER inert|create|add|attack|remove | QUIT
local BATTLE, DIR, SPEC, SEED = arg[1], arg[2], arg[3], tonumber(arg[4] or "4242")
BC_DIR = DIR
local here = string.match(arg[0], "^(.*)/[^/]*$") or "."
dofile(here .. "/fake_game.lua")
local spec = dofile(SPEC)

local ABIL = {}
local af = io.open(here .. "/../../../game/data/land_unit_abilities.txt", "r")
if af then
  for ln in af:lines() do
    local ab, key = string.match(ln, "^([%w_]+) | ([%w_]+)$")
    if ab and (ab == "form_pike_wall" or ab == "form_hoplite_phalanx") then ABIL[string.lower(key)] = ab end
  end
  af:close()
end
for s = 1, 2 do for _, d in ipairs(spec[s]) do d.abil = d.abil or ABIL[string.lower(d.key or "")] end end
local t = {}
for s = 1, 2 do
  for i, d in ipairs(spec[s]) do
    t[#t + 1] = string.format("X|a=%d|r=1|i=%d|cl=%s|gen=%s|nm=%s|key=%s", s, i, d.cls, d.gen and "1" or "0", d.key or ("u" .. i), d.key or "")
  end
end
local f = assert(io.open(DIR .. "battle_expect.txt", "w")); f:write(table.concat(t, "\n") .. "\n"); f:close()
for _, n in ipairs({ "battle_log.txt", "battle_snap.txt", "battle_units.txt", "battle_break.txt", "battle_orders_a1.txt", "battle_orders_a2.txt" }) do os.remove(DIR .. n) end
FAKE.load(BATTLE, { sides = spec, seed = SEED })
local function state()
  local n, men = { 0, 0 }, { 0, 0 }
  for _, u in ipairs(FAKE.units) do if FAKE.alive(u) then n[u.side] = n[u.side] + 1; men[u.side] = men[u.side] + u.men end end
  return string.format("t=%.1f started=%d ended=%d broken=%d alive1=%d alive2=%d men1=%.0f men2=%.0f errors=%d calls=%d",
    FAKE.t, FAKE.started and 1 or 0, FAKE.ended and 1 or 0, (BC and BC.broken) and 1 or 0, n[1], n[2], men[1], men[2], #FAKE.errors, FAKE.ncalls)
end
io.stdout:setvbuf("line")
for line in io.lines() do
  local cmd, a1 = string.match(line, "^(%S+)%s*(.*)$")
  if cmd == "RUN" then FAKE.run(tonumber(a1)); print("OK " .. state())
  elseif cmd == "STATE" then print("OK " .. state())
  elseif cmd == "KILLGEN" then
    for i, d in ipairs(spec[tonumber(a1)]) do if d.gen then FAKE.armies[tonumber(a1)][1][i].men = 0 end end
    print("OK " .. state())
  elseif cmd == "BREAK" then
    FAKE.on_call = function(name) if name == "position" then string.sub = function(...) local x = { ... }; return x[#x] end; FAKE.on_call = nil end end
    print("OK " .. state())
  elseif cmd == "PLANNER" then
    if a1 == "inert" then FAKE.pl_inert = true else FAKE.fail_pl[a1] = true end
    print("OK " .. state())
  elseif cmd == "ERRORS" then print("OK " .. table.concat(FAKE.errors, " ;; "))
  elseif cmd == "QUIT" then print("OK bye"); break
  else print("ERR " .. tostring(line)) end
end

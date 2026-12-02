-- Stand-in for the game's battle API for offline tests of battle.lua (Lua 5.1).
-- Units walk straight, fight the nearest enemy within 12 m, lose soldiers and rout below 30%.
-- Engine planners re-apply their objective every tick, so a unit in a planner ignores direct orders.
-- uc:perform_special_ability toggles the formation, errors for a unit without it, is refused with an enemy within FAKE.prox_m,
-- slows the unit to 0.6 of its walk while on, and is dropped when the unit routs.
FAKE = FAKE or {}
local function dist(x1, z1, x2, z2) return math.sqrt((x1 - x2) ^ 2 + (z1 - z2) ^ 2) end
local function unit_of(obj) for _, e in ipairs(FAKE.units) do if e.obj == obj then return e end end return nil end

local VEC = {}
VEC.__index = { get_x = function(s) FAKE.call("get_x"); return s.x end, get_z = function(s) FAKE.call("get_z"); return s.z end,
                get_y = function(s) FAKE.call("get_y"); return s.y or 0 end,
                distance = function(s, o) return dist(s.x, s.z, o.x, o.z) end }
function v(x, z) assert(type(x) == "number" and type(z) == "number", "v() needs numbers"); return setmetatable({ x = x, z = z, y = 0 }, VEC) end
local function coll(list)
  return { count = function() FAKE.call("count"); return #list end, item = function(_, i) FAKE.call("item"); local x = list[i]; if not x then error("item out of range " .. tostring(i)) end return x end }
end

function FAKE.call(name)
  FAKE.ncalls = FAKE.ncalls + 1
  local ph = FAKE.started and "battle" or "deploy"
  FAKE.calls[name] = (FAKE.calls[name] or 0) + 1
  FAKE.calls_ph[ph .. ":" .. name] = (FAKE.calls_ph[ph .. ":" .. name] or 0) + 1
  if FAKE.started then local s = math.floor(FAKE.t); FAKE.per_s[s] = (FAKE.per_s[s] or 0) + 1 end
  if FAKE.on_call then FAKE.on_call(name) end
end

function FAKE.reset(spec)
  spec = spec or {}
  FAKE.seed = spec.seed or 4242
  FAKE.units, FAKE.calls, FAKE.calls_ph, FAKE.per_s, FAKE.cbs, FAKE.phase_cbs = {}, {}, {}, {}, {}, {}
  FAKE.ncalls, FAKE.t, FAKE.started, FAKE.ended, FAKE.errors = 0, 0, false, false, {}
  FAKE.on_call, FAKE.victory_at, FAKE.victory_done, FAKE.start_at, FAKE.odd_read, FAKE.hidden, FAKE.throw_halt = nil, nil, false, nil, nil, nil, nil
  FAKE.deploy_s = spec.deploy_s or -1
  FAKE.click_works = (spec.click_works ~= false)
  FAKE.clicks = 0
  FAKE.planners = {}
  FAKE.eplanners = {}
  FAKE.prox_m = spec.prox_m or 50
  FAKE.fm_refused, FAKE.fm_done = 0, 0
  FAKE.fail_pl = spec.fail_pl or {}
  FAKE.pl_inert = spec.pl_inert
  timestamp_tick = 250000
  local sides = spec.sides or FAKE.std()
  FAKE.armies = { {}, {} }
  for s = 1, 2 do
    for _, d in ipairs(sides[s]) do
      local ar = d.army or 1
      FAKE.armies[s][ar] = FAKE.armies[s][ar] or {}
      local u = { side = s, army = ar, cls = d.cls or "inf", men = d.men or 100, men0 = d.men or 100, x = d.x, z = d.z, y = d.y or 0,
                  str = d.str or 1, walk = d.walk or 4, run = d.run or 8, w = d.w or 30, bear = d.bear or ((s == 1) and 0 or 180),
                  ord = nil, routing = false, ctl = false, name = d.name, abil = d.abil, form = false, fm_log = {}, pl = nil }
      FAKE.units[#FAKE.units + 1] = u
      table.insert(FAKE.armies[s][ar], u)
      u.idx = #FAKE.armies[s][ar]
    end
  end
  for _, u in ipairs(FAKE.units) do
    local M = {}
    M.position = function() FAKE.call("position"); local p = v(u.x, u.z); p.y = u.y; return p end
    M.ordered_position = function() FAKE.call("ordered_position"); local p = v(u.x, u.z); p.y = u.y; return p end
    M.number_of_men_alive = function() FAKE.call("number_of_men_alive"); return math.floor(u.men + 0.5) end
    M.initial_number_of_men = function() FAKE.call("initial_number_of_men"); return u.men0 end
    M.is_routing = function() FAKE.call("is_routing"); return u.routing end
    M.bearing = function() FAKE.call("bearing"); return u.bear end
    M.ordered_width = function() FAKE.call("ordered_width"); return u.w end
    M.is_visible_to_alliance = function(_, al) FAKE.call("is_visible_to_alliance"); if FAKE.hidden and FAKE.hidden[u] then return false end; return true end
    u.M = M
    u.obj = setmetatable({}, { __index = function(_, k) if FAKE.odd_read and FAKE.odd_read(u, k) then return FAKE.odd_read(u, k) end; return M[k] end })
    local c = {}
    function c:take_control() FAKE.call("take_control"); u.ctl = true end
    function c:halt() FAKE.call("halt"); if FAKE.throw_halt then error("engine refused") end; u.ord = { k = "halt" } end
    function c:goto_location_angle_width(pos, b, w, run) FAKE.call("goto_location_angle_width"); u.ord = { k = "goto", x = pos.x, z = pos.z, run = run, face = b, w = w } end
    function c:attack_unit(unit, a, b) FAKE.call("attack_unit"); for _, e in ipairs(FAKE.units) do if e.obj == unit then u.ord = { k = "attack", tgt = e } end end end
    function c:withdraw(b) FAKE.call("withdraw"); u.ord = { k = "withdraw" } end
    function c:change_behaviour_active(name, on) FAKE.call("change_behaviour_active"); u.beh = u.beh or {}; u.beh[name] = on end
    function c:perform_special_ability(name)
      FAKE.call("perform_special_ability")
      if type(name) ~= "string" then error("expecting special ability name (string) argument") end
      if u.abil ~= name then error("error: unit '" .. tostring(u.name) .. "' does not support this special ability") end
      local e, d = FAKE.nearest_enemy(u)
      if not u.form and e and d < FAKE.prox_m then FAKE.fm_refused = FAKE.fm_refused + 1; u.fm_log[#u.fm_log + 1] = { t = FAKE.t, r = "refused", d = d }; return end
      u.form = not u.form
      FAKE.fm_done = FAKE.fm_done + 1
      u.fm_log[#u.fm_log + 1] = { t = FAKE.t, r = u.form and "on" or "off", d = d }
    end
    function c:teleport_to_location(pos, b, w) FAKE.call("teleport_to_location"); if not FAKE.started then u.x, u.z, u.bear, u.w = pos.x, pos.z, b, w end end
    u.uc = c
  end
  FAKE.armyobjs = { {}, {} }
  for s = 1, 2 do
    for ar, list in ipairs(FAKE.armies[s]) do
      local ao = { side = s, ar = ar }
      ao.units = function() FAKE.call("units"); local l = {}; for _, u in ipairs(list) do l[#l + 1] = u.obj end return coll(l) end
      FAKE.armyobjs[s][ar] = ao
    end
  end
  FAKE.allobjs = {}
  for s = 1, 2 do
    local al = { side = s }
    al.armies = function() FAKE.call("armies"); return coll(FAKE.armyobjs[s]) end
    al.create_ai_unit_planner = function() FAKE.call("create_ai_unit_planner"); if FAKE.fail_pl.create then error("planner could not be made") end; return FAKE.new_eplanner(s) end
    FAKE.allobjs[s] = al
  end

  script_unit = {}
  function script_unit:new(army, i)
    local list = FAKE.armies[army.side][army.ar]
    local u = list[i]
    if not u then return false end
    local sunit = setmetatable({ __sunit = true }, { __index = script_unit })
    sunit.unit = u.obj; sunit.uc = u.uc; sunit.name = "s" .. army.side .. "a" .. army.ar .. "u" .. i; sunit.alliance = FAKE.allobjs[army.side]
    sunit.start_position = u.obj:ordered_position(); sunit.start_bearing = u.obj:bearing(); sunit.start_width = u.obj:ordered_width()
    su = sunit
    return sunit
  end

  script_ai_planner = {}
  function script_ai_planner:new(name, list)
    FAKE.call("planner_new")
    if type(list) ~= "table" or #list == 0 then return false end
    local sai = setmetatable({ name = "SAI_" .. name, sunit_list = {} }, { __index = script_ai_planner })
    sai.bm = bm
    for _, s in ipairs(list) do
      sai.sunit_list[#sai.sunit_list + 1] = s; s.uc:take_control()
      local fu = unit_of(s.unit)
      if fu and fu.pl then error("add_units: unit is already in another planner") end
    end
    FAKE.planners[#FAKE.planners + 1] = sai
    return sai
  end
  function script_ai_planner:any_controlled_sunit_standing()
    for _, s in ipairs(self.sunit_list) do for _, u in ipairs(FAKE.units) do if u.obj == s.unit and u.men > 0 and not u.routing then return true end end end
    return false
  end
  function script_ai_planner:attack_force(list)
    FAKE.call("attack_force")
    self.targets = list
    local me = self
    local function aim()
      for _, s in ipairs(me.sunit_list) do
        for _, u in ipairs(FAKE.units) do
          if u.obj == s.unit and u.men > 0 and not u.routing then
            local best, bd = nil, 999999
            for _, e in ipairs(FAKE.units) do if e.side ~= u.side and e.men > 0 and not e.routing then local d = dist(u.x, u.z, e.x, e.z); if d < bd then best, bd = e, d end end end
            if not best then error("Lib_Script_AI_Planner.lua:615: attempt to index a nil value (no standing unit)") end
            u.ord = { k = "attack", tgt = best }
          end
        end
      end
      if not me:any_controlled_sunit_standing() then error("Lib_Script_AI_Planner.lua:615: attempt to index a nil value") end
    end
    aim()
    bm:repeat_callback(aim, 15000, self.name)
  end

  bm = {}
  function bm:alliances() FAKE.call("alliances"); return coll({ FAKE.allobjs[1], FAKE.allobjs[2] }) end
  function bm:callback(fn, ms, name) FAKE.cbs[#FAKE.cbs + 1] = { due = timestamp_tick + ms, fn = fn, name = name } end
  function bm:repeat_callback(fn, ms, name) FAKE.cbs[#FAKE.cbs + 1] = { due = timestamp_tick + ms, fn = fn, name = name, rep = ms } end
  function bm:remove_process(name) FAKE.call("remove_process"); for i = #FAKE.cbs, 1, -1 do if FAKE.cbs[i].name == name then table.remove(FAKE.cbs, i) end end end
  function bm:register_phase_change_callback(ev, fn) FAKE.phase_cbs[ev] = FAKE.phase_cbs[ev] or {}; table.insert(FAKE.phase_cbs[ev], fn) end
  function bm:setup_victory_callback(fn) self:register_phase_change_callback("VictoryCountdown", fn) end
  function bm:end_battle() FAKE.call("end_battle"); FAKE.ended = true end
  function bm:start_rout_manager(n) FAKE.call("start_rout_manager") end
  function bm:ui_component(name) FAKE.call("ui_component"); if name == "button_battle_start" and not FAKE.started then return { name = name } end return nil end
  UIComponent = function(c)
    return { SimulateClick = function() FAKE.call("SimulateClick"); FAKE.clicks = FAKE.clicks + 1; if FAKE.click_works then FAKE.start_at = FAKE.t + 0.3 end; return FAKE.click_works end }
  end
end

function FAKE.phase(ev) for _, fn in ipairs(FAKE.phase_cbs[ev] or {}) do local ok, err = pcall(fn); if not ok then FAKE.errors[#FAKE.errors + 1] = ev .. ": " .. tostring(err) end end end

function FAKE.std(gap)
  gap = gap or 300
  local sides = { {}, {} }
  for s = 1, 2 do
    local z = (s == 1) and -gap or gap
    local back = (s == 1) and -1 or 1
    sides[s][#sides[s] + 1] = { cls = "cav", men = 60, x = 0, z = z + back * 90, walk = 7, run = 14 }
    for k = 1, 3 do sides[s][#sides[s] + 1] = { cls = "msl", men = 80, x = -80 + (k - 1) * 80, z = z - back * 40 } end
    for k = 1, 8 do sides[s][#sides[s] + 1] = { cls = "inf", men = 120, x = -175 + (k - 1) * 50, z = z } end
    for k = 1, 4 do sides[s][#sides[s] + 1] = { cls = "inf", men = 120, x = -75 + (k - 1) * 50, z = z + back * 40 } end
    sides[s][#sides[s] + 1] = { cls = "cav", men = 60, x = -260, z = z, walk = 7, run = 14 }
    sides[s][#sides[s] + 1] = { cls = "cav", men = 60, x = 260, z = z, walk = 7, run = 14 }
  end
  return sides
end

local function alive(u) return u.men > 0 and not u.routing end
FAKE.alive = alive
function FAKE.new_eplanner(side)
  local P = { side = side, units = {}, objv = nil }
  function P:add_units(unit)
    FAKE.call("planner:add_units")
    if FAKE.fail_pl.add then error("add_units refused") end
    local u = unit_of(unit)
    if not u then error("add_units: not a unit") end
    if u.side ~= side then error("add_units: unit of the other alliance") end
    if u.pl and u.pl ~= P then error("add_units: unit is already in another planner") end
    u.pl = P; P.units[u] = true
  end
  function P:remove_units(unit)
    FAKE.call("planner:remove_units")
    if FAKE.fail_pl.remove then error("remove_units refused") end
    local u = unit_of(unit)
    if u and u.pl == P then u.pl = nil; P.units[u] = nil; u.ord = nil end
  end
  function P:attack_unit(unit)
    FAKE.call("planner:attack_unit")
    if FAKE.fail_pl.attack then error("attack_unit refused") end
    local e = unit_of(unit)
    if not e then error("attack_unit: not a unit") end
    P.objv = { k = "attack", tgt = e }
  end
  FAKE.eplanners[#FAKE.eplanners + 1] = P
  return P
end

local function drive_planners()
  if FAKE.pl_inert then return end
  for _, P in ipairs(FAKE.eplanners) do
    local o = P.objv
    for u in pairs(P.units) do
      if alive(u) and o then
        if alive(o.tgt) then u.ord = { k = "attack", tgt = o.tgt } else u.ord = nil end
      end
    end
  end
end
local function nearest_enemy(u, maxd)
  local best, bd = nil, maxd or 999999
  for _, e in ipairs(FAKE.units) do
    if e.side ~= u.side and alive(e) then local d = dist(u.x, u.z, e.x, e.z); if d < bd then best, bd = e, d end end
  end
  return best, bd
end
FAKE.nearest_enemy = nearest_enemy
local function step_unit(u, dt)
  u.moving, u.fighting = false, false
  if u.men <= 0 then return end
  if u.routing then
    u.form = false
    local e = nearest_enemy(u)
    if e then local d = math.max(dist(u.x, u.z, e.x, e.z), 1); if d < 600 then u.x = u.x + (u.x - e.x) / d * u.run * dt; u.z = u.z + (u.z - e.z) / d * u.run * dt; u.moving = true end end
    return
  end
  local tx, tz, run
  local o = u.ord
  if o and o.k == "goto" then tx, tz, run = o.x, o.z, o.run
  elseif o and o.k == "attack" then if o.tgt and alive(o.tgt) then tx, tz, run = o.tgt.x, o.tgt.z, true else u.ord = nil end
  elseif o and o.k == "withdraw" then tx, tz, run = u.x, u.z + ((u.side == 1) and -1 or 1) * 500, true
  elseif not u.ctl then local e = nearest_enemy(u); if e then tx, tz, run = e.x, e.z, true end end

  local foe = nearest_enemy(u, 12)
  if foe and not (o and o.k == "withdraw") then
    u.fighting = true
    u.fight_s = (u.fight_s or 0) + dt
    foe.men = foe.men - 0.0025 * u.men * u.str * dt
    if foe.men < 0.3 * foe.men0 and not foe.routing then foe.routing = true end
    if foe.men <= 0 then foe.men = 0 end
    return
  end
  if u.cls == "msl" and (not u.beh or u.beh.fire_at_will ~= false) then
    local e = nearest_enemy(u, 120)
    if e then e.men = e.men - 0.05 * (u.men / 80) * dt; if e.men < 0.3 * e.men0 and not e.routing then e.routing = true end; if e.men < 0 then e.men = 0 end end
  end
  if tx then
    local d = dist(u.x, u.z, tx, tz)
    if d > 2 then
      local sp = (run and u.run or u.walk) * dt
      if u.form then sp = 0.6 * u.walk * dt end
      if sp > d then sp = d end
      u.x = u.x + (tx - u.x) / d * sp; u.z = u.z + (tz - u.z) / d * sp
      u.bear = math.deg(math.atan2(tx - u.x, tz - u.z))
      u.moving = true
    elseif o and o.face then u.bear = o.face end
  end
end
function FAKE.tick()
  timestamp_tick = timestamp_tick + 100
  FAKE.t = FAKE.t + 0.1
  local due = {}
  for _, cb in ipairs(FAKE.cbs) do if cb.due <= timestamp_tick then due[#due + 1] = cb end end
  table.sort(due, function(p, q) return p.due < q.due end)
  for _, cb in ipairs(due) do
    local present = false
    for _, c2 in ipairs(FAKE.cbs) do if c2 == cb then present = true end end
    if present then
      if cb.rep then cb.due = cb.due + cb.rep else for i = #FAKE.cbs, 1, -1 do if FAKE.cbs[i] == cb then table.remove(FAKE.cbs, i) end end end
      local ok, err = pcall(cb.fn)
      if not ok then FAKE.errors[#FAKE.errors + 1] = tostring(cb.name) .. ": " .. tostring(err) end
    end
  end
  if FAKE.started then drive_planners(); for _, u in ipairs(FAKE.units) do step_unit(u, 0.1) end end
  if not FAKE.victory_at and FAKE.started then
    local c = { 0, 0 }
    for _, u in ipairs(FAKE.units) do if alive(u) then c[u.side] = c[u.side] + 1 end end
    if c[1] == 0 or c[2] == 0 then FAKE.victory_at = FAKE.t + 3 end
  end
  if FAKE.victory_at and FAKE.t >= FAKE.victory_at and not FAKE.victory_done then FAKE.victory_done = true; FAKE.phase("VictoryCountdown") end
end
function FAKE.run(secs)
  local n = math.floor(secs * 10 + 0.5)
  for i = 1, n do
    if FAKE.ended then return end
    if not FAKE.started then
      local go = (FAKE.deploy_s >= 0 and FAKE.t >= FAKE.deploy_s) or (FAKE.start_at and FAKE.t >= FAKE.start_at)
      if go then FAKE.started = true; FAKE.phase("Deployed") end
    end
    FAKE.tick()
  end
end
function FAKE.load(path, spec)
  FAKE.reset(spec)
  BC = nil
  dofile(path)
  assert(BC, "battle.lua did not define BC")
  FAKE.phase("Deployment")
end
return FAKE

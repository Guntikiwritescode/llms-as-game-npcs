-- In-game battle script: writes unit snapshots and executes orders from hq.py.
-- Reads battle_orders_a1.txt and battle_orders_a2.txt in BC.dir, writes battle_units.txt, battle_snap.txt and battle_log.txt. An orders file is written whole, then renamed:
--   ORDERS a=<side> run=<run number> seq=<k>, then lines O|n=<id>|v=<verb>|u=<unit id>|e=<expires, game s>|x=|z=|d=<deg>|w=<width>|r=<0|1>|t=<target id>|b=<behaviour>|on=<0|1>, then END <k>
--   verbs: mv at hl wd bh pa fm tp go fb
-- The game's numbers are float32.
local BB = {}
BB.build_id = "BUILD_ID_PLACEHOLDER"

BC = { U = {}, byid = {}, S = {}, al = {}, built = false, started = false, ended = false, broken = false, pass = 0, seq = 0 }
BC.dir = BC_DIR or "@GAME_IO@"
BC.CFG = { snap_ms = 2000, act_ms = 500, cap = 6, y_every = 5, silent_s = 30, first_s = 90, release_s = 1200, end_s = 1800,
           go_tries = 3, go_wait_s = 6, vis_every = 2, max_xy = 20000, mv_same_m = 1, mv_same_deg = 3, log_max = 4000,
           fm_gap_s = 8, fm_max = 4, pl_same_s = 25, mv_repeat_s = 10 }

-- seconds since the script started
function BC.now() return (timestamp_tick - (BC.t0 or 0)) / 1000 end
function BC.clock() if BC.start_t then return BC.now() - BC.start_t end return 0 end
BC.nlog = 0
function BC.log(s)
  BC.nlog = BC.nlog + 1
  if BC.nlog > BC.CFG.log_max then return end
  pcall(function()
    local f = io.open(BC.dir .. "battle_log.txt", "a")
    if f then f:write(string.format("%.1f %s\n", BC.now(), s)); f:flush(); f:close() end
  end)
end
function BC.glog(text)
  pcall(function()
    local f = io.open(BC.dir .. "from_game.log", "a")
    if f then f:write(os.date("%H:%M:%S") .. " | " .. text .. "\n"); f:flush(); f:close() end
  end)
end
local function readall(name)
  local txt = nil
  pcall(function() local f = io.open(BC.dir .. name, "r"); if f then txt = f:read("*a"); f:close() end end)
  return txt
end
local function lines_of(txt)
  local out = {}
  for ln in string.gmatch(txt, "([^\n]*)\n?") do
    ln = string.gsub(ln, "\r", "")
    if ln ~= "" then out[#out + 1] = ln end
  end
  return out
end
local function kv(line)
  local t = {}
  for k, val in string.gmatch(line, "([%w_]+)=([^|]*)") do t[k] = val end
  return t
end
function BC.isnum(v) return type(v) == "number" and v == v and v > -999999 and v < 999999 end

BC.cring, BC.cring_u, BC.cring_t, BC.cring_m, BC.cring_i = {}, {}, {}, {}, 0
BC.gc_drops, BC.last_kb = 0, 0
BC.ncalls, BC.nwrap = 0, 0
BC.tick_name = "-"
-- Ring of the last 400 game calls; a failed engine check (string.sub) writes battle_break.txt and stops all game calls.
function BC.ec(label, id)
  local i = BC.cring_i % 400 + 1
  BC.cring_i = i
  BC.cring[i] = label; BC.cring_u[i] = id or false; BC.cring_t[i] = BC.tick_name
  local kb = collectgarbage("count")
  BC.cring_m[i] = kb
  if kb < BC.last_kb - 200 then BC.gc_drops = BC.gc_drops + 1 end
  BC.last_kb = kb
  BC.ncalls = BC.ncalls + 1
  if BC.ncalls >= 900000 then BC.ncalls = 0; BC.nwrap = BC.nwrap + 1 end
  if not BC.broken then
    local ok, r = pcall(string.sub, "ab", 1, 1)
    if not ok or r ~= "a" then BC.on_break("canary after " .. tostring(label) .. " " .. tostring(id or ""), r) end
  end
end
BC.selftest_cases = {
  { "type(1)", function() return type(1) end, "number" },
  { "tostring(12)", function() return tostring(12) end, "12" },
  { "string.sub('abcdef',2,3)", function() return string.sub("abcdef", 2, 3) end, "bc" },
  { "string.format('%d',7)", function() return string.format("%d", 7) end, "7" },
  { "string.len('abcd')", function() return string.len("abcd") end, 4 },
  { "math.floor(2.7)", function() return math.floor(2.7) end, 2 },
  { "tonumber('42')", function() return tonumber("42") end, 42 },
  { "lua add", function() local function f(a, b) return a + b end; return f(2, 3) end, 5 },
  { "table.concat", function() return table.concat({ "a", "b" }, "-") end, "a-b" },
}
function BC.selftest()
  local out, bad = {}, 0
  for _, c in ipairs(BC.selftest_cases) do
    local ok, r = pcall(c[2])
    local ty, vs = "?", "?"
    pcall(function() ty = type(r) end)
    pcall(function() vs = tostring(r) end)
    local good = ok and r == c[3]
    if not good then bad = bad + 1 end
    out[#out + 1] = (good and "ok  " or "BAD ") .. c[1] .. " -> " .. (ok and "" or "error ") .. ty .. " " .. vs
  end
  return out, bad
end
function BC.on_break(kind, v)
  if BC.broken then return end
  BC.broken = true
  local lines = {}
  local function add(x) pcall(function() lines[#lines + 1] = x end) end
  pcall(function() add("BREAK at " .. tostring(BC.now()) .. " (battle clock " .. tostring(BC.clock()) .. ") in tick " .. tostring(BC.tick_name) .. ": " .. tostring(kind) .. " type=" .. type(v)) end)
  pcall(function() add("memory lua KB " .. tostring(collectgarbage("count"))) end)
  pcall(function() add("game calls so far " .. tostring(BC.ncalls) .. " (+" .. tostring(BC.nwrap) .. " x 900000); garbage cycles seen " .. tostring(BC.gc_drops)) end)
  pcall(function() local n = 0; while debug.getinfo(n + 1, "l") do n = n + 1 end; add("call depth " .. n) end)
  pcall(function()
    local k = BC.cring_i
    local r = BC.byid[BC.cring_u[k] or ""]
    if r then add(string.format("the unit of the last call: %s side %d men %s state %s last order %s", r.id, r.a, tostring(r.men), tostring(r.st), tostring(r.o))) end
  end)
  pcall(function()
    local res, bad = BC.selftest()
    add("selftest: " .. tostring(bad) .. " of " .. tostring(#res) .. " wrong")
    for _, x in ipairs(res) do add("  " .. x) end
  end)
  pcall(function()
    add("the last 400 game calls (oldest first, tick: call unit memory):")
    for j = 1, 400 do
      local k = (BC.cring_i + j - 1) % 400 + 1
      if BC.cring[k] then add("  " .. tostring(BC.cring_t[k]) .. ": " .. tostring(BC.cring[k]) .. " " .. tostring(BC.cring_u[k] or "") .. " " .. string.format("%.0f", BC.cring_m[k] or 0) .. " KB") end
    end
  end)
  pcall(function()
    local f = io.open(BC.dir .. "battle_break.txt", "a")
    if f then for _, x in ipairs(lines) do f:write(tostring(x) .. "\n") end; f:flush(); f:close() end
  end)
  pcall(function() BC.log("BREAK " .. tostring(kind) .. ": no more game calls of ours (battle_break.txt, " .. #lines .. " lines)") end)
  pcall(BC.snap_write)
end

BC.odd_n = 0
function BC.odd(kind, id, v)
  BC.odd_n = BC.odd_n + 1
  if BC.odd_n <= 20 then
    local vs = "?"
    pcall(function() vs = tostring(v) end)
    pcall(function() BC.log("ODD_READ " .. tostring(kind) .. " " .. tostring(id) .. " type=" .. type(v) .. " value=" .. vs) end)
  end
end

local function setup_one(a, r, i, army)
  local su = script_unit:new(army, i)
  BC.ec("script_unit:new", a .. "." .. r .. "." .. i)
  if type(su) ~= "table" or not su.unit or not su.uc then return nil end
  local rec = { id = "a" .. a .. "." .. r .. "." .. i, a = a, r = r, i = i, su = su, u = su.unit, uc = su.uc, men = 0, st = 0, o = 0, y = 0, vis = 1 }
  local p = su.start_position
  if p then
    local x = p:get_x(); BC.ec("get_x", rec.id)
    local z = p:get_z(); BC.ec("get_z", rec.id)
    local y = p:get_y(); BC.ec("get_y", rec.id)
    if BC.isnum(x) and BC.isnum(z) then rec.x, rec.z = x, z end
    if BC.isnum(y) then rec.y = y end
  end
  rec.bear0 = BC.isnum(su.start_bearing) and su.start_bearing or 0
  rec.w0 = BC.isnum(su.start_width) and su.start_width or 30
  local m0 = su.unit:initial_number_of_men(); BC.ec("initial_number_of_men", rec.id)
  rec.men0 = BC.isnum(m0) and m0 or 0
  rec.men = rec.men0
  return rec
end
function BC.build()
  if BC.built or BC.broken then return end
  BC.built = true
  local ok, err = pcall(function()
    local als = bm:alliances(); BC.ec("alliances")
    local na = als:count(); BC.ec("count")
    for a = 1, math.min(na, 2) do
      local al = als:item(a); BC.ec("item")
      BC.al[a] = al
      local armies = al:armies(); BC.ec("armies")
      local nr = armies:count(); BC.ec("count")
      for r = 1, nr do
        local army = armies:item(r); BC.ec("item")
        local units = army:units(); BC.ec("units")
        local nu = units:count(); BC.ec("count")
        for i = 1, nu do
          local ok2, rec = pcall(setup_one, a, r, i, army)
          if ok2 and rec then BC.U[#BC.U + 1] = rec; BC.byid[rec.id] = rec
          else BC.log("SETUP unit " .. a .. "." .. r .. "." .. i .. " skipped: " .. tostring(rec)) end
        end
      end
    end
  end)
  if not ok then BC.log("SETUP ERROR " .. tostring(err)) end
  for a = 1, 2 do BC.S[a] = { a = a, seq = nil, seq_t = nil, run = nil, last = 0, applied = 0, rejected = 0, expired = 0, fb = false, pending = {} } end
  for _, rec in ipairs(BC.U) do
    if not BC.broken then pcall(function() rec.uc:take_control() end); BC.ec("take_control", rec.id); rec.ctl = true end
  end
  BC.write_units()
  BC.log(string.format("SETUP %d units (side 1: %d, side 2: %d); all under our control", #BC.U, BC.count_side(1), BC.count_side(2)))
end
function BC.count_side(a) local n = 0; for _, r in ipairs(BC.U) do if r.a == a then n = n + 1 end end return n end
function BC.write_units()
  local t = { "UNITS n=" .. #BC.U .. " build=" .. BB.build_id }
  for _, r in ipairs(BC.U) do
    t[#t + 1] = string.format("D|%s|%d|%d|%d|%d|%.1f|%.1f|%.1f|%.1f|%.1f", r.id, r.a, r.r, r.i, r.men0, r.x or 0, r.z or 0, r.y or 0, r.bear0, r.w0)
  end
  t[#t + 1] = "END " .. #BC.U
  BC.write_atomic("battle_units.txt", table.concat(t, "\n") .. "\n")
end
function BC.write_atomic(name, text)
  local done = false
  pcall(function()
    local f = io.open(BC.dir .. name .. ".tmp", "w")
    if f then f:write(text); f:flush(); f:close(); done = (os.rename(BC.dir .. name .. ".tmp", BC.dir .. name) == true) end
    if not done then
      local g = io.open(BC.dir .. name, "w")
      if g then g:write(text); g:flush(); g:close(); done = true end
    end
  end)
  return done
end

local function read_unit(rec, want_y, want_vis)
  local p = rec.u:position(); BC.ec("position", rec.id)
  if BC.broken then return end
  local tp = type(p)
  if tp ~= "userdata" and tp ~= "table" then BC.odd("position", rec.id, p); return end
  local x = p:get_x(); BC.ec("get_x", rec.id)
  local z = p:get_z(); BC.ec("get_z", rec.id)
  if want_y then local y = p:get_y(); BC.ec("get_y", rec.id); if BC.isnum(y) then rec.y = y end end
  if BC.isnum(x) and BC.isnum(z) then rec.x, rec.z = x, z else BC.odd("xz", rec.id, x) end
  local m = rec.u:number_of_men_alive(); BC.ec("number_of_men_alive", rec.id)
  if BC.isnum(m) then rec.men = m else BC.odd("men", rec.id, m) end
  local rt = rec.u:is_routing(); BC.ec("is_routing", rec.id)
  if type(rt) == "boolean" then rec.st = rt and 1 or 0 else BC.odd("routing", rec.id, rt) end
  if rec.st == 1 then rec.routed = true end
  if rec.men <= 0 then rec.st = 2 end
  if want_vis and rec.st == 0 then
    local other = BC.al[3 - rec.a]
    if other then
      local vz = rec.u:is_visible_to_alliance(other); BC.ec("is_visible_to_alliance", rec.id)
      if type(vz) == "boolean" then rec.vis = vz and 1 or 0 else BC.odd("visible", rec.id, vz) end
    end
  end
end
function BC.sense()
  if BC.broken then return end
  BC.pass = BC.pass + 1
  local want_y = (BC.pass % BC.CFG.y_every) == 1
  local want_vis = (BC.pass % BC.CFG.vis_every) == 0
  for _, rec in ipairs(BC.U) do
    if BC.broken then break end
    if rec.st ~= 2 then
      local ok, err = pcall(read_unit, rec, want_y, want_vis)
      if not ok then BC.odd("read error", rec.id, err) end
    end
  end
end
function BC.phase()
  if BC.broken then return "broken" elseif BC.ended then return "end" elseif BC.started then return "battle" end
  return "deploy"
end
function BC.snap_text()
  BC.seq = BC.seq + 1
  if BC.seq >= 900000 then BC.seq = 1 end
  local t = { string.format("SNAP seq=%d t=%.1f clk=%.1f ph=%s calls=%d wrap=%d odd=%d", BC.seq, BC.now(), BC.clock(), BC.phase(), BC.ncalls, BC.nwrap, BC.odd_n) }
  for a = 1, 2 do
    local S = BC.S[a]
    if S then t[#t + 1] = string.format("A|%d|last=%d|seq=%s|run=%s|ap=%d|rej=%d|exp=%d|fb=%d|q=%d", a, S.last, tostring(S.seq or "-"), tostring(S.run or "-"), S.applied, S.rejected, S.expired, S.fb and 1 or 0, #S.pending) end
  end
  for _, r in ipairs(BC.U) do
    t[#t + 1] = string.format("U|%s|%.1f|%.1f|%.1f|%d|%d|%d|%d|%d|%d", r.id, r.x or 0, r.z or 0, r.y or 0, r.men or 0, r.st or 0, r.o or 0, r.vis or 1,
                              r.fm_n or 0, r.inpl and 1 or 0)
  end
  t[#t + 1] = "END " .. BC.seq
  return table.concat(t, "\n") .. "\n"
end
function BC.snap_write()
  local ok, text = pcall(BC.snap_text)
  if not ok then BC.log("SNAP ERROR " .. tostring(text)); return false end
  return BC.write_atomic("battle_snap.txt", text)
end
function BC.snap_tick()
  if BC.broken then return end
  BC.tick_name = "snap"
  pcall(BC.build)
  pcall(BC.sense)
  pcall(BC.guards)
  pcall(BC.clock_rules)
  BC.snap_write()
  pcall(BC.mem_note)
  BC.tick_name = "-"
end
function BC.mem_note()
  local now = BC.now()
  if BC.mem_t and now - BC.mem_t < 30 then return end
  local dt = BC.mem_t and (now - BC.mem_t) or nil
  BC.mem_t = now
  local kb = collectgarbage("count")
  local rate = "-"
  if dt and dt > 0 then
    local n = BC.ncalls + BC.nwrap * 900000
    rate = string.format("%.0f", (n - (BC.mem_n or 0)) / dt)
    BC.mem_n = n
  else BC.mem_n = BC.ncalls + BC.nwrap * 900000 end
  BC.log(string.format("MEM lua %.0f KB; game calls %d (+%d x 900000), %s a second", kb, BC.ncalls, BC.nwrap, rate))
end

BC.VERB = { mv = true, at = true, hl = true, wd = true, bh = true, tp = true, go = true, fb = true, pa = true, fm = true }
BC.BEHAV = { fire_at_will = true, skirmish = true }
BC.FORMS = { form_pike_wall = true, form_hoplite_phalanx = true }
local COALESCE = { mv = true, at = true, hl = true, pa = true }
local DIRECT = { mv = true, at = true, hl = true, wd = true }

function BC.nearest_foe(rec)
  local bd, bid = 999999, nil
  for _, e in ipairs(BC.U) do
    if e.a ~= rec.a and e.st == 0 and e.x and rec.x then
      local d = math.sqrt((e.x - rec.x) ^ 2 + (e.z - rec.z) ^ 2)
      if d < bd then bd, bid = d, e.id end
    end
  end
  return bd, bid
end

function BC.out_of_planner(rec)
  if not rec.inpl or not rec.pl then return 0 end
  local ok = pcall(function() rec.pl:remove_units(rec.u) end); BC.ec("planner:remove_units", rec.id)
  rec.lastmv = nil
  if not ok then
    BC.n_rmfail = (BC.n_rmfail or 0) + 1
    if BC.n_rmfail <= 20 then BC.log("PLANNER remove failed " .. rec.id .. " (still marked as in its planner)") end
    return 1
  end
  rec.inpl = false
  rec.pl_obj, rec.pl_t = nil, nil
  return 1
end
function BC.read_orders(a)
  local S = BC.S[a]
  local head, rest = nil, nil
  pcall(function()
    local f = io.open(BC.dir .. "battle_orders_a" .. a .. ".txt", "r")
    if not f then return end
    head = f:read("*l")
    if head then
      local hs0 = kv(string.gsub(head, " ", "|"))
      if not (tonumber(hs0.seq) == S.seq and hs0.run == S.run) then rest = f:read("*a") end
    end
    f:close()
  end)
  if not head or not rest then return end
  head = string.gsub(head, "\r", "")
  local hs = kv(string.gsub(head, " ", "|"))
  local seq = tonumber(hs.seq)
  if string.sub(head, 1, 7) ~= "ORDERS " or tonumber(hs.a) ~= a or not seq or not hs.run then
    if not S.bad_head then S.bad_head = true; BC.log("ORDERS a=" .. a .. " file head not understood: " .. string.sub(head, 1, 60)) end
    return
  end
  local ls = lines_of(rest)
  if ls[#ls] ~= ("END " .. hs.seq) then return end
  if hs.run ~= S.run then
    if S.run then BC.log("ORDERS a=" .. a .. " new headquarters run " .. hs.run .. " (was " .. S.run .. "): order ids start again") end
    S.run = hs.run; S.last = 0; S.pending = {}
  end
  S.seq = seq; S.seq_t = BC.now()
  local have = {}
  for _, o in ipairs(S.pending) do have[o.n] = true end
  for j = 1, #ls - 1 do
    local ln = ls[j]
    if string.sub(ln, 1, 2) == "O|" then
      local o = kv(ln)
      local n = tonumber(o.n)
      if n and n > S.last and not have[n] then o.n = n; S.pending[#S.pending + 1] = o; have[n] = true end
    end
  end
  table.sort(S.pending, function(p, q) return p.n < q.n end)
end
function BC.reject(S, o, why)
  S.rejected = S.rejected + 1
  if S.rejected <= 50 then BC.log(string.format("REJECT a=%d n=%s %s %s: %s", S.a, tostring(o.n), tostring(o.v), tostring(o.u), why)) end
end
local function num(s, lo, hi) local x = tonumber(s); if not BC.isnum(x) or x < lo or x > hi then return nil end return x end

function BC.apply(S, o)
  local verb = o.v
  if not BC.VERB[verb] then BC.reject(S, o, "unknown verb"); return 0 end
  if S.fb and verb ~= "go" then BC.reject(S, o, "side is with the game's planner"); return 0 end
  local e = tonumber(o.e)
  if e and BC.now() > e then S.expired = S.expired + 1; return 0 end
  if verb == "go" then return BC.go_order(S) end
  if verb == "fb" then BC.fallback(S.a, "headquarters asked"); return 2 end
  local rec = BC.byid[o.u or ""]
  if not rec then BC.reject(S, o, "no such unit"); return 0 end
  if rec.a ~= S.a then BC.reject(S, o, "not our unit"); return 0 end
  if rec.st == 2 then return 0 end
  if verb == "tp" then
    if BC.started then BC.reject(S, o, "placing only before the battle"); return 0 end
    local x, z = num(o.x, -BC.CFG.max_xy, BC.CFG.max_xy), num(o.z, -BC.CFG.max_xy, BC.CFG.max_xy)
    local d, w = num(o.d, -720, 720), num(o.w, 1, 400)
    if not (x and z and d and w) then BC.reject(S, o, "bad numbers"); return 0 end
    local ok = pcall(function() rec.uc:teleport_to_location(v(x, z), d % 360, w) end); BC.ec("teleport_to_location", rec.id)
    if not ok then BC.reject(S, o, "call failed"); return 1 end
    rec.o = o.n
    return 1
  end
  if not BC.started then BC.reject(S, o, "unit orders only once the battle has started"); return 0 end
  if rec.st == 1 then return 0 end
  local pre = 0
  if rec.routed then
    rec.routed = nil
    rec.lastmv = nil
    if rec.inpl then pre = BC.out_of_planner(rec); BC.log("RALLIED " .. rec.id .. ": out of its planner before its first order") end
  end
  if verb == "fm" then return pre + BC.form_order(S, o, rec) end
  if verb == "pa" then return pre + BC.planner_attack(S, o, rec) end
  local calls = pre
  if DIRECT[verb] then calls = calls + BC.out_of_planner(rec) end
  if verb == "mv" then
    local x, z = num(o.x, -BC.CFG.max_xy, BC.CFG.max_xy), num(o.z, -BC.CFG.max_xy, BC.CFG.max_xy)
    local d, w = num(o.d, -720, 720), num(o.w, 1, 400)
    if not (x and z and d and w) then BC.reject(S, o, "bad numbers"); return 0 end
    d = d % 360
    local run = (o.r == "1")
    local L = rec.lastmv
    if calls == 0 and L and BC.now() - (L.t or -999) < BC.CFG.mv_repeat_s and math.abs(L.x - x) <= BC.CFG.mv_same_m and math.abs(L.z - z) <= BC.CFG.mv_same_m and math.abs(L.d - d) <= BC.CFG.mv_same_deg and L.w == w and L.run == run then
      rec.o = o.n; return 0
    end
    local ok = pcall(function() rec.uc:goto_location_angle_width(v(x, z), d, w, run) end); BC.ec("goto_location_angle_width", rec.id)
    if not ok then rec.lastmv = nil; BC.reject(S, o, "call failed"); return calls + 1 end
    rec.lastmv = { x = x, z = z, d = d, w = w, run = run, t = BC.now() }
    rec.o = o.n
    return calls + 1
  end
  rec.lastmv = nil
  local ok = true
  if verb == "at" then
    local tg = BC.byid[o.t or ""]
    if not tg or tg.a == S.a then BC.reject(S, o, "bad target"); return 0 end
    if tg.st ~= 0 then return 0 end
    ok = pcall(function() rec.uc:attack_unit(tg.u, true, true) end); BC.ec("attack_unit", rec.id)
  elseif verb == "hl" then
    ok = pcall(function() rec.uc:halt() end); BC.ec("halt", rec.id)
  elseif verb == "wd" then
    ok = pcall(function() rec.uc:withdraw(true) end); BC.ec("withdraw", rec.id)
  elseif verb == "bh" then
    if not BC.BEHAV[o.b or ""] then BC.reject(S, o, "bad behaviour"); return 0 end
    local on = (o.on == "1")
    ok = pcall(function() rec.uc:change_behaviour_active(o.b, on) end); BC.ec("change_behaviour_active", rec.id)
  end
  if not ok then BC.reject(S, o, "call failed"); return calls + 1 end
  rec.o = o.n
  return calls + 1
end

function BC.pa_direct(S, o, rec, tg, why)
  rec.pa_bad = true
  local calls = BC.out_of_planner(rec)
  local ok = pcall(function() rec.uc:attack_unit(tg.u, true, true) end); BC.ec("attack_unit", rec.id)
  BC.npd = (BC.npd or 0) + 1
  if BC.npd <= 50 then BC.log(string.format("PA_DIRECT %s attacks %s directly: %s", rec.id, tg.id, tostring(why))) end
  if not ok then BC.reject(S, o, "direct attack failed too"); return calls + 1 end
  rec.o = o.n
  return calls + 1
end

function BC.planner_attack(S, o, rec)
  local tg = BC.byid[o.t or ""]
  if not tg or tg.a == S.a then BC.reject(S, o, "bad target"); return 0 end
  if tg.st ~= 0 then return 0 end
  rec.lastmv = nil
  if rec.pa_bad then
    if rec.pl_obj == "direct:" .. tg.id and BC.now() - (rec.pl_t or -999) < BC.CFG.pl_same_s then rec.o = o.n; return 0 end
    rec.pl_obj, rec.pl_t = "direct:" .. tg.id, BC.now()
    return BC.pa_direct(S, o, rec, tg, "this unit's planner failed before")
  end
  local obj = "at:" .. tg.id
  if rec.inpl and rec.pl_obj == obj and BC.now() - (rec.pl_t or -999) < BC.CFG.pl_same_s then rec.o = o.n; return 0 end
  local calls = 0
  if not rec.pl then
    local al = BC.al[rec.a]
    if not al then BC.reject(S, o, "no alliance"); return 0 end
    local ok, p = pcall(function() return al:create_ai_unit_planner() end); BC.ec("create_ai_unit_planner", rec.id)
    calls = calls + 1
    if not ok or not p then return calls + BC.pa_direct(S, o, rec, tg, "planner not made: " .. tostring(p)) end
    rec.pl = p
  end
  if not rec.inpl then
    local ok, err = pcall(function() rec.pl:add_units(rec.u) end); BC.ec("planner:add_units", rec.id)
    calls = calls + 1
    if not ok then return calls + BC.pa_direct(S, o, rec, tg, "add_units failed: " .. tostring(err)) end
    rec.inpl = true
  end
  local ok, err = pcall(function() rec.pl:attack_unit(tg.u) end); BC.ec("planner:attack_unit", rec.id)
  calls = calls + 1
  if not ok then return calls + BC.pa_direct(S, o, rec, tg, "planner attack failed: " .. tostring(err)) end
  if rec.pl_obj ~= obj then
    BC.npa = (BC.npa or 0) + 1
    if BC.npa <= 300 then BC.log(string.format("PA %s planner attacks %s (%.0f m)", rec.id, tg.id, math.sqrt(((tg.x or 0) - (rec.x or 0)) ^ 2 + ((tg.z or 0) - (rec.z or 0)) ^ 2))) end
  end
  rec.pl_obj, rec.pl_t = obj, BC.now()
  rec.o = o.n
  return calls
end

function BC.form_order(S, o, rec)
  local ab = o.b or ""
  if not BC.FORMS[ab] then BC.reject(S, o, "not a formation we use"); return 0 end
  rec.fm_n = rec.fm_n or 0
  local on_now = (rec.fm_n % 2) == 1
  local want = (o.on == "1")
  if want == on_now then BC.reject(S, o, "formation already " .. (on_now and "on" or "off") .. " by our count"); return 0 end
  if rec.fm_n >= BC.CFG.fm_max then BC.reject(S, o, "formation calls used up"); return 0 end
  if BC.now() - (rec.fm_t or -999) < BC.CFG.fm_gap_s then BC.reject(S, o, "formation call too soon"); return 0 end
  if rec.fm_ab and rec.fm_ab ~= ab then BC.reject(S, o, "a different formation than before"); return 0 end
  local d, fid = BC.nearest_foe(rec)
  local ok, err = pcall(function() rec.uc:perform_special_ability(ab) end); BC.ec("perform_special_ability", rec.id)
  if not ok then BC.reject(S, o, "formation call failed: " .. tostring(err)); return 1 end
  rec.fm_n = rec.fm_n + 1
  rec.fm_t = BC.now()
  rec.fm_ab = ab
  rec.lastmv = nil
  rec.o = o.n
  BC.log(string.format("FORM %s %s %s (call %d); nearest enemy %s at %.0f m; in planner %s", rec.id, ab, want and "on" or "off", rec.fm_n, tostring(fid), d, rec.inpl and "yes" or "no"))
  return 1
end
function BC.act_side(S, budget)
  if #S.pending == 0 then return 0 end

  local newest = {}
  for _, o in ipairs(S.pending) do if COALESCE[o.v] and o.u then newest[o.u] = o.n end end
  local used, k = 0, 0
  for j, o in ipairs(S.pending) do
    if used >= budget or BC.broken then break end
    k = j
    S.last = o.n
    if not (COALESCE[o.v] and newest[o.u] ~= o.n) then
      local ok, c = pcall(BC.apply, S, o)
      if ok then used = used + c; if c > 0 then S.applied = S.applied + 1 end
      else BC.reject(S, o, "error " .. tostring(c)) end
    end
  end
  local rest = {}
  for j = k + 1, #S.pending do rest[#rest + 1] = S.pending[j] end
  S.pending = rest
  return used
end
function BC.act_tick()
  if BC.broken or not BC.built then return end
  BC.tick_name = "act"
  for a = 1, 2 do pcall(BC.read_orders, a) end
  local budget = BC.CFG.cap
  BC.turn = (BC.turn or 0) % 2 + 1
  local first = BC.S[BC.turn]
  local second = BC.S[3 - BC.turn]
  local ok, u1 = pcall(BC.act_side, first, math.ceil(budget / 2))
  u1 = ok and u1 or 0
  pcall(BC.act_side, second, budget - u1)
  pcall(BC.go_watch)
  BC.tick_name = "-"
end

function BC.go_order(S)
  if BC.started then return 0 end
  if BC.go_asked then return 0 end
  BC.go_asked = true
  BC.go_n = 0
  BC.go_click()
  return 1
end
function BC.go_click()
  if BC.started or BC.broken then return end
  BC.go_n = BC.go_n + 1
  BC.go_t = BC.now()
  local res = "?"
  local ok, err = pcall(function()
    local c = bm:ui_component("button_battle_start"); BC.ec("ui_component")
    if not c then res = "no button"; return end
    local r = UIComponent(c):SimulateClick(); BC.ec("SimulateClick")
    res = tostring(r)
  end)
  BC.log(string.format("GO click %d: %s", BC.go_n, ok and res or ("error " .. tostring(err))))
end
function BC.go_watch()
  if not BC.go_asked or BC.started or BC.go_failed then return end
  if BC.now() - (BC.go_t or 0) < BC.CFG.go_wait_s then return end
  if BC.go_n >= BC.CFG.go_tries then
    BC.go_failed = true
    BC.log("GO FAILED after " .. BC.go_n .. " clicks: click Start Battle manually")
    BC.glog("GO_FAILED clicks=" .. BC.go_n)
    return
  end
  BC.go_click()
end

function BC.fallback(a, why)
  local S = BC.S[a]
  if not S or S.fb or BC.broken then return end
  S.fb = true
  S.pending = {}
  local mine, foes = {}, {}
  for _, r in ipairs(BC.U) do
    if r.st ~= 2 then if r.a == a then mine[#mine + 1] = r.su else foes[#foes + 1] = r.su end end
  end
  for _, r in ipairs(BC.U) do if r.a == a and r.inpl then pcall(BC.out_of_planner, r) end end
  BC.log(string.format("FALLBACK a=%d (%s): %d units to the game's planner, attacking %d", a, why, #mine, #foes))
  BC.glog(string.format("FALLBACK side=%d why=%s", a, string.gsub(why, " ", "_")))
  if #mine == 0 or #foes == 0 then return end
  local ok, err = pcall(function()
    local sai = script_ai_planner:new("BC_fb_" .. a, mine); BC.ec("planner new")
    if sai then sai:attack_force(foes); BC.ec("attack_force"); S.sai = sai end
  end)
  if not ok then BC.log("FALLBACK a=" .. a .. " error " .. tostring(err)) end
end

function BC.guards()
  for a = 1, 2 do
    local S = BC.S[a]
    if S and S.sai and not S.sai_done then
      local ok, standing = pcall(function() return S.sai:any_controlled_sunit_standing() end)
      if ok and standing == false then
        pcall(function() S.sai.bm:remove_process(S.sai.name) end); BC.ec("remove_process")
        S.sai_done = true
        BC.log("PLANNER " .. tostring(S.sai.name) .. " has no standing unit: its re-issue removed")
      end
    end
  end
end

function BC.clock_rules()
  if not BC.started or BC.ended then return end
  local clk, now = BC.clock(), BC.now()
  for a = 1, 2 do
    local S = BC.S[a]
    if S and not S.fb then
      if S.seq_t and now - S.seq_t > BC.CFG.silent_s then BC.fallback(a, "headquarters silent " .. string.format("%.0f", now - S.seq_t) .. " s")
      elseif not S.seq_t and clk > BC.CFG.first_s then BC.fallback(a, "no orders file by " .. BC.CFG.first_s .. " s") end
    end
  end
  if clk >= BC.CFG.release_s and not BC.released then
    BC.released = true
    for a = 1, 2 do BC.fallback(a, string.format("%d minutes", BC.CFG.release_s / 60)) end
  end
  if clk >= BC.CFG.end_s and not BC.end_asked then
    BC.end_asked = true
    BC.log(string.format("END %d minutes: ending the battle", BC.CFG.end_s / 60))
    bm:end_battle()
  end
end

BC.tm_errs = 0
function BC.tm_tick(self)
  local failsafe = true
  while true do
    if #self.callback_list == 0 then break end
    local e = self.callback_list[1]
    if e.calltime < timestamp_tick + self.callback_leeway then
      table.remove(self.callback_list, 1)
      local ok, err = pcall(e.callback)
      if not ok then
        BC.tm_errs = BC.tm_errs + 1
        if BC.tm_errs <= 20 or BC.tm_errs % 50 == 0 then
          pcall(function() BC.log("TIMER ERROR " .. BC.tm_errs .. " in callback '" .. tostring(e.entryname) .. "': " .. tostring(err)) end)
        end
      end
    else
      break
    end
  end
  self:unregister_timer("timer_manager_tick_callback", failsafe)
  if #self.callback_list > 0 then
    self:register_repeating_timer("timer_manager_tick_callback", self.callback_list[1].calltime - timestamp_tick, true)
  end
end
function BC.protect_timers()
  local tm = __timer_manager
  if type(tm) ~= "table" or type(tm.callback_list) ~= "table" then
    if not BC.tm_said then BC.tm_said = true; BC.log("TIMERS no game timer manager found: not protected") end
    return false
  end
  if tm.tick_callback ~= BC.tm_tick then
    tm.tick_callback = BC.tm_tick
    BC.log("TIMERS callbacks run under pcall")
  end
  if not BC.tm_watch_on then
    BC.tm_watch_on = true
    pcall(function() tm:register_repeating_timer("BC_tm_watch", 1000) end)
  end
  return true
end
function BC_tm_watch()
  pcall(function()
    local tm = __timer_manager
    if type(tm) ~= "table" or #tm.callback_list == 0 then return end
    if tm.tick_callback ~= BC.tm_tick then tm.tick_callback = BC.tm_tick end
    local late = timestamp_tick - tm.callback_list[1].calltime
    if late > 3000 then
      tm:unregister_timer("timer_manager_tick_callback", true)
      tm:register_repeating_timer("timer_manager_tick_callback", 100, true)
      BC.tm_rearm = (BC.tm_rearm or 0) + 1
      if BC.tm_rearm <= 20 then BC.log(string.format("TIMERS re-armed: the next callback ('%s') was %d ms overdue (%d)", tostring(tm.callback_list[1].entryname), late, BC.tm_rearm)) end
    end
  end)
end
BC.ENTRY_NAMES = { "timer_manager_tick_callback", "tick_increment_counter", "battle_manager_tick_watch_counter", "battle_manager_phase_change",
  "Battle_Manager_Battle_Results", "Esc_Key_Pressed" }
BC.entry_wrapped = {}
BC.entry_errs = 0
function BC.wrap_entries()
  local envs = { _G }
  pcall(function() local E = getfenv(1); if E ~= _G then envs[#envs + 1] = E end end)
  local n = 0
  for _, E in ipairs(envs) do
    for _, name in ipairs(BC.ENTRY_NAMES) do
      local f = rawget(E, name)
      if type(f) == "function" and not BC.entry_wrapped[f] then
        local orig = f
        local w = function(...)
          local r = { pcall(orig, ...) }
          if r[1] then return unpack(r, 2) end
          BC.entry_errs = BC.entry_errs + 1
          if BC.entry_errs <= 20 or BC.entry_errs % 50 == 0 then
            pcall(function() BC.log("ENTRY ERROR " .. BC.entry_errs .. " in " .. name .. ": " .. tostring(r[2])) end)
          end
        end
        BC.entry_wrapped[w] = true
        rawset(E, name, w)
        n = n + 1
      end
    end
  end
  if n > 0 then BC.log("ENTRY " .. n .. " entry functions wrapped") end
  return n
end

function BC.start_timers()
  if BC.timers_on then return end
  BC.timers_on = true
  bm:repeat_callback(function() BC.snap_tick() end, BC.CFG.snap_ms, "BC_snap")
  bm:repeat_callback(function() BC.act_tick() end, BC.CFG.act_ms, "BC_act")
end
function BC.on_deployment()
  pcall(BC.wrap_entries)
  pcall(BC.protect_timers)
  BC.t0 = BC.t0 or timestamp_tick
  pcall(BC.build)
  BC.start_timers()
  BC.snap_tick()
  BC.log("DEPLOYMENT units listed")
end
function BC.on_deployed()
  if BC.started then return end
  pcall(BC.build)
  BC.started = true
  BC.start_t = BC.now()
  pcall(BC.wrap_entries)
  pcall(BC.protect_timers)
  BC.start_timers()
  BC.log("BATTLE started" .. (BC.go_asked and (" (after GO click " .. tostring(BC.go_n) .. ")") or ""))
  BC.glog("BATTLE_START")
  pcall(BC.snap_write)
end
function BC.on_victory()
  if BC.ended then return end
  BC.ended = true
  local men = { 0, 0 }
  for _, r in ipairs(BC.U) do if r.st == 0 then men[r.a] = men[r.a] + (r.men or 0) end end
  BC.log(string.format("RESULT victory countdown at %.0f s: men standing %d v %d", BC.clock(), men[1], men[2]))
  BC.glog(string.format("BATTLE_END t=%.0f men1=%d men2=%d", BC.clock(), men[1], men[2]))
  pcall(BC.snap_write)
  bm:callback(function() bm:end_battle() end, 10000)
end
function BC.install()
  pcall(BC.wrap_entries)
  pcall(BC.protect_timers)
  BC.t0 = timestamp_tick
  BC.log("LOADED build_id=" .. BB.build_id .. " dir=" .. BC.dir)
  bm:register_phase_change_callback("Deployment", function() BC.on_deployment() end)
  bm:register_phase_change_callback("Deployed", function() BC.on_deployed() end)
  bm:setup_victory_callback(function() BC.on_victory() end)
end
if bm and script_unit then BC.install() end

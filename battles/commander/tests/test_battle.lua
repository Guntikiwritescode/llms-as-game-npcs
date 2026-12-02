-- Offline tests of battle.lua on the fake game.
-- Usage: lua test_battle.lua battle.lua FOLDER/
local BATTLE, DIR = arg[1], arg[2]
assert(BATTLE and DIR, "usage: lua test_battle.lua <battle.lua> <folder>/")
BC_DIR = DIR
local here = string.match(arg[0], "^(.*)/[^/]*$") or "."
dofile(here .. "/fake_game.lua")

local FAILS, STARTED, DONE = 0, 0, 0
local CUR
local function begin(name) CUR = { name = name, fails = {}, n = 0 }; STARTED = STARTED + 1 end
local function check(cond, msg) CUR.n = CUR.n + 1; if not cond then CUR.fails[#CUR.fails + 1] = msg end end
local function finish()
  DONE = DONE + 1
  if #CUR.fails > 0 then FAILS = FAILS + 1; print(string.format("scenario %s: FAILED %d of %d: %s", CUR.name, #CUR.fails, CUR.n, table.concat(CUR.fails, " ; "))) end
end
local function readf(name) local f = io.open(DIR .. name, "r"); if not f then return nil end; local t = f:read("*a"); f:close(); return t end
local function writef(name, text) local f = assert(io.open(DIR .. name, "w")); f:write(text); f:close() end
local function rmf(name) os.remove(DIR .. name) end
local function count_in(text, pat) local n = 0; for _ in string.gmatch(text or "", pat) do n = n + 1 end return n end
local function clean()
  for _, n in ipairs({ "battle_log.txt", "battle_snap.txt", "battle_units.txt", "battle_break.txt", "from_game.log", "battle_orders_a1.txt", "battle_orders_a2.txt" }) do rmf(n) end
end
local function logtext() return readf("battle_log.txt") or "" end
local SEQ = { 0, 0 }
RUN = "7001"
local function orders(a, lines, opts)
  opts = opts or {}
  SEQ[a] = SEQ[a] + 1
  local seq = opts.seq or SEQ[a]
  local t = { "ORDERS a=" .. a .. " run=" .. (opts.run or RUN) .. " seq=" .. seq }
  for _, l in ipairs(lines) do t[#t + 1] = l end
  if not opts.no_end then t[#t + 1] = "END " .. (opts.end_seq or seq) end
  writef("battle_orders_a" .. a .. ".txt", table.concat(t, "\n") .. "\n")
end
local function uid(s, i) return "a" .. s .. ".1." .. i end
local function fu(s, i) return FAKE.armies[s][1][i] end
local function snap_units()
  local t = {}
  for ln in string.gmatch(readf("battle_snap.txt") or "", "[^\n]+") do
    local id, x, z, y, m, st, o, vz, fmn, inpl = string.match(ln, "^U|([^|]+)|([^|]+)|([^|]+)|([^|]+)|([^|]+)|([^|]+)|([^|]+)|([^|]+)|([^|]+)|([^|]+)$")
    if id then t[id] = { x = tonumber(x), z = tonumber(z), y = tonumber(y), men = tonumber(m), st = tonumber(st), o = tonumber(o), vis = tonumber(vz), fm = tonumber(fmn), pl = tonumber(inpl) } end
  end
  return t
end
local function snap_head() return string.match(readf("battle_snap.txt") or "", "^[^\n]*") or "" end
local function heartbeat(a) orders(a, {}) end
local function run_hb(secs, sides)
  local left = secs
  while left > 0 and not FAKE.ended do
    local s = math.min(2, left)
    for _, a in ipairs(sides or { 1, 2 }) do heartbeat(a) end
    FAKE.run(s); left = left - s
  end
end
local function start_battle()
  orders(1, { "O|n=1|v=go" })
  FAKE.run(1.5)
  return FAKE.started
end

begin("set-up")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
local ut = readf("battle_units.txt") or ""
check(string.match(ut, "^UNITS n=36 ") ~= nil, "units file head: " .. string.sub(ut, 1, 40))
check(count_in(ut, "\nD|") == 36, "36 D lines")
check(string.match(ut, "\nEND 36\n$") ~= nil, "units END 36")
local all_ctl = true
for _, u in ipairs(FAKE.units) do if not u.ctl then all_ctl = false end end
check(all_ctl, "every unit under our control")
check((FAKE.calls_ph["deploy:bearing"] or 0) == 36, "bearing only inside script_unit:new (36 at set-up), got " .. tostring(FAKE.calls_ph["deploy:bearing"]))
local h = snap_head()
check(string.match(h, "^SNAP seq=1 ") ~= nil and string.match(h, "ph=deploy") ~= nil, "first snapshot head: " .. h)
local sn = readf("battle_snap.txt") or ""
check(string.match(sn, "\nEND 1\n$") ~= nil, "snapshot END equals seq")
check(count_in(sn, "\nU|") == 36, "36 U lines")
check(string.match(sn, "\nA|1|last=0|") ~= nil, "A line side 1")
check(#FAKE.errors == 0, "no errors: " .. table.concat(FAKE.errors, ","))
finish()

begin("deployment")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
orders(1, { "O|n=1|v=tp|u=" .. uid(1, 5) .. "|x=-50|z=-250|d=0|w=40", "O|n=2|v=mv|u=" .. uid(1, 6) .. "|x=0|z=0|d=0|w=30|r=0" })
FAKE.run(0.6)
check(math.abs(fu(1, 5).x + 50) < 0.01 and math.abs(fu(1, 5).z + 250) < 0.01, "teleported during deployment")
check(string.match(logtext(), "REJECT a=1 n=2 mv") ~= nil, "a move before the start is refused")
check(not FAKE.started, "not started yet")
orders(1, { "O|n=3|v=go" })
FAKE.run(1.0)
check(FAKE.clicks == 1, "one click, got " .. FAKE.clicks)
check(FAKE.started, "battle started by the click")
check(string.match(logtext(), "BATTLE started %(after GO click 1%)") ~= nil, "start logged")
orders(1, { "O|n=4|v=tp|u=" .. uid(1, 5) .. "|x=0|z=0|d=0|w=40" })
FAKE.run(0.6)
check(math.abs(fu(1, 5).x + 50) < 0.01, "no teleport once started")
check(#FAKE.errors == 0, "no errors: " .. table.concat(FAKE.errors, ","))
finish()

begin("GO fails")
clean(); FAKE.load(BATTLE, { click_works = false })
FAKE.run(0.1)
orders(1, { "O|n=1|v=go" })
FAKE.run(0.6)
run_hb(40, { 1 })
check(FAKE.clicks == 3, "three clicks, got " .. FAKE.clicks)
check(string.match(logtext(), "GO FAILED after 3 clicks") ~= nil, "GO FAILED logged")
check(not FAKE.started, "not started")
finish()

begin("orders in battle")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
check(start_battle(), "started")
local before = FAKE.calls.goto_location_angle_width or 0
orders(1, { "O|n=10|v=mv|u=" .. uid(1, 5) .. "|x=-40|z=-200|d=10|w=35|r=1",
            "O|n=11|v=mv|u=" .. uid(1, 6) .. "|x=-10|z=-200|d=0|w=35|r=0",
            "O|n=12|v=mv|u=" .. uid(1, 6) .. "|x=20|z=-190|d=0|w=35|r=0",
            "O|n=13|v=at|u=" .. uid(1, 7) .. "|t=" .. uid(2, 7),
            "O|n=14|v=bh|u=" .. uid(1, 2) .. "|b=fire_at_will|on=1",
            "O|n=15|v=hl|u=" .. uid(1, 8) })
FAKE.run(0.6)
local o5, o6 = fu(1, 5).ord, fu(1, 6).ord
check(o5 and o5.k == "goto" and o5.x == -40 and o5.z == -200 and o5.face == 10 and o5.w == 35 and o5.run == true, "mv applied with its numbers")
check(o6 and o6.k == "goto" and o6.x == 20, "the newest move of a unit wins")
check((FAKE.calls.goto_location_angle_width or 0) - before == 2, "two goto calls (one per unit), got " .. ((FAKE.calls.goto_location_angle_width or 0) - before))
check(fu(1, 7).ord and fu(1, 7).ord.k == "attack" and fu(1, 7).ord.tgt == fu(2, 7), "attack applied")
check(fu(1, 2).beh and fu(1, 2).beh.fire_at_will == true, "behaviour applied")
check(fu(1, 8).ord and fu(1, 8).ord.k == "halt", "halt applied")
FAKE.run(2.0)
local su = snap_units()
check(su[uid(1, 6)] and su[uid(1, 6)].o == 12, "snapshot tells order 12 for unit 6")
check(string.match(readf("battle_snap.txt") or "", "\nA|1|last=15|") ~= nil, "A line last=15")

local g0 = FAKE.calls.goto_location_angle_width
orders(1, { "O|n=16|v=mv|u=" .. uid(1, 6) .. "|x=20|z=-190|d=0|w=35|r=0" })
FAKE.run(0.6)
check(FAKE.calls.goto_location_angle_width == g0, "a repeated move makes no call")

orders(1, { "O|n=9|v=hl|u=" .. uid(1, 5) })
FAKE.run(0.6)
check(fu(1, 5).ord.k == "goto", "an old order id is ignored")
check(#FAKE.errors == 0, "no errors: " .. table.concat(FAKE.errors, ","))
finish()

begin("cap per tick and turns")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
local l1, l2 = {}, {}
for i = 2, 17 do l1[#l1 + 1] = string.format("O|n=%d|v=mv|u=%s|x=%d|z=-250|d=0|w=30|r=0", 100 + i, uid(1, i), i * 10) end
for i = 2, 17 do l2[#l2 + 1] = string.format("O|n=%d|v=mv|u=%s|x=%d|z=250|d=180|w=30|r=0", 100 + i, uid(2, i), i * 10) end
orders(1, l1); orders(2, l2)
local g1 = FAKE.calls.goto_location_angle_width or 0
FAKE.run(0.5)
local d1 = (FAKE.calls.goto_location_angle_width or 0) - g1
check(d1 <= 6 and d1 >= 5, "at most 6 calls in one tick, got " .. d1)
FAKE.run(3.0)
check((FAKE.calls.goto_location_angle_width or 0) - g1 == 32, "all 32 moves applied over a few ticks, got " .. ((FAKE.calls.goto_location_angle_width or 0) - g1))
local m1, m2 = 0, 0
for i = 2, 17 do if fu(1, i).ord then m1 = m1 + 1 end; if fu(2, i).ord then m2 = m2 + 1 end end
check(m1 == 16 and m2 == 16, "both sides served")
finish()

begin("bad input")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
orders(1, { "garbage line", "O|n=20|v=mv|u=" .. uid(1, 9) .. "|x=nan|z=0|d=0|w=30|r=0", "O|n=21|v=mv|u=" .. uid(1, 10) .. "|x=1e300|z=0|d=0|w=30|r=0",
            "O|n=22|v=mv|u=nobody|x=0|z=0|d=0|w=30|r=0", "O|n=23|v=mv|u=" .. uid(2, 5) .. "|x=0|z=0|d=0|w=30|r=0", "O|n=24|v=dance|u=" .. uid(1, 11),
            "O|n=25|v=at|u=" .. uid(1, 12) .. "|t=" .. uid(1, 6), "O|n=26|v=bh|u=" .. uid(1, 13) .. "|b=explode|on=1", "O|n=27|v=mv|u=" .. uid(1, 14) .. "|x=0|z=0|w=30|r=0",
            "O|n=x|v=hl|u=" .. uid(1, 5), "O|n=28|v=mv|u=" .. uid(1, 5) .. "|x=5|z=-260|d=400|w=30|r=0" })
FAKE.run(2.0)
local lg = logtext()
check(count_in(lg, "REJECT a=1") == 8, "8 rejected, got " .. count_in(lg, "REJECT a=1"))
check(fu(1, 5).ord and fu(1, 5).ord.k == "goto" and fu(1, 5).ord.x == 5 and fu(1, 5).ord.face == 40, "the good order after them applied (400 deg -> 40)")

orders(1, { "O|n=30|v=hl|u=" .. uid(1, 5) }, { no_end = true })
FAKE.run(0.6)
check(fu(1, 5).ord.k == "goto", "half-written file not used")
orders(1, { "O|n=30|v=hl|u=" .. uid(1, 5) }, { end_seq = 999 })
FAKE.run(0.6)
check(fu(1, 5).ord.k == "goto", "END not equal to seq: not used")
orders(1, { "O|n=30|v=hl|u=" .. uid(1, 5) })
FAKE.run(0.6)
check(fu(1, 5).ord.k == "halt", "the complete file is used")
writef("battle_orders_a1.txt", "rubbish\nmore\n")
FAKE.run(0.6)
check(string.match(logtext(), "file head not understood") ~= nil, "bad head logged once")
check(#FAKE.errors == 0, "no errors: " .. table.concat(FAKE.errors, ","))
finish()

begin("silent headquarters")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
heartbeat(2)
run_hb(20, { 1, 2 })
check(not BC.S[1].fb and not BC.S[2].fb, "no fallback while both write")
run_hb(36, { 2 })
check(BC.S[1].fb, "side 1 to the game's planner after 30 s silent")
check(not BC.S[2].fb, "side 2 still ours")
check(string.match(logtext(), "FALLBACK a=1 %(headquarters silent") ~= nil, "fallback logged")
check((FAKE.calls.attack_force or 0) == 1, "attack_force once")
orders(1, { "O|n=50|v=hl|u=" .. uid(1, 5) })
FAKE.run(0.6)
check(string.match(logtext(), "REJECT a=1 n=50 hl .*game's planner") ~= nil, "orders for a fallen-back side are refused")

for _, u in ipairs(FAKE.units) do if u.side == 1 then u.men = 0 end end
FAKE.run(4.0)
check(string.match(logtext(), "PLANNER SAI_BC_fb_1 has no standing unit") ~= nil, "planner guard fired")
local planner_err = false
for _, e in ipairs(FAKE.errors) do if string.match(e, "615") then planner_err = true end end
check(not planner_err, "no planner error")
finish()

begin("no orders file")
clean(); FAKE.load(BATTLE, { deploy_s = 1 })
FAKE.run(1.5)
check(FAKE.started, "started by itself")
FAKE.run(85)
check(not BC.S[1].fb, "no fallback before 90 s")
FAKE.run(10)
check(BC.S[1].fb and BC.S[2].fb, "both sides to the planner at 90 s")
finish()

begin("20 and 30 minutes")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
for _, u in ipairs(FAKE.units) do u.str = 0 end
local t0 = FAKE.t
while FAKE.t - t0 < 1199 do run_hb(10) end
check(not BC.S[1].fb, "no fallback before 20 min")
run_hb(6)
check(BC.S[1].fb and BC.S[2].fb, "both sides to the planner at 20 min")
for _, u in ipairs(FAKE.units) do u.ord = nil end
while FAKE.t - t0 < 1790 and not FAKE.ended do FAKE.run(10) end
check(not FAKE.ended, "not ended before 30 min")
FAKE.run(15)
check(FAKE.ended, "ended at 30 min")
finish()

begin("break")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
run_hb(10)
local real_sub = string.sub
local n0 = FAKE.ncalls
FAKE.on_call = function(name) if name == "is_routing" and FAKE.ncalls > n0 + 50 then string.sub = function(...) local a = { ... }; return a[#a] end; FAKE.on_call = nil end end
run_hb(4)
string.sub = real_sub
local n1 = FAKE.ncalls
run_hb(20)
check(BC.broken, "broken seen")
check(FAKE.ncalls == n1, "no game call after the break (" .. (FAKE.ncalls - n1) .. ")")
local bk = readf("battle_break.txt") or ""
check(string.match(bk, "canary after is_routing") ~= nil, "break file names the call")
check(string.match(bk, "BAD string.sub") ~= nil, "self-test shows string.sub wrong")
check(string.match(snap_head(), "ph=broken") ~= nil, "last snapshot says broken: " .. snap_head())
finish()

begin("odd reads")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
local target = fu(2, 5)
FAKE.odd_read = function(u, k) if u == target and k == "position" then return function() return function() end end end; if u == target and k == "number_of_men_alive" then return function() return nil end end end
run_hb(6)
FAKE.odd_read = nil
check(string.match(logtext(), "ODD_READ position a2.1.5 type=function") ~= nil, "odd position logged")
check(not BC.broken, "an odd read alone is not the break")
check(#FAKE.errors == 0, "no errors: " .. table.concat(FAKE.errors, ","))
run_hb(4)
check(snap_units()[uid(2, 5)].x == target.x, "the unit is read again once its reads are right")
finish()

begin("call rate")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
local t0 = FAKE.t
while FAKE.t - t0 < 300 and not FAKE.ended do
  local l = {}
  for i = 2, 17 do l[#l + 1] = string.format("O|n=%d|v=mv|u=%s|x=%d|z=%d|d=0|w=30|r=0", math.floor(FAKE.t * 10) * 20 + i, uid(1, i), -150 + i * 15, -250 + math.floor(FAKE.t)) end
  orders(1, l); heartbeat(2)
  FAKE.run(2)
end
check((FAKE.calls_ph["battle:bearing"] or 0) == 0, "no bearing read in battle")
local mx, tot, ns = 0, 0, 0
for s, n in pairs(FAKE.per_s) do if n > mx then mx = n end; tot = tot + n; ns = ns + 1 end
check(mx <= 280, "at most 280 game calls in any second, got " .. mx)
check(tot / math.max(ns, 1) <= 125, "at most 125 a second on average, got " .. string.format("%.0f", tot / math.max(ns, 1)))
check(string.match(logtext(), "MEM lua %d+ KB; game calls") ~= nil, "MEM line with the call count")
finish()

begin("victory")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
for _, u in ipairs(FAKE.units) do if u.side == 2 then u.routing = true end end
run_hb(6)
check(string.match(logtext(), "RESULT victory countdown") ~= nil, "result logged")
run_hb(12)
check(FAKE.ended, "battle ended 10 s after the countdown")
finish()

begin("new run")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
orders(1, { "O|n=500|v=hl|u=" .. uid(1, 5) })
FAKE.run(0.6)
check(fu(1, 5).ord and fu(1, 5).ord.k == "halt", "run 7001 order 500 applied")
orders(1, { "O|n=3|v=mv|u=" .. uid(1, 5) .. "|x=11|z=-250|d=0|w=30|r=0" })
FAKE.run(0.6)
check(fu(1, 5).ord.k == "halt", "same run, low id: ignored")
orders(1, { "O|n=3|v=mv|u=" .. uid(1, 5) .. "|x=11|z=-250|d=0|w=30|r=0" }, { run = "7002" })
FAKE.run(0.6)
check(fu(1, 5).ord.k == "goto" and fu(1, 5).ord.x == 11, "new run, id 3 applied")
check(string.match(logtext(), "new headquarters run 7002") ~= nil, "new run logged")
finish()

begin("expiry, rout, fog")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
orders(1, { "O|n=600|v=hl|u=" .. uid(1, 5) .. "|e=" .. string.format("%.1f", BC.now() - 1) })
FAKE.run(0.6)
check(fu(1, 5).ord == nil, "an expired order is dropped")
FAKE.run(2.0)
check(string.match(readf("battle_snap.txt") or "", "\nA|1|[^\n]*exp=1|") ~= nil, "expired count in the A line")
FAKE.throw_halt = true
orders(1, { "O|n=601|v=hl|u=" .. uid(1, 6) })
FAKE.run(0.6)
FAKE.throw_halt = nil
check(string.match(logtext(), "REJECT a=1 n=601 hl a1.1.6: call failed") ~= nil, "a failing call is reported")
FAKE.run(2.0)
check(snap_units()[uid(1, 6)].o ~= 601, "the unit's order number does not move on a failed call")
fu(1, 7).routing = true
FAKE.run(2.1)
check(snap_units()[uid(1, 7)].st == 1, "routing seen")
orders(1, { "O|n=602|v=hl|u=" .. uid(1, 7) })
FAKE.run(0.6)
check(fu(1, 7).ord == nil, "no order to a routing unit")
fu(1, 7).routing = false
FAKE.run(2.1)
check(snap_units()[uid(1, 7)].st == 0, "rally seen")
orders(1, { "O|n=603|v=hl|u=" .. uid(1, 7) })
FAKE.run(0.6)
check(fu(1, 7).ord and fu(1, 7).ord.k == "halt", "a rallied unit takes orders again")
FAKE.hidden = { [fu(2, 9)] = true }
FAKE.run(4.1)
check(snap_units()[uid(2, 9)].vis == 0 and snap_units()[uid(2, 8)].vis == 1, "visibility to the other side read")
check((FAKE.calls.start_rout_manager or 0) == 0, "the game's rout manager is not started")
check(#FAKE.errors == 0, "no errors: " .. table.concat(FAKE.errors, ","))
finish()

local function pike_spec(prox)
  local sides = FAKE.std()
  for k = 5, 12 do sides[2][k].abil = "form_pike_wall" end
  return { sides = sides, prox_m = prox }
end
local function fm(a, n, i, on) return "O|n=" .. n .. "|v=fm|u=" .. uid(a, i) .. "|b=form_pike_wall|on=" .. on end

begin("formation calls")
clean(); FAKE.load(BATTLE, pike_spec(50))
FAKE.run(0.1)
orders(2, { fm(2, 700, 5, 1) })
FAKE.run(0.6)
check(fu(2, 5).form == false and string.match(logtext(), "REJECT a=2 n=700 fm a2.1.5: unit orders only once the battle has started") ~= nil, "no formation call in deployment")
start_battle()
orders(2, { fm(2, 701, 5, 1) })
FAKE.run(0.6)
check(fu(2, 5).form == true, "fm on=1: the pike unit forms")
check(string.match(logtext(), "FORM a2.1.5 form_pike_wall on %(call 1%); nearest enemy a1.1.%d+ at %d+ m; in planner no") ~= nil, "FORM logged with the nearest enemy and distance")
FAKE.run(2.0)
check(snap_units()[uid(2, 5)].fm == 1, "snapshot: fm=1")
orders(2, { fm(2, 702, 5, 1) })
FAKE.run(0.6)
check(fu(2, 5).form == true and string.match(logtext(), "REJECT a=2 n=702 fm a2.1.5: formation already on by our count") ~= nil, "a second on=1 is refused")
orders(2, { fm(2, 703, 5, 0) })
FAKE.run(0.6)
check(fu(2, 5).form == true and string.match(logtext(), "REJECT a=2 n=703 fm a2.1.5: formation call too soon") ~= nil, "a second call within 8 s is refused")
FAKE.run(8.0)
orders(2, { fm(2, 704, 5, 0) })
FAKE.run(0.6)
check(fu(2, 5).form == false, "fm on=0 after 8 s: unformed")
FAKE.run(9.0); orders(2, { fm(2, 705, 5, 1) }); FAKE.run(0.6)
FAKE.run(9.0); orders(2, { fm(2, 706, 5, 0) }); FAKE.run(0.6)
FAKE.run(9.0); orders(2, { fm(2, 707, 5, 1) }); FAKE.run(0.6)
check(fu(2, 5).form == false and string.match(logtext(), "REJECT a=2 n=707 fm a2.1.5: formation calls used up") ~= nil, "at most 4 calls a unit")
orders(2, { "O|n=708|v=fm|u=" .. uid(2, 13) .. "|b=form_pike_wall|on=1" })
FAKE.run(0.6)
check(string.match(logtext(), "REJECT a=2 n=708 fm a2.1.13: formation call failed") ~= nil, "a unit without the ability: the game's error is caught")
FAKE.run(2.0)
check(snap_units()[uid(2, 13)].fm == 0, "and our count does not move")
orders(2, { "O|n=709|v=fm|u=" .. uid(2, 6) .. "|b=form_testudo|on=1" })
FAKE.run(0.6)
check(string.match(logtext(), "REJECT a=2 n=709 fm a2.1.6: not a formation we use") ~= nil, "only the line formations")
fu(2, 7).routing = true
FAKE.run(2.1)
orders(2, { fm(2, 710, 7, 1) })
FAKE.run(0.6)
check(fu(2, 7).form == false and (fu(2, 7).fm_log[1] == nil), "no formation call to a routing unit")

local e = fu(1, 6); local me = fu(2, 8); e.x, e.z = me.x, me.z - 30
FAKE.run(2.1)
orders(2, { fm(2, 711, 8, 1) })
FAKE.run(0.6)
check(fu(2, 8).form == false and FAKE.fm_refused == 1, "an enemy within the game's distance: the game refuses")
FAKE.run(2.0)
check(snap_units()[uid(2, 8)].fm == 1, "our count still says 1")
check(string.match(logtext(), "FORM a2.1.8 form_pike_wall on %(call 1%); nearest enemy a1.1.6 at 3%d m") ~= nil, "the distance at the call is logged: " .. tostring(string.match(logtext(), "FORM a2.1.8[^\n]*")))
check(#FAKE.errors == 0, "no errors: " .. table.concat(FAKE.errors, ","))
finish()

begin("unit planner")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
local c0 = FAKE.calls
orders(1, { "O|n=800|v=pa|u=" .. uid(1, 5) .. "|t=" .. uid(2, 5) })
FAKE.run(0.6)
local u5 = fu(1, 5)
check((FAKE.calls.create_ai_unit_planner or 0) == 1 and (FAKE.calls["planner:add_units"] or 0) == 1 and (FAKE.calls["planner:attack_unit"] or 0) == 1, "pa: planner made, unit added, attack set")
check(u5.pl ~= nil and u5.ord and u5.ord.k == "attack" and u5.ord.tgt == fu(2, 5), "the planner drives the unit at its target")
check(string.match(logtext(), "PA a1.1.5 planner attacks a2.1.5") ~= nil, "PA logged")
FAKE.run(2.0)
check(snap_units()[uid(1, 5)].pl == 1, "snapshot: pl=1")
orders(1, { "O|n=801|v=pa|u=" .. uid(1, 5) .. "|t=" .. uid(2, 5) })
FAKE.run(0.6)
check((FAKE.calls["planner:attack_unit"] or 0) == 1, "the same objective within 25 s: no call")
FAKE.run(25.0)
orders(1, { "O|n=802|v=pa|u=" .. uid(1, 5) .. "|t=" .. uid(2, 5) })
FAKE.run(0.6)
check((FAKE.calls["planner:attack_unit"] or 0) == 2 and (FAKE.calls["planner:add_units"] or 0) == 1, "after 25 s: re-issued, not added again")
orders(1, { "O|n=803|v=pa|u=" .. uid(1, 5) .. "|t=" .. uid(2, 6) })
FAKE.run(0.6)
check((FAKE.calls["planner:attack_unit"] or 0) == 3 and u5.ord.tgt == fu(2, 6), "a new target: at once")
orders(1, { "O|n=804|v=mv|u=" .. uid(1, 5) .. "|x=10|z=-250|d=0|w=30|r=0" })
FAKE.run(0.6)
check((FAKE.calls["planner:remove_units"] or 0) == 1 and u5.pl == nil, "a move takes the unit out of its planner first")
FAKE.run(1.0)
check(u5.ord and u5.ord.k == "goto", "the move holds")
orders(1, { "O|n=805|v=pa|u=" .. uid(1, 5) .. "|t=" .. uid(2, 6) })
FAKE.run(0.6)
check((FAKE.calls.create_ai_unit_planner or 0) == 1 and (FAKE.calls["planner:add_units"] or 0) == 2 and u5.pl ~= nil, "back in: the same planner, added again")
orders(1, { "O|n=806|v=bh|u=" .. uid(1, 5) .. "|b=fire_at_will|on=0" })
FAKE.run(0.6)
check(u5.pl ~= nil, "a behaviour change does not take the unit out")
for k, vb in ipairs({ "hl", "wd" }) do
  orders(1, { "O|n=" .. (806 + 2 * k - 1) .. "|v=pa|u=" .. uid(1, 6) .. "|t=" .. uid(2, 7) })
  FAKE.run(0.6)
  local before = FAKE.calls["planner:remove_units"] or 0
  orders(1, { "O|n=" .. (806 + 2 * k) .. "|v=" .. vb .. "|u=" .. uid(1, 6) })
  FAKE.run(0.6)
  check((FAKE.calls["planner:remove_units"] or 0) == before + 1 and fu(1, 6).pl == nil, vb .. " takes the unit out first")
end
orders(1, { "O|n=820|v=pa|u=" .. uid(1, 7) .. "|t=" .. uid(1, 8) })
FAKE.run(0.6)
check(string.match(logtext(), "REJECT a=1 n=820 pa a1.1.7: bad target") ~= nil, "pa at our own unit refused")
fu(2, 9).routing = true
FAKE.run(2.1)
orders(1, { "O|n=821|v=pa|u=" .. uid(1, 7) .. "|t=" .. uid(2, 9) })
FAKE.run(0.6)
check(fu(1, 7).pl == nil, "pa at a routing enemy: no call")
orders(1, { "O|n=822|v=pa|u=" .. uid(1, 7) .. "|t=" .. uid(2, 10) })
FAKE.run(0.6)
orders(1, { "O|n=823|v=at|u=" .. uid(1, 7) .. "|t=" .. uid(2, 10) })
FAKE.run(0.6)
check(fu(1, 7).pl == nil and fu(1, 7).ord and fu(1, 7).ord.k == "attack", "a direct attack takes the unit out first")
check(#FAKE.errors == 0, "no errors: " .. table.concat(FAKE.errors, ","))
finish()

begin("fallback with planners")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
orders(1, { "O|n=900|v=pa|u=" .. uid(1, 5) .. "|t=" .. uid(2, 5), "O|n=901|v=pa|u=" .. uid(1, 6) .. "|t=" .. uid(2, 6) })
orders(2, { "O|n=900|v=pa|u=" .. uid(2, 5) .. "|t=" .. uid(1, 5) })
FAKE.run(1.1)
check(fu(1, 5).pl ~= nil and fu(1, 6).pl ~= nil and fu(2, 5).pl ~= nil, "three units in their planners")
run_hb(36, { 2 })
check(string.match(logtext(), "FALLBACK a=1 %(headquarters silent") ~= nil, "side 1 fallback")
check(string.match(logtext(), "FALLBACK a=1 error") == nil, "no fallback error")
check(fu(1, 5).pl == nil and fu(1, 6).pl == nil, "side 1 units out of our planners")
check(fu(2, 5).pl ~= nil, "side 2 untouched")
BC.start_t = BC.now() - 1200
run_hb(3, { 2 })
check(string.match(logtext(), "FALLBACK a=2 %(20 minutes%)") ~= nil and string.match(logtext(), "FALLBACK a=2 error") == nil, "20 minutes: side 2 too, no error")
check(fu(2, 5).pl == nil, "side 2 unit out of our planner")
check(#FAKE.errors == 0, "no errors: " .. table.concat(FAKE.errors, ","))
finish()

begin("call budget")
clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
local ls = {}
for k = 5, 8 do ls[#ls + 1] = "O|n=" .. (1000 + k) .. "|v=pa|u=" .. uid(1, k) .. "|t=" .. uid(2, k) end
orders(1, ls)
FAKE.run(0.55)
local made = FAKE.calls.create_ai_unit_planner or 0
check(made <= 2, "at most 6 calls a tick: " .. made .. " planners made in the first tick")
FAKE.run(1.5)
check((FAKE.calls.create_ai_unit_planner or 0) == 4 and (FAKE.calls["planner:attack_unit"] or 0) == 4, "all four placed within 2 s")
check(#FAKE.errors == 0, "no errors: " .. table.concat(FAKE.errors, ","))
finish()

begin("planner failure")
for _, what in ipairs({ "create", "add", "attack" }) do
  clean(); FAKE.load(BATTLE, { fail_pl = { [what] = true } })
  FAKE.run(0.1)
  start_battle()
  orders(1, { "O|n=1100|v=pa|u=" .. uid(1, 5) .. "|t=" .. uid(2, 5) })
  FAKE.run(0.6)
  local u = fu(1, 5)
  check(u.ord and u.ord.k == "attack" and u.ord.tgt == fu(2, 5), what .. " fails: the unit attacks directly at once")
  check(string.match(logtext(), "PA_DIRECT a1.1.5 attacks a2.1.5 directly") ~= nil, what .. " fails: PA_DIRECT logged")
  check(string.match(logtext(), "REJECT a=1 n=1100") == nil, what .. " fails: no REJECT (the order was carried out)")
  local pc = (FAKE.calls.create_ai_unit_planner or 0) + (FAKE.calls["planner:add_units"] or 0)
  orders(1, { "O|n=1101|v=pa|u=" .. uid(1, 5) .. "|t=" .. uid(2, 6) })
  FAKE.run(0.6)
  check(u.ord and u.ord.tgt == fu(2, 6) and (FAKE.calls.create_ai_unit_planner or 0) + (FAKE.calls["planner:add_units"] or 0) == pc, what .. " fails: later pa orders go direct, no planner calls")
  local na = FAKE.calls.attack_unit or 0
  orders(1, { "O|n=1102|v=pa|u=" .. uid(1, 5) .. "|t=" .. uid(2, 6) })
  FAKE.run(0.6)
  check((FAKE.calls.attack_unit or 0) == na, what .. " fails: the same direct target within 25 s: no call")
  check(#FAKE.errors == 0, "no errors: " .. table.concat(FAKE.errors, ","))
end

clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
orders(1, { "O|n=1110|v=pa|u=" .. uid(1, 5) .. "|t=" .. uid(2, 5) })
FAKE.run(0.6)
FAKE.fail_pl.remove = true
orders(1, { "O|n=1111|v=mv|u=" .. uid(1, 5) .. "|x=10|z=-250|d=0|w=30|r=0" })
FAKE.run(0.6)
check(string.match(logtext(), "PLANNER remove failed a1.1.5 %(still marked as in its planner%)") ~= nil, "a failed removal is logged")
FAKE.run(2.0)
check(snap_units()[uid(1, 5)].pl == 1, "and the unit is still marked as in its planner")
FAKE.fail_pl.remove = false
local nr = FAKE.calls["planner:remove_units"] or 0
orders(1, { "O|n=1112|v=mv|u=" .. uid(1, 5) .. "|x=10|z=-240|d=0|w=30|r=0" })
FAKE.run(0.6)
check((FAKE.calls["planner:remove_units"] or 0) == nr + 1 and fu(1, 5).pl == nil, "the next direct order removes it")
FAKE.run(1.0)
check(fu(1, 5).ord and fu(1, 5).ord.k == "goto", "and the move holds")

local ng = FAKE.calls.goto_location_angle_width or 0
orders(1, { "O|n=1113|v=mv|u=" .. uid(1, 5) .. "|x=10|z=-240|d=0|w=30|r=0" })
FAKE.run(0.6)
check((FAKE.calls.goto_location_angle_width or 0) == ng, "the same move within 10 s: no call")
fu(1, 5).ord = nil
FAKE.run(10.0)
orders(1, { "O|n=1114|v=mv|u=" .. uid(1, 5) .. "|x=10|z=-240|d=0|w=30|r=0" })
FAKE.run(0.6)
check((FAKE.calls.goto_location_angle_width or 0) == ng + 1 and fu(1, 5).ord and fu(1, 5).ord.k == "goto", "the same move after 10 s: made again")

clean(); FAKE.load(BATTLE, pike_spec(50))
FAKE.run(0.1)
start_battle()
orders(2, { "O|n=1120|v=mv|u=" .. uid(2, 5) .. "|x=10|z=200|d=180|w=30|r=0" })
FAKE.run(0.6)
local ng2 = FAKE.calls.goto_location_angle_width or 0
orders(2, { fm(2, 1121, 5, 1) })
FAKE.run(0.6)
check(fu(2, 5).form == true, "formed")
orders(2, { "O|n=1122|v=mv|u=" .. uid(2, 5) .. "|x=10|z=200|d=180|w=30|r=0" })
FAKE.run(0.6)
check((FAKE.calls.goto_location_angle_width or 0) == ng2 + 1, "after a formation call the same move is made again")
check(#FAKE.errors == 0, "no errors: " .. table.concat(FAKE.errors, ","))

clean(); FAKE.load(BATTLE, {})
FAKE.run(0.1)
start_battle()
orders(1, { "O|n=1130|v=pa|u=" .. uid(1, 6) .. "|t=" .. uid(2, 6) })
FAKE.run(0.6)
check(fu(1, 6).pl ~= nil, "in its planner")
fu(1, 6).routing = true
FAKE.run(2.1)
fu(1, 6).routing = false
FAKE.run(2.1)
local nr2 = FAKE.calls["planner:remove_units"] or 0
orders(1, { "O|n=1131|v=pa|u=" .. uid(1, 6) .. "|t=" .. uid(2, 7) })
FAKE.run(0.6)
check((FAKE.calls["planner:remove_units"] or 0) == nr2 + 1 and string.match(logtext(), "RALLIED a1.1.6: out of its planner before its first order") ~= nil, "rallied: taken out first")
check(fu(1, 6).pl ~= nil and fu(1, 6).ord and fu(1, 6).ord.tgt == fu(2, 7), "then back in with the new target")
check(#FAKE.errors == 0, "no errors: " .. table.concat(FAKE.errors, ","))
finish()

if FAILS == 0 and DONE == STARTED then print(DONE .. " scenarios pass") else print(FAILS .. " of " .. STARTED .. " scenarios FAILED (" .. DONE .. " finished)") end

local HERE = string.match(arg[0] or "", "^(.*)/[^/]*$") or "."
local SCRIPT, ATK = arg[1], arg[2]
local F = dofile(HERE .. "/fake_game.lua")({ here = HERE, script = SCRIPT, atk = ATK, dir = arg[3], chain = true, parthia = true })
local gi, key, nck, ncase, finish, ctx, fresh, loglines, poll, oid, orders =
	F.gi, F.key, F.nck, F.ncase, F.finish, F.ctx, F.fresh, F.loglines, F.poll, F.oid, F.orders

local function seq_run(scriptf, atkf, orders_by_turn, opts)
	opts = opts or {}
	SCRIPT_FILE, ATK_FILE = scriptf, atkf
	gi.force_declare_war = REAL_FDW
	local t1, t2 = opts.t1, opts.t2
	fresh(t1, { seat = "rom_parthia\n", last = tostring(t2 + 5) })
	for t = t1, t2 do
		CUR_TURN = t
		if opts.each then opts.each(t) end
		H.FactionTurnStart(ctx("rom_parthia", true, t))
		local body = {}
		for i, l in ipairs(orders_by_turn[t] or {}) do body[#body + 1] = "t" .. t .. " rom_macedon " .. l .. " #" .. oid(t, "rom_macedon", i, string.format("%08x", i)) end
		orders(t, body)
		poll(6)
		H.FactionTurnEnd(ctx("rom_parthia", true, t))
		for _, b in ipairs({ "rom_carthage", "rom_macedon", "rom_rome" }) do
			H.FactionTurnStart(ctx(b, false, t))
			H.FactionBeginTurnPhaseNormal(ctx(b, false, t))
			H.FactionTurnEnd(ctx(b, false, t))
		end
	end
end
local function state_line(t, f)
	for _, l in ipairs(loglines("STATE turn=" .. t .. " | faction=" .. (f or "rom_macedon") .. " |")) do return l end
	return ""
end
local function field(l, k) return string.match(l, "| " .. k .. "=([^|]*)") or "" end
local function has(l, ev) return string.find(";" .. string.gsub(field(l, "events"), "%s+$", "") .. ";", ";" .. ev .. ";", 1, true) ~= nil end
local ORD = { [3] = { "allow_war rom_athens", "declare_war rom_athens", "block_peace rom_athens" } }
local function each(t)
	if t == 3 then
		wars[key("rom_macedon", "rom_slave")] = true
		ARMIES.rom_tylis = nil
		CITIES.rom_thracia_byzantion.owner = "rom_macedon"
	elseif t == 5 then
		wars[key("rom_macedon", "rom_slave")] = nil
	end
end
local function run(scriptf) seq_run(scriptf, ATK, ORD, { t1 = 2, t2 = 5, each = each }) end
local function state_checks()
	local s2, s3, s4, s5 = state_line(2), state_line(3), state_line(4), state_line(5)
	nck(field(s2, "check") == "ok " and field(s3, "check") == "mismatch " and field(s4, "check") == "mismatch " and field(s5, "check") == "ok ",
		"Macedon check: t2 ok, t3-t4 mismatch, t5 ok: "
		.. field(s2, "check") .. "/" .. field(s3, "check") .. "/" .. field(s4, "check") .. "/" .. field(s5, "check"))
	nck(has(s3, "faction_gone:rom_tylis:"), "t3 mismatch: Macedon told faction_gone:rom_tylis: (" .. field(s3, "events") .. ")")
	nck(has(s4, "war_declared:rom_athens:") and not has(s4, "faction_gone:rom_tylis:"),
		"t4 mismatch: t3 news not repeated, rom_athens war told once (" .. field(s4, "events") .. ")")
	nck(not has(s5, "war_begun:rom_athens:") and not has(s5, "war_declared:rom_athens:") and not has(s5, "faction_gone:rom_tylis:"),
		"t5 ok: no t3/t4 events, no war_begun for rom_athens (" .. field(s5, "events") .. ")")
	local r3, r4 = state_line(3, "rom_rome"), state_line(4, "rom_rome")
	nck(has(r3, "faction_gone:rom_tylis:") and not has(r4, "faction_gone:rom_tylis:") and field(r3, "check") == "ok ",
		"Rome (check=ok): faction_gone:rom_tylis told once")
	nck(#loglines("handler error") == 0 and #loglines("state failed") == 0, "no handler error, no failed STATE")
end
ncase("check mismatch", function() run(SCRIPT); state_checks() end)
finish("test_mismatch")

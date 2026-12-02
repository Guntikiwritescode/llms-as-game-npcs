-- Fake front end for the tests: events, a virtual-clock timer and a UI tree with Find/SimulateClick. Lua 5.1.
local F = {}
local NODE = {}
NODE.__index = NODE

function F.node(id, opts)
	opts = opts or {}
	return setmetatable({ id = id, visible = (opts.visible ~= false), children = {}, on_click = opts.on_click }, NODE)
end
function NODE:add(c) self.children[#self.children + 1] = c; return c end
local function search(n, id)
	if n.id == id then return n end
	for _, c in ipairs(n.children) do local r = search(c, id); if r then return r end end
	return nil
end
function NODE:Find(key) return search(self, key) end
function NODE:SimulateClick()
	F.sim_calls = F.sim_calls + 1
	if F.click_error then error("click error") end
	if not self.visible then return false end
	F.clicks[#F.clicks + 1] = self.id
	if self.on_click then self.on_click(self) end
	return true
end

function F.install()
	F.clicks, F.sim_calls, F.now, F.timers, F.handlers, F.hooks = {}, 0, 0, {}, {}, {}
	_G.out = { ting = function() end }
	_G.AddEventCallBack = function(ev, fn) F.handlers[ev] = F.handlers[ev] or {}; table.insert(F.handlers[ev], fn) end
	_G.Timers = { register_singleshot = function(label, ms) F.timers[#F.timers + 1] = { at = F.now + ms, label = label } end }
	_G.UIComponent = function(x) if x == nil then error("UIComponent(nil)") end return x end
end
function F.fire(ev, ctx) for _, fn in ipairs(F.handlers[ev] or {}) do fn(ctx) end end
-- advances virtual time in 100 ms steps, firing due timers and hooks
function F.run(ms)
	local stop = F.now + ms
	while F.now < stop do
		F.now = F.now + 100
		for _, h in ipairs(F.hooks) do if not h.done and F.now >= h.at then h.done = true; h.fn() end end
		local due = {}
		for i = #F.timers, 1, -1 do
			if F.timers[i].at <= F.now then table.insert(due, 1, table.remove(F.timers, i)) end
		end
		table.sort(due, function(a, b) return a.at < b.at end)
		for _, t in ipairs(due) do F.fire("TimeTrigger", { string = t.label }) end
	end
end
function F.at(ms, fn) F.hooks[#F.hooks + 1] = { at = F.now + ms, fn = fn } end
return F

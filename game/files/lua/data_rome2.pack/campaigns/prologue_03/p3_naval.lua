


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	NAVAL BATTLE SCRIPT
--	for non-specific battles on the prologue campaign
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

----------------------------------------------
--
--  Startup
--
----------------------------------------------



-- clear out loaded files
system.ClearRequiredFiles();

-- load in battle script library
require "lua_scripts.Battle_Script_Header";

-- declare battlemanager object
bm = battle_manager:new(empire_battle:new());
cam = bm:camera();

battle_name = "Naval";

bm:out("==============");
bm:out("==============");
bm:out("==============");
bm:out("Script started: Battle of " .. battle_name);
bm:out("==============");

-- register functions to be called on phase changes
bm:register_phase_change_callback("Deployment", function() Deployment_Phase() end);			-- optional deployment phase callback
bm:register_phase_change_callback("Deployed", function() Start_Battle() end);
bm:suspend_contextual_advice(true);

eh = event_handler:new(AddEventCallBack);
start_advice_tickbox_listener(eh);


----------------------------------------------
--
--  Declarations
--
----------------------------------------------

Alliances = bm:alliances();
Local_Alliance = bm:local_alliance();
Alliance_Rom = Alliances:item(Local_Alliance);

local Rom_Armies = {};

for i = 1, Alliance_Rom:armies():count() do
	Rom_Armies[i] = Alliance_Rom:armies():item(1);
end;


Army_Rom_01 = Alliance_Rom:armies():item(1);
Alliance_AI = Alliances:item(2);

if Local_Alliance == 2 then
	Alliance_AI = Alliances:item(1);
end;

Army_AI_01 = Alliance_AI:armies():item(1);

UC_Rom_01_All = unitcontroller_from_army(Army_Rom_01);







----------------------------------------------
--
--  Main 
--
----------------------------------------------


function Deployment_Phase()
	bm:out("Battle in deployment phase");
	
	if BOOL_Is_Buxentum then
		
		-- The enemy cower in the town, inviting an attack. We will have to flush them out.
		bm:queue_advisor("Rom.Pro.Camp2.SI.004", 15000);
		add_infotext(2, "Rom.Pro.Camp2.Info.490", "Rom.Pro.Camp2.Info.491", "Rom.Pro.Camp2.Info.492");		
	end;
end;


----------------------------------------------
--
--  Is Silanus on battlefield
--
----------------------------------------------

Army_Silanus = nil;
BOOL_Silanus_Is_Present = false;

function Get_Silanus_Army(Army_Rom_01)
	for i = 1, Alliance_Rom:armies():count() do
		-- for Dylan to implement
		-- if Alliance_Rom:armies():item(i):get_commander_name() == "Gaius Silanus" do
			return Alliance_Rom:armies():item(i);
		-- end;
	end;

	return nil;
end;



function Start_Battle()
	-- don't close advisor window by default
	bm:dont_close_queue_advice();
	
	-- start rout manager
	-- bm:start_rout_manager(1);
	
	Army_Silanus = Get_Silanus_Army();
	
	if Army_Silanus then
		BOOL_Silanus_Is_Present = true;
	end;
	
	-- startup advice
	bm:callback(
		function()
			if BOOL_Is_Buxentum then
				-- We row into battle men! The enemy blockade our route to the shore: send them to the sea bed!
				bm:queue_advisor("Rom.Pro.Camp2.SI.401", 6000);
			elseif Army_Silanus then
				Play_Random_Silanus_Start_Advice();
			else
				Play_Random_Advisor_Start_Advice();
			end;
		end, 
		2000
	);
	
	-- naval advice
	bm:callback(
		function()
			bm:out("Showing naval advice");
			-- There are many ways to achieve victory at sea. Overwhelm the enemy with missiles, board and engage their crews hand-to-hand, or ram their vessels to sink them!
			-- (only gets played once)
			bm:queue_advisor("Rom.Pro.Camp2.AD.141");
		end,
		30000
	);
	
	-- watch for enemy ships
	if BOOL_Is_Buxentum then
		
		-- enemy ships routing
		bm:watch(
			function()
				return Check_Enemy_Ships_Routed()
			end,
			0,
			function()
				if not (Army_Silanus and not Army_Silanus:is_commander_alive()) then
					-- The Samnite fleet is beaten! Put to shore, men, let's take this place for Rome!
					bm:queue_advisor("Rom.Pro.Camp2.SI.402");
				end;
			
				bm:remove_process("Enemy_Ship_Check");
			end,
			"Enemy_Ship_Check"
		);
		
		-- player putting to shore prematurely
		bm:watch(
			function()
				return Player_Has_Landed()
			end,
			0,
			function()
				bm:out("PLAYER HAS LANDED");
				bm:remove_process("Enemy_Ship_Check");
			end,
			"Enemy_Ship_Check"
		);
	end;	
		
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
		
	-- watch allied general (if there is one)
	if BOOL_Silanus_Is_Present then
		if Army_Silanus:is_commander_alive() then
			bm:out("Silanus is alive, listening for him \"dying\"");
			bm:watch(function() return not Army_Silanus:is_commander_alive() end, 0, function() Play_Random_Silanus_Injured_Advice() end, "General_Watch");
		else
			bm:out("Silanus is present but not alive? How can this be? Show Steve.");
		end;
	else
		if Alliance_Rom:armies():item(1):is_commander_alive() then
			bm:out("Silanus is not present but another allied commander is: watching for him dying.");
			bm:watch(function() return not Alliance_Rom:armies():item(1):is_commander_alive() end, 0, function() Play_Random_Roman_General_Dies_Advice() end, "General_Watch");
		else
			bm:out("Silanus is not present and neither is any other allied commander.");
		end;
	end;
	
	-- watch enemy general (if there is one)
	if Army_AI_01:is_commander_alive() then
		bm:out("Enemy commander is alive, listening for him dying");
		bm:watch(function() return not Army_AI_01:is_commander_alive() end, 0, function() Play_Random_Enemy_General_Dies_Advice() end, "General_Watch");
	else
		bm:out("No enemy commander alive.");
	end;
end;



function Check_Enemy_Ships_Routed()
	for i = 1, Alliance_AI:armies():count() do
		local curr_army = Alliance_AI:armies():item(i);
		
		for j = 1, curr_army:units():count() do
			local curr_unit = curr_army:units():item(j);
			
			if curr_unit:has_ships() and not is_routing_or_dead(curr_unit) then
				bm:out("Enemy " .. tostring(i) .. ":" .. tostring(j) .. " has_ships() and is not routing or dead");
				return false;
			end;
		end;
	end;
	
	bm:out("ALL ENEMY SHIPS ROUTED");
	return true;
end;


function Player_Has_Landed()
	for i = 1, Alliance_Rom:armies():count() do
		local curr_army = Alliance_Rom:armies():item(i);
		
		for j = 1, curr_army:units():count() do
			local curr_unit = curr_army:units():item(j);
			
			if not curr_unit:has_ships() and not is_routing_or_dead(curr_unit) then
				bm:out("\t\t\t\t\t\t\t\tPlayer's unit " .. tostring(i) .. ":" .. tostring(j) .. " doesn't has_ships() and is not routing or dead");
				return true;
			end;
		end;
	end;
	
	return false;
end;



----------------------------------------------
--
--  Random advice
--
----------------------------------------------

silanus_start_advice = {
	"Rom.Pro.Camp2.SI.201",
	"Rom.Pro.Camp2.SI.202"
};

silanus_victory_advice = {
	"Rom.Pro.Camp2.SI.208"
};

advisor_start_advice = {
	"Rom.Pro.Camp2.AD.210",
	"Rom.Pro.Camp2.AD.211"
};

advisor_victory_advice = {
	"Rom.Pro.Camp2.AD.221",
	"Rom.Pro.Camp2.AD.222"
};

advisor_silanus_injured_advice = {
	"Rom.Pro.Camp2.AD.230"
};

advisor_defeat_advice = {
	"Rom.Pro.Camp2.AD.201",
	"Rom.Pro.Camp2.AD.202"
};

advisor_roman_general_dies_advice = {
	"Rom.Pro.Camp2.AD.251"
};

advisor_enemy_general_dies_advice = {
	"Rom.Pro.Camp2.AD.240"
};


function Play_Random_Advice(advice_table)
	local random_advice = advice_table[math.random(#advice_table)];
	bm:queue_advisor(random_advice);
	bm:out("Playing advice " .. random_advice);
end;


function Play_Random_Silanus_Start_Advice()
	Play_Random_Advice(silanus_start_advice);
end;


function Play_Random_Advisor_Start_Advice()
	Play_Random_Advice(advisor_start_advice);
end;


function Play_Random_Silanus_Victory_Advice()
	Play_Random_Advice(silanus_victory_advice);
end;


function Play_Random_Advisor_Victory_Advice()
	Play_Random_Advice(advisor_victory_advice);
end;


function Play_Random_Defeat_Advice()
	Play_Random_Advice(advisor_defeat_advice);
end;


function Play_Random_Silanus_Injured_Advice()
	Play_Random_Advice(advisor_silanus_injured_advice);
end;


function Play_Random_Roman_General_Dies_Advice()
	Play_Random_Advice(advisor_roman_general_dies_advice);
end;


function Play_Random_Enemy_General_Dies_Advice()
	Play_Random_Advice(advisor_enemy_general_dies_advice);
end;



----------------------------------------------
--
--  Battle end
--
----------------------------------------------


BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending()
	if not BOOL_Battle_Is_Ending then
		BOOL_Battle_Is_Ending = true;
		
		bm:remove_process("General_Watch");
					
		if is_routing_or_dead(Alliance_Rom) then	
			bm:out("Player has lost, army is routing");
			
			Play_Random_Defeat_Advice();
			
			bm:callback(function() bm:end_battle() end, 10000);	
		else
			bm:out("Player has won !");
			
			if BOOL_Silanus_Is_Present then
				Play_Random_Silanus_Victory_Advice();
			else
				Play_Random_Advisor_Victory_Advice()
			end;
			
			bm:callback(function() bm:end_battle() end, 10000);
		end;
	end;
end;


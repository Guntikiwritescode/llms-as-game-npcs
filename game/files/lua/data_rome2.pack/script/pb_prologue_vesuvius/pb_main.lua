


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	MAIN BATTLE SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------




-- called at start of deployment phase
function Deployment_Phase()
	bm:out("Battle is in deployment phase");
	
	-- hide Roman cavalry at start
	Hide_Rom_Cav();
	
	-- take units out of guard mode to start
	--for i = 1, #Rom_Sunits do
	--	Rom_Sunits[i].uc:change_behaviour_active("defend", false);
	--end;
	
	-- make the Start Battle button invisible and inactive
	UIComponent(bm:ui_component("finish_deployment")):SetVisible(false);
	
	UIComponent(bm:ui_component("button_battle_start")):SetState("inactive");
	
	-- listen for loading screen being dismissed
	local uic = UIComponent(bm:ui_component("prologue"));
	
	if uic and uic:Visible() and uic:CurrentAnimationId() == "" then
		bm:out("Prologue loading screen is visible, waiting for it to be dismissed ...");
		eh:add_listener(
			"Loading_Screen_Dismissed",
			"LoadingScreenDismissed",
			true,
			function() Play_Cutscene_Intro() end,
			false
		);
	else
		bm:out("Prologue loading screen is not visible, continuing immediately");
		Play_Cutscene_Intro();
	end;
	
	
end;


-- intro cutscene pan is finished
function Cutscene_Intro_Finished()
	bm:out("Cutscene_Intro_Finished() called");

	-- don't close advisor window by default
	bm:dont_close_queue_advice();
	
	-- enable Start Battle button when the player moves units
	bm:watch(
		function()
			return Has_Player_Moved_Units_During_Deployment()
		end,
		0,
		function()
			UIComponent(bm:ui_component("button_battle_start")):SetState("active");
		end
	);
	
	-- make the Start Battle button visible
	bm:callback(function() UIComponent(bm:ui_component("finish_deployment")):SetVisible(true) end, 1000);
end;


function Has_Player_Moved_Units_During_Deployment()
	for i = 1, #Rom_Main_Sunits do
		local current_sunit = Rom_Main_Sunits[i];
		
		if current_sunit.unit:position():distance(current_sunit.start_position) > 10 then
			return true;
		end;
	end;
	
	return false;
end;


function Issue_Deployment_Infotext_And_Objectives()		
	-- will get cancelled if this advice gets overwritten
	bm:callback(
		function()
			add_infotext("Rom.Pro.Vesuvius.Info.001", "Rom.Pro.Vesuvius.Info.002", "Rom.Pro.Vesuvius.Info.003", "Rom.Pro.Vesuvius.Info.004");
		end,
		2000,
		"battle_manager_advisor_queue"
	);
	
	-- won't get cancelled
	bm:callback(
		function()
			set_objective("Rom.Pro.Vesuvius.Objective_01");
		end,
		2000
	);
end;


-- the interactive battle has started
function Start_Battle()
	bm:out("Battle is Starting");
	
	cam:fade(false, 0.5);
		
	-- start rout manager
	bm:start_rout_manager(1);
	
	-- complete previous objective
	complete_objective("Rom.Pro.Vesuvius.Objective_01");
	
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
	
	Teleport_Rom_Cav_Into_Forest();	
	
	-- startup advice
	-- Send some scouts forward to observe the Samnite advance, commander. The brow of the hill obscures our view from here.
	bm:stop_advisor_queue();
	bm:callback(
		function() 
			bm:queue_advisor("Rom.Pro.Ves.AD.011", 10000, false, function() Issue_Start_Battle_Infotext_Objectives() end); 
		end, 
		2000
	);
	
	-- watch for player scouting Samnites
	bm:watch(function() return Has_Player_Scouted_Samnites() end, 0, function() Player_Has_Scouted_Samnites() end)
	
	-- watch for Silanus dying
	bm:watch(function() return not Army_Rom_01:is_commander_alive() end, 0, function() Battle_Is_Ending() end);
end;


function Issue_Start_Battle_Infotext_Objectives()
	add_infotext(2, "Rom.Pro.Vesuvius.Info.040", "Rom.Pro.Vesuvius.Info.041", "Rom.Pro.Vesuvius.Info.042", "Rom.Pro.Vesuvius.Info.043");

	bm:callback(function() remove_objective("Rom.Pro.Vesuvius.Objective_01") end, 1000);	
	bm:callback(function() set_objective("Rom.Pro.Vesuvius.Objective_04") end, 2000);
end;


----------------------------------------------
--
--	SCOUTING
--
----------------------------------------------

--	Area_Samnite_Scout_Zone_Approach = convex_area:new(
--		{
--			v(-200, -470),
--			v(-90, -155),
--			v(250, 200),
--			v(350, 100)
--		}
--	);


function Has_Player_Scouted_Samnites()
	--	return Area_Samnite_Scout_Zone_Approach:is_in_area(Rom_Sunits);
	
	-- count the number of visible Samnite units
	local counter = 0;
	
	for i = 1, #Sam_Sunits do
		local current_sunit = Sam_Sunits[i];
		
		if current_sunit.unit:is_visible_to_alliance(Alliance_Rom) then
			counter = counter + 1;
		end;
	end;
	
	bm:out("Has_Player_Scouted_Samnites() called, #Sam_Sunits is " .. tostring(#Sam_Sunits) .. ", counter is " .. tostring(counter));
	
	if counter > #Sam_Sunits / 2.5 then
		return true;
	end;
	
	return false;
end;

POS_Player_Forward_Line_Scouting_A = v(-30, -225);
POS_Player_Forward_Line_Scouting_B = v(275, 130);


function Player_Has_Scouted_Samnites()
	-- make Samnites advance immediately
	Start_Sam_Skirmisher_Advance();
	
	-- Force_Visibility(Sam_Skirmisher_Sunits, true);
	-- bm:out("Forcing Samnite skirmisher units to be visible");
	
	-- watch for player moving too far forward
	bm:watch(
		function()
			return has_crossed_line(Rom_Sunits, POS_Player_Forward_Line_Scouting_A, POS_Player_Forward_Line_Scouting_B);
		end,
		0,
		function()
			-- stop units
			UC_Rom_01_All:halt();
			
			-- force next cutscene
			Progress_To_Skirmisher_Cutscene();
		end,
		"Samnite_Scouted_Player_Approaches_Samnites_Pre_Cutscene_Watch"
	);
	
	-- wait a bit and then trigger some VO
	-- Hold positions, men! We are here to guard this pass, not chase them back to Samnium!
	bm:callback(
		function()
			bm:queue_advisor(
				"Rom.Pro.Ves.SI.002", 
				7000, 
				false, 
				function()
					complete_objective("Rom.Pro.Vesuvius.Objective_04");
					--add_infotext(2, "Rom.Pro.Vesuvius.Info.005", "Rom.Pro.Vesuvius.Info.006", "Rom.Pro.Vesuvius.Info.007");
					
					-- start checking halt button
					Check_Halt_Highlight();
					
					eh:add_listener(
						"halt_button_highlight",
						"ComponentLClickUp",
						function(context) return context.string == "button_halt" end,
						function() Remove_Halt_Highlight() end,
						false
					);
				end
			)
			Advice_Progress_Button = UIComponent(bm:ui_component("button_newest"));
			Advice_Progress_Button:SetVisible(false);
		end, 
		3000
	);
end;


BOOL_Halt_Highlight_Active = false;
BOOL_Stop_Halt_Highlight = false;

function Check_Halt_Highlight()
	local halt_highlight_state = UIComponent(bm:ui_component("button_halt")):CurrentState() == "active";
	
	if BOOL_Stop_Halt_Highlight then
		return;
	end;
	
	bm:out("Check_Halt_Highlight:: state of component: " .. tostring(UIComponent(bm:ui_component("button_halt")):CurrentState()) .. ", halt_highlight_state is " .. tostring(halt_highlight_state) .. ", BOOL_Halt_Highlight_Active is " .. tostring(BOOL_Halt_Highlight_Active));

	if not halt_highlight_state and BOOL_Halt_Highlight_Active then
		-- button is not active, highlight is active
		Ves_Highlight_Component("root", "button_halt", false, false);
		BOOL_Halt_Highlight_Active = false;
	elseif halt_highlight_state and not BOOL_Halt_Highlight_Active then
		-- button is active, highlight is not
		Ves_Highlight_Component("root", "button_halt", true, false);
		BOOL_Halt_Highlight_Active = true;
	end;
	
	bm:callback(function() Check_Halt_Highlight() end, 100, "halt_button_highlight");
end;

	
function Remove_Halt_Highlight()
	Ves_Highlight_Component("root", "button_halt", false, false);
	BOOL_Stop_Halt_Highlight = true;
	
	bm:remove_process("halt_button_highlight");
	eh:remove_listener("halt_button_highlight");
end;
	
	
	
	
	
	
	
function Start_Sam_Skirmisher_Advance()
	bm:out("Advancing Samnite Skirmishers");
	
	for i = 1, #Sam_Skirmisher_Sunits do
		local current_sunit = Sam_Skirmisher_Sunits[i];
		
		current_sunit.uc:goto_location_angle_width(current_sunit.Pos_Advance, current_sunit.Orient_Advance, current_sunit.Width_Advance, true);
	end;
	
	bm:watch(function() return Area_Samnite_Skirmisher_Advance:is_in_area(Sam_Skirmisher_Sunits) end, 0, function() Samnite_Skirmishers_In_Position() end, "Samnite_Skirmisher_Advance")
end;


function Samnite_Skirmishers_In_Position()
	-- make advice continue button visible//highlighted
	Advice_Progress_Button = UIComponent(bm:ui_component("button_newest"));
	Advice_Progress_Button:SetVisible(true);
	bm:highlight_component("root", "button_newest", true, false);
	
	
	bm:out("Samnite Skirmishers are in position");
	
	eh:add_listener(
		"Samnite_Skirmishers_In_Position",
		"ComponentLClickUp",
		function(context) return context.string == "button_newest" end,
		function(context) 
			--hide advice button//highlight
			Advice_Progress_Button:SetVisible(false);
			bm:highlight_component("root", "button_newest", false, false);
			bm:stop_advisor_queue();
		end,
		false
	);
	
	eh:add_listener(
		"Samnite_Skirmishers_In_Position",
		"AdviceDismissed",
		true,
		function(context) Progress_To_Skirmisher_Cutscene(); end,
		false
	);
end;


function Progress_To_Skirmisher_Cutscene()
	Force_Visibility(Sam_Skirmisher_Sunits, true);
	bm:out("Forcing Samnite skirmisher units to be visible");

	-- remove some listeners
	eh:remove_listener("Samnite_Skirmishers_In_Position");
	bm:remove_process("Samnite_Skirmisher_Advance");
	bm:remove_process("Samnite_Scouted_Player_Approaches_Samnites_Pre_Cutscene_Watch");
	
	-- remove objective
	remove_objective("Rom.Pro.Vesuvius.Objective_04");
	
	-- unhighlight guard mode button
	Remove_Halt_Highlight();
		
	Play_Cutscene_Skirmishers();
end;













----------------------------------------------
--
--	SKIRMISHER/CAVALRY CUTSCENES
--
----------------------------------------------


function Cutscene_Skirmishers_End()
	Play_Cutscene_Walkon();
	--bm:callback(function() Play_Cutscene_Walkon() end, 1000);
end;


function Samnite_Skirmishers_Cheer()
	for i = 1, #Sam_Skirmisher_Sunits do
		bm:callback(function() Sam_Skirmisher_Sunits[i].uc:start_celebrating() end, i * 200);
	end;
end;












----------------------------------------------
--
--	MAIN ADVANCE
--
----------------------------------------------

POS_SE_Corner = v(1000, -1000);


function Start_Sam_Skirmisher_Attack()
	-- start the main army advancing again
	Advance_Sam_Main_Army();
	
	Force_Visibility(Sam_Skirmisher_Sunits, false);
	bm:out("Forcing Samnite skirmisher units to be hidden");
	
	-- hide advice progress button and stop highlight
	UIComponent(bm:ui_component("button_newest")):SetVisible(false);
	bm:highlight_component("root", "button_newest", false, false);

	-- start Skirmishers attacking
	SAI_Sam_Skirmishers = script_ai_planner:new("SAI_Sam_Skirmishers", Sam_Skirmisher_Sunits);
	SAI_Sam_Skirmishers:set_debug_all();
	SAI_Sam_Skirmishers:move_to_position_of_sunit(SUnit_Rom_01);
	
	-- Advisor message
	bm:callback(
		function()
			bm:stop_advisor_queue();
			-- Advance the cavalry to the side of our position. Keep them concealed: use the brow of the hill, or the forest, as cover!
			bm:queue_advisor("Rom.Pro.Ves.SI.004", 10000, false, function() Issue_Visibility_Infotext() end);
		end,
		1000
	);
	
	-- objectives
	bm:callback(
		function()
			set_objective("Rom.Pro.Vesuvius.Objective_02");
			set_objective("Rom.Pro.Vesuvius.Objective_03");
		end,
		2000
	);
	
	-- Watch for player's army receiving casualties
	cache_health(Rom_Main_Sunits);
		
	-- Watch for conditions that mean the main Samnite army should engage
	-- (player's cavalry becoming visible, or for player's army moving forward, or timeout)
	cache_position(Rom_Main_Sunits);
	
	bm:watch(function() return has_moved(Rom_Static_Sunits, POS_SE_Corner, 250) end, 10000, function() Launch_Samnite_Main_Attack("Roman army moved forward") end, "Samnite_Main_Attack_Watch");
	bm:watch(function() return Is_Visible(Rom_Hidden_Cav_Sunits) end, 25000, function() Launch_Samnite_Main_Attack("Roman cav is visible") end, "Samnite_Main_Attack_Watch");
	bm:watch(function() return Is_Sam_Skirmisher_Ammo_Spent() end, 10000, function() Launch_Samnite_Main_Attack("Skirmisher ammo is spent") end, "Samnite_Main_Attack_Watch");
	bm:callback(function() Launch_Samnite_Main_Attack("Timeout") end, 240000, "Samnite_Main_Attack_Watch");
	
	-- watch for players units starting to rout
	-- Silanus! Our men start to rout!
	bm:watch(function() return num_units_routing(Army_Rom_01) > 1 end, 0, function() bm:queue_advisor("Rom.Pro.Ves.AD.010", 10000) end, "Samnite_Main_Attack_Watch");
	
	-- watch for cavalry moving into position
	bm:watch(function() return Is_Cavalry_In_Position() end, 0, function() Rom_Cavalry_In_Position() end, "Roman_Cavalry_Position_Watch");
end;


function Issue_Visibility_Infotext()
	add_infotext(2, "Rom.Pro.Vesuvius.Info.016", "Rom.Pro.Vesuvius.Info.017", "Rom.Pro.Vesuvius.Info.018", "Rom.Pro.Vesuvius.Info.019", "Rom.Pro.Vesuvius.Info.020");
end;








----------------------------------------------
--
--	ROMAN CAV IN POSITION
--
----------------------------------------------


-- redo
function Is_Cavalry_In_Position()
	for i = 1, #Rom_Hidden_Cav_Sunits do
		local current_sunit = Rom_Hidden_Cav_Sunits[i];
		
		if not Area_Combat_Zone:is_in_area(current_sunit.unit:position()) then
			return false;
		end;
	end;
	
	return true;
end;


function Rom_Cavalry_In_Position()
	-- The ambush is in place, commander !
	bm:queue_advisor("Rom.Pro.Ves.AD.008", 5000);
end;


-- check if Roman cav is visible to enemy
function Is_Visible(t)
	for i = 1, #Rom_Hidden_Cav_Sunits do
		local current_sunit = Rom_Hidden_Cav_Sunits[i];
		
		if current_sunit.unit:is_visible_to_alliance(Alliance_Sam) then
			bm:out("Roman cavalry unit(s) visible to enemy");
			bm:remove_process("Roman_Cavalry_Position_Watch");
			return true;
		end;
	end;

	return false;
end;








----------------------------------------------
--
--	SAMNITE AMMO SPENT
--
----------------------------------------------

function Is_Sam_Skirmisher_Ammo_Spent()
	for i = 1, #Sam_Skirmisher_Sunits do
		local current_sunit = Sam_Skirmisher_Sunits[i];
		
		if current_sunit.unit:ammo_left() == 0 then
			return true;
		end;
	end;
	
	return false;
end;








----------------------------------------------
--
--	UNDER MISSILE ATTACK
--
----------------------------------------------


function Is_Player_Under_Missile_Fire()
	for i = 1, #Rom_Main_Sunits do
		local current_sunit = Rom_Main_Sunits[i];
		
		if current_sunit.unit:is_under_missile_attack() then
			return true;
		end;
	end;
	
	return false;
end;




----------------------------------------------
--
--	MAIN ARMY ATTACK
--
----------------------------------------------



Area_Fort_Boundary = convex_area:new(
	{
		v(-14, 294),
		v(132, 136),
		v(18, 42),
		v(-120, 196)
	}
);


function Issue_Camp_Warning()
	bm:queue_advisor("Rom.Pro.Ves.AD.012", 25000);

	add_infotext(2, "Rom.Pro.Vesuvius.Info.044", "Rom.Pro.Vesuvius.Info.045", "Rom.Pro.Vesuvius.Info.046");
end;


BOOL_Main_Samnite_Attack_Launched = false;

function Launch_Samnite_Main_Attack(reason)
	if BOOL_Main_Samnite_Attack_Launched then
		return;
	end;

	bm:out("Launch_Samnite_Main_Attack() called, reason: " .. tostring(reason));
	
	BOOL_Main_Samnite_Attack_Launched = true;
	
	bm:remove_process("Samnite_Main_Attack_Watch");
	bm:remove_process("Roman_Cavalry_Position_Watch");
	
	-- create an AI planner for the main Samnite force down the hill, and instruct it to merge into the skirmisher force further up the hill
	SAI_Sam_Main = script_ai_planner:new("SAI_Sam_Main", Sam_Main_Sunits);
	SAI_Sam_Main:merge_into(SAI_Sam_Skirmishers);
	
	-- Advisor
	bm:callback(
		function()
			-- The main body of the enemy are advancing, Silanus!
			bm:queue_advisor("Rom.Pro.Ves.AD.004", 4000);
	
			-- Let them approach. That muddy ground will sap their strength!
			bm:queue_advisor("Rom.Pro.Ves.SI.006", 20000, false, function() add_infotext(2, "Rom.Pro.Vesuvius.Info.028", "Rom.Pro.Vesuvius.Info.029", "Rom.Pro.Vesuvius.Info.030") end);
		end,
		10000
	);
		
	bm:watch(function() return distance_between_forces(Rom_Sunits, Sam_Main_Sunits, true) < 30 end, 20000, function() Issue_Battle_Joined_Advice() end);
	
	bm:watch(function() return Area_Fort_Boundary:is_in_area(Sam_Sunits, true) end, 1000, function() Issue_Camp_Warning() end);
	
end;


function Issue_Battle_Joined_Advice()
	-- Fight well, men, and hold your ground! The fate of Rutilus and all of Rome depends on us!
	bm:queue_advisor("Rom.Pro.Ves.SI.007", 8000);
	
	bm:callback(function() Issue_General_Abilities_Advice() end, 50000);
end;











----------------------------------------------
--
--	GENERALS ABILITIES ADVICE
--
----------------------------------------------

function Issue_General_Abilities_Advice()
	-- Advisor
	-- Propraetor, your very presence can sway this battle! Your word can rally and inspire the men before you. Use your influence!
	bm:queue_advisor("Rom.Pro.Ves.AD.005", 12000, false, function() Issue_General_Abilities_Infotext() end);
end;


function Issue_General_Abilities_Infotext()
	add_infotext(2, "Rom.Pro.Vesuvius.Info.031","Rom.Pro.Vesuvius.Info.032","Rom.Pro.Vesuvius.Info.033","Rom.Pro.Vesuvius.Info.034","Rom.Pro.Vesuvius.Info.035");
end;









----------------------------------------------
--
--	FORCE VISIBILITY
--
----------------------------------------------

function Force_Visibility(sunits, value)

	for i = 1, #sunits do
		local current_sunit = sunits[i];
		
		current_sunit.uc:set_always_visible_to_all(value)
	end;
	
end;







----------------------------------------------
--
--	GAME FLOW
--
----------------------------------------------

-- pretty basic component highlighting wrapper

__component_highlighted = nil;
__component_highlighted_parent = nil;
__component_highlighted_circle = nil;


function Ves_Highlight_Component(parent, component, enabled, circle)
	bm:highlight_component(parent, component, enabled, circle);

	if enabled then
		__component_highlighted = component;
		__component_highlighted_parent = parent;
		__component_highlighted_circle = circle;
	else
		__component_highlighted = nil;
		__component_highlighted_parent = nil;
		__component_highlighted_circle = nil;
	end;
end;




-- stop any ui highlights that are currently running
function Ves_Stop_All_Highlights()
	if __component_highlighted then
		Ves_Highlight_Component(__component_highlighted_parent, __component_highlighted, false, __component_highlighted_circle);
	end;
end;



BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending()
	if not BOOL_Battle_Is_Ending then
		BOOL_Battle_Is_Ending = true;
					
		if is_routing_or_dead(Alliance_Rom) then	
			bm:out("Player has lost, army is routing");
			
			Player_Has_Lost();
			
		elseif not Army_Rom_01:is_commander_alive() then
			bm:out("Player has lost, general is dead");
			
			-- Silanus has fallen, a black day! Men, retreat!
			bm:queue_advisor("Rom.Pro.Ves.AD.007", 10000);
			fail_objective("Rom.Pro.Vesuvius.Objective_03");
			
			bm:callback(function() UC_Rom_01_All:morale_behavior_rout(); bm:end_battle() end, 10000);
		elseif is_routing_or_dead(Alliance_Sam) then
			bm:out("Player has won !");
			
			complete_objective("Rom.Pro.Vesuvius.Objective_02");
			complete_objective("Rom.Pro.Vesuvius.Objective_03");
			
			-- The Samnites flee! Commander, you are surely feted by the Gods! No previous leader has driven the Samnites back so quickly!
			bm:queue_advisor("Rom.Pro.Ves.AD.009", 10000);
			
			-- Soldiers! Victory is yours! Your descendants will dine on your achievements here today! When he walks free, the Consul will bestow great privileges to you all! You make Rome proud!
			bm:queue_advisor("Rom.Pro.Ves.SI.008", 17000, false, function() Final_Victory_VO_Issued() end);
		else
			-- player has lost because the camp was captured
			bm:out("Player has lost, camp was captured");
			
			Player_Has_Lost();
		end;
	end;
end;


function Player_Has_Lost()
	-- The Samnites have won this day! Come, Silanus, we must flee! Every man, regroup in Rome!
	bm:queue_advisor("Rom.Pro.Ves.AD.006", 10000);
	
	fail_objective("Rom.Pro.Vesuvius.Objective_02");
	
	bm:callback(function() bm:end_battle() end, 10000);
end


function Final_Victory_VO_Issued()
	bm:callback(function() bm:end_battle() end, 17000);
end;

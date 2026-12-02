


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	MAIN BATTLE SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

startpos = STARTPOS_START;

BOOL_Skip_Camera_Objective = false;
BOOL_Skip_Village_Gameplay = false;
BOOL_Skip_To_Siege_Pos_Attack = false;
BOOL_Skip_To_City_Assault = false;

function Position_Roman_Slingers_On_Walls()
	SUnit_Rom_T_19.uc:occupy_zone(v(-202, -510));
	SUnit_Rom_T_20.uc:occupy_zone(v(-187, -552));
end;


-- called at start of deployment phase
function Deployment_Phase()
	bm:out("Battle is in deployment phase");
	
	bm:enable_cinematic_camera(true);
	cam:move_to(POS_Cam_First_Frame, POS_Targ_First_Frame, 0, true, 60);
	
	-- don't close the advisor after messages have finished playing
	bm:dont_close_queue_advice();
	
	-- where should battle start
	startpos = Where_Should_Battle_Start();
	
	Position_Roman_Slingers_On_Walls();
		
	-- hide Roman reinforcements
	Hide_Units(UC_Rom_04_All);
	Hide_Units(UC_Rom_05_All);
	
	-- make Start Battle button invisible
	UIComponent(bm:ui_component("finish_deployment")):SetVisible(false);
	
	-- put the camera at the first frame
	-- cam:move_to(POS_Cam_First_Frame, POS_Targ_First_Frame, 0, true, FOV_First_Frame);
		
	-- listen for loading screen being dismissed
	local uic = UIComponent(bm:ui_component("prologue"));
	
	if uic and uic:Visible() and uic:CurrentAnimationId() == "" then
		bm:out("Prologue loading screen is visible, waiting for it to be dismissed ...");
		eh:add_listener(
			"Loading_Screen_Dismissed",
			"LoadingScreenDismissed",
			true,
			function()
				bm:remove_process("loading_screen_watch");
				bm:end_current_battle_phase();
			end,
			false
		);
	else
		bm:out("Prologue loading screen is not visible, continuing immediately");
		bm:end_current_battle_phase();
	end;
end;



-- end of deployment phase i.e. battle start
function End_Deployment_Phase()
	Clear_Subtitles();

	if startpos == STARTPOS_START then
		bm:out("Initialising battle at beginning");
		Init_Battle();
		return;
	elseif startpos == STARTPOS_SIEGE_POSITION_ATTACK then
		bm:out("Initialising battle post-village");
		Init_Siege_Position_Attack();
		return;
	elseif startpos == STARTPOS_CITY_ATTACK then
		bm:out("Initialising battle post-siege position");
		Init_City_Attack();
		return;
	end;
	
	bm:out("Couldn't determine startpos " .. tostring(startpos) .. ", initialising at beginning");
	Init_Battle();
end;


-- determine whether we should start at the beginning or jump forwards
function Where_Should_Battle_Start()
	if BOOL_Skip_To_City_Assault then
		return STARTPOS_CITY_ATTACK;
	elseif BOOL_Skip_To_Siege_Pos_Attack then
		return STARTPOS_SIEGE_POSITION_ATTACK;
	else
		return STARTPOS_START;
	end;
end;





-- instantly loses the battle for the player
function Lose_Battle()
	Show_Units(UC_Rom_01_All);
	Show_Units(UC_Rom_02_All);
	Show_Units(UC_Rom_03_All);
	Show_Units(UC_Rom_04_All);
	Show_Units(UC_Rom_05_All);
		
	UC_Rom_01_All:morale_behavior_rout();
	UC_Rom_02_All:morale_behavior_rout();
	UC_Rom_03_All:morale_behavior_rout();
	UC_Rom_04_All:morale_behavior_rout();
	UC_Rom_05_All:morale_behavior_rout();
	
	bm:end_battle();
end;






BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending(reason)
	if not BOOL_Battle_Is_Ending then
		BOOL_Battle_Is_Ending = true;
					
		if is_routing_or_dead(Alliance_Rom) then	
			bm:out("Player has lost, army is routing");
							
			bm:callback(function() bm:end_battle() end, 10000);
		else
			bm:out("Player has won !");
			
			bm:callback(function() bm:end_battle() end, 10000);
		end;
	end;
end;






Samnite_Art_Targets = {
	{["targ"] = v(-130, -410), ["taken_by"] = nil},
	{["targ"] = v(-165, -332), ["taken_by"] = nil},
	{["targ"] = v(-210, -297), ["taken_by"] = nil},
	{["targ"] = v(-190, -310), ["taken_by"] = nil},
	{["targ"] = v(-220, -465), ["taken_by"] = nil},
	{["targ"] = v(-175, -543), ["taken_by"] = nil},
	{["targ"] = v(-270, -450), ["taken_by"] = nil},
	{["targ"] = v(-250, -460), ["taken_by"] = nil},
	{["targ"] = v(-305, -445), ["taken_by"] = nil},
	{["targ"] = v(-335, -410), ["taken_by"] = nil},
	{["targ"] = v(-320, -440), ["taken_by"] = nil},
	{["targ"] = v(-238, -300), ["taken_by"] = nil},
	{["targ"] = v(-193, -352), ["taken_by"] = nil}
};

Samnite_Art_Targets_Near_Town_Defenders = {
	{["targ"] = v(-80, -382), ["taken_by"] = nil},
	{["targ"] = v(-130, -410), ["taken_by"] = nil},
	{["targ"] = v(-165, -332), ["taken_by"] = nil},
	{["targ"] = v(-210, -297), ["taken_by"] = nil},
	{["targ"] = v(-190, -310), ["taken_by"] = nil},
	{["targ"] = v(-220, -465), ["taken_by"] = nil},
	{["targ"] = v(-175, -543), ["taken_by"] = nil},
	{["targ"] = v(-90, -415), ["taken_by"] = nil},
	{["targ"] = v(-68, -483), ["taken_by"] = nil},
	{["targ"] = v(-20, -452), ["taken_by"] = nil},
	{["targ"] = v(-62, -400), ["taken_by"] = nil},
	{["targ"] = v(-10, -473), ["taken_by"] = nil},
	{["targ"] = v(-270, -450), ["taken_by"] = nil},
	{["targ"] = v(-250, -460), ["taken_by"] = nil},
	{["targ"] = v(-305, -445), ["taken_by"] = nil},
	{["targ"] = v(-335, -410), ["taken_by"] = nil},
	{["targ"] = v(-320, -440), ["taken_by"] = nil},
	{["targ"] = v(-238, -300), ["taken_by"] = nil},
	{["targ"] = v(-193, -352), ["taken_by"] = nil},
	{["targ"] = v(-75, -515), ["taken_by"] = nil}
};




BOOL_Allow_Firing_Near_Town_Defenders = false;

function Start_Samnite_Artillery_Firing()
	-- stop this loop if siege engines are all routed
	if is_routing_or_dead(Samnite_Siege_Position_Engines) then
		bm:remove_process("Samnite_Artillery_Ammo_Watch");
		return;
	end;
	
	local target_list = Samnite_Art_Targets;
	
	if BOOL_Allow_Firing_Near_Town_Defenders then
		target_list = Samnite_Art_Targets_Near_Town_Defenders;
	end;
	
	for i = 1, #Samnite_Siege_Position_Engines do
		local current_engine = Samnite_Siege_Position_Engines[i];
				
		if not is_routing_or_dead(current_engine.unit) then
			local target_found = false;
			local random_target = -1;
		
			while not target_found do
				random_target = math.random(1, #target_list);
				
				if target_list[random_target].taken_by == nil then
					target_found = true;
				end;
			end;
			
			if current_engine.art_target then
				current_engine.art_target.taken_by = nil;
			end;
			current_engine.art_target = target_list[random_target];
			target_list[random_target].taken_by = current_engine;
		
			-- refresh ammo
			current_engine.unit:set_current_ammo_unary(1);
			
			current_engine.uc:halt();
			current_engine.uc:attack_location(current_engine.art_target.targ);
			
			bm:out(current_engine.name .. " now targeting " .. v_to_s(current_engine.art_target.targ));
		elseif current_engine.art_target.taken_by == current_engine then
			current_engine.art_target.taken_by = nil;
		end;
	end;
	
	bm:callback(function() Start_Samnite_Artillery_Firing() end, 45000, "Samnite_Artillery");
end;



function OnKeyPressed()
	bm:out("OnKeyPressed() called");
end;
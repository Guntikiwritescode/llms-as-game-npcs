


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
end;



-- end of deployment phase i.e. battle start
function End_Deployment_Phase()
		
	-- launch cutscene, or straight into battle without it
	Play_Cutscene_Intro();
	-- Start_Battle_No_Cutscene();
end;


function Start_Battle_No_Cutscene()
	cam:fade(false, 0.5);
	
	Start_Battle();
end;



-- the interactive battle has started
function Start_Battle()
	bm:out("Battle is Starting");
		
	--start rout manager
	bm:start_rout_manager(1);
	
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
	
	bm:callback(
		function()
			bm:out("About to test for prologue ui_component");
			
			if bm:ui_component("prologue") then
				bm:out("prologue ui_component found");
			else
				bm:out("prologue ui_component not found");
			end;
		end, 
		5000
	);
	
	
	Show_Random_Ping_Marker();
	bm:callback(function() Show_Random_Ping_Marker() end, 10000);
end;



function Show_Random_Ping_Marker()
	local rnd_x = math.random(-100, 100);
	local y = 10;
	local rnd_z = math.random(-100, 100);
	
	bm:out("Showing random ping marker at [" .. rnd_x .. ", " .. y .. ", " .. rnd_z .. "]");
	bm:add_ping_icon(rnd_x, y, rnd_z, 3, false);
	
	bm:callback(
		function() 
			bm:remove_ping_icon(rnd_x, y, rnd_z);
			Show_Random_Ping_Marker();
		end, 
		20000
	);
end;







BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending()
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

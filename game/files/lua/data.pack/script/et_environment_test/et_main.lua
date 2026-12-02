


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
	-- Play_Cutscene_Intro();
	Start_Battle_No_Cutscene();
end;


function Start_Battle_No_Cutscene()
	cam:fade(false, 0.5);
	
	bm:enable_cinematic_ui(false, true, false);
	
	Start_Battle();
end;



-- the interactive battle has started
function Start_Battle()
	bm:out("Battle is Starting");
	
	-- register victory and defeat VO callbacks
	bm:setup_victory_callback(function() Battle_Is_Ending() end);
	
	AddEventCallBack("ComponentLClickUp", OnComponentLClickUp);
	
	output_unit_info(SUnit_Egy_01, "Event handler has been registered");
end;


function output_unit_info(sunit, pretext)
	bm:out("");
	bm:out("=====");
	bm:out("output_unit_info called, pretext is " .. tostring(pretext));
	bm:out("\tsunit is " .. sunit.name);
	bm:out("\t\t->sunit.unit:is_routing() is " .. tostring(sunit.unit:is_routing()));
	bm:out("\t\t->sunit.unit:number_of_men_alive() is " .. tostring(sunit.unit:number_of_men_alive()));
	bm:out("\t\t->sunit.unit:position() is " .. v_to_s(sunit.unit:position()));
	bm:out("=====");
	bm:out("");
end;


function OnComponentLClickUp(context)
	output_unit_info(SUnit_Egy_01, "Event has been triggered");
	
	bm:callback(
		function() output_unit_info(SUnit_Egy_01, "1000ms after event triggered") end,
		1000
	);
end;





BOOL_Battle_Is_Ending = false;

-- the game has gone to victory countdown phase, someone has won
function Battle_Is_Ending()
	if not BOOL_Battle_Is_Ending then
		BOOL_Battle_Is_Ending = true;
					
		if is_routing_or_dead(Alliance_Egy) then	
			bm:out("Player has lost, army is routing");
									
			bm:callback(function() bm:end_battle() end, 10000);
		else
			bm:out("Player has won !");
					
			bm:callback(function() bm:end_battle() end, 10000);
		end;
	end;
end;



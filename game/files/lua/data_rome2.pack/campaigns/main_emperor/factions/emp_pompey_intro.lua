
-- this line needs to be present - due to the way this script file is loaded by the main script it
-- does not have access to the global script environment. This line gives it access.
setfenv(1, _G.script_env);


-------------------------------------------------------
--	Intro cutscene construction
--	This function declares and configures the cutscene 
--	and loads it with actions.
--	Customise it to suit.
-------------------------------------------------------

function cutscene_intro_construct()

	cutscene_intro = campaign_cutscene:new(
		local_faction .. "_intro",							-- string name for this cutscene
		43,													-- length of cutscene in seconds
		function() start_faction() end						-- end callback
	);

	--cutscene_intro:set_debug();
	cutscene_intro:set_skip_camera(cam_start_x, cam_start_y, cam_start_h, cam_start_r);

	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3, 
				{cam_start_x, cam_start_y, 1, cam_start_r}, 
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}
			) 
		end, 
		0
	);
	
	cutscene_intro:action(function() show_advice("3099_TWRII_Emperor_Faction_Intro_Pompey_1_Thread") end, 0.5);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
			3,  
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}, 
				{cam_start_x, cam_start_y, cam_start_h, -0.306}
			) 
		end, 
		3
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3,  
				{cam_start_x, cam_start_y, cam_start_h, -0.306}, 
				{185.166992, 212.654602, cam_start_h, cam_start_r}
			) 
		end, 
		6
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3,  
				{185.166992, 212.654602, cam_start_h, cam_start_r},
				{185.166992, 212.654602, cam_start_h, 0.15}
			) 
		end, 
		9
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				4,  
				{185.166992, 212.654602, cam_start_h, 0.15},
				{209.23201, 292.930756, cam_start_h, cam_start_r}
				
			) 
		end, 
		12
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_pompey", "emp_latium_rome") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_pompey", "emp_italia_beneventum") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_pompey", "emp_sicily_cosentia") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2,  
				{209.23201, 292.930756, cam_start_h, cam_start_r},
				{209.23201, 292.930756, cam_start_h, 0.15}
			) 
		end, 
		16
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				7,  
				{209.231995, 292.930756, cam_start_h, 0.15},
				{223.269943, 283.282166, cam_start_h, cam_start_r},
				{223.938416, 225.004776, cam_start_h, cam_start_r},
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}
				
			) 
		end, 
		18
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				4,  
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r},
				{305.492096, 250.47702, cam_start_h, cam_start_r}
			) 
		end, 
		25
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				7,  
				{305.492096, 250.47702, cam_start_h, cam_start_r},
				{305.492126, 250.47702, cam_start_h, -0.818998}
			) 
		end, 
		29
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_pompey", "emp_achaia_athenae") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2,  
				{305.492126, 250.47702, cam_start_h, -0.818998},
				{cam_start_x, cam_start_y, cam_start_h, 0.15}	
			) 
		end, 
		36
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				5,  
				{cam_start_x, cam_start_y, cam_start_h, 0.15}, 
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}
			) 
		end, 
		38
	);
	
end;


-------------------------------------------------------
--	Construct and then start the cutscene
-------------------------------------------------------

function cutscene_intro_play()
	cutscene_intro_construct();
	cutscene_intro:start();
end;


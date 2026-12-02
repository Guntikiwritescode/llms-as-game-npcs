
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
		45.5,													-- length of cutscene in seconds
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
	
	cutscene_intro:action(function() show_advice("3094_TWRII_Emperor_Faction_Intro_Dacia_1_Thread") end, 0.5);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				8,  
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r},
				{306.829041, 330.753174, cam_start_h, cam_start_r},
				{284.76947, 333.454773, cam_start_h, cam_start_r},
				{274.073914, 367.417755, cam_start_h, cam_start_r}
			) 
		end, 
		3
	);
	
		cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3, 
				{274.073914, 367.417755, cam_start_h, cam_start_r}, 
				{260.704407, 388.258728, cam_start_h, cam_start_r}
			) 
		end, 
		11
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3, 
				{260.704407, 388.258728, cam_start_h, cam_start_r}, 
				{260.704407, 388.258728, cam_start_h, 0.15}
			) 
		end, 
		14
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_dacia", "emp_hercynia_istros") end, 6);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_dacia", "emp_dacia_petrodava") end, 9);
	
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				5, 
				{260.704407, 388.258728, cam_start_h, 0.15},
				{373.676331, 361.628601, cam_start_h, cam_start_r}
			) 
		end, 
		17
	);
		
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				4, 
				{373.676331, 361.628601, cam_start_h, cam_start_r},
				{373.676331, 361.628601, cam_start_h, 0.15}
			) 
		end, 
		22
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_dacia", "emp_sarmatia_olbia") end, 12);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				5.5, 
				
				{373.676331, 361.628601, cam_start_h, 0.15},
				{334.23645, 335.770447, cam_start_h, cam_start_r},
				{321.535461, 301.421509, cam_start_h, cam_start_r}
			) 
		end, 
		26
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_dacia", "emp_thracia_odessos") end, 12);	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_dacia", "emp_thracia_pulpudeva") end, 12);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_dacia", "emp_thracia_antheia") end, 12);

	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{321.535461, 301.421509, cam_start_h, cam_start_r},
				{321.535461, 301.421509, cam_start_h, 0.15}
			) 
		end, 
		31.5
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				5.5, 
				
				{321.535461, 301.421509, cam_start_h, 0.15},
				{301.481262, 283.668091, cam_start_h, cam_start_r},
				{264.046783, 315.31546, cam_start_h, cam_start_r}
			) 
		end, 
		33.5
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_dacia", "emp_macedonia_odessos") end, 12);	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_dacia", "emp_thracia_naissos") end, 12);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_dacia", "emp_macedonia_thessalonica") end, 12);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_dacia", "emp_illyricum_narona") end, 12);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_dacia", "emp_illyricum_dyrrachium") end, 12);
	
		cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				1.5, 
				{264.046783, 315.31546, cam_start_h, cam_start_r},
				{264.046783, 315.31546, cam_start_h, 0.15}
			) 
		end, 
		39
	);
	
		cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				5, 
				{264.046783, 315.31546, cam_start_h, 0.15},
				{cam_start_x, cam_start_y,  cam_start_h, 0.15}
			) 
		end, 
		40.5
	);
	
end;


-------------------------------------------------------
--	Construct and then start the cutscene
-------------------------------------------------------

function cutscene_intro_play()
	cutscene_intro_construct();
	cutscene_intro:start();
end;


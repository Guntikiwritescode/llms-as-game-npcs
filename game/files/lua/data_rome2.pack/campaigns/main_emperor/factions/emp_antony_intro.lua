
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
		42.5,													-- length of cutscene in seconds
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
	
	cutscene_intro:action(function() show_advice("3097_TWRII_Emperor_Faction_Intro_Antony_1_Thread") end, 0.5);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3,  
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r},
				{444.534454, 237.354965, cam_start_h, cam_start_r}
			) 
		end, 
		3
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_mesopotamia_edessa") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2,  
				{444.534454, 237.354965, cam_start_h, cam_start_r},
				{444.534454, 237.354965, cam_start_h, 0.15}
			) 
		end, 
		6
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				8.5,  
				{444.534454, 237.354965, cam_start_h, 0.15},
				{445.87146, 264.370972, cam_start_h, cam_start_r},
				{468.599487, 253.56456, cam_start_h, cam_start_r},
				{489.990662, 193.357452, cam_start_h, cam_start_r}
			) 
		end, 
		8
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_armenia_arsamosata") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_armenia_carana") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_armenia_tigranocerta") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_armenia_artaxa") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_bithynia_et_pontus_trapezos") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_mesopotamia_hatra") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_mesopotamia_ctesiphon") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3,  
				{489.990662, 193.357452, cam_start_h, cam_start_r},
				{489.990662, 193.357452, cam_start_h, 0.15}
			) 
		end, 
		16.5
	);
	
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2.5,  
				{489.990662, 193.357452, cam_start_h, 0.15},
				{321.535461, 301.421509, cam_start_h, cam_start_r}
			) 
		end, 
		19.5
	);
	
	
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2,  
				{321.535461, 301.421509, cam_start_h, cam_start_r},
				{321.535461, 301.421509, cam_start_h, 0.15}
			) 
		end, 
		22
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_thracia_pulpudeva") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_thracia_odessos") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_thracia_antheia") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_dacia_pelendava") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_dacia_zarmizegetusa") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_pannonia_aquincum") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_raetia_et_noricum_noreia") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_cisalpina_patavium") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_latium_arretium") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_antony", "emp_latium_roma") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				5,  
				{321.535461, 301.421509, cam_start_h, 0.15},
				{306.829041, 330.753174, cam_start_h, cam_start_r},
				{274.073914, 367.417755, cam_start_h, cam_start_r}
			) 
		end, 
		24
	);

	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2,  
				{274.073914, 367.417755, cam_start_h, cam_start_r},
				{274.073914, 367.417755, cam_start_h, 0.15}
			) 
		end, 
		29
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				7,  
				{274.073914, 367.417755, cam_start_h, 0.15},
				{234.634003, 363.944275, cam_start_h, cam_start_r},
				{207.226593, 339.629852, cam_start_h, cam_start_r},
				{200.54187, 313.385742, cam_start_h, cam_start_r},
				{209.23201, 292.930725, cam_start_h, cam_start_r}
			) 
		end, 
		31
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				4.5,  
				{209.23201, 292.930725, cam_start_h, cam_start_r},
				{209.23201, 292.930725, cam_start_h, 0.15}
			) 
		end, 
		38
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2,  
				{209.23201, 292.930725, cam_start_h, 0.15},
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}
			) 
		end, 
		42.5
	);
	
end;


-------------------------------------------------------
--	Construct and then start the cutscene
-------------------------------------------------------

function cutscene_intro_play()
	cutscene_intro_construct();
	cutscene_intro:start();
end;


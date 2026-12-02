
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
		46.5,													-- length of cutscene in seconds
		function() start_faction() end						-- end callback
	);

	--cutscene_intro:set_debug();
	cutscene_intro:set_skip_camera(cam_start_x, cam_start_y, cam_start_h, cam_start_r);

	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				4, 
				{cam_start_x, cam_start_y, 1, cam_start_r}, 
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}
			) 
		end, 
		0
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3.5, 
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r},
				{cam_start_x, cam_start_y, cam_start_h, 0.35}
			) 
		end, 
		4
	);
	
	cutscene_intro:action(function() show_advice("3090_TWRII_Emperor_Faction_Intro_Armenia_1_Thread") end, 0.5);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3.5, 
				{cam_start_x, cam_start_y, cam_start_h, 0.35},	
				{437.181274, 218.443756, cam_start_h, cam_start_r}
			) 
		end, 
		7.5
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{437.181274, 218.443756, cam_start_h, cam_start_r},
				{437.181274, 218.443756, cam_start_h, 0.15}
			) 
		end, 
		11
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_armenia", "emp_syria_samosata") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_armenia", "emp_syria_tarsus") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_armenia", "emp_syria_thapsacus") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_armenia", "emp_syria_antioch") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3,  
				{437.181274, 218.443756, cam_start_h, 0.15},
				{469.267944, 220.75943, cam_start_h, cam_start_r}		
			) 
		end, 
		13
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2,  
				{469.267944, 220.75943, cam_start_h, cam_start_r},
				{469.267944, 220.75943, cam_start_h, 0.15}
			) 
		end, 
		16
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_armenia", "emp_mesopotamia_edessa") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_armenia", "emp_mesopotamia_hatra") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				5, 
				{469.267944, 220.75943, cam_start_h, 0.15},
				{500.017731, 241.600342, cam_start_h, cam_start_r},
				{502.023132, 254.336456, cam_start_h, cam_start_r}			
			) 
		end, 
		18
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3.5, 
				{502.023132, 254.336456, cam_start_h, cam_start_r},
				{502.023132, 254.336456, cam_start_h, 0.15}
			) 
		end, 
		23
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				5, 
				{502.023132, 254.336456, cam_start_h, 0.15},
				{491.327576, 298.333984, cam_start_h, cam_start_r}			
			) 
		end, 
		26.5
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2.5, 
				{491.327576, 298.333984, cam_start_h, cam_start_r},
				{491.327576, 298.333984, cam_start_h, 0.15}
			) 
		end, 
		31.5
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_armenia", "emp_caucasia_gabata") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_armenia", "emp_scythia_samandar") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_armenia", "emp_caucasia_mtskheta") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				8, 
				{491.327576, 298.333984, cam_start_h, 0.15},
				{504.028564, 322.648376, cam_start_h, cam_start_r},
				{516.729553, 286.755676, cam_start_h, cam_start_r}
			) 
		end, 
		34
	);
	
		cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3.5, 
				{516.729553, 286.755676, cam_start_h, cam_start_r},
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}
			) 
		end, 
		42
	);
	
end;


-------------------------------------------------------
--	Construct and then start the cutscene
-------------------------------------------------------

function cutscene_intro_play()
	cutscene_intro_construct();
	cutscene_intro:start();
end;


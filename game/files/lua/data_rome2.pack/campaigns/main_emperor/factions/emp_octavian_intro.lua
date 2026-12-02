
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
				4, 
				{cam_start_x, cam_start_y, 1, cam_start_r}, 
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}
			) 
		end, 
		0
	);
	
	cutscene_intro:action(function() show_advice("3096_TWRII_Emperor_Faction_Intro_Octavian_1_Thread") end, 0.5);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				9, 
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r},
				{200.54187, 313.385742, cam_start_h, cam_start_r},
				{185.166992, 342.331482, cam_start_h, cam_start_r},
				{167.786682, 353.137878, cam_start_h, cam_start_r}
			) 
		end, 
		4
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_octavian", "emp_raetia_et_noricum_octoduris") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{167.786682, 353.137878, cam_start_h, cam_start_r},
				{167.786682, 353.137878, cam_start_h, 0.15}
			) 
		end, 
		13
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				4, 
				{167.786682, 353.137878, cam_start_h, 0.15},
				{195.194077, 405.240173, cam_start_h, cam_start_r}
			) 
		end, 
		15
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_octavian", "emp_hercynia_bergium") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2.5, 
				{195.194077, 405.240173, cam_start_h, cam_start_r},
				{195.194077, 405.240173, cam_start_h, 0.15}
			) 
		end, 
		19
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				5, 
				{195.194077, 405.240173, cam_start_h, 0.15,},
				{177.813782, 290.229187, cam_start_h, cam_start_r},
				{223.938416, 225.004776, cam_start_h, cam_start_r} 
			) 
		end, 
		21.5		
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_octavian", "emp_corsica_et_sardinia_aleria") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_octavian", "emp_corsica_et_sardinia_caralis") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_octavian", "emp_sicily_panormus") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_octavian", "emp_sicily_agrigentum") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_octavian", "emp_sicily_syracuse") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				1.5, 
				{223.938416, 225.004776, cam_start_h, cam_start_r},
				{223.938416, 225.004776, cam_start_h, 0.15}
			) 
		end, 
		26.5
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				8, 
				{223.938416, 225.004776, cam_start_h, 0.15}, 
				{233.297028, 255.880203, cam_start_h, cam_start_r}, 
				{223.269943, 283.282166, cam_start_h, cam_start_r}, 
				{cam_start_x, cam_start_y, cam_start_h, 0.35} 
			) 
		end, 
		28
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				6.5, 
				{cam_start_x, cam_start_y, cam_start_h, 0.35},
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}
			) 
		end, 
		36
	);
	
end;




-------------------------------------------------------
--	Construct and then start the cutscene
-------------------------------------------------------

function cutscene_intro_play()
	cutscene_intro_construct();
	cutscene_intro:start();
end;


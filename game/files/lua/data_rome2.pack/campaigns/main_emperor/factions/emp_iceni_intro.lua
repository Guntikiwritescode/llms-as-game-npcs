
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
		43.5,													-- length of cutscene in seconds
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
	
	cutscene_intro:action(function() show_advice("3092_TWRII_Emperor_Faction_Intro_Iceni_1_Thread") end, 0.5);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3, 
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r},
				{100.270935, 446.150146, cam_start_h, cam_start_r}
			) 
		end, 
		4
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_iceni", "emp_britannia_sleaford") end, 0.5);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				5, 
				{100.270935, 446.150146, cam_start_h, cam_start_r},
				{100.270935, 446.150146, cam_start_h, 0.35}
			) 
		end, 
		7
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_iceni", "emp_britannia_iska") end, 0.5);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				6, 
				{100.270935, 446.150146, cam_start_h, 0.35},
				{91.580788, 467.377014, cam_start_h, cam_start_r},
				{68.184235, 435.343689, cam_start_h, cam_start_r}
			) 
		end, 
		12
	);	
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{68.184235, 435.343689, cam_start_h, cam_start_r},
				{79.548264, 421.063843, cam_start_h, cam_start_r}
			) 
		end, 
		18
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				4, 
				{79.548264, 421.063843, cam_start_h, cam_start_r},
				{79.548264, 421.063843, cam_start_h, 0.15}
			) 
		end, 
		20
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_iceni", "emp_britannia_mordiunon") end, 0.5);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_iceni", "emp_pretanic_isles_stanwick") end, 0.5);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_iceni", "emp_pretanic_isles_elbana") end, 0.5);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_iceni", "emp_pretanic_isles_eilodon") end, 0.5);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_iceni", "emp_emp_gallia_darioritum") end, 0.5);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				17.5, 
				{79.548264, 421.063843, cam_start_h, 0.15},
				{82.222168, 373.206909, cam_start_h, cam_start_r},
				{108.29261, 400.608887, cam_start_h, cam_start_r},
				{135.031525, 416.818481, cam_start_h, cam_start_r},
				{155.754181, 427.238953, cam_start_h, cam_start_r}
			) 
		end, 
		24
	);	
	
		cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{155.754181, 427.238953, cam_start_h, cam_start_r},
				{cam_start_x, cam_start_y, cam_start_h, 0.15}
			) 
		end, 
		41.5
	);
	

	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_iceni", "emp_gallia_darioritum") end, 5);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_iceni", "emp_gallia_iuliobana") end, 5);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_iceni", "emp_belgica_nemecatum") end, 5);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_iceni", "emp_germania_minor_bavay") end, 5);

	
end;


-------------------------------------------------------
--	Construct and then start the cutscene
-------------------------------------------------------

function cutscene_intro_play()
	cutscene_intro_construct();
	cutscene_intro:start();
end;


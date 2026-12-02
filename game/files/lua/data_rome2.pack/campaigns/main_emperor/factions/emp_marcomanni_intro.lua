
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
		42,													-- length of cutscene in seconds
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
	
	cutscene_intro:action(function() show_advice("3095_TWRII_Emperor_Faction_Intro_Marcomanni_1_Thread") end, 0.5);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				4, 
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}, 
				{155.754181, 427.238953, cam_start_h, cam_start_r}
			) 
		end, 
		3
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_marcomanni", "emp_germania_minor_bavay") end, 0.5);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{155.754181, 427.238953, cam_start_h, cam_start_r},
				{155.754181, 427.238953, cam_start_h, 0.15}
			) 
		end, 
		7
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2.5, 
				{155.754181, 427.238953, cam_start_h, 0.15}, 
				{231.109375, 409.219238, cam_start_h, cam_start_r}
			) 
		end, 
		9
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{231.109375, 409.219238, cam_start_h, cam_start_r},
				{231.109375, 409.219238, cam_start_h, 0.15}
			) 
		end, 
		11.5
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{231.109375, 409.219238, cam_start_h, 0.15}, 
				{206.531097, 384.955139, cam_start_h, cam_start_r}
			) 
		end, 
		13.5
	);

	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				1.5, 
				{206.531097, 384.955139, cam_start_h, cam_start_r},
				{206.531097, 384.955139, cam_start_h, 0.15}
			) 
		end, 
		15.5
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				4, 
				{206.531097, 384.955139, cam_start_h, 0.15}, 
				{165.838882, 353.267822, cam_start_h, cam_start_r}
			) 
		end, 
		17
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				4, 
				{165.838882, 353.267822, cam_start_h, cam_start_r},
				{165.838882, 353.267822, cam_start_h, 0.15}
				
			) 
		end, 
		21
	);

	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				17, 
				{165.838882, 353.267822, cam_start_h, 0.15}, 
				{181.830826, 340.279938, cam_start_h, cam_start_r},
				{174.887085, 326.223877, cam_start_h, cam_start_r}, 
				{150.406403, 306.824707, cam_start_h, cam_start_r},
				{129.015289, 343.103363, cam_start_h, cam_start_r}, 
				{163.775864, 380.925781, cam_start_h, cam_start_r},
				{194.94986, 404.761627, cam_start_h, cam_start_r} 
			) 
		end, 
		25
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_marcomanni", "emp_narbonensis_massilia") end, 13);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_marcomanni", "emp_cisalpina_mediolanium") end, 13);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_marcomanni", "emp_cisalpina_genua") end, 13);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_marcomanni", "emp_aquitania_gergovia") end, 13);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_marcomanni", "emp_gallia_bibracte") end, 13);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_marcomanni", "emp_germania_minor_vesonto") end, 13);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_marcomanni", "emp_belgica_treverorum") end, 13);	
	
end;
-------------------------------------------------------
--	Construct and then start the cutscene
-------------------------------------------------------

function cutscene_intro_play()
	cutscene_intro_construct();
	cutscene_intro:start();
end;


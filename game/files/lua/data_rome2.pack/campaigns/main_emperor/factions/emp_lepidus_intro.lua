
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
		40.5,													-- length of cutscene in seconds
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
	
	cutscene_intro:action(function() show_advice("3098_TWRII_Emperor_Faction_Intro_Lepidus_1_Thread") end, 0.5);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				12.5,  
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r},
				{56.820194, 235.039307, cam_start_h, cam_start_r},
				{72.195068, 298.71991, cam_start_h, cam_start_r}
			) 
		end, 
		3
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_lepidus", "emp_tarraconensis_aracillum") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2.25,  
				{72.195068, 298.71991, cam_start_h, cam_start_r},
				{72.195068, 298.71991, cam_start_h, 0.15}
			) 
		end, 
		15.5
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				1.25,  
				{72.195068, 298.71991, cam_start_h, 0.15},
				{82.89064, 192.971512, cam_start_h, cam_start_r}
			) 
		end, 
		17.75
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_lepidus", "emp_mauretania_siga") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				1.25,  
				{82.89064, 192.971512, cam_start_h, cam_start_r},
				{82.89064, 192.971512, cam_start_h, 0.15}
			) 
		end, 
		19
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2.5,  
				{82.89064, 192.971512, cam_start_h, 0.15},
				{178.482254, 288.299438, cam_start_h, cam_start_r}
				) 
		end, 
		20.25
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				6.25,  
				{178.482254, 288.299438, cam_start_h, cam_start_r},
				{173.134476, 248.933228, cam_start_h, cam_start_r},
				{202.547302, 237.354965, cam_start_h, cam_start_r},
				{223.938416, 225.004776, cam_start_h, cam_start_r}
			) 
		end, 
		22.75
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_lepidus", "emp_sicily_syracuse") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_lepidus", "emp_sicily_panormus") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_lepidus", "emp_sicily_agrigentum") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_lepidus", "emp_corsica_et_sardinia_aleria") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_lepidus", "emp_corsica_et_sardinia_caralis") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_lepidus", "emp_latium_roma") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_lepidus", "emp_italia_beneventum") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_lepidus", "emp_italia_cosentia") end, 3);
	
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2,  
				{223.938416, 225.004776, cam_start_h, cam_start_r},
				{223.938416, 225.004776, cam_start_h, 0.15}
			) 
		end, 
		29
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				6,  
				{223.938416, 225.004776, cam_start_h, 0.15},
				{233.297058, 255.880203, cam_start_h, cam_start_r},
				{223.269943, 283.282166, cam_start_h, cam_start_r},
				{209.231995, 292.930756, cam_start_h, cam_start_r}
			) 
		end, 
		31
	);
		
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2,  
				{209.231995, 292.930756, cam_start_h, cam_start_r},
				{209.231995, 292.930756, cam_start_h, 0.15}
			) 
		end, 
		37
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				1.5,  
				{209.231995, 292.930756, cam_start_h, 0.15},
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}
			) 
		end, 
		39
	);
	
end;



-------------------------------------------------------
--	Construct and then start the cutscene
-------------------------------------------------------

function cutscene_intro_play()
	cutscene_intro_construct();
	cutscene_intro:start();
end;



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
		48.5,													-- length of cutscene in seconds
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
	
	cutscene_intro:action(function() show_advice("3091_TWRII_Emperor_Faction_Intro_Egypt_1_Thread") end, 0.5);
		
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				7, 
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}, 
				{362.312317, 142.027039, cam_start_h, cam_start_r}, 
				{386.377319, 106.520279, cam_start_h, cam_start_r} 
			)
		end, 
		3
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{386.377319, 106.520279, cam_start_h, cam_start_r},
				{386.377319, 106.520279, cam_start_h, 0.15}
			) 
		end, 
		10
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_judea_salamis") end, 2);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_syria_antioch") end, 2);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_syria_tarsus") end, 2);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_judea_tyros") end, 2);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_syria_thapsacus") end, 2);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_syria_samosata") end, 2);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2.5, 
				{386.377319, 106.520279, cam_start_h, 0.15},
				{415.121674, 231.179871, cam_start_h, cam_start_r}
			) 
		end, 
		12
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				1.5, 
				{415.121674, 231.179871, cam_start_h, cam_start_r},
				{415.121674, 231.179871, cam_start_h, 0.15}
			) 
		end, 
		14.5
	);
	
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{415.121674, 231.179871, cam_start_h, 0.15}, 
				{444.534424, 237.35498, cam_start_h, cam_start_r}
			) 
		end, 
		16
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				1.5, 
				{444.534424, 237.35498, cam_start_h, cam_start_r},
				{444.534424, 237.35498, cam_start_h, 0.15}
			) 
		end, 
		18
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_mesopotamia_edessa") end, 8);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_mesopotamia_hatra") end, 8);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_palmyra_dura") end, 8);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_mesopotamia_ctesiphon") end, 8);
	
		cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{444.534424, 237.35498, cam_start_h, 0.15}, 
				{318.090851, 138.799255, cam_start_h, cam_start_r}
			) 
		end, 
		19.5
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2.5, 
				{318.090851, 138.799255, cam_start_h, 0}, 
				{318.090851, 138.799255, cam_start_h, 0.15}
			) 
		end, 
		21.5
	);

	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2.5, 
				{318.090851, 138.799255, cam_start_h, 0.15}, 
				{416.458618, 155.535034, cam_start_h, 0}
			) 
		end, 
		24
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2,  
				{416.458618, 155.535034, cam_start_h, 0},
				{416.458618, 155.535034, cam_start_h, 0.15}
			) 
		end, 
		26.5
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_nabataea_petra") end, 8);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2,  
				{416.458618, 155.535034, cam_start_h, 0.15},
				{421.137878, 70.241623, cam_start_h, 0}
			) 
		end, 
		28.5
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2,  
				{421.137878, 70.241623, cam_start_h, 0},
				{421.137878, 70.241623, cam_start_h, 0.15}
			) 
		end, 
		30.5
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_arabia_magna_adummatu") end, 8);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_arabia_magna_yathrib") end, 8);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_arabia_felix_marib") end, 8);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_arabia_felix_eudaemon") end, 8);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_aethiopia_aksum") end, 8);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_aethiopia_meroe") end, 8);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3, 
				{421.137878, 70.241623, cam_start_h, 0.15},
				{249.340393, 157.078812, cam_start_h, 0}
			) 
		end, 
		32.5
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_egypt", "emp_africa_macomades") end, 8);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				4, 
				{249.340393, 157.078812, cam_start_h, 0},
				{249.340393, 157.078812, cam_start_h, 0.15}
			) 
		end, 
		35.5
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2.5, 
				{249.340393, 157.078812, cam_start_h, 0.15},
				{cam_start_x, cam_start_y, cam_start_h, 0.3}
			) 
		end, 
		39.5
	);

cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				6.5,
				{cam_start_x, cam_start_y, cam_start_h, 0.3},
				{cam_start_x, cam_start_y, cam_start_h, 0}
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


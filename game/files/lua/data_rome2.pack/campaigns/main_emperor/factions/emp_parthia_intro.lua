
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
		50,													-- length of cutscene in seconds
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
	
	cutscene_intro:action(function() show_advice("3093_TWRII_Emperor_Faction_Intro_Parthia_1_Thread") end, 0.5);

	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				10, 
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r},
				{515.392578, 221.145355, cam_start_h, cam_start_r},
				{455.230042, 204.935745, cam_start_h, cam_start_r}
			) 
		end, 
		3
	);

	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3, 
				{455.230042, 204.935745, cam_start_h, cam_start_r},
				{437.181274, 218.443756, cam_start_h, cam_start_r}
			) 
		end, 
		13
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{437.181274, 218.443756, cam_start_h, cam_start_r},
				{437.181274, 218.443756, cam_start_h, 0.15}
			) 
		end, 
		16
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				10.5, 
				{437.181274, 218.443756, cam_start_h, 0.15},
				{409.773865, 200.304428, cam_start_h, cam_start_r},
				{398.409851, 216.899963, cam_start_h, cam_start_r},
				{404.426086, 239.670624, cam_start_h, cam_start_r},
				{429.159607, 253.950516, cam_start_h, cam_start_r}
			) 
		end, 
		18
	
	);
			
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_parthia", "emp_syria_samosata") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_parthia", "emp_syria_thapsacus") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_parthia", "emp_syria_antioch") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_parthia", "emp_syria_tarsus") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_parthia", "emp_judea_tyros") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_parthia", "emp_judea_salamis") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{429.159607, 253.950516, cam_start_h, cam_start_r},
				{429.159607, 253.950516, cam_start_h, 0.15}
			) 
		end, 
		28.5
	);

	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				8.5, 
				{429.159607, 253.950516, cam_start_h, 0.15},
				{572.212769, 276.335205, cam_start_h, cam_start_r}
			) 
		end, 
		30.5
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_parthia", "emp_media_magna_phraaspa") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_parthia", "emp_media_magna_gazaca") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{572.212769, 276.335205, cam_start_h, cam_start_r},
				{572.212769, 276.335205, cam_start_h, 0.15}
			) 
		end, 
		39
	);

cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3.5, 
				{572.212769, 276.335205, cam_start_h, 0.15},
				{446.539917, 162.096069, cam_start_h, cam_start_r}
			) 
		end, 
		41
	);	
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("emp_parthia", "emp_arabia_magna_adummatu") end, 3);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{446.539917, 162.096069, cam_start_h, cam_start_r},
				{446.539917, 162.096069, cam_start_h, 0.15}
			) 
		end, 
		44.5
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3, 
				{446.539917, 162.096069, cam_start_h, 0.15},
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}
			) 
		end, 
		46.5
	);	
	
end;


-------------------------------------------------------
--	Construct and then start the cutscene
-------------------------------------------------------
var3 = 9;
function cutscene_intro_play()
	cutscene_intro_construct();
	
	output("var1 is " .. tostring(var1));
	output("var2 is " .. tostring(var2));
	output("var3 is finally " .. tostring(var3));
	
	cutscene_intro:start();
end;


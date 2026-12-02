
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
		102,													-- length of cutscene in seconds
		function() start_faction() end						-- end callback
	);
	
	--cutscene_intro:set_debug();
	cutscene_intro:set_skip_camera(cam_start_x, cam_start_y, cam_start_h, cam_start_r);
	
	cutscene_intro:action(function() show_advice("9000_TWRII_Pel_Faction_Intro_Generic_Thread_1") end, 0);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
			4, 
				{202.547211, 212.65451, 1, cam_start_r}, 
				{202.547211, 212.65451, 0.521499, cam_start_r}
			) 
		end, 
		0
	);

	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				6, 
				{202.547211, 212.65451, 0.521499, cam_start_r},
				{202.547211, 212.65451, 1.079344, 2.5}
			) 
		end, 
		4
	);

	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 10);
	cutscene_intro:action(function() show_advice("9001_TWRII_Pel_Faction_Intro_Generic_Thread_2") end, 10.5);
	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 21);
	cutscene_intro:action(function() show_advice("9002_TWRII_Pel_Faction_Intro_Generic_Thread_3") end, 21.5);	
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				25, 
				{202.547211, 212.65451, 1.079344, 2.5},
				{194.596451, 223.697968, 1.079344, 1.935989},
				{190.383362, 243.18837, 1.079344, 1.813989},
				{213.474457, 240.829788, 1.079344, 2.288858},
				{222.56221, 222.835419, 1.079344, 2.579862},
				{233.327118, 212.798355, 1.079344, 2.353863},
				{241.513657, 201.776169, 1.079344, 0.991828},
				{274.469116, 180.609055, 1.079344, -2.53418},
				{265.490295, 160.20256, 1.079344, -1.536172},
				{214.579742, 199.532425, 1.079344, -1.14332},
				{198.536377, 201.848114, 1.079344, -1.350322}
			) 
		end, 
		10
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("pel_athenai", "pel_lakedaimon_sparta") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("pel_athenai", "pel_lakedaimon_pylos") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("pel_athenai", "pel_lakedaimon_messenia") end, 3);
	
	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 35);
	cutscene_intro:action(function() show_advice("9003_TWRII_Pel_Faction_Intro_Generic_Thread_4") end, 35.5);

	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				5, 
				{198.536377, 201.848114, 1.079344, -1.350322},
				{158.561066, 161.438797, 1.079344, -1.949993}		
			) 
		end, 
		35
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				7,
				{158.561066, 161.438797, 1.079344, -1.949993},
				{168.455109, 208.409134, 1.079344, 0.431002},
				{182.493042, 234.267303, 1.079344, 0.520999}
				
			) 
		end, 
		40
	);
	
	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 46.5);
	cutscene_intro:action(function() show_advice("9004_TWRII_Pel_Faction_Intro_Generic_Thread_5") end, 47);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				6, 
				{182.493042, 234.267303, 1.079344, 0.520999},
				{191.691498, 223.045303, 0.521499, -2.418995}
			) 
		end, 
		47
	);
	
	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 52.5);
	cutscene_intro:action(function() show_advice("9005_TWRII_Pel_Faction_Intro_Generic_Thread_6") end, 53);
	
		cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				6, 
				{191.691498, 223.045303, 0.521499, -2.418995},
				{331.562439, 280.9664, 1.079344, -2.392999}
			) 
		end, 
		53
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3, 
				{331.562439, 280.9664, 1.079344, -2.392999},
				{331.562439, 280.9664, 1.079344, -1.974962}
			) 
		end, 
		59
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				5,
				{331.562439, 280.9664, 1.079344, -1.974962}, 
				{202.547211, 212.65451, cam_start_h, cam_start_r}
			) 
		end, 
		62
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("pel_athenai", "pel_mysia_pergamon") end, 3);
	
	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 66.5);
	cutscene_intro:action(function() show_advice("9006_TWRII_Pel_Faction_Intro_Athenai_Thread_1") end, 67);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
			3, 
				{202.547211, 212.65451, cam_start_h, cam_start_r}, 
				{202.547211, 212.65451, cam_start_h, 0.35}
			) 
		end, 
		67
	);

	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
			3, 
				{202.547211, 212.65451, cam_start_h, 0.35}, 
				{168.455109, 208.409149, cam_start_h, cam_start_r}
			) 
		end, 
		70
	);

	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 72.5);
	cutscene_intro:action(function() show_advice("9007_TWRII_Pel_Faction_Intro_Athenai_Thread_2") end, 73);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
			6.5, 
				{168.455109, 208.409149, cam_start_h, cam_start_r}, 
				{130.352173, 235.811081, cam_start_h, cam_start_r},
				{55.483231, 303.737, cam_start_h, cam_start_r}
			) 
		end, 
		73
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
			2.5, 
				{55.483231, 303.737, cam_start_h, cam_start_r}, 
				{66.178795, 285.983673, cam_start_h, cam_start_r}
			) 
		end, 
		79.5
	);
	
	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 81.5);
	cutscene_intro:action(function() show_advice("9008_TWRII_Pel_Faction_Intro_Athenai_Thread_3") end, 82);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
			5, 
				{66.178795, 285.983673, cam_start_h, cam_start_r}, 
				{191.183182, 345.804779, cam_start_h, cam_start_r}
			) 
		end, 
		82
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
			2, 
				{191.183182, 345.804779, cam_start_h, cam_start_r}, 
				{191.183182, 345.804779, cam_start_h, 0.35}
			) 
		end, 
		87
	);
	
	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 88.5);
	cutscene_intro:action(function() show_advice("9009_TWRII_Pel_Faction_Intro_Athenai_Thread_4") end, 89);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
			5, 
				{191.183182, 345.804779, cam_start_h, 0.35}, 
				{156.422577, 263.984924, cam_start_h, cam_start_r}
			) 
		end, 
		89
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
			2, 
				{156.422577, 263.984924, cam_start_h, cam_start_r}, 
				{156.422577, 263.984924, cam_start_h, 0.35}
			) 
		end, 
		94
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
			3,  
				{156.422577, 263.984924, cam_start_h, 0.35},
				{ 202.547211, 212.65451, cam_start_h, cam_start_r}
			) 
		end, 
		96
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("pel_athenai", "pel_epeiros_korkyra") end, 3);
	
end;



-------------------------------------------------------
--	Construct and then start the cutscene
-------------------------------------------------------

function cutscene_intro_play()
	cutscene_intro_construct();
	cutscene_intro:start();
end;


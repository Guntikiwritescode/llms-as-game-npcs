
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
		109,													-- length of cutscene in seconds
		function() start_faction() end						-- end callback
	);

		--cutscene_intro:set_debug();
	cutscene_intro:set_skip_camera(cam_start_x, cam_start_y, cam_start_h, cam_start_r);
	
	cutscene_intro:action(function() show_advice("9000_TWRII_Pel_Faction_Intro_Generic_Thread_1") end, 0);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
			4, 
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}, 
				{cam_start_x, cam_start_y, 0.521499, cam_start_r}
			) 
		end, 
		0
	);

	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				6, 
				{cam_start_x, cam_start_y, 0.521499, cam_start_r},
				{cam_start_x, cam_start_y, 1.079344, 2.5}
			) 
		end, 
		4
	);

	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 9.5);
	cutscene_intro:action(function() show_advice("9001_TWRII_Pel_Faction_Intro_Generic_Thread_2") end, 10);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				8, 
				{cam_start_x, cam_start_y, 1.079344, 2.5},
				{169.201492, 213.150543, 1.079344, 3.124186},
				{197.819305, 215.130005, 1.079344, 2.095979}
			) 
		end, 
		10
	);
	
	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 21);
	cutscene_intro:action(function() show_advice("9002_TWRII_Pel_Faction_Intro_Generic_Thread_3") end, 21.5);	
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				17, 
				{197.819305, 215.130005, 1.079344, 2.095979},
				{233.327118, 212.798355, 1.079344, 2.353863},
				{241.513657, 201.776169, 1.079344, 0.991828},
				{274.469116, 180.609055, 1.079344, -2.53418},
				{265.490295, 160.20256, 1.079344, -1.536172},
				{214.579742, 199.532425, 1.079344, -1.14332},
				{198.536377, 201.848114, 1.079344, -1.350322}
			) 
		end, 
		18
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("pel_boiotia", "pel_attike_naxos") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("pel_boiotia", "pel_attike_paros") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("pel_boiotia", "pel_euboia_karystos") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("pel_boiotia", "pel_euboia_oreos") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("pel_boiotia", "pel_euboia_andros") end, 3);
	cutscene_intro:action(function() cm:make_sea_region_visible_in_shroud("pel_boiotia", "pel_sea_kritiko_pelgao") end, 0);
	cutscene_intro:action(function() cm:make_sea_region_visible_in_shroud("pel_boiotia", "pel_sea_ikario-pelagos") end, 0);
	cutscene_intro:action(function() cm:make_sea_region_visible_in_shroud("pel_boiotia", "pel_sea_arkipelago") end, 0);
	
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
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}
			) 
		end, 
		62
	);
	
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("pel_boiotia", "pel_mysia_pergamon") end, 3);
	
	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 66.5);
	cutscene_intro:action(function() show_advice("9015_TWRII_Pel_Faction_Intro_Boiotia_Thread_1") end, 67);

	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				4, 
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r},
				{cam_start_x, cam_start_y, cam_start_h, 0.35}
			) 
		end, 
		67
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3, 
				{cam_start_x, cam_start_y, cam_start_h, 0.35},
				{202.547211, 212.654495, cam_start_h, cam_start_r}
			) 
		end, 
		71
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				5, 
				{202.547211, 212.654495, cam_start_h, cam_start_r},
				{202.547211, 212.654495, 1.079344, 0.35}
				
			) 
		end, 
		74
	);
	
	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 78.5);
	cutscene_intro:action(function() show_advice("9016_TWRII_Pel_Faction_Intro_Boiotia_Thread_2") end, 79);		

	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				4, 
				{202.547211, 212.654495, 1.079344, 0.35},
				{156.422577, 263.984863, cam_start_h, cam_start_r}
			) 
		end, 
		79
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{156.422577, 263.984863, cam_start_h, cam_start_r},
				{156.422577, 263.984863, cam_start_h, 0.35}
				
			) 
		end, 
		83
	);
	
	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 84.5);
	cutscene_intro:action(function() show_advice("9017_TWRII_Pel_Faction_Intro_Boiotia_Thread_3") end, 85);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3, 
				{156.422577, 263.984863, cam_start_h, 0.35},
				{179.150665, 268.616211, cam_start_h, cam_start_r}
				
			) 
		end, 
		85
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				3, 
				{179.150665, 268.616211, cam_start_h, cam_start_r},
				{179.150665, 268.616211, cam_start_h, 0.35}	
			) 
		end, 
		88
	);
	
	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 90.5);
    cutscene_intro:action(function() show_advice("9018_TWRII_Pel_Faction_Intro_Boiotia_Thread_4") end, 91);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				10, 
				{179.150665, 268.616211, cam_start_h, 0.35},
				{165.112747, 296.018188, cam_start_h, cam_start_r},
				{151.743286, 309.912109, cam_start_h, cam_start_r},
				{146.897232, 290.539093, cam_start_h, cam_start_r}
			) 
		end, 
		91
	);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				2, 
				{146.897232, 290.539093, cam_start_h, cam_start_r},
				{146.897232, 290.539093, cam_start_h, 0.35}
			) 
		end, 
		101
	);
	
	cutscene_intro:action(function() cutscene_intro:wait_for_advisor() end, 102.5);
	cutscene_intro:action(function() show_advice("9019_TWRII_Pel_Faction_Intro_Boiotia_Thread_5") end, 103);
	
	cutscene_intro:action(
		function() 
			cm:scroll_camera_with_direction(
				6, 
				{146.897232, 290.539093, cam_start_h, 0.35},
				{149.737885, 243.143997, cam_start_h, cam_start_r},
				{cam_start_x, cam_start_y, cam_start_h, cam_start_r}
			) 
		end, 
		103
	);
	
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("pel_boiotia", "pel_thessaly_larisa") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("pel_boiotia", "pel_thessaly_pharsalos") end, 3);
	cutscene_intro:action(function() cm:make_region_visible_in_shroud("pel_boiotia", "pel_thessaly_pherae") end, 3);

end;


-------------------------------------------------------
--	Construct and then start the cutscene
-------------------------------------------------------

function cutscene_intro_play()
	cutscene_intro_construct();
	cutscene_intro:start();
end;

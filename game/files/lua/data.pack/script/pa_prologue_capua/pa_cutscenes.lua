


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CUTSCENES SCRIPT
--
--	Declare intro and other cutscenes
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

POS_Cam_First_Frame = v(-846.7, 252.7, -278.2);
POS_Targ_First_Frame = v(-784.5, 247.5, -275.7);
FOV_First_Frame = 35;

POS_Cam_Intro_Start = v(-736.6, 281.9, 191.1);
POS_Targ_Intro_Start = v(-680.1, 256.5, 183.5);


Cutscene_Intro_Duration = 37000;

Cutscene_Intro = cutscene:new(
	"Cutscene_Intro", 							-- unique string name for cutscene
	UC_Rom_01_All, 								-- unitcontroller over player's army
	Cutscene_Intro_Duration, 					-- duration of cutscene in ms
	function() Start_Battle() end 				-- what to call when cutscene is finished
);


Cutscene_Intro:set_skippable(true, function() Cutscene_Intro_Skipped() end);
-- Cutscene_Intro:set_post_cutscene_fade_time(0.5);
-- Cutscene_Intro:set_debug(true);

function Play_Cutscene_Intro()

	--Cutscene_Intro:action(function() cam:fade(false, 1) end, 0);
	
	Cutscene_Intro:action(function() Teleport_Rom_Army_Intro_Start() end, 0);
	
	--Cutscene_Intro:action(function() cam:move_to(POS_Cam_First_Frame, POS_Targ_First_Frame, 0, true, FOV_First_Frame) end, 0);
	Cutscene_Intro:action(function() cam:move_to(POS_Cam_First_Frame, POS_Targ_First_Frame, 5, true, FOV_First_Frame - 1) end, 0);
	
	-- Capua, Italy
	Cutscene_Intro:action(function() subtitles:set_text("Rom.Pro.Capua.SI.Intro_01") end, 500);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 4500);
	
	-- The beaten army of Consul Laenas lies under siege in Capua.
	
	Cutscene_Intro:action(function() cam:move_to(v(64.5, 222.1, -460.3), v(2.4, 220.2, -462.0), 0, true, 32) end, 4000);
	Cutscene_Intro:action(function() cam:move_to(v(64.5, 222.1, -460.3), v(2.4, 220.2, -462.0), 5, true, 33) end, 4000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-206.7, 232.8, -516.5), v(-154.8, 227.7, -482.2), 0, true, 30) end, 7000);
	Cutscene_Intro:action(function() cam:move_to(v(-206.7, 232.8, -516.5), v(-154.8, 230.1, -482.2), 6, true, 30) end, 7000);

	Cutscene_Intro:action(function() subtitles:set_text("Rom.Pro.Capua.SI.Intro_02") end, 4500);
	Cutscene_Intro:action(function() play_sound(POS_Play_Sound, SFX_Rom_Pro_Capua_SI_Intro_02) end, 4500);
	
	Cutscene_Intro:action(function() Move_Rom_Army_Intro_Start() end, 9000);
	
	
	-- I, Gaius Fulvius Silanus, have hurried south with my meagre command to aid the consul.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.Pro.Capua.SI.Intro_03") end, 11500);
	Cutscene_Intro:action(function() play_sound(POS_Play_Sound, SFX_Rom_Pro_Capua_SI_Intro_03) end, 11500);
		
	Cutscene_Intro:action(
		function()
			local pos_x = SUnit_Rom_01.unit:position_of_officer():get_x();
			local pos_y = SUnit_Rom_01.unit:position_of_officer():get_y();
			local pos_z = SUnit_Rom_01.unit:position_of_officer():get_z();
			
			local y_offset = 1.4;	-- height of Silanus from his feet
			
			local x_cam_offset = 2.4;	-- offset from camera to Silanus
			local y_cam_offset = -0.1;
			local z_cam_offset = -0.8;
			
			local x_cam_dest_offset = 5.1;	-- offset from camera source to camera destination
			local y_cam_dest_offset = 0;
			local z_cam_dest_offset = -0.5;
			
			local cam_source_pos = v(pos_x + x_cam_offset, pos_y + y_offset + y_cam_offset, pos_z + z_cam_offset);
			local cam_source_targ = v(pos_x, pos_y + y_offset, pos_z);
			
			local cam_dest_pos = v(pos_x + x_cam_offset + x_cam_dest_offset, pos_y + y_offset + y_cam_offset + y_cam_dest_offset, pos_z + z_cam_offset + z_cam_dest_offset);
			local cam_dest_targ = v(pos_x + x_cam_dest_offset, pos_y + y_offset + y_cam_dest_offset, pos_z + z_cam_dest_offset);
			
			bm:out("cam_source_pos is " .. v_to_s(cam_source_pos));
			bm:out("cam_source_targ is " .. v_to_s(cam_source_targ));
			bm:out("cam_dest_pos is " .. v_to_s(cam_dest_pos));
			bm:out("cam_dest_targ is " .. v_to_s(cam_dest_targ));
			
			cam:move_to(cam_source_pos, cam_source_targ, 0, true, 30);
			cam:move_to(cam_dest_pos, cam_dest_targ, 5, true, 30);
		end,
		11500
	);

	Cutscene_Intro:action(
		function() 
			local pos_x = SUnit_Rom_01.unit:position_of_officer():get_x();
			local pos_y = SUnit_Rom_01.unit:position_of_officer():get_y();
			local pos_z = SUnit_Rom_01.unit:position_of_officer():get_z();
			
			local y_offset = 1.2;	-- height of Silanus from his feet
			
			local x_cam_offset = 2.4;	-- offset from camera to Silanus
			local y_cam_offset = 0.0;
			local z_cam_offset = -0.8;
			
			local cam_source_pos = v(pos_x + x_cam_offset, pos_y + y_offset + y_cam_offset, pos_z + z_cam_offset);
			local cam_source_targ = v(pos_x, pos_y + y_offset, pos_z);
			
			bm:out("cam_source_pos is " .. v_to_s(cam_source_pos));
			bm:out("cam_source_targ is " .. v_to_s(cam_source_targ));
		
			cam:move_to(v(-708.8, 258.2, 172.6), v(-710.3, 258.0, 174.7), 0, true, 30);
			cam:move_to(v(-708.8, 258.2, 172.6), v(-709.6, 258.0, 175), 5, true, 30);
		end, 
		14500
	);
	
	-- Further reinforcements are expected from Rome.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.Pro.Capua.SI.Intro_04") end, 18000);
	Cutscene_Intro:action(function() play_sound(POS_Play_Sound, SFX_Rom_Pro_Capua_SI_Intro_04) end, 18000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-714.3, 256.8, 186.5), v(-702.0, 252.8, 247.6), 0, true, 25) end, 19000);
	
	-- The city has been sighted. It is surrounded by the Samnites, a people native to the mountains of central Italy.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.Pro.Capua.SI.Intro_05") end, 22500);
	Cutscene_Intro:action(function() play_sound(POS_Play_Sound, SFX_Rom_Pro_Capua_SI_Intro_05) end, 22500);
	Cutscene_Intro:action(function() cam:move_to(v(-730.7, 260.1, 229.7), v(-698.5, 249.7, 177.2), 0, true, 45) end, 22500);
	Cutscene_Intro:action(function() cam:move_to(v(-730.7, 277.3, 229.7), v(-698.5, 266.9, 177.2), 3, false, 45) end, 23000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-740.0, 256.6, -460.9), v(-682.9, 244.3, -439.1), 0, true, 45) end, 26500);
	Cutscene_Intro:action(function() cam:move_to(v(-740.0, 256.6, -460.9), v(-681.9, 246.7, -440.4), 3, true, 44) end, 26500);
	
	Cutscene_Intro:action(function() cam:move_to(v(327.1, 263, -93.5), v(275.6, 251.8, -127.0), 0, true, 45) end, 29500);
	Cutscene_Intro:action(function() cam:move_to(v(327.1, 250.1, -93.5), v(275.6, 238.9, -127.0), 4, false, 45) end, 29500);
	
	-- The Samnites are sworn enemies of Rome.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.Pro.Capua.SI.Intro_06") end, 33000);
	Cutscene_Intro:action(function() play_sound(POS_Play_Sound, SFX_Rom_Pro_Capua_SI_Intro_06) end, 33000);
	Cutscene_Intro:action(function() cam:move_to(v(239.8, 230.9, -149.8), v(297.4, 229, -125.6), 0, false, 45) end, 34500);
	
	Cutscene_Intro:action(function() cam:fade(true, 0.5) end, Cutscene_Intro_Duration - 500);
	
	Cutscene_Intro:start();
end;

function Cutscene_Intro_Skipped()
	stop_sound(SFX_Rom_Pro_Capua_SI_Intro_02);
	stop_sound(SFX_Rom_Pro_Capua_SI_Intro_03);
	stop_sound(SFX_Rom_Pro_Capua_SI_Intro_04);
	stop_sound(SFX_Rom_Pro_Capua_SI_Intro_05);
	stop_sound(SFX_Rom_Pro_Capua_SI_Intro_06);
	Teleport_Rom_Army_Intro_End();
end;








Cutscene_Bridge_Intel = cutscene:new(
	"Cutscene_Bridge_Intel", 					-- unique string name for cutscene
	UC_Rom_01_All, 								-- unitcontroller over player's army
	6000, 										-- duration of cutscene in ms
	function() Bridge_Intel_Delivered() end		-- what to call when cutscene is finished
);

Cutscene_Bridge_Intel:set_restore_cam_time(1);
Cutscene_Bridge_Intel:set_close_advisor_on_end(false);
Cutscene_Bridge_Intel:set_should_release_players_army(false);
--Cutscene_Bridge_Intel:set_debug();

function Play_Cutscene_Bridge_Intel()
	bm:remove_ping_icon(POS_Marker_Bridge:get_x(), POS_Marker_Bridge:get_y(), POS_Marker_Bridge:get_z());
	Camera_Objective_Completed();
	
	Add_Shift_Camera_Movement_Infotext();
	
	Cutscene_Bridge_Intel:action(function() cam:move_to(v(-405.7, 230.3, -69.9), v(-361.9, 223, -118.3), 2, false, 50) end, 0);
	Cutscene_Bridge_Intel:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.001", 6000) end, 500);
	
	Cutscene_Bridge_Intel:start();
end;









Cutscene_Capua_Intel = cutscene:new(
	"Cutscene_Capua_Intel", 					-- unique string name for cutscene
	UC_Rom_01_All, 								-- unitcontroller over player's army
	10000, 										-- duration of cutscene in ms
	function() Capua_Intel_Delivered() end		-- what to call when cutscene is finished
);

Cutscene_Capua_Intel:set_restore_cam_time(1);
Cutscene_Capua_Intel:set_close_advisor_on_end(false);
Cutscene_Capua_Intel:set_should_release_players_army(false);
--Cutscene_Capua_Intel:set_debug();

function Play_Cutscene_Capua_Intel()
	bm:remove_ping_icon(POS_Marker_Capua:get_x(), POS_Marker_Capua:get_y(), POS_Marker_Capua:get_z());
	Camera_Objective_Completed();
	
	Add_Shift_Camera_Movement_Infotext();
	
	bm:callback(function() Move_Laenas_Cutscene_Capua_Intel_Position() end, 2100);

	Cutscene_Capua_Intel:action(function() cam:move_to(v(-99.4, 221.2, -444.7), v(-49.3, 214.8, -412.5), 2.5, true, 0) end, 0);
	Cutscene_Capua_Intel:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.002", 8000) end, 500);
	
	Cutscene_Capua_Intel:action(function() Teleport_Laenas_Cutscene_Capua_Intel_Position() end, 2000);
	
	Cutscene_Capua_Intel:action(function() Move_Laenas_Cutscene_Capua_Intel_Position() end, 3000);
	
	Cutscene_Capua_Intel:action(function() cam:move_to(v(-54, 218.7, -473.7), v(-28.8, 210.7, -535.1), 0, true, 45) end, 3500);
	Cutscene_Capua_Intel:action(function() cam:move_to(v(-62.1, 218.7, -454.0), v(-36.8, 210.7, -515.4), 7, true, 45) end, 3500);
	
	Cutscene_Capua_Intel:action(function() cam:move_to(v(-85, 233.7, -512.0), v(-38.0, 213.6, -469.0), 0, true, 0) end, 8000);
	
	Cutscene_Capua_Intel:start();
end;






Cutscene_Army_Intel = cutscene:new(
	"Cutscene_Army_Intel", 					-- unique string name for cutscene
	UC_Rom_01_All, 								-- unitcontroller over player's army
	10000, 										-- duration of cutscene in ms
	function() Army_Intel_Delivered() end		-- what to call when cutscene is finished
);

Cutscene_Army_Intel:set_restore_cam_time(2);
Cutscene_Army_Intel:set_close_advisor_on_end(false);
Cutscene_Army_Intel:set_should_release_players_army(false);
--Cutscene_Army_Intel:set_debug();

function Play_Cutscene_Army_Intel()
	bm:remove_ping_icon(POS_Marker_Army:get_x(), POS_Marker_Army:get_y(), POS_Marker_Army:get_z());
	Camera_Objective_Completed();
	
	Add_Shift_Camera_Movement_Infotext();

	Cutscene_Army_Intel:action(function() cam:move_to(v(317.2, 240.8, -138.2), v(370.4, 238.9, -105.9), 3, false, 45) end, 0);
	
	-- advisor//infotext
	Cutscene_Army_Intel:action(
		function()
			bm:queue_advisor(
				"Rom.Pro.Capua.SI.004", 
				10000, 
				false,
				function()
					add_infotext(2, "Rom.Pro.Capua.Info.005", "Rom.Pro.Capua.Info.006", "Rom.Pro.Capua.Info.007");
				end
			)
		end, 
		500
	);
	
	Cutscene_Army_Intel:action(function() cam:move_to(v(315.0, 225.5, -295.5), v(321.1, 220.3, -233.7), 0, true, 40) end, 5000);
	Cutscene_Army_Intel:action(function() cam:move_to(v(318.6, 225.5, -298.1), v(324.7, 220.3, -236.3), 8, true, 40) end, 5000);
		
	Cutscene_Army_Intel:action(function() cam:move_to(v(345.6, 255, -98.1), v(292.4, 240.4, -127.2), 0, true, 50) end, 8500);
	
	Cutscene_Army_Intel:start();
end;






Cutscene_Siege_Intel = cutscene:new(
	"Cutscene_Siege_Intel", 					-- unique string name for cutscene
	UC_Rom_01_All, 								-- unitcontroller over player's army
	8000, 										-- duration of cutscene in ms
	function() Siege_Intel_Delivered() end		-- what to call when cutscene is finished
);

Cutscene_Siege_Intel:set_restore_cam_time(1);
Cutscene_Siege_Intel:set_close_advisor_on_end(false);
Cutscene_Siege_Intel:set_should_release_players_army(false);
-- Cutscene_Siege_Intel:set_debug();

function Play_Cutscene_Siege_Intel()
	bm:remove_ping_icon(POS_Marker_Siege:get_x(), POS_Marker_Siege:get_y(), POS_Marker_Siege:get_z());
	Camera_Objective_Completed();
	
	Add_Shift_Camera_Movement_Infotext();

	Cutscene_Siege_Intel:action(function() cam:move_to(v(69, 233.6, -12.9), v(55.3, 237.1, 73.6), 2, true, 50) end, 0);
	Cutscene_Siege_Intel:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.003", 12000) end, 500);
	Cutscene_Siege_Intel:action(function() cam:move_to(v(89.7, 241.8, 82.9), v(54.4, 232.4, 3.3), 0, true, 30) end, 3500);
	Cutscene_Siege_Intel:action(function() cam:move_to(v(89.7, 241.8, 82.9), v(54.0, 234.3, 3.3), 4, true, 30) end, 3500);
	
	Cutscene_Siege_Intel:action(function() cam:move_to(v(36.1, 236.2, 22.0), v(97.4, 226.4, 30.2), 0, true, 0) end, 7000);
	
	Cutscene_Siege_Intel:start();
end;







Cutscene_Village_Attack = cutscene:new(
	"Cutscene_Village_Attack", 					-- unique string name for cutscene
	UC_Rom_01_All, 								-- unitcontroller over player's army
	16000, 										-- duration of cutscene in ms
	function() Start_Village_Attack() end		-- what to call when cutscene is finished
);

Cutscene_Village_Attack:set_skip_camera(POS_Cam_Intro_Start, POS_Targ_Intro_Start);
Cutscene_Village_Attack:set_close_advisor_on_end(false);
-- Cutscene_Village_Attack:set_debug();

function Play_Cutscene_Village_Attack()
	Show_Village_Combatants();
	
	-- set bluff Samnite slingers to not fire-at-will in case they start causing casualties already
	SUnit_Sam_V_01.uc:fire_at_will(false);
	SUnit_Sam_V_05.uc:fire_at_will(false);
	
	SUnit_Allied_01.PM_Advance:start();
	SUnit_Allied_02.PM_Advance:start();
	SUnit_Allied_03.PM_Advance:start();
	
	SUnit_Sam_V_02.PM_Advance:start();
	SUnit_Sam_V_03.PM_Advance:start();
	SUnit_Sam_V_04.PM_Advance:start();
	
	-- remove previous subtitles
	clear_infotext();
	
	-- Tribune Silanus, the men are reporting sounds of a skirmish ahead of our position!
	Cutscene_Village_Attack:action(function() bm:queue_advisor("Rom.Pro.Capua.AD.002", 8000); end, 500);
	Cutscene_Village_Attack:action(function() cam:move_to(v(-406.8, 236.5, -44.6), v(-388.3, 232.0, 14.6), 3, false, 45) end, 0);
	
	Cutscene_Village_Attack:action(function() cam:move_to(v(-437.3, 241, 78.5), v(-383.9, 234.3, 109.9), 0, false, 40) end, 4000);
	Cutscene_Village_Attack:action(function() cam:move_to(v(-437.3, 241, 78.5), v(-384.6, 236.8, 111.5), 5, true, 39) end, 4000);
	
	--Cutscene_Village_Attack:action(function() cam:move_to(v(-359.1, 223.3, 48.1), v(-315.9, 222.0, 92.8), 0, false, 45) end, 8000);
	--Cutscene_Village_Attack:action(function() cam:move_to(v(-359.1, 223.3, 48.1), v(-315.4, 223.9, 92.8), 5, true, 43) end, 8000);
	
	-- Some Romans in this village have been confronted by Samnites. They are outnumbered but our troops can tip the balance. Move out!
	Cutscene_Village_Attack:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.005", 10000); end, 8000);
	
	--Cutscene_Village_Attack:action(function() cam:move_to(v(-429.4, 275.9, 63.2), v(-382.2, 252.9, 96.6), 0, false, 0) end, 14000);
	--Cutscene_Village_Attack:action(function() cam:move_to(POS_Cam_Intro_Start, POS_Targ_Intro_Start, 4, false, 0) end, 15000);
	
	Cutscene_Village_Attack:action(function() cam:move_to(v(-179.5, 254.2, 237.8), v(-227.1, 245.1, 199.0), 0, false, 35) end, 8000);
	Cutscene_Village_Attack:action(function() cam:move_to(v(-179.5, 254.2, 237.8), v(-227.9, 245.9, 199.8), 4, true, 33) end, 8000);
	
	Cutscene_Village_Attack:action(function() cam:move_to(v(-189.5, 266.5, 292.4), v(-226.8, 250.2, 245.1), 0, true, 50) end, 11000);
	Cutscene_Village_Attack:action(function() cam:move_to(POS_Cam_Intro_Start, POS_Targ_Intro_Start, 4, false, 0) end, 12000);
	
	Cutscene_Village_Attack:start();
end;






Cutscene_Village_Victory_Duration = 25500;

Cutscene_Village_Victory = cutscene:new(
	"Cutscene_Village_Victory", 						-- unique string name for cutscene
	UC_Rom_01_All, 										-- unitcontroller over player's army
	Cutscene_Village_Victory_Duration, 					-- duration of cutscene in ms
	function() Play_Siege_Attack_Intro_Cutscene() end	-- what to call when cutscene is finished
);

Cutscene_Village_Victory:set_skip_camera(POS_Cam_Intro_Start, POS_Targ_Intro_Start);
Cutscene_Village_Victory:set_post_cutscene_fade_time(0.5);
Cutscene_Village_Victory:set_close_advisor_on_end(false);
--Cutscene_Village_Victory:set_debug();

function Play_Cutscene_Village_Victory()
	objectives:InterfaceFunction("remove_objective", "Rom.Pro.Capua.Objective_04");
	objectives:InterfaceFunction("remove_objective", "Rom.Pro.Capua.Objective_05");

	Cutscene_Village_Victory:action(function() cam:fade(false, 0.5) end, 0);
	Cutscene_Village_Victory:action(function() cam:move_to(v(-329.5, 237.8, 378.4), v(-318.4, 229.1, 317.8), 0, false, 30) end, 0);
	Cutscene_Village_Victory:action(function() cam:move_to(v(-327.7, 237.8, 368.6), v(-316.7, 229.1, 308.1), 5, true, 30) end, 0);
	
	Cutscene_Village_Victory:action(function() bm:queue_advisor("Rom.Pro.Capua.AD.006", 6000); end, 1000);
	
	Cutscene_Village_Victory:action(function() cam:move_to(v(-317.9, 237.8, 323.7), v(-319, 226, 384.7), 0, false, 30) end, 3000);
	Cutscene_Village_Victory:action(function() cam:move_to(v(-317.8, 237.8, 315), v(-318.8, 226, 376), 6, true, 30) end, 3000);
	
	Cutscene_Village_Victory:action(function() bm:queue_advisor("Rom.Pro.Capua.AD.007", 7000); end, 6500);
	Cutscene_Village_Victory:action(function() cam:move_to(v(-300.2, 231.5, 254.2), v(-318.8, 223.7, 195.2), 0, false, 30) end, 6500);
	Cutscene_Village_Victory:action(function() cam:move_to(v(-300.2, 231.5, 254.2), v(-318.8, 223.7, 195.2), 5, true, 25) end, 6500);
	
	Cutscene_Village_Victory:action(function() cam:move_to(v(-327.2, 289.5, 199.6), v(-286.1, 278.6, 154.4), 3, false, 35) end, 10500);
	
	Cutscene_Village_Victory:action(function() Start_Samnite_Advance_To_River() end, 11000);
	
	Cutscene_Village_Victory:action(function() cam:fade(true, 0.5) end, 14000);
	Cutscene_Village_Victory:action(function() bm:queue_advisor("Rom.Pro.Capua.AD.008", 4000); end, 14500);
	Cutscene_Village_Victory:action(function() cam:move_to(v(157.3, 240.7, -52.5), v(195.5, 230.6, -100.6), 0, false, 35) end, 14500);
	Cutscene_Village_Victory:action(function() cam:move_to(v(157.3, 240.7, -52.5), v(187.6, 230.6, -105.9), 4, true, 35) end, 14500);
	Cutscene_Village_Victory:action(function() cam:fade(false, 0.5) end, 14500);
	
	Cutscene_Village_Victory:action(function() cam:move_to(v(-16.9, 217.7, -424.9), v(-73.3, 208.7, -449.6), 0, false, 30) end, 18500);
	Cutscene_Village_Victory:action(function() cam:move_to(v(-16.9, 217.7, -424.9), v(-73.3, 214, -449.6), 4, true, 30) end, 18500);
	Cutscene_Village_Victory:action(function() subtitles:set_text("Rom.Pro.Capua.Leanas_01") end, 18500);
	
	Cutscene_Village_Victory:action(function() SUnit_Rom_T_02.uc:start_celebrating(); SUnit_Rom_T_03.uc:start_celebrating(); SUnit_Rom_T_04.uc:start_celebrating() end, 19500);
	
	Cutscene_Village_Victory:action(function() cam:move_to(v(-34.1, 218.8, -438.9), v(14.7, 212.3, -400.9), 0, false, 30) end, 21500);
	Cutscene_Village_Victory:action(function() cam:move_to(v(-34.1, 218.8, -438.9), v(14.7, 215.9, -400.9), 4, true, 28) end, 21500);
	
	Cutscene_Village_Victory:action(function() cam:fade(true, 0.5) end, Cutscene_Village_Victory_Duration - 500);
	
	Cutscene_Village_Victory:start();
end;





POS_Cam_Siege_Attack_Start = v(-404.3, 269.6, 283);
POS_Targ_Siege_Attack_Start = v(-378.7, 254.1, 274.9);

Cutscene_Siege_Attack_Intro_Duration = 21500;

Cutscene_Siege_Attack_Intro = cutscene:new(
	"Cutscene_Siege_Attack_Intro", 						-- unique string name for cutscene
	UC_Rom_01_All, 										-- unitcontroller over player's army
	Cutscene_Siege_Attack_Intro_Duration, 				-- duration of cutscene in ms
	function() Start_Siege_Position_Attack() end		-- what to call when cutscene is finished
);

Cutscene_Siege_Attack_Intro:set_skip_camera(POS_Cam_Siege_Attack_Start, POS_Targ_Siege_Attack_Start);
Cutscene_Siege_Attack_Intro:set_close_advisor_on_end(false);
-- Cutscene_Siege_Attack_Intro:set_debug();

function Play_Siege_Attack_Intro_Cutscene()
	Remove_Village_Samnites();

	Start_Samnite_Advance_To_River();

	Cutscene_Siege_Attack_Intro:action(function() Teleport_Rom_Siege_Attack_Start() end, 0);
	Cutscene_Siege_Attack_Intro:action(function() cam:move_to(v(-300.6, 232.9, 271.4), v(-331, 230.8, 265.7), 0, false, 45) end, 0);
	Cutscene_Siege_Attack_Intro:action(function() cam:move_to(v(-300.6, 232.9, 271.4), v(-331, 230.8, 265.7), 5, true, 42) end, 0);
	
	Cutscene_Siege_Attack_Intro:action(function() cam:fade(false, 0.5) end, 1000);
	
	Cutscene_Siege_Attack_Intro:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.100", 10000); end, 1000);
	
	Cutscene_Siege_Attack_Intro:action(function() cam:move_to(v(-362.1, 246, 308.4), v(-343.4, 237.4, 285.2), 0, false, 35) end, 4500);
	Cutscene_Siege_Attack_Intro:action(function() cam:move_to(v(-254.3, 317.6, 191.2), v(-233.6, 309.5, 169.6), 4, false, 35) end, 5500);
	
	Cutscene_Siege_Attack_Intro:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.101", 9500); end, 11500);
	Cutscene_Siege_Attack_Intro:action(function() cam:move_to(v(58.4, 235.6, -79.7), v(61.9, 233.4, -49), 4, false, 35) end, 11500);
	
	Cutscene_Siege_Attack_Intro:action(function() cam:move_to(v(-3.6, 279.6, 83.8), v(16.8, 263.2, 67.2), 0, false, 0) end, 17500);
	Cutscene_Siege_Attack_Intro:action(function() cam:move_to(POS_Cam_Siege_Attack_Start, POS_Targ_Siege_Attack_Start, 3, false, 0) end, 18500);
	
	Cutscene_Siege_Attack_Intro:start();
end;






Cutscene_Bridge_Retreat_Duration = 10000;

Cutscene_Bridge_Retreat = cutscene:new(
	"Cutscene_Bridge_Retreat", 							-- unique string name for cutscene
	UC_Rom_01_All, 										-- unitcontroller over player's army
	Cutscene_Bridge_Retreat_Duration, 					-- duration of cutscene in ms
	function() Setup_Cutscene_Pre_City_Attack() end		-- what to call when cutscene is finished
);

Cutscene_Bridge_Retreat:set_skippable(true, function() Cutscene_Bridge_Retreat_Skipped() end);

function Play_Cutscene_Bridge_Retreat()
	Cutscene_Bridge_Retreat:action(function() cam:move_to(v(17.4, 249.2, -352.6), v(7.1, 239.1, -380), 4, false, 0) end, 0);
	Cutscene_Bridge_Retreat:action(function() bm:stop_advisor_queue() end, 0);
	Cutscene_Bridge_Retreat:action(function() bm:queue_advisor("Rom.Pro.Capua.AD.102", 7000) end, 500);
	
	Cutscene_Bridge_Retreat:action(function() cam:move_to(v(-67.6, 226.5, -470.8), v(170.7, 205.1, -351.8), 0, false, 40) end, 6000);
	Cutscene_Bridge_Retreat:action(function() cam:move_to(v(-67.6, 230.7, -470.8), v(170.7, 208.8, -351.8), 4.5, true, 40) end, 6000);
	
	Cutscene_Bridge_Retreat:action(function() Clean_Up_Skipped_Siege_Position_Attack() end, 6000);	
		
	Cutscene_Bridge_Retreat:start();
end;


function Cutscene_Bridge_Retreat_Skipped()
	cam:fade(true, 0);
	
	Clean_Up_Skipped_Siege_Position_Attack();
end;









POS_Cutscene_City_Attack_End = v(37.5, 267.3, 100.2);
Targ_Cutscene_City_Attack_End = v(32.6, 254.7, 72.3);

Cutscene_City_Attack_Duration = 11500;

Cutscene_City_Attack = cutscene:new(
	"Cutscene_City_Attack", 							-- unique string name for cutscene
	UC_Rom_01_All, 										-- unitcontroller over player's army
	Cutscene_City_Attack_Duration, 						-- duration of cutscene in ms
	function() Start_City_Attack() end					-- what to call when cutscene is finished
);

Cutscene_City_Attack:set_skippable(true, function() Cutscene_City_Attack_Skipped() end);
Cutscene_City_Attack:set_skip_camera(POS_Cutscene_City_Attack_End, Targ_Cutscene_City_Attack_End);
Cutscene_City_Attack:set_close_advisor_on_end(false);


function Play_Cutscene_City_Attack()
	Cutscene_City_Attack:action(function() cam:move_to(v(30.1, 241.2, 72.6), v(25.5, 237.6, 42.1), 0, false, 37) end, 0);
	Cutscene_City_Attack:action(function() cam:fade(false, 0.5) end, 0);
	
	-- We cannot wait for reinforcements men, we must act!
	Cutscene_City_Attack:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.200", 15000); end, 500);

	Cutscene_City_Attack:action(function() cam:move_to(v(30.1, 235.9, 72.6), v(25.5, 232.4, 42.1), 2.5, false, 40) end, 2000);
	Cutscene_City_Attack:action(function() Move_Rom_Army_City_Attack_Pre_Start() end, 2000);
	
	Cutscene_City_Attack:action(function() cam:move_to(v(63.9, 233.7, 32.1), v(48.6, 231.4, 59), 0, false, 40) end, 5500);
	Cutscene_City_Attack:action(function() cam:move_to(v(63.9, 233.7, 32.1), v(44.7, 231, 56.2), 2, false, 50) end, 5500);
	
	Cutscene_City_Attack:action(function() cam:move_to(POS_Cutscene_City_Attack_End, Targ_Cutscene_City_Attack_End, 3, false, 0) end, 8500);
		
	Cutscene_City_Attack:start();
end;


function Cutscene_City_Attack_Skipped()
	cam:fade(true, 0);
	
	Teleport_Rom_Army_City_Attack_Start();
	
	cam:move_to(POS_Cutscene_City_Attack_End, Targ_Cutscene_City_Attack_End, 0, false, 0);
	
	bm:callback(function() cam:fade(false, 0.5) end, 500);
end;




















Cutscene_Ford = cutscene:new(
	"Cutscene_Ford", 									-- unique string name for cutscene
	UC_Rom_01_All, 										-- unitcontroller over player's army
	3000,					 							-- duration of cutscene in ms
	function() Cutscene_Ford_Finished() end				-- what to call when cutscene is finished
);

Cutscene_Ford:set_restore_cam_time(2);
Cutscene_Ford:set_close_advisor_on_end(false);


function Play_Cutscene_Ford()
	Clear_Subtitles();

	Cutscene_Ford:action(function() cam:move_to(v(-140.7, 249.9, -74.5), v(-149.7, 239.2, -102.2), 3, false, 0) end, 0);
		
	Cutscene_Ford:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.201", 8000); end, 500);
			
	Cutscene_Ford:start();
end;


function Cutscene_Ford_Skipped()
	cam:fade(true, 0);
	
	Teleport_Rom_Army_City_Attack_Start();
	
	cam:move_to(POS_Cutscene_Ford_End, Targ_Cutscene_Ford_End, 0, false, 0);
	
	bm:callback(function() cam:fade(false, 0.5) end, 500);
end;











Cutscene_Wall_Art = cutscene:new(
	"Cutscene_Wall_Art", 									-- unique string name for cutscene
	UC_Rom_01_All, 											-- unitcontroller over player's army
	4000,					 								-- duration of cutscene in ms
	function() Cutscene_Wall_Art_Finished() end				-- what to call when cutscene is finished
);

--Cutscene_Wall_Art:set_debug();
Cutscene_Wall_Art:set_restore_cam_time(2);
Cutscene_Wall_Art:set_close_advisor_on_end(false);


function Play_Cutscene_Wall_Art()
	Clear_Subtitles();

	Cutscene_Wall_Art:action(function() cam:move_to(v(-368, 238.5, -381.9), v(-338.3, 231, -387.2), 2.5, false, 0) end, 0);
		
	Cutscene_Wall_Art:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.203", 8000); end, 500);
			
	Cutscene_Wall_Art:start();
end;


function Cutscene_Wall_Art_Skipped()
	cam:fade(true, 0);
	
	Teleport_Rom_Army_City_Attack_Start();
	
	cam:move_to(POS_Cutscene_Wall_Art_End, Targ_Cutscene_Wall_Art_End, 0, false, 0);
	
	bm:callback(function() cam:fade(false, 0.5) end, 500);
end;


















Cutscene_Reinforcements_Appear_Duration = 12500;

Cutscene_Reinforcements_Appear = cutscene:new(
	"Cutscene_Reinforcements_Appear", 							-- unique string name for cutscene
	UC_Rom_01_All,		 										-- unitcontroller over player's army
	Cutscene_Reinforcements_Appear_Duration, 					-- duration of cutscene in ms
	function() Reinforcements_Have_Appeared() end				-- what to call when cutscene is finished
);

Cutscene_Reinforcements_Appear:set_skippable(true, function() Cutscene_Reinforcements_Appear_Skipped() end);
Cutscene_Reinforcements_Appear:set_restore_cam_time(0);
Cutscene_Reinforcements_Appear:set_post_cutscene_fade_time(0.5);
Cutscene_Reinforcements_Appear:set_close_advisor_on_end(false);
-- Cutscene_Reinforcements_Appear:set_debug();


function Play_Cutscene_Reinforcements_Appear()
	Cutscene_Reinforcements_Appear:action(function() cam:move_to(v(203.2, 236.2, -267), v(221.5, 236.2, -251.8), 0, false, 35) end, 0);
	Cutscene_Reinforcements_Appear:action(function() cam:move_to(v(203.2, 236.2, -267), v(221.5, 236.2, -251.8), 4.5, true, 37) end, 0);
	Cutscene_Reinforcements_Appear:action(function() cam:fade(false, 0.5) end, 0);
	
	Cutscene_Reinforcements_Appear:action(function() bm:queue_advisor("Rom.Pro.Capua.AD.207", 5000) end, 500);
	
	Cutscene_Reinforcements_Appear:action(function() cam:move_to(v(435.6, 262, -216.9), v(416.9, 255.5, -203.8), 0, false, 45) end, 4000);
	Cutscene_Reinforcements_Appear:action(function() cam:move_to(v(435.6, 262, -216.9), v(412.5, 257, -221), 8, false, 45) end, 4000);
	
	Cutscene_Reinforcements_Appear:action(function() Charge_Reinforcements_Towards_Town() end, 4000);
	
	-- Reinforcements! Our allies, Roman and Lucanian, rally to our aid! Take heart men, the gods are with us!
	Cutscene_Reinforcements_Appear:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.205", 10000) end, 6000);
	
	Cutscene_Reinforcements_Appear:action(function() infotext:InterfaceFunction("add_info_text_entry", "Rom.Pro.Capua.Info.222") end, 8000);
	Cutscene_Reinforcements_Appear:action(function() infotext:InterfaceFunction("add_info_text_entry", "Rom.Pro.Capua.Info.213") end, 8000);
	
	Cutscene_Reinforcements_Appear:action(function() cam:move_to(v(424.8, 278.9, -110.1), v(405.3, 272.3, -122.5), 0, false, 50) end, 8500);
	Cutscene_Reinforcements_Appear:action(function() cam:move_to(v(381.4, 278.9, -138.1), v(361.7, 273.3, -150.6), 12, false, 50) end, 8500);
	
	Cutscene_Reinforcements_Appear:action(function() cam:fade(true, 0.5) end, Cutscene_Reinforcements_Appear_Duration - 500);
	
	Cutscene_Reinforcements_Appear:start();
end;


function Cutscene_Reinforcements_Appear_Skipped()
	Charge_Reinforcements_Towards_Town();
end;
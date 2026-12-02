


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
	Cutscene_Intro:action(function() cam:move_to(POS_Cam_First_Frame, POS_Targ_First_Frame, 5, true, 58) end, 0);
	
	-- Capua, Italy
	Cutscene_Intro:action(function() subtitles:set_text("Rom.Pro.Capua.SI.Intro_01") end, 500);
	
	Cutscene_Intro:action(function() subtitles:clear() end, 4500);
	
	-- The beaten army of Consul Laenas lies under siege in Capua.
	
	Cutscene_Intro:action(function() cam:move_to(v(64.5, 222.1, -460.3), v(2.4, 220.2, -462.0), 0, true, 32) end, 4000);
	Cutscene_Intro:action(function() cam:move_to(v(64.5, 222.1, -460.3), v(2.4, 220.2, -462.0), 5, true, 33) end, 4000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-206.7, 232.8, -516.5), v(-154.8, 227.7, -482.2), 0, true, 30) end, 7000);
	Cutscene_Intro:action(function() cam:move_to(v(-206.7, 232.8, -516.5), v(-154.8, 230.1, -482.2), 6, true, 30) end, 7000);

	Cutscene_Intro:action(function() subtitles:set_text("Rom.Pro.Capua.SI.Intro_02") end, 4500);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_Pro_Capua_SI_Intro_02) end, 4500);
	
	Cutscene_Intro:action(function() Move_Rom_Army_Intro_Start() end, 9000);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 10500);
	Cutscene_Intro:action(function() subtitles:clear() end, 10500);
	
	-- I, Gaius Fulvius Silanus, have hurried south with my meagre command to aid the consul.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.Pro.Capua.SI.Intro_03") end, 11500);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_Pro_Capua_SI_Intro_03) end, 11500);
		
	Cutscene_Intro:action(
		function()
			local pos_x = SUnit_Rom_01.unit:position_of_officer():get_x();
			local pos_y = SUnit_Rom_01.unit:position_of_officer():get_y();
			local pos_z = SUnit_Rom_01.unit:position_of_officer():get_z();
			
			local y_offset = 1.4;	-- height of Silanus from his feet
			
			local x_cam_offset = 2.4;	-- offset from Silanus to camera
			local y_cam_offset = -0.4;
			local z_cam_offset = -0.8;
			
			local x_cam_dest_offset = 5.1;	-- offset from camera source to camera destination
			local y_cam_dest_offset = -0.1;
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
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 17000);
	Cutscene_Intro:action(function() subtitles:clear() end, 17000);
	
	-- Further reinforcements are expected from Rome.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.Pro.Capua.SI.Intro_04") end, 18000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_Pro_Capua_SI_Intro_04) end, 18000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-714.3, 256.8, 186.5), v(-702.0, 252.8, 247.6), 0, true, 25) end, 19000);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 21500);
	Cutscene_Intro:action(function() subtitles:clear() end, 21500);
	
	-- The city has been sighted. It is surrounded by the Samnites, a people native to the mountains of central Italy.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.Pro.Capua.SI.Intro_05") end, 22500);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_Pro_Capua_SI_Intro_05) end, 22500);
	Cutscene_Intro:action(function() cam:move_to(v(-730.7, 260.1, 229.7), v(-698.5, 249.7, 177.2), 0, true, 45) end, 22500);
	Cutscene_Intro:action(function() cam:move_to(v(-730.7, 277.3, 229.7), v(-698.5, 266.9, 177.2), 3, false, 45) end, 23000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-740.0, 256.6, -460.9), v(-682.9, 244.3, -439.1), 0, true, 45) end, 26500);
	Cutscene_Intro:action(function() cam:move_to(v(-740.0, 256.6, -460.9), v(-681.9, 246.7, -440.4), 3, true, 44) end, 26500);
	
	Cutscene_Intro:action(function() cam:move_to(v(327.1, 263, -93.5), v(275.6, 251.8, -127.0), 0, true, 45) end, 29500);
	Cutscene_Intro:action(function() cam:move_to(v(327.1, 250.1, -93.5), v(275.6, 238.9, -127.0), 4, false, 45) end, 29500);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 32000);
	Cutscene_Intro:action(function() subtitles:clear() end, 32000);
	
	-- The Samnites are sworn enemies of Rome.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.Pro.Capua.SI.Intro_06") end, 33000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_Pro_Capua_SI_Intro_06) end, 33000);
	Cutscene_Intro:action(function() cam:move_to(v(239.8, 230.9, -149.8), v(297.4, 229, -125.6), 0, false, 45) end, 34500);
	
	Cutscene_Intro:action(function() cam:fade(true, 0.5) end, Cutscene_Intro_Duration - 500);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, Cutscene_Intro_Duration);
	Cutscene_Intro:action(function() subtitles:clear() end, Cutscene_Intro_Duration);
	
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




function Show_Advisor_Dismiss_Button(value)
	UIComponent(bm:ui_component("button_newest")):SetVisible(value);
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
	
	Show_Advisor_Dismiss_Button(false);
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
	
	Show_Advisor_Dismiss_Button(false);
	Add_Shift_Camera_Movement_Infotext();
	
	bm:callback(function() Move_Laenas_Cutscene_Capua_Intel_Position() end, 2100);

	Cutscene_Capua_Intel:action(function() cam:move_to(v(-99.4, 221.2, -444.7), v(-49.3, 214.8, -412.5), 2.5, false, 0) end, 0);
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
	
	Show_Advisor_Dismiss_Button(false);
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
	
	Show_Advisor_Dismiss_Button(false);
	Add_Shift_Camera_Movement_Infotext();

	Cutscene_Siege_Intel:action(function() cam:move_to(v(69, 233.6, -12.9), v(55.3, 237.1, 73.6), 2, false, 50) end, 0);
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
	Show_Advisor_Dismiss_Button(false);
	
	-- make all village combatants visible
	for i = 1, #Samnite_Village_Sunits do
		local curr_sunit = Samnite_Village_Sunits[i];
		curr_sunit.uc:set_always_visible_to_all(true);
	end;
	
	for i = 1, #Allied_Village_Sunits do
		local curr_sunit = Allied_Village_Sunits[i];
		curr_sunit.uc:set_always_visible_to_all(true);
	end;
	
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
	Cutscene_Village_Attack:action(function() bm:queue_advisor("Rom.Pro.Capua.AD.002", 7000); end, 500);
	Cutscene_Village_Attack:action(function() cam:move_to(v(-406.8, 236.5, -44.6), v(-388.3, 232.0, 14.6), 3, false, 45) end, 0);
	
	Cutscene_Village_Attack:action(function() cam:move_to(v(-436.6, 241.9, 79.4), v(-380.9, 233.9, 106.1), 0, false, 40) end, 4000);
	Cutscene_Village_Attack:action(function() cam:move_to(v(-436.6, 241.9, 79.4), v(-384.7, 235.8, 113.3), 5, true, 39) end, 4000);
	
	Cutscene_Village_Attack:action(function() Cutscene_Village_Attack:wait_for_advisor() end, 7000);
	Cutscene_Village_Attack:action(function() bm:close_advisor() end, 7000);
		
	-- Some Romans in this village have been confronted by Samnites. They are outnumbered but our troops can tip the balance. Move out!
	Cutscene_Village_Attack:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.005", 10000); end, 8000);
		
	Cutscene_Village_Attack:action(function() cam:move_to(v(-179.5, 254.2, 237.8), v(-227.1, 245.1, 199.0), 0, false, 35) end, 8000);
	Cutscene_Village_Attack:action(function() cam:move_to(v(-179.5, 254.2, 237.8), v(-227.9, 245.9, 199.8), 4, true, 33) end, 8000);
	
	Cutscene_Village_Attack:action(function() cam:move_to(v(-202.0, 273.5, 310.0), v(-227.0, 256.3, 255.5), 0, true, 50) end, 11000);
	Cutscene_Village_Attack:action(function() cam:move_to(POS_Cam_Intro_Start, POS_Targ_Intro_Start, 4, false, 0) end, 12000);
	
	Cutscene_Village_Attack:start();
end;






Cutscene_Village_Victory_Duration = 30000;

Cutscene_Village_Victory = cutscene:new(
	"Cutscene_Village_Victory", 						-- unique string name for cutscene
	UC_Rom_01_All, 										-- unitcontroller over player's army
	Cutscene_Village_Victory_Duration, 					-- duration of cutscene in ms
	function() Play_Siege_Attack_Intro_Cutscene() end	-- what to call when cutscene is finished
);

Cutscene_Village_Victory:set_skip_camera(POS_Cam_Intro_Start, POS_Targ_Intro_Start);
Cutscene_Village_Victory:set_post_cutscene_fade_time(0.5);
Cutscene_Village_Victory:set_close_advisor_on_end(false);
-- Cutscene_Village_Victory:set_debug();

function Play_Cutscene_Village_Victory()
	objectives:InterfaceFunction("remove_objective", "Rom.Pro.Capua.Objective_04");
	objectives:InterfaceFunction("remove_objective", "Rom.Pro.Capua.Objective_05");
	
	Show_Advisor_Dismiss_Button(false);

	Cutscene_Village_Victory:action(function() cam:fade(false, 0.5) end, 0);
	Cutscene_Village_Victory:action(function() cam:move_to(v(-326.7, 237.8, 375.8), v(-316.3, 231.7, 314.9), 0, false, 30) end, 0);
	Cutscene_Village_Victory:action(function() cam:move_to(v(-326.7, 237.8, 375.8), v(-316.3, 231.7, 314.9), 5, true, 27) end, 0);
	
	-- That's the last of them! No more guarding grain stores, we are meant for this! 
	Cutscene_Village_Victory:action(function() bm:queue_advisor("Rom.Pro.Capua.AD.006", 5000); end, 1000);
	
	Cutscene_Village_Victory:action(function() cam:move_to(v(-317.0, 238.1, 321.9), v(-330.8, 230.4, 382), 0, false, 30) end, 3000);
	Cutscene_Village_Victory:action(function() cam:move_to(v(-316.8, 236.8, 320.8), v(-330.5, 229.1, 380.9), 3, false, 30) end, 3000);
	
	Cutscene_Village_Victory:action(function() Cutscene_Village_Victory:wait_for_advisor() end, 9000);
	Cutscene_Village_Victory:action(function() bm:close_advisor() end, 9000);
	
	-- The slingers in the village are in our debt. They pledge their allegiance and have joined our ranks.
	Cutscene_Village_Victory:action(function() bm:queue_advisor("Rom.Pro.Capua.AD.007", 7000); end, 10000);
	
	Cutscene_Village_Victory:action(function() cam:move_to(v(-308.4, 234.5, 286.5), v(-304.4, 221.4, 220.2), 0, false, 40) end, 11000);
	Cutscene_Village_Victory:action(function() cam:move_to(v(-308.4, 234.5, 286.5), v(-304.4, 221.4, 220.2), 5, true, 38) end, 11000);
	
	Cutscene_Village_Victory:action(function() cam:move_to(v(-175.4, 307.0, 216.1), v(-142.7, 296.5, 164.4), 3, false, 35) end, 15000);
	
	Cutscene_Village_Victory:action(function() Start_Samnite_Advance_To_River() end, 15500);
		
	Cutscene_Village_Victory:action(function() Cutscene_Village_Victory:wait_for_advisor() end, 17000);
	Cutscene_Village_Victory:action(function() bm:close_advisor() end, 17000);
	
	-- The Samnites move on Capua!
	Cutscene_Village_Victory:action(function() bm:queue_advisor("Rom.Pro.Capua.AD.008", 4000); end, 18000);
	
	Cutscene_Village_Victory:action(function() cam:fade(true, 0.5) end, 18500);
	
	Cutscene_Village_Victory:action(function() cam:move_to(v(157.3, 240.7, -52.5), v(195.5, 230.6, -100.6), 0, false, 35) end, 19500);
	Cutscene_Village_Victory:action(function() cam:move_to(v(157.3, 240.7, -52.5), v(173.4, 228.6, -111.4), 4, true, 35) end, 19500);
	Cutscene_Village_Victory:action(function() cam:fade(false, 0.5) end, 19500);
	
	Cutscene_Village_Victory:action(function() cam:move_to(v(-30.1, 217.4, -409.2), v(-82.8, 211, -440.7), 0, false, 43) end, 23000);
	Cutscene_Village_Victory:action(function() cam:move_to(v(-30.1, 217.4, -409.2), v(-82.8, 211, -440.7), 6, false, 45) end, 23000);
		
	Cutscene_Village_Victory:action(function() subtitles:set_text("Rom.Pro.Capua.Leanas_01") end, 24000);
	Cutscene_Village_Victory:action(function() play_sound(POS_Play_Sound, SFX_Rom_Pro_Capua_Laenas_01) end, 24000);
	
	Cutscene_Village_Victory:action(function() SUnit_Rom_T_03.uc:start_taunting(); SUnit_Rom_T_11.uc:start_taunting() end, 23500);
	Cutscene_Village_Victory:action(function() SUnit_Rom_T_09.uc:start_taunting(); SUnit_Rom_T_08.uc:start_taunting() end, 24500);
	
	Cutscene_Village_Victory:action(function() cam:move_to(v(-66.7, 218, -425.6), v(-13.4, 213.1, -395), 0, false, 40) end, 27000);
	Cutscene_Village_Victory:action(function() cam:move_to(v(-66.7, 218, -425.6), v(-14.3, 217.2, -393.3), 4, true, 28) end, 27000);
	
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
	Teleport_Rom_Siege_Attack_Start();
	Show_Advisor_Dismiss_Button(false);
	
	bm:callback(
		function()
			-- stop these guys as they were all cheering in the previous cutscene
			SUnit_Rom_T_03.uc:halt(); 
			SUnit_Rom_T_11.uc:halt();
			SUnit_Rom_T_09.uc:halt(); 
			SUnit_Rom_T_08.uc:halt();
		end,
		200
	);
	
	Cutscene_Siege_Attack_Intro:action(function() cam:move_to(v(-300.6, 232.9, 271.4), v(-331, 230.8, 265.7), 0, false, 45) end, 0);
	Cutscene_Siege_Attack_Intro:action(function() cam:move_to(v(-300.6, 232.9, 271.4), v(-331, 230.8, 265.7), 5, true, 42) end, 0);
	
	Cutscene_Siege_Attack_Intro:action(function() cam:fade(false, 0.5) end, 1000);
	
	Cutscene_Siege_Attack_Intro:action(function() bm:stop_advisor_queue(); bm:queue_advisor("Rom.Pro.Capua.SI.100", 9500); end, 1000);
	
	Cutscene_Siege_Attack_Intro:action(function() cam:move_to(v(-362.1, 246, 308.4), v(-343.4, 237.4, 285.2), 0, false, 35) end, 4500);
	Cutscene_Siege_Attack_Intro:action(function() cam:move_to(v(-254.3, 317.6, 191.2), v(-233.6, 309.5, 169.6), 4, false, 35) end, 5500);
	
	Cutscene_Siege_Attack_Intro:action(function() Cutscene_Siege_Attack_Intro:wait_for_advisor() end, 10500);
	Cutscene_Siege_Attack_Intro:action(function() bm:close_advisor() end, 10500);
	
	Cutscene_Siege_Attack_Intro:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.101", 9500); end, 11500);
	Cutscene_Siege_Attack_Intro:action(function() cam:move_to(v(68.4, 235.6, -29.2), v(67.9, 233.6, 1.7), 4, false, 35) end, 11500);
	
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
	Show_Advisor_Dismiss_Button(false);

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









POS_Cutscene_City_Attack_End = v(12.1, 261.4, 70.4);
Targ_Cutscene_City_Attack_End = v(5.0, 251.1, 42.0);

Cutscene_City_Attack_Duration = 16500;

Cutscene_City_Attack = cutscene:new(
	"Cutscene_City_Attack", 							-- unique string name for cutscene
	UC_Rom_01_All, 										-- unitcontroller over player's army
	Cutscene_City_Attack_Duration, 						-- duration of cutscene in ms
	function() Start_City_Attack() end					-- what to call when cutscene is finished
);

Cutscene_City_Attack:set_skippable(true, function() Cutscene_City_Attack_Skipped() end);
Cutscene_City_Attack:set_skip_camera(POS_Cutscene_City_Attack_End, Targ_Cutscene_City_Attack_End);
Cutscene_City_Attack:set_close_advisor_on_end(false);
-- Cutscene_City_Attack:set_debug();


function Play_Cutscene_City_Attack()
	Show_Advisor_Dismiss_Button(false);

	Cutscene_City_Attack:action(function() cam:move_to(v(22.6, 232.2, 23.1), v(19.0, 229.0, -7.5), 0, false, 35) end, 0);
	Cutscene_City_Attack:action(function() cam:fade(false, 0.5) end, 0);
	
	-- We cannot wait for reinforcements men, we must act!
	Cutscene_City_Attack:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.200", 15000); end, 500);

	Cutscene_City_Attack:action(function() cam:move_to(v(22.6, 230.2, 23.1), v(19.0, 226.9, -7.5), 2.5, false, 35) end, 2000);
	Cutscene_City_Attack:action(function() Move_Rom_Army_City_Attack_Pre_Start() end, 2000);
	
	Cutscene_City_Attack:action(function() cam:move_to(v(23.2, 229.7, -10), v(19.3, 229.5, 20.8), 0, false, 40) end, 5500);
	Cutscene_City_Attack:action(function() cam:move_to(v(6.5, 229.7, -8.9), v(-2.8, 229.4, 20.7), 15, false, 50) end, 5500);
	
	Cutscene_City_Attack:action(function() SUnit_Rom_03.uc:start_taunting(); SUnit_Rom_04.uc:start_taunting(); SUnit_Rom_07.uc:start_taunting(); end, 7500);
	
	Cutscene_City_Attack:action(function() cam:move_to(v(15.0, 227.6, 5.2), v(26.6, 226.3, 34), 0, false, 40) end, 9000);
	Cutscene_City_Attack:action(function() cam:move_to(v(12.7, 227.6, 6.1), v(24.0, 226.3, 35), 8, false, 40) end, 9000);
	
	Cutscene_City_Attack:action(function() SUnit_Rom_01.uc:start_taunting(); SUnit_Rom_02.uc:start_taunting(); SUnit_Rom_05.uc:start_taunting(); SUnit_Rom_06.uc:start_taunting(); end, 12000);
	
	Cutscene_City_Attack:action(function() cam:move_to(v(28.3, 229.5, -10.3), v(18.3, 228.2, 19.1), 0, false, 0) end, 12500);
	Cutscene_City_Attack:action(function() cam:move_to(POS_Cutscene_City_Attack_End, Targ_Cutscene_City_Attack_End, 3, false, 0) end, 13500);
		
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
	2500,					 							-- duration of cutscene in ms
	function() Cutscene_Ford_Finished() end				-- what to call when cutscene is finished
);

Cutscene_Ford:set_restore_cam_time(2);
Cutscene_Ford:set_close_advisor_on_end(false);


function Play_Cutscene_Ford()
	Clear_Subtitles();
	
	Show_Advisor_Dismiss_Button(false);

	Cutscene_Ford:action(function() cam:move_to(v(-80.4, 238.9, -134.4), v(-108.6, 230.2, -144), 2, false, 0) end, 0);
		
	Cutscene_Ford:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.201", 20000); end, 500);
	Cutscene_Ford:action(function() Add_Ford_Infotext(); end, 2500);
			
	Cutscene_Ford:start();
end;









Cutscene_Wall_Art = cutscene:new(
	"Cutscene_Wall_Art", 									-- unique string name for cutscene
	UC_Rom_01_All, 											-- unitcontroller over player's army
	2500,					 								-- duration of cutscene in ms
	function() Cutscene_Wall_Art_Finished() end				-- what to call when cutscene is finished
);

--Cutscene_Wall_Art:set_debug();
Cutscene_Wall_Art:set_restore_cam_time(2);
Cutscene_Wall_Art:set_close_advisor_on_end(false);


function Play_Cutscene_Wall_Art()
	Clear_Subtitles();
	
	Show_Advisor_Dismiss_Button(false);
	
	UC_Rom_Artillery_01:change_enabled(true);
	--UC_Rom_Artillery_01:set_invisible_to_all(false);
	UC_Rom_Artillery_01:release_control();
	
	Cutscene_Wall_Art:action(function() cam:move_to(v(-366.5, 241.3, -413.1), v(-336.9, 234.6, -419.2), 0, false, 0) end, 0);
	
	Cutscene_Wall_Art:action(function() cam:fade(false, 0.5) end, 200);
		
	Cutscene_Wall_Art:action(function() bm:queue_advisor("Rom.Pro.Capua.SI.203", 20000); end, 500);
			
	Cutscene_Wall_Art:start();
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
	Show_Advisor_Dismiss_Button(false);

	Cutscene_Reinforcements_Appear:action(function() cam:move_to(v(203.2, 236.2, -267), v(221.5, 236.2, -251.8), 0, false, 35) end, 0);
	Cutscene_Reinforcements_Appear:action(function() cam:move_to(v(203.2, 236.2, -267), v(221.5, 236.2, -251.8), 4.5, true, 37) end, 0);
	Cutscene_Reinforcements_Appear:action(function() cam:fade(false, 0.5) end, 0);
	
	Cutscene_Reinforcements_Appear:action(function() bm:queue_advisor("Rom.Pro.Capua.AD.207", 4500) end, 500);
	
	Cutscene_Reinforcements_Appear:action(function() cam:move_to(v(435.6, 262, -216.9), v(416.9, 255.5, -203.8), 0, false, 45) end, 4000);
	Cutscene_Reinforcements_Appear:action(function() cam:move_to(v(435.6, 262, -216.9), v(412.5, 257, -221), 12, false, 45) end, 4000);
	
	Cutscene_Reinforcements_Appear:action(function() Charge_Reinforcements_Towards_Town() end, 4000);
	
	Cutscene_Reinforcements_Appear:action(function() Cutscene_Reinforcements_Appear:wait_for_advisor() end, 5000);
	Cutscene_Reinforcements_Appear:action(function() bm:close_advisor() end, 5000);
	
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
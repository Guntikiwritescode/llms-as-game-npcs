-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CUTSCENES SCRIPT
--
--	Declare intro and other cutscenes
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------


POS_Cam_Cutscene_Intro_Final = v(-162.1, 114.6, -217.4);
Targ_Cam_Cutscene_Intro_Final = v(-42.2, 65.4, -209.3);

SFX_Rom_HB_PY_Intro_02 = new_sfx("Play_Rom_HB_PY_Intro_02_1");
SFX_Rom_HB_PY_Intro_03 = new_sfx("Play_Rom_HB_PY_Intro_03_1");
SFX_Rom_HB_PY_Intro_04 = new_sfx("Play_Rom_HB_PY_Intro_04_1");
SFX_Rom_HB_PY_Intro_05 = new_sfx("Play_Rom_HB_PY_Intro_05_1");
SFX_Rom_HB_PY_Intro_06 = new_sfx("Play_Rom_HB_PY_Intro_06_1");
SFX_Rom_HB_PY_Intro_07 = new_sfx("Play_Rom_HB_PY_Intro_07_1");


Cutscene_Intro = cutscene:new(
	"Cutscene_Intro", 							-- unique string name for cutscene
	UC_Rom_01_All, 								-- unitcontroller over player's army
	45500, 										-- duration of cutscene in ms
	function() Start_Battle() end 				-- what to call when cutscene is finished
);


Cutscene_Intro:set_skippable(true, function() Skip_Cutscene_Intro() end);
Cutscene_Intro:set_skip_camera(POS_Cam_Cutscene_Intro_Final, Targ_Cam_Cutscene_Intro_Final);
-- Cutscene_Intro:set_debug();

BOOL_Egy_Army_In_Start_Position = false;
BOOL_Sel_Army_In_Start_Position = false;


function Play_Cutscene_Intro()

	local subtitles = Cutscene_Intro:subtitles();
	subtitles:set_alignment("bottom_centre");
	subtitles:clear();
	
	Teleport_Rom_Army_Cutscene_Intro_Start();
	Move_Rom_Army_Cutscene_Intro_Start();
	Set_Visible(SUnits_Rom_All, false);
	Set_Visible(SUnits_Mac_All, false);
			
	Cutscene_Intro:action(function() cam:move_to(v(677.1, 16.3, -202.3), v(590.6, 20.7, -192.8), 0, true, 33) end, 0);
	Cutscene_Intro:action(function() cam:move_to(v(677.1, 16.3, -202.3), v(590.6, 20.7, -192.8), 7, true, 31) end, 0);
	Cutscene_Intro:action(function() cam:fade(false, 0.5) end, 0);
	
	-- June 22nd, 168BC
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.PY.Intro_01") end, 2500);
	
	-- A Roman army under Lucius Aemilius Paullus has been sent into Macedon to confront Perseus.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.PY.Intro_02") end, 6500);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_PY_Intro_02) end, 6500);
	
	Cutscene_Intro:action(function() Set_Visible(SUnits_Rom_All, true) end, 6500);
	Cutscene_Intro:action(function() Set_Visible(SUnits_Mac_All, true) end, 6500);

	Cutscene_Intro:action(function() cam:move_to(v(-693.9, 86.8, -370.6), v(-778.0, 94, -357.7), 0, true, 30) end, 6500);
	Cutscene_Intro:action(function() cam:move_to(v(-693.9, 86.8, -370.6), v(-778.0, 84.5, -357.7), 6.5, false, 31) end, 6500);
	
	Cutscene_Intro:action(
		function()
			local h_camera_bearing = 20;
			local v_camera_bearing = 5;
			local camera_distance = 3.5;
			local commander_height = 1.15;
			local unit_speed = 1.75
			
			local tracking_time_offset = 0.5;
			local tracking_time = 6;
			
			local change_in_terrain_height = -0.2;
			
			-- computer current commander/camera positions and future commander/camera positions
		
			local current_commander_pos = predict_commander_position(SUnit_Rom_01.unit, unit_speed, tracking_time_offset, commander_height);
			local current_camera_pos = get_tracking_offset(current_commander_pos, SUnit_Rom_01.unit:bearing() + h_camera_bearing, v_camera_bearing, camera_distance);
			
			local future_commander_pos = predict_commander_position(SUnit_Rom_01.unit, unit_speed, tracking_time, commander_height);
			local future_camera_pos = get_tracking_offset(future_commander_pos, SUnit_Rom_01.unit:bearing() + h_camera_bearing, v_camera_bearing, camera_distance);
			
			-- compensate for drop in terrain
			future_commander_pos = v_offset(future_commander_pos, 0, change_in_terrain_height, 0);
			future_camera_pos = v_offset(future_camera_pos, 0, change_in_terrain_height, 0);
			
			bm:out("current_commander_pos is " .. v_to_s(current_commander_pos) .. ", current_camera_pos is " .. v_to_s(current_camera_pos));
			bm:out("future_commander_pos is " .. v_to_s(future_commander_pos) .. ", future_camera_pos is " .. v_to_s(future_camera_pos));
						
			cam:move_to(current_camera_pos, current_commander_pos, 0, true, 18);
			cam:move_to(future_camera_pos, future_commander_pos, tracking_time - tracking_time_offset, true, 18);
		end, 
		10000
	);
	
	Cutscene_Intro:action(function() SUnit_Rom_18.uc:teleport_to_location(v(-288.24, -157.47), r_to_d(1.43), 32.5) end, 12000);
	Cutscene_Intro:action(function() SUnit_Rom_18.uc:goto_location(v(-271.4, -155), true) end, 12000);
	
	Cutscene_Intro:action(function() Teleport_Mac_Army_Cutscene_Intro_Walkon_01() end, 12000);
	Cutscene_Intro:action(function() Move_Mac_Army_Cutscene_Intro_Walkon_01() end, 12000);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 13500);
	Cutscene_Intro:action(function() subtitles:clear() end, 13500);
	
	-- After days of manoeuvring, the two armies now face each other near Pydna.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.PY.Intro_03") end, 14000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_PY_Intro_03) end, 14000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-325.4, 93.9, -159.5), v(-316.4, 92.7, -158.7), 0, true, 30) end, 14000);
	Cutscene_Intro:action(function() cam:move_to(v(-276.5, 93.9, -155.2), v(-267.6, 92.7, -154.4), 6, true, 30) end, 14000);
	
	Cutscene_Intro:action(function() cam:move_to(v(698.9, 10, -5.6), v(590.5, 9.1, -33.3), 0, true, 35) end, 18500);
	Cutscene_Intro:action(function() cam:move_to(v(698.9, 10, -5.6), v(590.5, 14.7, -33.3), 5, true, 35) end, 18500);
	
	Cutscene_Intro:action(function() Teleport_Rom_Army_Cutscene_Intro_Skirmish_01() end, 19000);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 20000);
	Cutscene_Intro:action(function() subtitles:clear() end, 20000);
	
	-- The Romans, camped in the hills, send a foraging party too close to the Macedonian line.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.PY.Intro_04") end, 20500);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_PY_Intro_04) end, 20500);
	
	Cutscene_Intro:action(function() Move_Rom_Army_Cutscene_Intro_Skirmish_01() end, 20500);
	
	Cutscene_Intro:action(function() cam:move_to(v(133.3, 65.3, -276.8), v(140.6, 62.6, -272.3), 0, true, 45) end, 22000);
	Cutscene_Intro:action(function() cam:move_to(v(145.3, 67.9, -281.4), v(152.5, 65.2, -276.9), 6, true, 44) end, 22000);
	
	Cutscene_Intro:action(function() Teleport_Mac_Army_Cutscene_Intro_Skirmish_01() end, 22000);
	Cutscene_Intro:action(function() Move_Mac_Army_Cutscene_Intro_Skirmish_01(false) end, 22000);
		
	Cutscene_Intro:action(function() SUnit_Rom_18.uc:attack_unit(SUnit_Mac_17.unit, true, true) end, 24700);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 26000);
	Cutscene_Intro:action(function() subtitles:clear() end, 27000);
	
	-- A skirmish breaks out, and increasing numbers of men from either side are drawn in to the fighting.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.PY.Intro_05") end, 27500);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_PY_Intro_05) end, 27500);
	
	Cutscene_Intro:action(function() cam:move_to(v(288, 35, -234.3), v(279.1, 35.7, -235.3), 0, true, 25) end, 27500);
	Cutscene_Intro:action(function() cam:move_to(v(288, 35, -234.3), v(279.1, 36, -235.3), 4, true, 24) end, 27500);
	
	Cutscene_Intro:action(function() Teleport_Rom_Army_Cutscene_Intro_Walkon_02() end, 27500);
	Cutscene_Intro:action(function() Move_Mac_Army_Cutscene_Intro_Skirmish_01(true) end, 27500);

	Cutscene_Intro:action(function() cam:move_to(v(372.0, 39.4, -271.8), v(314.6, 33.1, -240.4), 0, true, 50) end, 30500);
	Cutscene_Intro:action(function() cam:move_to(v(372.0, 39.4, -271.8), v(311.5, 37.4, -246.3), 4, true, 50) end, 30500);
	
	Cutscene_Intro:action(function() Move_Rom_Army_Cutscene_Intro_Walkon_02() end, 32000);
	Cutscene_Intro:action(function() SUnit_Rom_18.uc:halt() end, 32000);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 33500);
	Cutscene_Intro:action(function() subtitles:clear() end, 33500);	
	
	-- The Romans begin to advance, and King Perseus readies his forces.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.PY.Intro_06") end, 34000);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_PY_Intro_06) end, 34000);
	
	Cutscene_Intro:action(function() cam:move_to(v(-158.8, 88.1, -363.5), v(-173.8, 83.4, -339.7), 0, true, 50) end, 34000);
	Cutscene_Intro:action(function() cam:move_to(v(-158.8, 88.1, -363.5), v(-168.6, 82.4, -337.3), 0, true, 50) end, 34000);
	
	Cutscene_Intro:action(function() Teleport_Mac_Army_Cutscene_Intro_Walkon_End() end, 34000);
	Cutscene_Intro:action(function() Move_Mac_Army_Cutscene_Intro_Walkon_End() end, 36000);
	Cutscene_Intro:action(function() Reset_Mac_Army_Cutscene_Intro_End() end, 36000);
	
	Cutscene_Intro:action(function() cam:move_to(v(485.6, 24.2, -170.1), v(600.6, 11.1, -118.7), 0, true, 35) end, 38000);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 39000);
	Cutscene_Intro:action(function() subtitles:clear() end, 39000);
		
	Cutscene_Intro:action(function() Teleport_Rom_Army_Cutscene_Intro_End() end, 39000);
	Cutscene_Intro:action(function() Reset_Rom_Army_Cutscene_Intro_End() end, 39000);
	
	-- Roman control of Macedon will be decided today on the field of battle.
	Cutscene_Intro:action(function() subtitles:set_text("Rom.HB.PY.Intro_07") end, 39500);
	Cutscene_Intro:action(function() Cutscene_Intro:play_sound(SFX_Rom_HB_PY_Intro_07) end, 39500);
	
	Cutscene_Intro:action(function() cam:move_to(POS_Cam_Cutscene_Intro_Final, Targ_Cam_Cutscene_Intro_Final, 6, false, 0) end, 40000);	
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_vo() end, 45500);
	Cutscene_Intro:action(function() subtitles:clear() end, 45500);	
	
	Cutscene_Intro:start();
end;


function Skip_Cutscene_Intro()
	cam:fade(true, 0);
	
	stop_sound(SFX_Rom_HB_PY_Intro_02);
	stop_sound(SFX_Rom_HB_PY_Intro_03);
	stop_sound(SFX_Rom_HB_PY_Intro_04);
	stop_sound(SFX_Rom_HB_PY_Intro_05);
	stop_sound(SFX_Rom_HB_PY_Intro_06);
	stop_sound(SFX_Rom_HB_PY_Intro_07);
	
	bm:callback(
		function()
			Teleport_Rom_Army_Cutscene_Intro_End();
			Reset_Rom_Army_Cutscene_Intro_End();
			
			Teleport_Mac_Army_Cutscene_Intro_End();
			Reset_Mac_Army_Cutscene_Intro_End();
			
			UC_Rom_01_All:release_control();
		end,
		200
	);
			
	bm:callback(function() cam:fade(false, 0.5) end, 1000);
end;








function Set_Visible(sunits, value)
	for i = 1, #sunits do
		local current_sunit = sunits[i];
		-- current_sunit.uc:set_always_visible_to_all(value);
		current_sunit.uc:set_invisible_to_all(not value);
	end;
end;


SUnit_Rom_01.POS_Cutscene_Intro_Start = v(-738.307,-366.679)
SUnit_Rom_01.Orient_Cutscene_Intro_Start = r_to_d(1.31711)
SUnit_Rom_01.Width_Cutscene_Intro_Start = 19.9314

SUnit_Rom_02.POS_Cutscene_Intro_Start = v(-755.649,-367.989)
SUnit_Rom_02.Orient_Cutscene_Intro_Start = r_to_d(1.44616)
SUnit_Rom_02.Width_Cutscene_Intro_Start = 32.4515

SUnit_Rom_03.POS_Cutscene_Intro_Start = v(-783.429,-360.29)
SUnit_Rom_03.Orient_Cutscene_Intro_Start = r_to_d(1.48029)
SUnit_Rom_03.Width_Cutscene_Intro_Start = 17.7642

SUnit_Rom_04.POS_Cutscene_Intro_Start = v(-781.592,-379.601)
SUnit_Rom_04.Orient_Cutscene_Intro_Start = r_to_d(1.46754)
SUnit_Rom_04.Width_Cutscene_Intro_Start = 17.7325

SUnit_Rom_05.POS_Cutscene_Intro_Start = v(-808.115,-372.341)
SUnit_Rom_05.Orient_Cutscene_Intro_Start = r_to_d(1.49525)
SUnit_Rom_05.Width_Cutscene_Intro_Start = 37.5533

SUnit_Rom_06.POS_Cutscene_Intro_Start = v(-824.455,-361.897)
SUnit_Rom_06.Orient_Cutscene_Intro_Start = r_to_d(1.56945)
SUnit_Rom_06.Width_Cutscene_Intro_Start = 16.0053

SUnit_Rom_07.POS_Cutscene_Intro_Start = v(-824.227,-380.661)
SUnit_Rom_07.Orient_Cutscene_Intro_Start = r_to_d(1.56667)
SUnit_Rom_07.Width_Cutscene_Intro_Start = 16.0402

SUnit_Rom_08.POS_Cutscene_Intro_Start = v(-840.323,-362.361)
SUnit_Rom_08.Orient_Cutscene_Intro_Start = r_to_d(1.54587)
SUnit_Rom_08.Width_Cutscene_Intro_Start = 15.9829

SUnit_Rom_09.POS_Cutscene_Intro_Start = v(-839.763,-381.071)
SUnit_Rom_09.Orient_Cutscene_Intro_Start = r_to_d(1.54501)
SUnit_Rom_09.Width_Cutscene_Intro_Start = 15.9886

SUnit_Rom_10.POS_Cutscene_Intro_Start = v(-854.808,-362.475)
SUnit_Rom_10.Orient_Cutscene_Intro_Start = r_to_d(1.56313)
SUnit_Rom_10.Width_Cutscene_Intro_Start = 15.9509

SUnit_Rom_11.POS_Cutscene_Intro_Start = v(-854.589,-381.239)
SUnit_Rom_11.Orient_Cutscene_Intro_Start = r_to_d(1.56015)
SUnit_Rom_11.Width_Cutscene_Intro_Start = 15.9747

SUnit_Rom_12.POS_Cutscene_Intro_Start = v(-868.98,-362.167)
SUnit_Rom_12.Orient_Cutscene_Intro_Start = r_to_d(1.57904)
SUnit_Rom_12.Width_Cutscene_Intro_Start = 15.897

SUnit_Rom_13.POS_Cutscene_Intro_Start = v(-869.101,-381.024)
SUnit_Rom_13.Orient_Cutscene_Intro_Start = r_to_d(1.5847)
SUnit_Rom_13.Width_Cutscene_Intro_Start = 15.9857

SUnit_Rom_14.POS_Cutscene_Intro_Start = v(-882.085,-381.236)
SUnit_Rom_14.Orient_Cutscene_Intro_Start = r_to_d(1.57607)
SUnit_Rom_14.Width_Cutscene_Intro_Start = 16.0341

SUnit_Rom_15.POS_Cutscene_Intro_Start = v(-882.049,-362.449)
SUnit_Rom_15.Orient_Cutscene_Intro_Start = r_to_d(1.57281)
SUnit_Rom_15.Width_Cutscene_Intro_Start = 16.1098

SUnit_Rom_16.POS_Cutscene_Intro_Start = v(-898.191,-371.395)
SUnit_Rom_16.Orient_Cutscene_Intro_Start = r_to_d(1.58853)
SUnit_Rom_16.Width_Cutscene_Intro_Start = 35.8154

SUnit_Rom_17.POS_Cutscene_Intro_Start = v(-915.195,-371.208)
SUnit_Rom_17.Orient_Cutscene_Intro_Start = r_to_d(1.56562)
SUnit_Rom_17.Width_Cutscene_Intro_Start = 35.4453

SUnit_Rom_18.POS_Cutscene_Intro_Start = v(-930.772,-371.268)
SUnit_Rom_18.Orient_Cutscene_Intro_Start = r_to_d(1.56706)
SUnit_Rom_18.Width_Cutscene_Intro_Start = 36.0663


function Teleport_Rom_Army_Cutscene_Intro_Start()
	for i = 1, #SUnits_Rom_All do
		local current_sunit = SUnits_Rom_All[i];
		
		current_sunit.uc:teleport_to_location(current_sunit.POS_Cutscene_Intro_Start, current_sunit.Orient_Cutscene_Intro_Start, current_sunit.Width_Cutscene_Intro_Start);
	end;
end;


function Move_Rom_Army_Cutscene_Intro_Start()
	for i = 1, #SUnits_Rom_All do
		local current_sunit = SUnits_Rom_All[i];
		
		current_sunit.uc:goto_location(v(-562, -343));
	end;
end;



function Teleport_Mac_Army_Cutscene_Intro_Walkon_01()
	SUnit_Mac_11.uc:teleport_to_location(v(697.7, -17.70), r_to_d(-1.88), 19.11);
	SUnit_Mac_12.uc:teleport_to_location(v(691.3, 3.24), r_to_d(-1.88), 18.16);
end;

function Move_Mac_Army_Cutscene_Intro_Walkon_01()
	SUnit_Mac_11:move_to_position_offset(0, 100);
	SUnit_Mac_12:move_to_position_offset(0, 100);
end;


function Teleport_Rom_Army_Cutscene_Intro_Skirmish_01()
	SUnit_Rom_16.uc:teleport_to_location(v(156.5, -263.6), r_to_d(1.48), 35.8);
	SUnit_Rom_17.uc:teleport_to_location(v(136.0, -237.6), r_to_d(1.37), 34.0);
	SUnit_Rom_18.uc:teleport_to_location(v(199.92, -242.7), r_to_d(1.40), 46.4);
	
	SUnit_Rom_16.uc:set_invincible(true);
	SUnit_Rom_17.uc:set_invincible(true);
	SUnit_Rom_18.uc:set_invincible(true);
	
	SUnit_Rom_16.uc:fire_at_will(false);
	SUnit_Rom_17.uc:fire_at_will(false);
	SUnit_Rom_18.uc:fire_at_will(false);
end;

function Move_Rom_Army_Cutscene_Intro_Skirmish_01()
	SUnit_Rom_16.uc:goto_location_angle_width(v(216.3, -267.5), r_to_d(1.25), 35.8, true);
	SUnit_Rom_17.uc:goto_location_angle_width(v(204.5, -209.2), r_to_d(1.28), 34.0, true);
end;


function Teleport_Mac_Army_Cutscene_Intro_Skirmish_01()
	SUnit_Mac_17.uc:teleport_to_location(v(275, -236), r_to_d(4.71), 70);
	SUnit_Mac_18.uc:teleport_to_location(v(340, -193), r_to_d(-1.57), 40);
	
	SUnit_Mac_17.uc:set_invincible(true);
	SUnit_Mac_18.uc:set_invincible(true);
	
	SUnit_Mac_17.uc:fire_at_will(false);
	SUnit_Mac_18.uc:fire_at_will(false);
	
	SUnit_Mac_11.uc:teleport_to_location(v(363, -252), r_to_d(-1.43), 23.45);
	SUnit_Mac_12.uc:teleport_to_location(v(369.7, -195.5), r_to_d(-1.41), 24.6);
	SUnit_Mac_13.uc:teleport_to_location(v(381.0, -155.5), r_to_d(-1.82), 27.6);
	SUnit_Mac_14.uc:teleport_to_location(v(370.4, -105.7), r_to_d(-1.55), 26.9);
end;


function Move_Mac_Army_Cutscene_Intro_Skirmish_01(should_run)
	local should_run = should_run or false;

	SUnit_Mac_18.uc:goto_location(v(285, -200), should_run);
	
	SUnit_Mac_11.uc:goto_location(v(300, -251), should_run);
	SUnit_Mac_12.uc:goto_location(v(285, -200), should_run);
	SUnit_Mac_13.uc:goto_location(v(285, -200), should_run);
	SUnit_Mac_14.uc:goto_location(v(285, -200), should_run);
end;


function Teleport_Rom_Army_Cutscene_Intro_Walkon_02()
	SUnit_Rom_01.uc:teleport_to_location(v(-231.1, -302.5), r_to_d(1.56), 15.3);
	SUnit_Rom_02.uc:teleport_to_location(v(-204.7, -285.1), r_to_d(1.50), 17.4);
	SUnit_Rom_03.uc:teleport_to_location(v(-191.2, -263.0), r_to_d(1.51), 21.9);
	SUnit_Rom_04.uc:teleport_to_location(v(-202.1, -342.2), r_to_d(1.48), 17.0);
	SUnit_Rom_05.uc:teleport_to_location(v(-211.7, -315.4), r_to_d(1.49), 30.4);
	SUnit_Rom_06.uc:teleport_to_location(v(-179.1, -348.3), r_to_d(1.50), 16.2);
	SUnit_Rom_07.uc:teleport_to_location(v(-166.3, -270.9), r_to_d(1.51), 14.7);
	SUnit_Rom_08.uc:teleport_to_location(v(-172.4, -251.3), r_to_d(1.49), 17.4);
	SUnit_Rom_09.uc:teleport_to_location(v(-183.8, -320.0), r_to_d(1.49), 22.4);
	SUnit_Rom_10.uc:teleport_to_location(v(-168.7, -227.3), r_to_d(1.49), 14.1);
	SUnit_Rom_11.uc:teleport_to_location(v(-173.1, -288.5), r_to_d(1.52), 11.5);
	SUnit_Rom_12.uc:teleport_to_location(v(-176.3, -301.0), r_to_d(1.52), 11.8);
	SUnit_Rom_13.uc:teleport_to_location(v(-197.2, -238.6), r_to_d(1.46), 14.2);
	SUnit_Rom_14.uc:teleport_to_location(v(-191.7, -216.7), r_to_d(1.49), 14.9);
	SUnit_Rom_15.uc:teleport_to_location(v(-212.9, -218.5), r_to_d(1.48), 11.8);
end;


function Move_Rom_Army_Cutscene_Intro_Walkon_02()
	SUnit_Rom_01:move_to_position_offset(0, 100);
	SUnit_Rom_02:move_to_position_offset(0, 100);
	SUnit_Rom_03:move_to_position_offset(0, 100);
	SUnit_Rom_04:move_to_position_offset(0, 100);
	SUnit_Rom_05:move_to_position_offset(0, 100);
	
	SUnit_Rom_06:move_to_position_offset(0, 100, true);
	SUnit_Rom_07:move_to_position_offset(0, 100, true);
	SUnit_Rom_08:move_to_position_offset(0, 100, true);
	SUnit_Rom_09:move_to_position_offset(0, 100, true);
	SUnit_Rom_10:move_to_position_offset(0, 100, true);
	SUnit_Rom_11:move_to_position_offset(0, 100, true);
	SUnit_Rom_12:move_to_position_offset(0, 100, true);
	SUnit_Rom_13:move_to_position_offset(0, 100, true);
	SUnit_Rom_14:move_to_position_offset(0, 100, true);
	SUnit_Rom_15:move_to_position_offset(0, 100, true);
end;


function Teleport_Mac_Army_Cutscene_Intro_Walkon_End()
	for i = 1, #SUnits_Mac_Main do
		local current_sunit = SUnits_Mac_Main[i];
		current_sunit:teleport_to_start_location_offset(0, -20);
	end;
end;


function Move_Mac_Army_Cutscene_Intro_Walkon_End()
	for i = 1, #SUnits_Mac_Main do
		local current_sunit = SUnits_Mac_Main[i];
		current_sunit:goto_start_location();
	end;
end;


function Teleport_Rom_Army_Cutscene_Intro_End()
	for i = 1, #SUnits_Rom_All do
		local current_sunit = SUnits_Rom_All[i];
		
		current_sunit:teleport_to_start_location();
	end;
end;


function Reset_Rom_Army_Cutscene_Intro_End()
	for i = 1, #SUnits_Rom_All do
		local current_sunit = SUnits_Rom_All[i];
		
		current_sunit.uc:fire_at_will(true);
		current_sunit.uc:set_invincible(false);
		
		refill_ammo(current_sunit.unit, 1);
		current_sunit.uc:change_fatigue_amount(0.001);
		
		current_sunit.uc:set_always_visible_to_all(false);
		current_sunit.uc:set_invisible_to_all(false);
	end;
end;


function Teleport_Mac_Army_Cutscene_Intro_End()
	for i = 1, #SUnits_Mac_Main do
		local current_sunit = SUnits_Mac_Main[i];
		
		current_sunit:teleport_to_start_location();
	end;
end;


function Reset_Mac_Army_Cutscene_Intro_End()
	for i = 1, #SUnits_Mac_Main do
		local current_sunit = SUnits_Mac_Main[i];
				
		current_sunit.uc:fire_at_will(true);
		current_sunit.uc:set_invincible(false);
		
		refill_ammo(current_sunit.unit, 1);
		current_sunit.uc:change_fatigue_amount(0.01);
		
		current_sunit.uc:set_always_visible_to_all(false);
		current_sunit.uc:set_invisible_to_all(false);
	end;
end;
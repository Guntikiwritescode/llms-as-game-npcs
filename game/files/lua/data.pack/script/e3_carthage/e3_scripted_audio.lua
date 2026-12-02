
BOOL_Scripted_Audio_Enabled = false;

SFX_Test_01 = new_sfx("Beach_assault_02");
SFX_Test_02 = new_sfx("Archers_on_the_walls_05");
SFX_Test_03 = new_sfx("Beach_assault_03");


function Start_Audio_Call_And_Response_Test()
	if BOOL_Scripted_Audio_Enabled then	
		bm:out("Start_Audio_Call_And_Response_Test");
		
		bm:watch(
			function()
				return cam:position():distance(SUnit_Rom_Main_01.unit:position()) < 20
			end,
			1000,
			function()
				Play_Audio_Call_And_Response_Test()
			end,
			"Audio_Call_And_Response_Test"
		);	
	end;
end;



function Stop_Audio_Call_And_Response_Test()
	bm:remove_process("Audio_Call_And_Response_Test");
end;



function Play_Audio_Call_And_Response_Test()
	bm:out("Audio Call")
	play_sound(SUnit_Rom_Main_01.unit:position(),SFX_Test_01)
				
	bm:callback(
		function()
			bm:out("Audio Response")
			play_sound(SUnit_Rom_Main_01.unit:position(),SFX_Test_02)
		end,
		500
	);
				
	bm:callback(
		function()
			bm:out("Audio Response 2")
			play_sound(SUnit_Rom_Main_01.unit:position(),SFX_Test_03)
		end,
		900
	);
end;
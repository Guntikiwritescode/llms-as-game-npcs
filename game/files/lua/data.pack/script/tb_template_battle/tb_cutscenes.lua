


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CUTSCENES SCRIPT
--
--	Declare intro and other cutscenes
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------


Cutscene_Intro = cutscene:new(
	"Cutscene_Intro", 							-- unique string name for cutscene
	UC_Rom_01_All, 								-- unitcontroller over player's army
	1000, 										-- duration of cutscene in ms
	function() Start_Battle() end 				-- what to call when cutscene is finished
);


function Play_Cutscene_Intro()

	--Cutscene_Intro:action(function() cam:fade(false, 0.5) end, 0);
	--Cutscene_Intro:action(function() cam:move_to(v(-156.7, 20.7, -682.8), v(-150, 21.1, -744.9), 0, true, 25) end, 2000);
	
	Cutscene_Intro:start();
end;




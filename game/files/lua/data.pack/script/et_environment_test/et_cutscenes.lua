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
	UC_Egy_01_All, 								-- unitcontroller over player's army
	1000, 										-- duration of cutscene in ms
	function() Start_Battle() end 				-- what to call when cutscene is finished
);


--Cutscene_Intro:set_debug();


function Play_Cutscene_Intro()
	
	Cutscene_Intro:start();
end;
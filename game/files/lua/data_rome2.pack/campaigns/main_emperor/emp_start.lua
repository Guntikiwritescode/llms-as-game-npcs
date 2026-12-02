
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CAMPAIGN SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------


-- play intro movie
cm:register_ui_created_callback(
	function()
		if cm:is_new_game() then
			output("Playing intro movie"); 
			cm:register_movies("RomeII/imp_aug_intro");
		end;
	end
);


-- camera extents
cm:set_default_zoom_limit(1.1, 0.65);


-- put stuff that needs to be started regardless of the faction being played here
function start_game_all_factions()
	output("start_game_all_factions() called");
	
	
end;


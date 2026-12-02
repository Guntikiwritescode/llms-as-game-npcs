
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
			--output("Playing intro movie"); 
			cm:register_movies("RomeII/wrath_of_sparta_intro");
		end;
	end
);


-- camera extents
cm:set_default_zoom_limit(1.1, 0.65);


-- put stuff that needs to be started regardless of the faction being played here
function start_game_all_factions()
	output("start_game_all_factions() called for the pelloponesia war");

	--Persian does not go to war
	impose_callias_peace();
	
	--Persian Escalation
	add_imperium_listener();
	add_war_listener();
	add_persia_siege_listener();
	add_time_listener();

	--Diplomatic Penalty for owining capitals
	add_introduction_message_listener();
	get_capital_ownership_at_start();
	add_capital_occupied_listener();
	add_expire_effect_listener();

	--Season messages
	add_season_listener();

end;


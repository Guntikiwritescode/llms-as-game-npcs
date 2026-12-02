

BOOL_should_attach_season_listener = true;

function add_season_listener()
	if not BOOL_should_attach_season_listener then 
		return
	end

	output("Attaching season listener");
	cm:add_listener(
	                "season_messager", -- a name for the listener, used to cancel it later
	                "FactionTurnStart", -- the event to listen for 
	                function(context) return context:faction():name() == local_faction end, -- this is a condition to listen for – it means this listener will only fire when the subject faction is local_faction, which is the player (this is set in scripting.lua)
	                function() 
	                	--output("I made a match the turn is " .. cm:model():turn_number())
	                	show_season_message(); end, -- calls the function local_faction_has_levelled_up() when the condition is positive
	                true -- persistent flag – this listener will continue to listen after it’s made a positive match
	)

end

function  show_season_message()
	--Summer
	if cm:model():turn_number() == 3 then 
		cm:show_message_event("custom_event_8", 202,213);
	--Autumn
	elseif cm:model():turn_number() == 6 then 
		cm:show_message_event("custom_event_5", 202,213);
	--Winter
	elseif cm:model():turn_number() == 9 then 
		cm:show_message_event("custom_event_6", 202,213);
	--Spring
	elseif cm:model():turn_number() == 12 then 
		cm:show_message_event("custom_event_7", 202,213);
		BOOL_should_attach_season_listener =false;
		cm:remove_listener("season_messager");
	end
end


cm:register_saving_game_callback(
	function(context)
		cm:save_value("BOOL_should_attach_season_listener", BOOL_should_attach_season_listener, context);
	end

)

cm:register_loading_game_callback(
	function(context)
		BOOL_should_attach_season_listener = cm:load_value("BOOL_should_attach_season_listener", true, context);
	end
);

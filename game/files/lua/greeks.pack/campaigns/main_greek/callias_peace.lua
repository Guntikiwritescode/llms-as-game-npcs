persian_faction_str = "pel_persia";
BOOL_War_Listener_Active = true;

function add_war_listener()
	--If the listener has already performed its duty abort
	if not BOOL_War_Listener_Active then
		return
	end
	output("Attaching war listener")
	cm:add_listener(
	                "player_declares_war_listener", -- a name for the listener, used to cancel it later
	                "FactionLeaderDeclaresWar", -- the event to listen for
	                function(context) return cm:model():world():faction_by_key(persian_faction_str):started_war_this_turn() == true end, -- this is a condition to listen for – it means this listener will only fire when the subject faction is local_faction, which is the player (this is set in scripting.lua)
	                function() break_callias_peace() end, -- calls the function local_faction_has_levelled_up() when the condition is positive
	                false -- persistent flag – this listener will continue to listen after it’s made a positive match
	)
end


function impose_callias_peace() 
	local faction_list = cm:model():world():faction_list();
	output("I am imposing callias peace")
	for i = 0, faction_list:num_items() - 1 do
		if (faction_list:item_at(i):name() ~= persian_faction_str ) then
				--output("I am imposing callias peace between ".. persian_faction_str .. " and "..faction_list:item_at(i):name());
				if ( faction_list:item_at(i):is_human() == true ) then
					cm:force_diplomacy(persian_faction_str, faction_list:item_at(i):name() , "war", false, true);
				else	
					cm:force_diplomacy(persian_faction_str, faction_list:item_at(i):name() , "war", false, true);
					cm:force_diplomacy(faction_list:item_at(i):name(), persian_faction_str , "war", false, true);
				end 
		end
	end
end

function break_callias_peace() 
	output("I am breaking  callias peace")
	local faction_list = cm:model():world():faction_list();

	for  i = 0, faction_list:num_items() - 1  do 
		if (faction_list:item_at(i):name() ~= persian_faction_str and faction_list:item_at(i):is_human() ~= true ) then
			--output("I am breaking peace between ".. persian_faction_str .. " and "..faction_list:item_at(i):name());
				if ( faction_list:item_at(i):is_human() == true ) then
					cm:force_diplomacy(persian_faction_str, faction_list:item_at(i):name() , "war", true , true);
				else	
					cm:force_diplomacy(persian_faction_str, faction_list:item_at(i):name() , "war", true , true);
					cm:force_diplomacy(faction_list:item_at(i):name(), persian_faction_str , "war", true , true);
				end 
		end 
	end
	BOOL_War_Listener_Active = false;
end 

function persians_become_enemies () 
	output("they are becoming bitter enemies");
	cm:cai_strategic_stance_manager_block_all_stances_but_that_specified_towards_target_faction(persian_faction_str, local_faction, "CAI_STRATEGIC_STANCE_BITTER_ENEMIES");
    cm:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction(persian_faction_str, local_faction, "CAI_STRATEGIC_STANCE_BITTER_ENEMIES");
    cm:force_declare_war(persian_faction_str,local_faction);
end 


cm:register_saving_game_callback(
	function(context)
		cm:save_value("BOOL_War_Listener_Active", BOOL_War_Listener_Active, context);
	end

)

cm:register_loading_game_callback(
	function(context)
		BOOL_War_Listener_Active = cm:load_value("BOOL_War_Listener_Active", true, context);
	end
);

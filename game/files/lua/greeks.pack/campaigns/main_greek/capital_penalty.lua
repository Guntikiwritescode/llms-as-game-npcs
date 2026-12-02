
INT_Turn_of_Taking_Athens = 0;
INT_Expire_Effect_Turn = 0; 
BOOL_should_expire = false; 

turn_range = 10;


ATHENS = "pel_attike_athenai";
SPARTA = "pel_lakedaimon_sparta";
THEBAI = "pel_boiotia_thebai";
KORINTHOS = "pel_argolis_korinthos";

normal_owner ={ [ATHENS] = "pel_athenai",
				[SPARTA] = "pel_sparta",
				[THEBAI] = "pel_boiotia",
				[KORINTHOS] = "pel_korinthos"
				}


penalty = 	{ 	[ATHENS] = "pel_athenai_diplomacy_penalty",
				[SPARTA] = "pel_sparta_diplomacy_penalty",
				[THEBAI] = "pel_boiotia_diplomacy_penalty",
				[KORINTHOS]  = "pel_korinthos_diplomacy_penalty"
			}

pel_league = { 	"pel_sparta",
				"pel_boiotia",
				"pel_korinthos",
				"pel_elis"
			}

current_owner= {};


function add_introduction_message_listener()

	output("Attaching introduction message Listener")
	cm:add_listener(
	                "introduction_message_listener", -- a name for the listener, used to cancel it later
	                "FactionTurnStart", -- the event to listen for 
	                function(context) return cm:model():turn_number() == 2 end, -- this is a condition to listen for – it means this listener will only fire when the subject faction is local_faction, which is the player (this is set in scripting.lua)
	                function() show_introduction_message() end, -- calls the function local_faction_has_levelled_up() when the condition is positive
	                false-- persistent flag – this listener will continue to listen after it’s made a positive match
	)
end


function show_introduction_message()
	output("Turn number is ".. cm:model():turn_number());
	cm:show_message_event("custom_event_2", 202,213);
end


function get_capital_ownership_at_start()
	local region_manager = cm:model():world():region_manager();

	current_owner[ATHENS] 	= region_manager:region_by_key(ATHENS):owning_faction():name();
	current_owner[SPARTA] 	= region_manager:region_by_key(SPARTA):owning_faction():name();
	current_owner[THEBAI]	= region_manager:region_by_key(THEBAI):owning_faction():name();
	current_owner[KORINTHOS]= region_manager:region_by_key(KORINTHOS):owning_faction():name();

end 

function add_capital_occupied_listener()

	output("Attaching capital occupied listener ")
	cm:add_listener(
	                "capital_occupied_listener", -- a name for the listener, used to cancel it later
	                "GarrisonOccupiedEvent", -- the event to listen for
	                function(context) return is_capital(context); end, -- this is a condition to listen for – it means this listener will only fire when the subject faction is local_faction, which is the player (this is set in scripting.lua)
	                function(context)  modify_diplomacy(context); end, -- calls the function local_faction_has_levelled_up() when the condition is positive
	                true -- persistent flag – this listener will continue to listen after it’s made a positive match
	)
end

function is_capital(context)
	local region_name = context:garrison_residence():region():name();
	--output("region name is " .. region_name)
	if ( region_name == ATHENS or  region_name == THEBAI or region_name == SPARTA or region_name == KORINTHOS ) then
		--output("I am true");
		return true; 
	else 
		--output("I am false");
		return false;
	end
end

function modify_diplomacy(context)

	local region_name = context:garrison_residence():region():name();
	local attacker = context:garrison_residence():faction():name();
	local new_owner = context:garrison_residence():region():owning_faction():name();
	output("Attacker is ".. attacker);
	output("Region is ".. region_name);
	output("Old owner is ".. current_owner[region_name]);
	output("normal owner is ".. normal_owner[region_name]);

	if region_name == ATHENS and attacker ~= normal_owner[ATHENS] then
		output("modify_diplomacy for " .. attacker .. ". ATHENS IS CAPTURED")
		forcefully_remove_effect();
		INT_Turn_of_Taking_Athens = cm:model():turn_number();
		INT_Expire_Effect_Turn = INT_Turn_of_Taking_Athens + turn_range; 
		dismantle_pel_alliance(attacker)
		BOOL_should_expire = true;
	end

	if region_name == ATHENS and attacker == normal_owner[ATHENS] then 
		output("ATHENS IS RECAPTURED. Time to remove the effects. ")
		forcefully_remove_effect();
	end 

	if attacker == normal_owner[region_name] then 
		cm:remove_effect_bundle(penalty[region_name], current_owner[region_name]);
		output("They are reclaiming their capital!");
		--just remove the effect from the guy who had the capital 
	elseif current_owner[region_name] == normal_owner[region_name] then 
		show_capture_message(attacker, region_name);
		output("They are loosing their capital!");
		cm:apply_effect_bundle(penalty[region_name], new_owner, -1);
		--just apply the effect to the guy who is taking the capital
	else
		show_capture_message(attacker, region_name);
		cm:apply_effect_bundle(penalty[region_name], new_owner, -1);
		cm:remove_effect_bundle(penalty[region_name], current_owner[region_name]);
		output("New turn of events!!");
		--do both
	end
	current_owner[region_name] = new_owner;
end

function  dismantle_pel_alliance(attacker)
		output("the attacker is " .. attacker .. "for dismantilng the alliance");
		for i,faction_1 in pairs(pel_league) do
			for i,faction_2 in pairs(pel_league) do
				if (faction_1 ~= faction_2 ) then
					--output("the attacker is " .. attacker .." faction 2 is " .. faction_2);
					if ( faction_2 == attacker ) then
						output("Faction 1 is " .. faction_1 .. " and faction_2 is ".. faction_2 .. " I am making them bitter enemies" );
						scripting.game_interface:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction(faction_1, faction_2, "CAI_STRATEGIC_STANCE_BITTER_ENEMIES");
					else 
						output("Faction 1 is " .. faction_1 .. " and faction_2 is ".. faction_2 .. " I am making them unfriendly" );
						scripting.game_interface:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction(faction_1, faction_2, "CAI_STRATEGIC_STANCE_VERY_UNFRIENDLY");
					end
				end
			end 
		end

		--friends with Athens
		for i,faction_1 in pairs(pel_league) do
			if ( cm:model():world():faction_by_key(faction_1):is_human() == false ) then 
				output("I am making ".. faction_1 .. " friends with Athens ");
				scripting.game_interface:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction(faction_1, "pel_athenai", "CAI_STRATEGIC_STANCE_FRIENDLY");
				scripting.game_interface:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction("pel_athenai", faction_1, "CAI_STRATEGIC_STANCE_FRIENDLY");
			end
		end
end


function add_expire_effect_listener()

	output("Attaching expire effect listener")
	cm:add_listener(
	                "expire_force_effect", -- a name for the listener, used to cancel it later
	                "FactionTurnEnd", -- the event to listen for
	                function(context)
	                	return context:faction():name() == local_faction 
	                end, 
	                function() expire_effect()  end, -- calls the function local_faction_has_levelled_up() when the condition is positive
	                true-- persistent flag – this listener will continue to listen after it’s made a positive match
	)
end


function  expire_effect()
	if ( BOOL_should_expire ) then 
		output("turn is " ..cm:model():turn_number() );
		output("expires in " ..INT_Expire_Effect_Turn );
		if ( cm:model():turn_number() > INT_Expire_Effect_Turn ) then 
			--cm:remove_listener("expire_force_effect");
			output("effect expired!!");
			for i,faction_1 in pairs(pel_league) do
				for i,faction_2 in pairs(pel_league) do
					cm:cai_strategic_stance_manager_clear_all_promotions_between_factions(faction_1, faction_2);
				end
			end
		end
	end
end

function forcefully_remove_effect()
	output("EXPIRING PREVIOUS EFFECTS");
	--cm:remove_listener("expire_force_effect");
	BOOL_should_expire = false; 
	INT_Turn_of_Taking_Athens = 0;
	INT_Expire_Effect_Turn = 0;
	for i,faction_1 in pairs(pel_league) do
		for i,faction_2 in pairs(pel_league) do
			cm:cai_strategic_stance_manager_clear_all_promotions_between_factions(faction_1, faction_2);
		end
	end
end

function show_capture_message (attacker, region_name)
	local attack_faction = cm:model():world():faction_by_key(attacker);
	if attack_faction:is_human() then
		output("This is the attacker ".. attack_faction:name());
		if attack_faction:name() == "pel_athenai" then
			if (region_name == THEBAI) then
				cm:show_message_event("custom_event_4", 183,234);
			end
			if (region_name == SPARTA) then 
				cm:show_message_event("custom_event_4", 155,160);
			end
			if (region_name == KORINTHOS ) then 
				cm:show_message_event("custom_event_4", 167,208);
			end
			if (region_name == ATHENS ) then 
				cm:show_message_event("custom_event_4", 202,213);
			end
		elseif attack_faction:name() == "pel_sparta" or "pel_korinthos" or "pel_boiotia" then
			if (region_name == THEBAI) then
				cm:show_message_event("custom_event_3", 183,234);
			end
			if (region_name == SPARTA) then 
				cm:show_message_event("custom_event_3", 155,160);
			end
			if (region_name == KORINTHOS ) then 
				cm:show_message_event("custom_event_3", 167,208);
			end
			if (region_name == ATHENS ) then 
				cm:show_message_event("custom_event_3", 202,213);
			end
		end
	end  
end


cm:register_saving_game_callback(
	function(context)
		cm:save_value("INT_Turn_of_Taking_Athens", INT_Turn_of_Taking_Athens, context);
	end

)

cm:register_loading_game_callback(
	function(context)
		INT_Turn_of_Taking_Athens = cm:load_value("INT_Turn_of_Taking_Athens", 0, context);
	end
);

cm:register_saving_game_callback(
	function(context)
		cm:save_value("INT_Expire_Effect_Turn", INT_Expire_Effect_Turn, context);
	end

)

cm:register_loading_game_callback(
	function(context)
	INT_Expire_Effect_Turn = cm:load_value("INT_Expire_Effect_Turn", 0, context);
	end
);


cm:register_saving_game_callback(
	function(context)
		cm:save_value("BOOL_should_expire", BOOL_should_expire, context);
	end

)

cm:register_loading_game_callback(
	function(context)
		BOOL_should_expire = cm:load_value("BOOL_should_expire", false, context);
	end
);




-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	TURN START
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

BOOL_Is_Players_Turn = false;


-- Everything except Roman first turn
eh:add_listener(
	"rome_turn_start",
	"FactionBeginTurnPhaseNormal",
	true,
	function(context)
		output("FactionBeginTurnPhaseNormal event has occurred, faction is " .. tostring(context:faction():name()));
		Turn_Start(context) 
	end,
	true
);


function Turn_Start(context)
	local faction = context:faction();
	local factionname = faction:name();
		
	BOOL_Is_Players_Turn = false;
	
	if factionname == "pro_rome" then
		Roman_Turn_Start();
	elseif factionname == "pro_samnites" then
		Samnite_Turn_Start(context);
	elseif factionname == "pro_gaul" then
		Gaul_Turn_Start(context);
	elseif factionname == "pro_greek_cities" then
		-- Greek_Cities_Turn_Start(context);
	elseif factionname == "rebels" then
		Rebels_Turn_Start(context);
	end;
end;











-------------------------------------------------------
-------------------------------------------------------
--	SAMNITE TURN START
-------------------------------------------------------
-------------------------------------------------------


function Samnite_Turn_Start(context)
	output("Samnite_Turn_Start() called");

	if BOOL_Should_Zero_Buxentum_Defenders_AP then
		-- scripting.game_interface:zero_action_points(Sam_Army_01);
	end;
	if BOOL_Should_Zero_Malventum_Defenders_AP then
		-- scripting.game_interface:zero_action_points(Sam_Army_03);
	end;
end;





-------------------------------------------------------
-------------------------------------------------------
--	GAUL TURN START
-------------------------------------------------------
-------------------------------------------------------

function Gaul_Turn_Start(context)
	output("Gaul_Turn_Start() called");

	Allow_Gauls_To_Declare_War_If_Appropriate();
end;


BOOL_Gauls_Set_Up_To_Declare_War = false;

function Allow_Gauls_To_Declare_War_If_Appropriate()
	if BOOL_Gauls_Should_Declare_War and not BOOL_Gauls_Set_Up_To_Declare_War then
		BOOL_Gauls_Set_Up_To_Declare_War = true;
		
		output("Coercing Gauls to declare war on player");
		
		eh:add_listener(
			"gauls_declare_war",
			"FactionLeaderDeclaresWar",
			function(context) return context:character():faction():name() == "pro_gaul" end,		-- assume that this is Gaul vs Rome :o
			function() BOOL_Gauls_Have_Declared_War_During_End_Turn = true end,
			false
		);
		
		ui_state.events_panel:unlock();
		
		scripting.game_interface:force_diplomacy("pro_gaul", "pro_rome", "war", true, true);
		scripting.game_interface:force_diplomacy("pro_rome", "pro_gaul", "war", true, true);
		scripting.game_interface:force_diplomacy("pro_gaul", "pro_samnites", "alliance", true, true);
		scripting.game_interface:force_diplomacy("pro_samnites", "pro_gaul", "alliance", true, true);
		scripting.game_interface:force_declare_war("pro_gaul", "pro_rome");
	end;
end;



function Prepare_To_Issue_Gauls_Declare_War_Advice()
	add_modal_section(function() Issue_Gauls_Declare_War_Advice() end, nil, false);
end;


function Issue_Gauls_Declare_War_Advice()
	output("Issue_Gauls_Declare_War_Advice() called");
		
	-- The Gauls seek to make gains from us by allying with the Samnites? Their treachery will be their downfall, I will see it done!
	show_advice("Rom.Pro.Camp2.SI.101", true, false, 10, function() modify_advice(true, true) end);
	
	BOOL_Gauls_Have_Declared_War = true;
	
	progress_on_advice_dismissed(
		function()
			BOOL_Gauls_Have_Declared_War_During_End_Turn = false;
			next_modal_section() 
		end
	);
end;



-------------------------------------------------------
-------------------------------------------------------
--	REBEL TURN START
-------------------------------------------------------
-------------------------------------------------------

function Rebels_Turn_Start(context)
	output("Rebels_Turn_Start() called");
	
	if BOOL_Rebels_Should_Attack_Velitrae then
		BOOL_Rebels_Should_Attack_Velitrae = false;
		
		-- order the rebel army in Velitrae to attack Velitrae itself
		scripting.game_interface:attack("faction:rebels,x:63,y:166,r:5", "faction:pro_rome,x:59.5,y:173.5,r:5", true);
	end;
end;




-------------------------------------------------------
-------------------------------------------------------
--	TURN END
-------------------------------------------------------
-------------------------------------------------------

-- to stop the game autosaving itself
eh:add_listener(
	"end_turn_button_listener",
	"ComponentLClickUp",
	function(context) return context.string == "button_end_turn" end,
	function(context) ui_state.saving:lock() end,
	true
);



eh:add_listener(
	"faction_turn_end",
	"FactionTurnEnd",
	function(context) return context:faction():name() == "pro_rome" end,
	function(context) Player_Has_Ended_Turn() end,
	true
);


function Player_Has_Ended_Turn()
	output("Player_Has_Ended_Turn() called");
	
	BOOL_Is_Players_Turn = false;
	
	ui_state.events_panel:lock();
	ui_state.events_rollout:lock();
	
	Remove_Campaign_End_Advice();
end;



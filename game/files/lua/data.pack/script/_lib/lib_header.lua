
out.ting("***");
out.ting("***");
out.ting("***");

if __game_mode == __lib_type_battle then
	out.ting("Lib_Header.lua :: script libraries reloaded in battle configuration");
	
elseif __game_mode == __lib_type_campaign then
	out.ting("Lib_Header.lua :: script libraries reloaded in campaign configuration");
	
elseif __game_mode == __lib_type_frontend then
	out.ting("Lib_Header.lua :: script libraries reloaded in frontend configuration");

end;

-- set up the random seed
math.randomseed(os.time() + os.clock() * 1000);
math.random(); math.random(); math.random(); math.random(); math.random();

time_increment_ms = 100;

TYPE_TIMER_MANAGER = "timer_manager";
TYPE_BATTLE_MANAGER = "battle_manager";
TYPE_ITERATOR = "iterator";
TYPE_CUTSCENE_MANAGER = "cutscene_manager";
TYPE_CONVEX_AREA = "convex_area";
TYPE_FIRESTORM_MANAGER = "firestorm_manager";
TYPE_SCRIPT_UNIT = "scripted_unit";
TYPE_HURT_AREA = "hurt_area";
TYPE_ZONE_MANAGER = "zone_manager";
TYPE_ZONE_CONTROLLER = "zone_controller";
TYPE_HIDING_PLACE = "hiding_place";
TYPE_TELEPORT_SQUAD = "teleport_squad";
TYPE_DECISION_POINT = "decision_point";
TYPE_ESCAPE_ROUTE = "escape_route";
TYPE_ESCAPE_MANAGER = "escape_manager";
TYPE_WAYPOINT = "waypoint";
TYPE_EVENT_HANDLER = "event_handler";
TYPE_SCRIPT_AI_PLANNER = "script_ai_planner";
TYPE_FE_HB_SEQUENCE = "fe_hb_sequence";
TYPE_UI_OVERRIDE = "ui_override";

VOLUME_TYPE_MUSIC = 0;
VOLUME_TYPE_SFX = 1;
VOLUME_TYPE_ADVISOR = 2;
VOLUME_TYPE_VO = 3;
VOLUME_TYPE_INTERFACE = 1;
VOLUME_TYPE_MOVIE = 5;
VOLUME_TYPE_VOICE_CHAT = 6;
VOLUME_TYPE_MASTER = 7;


force_require("Lib_Common");
force_require("Lib_Event_Handler");

if __game_mode == __lib_type_battle then
	-- battle libs	
	force_require("Lib_Misc_Battle");
	force_require("Lib_Timer_Manager");
	force_require("Lib_Battlemanager");
	force_require("Lib_Script_Unit");
	force_require("Lib_Convex_Area");
	force_require("Lib_Cutscenes");
	force_require("Lib_Objectives");
	force_require("Lib_Patrol_Manager");
	force_require("Lib_Script_AI_Planner");
	force_require("Lib_Zone_Manager");
	force_require("Lib_Firestorm_Manager");
	force_require("Lib_Teleport_Manager");
	force_require("Lib_Escape_Manager");
	
	
elseif __game_mode == __lib_type_campaign then
	-- campaign libs
	force_require("Lib_Misc_Campaign");
	force_require("Lib_Campaign_Cleanup");
	force_require("Lib_Objectives");
	force_require("Lib_Campaign_UI");
	
elseif __game_mode == __lib_type_frontend then
	-- frontend libs
	force_require("Lib_Timer_Manager");
	force_require("Lib_FE_Sequence");

end;

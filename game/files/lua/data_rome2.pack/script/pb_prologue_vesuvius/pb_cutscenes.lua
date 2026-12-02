


-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CUTSCENES SCRIPT
--
--	Declare intro and other cutscenes
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

POS_Cam_Start = v(-178.1, 379.9, 180.2);
Targ_Cam_Start = v(-127.6, 348.7, 121.5);

BOOL_Advisor_Dismiss_Button_Hidden = false;

Cutscene_Intro = cutscene:new(
	"Cutscene_Intro", 							-- unique string name for cutscene
	UC_Rom_01_All, 								-- unitcontroller over player's army
	18000, 										-- duration of cutscene in ms
	function()									-- what to call when cutscene is finished
		if BOOL_Advisor_Dismiss_Button_Hidden then
			Show_Advisor_Dismiss_Button(true);
		end;
		Cutscene_Intro_Finished(); 
	end
);

Cutscene_Intro:set_skip_camera(POS_Cam_Start, Targ_Cam_Start);
Cutscene_Intro:set_skippable(true, function() Cutscene_Intro_Skipped() end);
Cutscene_Intro:set_close_advisor_on_end(false);
Cutscene_Intro:set_wait_for_advisor_on_end(false);

BOOL_Silanus_Intro_Response_Issued = false;

function Play_Cutscene_Intro()
	Cutscene_Intro:action(function() cam:fade(false, 1) end, 0);
	Cutscene_Intro:action(function() cam:move_to(v(-644.9, 434.5, -200.2), v(-772.5, 462.7, -282.7), 0, true, 40) end, 0);
	Cutscene_Intro:action(function() cam:move_to(POS_Cam_Start, Targ_Cam_Start, 18, false, 0) end, 0);
	
	-- Congratulations on your promotion, Propraetor, it was not before time. I am pleased to report that the men are ready to deploy for battle, despite the foul weather we have been dealt
	Cutscene_Intro:action(
		function()
			bm:queue_advisor("Rom.Pro.Ves.AD.001", 10000); 
			Show_Advisor_Dismiss_Button(false); 
			BOOL_Advisor_Dismiss_Button_Hidden = true; 
		end, 
		500
	);
	
	Cutscene_Intro:action(function() Cutscene_Intro:wait_for_advisor() end, 10500);
	
	Cutscene_Intro:action(function() bm:close_advisor() end, 13500);
	
	-- Good! Our camp blocks this road and while we hold this position, the enemy cannot pass. Deploy the infantry in a line facing down the valley, so that each unit covers the flank of the next. See to it.
	Cutscene_Intro:action(function() BOOL_Silanus_Intro_Response_Issued = true; Issue_Silanus_Intro_Response() end, 14000);
	
	Cutscene_Intro:start();
end;


function Issue_Silanus_Intro_Response()
	bm:queue_advisor("Rom.Pro.Ves.SI.001", 13000, false, function() Issue_Deployment_Infotext_And_Objectives() end);
end;


function Cutscene_Intro_Skipped()
	cam:fade(true, 0);
	
	if not BOOL_Silanus_Intro_Response_Issued then
		Issue_Silanus_Intro_Response();
	end;
	
	bm:callback(function() cam:fade(false, 1) end, 500);
end;












Cutscene_Skirmishers = cutscene:new(
	"Cutscene_Skirmishers",							-- unique string name for cutscene
	UC_Rom_01_All, 									-- unitcontroller over player's army
	10000, 											-- duration of cutscene in ms
	function() Cutscene_Skirmishers_End() end 		-- what to call when cutscene is finished
);


--Cutscene_Skirmishers:set_debug();
Cutscene_Skirmishers:set_do_not_end();
Cutscene_Skirmishers:set_skippable(false);
Cutscene_Skirmishers:set_post_cutscene_fade_time(0);
Cutscene_Skirmishers:set_restore_cam_time(3);
Cutscene_Skirmishers:set_restore_cam(v(-64.0, 371.2, 58.7), v(-59.5, 368.0, 54.3));
Cutscene_Skirmishers:set_intro_pan_time(5000);


function Play_Cutscene_Skirmishers()
	Cutscene_Skirmishers:action(function() cam:move_to(v(188.9, 291.1, -313.5), v(249.4, 275.4, -316.4), 5, false, 50) end, 0);
	
	-- The Samnites are sending javelins against us. They mean to disrupt our line before their infantry engage.
	Cutscene_Skirmishers:action(function() bm:stop_advisor_queue() end, 0);
	Cutscene_Skirmishers:action(function() bm:queue_advisor("Rom.Pro.Ves.AD.002", 10000); end, 0);
	
	Cutscene_Skirmishers:action(function() add_infotext("Rom.Pro.Vesuvius.Info.008", "Rom.Pro.Vesuvius.Info.009", "Rom.Pro.Vesuvius.Info.010"); end, 2000);

	Cutscene_Skirmishers:action(function() Samnite_Skirmishers_Cheer(); end, 3500);
	
	Cutscene_Skirmishers:action(function() cam:move_to(v(231.7, 278.0, -322.2), v(285.1, 260.7, -349.7), 0, true, 40) end, 6500);
	Cutscene_Skirmishers:action(function() cam:move_to(v(258.1, 270.0, -295.2), v(311.5, 252.7, -322.6), 45, true, 40) end, 6500);
	
	-- show and highlight the advisor progress button
	Cutscene_Skirmishers:action(function() UIComponent(bm:ui_component("button_newest")):SetVisible(true); end, 9000);
	Cutscene_Skirmishers:action(function() bm:highlight_component("root", "button_newest", true, false); end, 9000);
	Cutscene_Skirmishers:action(function() bm:enable_cinematic_ui(true, true, true); end, 9000);
		
	Cutscene_Skirmishers:start();
		
	eh:add_listener(
		"Cutscene_Skirmishers_Advice_Dismissed",
		"ComponentLClickUp",
		function(context) return context.string == "button_newest" end,
		function(context) bm:stop_advisor_queue(); end,
		false
	);
	
	eh:add_listener(
		"Cutscene_Skirmishers_Advice_Dismissed",
		"AdviceDismissed",
		true,
		function(context) Cutscene_Skirmishers:skip(); end,
		false
	);
end;







Cutscene_Walkon = cutscene:new(
	"Cutscene_Walkon", 								-- unique string name for cutscene
	UC_Rom_01_All, 									-- unitcontroller over player's army
	10000, 											-- duration of cutscene in ms
	function() Start_Sam_Skirmisher_Attack() end 	-- what to call when cutscene is finished
);

-- Cutscene_Walkon:set_debug();
Cutscene_Walkon:set_intro_pan_time(4000);
Cutscene_Walkon:set_post_cutscene_fade_time(0);
Cutscene_Walkon:set_do_not_end();
Cutscene_Walkon:set_skippable(false);

function Play_Cutscene_Walkon()
	Reveal_Rom_Cav();
	
	-- hide progress button
	Advice_Progress_Button:SetVisible(false);
	bm:highlight_component("root", "button_newest", false, false);
		
	Cutscene_Walkon:action(function() cam:move_to(v(-517.7, 344.9, -66.9), v(-431.7, 325.9, -68.4), 4, false, 0) end, 0);
	
	Cutscene_Walkon:action(function() bm:stop_advisor_queue() end, 0);
	
	-- We can use our cavalry to chase them off. They remain hidden from the enemy behind this hill
	Cutscene_Walkon:action(function() bm:queue_advisor("Rom.Pro.Ves.SI.003", 10000) end, 0);
	
	Cutscene_Walkon:action(function() add_infotext("Rom.Pro.Vesuvius.Info.011", "Rom.Pro.Vesuvius.Info.012", "Rom.Pro.Vesuvius.Info.013", "Rom.Pro.Vesuvius.Info.014", "Rom.Pro.Vesuvius.Info.015"); end, 2000);
	
	-- show and highlight the advisor progress button
	Cutscene_Walkon:action(function() Advice_Progress_Button:SetVisible(true); end, 9000);
	Cutscene_Walkon:action(function() bm:highlight_component("root", "button_newest", true, false); end, 9000);
	Cutscene_Walkon:action(function() bm:enable_cinematic_ui(true, true, true); end, 9000);
	
	Cutscene_Walkon:start();
	
	eh:add_listener(
		"Cutscene_Skirmishers_Advice_Dismissed",
		"ComponentLClickUp",
		function(context) return context.string == "button_newest" end,
		function(context) bm:stop_advisor_queue(); end,
		false
	);
	
	eh:add_listener(
		"Cutscene_Skirmishers_Advice_Dismissed",
		"AdviceDismissed",
		true,
		function(context) Cutscene_Walkon:skip(); end,
		false
	);
end;


function Show_Advisor_Dismiss_Button(value)
	UIComponent(bm:ui_component("button_newest")):SetVisible(value);
end;


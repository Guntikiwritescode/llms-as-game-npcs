-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	HISTORIC BATTLE FRONTEND SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------


require "lua_scripts.FE_Script_Header";
eh = event_handler:new(AddEventCallBack);
tm = timer_manager:new(Timers);
svr = ScriptedValueRegistry:new();
m_root = nil;


require "lua_scripts.frontend_hb_declarations";


----------------------------------------------
--
--	Create handle to the UI root when it's created
--
----------------------------------------------

eh:add_listener(
	"OnUICreated",
	"UICreated",
	true,
	function(context) OnUICreated(context) end,
	false
);

	
function OnUICreated(context)	
	if context then
		m_root = UIComponent(context.component);
	end;
end



----------------------------------------------
--
--	Historic battle data
--
----------------------------------------------



Historic_Battle_List = {
	"Watling_Street",
	"Teutoburg_Forest",
	"Alesia",
	"Cannae",
	"Silarus_River",
	"Carthage",
	"Zama",
	"Pharsalus",
	"Cynoscephalae",
	"Nile",
	"Raphia",
	"Carrhae",
	"Zela"
};









eh:add_listener(
	"Historic_Battle_Listener",
	"FrontendScreenTransition",
	function(context)
		out.ting("FrontendScreenTransition event has occurred, context.string is " .. tostring(context.string));
		return context.string == "historical_battles" 
	end,
	function(context) Historic_Battle_Screen_Entered() end,
	true
);


eh:add_listener(
	"ComponentCreatedListener",
	"ComponentCreated",
	function(context) return context.string == "historical_battles" end,
	function(context) out.ting("historical_battles component created!") end,
	false
);


-- historic battle screen has been entered. Check all relevant savebools, if one is true 
-- then we just came out of a battle successfully, so play the outro. Yes this is low-fi :0)
function Historic_Battle_Screen_Entered()
	out.ting("Historic_Battle_Screen_Entered() called");
	
	out.ting("SBOOL_Zela_Completed is " .. tostring(svr:LoadBool("SBOOL_Zela_Completed")));



	if svr:LoadBool("SBOOL_Alesia_Completed") then
		out.ting("Alesia has been completed!");	
		Play_Alesia_Outro();
		
	elseif svr:LoadBool("SBOOL_Cannae_Completed") then
		out.ting("Cannae has been completed!");	
		Play_Cannae_Outro();
		
	elseif svr:LoadBool("SBOOL_Carrhae_Completed") then
		out.ting("Carrhae has been completed!");
		Play_Carrhae_Outro();
		
	elseif svr:LoadBool("SBOOL_Carthage_Completed") then
		out.ting("Carthage has been completed!");
		Play_Carthage_Outro();
	
	elseif svr:LoadBool("SBOOL_Cynoscephalae_Completed") then
		out.ting("Cynoscephalae has been completed!");
		Play_Cynoscephalae_Outro();
	
	elseif svr:LoadBool("SBOOL_Nile_Completed") then
		out.ting("Nile has been completed!");
		Play_Nile_Outro();
		
	elseif svr:LoadBool("SBOOL_Pharsalus_Completed") then
		out.ting("Pharsalus has been completed!");
		Play_Pharsalus_Outro();
		
	elseif svr:LoadBool("SBOOL_Silarus_River_Completed") then
		out.ting("Silarus River has been completed!");
		Play_Silarus_River_Outro();
		
	elseif svr:LoadBool("SBOOL_Teutoburg_Forest_Completed") then
		out.ting("Teutoburg Forest has been completed!");
		Play_Teutoburg_Forest_Outro();

	elseif svr:LoadBool("SBOOL_Watling_Street_Completed") then
		out.ting("Watling Street has been completed!");
		Play_Watling_Street_Outro();
		
	elseif svr:LoadBool("SBOOL_Zama_Completed") then
		out.ting("Zama has been completed!");
		Play_Zama_Outro();
			
	elseif svr:LoadBool("SBOOL_Zela_Completed") then
		out.ting("Zela has been completed!");
		Play_Zela_Outro();
	end;
	
	svr:SaveBool("SBOOL_Alesia_Completed", false);
	svr:SaveBool("SBOOL_Cannae_Completed", false);
	svr:SaveBool("SBOOL_Carrhae_Completed", false);
	svr:SaveBool("SBOOL_Carthage_Completed", false);
	svr:SaveBool("SBOOL_Cynoscephalae_Completed", false);
	svr:SaveBool("SBOOL_Nile_Completed", false);
	svr:SaveBool("SBOOL_Pharsalus_Completed", false);
	svr:SaveBool("SBOOL_Raphia_Completed", false);
	svr:SaveBool("SBOOL_Silarus_River_Completed", false);
	svr:SaveBool("SBOOL_Teutoburg_Forest_Completed", false);
	svr:SaveBool("SBOOL_Watling_Street_Completed", false);
	svr:SaveBool("SBOOL_Zama_Completed", false);
	svr:SaveBool("SBOOL_Zela_Completed", false);
end;




function Play_Alesia_Outro()
	out.ting("Alesia has been completed!");
end;


function Play_Cannae_Outro()
	out.ting("Cannae has been completed!");
end;


function Play_Carrhae_Outro()
	out.ting("Carrhae has been completed!");
end;


function Play_Carthage_Outro()
	out.ting("Carthage has been completed!");
end;


function Play_Cynoscephalae_Outro()
	out.ting("Cynoscephalae has been completed!");
end;


function Play_Nile_Outro()
	out.ting("Nile has been completed!");
end;


function Play_Pharsalus_Outro()
	out.ting("Pharsalus has been completed!");
end;


function Play_Silarus_River_Outro()
	out.ting("Silarus River has been completed!");
end;


function Play_Teutoburg_Forest_Outro()
	out.ting("Teutoburg Forest has been completed!");
end;


function Play_Watling_Street_Outro()
	out.ting("Watling Street has been completed!");
end;


function Play_Zama_Outro()
	out.ting("Zama has been completed!");
end;


function Play_Zela_Outro()
	out.ting("Zela has been completed!");
end;





-- fade-out all interactive UI elements on the frontend 
-- prior to a historic battle sequence being shown
function Fade_Out_HB_UI(uic)
	UIComponent(uic:Find("battle_popup")):TriggerAnimation("fade_out");
	
	UIComponent(m_root:Find("sp_frame")):TriggerAnimation("fade_out");
		
	for i = 1, #Historic_Battle_List do
		UIComponent(uic:Find(Historic_Battle_List[i])):TriggerAnimation("fade_out");
	end;
end;


-- fades-in all interactive UI elements on the frontend after
-- to a historic battle outro sequence has been shown
function Fade_In_HB_UI(uic)
	UIComponent(uic:Find("battle_popup")):TriggerAnimation("fade_out");
	
	UIComponent(m_root:Find("sp_frame")):TriggerAnimation("fade_out");
		
	for i = 1, #Historic_Battle_List do
		UIComponent(uic:Find(Historic_Battle_List[i])):TriggerAnimation("fade_out");
	end;
end;






function OnHistoricBattleEvent(context)
	local str = context.string;

	out.ting("\t\tOnHistoricBattleEvent(context) called, context.string is " .. tostring(str));
	
	uic = UIComponent(context.component);
	
	if str == "hist_cancel_sequence" then
		-- go through the fe sequences and attempt to cancel them all
		for k, v in pairs(fesequences_intro) do
			v:skip();
		end;
	elseif fesequences_intro[str] then
		-- fade out UI
		Fade_Out_HB_UI(uic);
		
		-- play animated sequence 1 second later
		tm:callback(function() fesequences_intro[str]:play(uic) end, 1000);
	end;
end;





AddEventCallBack("HistoricBattleEvent", OnHistoricBattleEvent);
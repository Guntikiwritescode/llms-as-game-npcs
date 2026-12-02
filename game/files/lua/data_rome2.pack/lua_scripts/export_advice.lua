--[[
Automatically generated via export from C:/Users/Lyubomir.Dinekov\DaVE_local\branches/rome2/desert/rome2/raw_data/db
Edit manually at your own risk
--]]

module(..., package.seeall)

events = require "data.lua_scripts.events"
package.loaded["lua_scripts.lib_export_triggers"] = nil
collectgarbage()
require "lua_scripts.lib_export_triggers"
-- Advice Triggers

--[[ 0100_Battle_Advice_UI_Buttons_Trigger ]]--

function impl_0100_Battle_Advice_UI_Buttons_Trigger (context)
		return not conditions.CampaignName("prologue_01", context)
end 

events.BattleConflictPhaseCommenced[#events.BattleConflictPhaseCommenced+1] =
function (context)
	if impl_0100_Battle_Advice_UI_Buttons_Trigger(context) then
		effect.advance_contextual_advice_thread("0100_Battle_Advice_UI_Buttons_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0101_Battle_Advice_Guard_Mode_Button_Trigger ]]--

function impl_0101_Battle_Advice_Guard_Mode_Button_Trigger (context)
		return conditions.BattleIsLandConflict(context) and (conditions.BattlePlayerAlliancePercentageOfUnitClass("inf_spr", context) >= 1 or conditions.BattlePlayerAlliancePercentageOfUnitClass("inf_pik", context) >= 1) and not conditions.CampaignName("prologue_01", context)
end 

events.BattleConflictPhaseCommenced[#events.BattleConflictPhaseCommenced+1] =
function (context)
	if impl_0101_Battle_Advice_Guard_Mode_Button_Trigger(context) then
		return true
	end
	return false
end

--[[ 0102_Battle_Advice_Fire_At_Will_Button_Trigger ]]--

function impl_0102_Battle_Advice_Fire_At_Will_Button_Trigger (context)
		return (conditions.BattlePlayerAlliancePercentageOfUnitClass("inf_mis", context) >= 1 or conditions.BattlePlayerAlliancePercentageOfUnitClass("cav_mis", context) >= 1 or conditions.BattlePlayerAlliancePercentageOfUnitClass("shp_mis", context) >= 1 or conditions.BattlePlayerAlliancePercentageOfUnitClass("art_fix", context) >= 1 or conditions.BattlePlayerAlliancePercentageOfUnitClass("art_fld", context) >= 1 or conditions.BattlePlayerAlliancePercentageOfUnitClass("art_siege", context) >= 1 or conditions.BattlePlayerAlliancePercentageOfUnitClass("shp_art", context) >= 1) and not conditions.CampaignName("prologue_01", context)
end 

events.BattleConflictPhaseCommenced[#events.BattleConflictPhaseCommenced+1] =
function (context)
	if impl_0102_Battle_Advice_Fire_At_Will_Button_Trigger(context) then
		effect.advance_contextual_advice_thread("0102_Battle_Advice_Fire_At_Will_Button_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0103_Battle_Advice_Withdraw_Button_Trigger ]]--

function impl_0103_Battle_Advice_Withdraw_Button_Trigger (context)
		return conditions.IsComponentType("button_withdraw", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_0103_Battle_Advice_Withdraw_Button_Trigger(context) then
		effect.advance_contextual_advice_thread("0103_Battle_Advice_Withdraw_Button_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0104_Battle_Advice_Group_Formations_Button_Trigger ]]--

function impl_0104_Battle_Advice_Group_Formations_Button_Trigger (context)
		return conditions.IsComponentType("button_formation_group", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_0104_Battle_Advice_Group_Formations_Button_Trigger(context) then
		effect.advance_contextual_advice_thread("0104_Battle_Advice_Group_Formations_Button_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0105_Battle_Advice_Group_Button_Trigger ]]--

function impl_0105_Battle_Advice_Group_Button_Trigger (context)
		return conditions.IsComponentType("button_toggle_group_options", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_0105_Battle_Advice_Group_Button_Trigger(context) then
		effect.advance_contextual_advice_thread("0105_Battle_Advice_Group_Button_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0106_Battle_Advice_Radar_Map_Trigger ]]--

function impl_0106_Battle_Advice_Radar_Map_Trigger (context)
		return not conditions.CampaignName("prologue_01", context)
end 

events.BattleConflictPhaseCommenced[#events.BattleConflictPhaseCommenced+1] =
function (context)
	if impl_0106_Battle_Advice_Radar_Map_Trigger(context) then
		effect.advance_contextual_advice_thread("0106_Battle_Advice_Radar_Map_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0107_Battle_Advice_Melee_Button_Trigger ]]--

function impl_0107_Battle_Advice_Melee_Button_Trigger (context)
		return conditions.IsComponentType("button_melee", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_0107_Battle_Advice_Melee_Button_Trigger(context) then
		effect.advance_contextual_advice_thread("0107_Battle_Advice_Melee_Button_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0108_Battle_Advice_Killometer_Trigger ]]--

function impl_0108_Battle_Advice_Killometer_Trigger (context)
		return not conditions.CampaignName("prologue_01", context)
end 

events.BattleConflictPhaseCommenced[#events.BattleConflictPhaseCommenced+1] =
function (context)
	if impl_0108_Battle_Advice_Killometer_Trigger(context) then
		return true
	end
	return false
end

--[[ 0109_Battle_Advice_Hour_Glass_Trigger ]]--

function impl_0109_Battle_Advice_Hour_Glass_Trigger (context)
		return not conditions.CampaignName("prologue_01", context)
end 

events.BattleConflictPhaseCommenced[#events.BattleConflictPhaseCommenced+1] =
function (context)
	if impl_0109_Battle_Advice_Hour_Glass_Trigger(context) then
		return true
	end
	return false
end

--[[ 0110_Battle_Advice_Run_Button_Trigger ]]--

function impl_0110_Battle_Advice_Run_Button_Trigger (context)
		return conditions.IsComponentType("button_movespeed", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_0110_Battle_Advice_Run_Button_Trigger(context) then
		effect.advance_contextual_advice_thread("0110_Battle_Advice_Run_Button_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0112_Battle_Advice_Manoeuvre_Compass_Trigger ]]--

function impl_0112_Battle_Advice_Manoeuvre_Compass_Trigger (context)
		return conditions.IsComponentType("compass_toggle", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_0112_Battle_Advice_Manoeuvre_Compass_Trigger(context) then
		effect.advance_contextual_advice_thread("0112_Battle_Advice_Manoeuvre_Compass_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0116_Battle_Advice_Speed_Slider_Trigger ]]--

function impl_0116_Battle_Advice_Speed_Slider_Trigger (context)
		return (conditions.IsComponentType("pause", context) or conditions.IsComponentType("slo_mo", context) or conditions.IsComponentType("play", context) or conditions.IsComponentType("fwd", context) or conditions.IsComponentType("ffwd", context)) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_0116_Battle_Advice_Speed_Slider_Trigger(context) then
		effect.advance_contextual_advice_thread("0116_Battle_Advice_Speed_Slider_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0120_Battle_Advice_Naval_Boarding_Button_Trigger ]]--

function impl_0120_Battle_Advice_Naval_Boarding_Button_Trigger (context)
		return conditions.IsComponentType("nav_button_board", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_0120_Battle_Advice_Naval_Boarding_Button_Trigger(context) then
		effect.advance_contextual_advice_thread("0120_Battle_Advice_Naval_Boarding_Button_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0122_Battle_Advice_Naval_Boarding_Meter_Trigger ]]--

function impl_0122_Battle_Advice_Naval_Boarding_Meter_Trigger (context)
		return (conditions.BattleType("naval_normal", context) or conditions.BattleType("naval_blockade", context) or conditions.BattleType("naval_breakout", context)) and conditions.BattleAllianceIsPlayers(context) and conditions.BattleAllianceIsAttacker(context) and not conditions.CampaignName("prologue_01", context)
end 

events.BattleBoardingActionCommenced[#events.BattleBoardingActionCommenced+1] =
function (context)
	if impl_0122_Battle_Advice_Naval_Boarding_Meter_Trigger(context) then
		effect.advance_contextual_advice_thread("0122_Battle_Advice_Naval_Boarding_Meter_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0123_Battle_Advice_Review_Panel_Trigger ]]--

function impl_0123_Battle_Advice_Review_Panel_Trigger (context)
		return not conditions.CampaignName("prologue_01", context)
end 

events.BattleConflictPhaseCommenced[#events.BattleConflictPhaseCommenced+1] =
function (context)
	if impl_0123_Battle_Advice_Review_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("0123_Battle_Advice_Review_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0124_Battle_Advice_Skirmish_Mode_Button_Trigger ]]--

function impl_0124_Battle_Advice_Skirmish_Mode_Button_Trigger (context)
		return not conditions.BattleType("naval_normal", context) and not conditions.BattleType("naval_blockade", context) and not conditions.BattleType("naval_breakout", context) and (conditions.BattlePlayerAlliancePercentageOfUnitClass("inf_mis", context) >= 1 or conditions.BattlePlayerAlliancePercentageOfUnitClass("cav_mis", context) >= 1) and not conditions.CampaignName("prologue_01", context)
end 

events.BattleConflictPhaseCommenced[#events.BattleConflictPhaseCommenced+1] =
function (context)
	if impl_0124_Battle_Advice_Skirmish_Mode_Button_Trigger(context) then
		effect.advance_contextual_advice_thread("0124_Battle_Advice_Skirmish_Mode_Button_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0125_Battle_Advice_Cancel_Order_Button_Trigger ]]--

function impl_0125_Battle_Advice_Cancel_Order_Button_Trigger (context)
		return conditions.IsComponentType("button_halt", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_0125_Battle_Advice_Cancel_Order_Button_Trigger(context) then
		effect.advance_contextual_advice_thread("0125_Battle_Advice_Cancel_Order_Button_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0127_Battle_Advice_Siege_Assault_Trigger ]]--

function impl_0127_Battle_Advice_Siege_Assault_Trigger (context)
		return (conditions.BattleType("settlement_standard", context) or conditions.BattleType("fort_standard", context)) and conditions.BattleAllianceIsAttacker(context) and conditions.BattleAllianceIsPlayers(context) and not conditions.CampaignName("prologue_01", context)
end 

events.BattleDeploymentPhaseCommenced[#events.BattleDeploymentPhaseCommenced+1] =
function (context)
	if impl_0127_Battle_Advice_Siege_Assault_Trigger(context) then
		effect.advance_contextual_advice_thread("0127_Battle_Advice_Siege_Assault_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0128_Battle_Advice_Siege_Defence_Trigger ]]--

function impl_0128_Battle_Advice_Siege_Defence_Trigger (context)
		return (conditions.BattleType("settlement_standard", context) or conditions.BattleType("fort_standard", context)) and not conditions.BattleAllianceIsAttacker(context) and conditions.BattleAllianceIsPlayers(context) and not conditions.CampaignName("prologue_01", context)
end 

events.BattleDeploymentPhaseCommenced[#events.BattleDeploymentPhaseCommenced+1] =
function (context)
	if impl_0128_Battle_Advice_Siege_Defence_Trigger(context) then
		effect.advance_contextual_advice_thread("0128_Battle_Advice_Siege_Defence_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0129_Battle_Advice_Deployment_Phase_Trigger ]]--

function impl_0129_Battle_Advice_Deployment_Phase_Trigger (context)
		return not conditions.BattleType("land_ambush", context) and not conditions.BattleType("settlement_standard", context) and not conditions.BattleType("settlement_sally", context) and not conditions.BattleType("settlement_relief", context) and not conditions.BattleType("settlement_unfortified", context) and not conditions.BattleType("fort_standard", context) and not conditions.BattleType("fort_sally", context) and not conditions.BattleType("fort_relief", context) and not conditions.CampaignName("prologue_01", context)
end 

events.BattleDeploymentPhaseCommenced[#events.BattleDeploymentPhaseCommenced+1] =
function (context)
	if impl_0129_Battle_Advice_Deployment_Phase_Trigger(context) then
		effect.advance_contextual_advice_thread("0129_Battle_Advice_Deployment_Phase_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0130_Battle_Advice_Unit_Abilities_Trigger ]]--

function impl_0130_Battle_Advice_Unit_Abilities_Trigger (context)
		return not conditions.CampaignName("prologue_01", context)
end 

events.BattleConflictPhaseCommenced[#events.BattleConflictPhaseCommenced+1] =
function (context)
	if impl_0130_Battle_Advice_Unit_Abilities_Trigger(context) then
		effect.advance_contextual_advice_thread("0130_Battle_Advice_Unit_Abilities_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0131_Battle_Advice_Ambush_Attack_Trigger ]]--

function impl_0131_Battle_Advice_Ambush_Attack_Trigger (context)
		return conditions.BattleType("land_ambush", context) and conditions.BattleAllianceIsAttacker(context) and conditions.BattleAllianceIsPlayers(context) and not conditions.CampaignName("prologue_01", context)
end 

events.BattleDeploymentPhaseCommenced[#events.BattleDeploymentPhaseCommenced+1] =
function (context)
	if impl_0131_Battle_Advice_Ambush_Attack_Trigger(context) then
		effect.advance_contextual_advice_thread("0131_Battle_Advice_Ambush_Attack_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0132_Battle_Advice_Ambush_Defence_Trigger ]]--

function impl_0132_Battle_Advice_Ambush_Defence_Trigger (context)
		return conditions.BattleType("land_ambush", context) and not conditions.BattleAllianceIsAttacker(context) and conditions.BattleAllianceIsPlayers(context) and not conditions.CampaignName("prologue_01", context)
end 

events.BattleDeploymentPhaseCommenced[#events.BattleDeploymentPhaseCommenced+1] =
function (context)
	if impl_0132_Battle_Advice_Ambush_Defence_Trigger(context) then
		effect.advance_contextual_advice_thread("0132_Battle_Advice_Ambush_Defence_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0133_Battle_Advice_AI_Control_Trigger ]]--

function impl_0133_Battle_Advice_AI_Control_Trigger (context)
		return conditions.AdviceJustDisplayed(-722605174, context)
end 

events.AdviceDismissed[#events.AdviceDismissed+1] =
function (context)
	if impl_0133_Battle_Advice_AI_Control_Trigger(context) then
		effect.advance_contextual_advice_thread("0133_Battle_Advice_AI_Control_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0134_Battle_Advice_Deployables_Trigger ]]--

function impl_0134_Battle_Advice_Deployables_Trigger (context)
		return not conditions.BattleType("naval_normal", context) and not conditions.BattleType("naval_blockade", context) and not conditions.BattleType("naval_breakout", context) and false
end 

events.BattleDeploymentPhaseCommenced[#events.BattleDeploymentPhaseCommenced+1] =
function (context)
	if impl_0134_Battle_Advice_Deployables_Trigger(context) then
		effect.advance_contextual_advice_thread("0134_Battle_Advice_Deployables_Thread", 1, context)
		return true
	end
	return false
end

--[[ 0135_Battle_Advice_Formations_Trigger ]]--

function impl_0135_Battle_Advice_Formations_Trigger (context)
		return not conditions.CampaignName("prologue_01", context) 
end 

events.BattleDeploymentPhaseCommenced[#events.BattleDeploymentPhaseCommenced+1] =
function (context)
	if impl_0135_Battle_Advice_Formations_Trigger(context) then
		return true
	end
	return false
end

--[[ 1014_Campaign_Advice_UI_Diplomacy_Panel_Trigger ]]--

function impl_1014_Campaign_Advice_UI_Diplomacy_Panel_Trigger (context)
		return conditions.IsComponentType("diplomacy_dropdown", context) and not conditions.CampaignName("prologue_01", context)
end 

events.PanelOpenedCampaign[#events.PanelOpenedCampaign+1] =
function (context)
	if impl_1014_Campaign_Advice_UI_Diplomacy_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1014r_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		effect.advance_contextual_advice_thread("1014q_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		effect.advance_contextual_advice_thread("1014_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1014a_Campaign_Advice_UI_Diplomacy_Panel_Trigger ]]--

function impl_1014a_Campaign_Advice_UI_Diplomacy_Panel_Trigger (context)
		return conditions.IsComponentType("diplomac_action_possible_0", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1014a_Campaign_Advice_UI_Diplomacy_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1014a_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1014b_Campaign_Advice_UI_Diplomacy_Panel_Trigger ]]--

function impl_1014b_Campaign_Advice_UI_Diplomacy_Panel_Trigger (context)
		return conditions.IsComponentType("diplomac_action_possible_4", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1014b_Campaign_Advice_UI_Diplomacy_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1014b_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1014c_Campaign_Advice_UI_Diplomacy_Panel_Trigger ]]--

function impl_1014c_Campaign_Advice_UI_Diplomacy_Panel_Trigger (context)
		return conditions.IsComponentType("diplomac_action_possible_23", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1014c_Campaign_Advice_UI_Diplomacy_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1014c_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1014d_Campaign_Advice_UI_Diplomacy_Panel_Trigger ]]--

function impl_1014d_Campaign_Advice_UI_Diplomacy_Panel_Trigger (context)
		return conditions.IsComponentType("diplomac_action_possible_25", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1014d_Campaign_Advice_UI_Diplomacy_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1014d_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1014e_Campaign_Advice_UI_Diplomacy_Panel_Trigger ]]--

function impl_1014e_Campaign_Advice_UI_Diplomacy_Panel_Trigger (context)
		return conditions.IsComponentType("diplomac_action_possible_13", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1014e_Campaign_Advice_UI_Diplomacy_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1014e_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1014f_Campaign_Advice_UI_Diplomacy_Panel_Trigger ]]--

function impl_1014f_Campaign_Advice_UI_Diplomacy_Panel_Trigger (context)
		return conditions.IsComponentType("diplomac_action_possible_21", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1014f_Campaign_Advice_UI_Diplomacy_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1014f_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1014g_Campaign_Advice_UI_Diplomacy_Panel_Trigger ]]--

function impl_1014g_Campaign_Advice_UI_Diplomacy_Panel_Trigger (context)
		return conditions.IsComponentType("diplomac_action_possible_19", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1014g_Campaign_Advice_UI_Diplomacy_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1014g_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1014j_Campaign_Advice_UI_Diplomacy_Panel_Trigger ]]--

function impl_1014j_Campaign_Advice_UI_Diplomacy_Panel_Trigger (context)
		return conditions.IsComponentType("diplomac_action_possible_9", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1014j_Campaign_Advice_UI_Diplomacy_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1014j_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1014k_Campaign_Advice_UI_Diplomacy_Panel_Trigger ]]--

function impl_1014k_Campaign_Advice_UI_Diplomacy_Panel_Trigger (context)
		return conditions.IsComponentType("diplomac_action_possible_12", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1014k_Campaign_Advice_UI_Diplomacy_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1014k_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1014m_Campaign_Advice_UI_Diplomacy_Panel_Trigger ]]--

function impl_1014m_Campaign_Advice_UI_Diplomacy_Panel_Trigger (context)
		return conditions.IsComponentType("diplomac_action_possible_27", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1014m_Campaign_Advice_UI_Diplomacy_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1014m_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1014n_Campaign_Advice_UI_Diplomacy_Panel_Trigger ]]--

function impl_1014n_Campaign_Advice_UI_Diplomacy_Panel_Trigger (context)
		return conditions.IsComponentType("diplomac_action_possible_14", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1014n_Campaign_Advice_UI_Diplomacy_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1014n_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1014p_Campaign_Advice_UI_Diplomacy_Panel_Trigger ]]--

function impl_1014p_Campaign_Advice_UI_Diplomacy_Panel_Trigger (context)
		return conditions.IsComponentType("diplomac_action_possible_30", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1014p_Campaign_Advice_UI_Diplomacy_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1014p_Campaign_Advice_UI_Diplomacy_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1021_Campaign_Advice_UI_Review_Panel_Trigger ]]--

function impl_1021_Campaign_Advice_UI_Review_Panel_Trigger (context)
		return conditions.IsComponentType("s2_review_controls", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1021_Campaign_Advice_UI_Review_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1021_Campaign_Advice_UI_Review_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1022_Campaign_Advice_UI_Treasury_Trigger ]]--

function impl_1022_Campaign_Advice_UI_Treasury_Trigger (context)
		return (conditions.IsComponentType("dy_treasury", context) or conditions.IsComponentType("dy_income", context) or conditions.IsComponentType("dy_food", context) or conditions.IsComponentType("tx_treasury", context) or conditions.IsComponentType("tx_income", context)) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1022_Campaign_Advice_UI_Treasury_Trigger(context) then
		effect.advance_contextual_advice_thread("1022_Campaign_Advice_UI_Treasury_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1023_Campaign_Advice_UI_Radar_Map_Trigger ]]--

function impl_1023_Campaign_Advice_UI_Radar_Map_Trigger (context)
		return conditions.IsComponentType("map", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1023_Campaign_Advice_UI_Radar_Map_Trigger(context) then
		return true
	end
	return false
end

--[[ 1024_Campaign_Advice_UI_Lists_Panel_Trigger ]]--

function impl_1024_Campaign_Advice_UI_Lists_Panel_Trigger (context)
		return conditions.IsComponentType("units_dropdown", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1024_Campaign_Advice_UI_Lists_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1024_Campaign_Advice_UI_Lists_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1025_Campaign_Advice_UI_Lists_Panel_Trigger ]]--

function impl_1025_Campaign_Advice_UI_Lists_Panel_Trigger (context)
		return conditions.IsComponentType("region_dropdown", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1025_Campaign_Advice_UI_Lists_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1025_Campaign_Advice_UI_Lists_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1026_Campaign_Advice_UI_Lists_Panel_Trigger ]]--

function impl_1026_Campaign_Advice_UI_Lists_Panel_Trigger (context)
		return conditions.IsComponentType("factions_dropdown", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1026_Campaign_Advice_UI_Lists_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1026_Campaign_Advice_UI_Lists_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1027_Campaign_Advice_UI_Lists_Panel_Trigger ]]--

function impl_1027_Campaign_Advice_UI_Lists_Panel_Trigger (context)
		return conditions.IsComponentType("events_dropdown", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1027_Campaign_Advice_UI_Lists_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1027_Campaign_Advice_UI_Lists_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1028_Campaign_Advice_UI_Faction_Panel_Trigger ]]--

function impl_1028_Campaign_Advice_UI_Faction_Panel_Trigger (context)
		return conditions.IsComponentType("clan", context) and not conditions.CampaignName("prologue_01", context)
end 

events.PanelOpenedCampaign[#events.PanelOpenedCampaign+1] =
function (context)
	if impl_1028_Campaign_Advice_UI_Faction_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1028_Campaign_Advice_UI_Clan_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1028a_Campaign_Advice_UI_Faction_Panel_Trigger ]]--

function impl_1028a_Campaign_Advice_UI_Faction_Panel_Trigger (context)
		return conditions.IsComponentType("Summary", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1028a_Campaign_Advice_UI_Faction_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1020_Campaign_Advice_Politics_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1028b_Campaign_Advice_UI_Faction_Panel_Trigger ]]--

function impl_1028b_Campaign_Advice_UI_Faction_Panel_Trigger (context)
		return conditions.IsComponentType("Records", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1028b_Campaign_Advice_UI_Faction_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1028b_Campaign_Advice_UI_Faction_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1028c_Campaign_Advice_UI_Faction_Panel_Trigger ]]--

function impl_1028c_Campaign_Advice_UI_Faction_Panel_Trigger (context)
		return conditions.IsComponentType("clan", context) and not conditions.CampaignName("prologue_01", context)
end 

events.PanelOpenedCampaign[#events.PanelOpenedCampaign+1] =
function (context)
	if impl_1028c_Campaign_Advice_UI_Faction_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1020_Campaign_Advice_Politics_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1029a_Campaign_Advice_UI_Finance_Panel_Trigger ]]--

function impl_1029a_Campaign_Advice_UI_Finance_Panel_Trigger (context)
		return conditions.IsComponentType("tab_taxes", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1029a_Campaign_Advice_UI_Finance_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1029a_Campaign_Advice_UI_Finance_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1029b_Campaign_Advice_UI_Finance_Panel_Thread ]]--

function impl_1029b_Campaign_Advice_UI_Finance_Panel_Thread (context)
		return conditions.IsComponentType("tab_trade", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1029b_Campaign_Advice_UI_Finance_Panel_Thread(context) then
		effect.advance_contextual_advice_thread("1029b_Campaign_Advice_UI_Finance_Panel_Thread", 1, context)
		effect.advance_contextual_advice_thread("1110_Campaign_Advice_Trade_Routes_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1029c_Campaign_Advice_UI_Finance_Panel_Trigger ]]--

function impl_1029c_Campaign_Advice_UI_Finance_Panel_Trigger (context)
		return conditions.IsComponentType("tab_taxes", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1029c_Campaign_Advice_UI_Finance_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1029c_Campaign_Advice_UI_Finance_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1029e_Campaign_Advice_UI_Finance_Panel_Trigger ]]--

function impl_1029e_Campaign_Advice_UI_Finance_Panel_Trigger (context)
		return conditions.IsComponentType("finance_screen", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1029e_Campaign_Advice_UI_Finance_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1029e_Campaign_Advice_UI_Finance_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1030b_Campaign_Advice_UI_Events_Panel_Trigger ]]--

function impl_1030b_Campaign_Advice_UI_Events_Panel_Trigger (context)
		return conditions.IsComponentType("objectives_panel", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1030b_Campaign_Advice_UI_Events_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1030b_Campaign_Advice_UI_Events_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1032_Campaign_Advice_UI_Technology_Panel_Trigger ]]--

function impl_1032_Campaign_Advice_UI_Technology_Panel_Trigger (context)
		return conditions.IsComponentType("technology_panel", context) and not conditions.CampaignName("prologue_01", context)
end 

events.PanelOpenedCampaign[#events.PanelOpenedCampaign+1] =
function (context)
	if impl_1032_Campaign_Advice_UI_Technology_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1032_Campaign_Advice_UI_Technology_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1039_Campaign_Advice_UI_Prebattle_Panel_Trigger ]]--

function impl_1039_Campaign_Advice_UI_Prebattle_Panel_Trigger (context)
		return conditions.IsComponentType("popup_pre_battle", context) and not conditions.CampaignName("prologue_01", context)
end 

events.PanelOpenedCampaign[#events.PanelOpenedCampaign+1] =
function (context)
	if impl_1039_Campaign_Advice_UI_Prebattle_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1039_Campaign_Advice_UI_Prebattle_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1040_Campaign_Advice_UI_Postbattle_Panel_Trigger ]]--

function impl_1040_Campaign_Advice_UI_Postbattle_Panel_Trigger (context)
		return conditions.IsComponentType("popup_battle_results", context) and not conditions.CampaignName("prologue_01", context)
end 

events.PanelOpenedCampaign[#events.PanelOpenedCampaign+1] =
function (context)
	if impl_1040_Campaign_Advice_UI_Postbattle_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1040_Campaign_Advice_UI_Postbattle_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1047_Campaign_Advice_UI_Infrastructure_Tab_Trigger ]]--

function impl_1047_Campaign_Advice_UI_Infrastructure_Tab_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.TurnNumber(context) == 8 and not conditions.CampaignName("prologue_01", context)
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_1047_Campaign_Advice_UI_Infrastructure_Tab_Trigger(context) then
		return true
	end
	return false
end

--[[ 1048_Campaign_Advice_UI_Construction_Tab_Trigger ]]--

function impl_1048_Campaign_Advice_UI_Construction_Tab_Trigger (context)
		return conditions.IsComponentType("settlement_panel", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1048_Campaign_Advice_UI_Construction_Tab_Trigger(context) then
		effect.advance_contextual_advice_thread("1048_Campaign_Advice_UI_Construction_Tab_Thread", 1, context)
		effect.advance_contextual_advice_thread("1058_Campaign_Advice_Farm_Selected_Thread", 1, context)
		effect.advance_contextual_advice_thread("1057_Campaign_Advice_Port_Selected_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1049_Campaign_Advice_UI_Recruitment_Tab_Trigger ]]--

function impl_1049_Campaign_Advice_UI_Recruitment_Tab_Trigger (context)
		return conditions.IsComponentType("button_create_army", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1049_Campaign_Advice_UI_Recruitment_Tab_Trigger(context) then
		effect.advance_contextual_advice_thread("1049_Campaign_Advice_UI_Recruitment_Tab_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1049a_Campaign_Advice_UI_Recruitment_Tab_Trigger ]]--

function impl_1049a_Campaign_Advice_UI_Recruitment_Tab_Trigger (context)
		return conditions.IsComponentType("button_agents", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_1049a_Campaign_Advice_UI_Recruitment_Tab_Trigger(context) then
		effect.advance_contextual_advice_thread("1049a_Campaign_Advice_UI_Recruitment_Tab_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1050_Campaign_Advice_UI_Exchange_Panel_Trigger ]]--

function impl_1050_Campaign_Advice_UI_Exchange_Panel_Trigger (context)
		return conditions.IsComponentType("unit_exchange", context) and not conditions.CampaignName("prologue_01", context)
end 

events.PanelOpenedCampaign[#events.PanelOpenedCampaign+1] =
function (context)
	if impl_1050_Campaign_Advice_UI_Exchange_Panel_Trigger(context) then
		effect.advance_contextual_advice_thread("1050_Campaign_Advice_UI_Exchange_Panel_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1051_Campaign_Advice_Merging_Armies_Trigger ]]--

function impl_1051_Campaign_Advice_Merging_Armies_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.CharacterType("General", context) and not conditions.CharacterType("colonel", context) and not conditions.IsAdmiral(context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_1051_Campaign_Advice_Merging_Armies_Trigger(context) then
		effect.advance_contextual_advice_thread("1051_Campaign_Advice_Merging_Armies_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1052_Campaign_Advice_Merging_Fleets_Trigger ]]--

function impl_1052_Campaign_Advice_Merging_Fleets_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.CharacterType("General", context) and not conditions.CharacterType("colonel", context) and conditions.IsAdmiral(context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_1052_Campaign_Advice_Merging_Fleets_Trigger(context) then
		return true
	end
	return false
end

--[[ 1059_Campaign_Advice_Mine_Selected_Trigger ]]--

function impl_1059_Campaign_Advice_Mine_Selected_Trigger (context)
		return conditions.SlotIsLocal(context) and (conditions.SlotType("iron", context) or conditions.SlotType("gold", context) or conditions.SlotType("gems", context)) and not conditions.CampaignName("prologue_01", context)
end 

events.SlotSelected[#events.SlotSelected+1] =
function (context)
	if impl_1059_Campaign_Advice_Mine_Selected_Trigger(context) then
		return true
	end
	return false
end

--[[ 1062_Campaign_Advice_UI_Army_Stances_Trigger ]]--

function impl_1062_Campaign_Advice_UI_Army_Stances_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.CharacterType("General", context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterSelected[#events.CharacterSelected+1] =
function (context)
	if impl_1062_Campaign_Advice_UI_Army_Stances_Trigger(context) then
		effect.advance_contextual_advice_thread("1063_Campaign_Advice_UI_Recruitment_Tab_Thread", 1, context)
		effect.advance_contextual_advice_thread("1062_Campaign_Advice_UI_Army_Stances_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1065_Campaign_Advice_General_Selected_Trigger ]]--

function impl_1065_Campaign_Advice_General_Selected_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.CharacterType("General", context) and not conditions.IsAdmiral(context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterSelected[#events.CharacterSelected+1] =
function (context)
	if impl_1065_Campaign_Advice_General_Selected_Trigger(context) then
		effect.advance_contextual_advice_thread("1065_Campaign_Advice_General_Selected_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1066_Campaign_Advice_Fleet_Selected_Trigger ]]--

function impl_1066_Campaign_Advice_Fleet_Selected_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.CharacterType("General", context) and conditions.IsAdmiral(context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterSelected[#events.CharacterSelected+1] =
function (context)
	if impl_1066_Campaign_Advice_Fleet_Selected_Trigger(context) then
		effect.advance_contextual_advice_thread("1066_Campaign_Advice_Fleet_Selected_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1068_Campaign_Advice_Spy_Selected_Trigger ]]--

function impl_1068_Campaign_Advice_Spy_Selected_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.CharacterType("spy", context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterSelected[#events.CharacterSelected+1] =
function (context)
	if impl_1068_Campaign_Advice_Spy_Selected_Trigger(context) then
		effect.advance_contextual_advice_thread("1068_Campaign_Advice_Spy_Selected_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1069_Campaign_Advice_Champion_Selected_Trigger ]]--

function impl_1069_Campaign_Advice_Champion_Selected_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.CharacterType("champion", context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterSelected[#events.CharacterSelected+1] =
function (context)
	if impl_1069_Campaign_Advice_Champion_Selected_Trigger(context) then
		effect.advance_contextual_advice_thread("1069_Campaign_Advice_Champion_Selected_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1070_Campaign_Advice_Dignitary_Selected_Trigger ]]--

function impl_1070_Campaign_Advice_Dignitary_Selected_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.CharacterType("dignitary", context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterSelected[#events.CharacterSelected+1] =
function (context)
	if impl_1070_Campaign_Advice_Dignitary_Selected_Trigger(context) then
		effect.advance_contextual_advice_thread("1070_Campaign_Advice_Dignitary_Selected_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1077_Campaign_Advice_NPC_Selected_Trigger ]]--

function impl_1077_Campaign_Advice_NPC_Selected_Trigger (context)
		return not conditions.CharacterIsLocalCampaign(context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterSelected[#events.CharacterSelected+1] =
function (context)
	if impl_1077_Campaign_Advice_NPC_Selected_Trigger(context) then
		effect.advance_contextual_advice_thread("1077_Campaign_Advice_NPC_Selected_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1078_Campaign_Advice_Agent_Right_Click_Trigger ]]--

function impl_1078_Campaign_Advice_Agent_Right_Click_Trigger (context)
		return conditions.IsComponentType("army_details_panel", context) and not conditions.CampaignName("prologue_01", context)
end 

events.PanelOpenedCampaign[#events.PanelOpenedCampaign+1] =
function (context)
	if impl_1078_Campaign_Advice_Agent_Right_Click_Trigger(context) then
		effect.advance_contextual_advice_thread("1078_Campaign_Advice_Agent_Right_Click_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1079_Campaign_Advice_NPC_Right_Click_Trigger ]]--

function impl_1079_Campaign_Advice_NPC_Right_Click_Trigger (context)
		return conditions.IsComponentType("army_details_panel", context)  and not BOOL_Local_Character_Selected and not conditions.CampaignName("prologue_01", context)
end 

events.PanelOpenedCampaign[#events.PanelOpenedCampaign+1] =
function (context)
	if impl_1079_Campaign_Advice_NPC_Right_Click_Trigger(context) then
		return true
	end
	return false
end

--[[ 1081_Campaign_Advice_Province_Button_Click_Trigger ]]--

function impl_1081_Campaign_Advice_Province_Button_Click_Trigger (context)
		return conditions.IsComponentType("province_details_panel", context) and not conditions.CampaignName("prologue_01", context)
end 

events.PanelOpenedCampaign[#events.PanelOpenedCampaign+1] =
function (context)
	if impl_1081_Campaign_Advice_Province_Button_Click_Trigger(context) then
		effect.advance_contextual_advice_thread("1081_Campaign_Advice_Province_Button_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1082_Campaign_Advice_Unit_Right_Click_Trigger ]]--

function impl_1082_Campaign_Advice_Unit_Right_Click_Trigger (context)
		return conditions.IsComponentType("UnitInfoPopup", context) and not conditions.CampaignName("prologue_01", context)
end 

events.PanelOpenedCampaign[#events.PanelOpenedCampaign+1] =
function (context)
	if impl_1082_Campaign_Advice_Unit_Right_Click_Trigger(context) then
		effect.advance_contextual_advice_thread("1082_Campaign_Advice_Unit_Right_Click_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1082b_Campaign_Advice_Unit_Right_Click_Trigger ]]--

function impl_1082b_Campaign_Advice_Unit_Right_Click_Trigger (context)
		return conditions.IsComponentType("CharacterInfoUnitInfoPopup", context) and not conditions.CampaignName("prologue_01", context)
end 

events.PanelOpenedCampaign[#events.PanelOpenedCampaign+1] =
function (context)
	if impl_1082b_Campaign_Advice_Unit_Right_Click_Trigger(context) then
		effect.advance_contextual_advice_thread("1082_Campaign_Advice_Unit_Right_Click_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1083_Campaign_Advice_Building_Right_Click_Trigger ]]--

function impl_1083_Campaign_Advice_Building_Right_Click_Trigger (context)
		return conditions.IsComponentType("BuildingInfoPopup", context) and not conditions.CampaignName("prologue_01", context)
end 

events.BuildingInfoPanelOpenedCampaign[#events.BuildingInfoPanelOpenedCampaign+1] =
function (context)
	if impl_1083_Campaign_Advice_Building_Right_Click_Trigger(context) then
		effect.advance_contextual_advice_thread("1083_Campaign_Advice_Building_Right_Click_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1084_Campaign_Advice_Tech_Right_Click_Trigger ]]--

function impl_1084_Campaign_Advice_Tech_Right_Click_Trigger (context)
		return conditions.IsComponentType("BuildingInfoPopup", context) and not conditions.CampaignName("prologue_01", context)
end 

events.TechnologyInfoPanelOpenedCampaign[#events.TechnologyInfoPanelOpenedCampaign+1] =
function (context)
	if impl_1084_Campaign_Advice_Tech_Right_Click_Trigger(context) then
		effect.advance_contextual_advice_thread("1084_Campaign_Advice_Tech_Right_Click_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1085_Campaign_Advice_Settlement_Occupied_Trigger ]]--

function impl_1085_Campaign_Advice_Settlement_Occupied_Trigger (context)
		return  false
end 

events.GarrisonOccupiedEvent[#events.GarrisonOccupiedEvent+1] =
function (context)
	if impl_1085_Campaign_Advice_Settlement_Occupied_Trigger(context) then
		effect.advance_contextual_advice_thread("1085_Campaign_Advice_Settlement_Occupied_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1086_Campaign_Advice_Coastal_Assault_Trigger ]]--

function impl_1086_Campaign_Advice_Coastal_Assault_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.CharacterType("General", context) and conditions.IsCarryingTroops(context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterEmbarksNavy[#events.CharacterEmbarksNavy+1] =
function (context)
	if impl_1086_Campaign_Advice_Coastal_Assault_Trigger(context) then
		effect.advance_contextual_advice_thread("1086_Campaign_Advice_Coastal_Assault_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1087a_Campaign_Advice_Coastal_Assault_Trigger ]]--

function impl_1087a_Campaign_Advice_Coastal_Assault_Trigger (context)
		return not conditions.CharacterIsLocalCampaign(context) and not conditions.CampaignName("prologue_01", context)
end 

events.CampaignCoastalAssaultOnCharacter[#events.CampaignCoastalAssaultOnCharacter+1] =
function (context)
	if impl_1087a_Campaign_Advice_Coastal_Assault_Trigger(context) then
		effect.advance_contextual_advice_thread("1087_Campaign_Advice_Coastal_Assault_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1087b_Campaign_Advice_Coastal_Assault_Trigger ]]--

function impl_1087b_Campaign_Advice_Coastal_Assault_Trigger (context)
		return  false
end 

events.CampaignCoastalAssaultOnGarrison[#events.CampaignCoastalAssaultOnGarrison+1] =
function (context)
	if impl_1087b_Campaign_Advice_Coastal_Assault_Trigger(context) then
		effect.advance_contextual_advice_thread("1087_Campaign_Advice_Coastal_Assault_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1089_Campaign_Advice_Ambush_Trigger ]]--

function impl_1089_Campaign_Advice_Ambush_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.CharacterType("General", context) and conditions.CharacterEndedInAmbushPosition(context) and conditions.IsPlayerTurn(context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if impl_1089_Campaign_Advice_Ambush_Trigger(context) then
		effect.advance_contextual_advice_thread("1089_Campaign_Advice_Ambush_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1090_Campaign_Advice_Multi_Turn_Moves_Trigger ]]--

function impl_1090_Campaign_Advice_Multi_Turn_Moves_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.IsPlayerTurn(context) and not conditions.CampaignName("prologue_01", context)
end 

events.MultiTurnMove[#events.MultiTurnMove+1] =
function (context)
	if impl_1090_Campaign_Advice_Multi_Turn_Moves_Trigger(context) then
		effect.advance_contextual_advice_thread("1047_Campaign_Advice_UI_Infrastructure_Tab_Thread", 1, context)
		effect.advance_contextual_advice_thread("1090_Campaign_Advice_Multi_Turn_Moves_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1091_Campaign_Advice_Movement_Exhausted_Trigger ]]--

function impl_1091_Campaign_Advice_Movement_Exhausted_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.IsPlayerTurn(context) and not conditions.CampaignName("prologue_01", context)
end 

events.MovementPointsExhausted[#events.MovementPointsExhausted+1] =
function (context)
	if impl_1091_Campaign_Advice_Movement_Exhausted_Trigger(context) then
		effect.advance_contextual_advice_thread("1091_Campaign_Advice_Movement_Exhausted_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1092_Campaign_Advice_Region_Capital_Trigger ]]--

function impl_1092_Campaign_Advice_Region_Capital_Trigger (context)
		return conditions.SettlementIsLocal(context) and conditions.IsPlayerTurn(context) and not conditions.CampaignName("prologue_01", context)
end 

events.SettlementSelected[#events.SettlementSelected+1] =
function (context)
	if impl_1092_Campaign_Advice_Region_Capital_Trigger(context) then
		effect.advance_contextual_advice_thread("2203_Campaign_Advice_Province_Selected_Thread", 1, context)
		effect.advance_contextual_advice_thread("1092_Campaign_Advice_Region_Capital_Thread", 1, context)
		effect.advance_contextual_advice_thread("2223_Campaign_Advice_Riots_Thread", 1, context)
		effect.advance_contextual_advice_thread("2220_Campaign_Advice_Food_Supplies_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1095_Campaign_Advice_Trade_Agreement_Trigger ]]--

function impl_1095_Campaign_Advice_Trade_Agreement_Trigger (context)
		return conditions.IsPlayerTurn(context) and conditions.FactionIsLocal(context) and not conditions.CampaignName("prologue_01", context)
end 

events.TradeRouteEstablished[#events.TradeRouteEstablished+1] =
function (context)
	if impl_1095_Campaign_Advice_Trade_Agreement_Trigger(context) then
		effect.advance_contextual_advice_thread("1095_Campaign_Advice_Trade_Agreement_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1101_Campaign_Advice_Sieges_Trigger ]]--

function impl_1101_Campaign_Advice_Sieges_Trigger (context)
		return conditions.PlayerFactionIsAttacker(context) and conditions.IsPlayerTurn(context) and conditions.IsUnderSiege(context) and not conditions.CampaignName("prologue_01", context)
end 

events.GarrisonAttackedEvent[#events.GarrisonAttackedEvent+1] =
function (context)
	if impl_1101_Campaign_Advice_Sieges_Trigger(context) then
		effect.advance_contextual_advice_thread("1101_Campaign_Advice_Sieges_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1102_Campaign_Advice_Ungarrisoned_Region_Trigger ]]--

function impl_1102_Campaign_Advice_Ungarrisoned_Region_Trigger (context)
		return  false
end 

events.CharacterLeavesGarrison[#events.CharacterLeavesGarrison+1] =
function (context)
	if impl_1102_Campaign_Advice_Ungarrisoned_Region_Trigger(context) then
		effect.advance_contextual_advice_thread("1102_Campaign_Advice_Ungarrisoned_Region_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1103_Campaign_Advice_Ungarrisoned_Settlement_Trigger ]]--

function impl_1103_Campaign_Advice_Ungarrisoned_Settlement_Trigger (context)
		return  false
end 

events.CharacterLeavesGarrison[#events.CharacterLeavesGarrison+1] =
function (context)
	if impl_1103_Campaign_Advice_Ungarrisoned_Settlement_Trigger(context) then
		effect.advance_contextual_advice_thread("1103_Campaign_Advice_Ungarrisoned_Settlement_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1104_Campaign_Advice_Warning_Undeveloped_Port_Trigger ]]--

function impl_1104_Campaign_Advice_Warning_Undeveloped_Port_Trigger (context)
		return conditions.SlotIsLocal(context) and conditions.SlotBuildingQueueIdleDespiteCash(context) and conditions.SlotType("port", context) and (conditions.TurnsSinceThreadLastAdvanced("1104_Campaign_Advice_Undeveloped_Port_Thread", context) == 0 or conditions.TurnsSinceThreadLastAdvanced("1104_Campaign_Advice_Undeveloped_Port_Thread", context) == 5) and not conditions.CampaignName("prologue_01", context) and conditions.TurnNumber(context) >= 15
end 

events.SlotTurnStart[#events.SlotTurnStart+1] =
function (context)
	if impl_1104_Campaign_Advice_Warning_Undeveloped_Port_Trigger(context) then
		effect.advance_contextual_advice_thread("1104_Campaign_Advice_Undeveloped_Port_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1107_Campaign_Advice_Warning_Unexploited_Resources_Trigger ]]--

function impl_1107_Campaign_Advice_Warning_Unexploited_Resources_Trigger (context)
		return conditions.RegionIsLocal(context) and (conditions.RegionResourceExists("res_rom_leather", context) or conditions.RegionResourceExists("res_rom_iron", context) or conditions.RegionResourceExists("res_rom_marble", context) or conditions.RegionResourceExists("res_rom_timber", context) or conditions.RegionResourceExists("res_rom_glass", context) or conditions.RegionResourceExists("res_rom_lead", context) or conditions.RegionResourceExists("res_rom_oil", context) or conditions.RegionResourceExists("res_rom_textiles", context) or conditions.RegionResourceExists("res_rom_wine", context)) and not conditions.RegionResourceExploited(context) and TurnNumber > 10 and not conditions.CampaignName("prologue_01", context)
end 

events.RegionTurnStart[#events.RegionTurnStart+1] =
function (context)
	if impl_1107_Campaign_Advice_Warning_Unexploited_Resources_Trigger(context) then
		effect.advance_contextual_advice_thread("1107_Campaign_Advice_Unexploited_Resources_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1109_Campaign_Advice_Fog_Of_War_Trigger ]]--

function impl_1109_Campaign_Advice_Fog_Of_War_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.TurnNumber(context) >= 13 and not conditions.CampaignName("prologue_01", context)
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_1109_Campaign_Advice_Fog_Of_War_Trigger(context) then
		effect.advance_contextual_advice_thread("1109_Campaign_Advice_Fog_Of_War_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1112_Campaign_Advice_Resources_Trigger ]]--

function impl_1112_Campaign_Advice_Resources_Trigger (context)
		return conditions.RegionIsLocal(context) and (conditions.RegionResourceExists("res_rom_leather", context) or conditions.RegionResourceExists("res_rom_iron", context) or conditions.RegionResourceExists("res_rom_marble", context) or conditions.RegionResourceExists("res_rom_timber", context) or conditions.RegionResourceExists("res_rom_glass", context) or conditions.RegionResourceExists("res_rom_lead", context) or conditions.RegionResourceExists("res_rom_oil", context) or conditions.RegionResourceExists("res_rom_textiles", context) or conditions.RegionResourceExists("res_rom_wine", context)) and not conditions.RegionResourceExploited(context) and not conditions.CampaignName("prologue_01", context)
end 

events.RegionSelected[#events.RegionSelected+1] =
function (context)
	if impl_1112_Campaign_Advice_Resources_Trigger(context) then
		effect.advance_contextual_advice_thread("1112_Campaign_Advice_Resources_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1114_Campaign_Advice_Keyboard_Shortcuts_Trigger ]]--

function impl_1114_Campaign_Advice_Keyboard_Shortcuts_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.TurnNumber(context) >= 13 and not conditions.CampaignName("prologue_01", context)
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_1114_Campaign_Advice_Keyboard_Shortcuts_Trigger(context) then
		effect.advance_contextual_advice_thread("1114_Campaign_Advice_Keyboard_Shortcuts_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1118_Campaign_Advice_Warning_Riot_Trigger ]]--

function impl_1118_Campaign_Advice_Warning_Riot_Trigger (context)
		return conditions.RegionIsLocal(context) and conditions.IsPlayerTurn(context) and not conditions.CampaignName("prologue_01", context)
end 

events.RegionRiots[#events.RegionRiots+1] =
function (context)
	if impl_1118_Campaign_Advice_Warning_Riot_Trigger(context) then
		effect.advance_contextual_advice_thread("1118_Campaign_Advice_Warning_Riot_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1119_Campaign_Advice_Warning_Rebellion_Trigger ]]--

function impl_1119_Campaign_Advice_Warning_Rebellion_Trigger (context)
		return conditions.RegionIsLocal(context) and conditions.IsPlayerTurn(context) and not conditions.CampaignName("prologue_01", context)
end 

events.RegionRebels[#events.RegionRebels+1] =
function (context)
	if impl_1119_Campaign_Advice_Warning_Rebellion_Trigger(context) then
		effect.advance_contextual_advice_thread("1119_Campaign_Advice_Warning_Rebellion_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1122_Campaign_Advice_Warning_Bankrupt_Trigger ]]--

function impl_1122_Campaign_Advice_Warning_Bankrupt_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.LosingMoney(context) and conditions.FactionTreasury(context) <= 0 and not conditions.CampaignName("prologue_01", context)
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_1122_Campaign_Advice_Warning_Bankrupt_Trigger(context) then
		effect.advance_contextual_advice_thread("1122_Campaign_Advice_Warning_Bankrupt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1123_Campaign_Advice_Warning_Upkeep_Trigger ]]--

function impl_1123_Campaign_Advice_Warning_Upkeep_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.LosingMoney(context) and conditions.SupportCostsPercentage(context) > 60 and conditions.FactionTreasury(context) > 0 and (conditions.FactionTaxLevel("upper_classes", context) < conditions.TaxLevel("tax_extortionate", context) or conditions.FactionTaxLevel("lower_classes", context) < conditions.TaxLevel("tax_extortionate", context)) and not conditions.CampaignName("prologue_01", context)
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_1123_Campaign_Advice_Warning_Upkeep_Trigger(context) then
		effect.advance_contextual_advice_thread("1123_Campaign_Advice_Warning_Upkeep_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1124_Campaign_Advice_Warning_Bankrupt_Trigger ]]--

function impl_1124_Campaign_Advice_Warning_Bankrupt_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.LosingMoney(context) and conditions.FactionTreasury(context) <= 0 and conditions.UnusedInternationalTradeRoute(context) and not conditions.CampaignName("prologue_01", context)
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_1124_Campaign_Advice_Warning_Bankrupt_Trigger(context) then
		return true
	end
	return false
end

--[[ 1125_Campaign_Advice_Warning_Bankrupt_Trigger ]]--

function impl_1125_Campaign_Advice_Warning_Bankrupt_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.LosingMoney(context) and conditions.SupportCostsPercentage(context) > 60 and conditions.FactionTreasury(context) <= 0 and not conditions.CampaignName("prologue_01", context)
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_1125_Campaign_Advice_Warning_Bankrupt_Trigger(context) then
		effect.advance_contextual_advice_thread("1125_Campaign_Advice_Warning_Bankrupt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1126_Campaign_Advice_Warning_Cashflow_Trigger ]]--

function impl_1126_Campaign_Advice_Warning_Cashflow_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionTreasury(context) < 200 and (conditions.FactionTaxLevel("upper_classes", context) < conditions.TaxLevel("tax_extortionate", context) or conditions.FactionTaxLevel("lower_classes", context) < conditions.TaxLevel("tax_extortionate", context)) and not conditions.CampaignName("prologue_01", context)
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_1126_Campaign_Advice_Warning_Cashflow_Trigger(context) then
		effect.advance_contextual_advice_thread("1126_Campaign_Advice_Warning_Cashflow_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1127_Campaign_Advice_Warning_Trade_Trigger ]]--

function impl_1127_Campaign_Advice_Warning_Trade_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.LosingMoney(context) and conditions.TradeNodeAvailableWorldwide(context) and (conditions.TurnsSinceThreadLastAdvanced("1127_Campaign_Advice_Warning_Trade_Thread", context) == 0 or conditions.TurnsSinceThreadLastAdvanced("1127_Campaign_Advice_Warning_Trade_Thread", context) == 5) and not conditions.CampaignName("prologue_01", context)
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_1127_Campaign_Advice_Warning_Trade_Trigger(context) then
		effect.advance_contextual_advice_thread("1127_Campaign_Advice_Warning_Trade_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1128_Campaign_Advice_Warning_Adjacent_Rebellion_Trigger ]]--

function impl_1128_Campaign_Advice_Warning_Adjacent_Rebellion_Trigger (context)
		return not conditions.RegionIsLocal(context) and conditions.IsPlayerTurn(context) and conditions.AdjacentRegionRebelling(context) and not conditions.CampaignName("prologue_01", context)
end 

events.RegionTurnStart[#events.RegionTurnStart+1] =
function (context)
	if impl_1128_Campaign_Advice_Warning_Adjacent_Rebellion_Trigger(context) then
		effect.advance_contextual_advice_thread("1128_Campaign_Advice_Warning_Rebellion_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1130_Campaign_Advice_Warning_Region_Wealth_Trigger ]]--

function impl_1130_Campaign_Advice_Warning_Region_Wealth_Trigger (context)
		return conditions.RegionWealthDecrease(context) and conditions.RegionIsLocal(context) and not conditions.RegionTaxExempt(context) and not conditions.CampaignName("prologue_01", context) and conditions.TurnNumber(context) >= 12
end 

events.RegionTurnStart[#events.RegionTurnStart+1] =
function (context)
	if impl_1130_Campaign_Advice_Warning_Region_Wealth_Trigger(context) then
		return true
	end
	return false
end

--[[ 1136_Campaign_Advice_Warning_Cultural_Unrest_Trigger ]]--

function impl_1136_Campaign_Advice_Warning_Cultural_Unrest_Trigger (context)
		return conditions.RegionIsLocal(context) and not conditions.RegionReligionIsStateReligion(context) and (conditions.TurnsSinceThreadLastAdvanced("1136_Campaign_Advice_Warning_Cultural_Unrest_Thread", context) == 0 or conditions.TurnsSinceThreadLastAdvanced("1136_Campaign_Advice_Warning_Cultural_Unrest_Thread", context) == 5) and not conditions.CampaignName("prologue_01", context)
end 

events.RegionTurnStart[#events.RegionTurnStart+1] =
function (context)
	if impl_1136_Campaign_Advice_Warning_Cultural_Unrest_Trigger(context) then
		return true
	end
	return false
end

--[[ 1142b_Campaign_Advice_Trade_Route_Raided_Trigger ]]--

function impl_1142b_Campaign_Advice_Trade_Route_Raided_Trigger (context)
		return conditions.TradeRouteIsEnemy(context) and conditions.IsPlayerTurn(context) and not conditions.CampaignName("prologue_01", context)
end 

events.SeaTradeRouteRaided[#events.SeaTradeRouteRaided+1] =
function (context)
	if impl_1142b_Campaign_Advice_Trade_Route_Raided_Trigger(context) then
		effect.advance_contextual_advice_thread("1142_Campaign_Advice_Trade_Route_Raided_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1143_Campaign_Advice_Trade_Route_Raided_Trigger ]]--

function impl_1143_Campaign_Advice_Trade_Route_Raided_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.SeaTradeRouteRaided(context) and not conditions.CampaignName("prologue_01", context)
end 

events.FactionRoundStart[#events.FactionRoundStart+1] =
function (context)
	if impl_1143_Campaign_Advice_Trade_Route_Raided_Trigger(context) then
		effect.advance_contextual_advice_thread("1143_Campaign_Advice_Trade_Route_Raided_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1147_Campaign_Advice_Trade_Nodes_Trigger ]]--

function impl_1147_Campaign_Advice_Trade_Nodes_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.IsPlayerTurn(context) and conditions.FactionHasTradeShipNotInTradeNode(context) and conditions.TradeNodeAvailableWorldwide(context) and not conditions.CampaignName("prologue_01", context)
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_1147_Campaign_Advice_Trade_Nodes_Trigger(context) then
		effect.advance_contextual_advice_thread("1147_Campaign_Advice_Trade_Nodes_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1148_Campaign_Advice_Port_Blockaded_Trigger ]]--

function impl_1148_Campaign_Advice_Port_Blockaded_Trigger (context)
		return not conditions.SlotIsLocal(context) and not conditions.SlotIsAlliedCampaign(context) and conditions.IsBuildingInChain("port-navy", context) and conditions.PortBlockadedLocal(context) and not conditions.CampaignName("prologue_01", context)
end 

events.SlotRoundStart[#events.SlotRoundStart+1] =
function (context)
	if impl_1148_Campaign_Advice_Port_Blockaded_Trigger(context) then
		effect.advance_contextual_advice_thread("1148_Campaign_Advice_Port_Blockaded_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1149_Campaign_Advice_Port_Blockaded_Trigger ]]--

function impl_1149_Campaign_Advice_Port_Blockaded_Trigger (context)
		return conditions.SlotIsLocal(context) and conditions.IsBuildingInChain("port-navy", context) and conditions.PortBlockaded(context) and not conditions.CampaignName("prologue_01", context)
end 

events.SlotRoundStart[#events.SlotRoundStart+1] =
function (context)
	if impl_1149_Campaign_Advice_Port_Blockaded_Trigger(context) then
		effect.advance_contextual_advice_thread("1149_Campaign_Advice_Port_Blockaded_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1167_Campaign_Advice_Warning_Ally_Betrayal_Trigger ]]--

function impl_1167_Campaign_Advice_Warning_Ally_Betrayal_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterAttacksAlly[#events.CharacterAttacksAlly+1] =
function (context)
	if impl_1167_Campaign_Advice_Warning_Ally_Betrayal_Trigger(context) then
		effect.advance_contextual_advice_thread("1167_Campaign_Advice_Warning_Ally_Betrayal_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1185_Campaign_Advice_Warning_Infrastructure_Trigger ]]--

function impl_1185_Campaign_Advice_Warning_Infrastructure_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.LosingMoney(context) and conditions.FactionTreasury(context) <= 2000 and conditions.TaxCollectionLimited(context) and not conditions.CampaignName("prologue_01", context)
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_1185_Campaign_Advice_Warning_Infrastructure_Trigger(context) then
		effect.advance_contextual_advice_thread("1185_Campaign_Advice_Warning_Infrastructure_Thread", 1, context)
		return true
	end
	return false
end

--[[ 1216_Campaign_Advice_Zones_Of_Control_Trigger ]]--

function impl_1216_Campaign_Advice_Zones_Of_Control_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and (conditions.CharacterType("General", context) or conditions.CharacterType("colonel", context) or conditions.CharacterType("admiral", context) or conditions.CharacterType("captain", context)) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterSelected[#events.CharacterSelected+1] =
function (context)
	if impl_1216_Campaign_Advice_Zones_Of_Control_Trigger(context) then
		return true
	end
	return false
end

--[[ 2189_Campaign_Advice_Encyclopaedia_Trigger ]]--

function impl_2189_Campaign_Advice_Encyclopaedia_Trigger (context)
		return conditions.IsComponentType("button_encyclopedia", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_2189_Campaign_Advice_Encyclopaedia_Trigger(context) then
		effect.advance_contextual_advice_thread("2189_Campaign_Advice_Encyclopaedia_Thread", 1, context)
		return true
	end
	return false
end

--[[ 2192_Campaign_Advice_Dilemmas_Trigger ]]--

function impl_2192_Campaign_Advice_Dilemmas_Trigger (context)
		return not conditions.CampaignName("prologue_01", context)
end 

events.IncomingMessage[#events.IncomingMessage+1] =
function (context)
	if impl_2192_Campaign_Advice_Dilemmas_Trigger(context) then
		return true
	end
	return false
end

--[[ 2195_Campaign_Advice_Passive_Spying_Trigger ]]--

function impl_2195_Campaign_Advice_Passive_Spying_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.TurnNumber(context) >= 13 and not conditions.CampaignName("prologue_01", context)
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_2195_Campaign_Advice_Passive_Spying_Trigger(context) then
		effect.advance_contextual_advice_thread("2195_Campaign_Advice_Passive_Spying_Thread", 1, context)
		return true
	end
	return false
end

--[[ 2197_Campaign_Advice_Legendary_Building_Trigger ]]--

function impl_2197_Campaign_Advice_Legendary_Building_Trigger (context)
		return  false
end 

events.BuildingCompleted[#events.BuildingCompleted+1] =
function (context)
	if impl_2197_Campaign_Advice_Legendary_Building_Trigger(context) then
		effect.advance_contextual_advice_thread("2197_Campaign_Advice_Legendary_Building_Thread", 1, context)
		return true
	end
	return false
end

--[[ 2198_Campaign_Advice_Replenishment_Advice_Trigger ]]--

function impl_2198_Campaign_Advice_Replenishment_Advice_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.CharacterArmyCouldReplenishFromBattle(context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_2198_Campaign_Advice_Replenishment_Advice_Trigger(context) then
		effect.advance_contextual_advice_thread("2198_Campaign_Advice_Replenishment_Advice_Thread", 1, context)
		return true
	end
	return false
end

--[[ 2213_Campaign_Advice_New_Protectorate_Trigger ]]--

function impl_2213_Campaign_Advice_New_Protectorate_Trigger (context)
		return conditions.IsPlayerTurn(context) and not conditions.CampaignName("prologue_01", context)
end 

events.ClanBecomesVassal[#events.ClanBecomesVassal+1] =
function (context)
	if impl_2213_Campaign_Advice_New_Protectorate_Trigger(context) then
		effect.advance_contextual_advice_thread("2213_Campaign_Advice_New_Protectorate_Thread", 1, context)
		return true
	end
	return false
end

--[[ 2214_Campaign_Advice_Attrition_Trigger ]]--

function impl_2214_Campaign_Advice_Attrition_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.IsPlayerTurn(context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterEntersAttritionalArea[#events.CharacterEntersAttritionalArea+1] =
function (context)
	if impl_2214_Campaign_Advice_Attrition_Trigger(context) then
		return true
	end
	return false
end

--[[ 2216_Campaign_Advice_Effects_Bundles_Trigger ]]--

function impl_2216_Campaign_Advice_Effects_Bundles_Trigger (context)
		return (conditions.IsComponentType("effect1", context) or conditions.IsComponentType("effect2", context) or conditions.IsComponentType("effect3", context) or conditions.IsComponentType("effect4", context) or conditions.IsComponentType("effect5", context))
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_2216_Campaign_Advice_Effects_Bundles_Trigger(context) then
		effect.advance_contextual_advice_thread("2216_Campaign_Advice_Effects_Bundles_Thread", 1, context)
		return true
	end
	return false
end

--[[ 2218_Campaign_Advice_Skills_Tree_Trigger ]]--

function impl_2218_Campaign_Advice_Skills_Tree_Trigger (context)
		return conditions.IsComponentType("character_skills", context) and not conditions.CampaignName("prologue_01", context)
end 

events.PanelOpenedCampaign[#events.PanelOpenedCampaign+1] =
function (context)
	if impl_2218_Campaign_Advice_Skills_Tree_Trigger(context) then
		effect.advance_contextual_advice_thread("2218_Campaign_Advice_Skills_Tree_Thread", 1, context)
		return true
	end
	return false
end

--[[ 2221_Campaign_Advice_Fleets_Reveal_Trigger ]]--

function impl_2221_Campaign_Advice_Fleets_Reveal_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and (conditions.CharacterType("General", context) or conditions.CharacterType("colonel", context)) and conditions.IsAdmiral(context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterSelected[#events.CharacterSelected+1] =
function (context)
	if impl_2221_Campaign_Advice_Fleets_Reveal_Trigger(context) then
		effect.advance_contextual_advice_thread("2221_Campaign_Advice_Fleets_Reveal_Thread", 1, context)
		return true
	end
	return false
end

--[[ 2222_Campaign_Advice_Natural_Disasters_Trigger ]]--

function impl_2222_Campaign_Advice_Natural_Disasters_Trigger (context)
		return conditions.IsComponentType("events_dropdown", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_2222_Campaign_Advice_Natural_Disasters_Trigger(context) then
		effect.advance_contextual_advice_thread("2222_Campaign_Advice_Natural_Disasters_Thread", 1, context)
		return true
	end
	return false
end

--[[ 2225_Campaign_Advice_Region_Growth_Trigger ]]--

function impl_2225_Campaign_Advice_Region_Growth_Trigger (context)
		return conditions.IsComponentType("province_details_panel", context) and not conditions.CampaignName("prologue_01", context)
end 

events.PanelOpenedCampaign[#events.PanelOpenedCampaign+1] =
function (context)
	if impl_2225_Campaign_Advice_Region_Growth_Trigger(context) then
		effect.advance_contextual_advice_thread("2225_Campaign_Advice_Region_Growth_Thread", 1, context)
		return true
	end
	return false
end

--[[ 2228_Campaign_Advice_Experience_Sea_Trigger ]]--

function impl_2228_Campaign_Advice_Experience_Sea_Trigger (context)
		return conditions.CharacterIsLocalCampaign(context) and conditions.IsAdmiral(context) and not conditions.CampaignName("prologue_01", context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_2228_Campaign_Advice_Experience_Sea_Trigger(context) then
		effect.advance_contextual_advice_thread("2228_Campaign_Advice_Experience_Sea_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3000_TWRII_Faction_Intro_Rome_1_Trigger ]]--

function impl_3000_TWRII_Faction_Intro_Rome_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_rome", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3000_TWRII_Faction_Intro_Rome_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3000_TWRII_Faction_Intro_Rome_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3001_TWRII_Faction_Intro_Carthage_1_Trigger ]]--

function impl_3001_TWRII_Faction_Intro_Carthage_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_carthage", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3001_TWRII_Faction_Intro_Carthage_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3001_TWRII_Faction_Intro_Carthage_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3002_TWRII_Faction_Intro_Egypt_1_Trigger ]]--

function impl_3002_TWRII_Faction_Intro_Egypt_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_ptolemaics", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3002_TWRII_Faction_Intro_Egypt_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3002_TWRII_Faction_Intro_Egypt_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3003_TWRII_Faction_Intro_Macedon_1_Trigger ]]--

function impl_3003_TWRII_Faction_Intro_Macedon_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_macedon", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3003_TWRII_Faction_Intro_Macedon_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3003_TWRII_Faction_Intro_Macedon_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3004_TWRII_Faction_Intro_Britannia_1_Trigger ]]--

function impl_3004_TWRII_Faction_Intro_Britannia_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_iceni", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3004_TWRII_Faction_Intro_Britannia_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3004_TWRII_Faction_Intro_Britannia_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3005_TWRII_Faction_Intro_Gaul_1_Trigger ]]--

function impl_3005_TWRII_Faction_Intro_Gaul_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_arverni", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3005_TWRII_Faction_Intro_Gaul_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3005_TWRII_Faction_Intro_Gaul_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3006_TWRII_Faction_Intro_Germania_1_Trigger ]]--

function impl_3006_TWRII_Faction_Intro_Germania_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_suebi", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3006_TWRII_Faction_Intro_Germania_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3006_TWRII_Faction_Intro_Germania_1_Trigger", 1, context)
		return true
	end
	return false
end

--[[ 3007_TWRII_Faction_Intro_Parthia_1_Trigger ]]--

function impl_3007_TWRII_Faction_Intro_Parthia_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_parthia", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3007_TWRII_Faction_Intro_Parthia_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3007_TWRII_Faction_Intro_Parthia_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3008_TWRII_Faction_Intro_Pontus_1_Trigger ]]--

function impl_3008_TWRII_Faction_Intro_Pontus_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_pontus", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3008_TWRII_Faction_Intro_Pontus_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3008_TWRII_Faction_Intro_Pontus_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3009_TWRII_Faction_Intro_Baktria_1_Trigger ]]--

function impl_3009_TWRII_Faction_Intro_Baktria_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_baktria", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3009_TWRII_Faction_Intro_Baktria_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3009_TWRII_Faction_Intro_Baktria_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3010_TWRII_Faction_Intro_Athens_1_Trigger ]]--

function impl_3010_TWRII_Faction_Intro_Athens_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_athens", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3010_TWRII_Faction_Intro_Athens_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3010_TWRII_Faction_Intro_Athens_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3011_TWRII_Faction_Intro_Sparta_1_Trigger ]]--

function impl_3011_TWRII_Faction_Intro_Sparta_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_sparta", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3011_TWRII_Faction_Intro_Sparta_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3011_TWRII_Faction_Intro_Sparta_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3012_TWRII_Faction_Intro_Epirus_1_Trigger ]]--

function impl_3012_TWRII_Faction_Intro_Epirus_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_epirus", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3012_TWRII_Faction_Intro_Epirus_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3012_TWRII_Faction_Intro_Epirus_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3013_TWRII_Faction_Intro_Seleucids_1_Trigger ]]--

function impl_3013_TWRII_Faction_Intro_Seleucids_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_seleucid", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3013_TWRII_Faction_Intro_Seleucids_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3013_TWRII_Faction_Intro_Seleucids_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3014_TWRII_Faction_Intro_Scythians_1_Trigger ]]--

function impl_3014_TWRII_Faction_Intro_Scythians_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_scythia", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3014_TWRII_Faction_Intro_Scythians_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3014_TWRII_Faction_Intro_Scythians_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3015_TWRII_Faction_Intro_Massagetae_1_Trigger ]]--

function impl_3015_TWRII_Faction_Intro_Massagetae_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_massagetae", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3015_TWRII_Faction_Intro_Massagetae_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3015_TWRII_Faction_Intro_Massagetae_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3016_TWRII_Faction_Intro_Roxolani_1_Trigger ]]--

function impl_3016_TWRII_Faction_Intro_Roxolani_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_roxolani", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3016_TWRII_Faction_Intro_Roxolani_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3016_TWRII_Faction_Intro_Roxolani_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3017_TWRII_Faction_Intro_Galatia_1_Trigger ]]--

function impl_3017_TWRII_Faction_Intro_Galatia_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_galatia", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3017_TWRII_Faction_Intro_Galatia_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3017_TWRII_Faction_Intro_Galatia_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3018_TWRII_Faction_Intro_Nervii_1_Trigger ]]--

function impl_3018_TWRII_Faction_Intro_Nervii_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_nervii", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3018_TWRII_Faction_Intro_Nervii_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3018_TWRII_Faction_Intro_Nervii_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3019_TWRII_Faction_Intro_Boii_1_Trigger ]]--

function impl_3019_TWRII_Faction_Intro_Boii_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_boii", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3019_TWRII_Faction_Intro_Boii_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3019_TWRII_Faction_Intro_Boii_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3020_TWRII_Gaul_Faction_Intro_Rome_1_Trigger ]]--

function impl_3020_TWRII_Gaul_Faction_Intro_Rome_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("gaul_rome", context) and conditions.CampaignName("main_gaul", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3020_TWRII_Gaul_Faction_Intro_Rome_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3020_TWRII_Gaul_Faction_Intro_Rome_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3021_TWRII_Gaul_Faction_Intro_Arverni_1_Trigger ]]--

function impl_3021_TWRII_Gaul_Faction_Intro_Arverni_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("gaul_arverni", context) and conditions.CampaignName("main_gaul", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3021_TWRII_Gaul_Faction_Intro_Arverni_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3021_TWRII_Gaul_Faction_Intro_Arverni_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3022_TWRII_Gaul_Faction_Intro_Nervii_1_Trigger ]]--

function impl_3022_TWRII_Gaul_Faction_Intro_Nervii_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("gaul_nervii", context) and conditions.CampaignName("main_gaul", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3022_TWRII_Gaul_Faction_Intro_Nervii_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3022_TWRII_Gaul_Faction_Intro_Nervii_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3023_TWRII_Gaul_Faction_Intro_Suebi_1_Trigger ]]--

function impl_3023_TWRII_Gaul_Faction_Intro_Suebi_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("gaul_suebi", context) and conditions.CampaignName("main_gaul", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3023_TWRII_Gaul_Faction_Intro_Suebi_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3023_TWRII_Gaul_Faction_Intro_Suebi_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3024_TWRII_Faction_Intro_Syracuse_1_Trigger ]]--

function impl_3024_TWRII_Faction_Intro_Syracuse_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_syracuse", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3024_TWRII_Faction_Intro_Syracuse_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3024_TWRII_Faction_Intro_Syracuse_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3025_TWRII_Faction_Intro_Lusitani_1_Trigger ]]--

function impl_3025_TWRII_Faction_Intro_Lusitani_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_lusitani", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3025_TWRII_Faction_Intro_Lusitani_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3025_TWRII_Faction_Intro_Lusitani_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3026_TWRII_Faction_Intro_Arevaci_1_Trigger ]]--

function impl_3026_TWRII_Faction_Intro_Arevaci_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_arevaci", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3026_TWRII_Faction_Intro_Arevaci_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3026_TWRII_Faction_Intro_Arevaci_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3080_TWRII_Faction_Intro_Tylis_1_Trigger ]]--

function impl_3080_TWRII_Faction_Intro_Tylis_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_tylis", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3080_TWRII_Faction_Intro_Tylis_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3080_TWRII_Faction_Intro_Tylis_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3081_TWRII_Faction_Intro_Odrysian_Kingdom_1_Trigger ]]--

function impl_3081_TWRII_Faction_Intro_Odrysian_Kingdom_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_odryssia", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3081_TWRII_Faction_Intro_Odrysian_Kingdom_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3081_TWRII_Faction_Intro_Odrysian_Kingdom_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3082_TWRII_Faction_Intro_Getae_1_Trigger ]]--

function impl_3082_TWRII_Faction_Intro_Getae_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_getae", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3082_TWRII_Faction_Intro_Getae_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3082_TWRII_Faction_Intro_Getae_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3083_TWRII_Faction_Intro_Ardiaei_1_Trigger ]]--

function impl_3083_TWRII_Faction_Intro_Ardiaei_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_ardiaei", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3083_TWRII_Faction_Intro_Ardiaei_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3083_TWRII_Faction_Intro_Ardiaei_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3085_TWRII_Faction_Intro_Colchis_1_Trigger ]]--

function impl_3085_TWRII_Faction_Intro_Colchis_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_colchis", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3085_TWRII_Faction_Intro_Colchis_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3085_TWRII_Faction_Intro_Colchis_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3086_TWRII_Faction_Intro_Pergamon_1_Trigger ]]--

function impl_3086_TWRII_Faction_Intro_Pergamon_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_pergamon", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3086_TWRII_Faction_Intro_Pergamon_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3086_TWRII_Faction_Intro_Pergamon_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3087_TWRII_Faction_Intro_Cimmeria_1_Trigger ]]--

function impl_3087_TWRII_Faction_Intro_Cimmeria_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_cimmeria", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3087_TWRII_Faction_Intro_Cimmeria_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3087_TWRII_Faction_Intro_Cimmeria_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3088_TWRII_Faction_Intro_Massilia_1_Trigger ]]--

function impl_3088_TWRII_Faction_Intro_Massilia_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_massilia", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3088_TWRII_Faction_Intro_Massilia_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3088_TWRII_Faction_Intro_Massilia_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 3089_TWRII_Faction_Intro_Armenia_1_Trigger ]]--

function impl_3089_TWRII_Faction_Intro_Armenia_1_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_armenia", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_3089_TWRII_Faction_Intro_Armenia_1_Trigger(context) then
		effect.advance_contextual_advice_thread("3089_TWRII_Faction_Intro_Armenia_1_Thread", 1, context)
		return true
	end
	return false
end

--[[ 4000_TWRII_Faction_Intro__Kush_Trigger ]]--

function impl_4000_TWRII_Faction_Intro__Kush_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_kush", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_4000_TWRII_Faction_Intro__Kush_Trigger(context) then
		effect.advance_contextual_advice_thread("4000_TWRII_Faction_Intro__Kush_Thread", 1, context)
		return true
	end
	return false
end

--[[ 4001_TWRII_Faction_Intro__Masaesyli_Trigger ]]--

function impl_4001_TWRII_Faction_Intro__Masaesyli_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_masaesyli", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_4001_TWRII_Faction_Intro__Masaesyli_Trigger(context) then
		effect.advance_contextual_advice_thread("4001_TWRII_Faction_Intro__Masaesyli_Thread", 1, context)
		return true
	end
	return false
end

--[[ 4002_TWRII_Faction_Intro__Saba_Trigger ]]--

function impl_4002_TWRII_Faction_Intro__Saba_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_saba", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_4002_TWRII_Faction_Intro__Saba_Trigger(context) then
		effect.advance_contextual_advice_thread("4002_TWRII_Faction_Intro__Saba_Thread", 1, context)
		return true
	end
	return false
end

--[[ 4003_TWRII_Faction_Intro__Nabatea_Trigger ]]--

function impl_4003_TWRII_Faction_Intro__Nabatea_Trigger (context)
		return conditions.FactionIsLocal(context) and conditions.FactionName("rom_nabatea", context) and conditions.CampaignName("main_rome", context) and conditions.TurnNumber(context) == 1
end 

events.FactionTurnStart[#events.FactionTurnStart+1] =
function (context)
	if impl_4003_TWRII_Faction_Intro__Nabatea_Trigger(context) then
		effect.advance_contextual_advice_thread("4003_TWRII_Faction_Intro__Nabatea_Thread", 1, context)
		return true
	end
	return false
end

--[[ 5000_Advice_Touch_Controls_Trigger ]]--

function impl_5000_Advice_Touch_Controls_Trigger (context)
		return true
end 

events.TouchUsed[#events.TouchUsed+1] =
function (context)
	if impl_5000_Advice_Touch_Controls_Trigger(context) then
		effect.advance_contextual_advice_thread("5000_Advice_Touch_Controls_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8000_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8000_Congrats_Advice_Generic_Thread_trigger (context)
		return context:garrison_residence():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:garrison_residence():faction():model():faction_is_local(context:garrison_residence():faction():name()) and ((faction_name_in_state_list(context:garrison_residence():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:garrison_residence():faction():name(), successor_states_factions))) 
end 

events.BuildingCompleted[#events.BuildingCompleted+1] =
function (context)
	if impl_8000_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8000_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8001_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8001_Congrats_Advice_Generic_Thread_trigger (context)
		return context:unit():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:unit():faction():model():faction_is_local(context:unit():faction():name()) and ((faction_name_in_state_list(context:unit():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:unit():faction():name(), successor_states_factions)))
end 

events.UnitTrained[#events.UnitTrained+1] =
function (context)
	if impl_8001_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8001_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8002_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8002_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or  (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion"))
end 

events.CharacterCreated[#events.CharacterCreated+1] =
function (context)
	if impl_8002_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8002_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8003_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8003_Congrats_Advice_Generic_Thread_trigger (context)
		return context:faction():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and ((faction_name_in_state_list(context:faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:faction():name(), successor_states_factions)))
end 

events.ResearchCompleted[#events.ResearchCompleted+1] =
function (context)
	if impl_8003_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8003_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8004_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8004_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and context:is_alliance() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8004_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8004_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8005_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8005_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and context:is_trade_agreement() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8005_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8005_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8006_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8006_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and context:is_military_access() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8006_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8006_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8007_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8007_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions)))
end 

events.FactionLeaderSignsPeaceTreaty[#events.FactionLeaderSignsPeaceTreaty+1] =
function (context)
	if impl_8007_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8007_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8009_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8009_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions)))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8009_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8009_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8017_Congrats_Advice_Generic_Thread_1_trigger ]]--

function impl_8017_Congrats_Advice_Generic_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_army" and context:mission_result_success())
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8017_Congrats_Advice_Generic_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8017_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8017_Congrats_Advice_Generic_Thread_2_trigger ]]--

function impl_8017_Congrats_Advice_Generic_Thread_2_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_settlement" and  context:mission_result_success())
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if impl_8017_Congrats_Advice_Generic_Thread_2_trigger(context) then
		effect.advance_contextual_advice_thread("8017_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8018_Congrats_Advice_Generic_Thread_1_trigger ]]--

function impl_8018_Congrats_Advice_Generic_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_army" and context:mission_result_critial_success())
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8018_Congrats_Advice_Generic_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8018_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8018_Congrats_Advice_Generic_Thread_2_trigger ]]--

function impl_8018_Congrats_Advice_Generic_Thread_2_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_settlement" and context:mission_result_critial_success())
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if impl_8018_Congrats_Advice_Generic_Thread_2_trigger(context) then
		effect.advance_contextual_advice_thread("8018_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8019_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8019_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_character" and context:mission_result_critial_success())
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8019_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8019_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8020_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8020_Congrats_Advice_Generic_Thread_trigger (context)
		return context:faction():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and ((faction_name_in_state_list(context:faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:faction():name(), successor_states_factions)))
end 

events.MissionSucceeded[#events.MissionSucceeded+1] =
function (context)
	if impl_8020_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8020_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8022_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8022_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and char_is_general_with_army(context:character())
end 

events.CharacterDisembarksNavy[#events.CharacterDisembarksNavy+1] =
function (context)
	if impl_8022_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8022_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8024_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8024_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and char_is_general(context:character())
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if impl_8024_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8024_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8025_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8025_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion"))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if impl_8025_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8025_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8027_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8027_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and char_is_general(context:character())
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if impl_8027_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8027_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8028_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8028_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion"))
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if impl_8028_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8028_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8031_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8031_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:faction():name(), successor_states_factions)))
end 

events.CharacterBlockadedPort[#events.CharacterBlockadedPort+1] =
function (context)
	if impl_8031_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8031_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8037_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8037_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and context:character():is_faction_leader() and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and (context:character():faction():treasury() >=6000 and not context:character():faction():losing_money()) and conditions.IsPlayerTurn(context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if impl_8037_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8037_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8041_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8041_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and char_is_general_with_army(context:character()) and (context:character():model():pending_battle():ambush_battle()) and char_is_attacker(context:character():model():pending_battle()) and attacker_victory(context:character():model():pending_battle()) 
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8041_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8041_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8042_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8042_Congrats_Advice_Generic_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and ((faction_name_in_state_list(context:character():faction():name(), generic_states_factions)) or (faction_name_in_state_list(context:character():faction():name(), successor_states_factions))) and char_is_general_with_army(context:character()) and (context:character():model():pending_battle():ambush_battle()) and char_is_defender(context:character():model():pending_battle()) and defender_victory(context:character():model():pending_battle()) 
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8042_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8042_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8053_Congrats_Advice_Generic_Thread_trigger ]]--

function impl_8053_Congrats_Advice_Generic_Thread_trigger (context)
		return conditions.IsComponentType("button_encyclopedia", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_8053_Congrats_Advice_Generic_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8053_Congrats_Advice_Generic_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8055_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8055_Congrats_Advice_Rome_Thread_trigger (context)
		return context:garrison_residence():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:garrison_residence():faction():model():faction_is_local(context:garrison_residence():faction():name()) and faction_name_in_state_list(context:garrison_residence():faction():name(), roman_states_factions)
end 

events.BuildingCompleted[#events.BuildingCompleted+1] =
function (context)
	if impl_8055_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8055_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8056_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8056_Congrats_Advice_Rome_Thread_trigger (context)
		return context:unit():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:unit():faction():model():faction_is_local(context:unit():faction():name()) and faction_name_in_state_list(context:unit():faction():name(), roman_states_factions)
end 

events.UnitTrained[#events.UnitTrained+1] =
function (context)
	if impl_8056_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8056_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8057_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8057_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and is_in_state_list((context:character()), roman_states_factions) and conditions.CharacterIsLocalCampaign(context) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.IsPlayerTurn(context)
end 

events.CharacterCreated[#events.CharacterCreated+1] =
function (context)
	if impl_8057_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8057_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8058_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8058_Congrats_Advice_Rome_Thread_trigger (context)
		return context:faction():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and faction_name_in_state_list(context:faction():name(), roman_states_factions)
end 

events.ResearchCompleted[#events.ResearchCompleted+1] =
function (context)
	if impl_8058_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8058_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8059_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8059_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and faction_name_in_state_list(context:character():faction():name(), roman_states_factions) and context:is_alliance() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8059_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8059_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8060_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8060_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and faction_name_in_state_list(context:character():faction():name(), roman_states_factions) and context:is_trade_agreement() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8060_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8060_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8061_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8061_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and faction_name_in_state_list(context:character():faction():name(), roman_states_factions) and context:is_military_access() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8061_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8061_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8062_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8062_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), roman_states_factions)
end 

events.FactionLeaderSignsPeaceTreaty[#events.FactionLeaderSignsPeaceTreaty+1] =
function (context)
	if impl_8062_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8062_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8064_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8064_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), roman_states_factions)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8064_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8064_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8072_Congrats_Advice_Rome_Thread_1_trigger ]]--

function impl_8072_Congrats_Advice_Rome_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), roman_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_army" and context:mission_result_success())
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8072_Congrats_Advice_Rome_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8072_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8072_Congrats_Advice_Rome_Thread_2_trigger ]]--

function impl_8072_Congrats_Advice_Rome_Thread_2_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), roman_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_settlement" and  context:mission_result_success())
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if impl_8072_Congrats_Advice_Rome_Thread_2_trigger(context) then
		effect.advance_contextual_advice_thread("8072_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8073_Congrats_Advice_Rome_Thread_1_trigger ]]--

function impl_8073_Congrats_Advice_Rome_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), roman_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_army" and context:mission_result_critial_success())
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8073_Congrats_Advice_Rome_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8073_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8073_Congrats_Advice_Rome_Thread_2_trigger ]]--

function impl_8073_Congrats_Advice_Rome_Thread_2_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), roman_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_settlement" and context:mission_result_critial_success())
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if impl_8073_Congrats_Advice_Rome_Thread_2_trigger(context) then
		effect.advance_contextual_advice_thread("8073_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8074_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8074_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), roman_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_character" and context:mission_result_critial_success())
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8074_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8074_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8075_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8075_Congrats_Advice_Rome_Thread_trigger (context)
		return context:faction():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and faction_name_in_state_list(context:faction():name(), roman_states_factions)
end 

events.MissionSucceeded[#events.MissionSucceeded+1] =
function (context)
	if impl_8075_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8075_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8077_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8077_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), roman_states_factions) and char_is_general_with_army(context:character())
end 

events.CharacterDisembarksNavy[#events.CharacterDisembarksNavy+1] =
function (context)
	if impl_8077_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8077_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8079_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8079_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), roman_states_factions) and char_is_general(context:character())
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if impl_8079_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8079_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8080_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8080_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), roman_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion"))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if impl_8080_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8080_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8082_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8082_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), roman_states_factions) and char_is_general(context:character())
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if impl_8082_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8082_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8083_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8083_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), roman_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion"))
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if impl_8083_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8083_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8086_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8086_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), roman_states_factions)
end 

events.CharacterBlockadedPort[#events.CharacterBlockadedPort+1] =
function (context)
	if impl_8086_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8086_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8092_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8092_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and (context:character():is_faction_leader() and is_in_state_list((context:character()), roman_states_factions)) and conditions.CharacterIsLocalCampaign(context) and (context:character():faction():treasury() >=6000 and not context:character():faction():losing_money()) and conditions.IsPlayerTurn(context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if impl_8092_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8092_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8095_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8095_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), roman_states_factions) and char_is_general_with_army(context:character()) and (context:character():model():pending_battle():ambush_battle()) and attacker_victory(context:character():model():pending_battle()) 
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8095_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8095_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8098_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8098_Congrats_Advice_Rome_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), roman_states_factions) and char_is_general_with_army(context:character()) and context:character():model():pending_battle():seige_battle() and char_is_attacker(context:character()) and attacker_victory(context:character():model():pending_battle())  
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8098_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8098_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8108_Congrats_Advice_Rome_Thread_trigger ]]--

function impl_8108_Congrats_Advice_Rome_Thread_trigger (context)
		return context:faction():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and faction_name_in_state_list(context:faction():name(), roman_states_factions)
end 

events.ResearchCompleted[#events.ResearchCompleted+1] =
function (context)
	if impl_8108_Congrats_Advice_Rome_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8108_Congrats_Advice_Rome_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8110_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8110_Congrats_Advice_Greek_Thread_trigger (context)
		return context:garrison_residence():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:garrison_residence():faction():model():faction_is_local(context:garrison_residence():faction():name()) and faction_name_in_state_list(context:garrison_residence():faction():name(), greek_states_factions)
end 

events.BuildingCompleted[#events.BuildingCompleted+1] =
function (context)
	if impl_8110_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8110_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8111_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8111_Congrats_Advice_Greek_Thread_trigger (context)
		return context:unit():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:unit():faction():model():faction_is_local(context:unit():faction():name()) and faction_name_in_state_list(context:unit():faction():name(), greek_states_factions)
end 

events.UnitTrained[#events.UnitTrained+1] =
function (context)
	if impl_8111_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8111_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8112_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8112_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and is_in_state_list((context:character()), greek_states_factions) and conditions.CharacterIsLocalCampaign(context) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.IsPlayerTurn(context)
end 

events.CharacterCreated[#events.CharacterCreated+1] =
function (context)
	if impl_8112_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8112_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8113_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8113_Congrats_Advice_Greek_Thread_trigger (context)
		return context:faction():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and faction_name_in_state_list(context:faction():name(), greek_states_factions)
end 

events.ResearchCompleted[#events.ResearchCompleted+1] =
function (context)
	if impl_8113_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8113_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8114_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8114_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and faction_name_in_state_list(context:character():faction():name(), greek_states_factions) and context:is_alliance() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8114_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8114_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8115_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8115_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and faction_name_in_state_list(context:character():faction():name(), greek_states_factions) and context:is_trade_agreement() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8115_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8115_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8116_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8116_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and faction_name_in_state_list(context:character():faction():name(), greek_states_factions) and context:is_military_access() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8116_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8116_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8117_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8117_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), greek_states_factions)
end 

events.FactionLeaderSignsPeaceTreaty[#events.FactionLeaderSignsPeaceTreaty+1] =
function (context)
	if impl_8117_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8117_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8119_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8119_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), greek_states_factions)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8119_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8119_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8127_Congrats_Advice_Greek_Thread_1_trigger ]]--

function impl_8127_Congrats_Advice_Greek_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), greek_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_army" and context:mission_result_success())
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8127_Congrats_Advice_Greek_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8127_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8127_Congrats_Advice_Greek_Thread_2_trigger ]]--

function impl_8127_Congrats_Advice_Greek_Thread_2_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), greek_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_settlement" and  context:mission_result_success())
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if impl_8127_Congrats_Advice_Greek_Thread_2_trigger(context) then
		effect.advance_contextual_advice_thread("8127_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8128_Congrats_Advice_Greek_Thread_1_trigger ]]--

function impl_8128_Congrats_Advice_Greek_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), greek_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_army" and context:mission_result_critial_success())
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8128_Congrats_Advice_Greek_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8128_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8128_Congrats_Advice_Greek_Thread_2_trigger ]]--

function impl_8128_Congrats_Advice_Greek_Thread_2_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), greek_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_settlement" and context:mission_result_critial_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if impl_8128_Congrats_Advice_Greek_Thread_2_trigger(context) then
		effect.advance_contextual_advice_thread("8128_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8129_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8129_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), greek_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_character" and context:mission_result_critial_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8129_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8129_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8130_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8130_Congrats_Advice_Greek_Thread_trigger (context)
		return context:faction():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and faction_name_in_state_list(context:faction():name(), greek_states_factions)
end 

events.MissionSucceeded[#events.MissionSucceeded+1] =
function (context)
	if impl_8130_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8130_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8134_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8134_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), greek_states_factions) and char_is_general(context:character()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if impl_8134_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8134_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8135_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8135_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), greek_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if impl_8135_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8135_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8137_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8137_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), greek_states_factions) and char_is_general(context:character()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if impl_8137_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8137_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8138_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8138_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), greek_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if impl_8138_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8138_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8141_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8141_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context) and is_in_state_list((context:character()), greek_states_factions)
end 

events.CharacterBlockadedPort[#events.CharacterBlockadedPort+1] =
function (context)
	if impl_8141_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8141_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8143_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8143_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and char_is_general_with_navy(context:character()) and (context:character():model():pending_battle():naval_battle()) and ((char_is_defender(context:character()) and defender_victory(context:character():model():pending_battle())) or (char_is_attacker(context:character()) and attacker_victory(context:character():model():pending_battle()))) and is_in_state_list((context:character()), greek_states_factions) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8143_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8143_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8147_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8147_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and (context:character():is_faction_leader() and is_in_state_list((context:character()), greek_states_factions)) and (context:character():faction():treasury() >=6000 and not context:character():faction():losing_money()) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if impl_8147_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8147_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8150_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8150_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), greek_states_factions) and char_is_general_with_army(context:character()) and (context:character():model():pending_battle():ambush_battle()) and attacker_victory(context:character():model():pending_battle()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8150_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8150_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8153_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8153_Congrats_Advice_Greek_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), greek_states_factions) and char_is_general_with_army(context:character()) and context:character():model():pending_battle():seige_battle() and char_is_attacker(context:character()) and attacker_victory(context:character():model():pending_battle()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8153_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8153_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8163_Congrats_Advice_Greek_Thread_trigger ]]--

function impl_8163_Congrats_Advice_Greek_Thread_trigger (context)
		return conditions.IsComponentType("button_encyclopedia", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_8163_Congrats_Advice_Greek_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8163_Congrats_Advice_Greek_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8165_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8165_Congrats_Advice_Barb_Thread_trigger (context)
		return context:garrison_residence():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:garrison_residence():faction():model():faction_is_local(context:garrison_residence():faction():name()) and faction_name_in_state_list(context:garrison_residence():faction():name(), barbarian_states_factions)
end 

events.BuildingCompleted[#events.BuildingCompleted+1] =
function (context)
	if impl_8165_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8165_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8166_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8166_Congrats_Advice_Barb_Thread_trigger (context)
		return context:unit():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:unit():faction():model():faction_is_local(context:unit():faction():name()) and faction_name_in_state_list(context:unit():faction():name(), barbarian_states_factions)
end 

events.UnitTrained[#events.UnitTrained+1] =
function (context)
	if impl_8166_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8166_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8167_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8167_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and is_in_state_list((context:character()), barbarian_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCreated[#events.CharacterCreated+1] =
function (context)
	if impl_8167_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8167_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8168_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8168_Congrats_Advice_Barb_Thread_trigger (context)
		return context:faction():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and faction_name_in_state_list(context:faction():name(), barbarian_states_factions)
end 

events.ResearchCompleted[#events.ResearchCompleted+1] =
function (context)
	if impl_8168_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8168_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8169_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8169_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and faction_name_in_state_list(context:character():faction():name(), barbarian_states_factions) and context:is_alliance() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8169_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8169_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8170_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8170_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and faction_name_in_state_list(context:character():faction():name(), barbarian_states_factions) and context:is_trade_agreement() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8170_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8170_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8171_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8171_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and faction_name_in_state_list(context:character():faction():name(), barbarian_states_factions) and context:is_military_access() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8171_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8171_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8172_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8172_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions)
end 

events.FactionLeaderSignsPeaceTreaty[#events.FactionLeaderSignsPeaceTreaty+1] =
function (context)
	if impl_8172_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8172_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8174_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8174_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8174_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8174_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8182_Congrats_Advice_Barb_Thread_1_trigger ]]--

function impl_8182_Congrats_Advice_Barb_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_army" and context:mission_result_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8182_Congrats_Advice_Barb_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8182_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8182_Congrats_Advice_Barb_Thread_2_trigger ]]--

function impl_8182_Congrats_Advice_Barb_Thread_2_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_settlement" and  context:mission_result_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if impl_8182_Congrats_Advice_Barb_Thread_2_trigger(context) then
		effect.advance_contextual_advice_thread("8182_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8183_Congrats_Advice_Barb_Thread_1_trigger ]]--

function impl_8183_Congrats_Advice_Barb_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_army" and context:mission_result_critial_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8183_Congrats_Advice_Barb_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8183_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8183_Congrats_Advice_Barb_Thread_2_trigger ]]--

function impl_8183_Congrats_Advice_Barb_Thread_2_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_settlement" and context:mission_result_critial_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if impl_8183_Congrats_Advice_Barb_Thread_2_trigger(context) then
		effect.advance_contextual_advice_thread("8183_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8184_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8184_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_character" and context:mission_result_critial_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8184_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8184_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8185_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8185_Congrats_Advice_Barb_Thread_trigger (context)
		return context:faction():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and faction_name_in_state_list(context:faction():name(), barbarian_states_factions)
end 

events.MissionSucceeded[#events.MissionSucceeded+1] =
function (context)
	if impl_8185_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8185_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8187_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8187_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions) and char_is_general_with_army(context:character()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterDisembarksNavy[#events.CharacterDisembarksNavy+1] =
function (context)
	if impl_8187_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8187_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8189_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8189_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions) and char_is_general(context:character()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if impl_8189_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8189_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8190_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8190_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if impl_8190_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8190_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8192_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8192_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions) and char_is_general(context:character()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if impl_8192_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8192_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8193_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8193_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if impl_8193_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8193_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8196_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8196_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and is_in_state_list((context:character()), barbarian_states_factions) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterBlockadedPort[#events.CharacterBlockadedPort+1] =
function (context)
	if impl_8196_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8196_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8202_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8202_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and (context:character():is_faction_leader() and is_in_state_list((context:character()), barbarian_states_factions)) and (context:character():faction():treasury() >=6000 and not context:character():faction():losing_money()) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8202_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8202_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8205_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8205_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions) and char_is_general_with_army(context:character()) and (context:character():model():pending_battle():ambush_battle()) and char_is_attacker(context:character()) and attacker_victory(context:character():model():pending_battle()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8205_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8205_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8208_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8208_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions) and char_is_general_with_army(context:character()) and context:character():model():pending_battle():seige_battle() and char_is_attacker(context:character()) and attacker_victory(context:character():model():pending_battle()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8208_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8208_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8209_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8209_Congrats_Advice_Barb_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), barbarian_states_factions) and char_is_general_with_army(context:character()) and context:character():model():pending_battle():seige_battle() and char_is_attacker(context:character()) and attacker_victory(context:character():model():pending_battle()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8209_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8209_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8218_Congrats_Advice_Barb_Thread_trigger ]]--

function impl_8218_Congrats_Advice_Barb_Thread_trigger (context)
		return conditions.IsComponentType("button_encyclopedia", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_8218_Congrats_Advice_Barb_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8218_Congrats_Advice_Barb_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8220_Congrats_Advice_East_Thread_trigger ]]--

function impl_8220_Congrats_Advice_East_Thread_trigger (context)
		return context:garrison_residence():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:garrison_residence():faction():model():faction_is_local(context:garrison_residence():faction():name()) and faction_name_in_state_list(context:garrison_residence():faction():name(), eastern_states_factions)
end 

events.BuildingCompleted[#events.BuildingCompleted+1] =
function (context)
	if impl_8220_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8220_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8221_Congrats_Advice_East_Thread_trigger ]]--

function impl_8221_Congrats_Advice_East_Thread_trigger (context)
		return context:unit():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:unit():faction():model():faction_is_local(context:unit():faction():name()) and faction_name_in_state_list(context:unit():faction():name(), eastern_states_factions)
end 

events.UnitTrained[#events.UnitTrained+1] =
function (context)
	if impl_8221_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8221_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8222_Congrats_Advice_East_Thread_trigger ]]--

function impl_8222_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and is_in_state_list((context:character()), eastern_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCreated[#events.CharacterCreated+1] =
function (context)
	if impl_8222_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8222_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8223_Congrats_Advice_East_Thread_trigger ]]--

function impl_8223_Congrats_Advice_East_Thread_trigger (context)
		return context:faction():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and faction_name_in_state_list(context:faction():name(), eastern_states_factions)
end 

events.ResearchCompleted[#events.ResearchCompleted+1] =
function (context)
	if impl_8223_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8223_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8224_Congrats_Advice_East_Thread_trigger ]]--

function impl_8224_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and faction_name_in_state_list(context:character():faction():name(), eastern_states_factions) and context:is_alliance() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8224_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8224_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8225_Congrats_Advice_East_Thread_trigger ]]--

function impl_8225_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and faction_name_in_state_list(context:character():faction():name(), eastern_states_factions) and context:is_trade_agreement() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8225_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8225_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8226_Congrats_Advice_East_Thread_trigger ]]--

function impl_8226_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and faction_name_in_state_list(context:character():faction():name(), eastern_states_factions) and context:is_military_access() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8226_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8226_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8227_Congrats_Advice_East_Thread_trigger ]]--

function impl_8227_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), eastern_states_factions)
end 

events.FactionLeaderSignsPeaceTreaty[#events.FactionLeaderSignsPeaceTreaty+1] =
function (context)
	if impl_8227_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8227_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8229_Congrats_Advice_East_Thread_trigger ]]--

function impl_8229_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), eastern_states_factions) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8229_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8229_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8237_Congrats_Advice_East_Thread_1_trigger ]]--

function impl_8237_Congrats_Advice_East_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), eastern_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_army" and context:mission_result_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8237_Congrats_Advice_East_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8237_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8237_Congrats_Advice_East_Thread_2_trigger ]]--

function impl_8237_Congrats_Advice_East_Thread_2_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), eastern_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_settlement" and  context:mission_result_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if impl_8237_Congrats_Advice_East_Thread_2_trigger(context) then
		effect.advance_contextual_advice_thread("8237_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8238_Congrats_Advice_East_Thread_1_trigger ]]--

function impl_8238_Congrats_Advice_East_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), eastern_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_army" and context:mission_result_critial_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8238_Congrats_Advice_East_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8238_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8238_Congrats_Advice_East_Thread_2_trigger ]]--

function impl_8238_Congrats_Advice_East_Thread_2_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), eastern_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_settlement" and context:mission_result_critial_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if impl_8238_Congrats_Advice_East_Thread_2_trigger(context) then
		effect.advance_contextual_advice_thread("8238_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8239_Congrats_Advice_East_Thread_trigger ]]--

function impl_8239_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), eastern_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_character" and context:mission_result_critial_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8239_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8239_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8240_Congrats_Advice_East_Thread_trigger ]]--

function impl_8240_Congrats_Advice_East_Thread_trigger (context)
		return context:faction():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and faction_name_in_state_list(context:faction():name(), eastern_states_factions)
end 

events.MissionSucceeded[#events.MissionSucceeded+1] =
function (context)
	if impl_8240_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8240_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8242_Congrats_Advice_East_Thread_trigger ]]--

function impl_8242_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), eastern_states_factions) and char_is_general_with_army(context:character()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterDisembarksNavy[#events.CharacterDisembarksNavy+1] =
function (context)
	if impl_8242_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8242_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8244_Congrats_Advice_East_Thread_trigger ]]--

function impl_8244_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), eastern_states_factions) and char_is_general(context:character()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if impl_8244_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8244_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8245_Congrats_Advice_East_Thread_trigger ]]--

function impl_8245_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), eastern_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if impl_8245_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8245_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8247_Congrats_Advice_East_Thread_trigger ]]--

function impl_8247_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), eastern_states_factions) and char_is_general(context:character()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if impl_8247_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8247_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8248_Congrats_Advice_East_Thread_trigger ]]--

function impl_8248_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), eastern_states_factions) and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if impl_8248_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8248_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8251_Congrats_Advice_East_Thread_trigger ]]--

function impl_8251_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and is_in_state_list((context:character()), eastern_states_factions) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterBlockadedPort[#events.CharacterBlockadedPort+1] =
function (context)
	if impl_8251_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8251_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8257_Congrats_Advice_East_Thread_trigger ]]--

function impl_8257_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and (context:character():is_faction_leader() and is_in_state_list((context:character()), eastern_states_factions)) and (context:character():faction():treasury() >=6000 and not context:character():faction():losing_money()) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if impl_8257_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8257_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8260_Congrats_Advice_East_Thread_trigger ]]--

function impl_8260_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), eastern_states_factions) and char_is_general_with_army(context:character()) and (context:character():model():pending_battle():ambush_battle()) and attacker_victory(context:character():model():pending_battle()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8260_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8260_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8263_Congrats_Advice_East_Thread_trigger ]]--

function impl_8263_Congrats_Advice_East_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and is_in_state_list((context:character()), eastern_states_factions) and char_is_general_with_army(context:character()) and context:character():model():pending_battle():seige_battle() and char_is_attacker(context:character()) and attacker_victory(context:character():model():pending_battle()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8263_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8263_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8273_Congrats_Advice_East_Thread_trigger ]]--

function impl_8273_Congrats_Advice_East_Thread_trigger (context)
		return conditions.IsComponentType("button_encyclopedia", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_8273_Congrats_Advice_East_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8273_Congrats_Advice_East_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8275_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8275_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:garrison_residence():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:garrison_residence():faction():model():faction_is_local(context:garrison_residence():faction():name()) and (context:garrison_residence():faction():subculture() == "sc_rom_egyptian")
end 

events.BuildingCompleted[#events.BuildingCompleted+1] =
function (context)
	if impl_8275_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8275_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8276_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8276_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:unit():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:unit():faction():model():faction_is_local(context:unit():faction():name()) and context:unit():faction():subculture() == "sc_rom_egyptian"
end 

events.UnitTrained[#events.UnitTrained+1] =
function (context)
	if impl_8276_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8276_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8277_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8277_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and context:character():faction():subculture() == "sc_rom_egyptian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCreated[#events.CharacterCreated+1] =
function (context)
	if impl_8277_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8277_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8278_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8278_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:faction():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:faction():subculture() == "sc_rom_egyptian"
end 

events.ResearchCompleted[#events.ResearchCompleted+1] =
function (context)
	if impl_8278_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8278_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8280_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8280_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and context:character():faction():subculture() == "sc_rom_egyptian" and context:is_alliance() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8280_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8280_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8281_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8281_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and context:character():faction():subculture() == "sc_rom_egyptian" and context:is_trade_agreement() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8281_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8281_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8282_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8282_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and context:character():faction():subculture() == "sc_rom_egyptian" and context:is_military_access() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8282_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8282_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8283_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8283_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:faction():subculture() == "sc_rom_egyptian"
end 

events.FactionLeaderSignsPeaceTreaty[#events.FactionLeaderSignsPeaceTreaty+1] =
function (context)
	if impl_8283_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8283_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8284_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8284_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_egyptian" and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8284_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8284_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8292_Congrats_Advice_Egypt_Thread_1_trigger ]]--

function impl_8292_Congrats_Advice_Egypt_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_egyptian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_army" and context:mission_result_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8292_Congrats_Advice_Egypt_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8292_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8292_Congrats_Advice_Egypt_Thread_2_trigger ]]--

function impl_8292_Congrats_Advice_Egypt_Thread_2_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_egyptian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_settlement" and  context:mission_result_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if impl_8292_Congrats_Advice_Egypt_Thread_2_trigger(context) then
		effect.advance_contextual_advice_thread("8292_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8293_Congrats_Advice_Egypt_Thread_1_trigger ]]--

function impl_8293_Congrats_Advice_Egypt_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_egyptian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_army" and context:mission_result_critial_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8293_Congrats_Advice_Egypt_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8293_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8293_Congrats_Advice_Egypt_Thread_2_trigger ]]--

function impl_8293_Congrats_Advice_Egypt_Thread_2_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_egyptian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_settlement" and context:mission_result_critial_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if impl_8293_Congrats_Advice_Egypt_Thread_2_trigger(context) then
		effect.advance_contextual_advice_thread("8293_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8294_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8294_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_egyptian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_character" and context:mission_result_critial_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8294_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8294_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8295_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8295_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:faction():subculture() == "sc_rom_egyptian"
end 

events.MissionSucceeded[#events.MissionSucceeded+1] =
function (context)
	if impl_8295_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8295_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8297_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8297_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and context:character():faction():subculture() == "sc_rom_egyptian" and char_is_general_with_army(context:character()) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterDisembarksNavy[#events.CharacterDisembarksNavy+1] =
function (context)
	if impl_8297_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8297_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8299_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8299_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_egyptian" and char_is_general(context:character()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if impl_8299_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8299_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8300_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8300_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_egyptian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if impl_8300_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8300_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8302_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8302_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_egyptian" and char_is_general(context:character()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if impl_8302_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8302_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8303_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8303_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_egyptian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if impl_8303_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8303_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8306_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8306_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and context:character():faction():subculture() == "sc_rom_egyptian" and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterBlockadedPort[#events.CharacterBlockadedPort+1] =
function (context)
	if impl_8306_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8306_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8312_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8312_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and (context:character():is_faction_leader() and context:character():faction():subculture() == "sc_rom_egyptian") and (context:character():faction():treasury() >=6000 and not context:character():faction():losing_money()) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if impl_8312_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8312_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8315_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8315_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_egyptian" and char_is_general_with_army(context:character()) and (context:character():model():pending_battle():ambush_battle()) and attacker_victory(context:character():model():pending_battle()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8315_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8315_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8318_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8318_Congrats_Advice_Egypt_Thread_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_egyptian" and char_is_general_with_army(context:character()) and context:character():model():pending_battle():seige_battle() and char_is_attacker(context:character()) and attacker_victory(context:character():model():pending_battle()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8318_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8318_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8328_Congrats_Advice_Egypt_Thread_trigger ]]--

function impl_8328_Congrats_Advice_Egypt_Thread_trigger (context)
		return conditions.IsComponentType("button_encyclopedia", context) and not conditions.CampaignName("prologue_01", context)
end 

events.ComponentLClickUp[#events.ComponentLClickUp+1] =
function (context)
	if impl_8328_Congrats_Advice_Egypt_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8328_Congrats_Advice_Egypt_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8330_Congrats_Advice_Carthage_Thread_trigger ]]--

function impl_8330_Congrats_Advice_Carthage_Thread_trigger (context)
		return context:garrison_residence():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:garrison_residence():faction():model():faction_is_local(context:garrison_residence():faction():name()) and (context:garrison_residence():faction():subculture() == "sc_rom_carthaginian")
end 

events.BuildingCompleted[#events.BuildingCompleted+1] =
function (context)
	if impl_8330_Congrats_Advice_Carthage_Thread_trigger(context) then
		effect.advance_contextual_advice_thread("8330_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8331_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8331_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:unit():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:unit():faction():model():faction_is_local(context:unit():faction():name()) and context:unit():faction():subculture() == "sc_rom_carthaginian"
end 

events.UnitTrained[#events.UnitTrained+1] =
function (context)
	if impl_8331_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8331_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8332_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8332_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and context:character():faction():subculture() == "sc_rom_carthaginian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCreated[#events.CharacterCreated+1] =
function (context)
	if impl_8332_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8332_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8333_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8333_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:faction():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:faction():subculture() == "sc_rom_carthaginian"
end 

events.ResearchCompleted[#events.ResearchCompleted+1] =
function (context)
	if impl_8333_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8333_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8334_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8334_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and context:character():faction():subculture() == "sc_rom_carthaginian" and context:is_alliance() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8334_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8334_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8335_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8335_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and context:character():faction():subculture() == "sc_rom_carthaginian" and context:is_trade_agreement() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8335_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8335_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8336_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8336_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and context:character():faction():subculture() == "sc_rom_carthaginian" and context:is_military_access() and conditions.CharacterIsLocalCampaign(context)
end 

events.PositiveDiplomaticEvent[#events.PositiveDiplomaticEvent+1] =
function (context)
	if impl_8336_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8336_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8337_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8337_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:faction():subculture() == "sc_rom_carthaginian"
end 

events.FactionLeaderSignsPeaceTreaty[#events.FactionLeaderSignsPeaceTreaty+1] =
function (context)
	if impl_8337_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8337_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8339_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8339_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_carthaginian" and (context:character():battles_won() ==1) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8339_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8339_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8346_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8346_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_carthaginian" and (context:character():battles_won() >=2) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8346_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8346_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8347_Congrats_Advice_Carthage_Thread_1_1_trigger ]]--

function impl_8347_Congrats_Advice_Carthage_Thread_1_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_carthaginian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_army" and context:mission_result_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8347_Congrats_Advice_Carthage_Thread_1_1_trigger(context) then
		effect.advance_contextual_advice_thread("8347_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8347_Congrats_Advice_Carthage_Thread_1_2_trigger ]]--

function impl_8347_Congrats_Advice_Carthage_Thread_1_2_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_carthaginian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_settlement" and  context:mission_result_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if impl_8347_Congrats_Advice_Carthage_Thread_1_2_trigger(context) then
		effect.advance_contextual_advice_thread("8347_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8348_Congrats_Advice_Carthage_Thread_1_1_trigger ]]--

function impl_8348_Congrats_Advice_Carthage_Thread_1_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_carthaginian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_army" and context:mission_result_critial_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8348_Congrats_Advice_Carthage_Thread_1_1_trigger(context) then
		effect.advance_contextual_advice_thread("8348_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8348_Congrats_Advice_Carthage_Thread_1_2_trigger ]]--

function impl_8348_Congrats_Advice_Carthage_Thread_1_2_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_carthaginian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_settlement" and context:mission_result_critial_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if impl_8348_Congrats_Advice_Carthage_Thread_1_2_trigger(context) then
		effect.advance_contextual_advice_thread("8348_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8349_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8349_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_carthaginian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and (context:ability() == "hinder_character" and context:mission_result_critial_success()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if impl_8349_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8349_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8350_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8350_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:faction():subculture() == "sc_rom_carthaginian"
end 

events.MissionSucceeded[#events.MissionSucceeded+1] =
function (context)
	if impl_8350_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8350_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8352_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8352_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and context:character():faction():subculture() == "sc_rom_carthaginian" and char_is_general_with_army(context:character()) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterDisembarksNavy[#events.CharacterDisembarksNavy+1] =
function (context)
	if impl_8352_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8352_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8354_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8354_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_carthaginian" and char_is_general(context:character()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if impl_8354_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8354_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8355_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8355_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_carthaginian" and (context:character():character_type("dignitary") or context:character():character_type("spy") or context:character():character_type("champion")) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if impl_8355_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8355_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8361_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8361_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and context:character():faction():subculture() == "sc_rom_carthaginian" and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterBlockadedPort[#events.CharacterBlockadedPort+1] =
function (context)
	if impl_8361_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8361_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8364_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8364_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and char_is_general_with_navy(context:character()) and context:character():faction():subculture() == "sc_rom_carthaginian" and (context:character():model():pending_battle():naval_battle()) and ((char_is_defender(context:character()) and defender_victory(context:character():model():pending_battle())) or (char_is_attacker(context:character()) and attacker_victory(context:character():model():pending_battle()))) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8364_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8364_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8367_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8367_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and (context:character():is_faction_leader() and context:character():faction():subculture() == "sc_rom_carthaginian") and (context:character():faction():treasury() >=6000 and not context:character():faction():losing_money()) and conditions.IsPlayerTurn(context) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if impl_8367_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8367_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8372_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8372_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_carthaginian" and char_is_general_with_army(context:character()) and context:character():model():pending_battle():ambush_battle() and char_is_defender(context:character())  and defender_victory(context:character():model():pending_battle()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8372_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8372_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end

--[[ 8373_Congrats_Advice_Carthage_Thread_1_trigger ]]--

function impl_8373_Congrats_Advice_Carthage_Thread_1_trigger (context)
		return context:character():model():player_steam_id_is_odd() and conditions.IsPlayerTurn(context) and context:character():faction():subculture() == "sc_rom_carthaginian" and char_is_general_with_army(context:character()) and context:character():model():pending_battle():seige_battle() and char_is_attacker(context:character()) and attacker_victory(context:character():model():pending_battle()) and conditions.CharacterIsLocalCampaign(context)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if impl_8373_Congrats_Advice_Carthage_Thread_1_trigger(context) then
		effect.advance_contextual_advice_thread("8373_Congrats_Advice_Carthage_Thread", 1, context)
		return true
	end
	return false
end


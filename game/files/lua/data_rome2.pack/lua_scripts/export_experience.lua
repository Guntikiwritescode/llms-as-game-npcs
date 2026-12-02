--[[
Automatically generated via export from C:/Users/charlie\DaVE_local\TW/branches/rome2/greeks/rome2/raw_data/db
Edit manually at your own risk
--]]

module(..., package.seeall)

events = require "data.lua_scripts.events"
-- Experience Declarations

--[[ Trigger_Agent_Anti_Character_Fail ]]--

function Trigger_Agent_Anti_Character_Fail_impl (context)
		return ( context:ability()=="hinder_character" or context:ability()=="hinder_agent" ) and context:mission_result_failure()
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Character_Fail_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Character_Fail", 4, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Anti_Character_Fail_Critical ]]--

function Trigger_Agent_Anti_Character_Fail_Critical_impl (context)
		return ( context:ability()=="hinder_character" or context:ability()=="hinder_agent" ) and context:mission_result_critial_failure()
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Character_Fail_Critical_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Character_Fail_Critical", 2, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Anti_Character_Fail_Opportune ]]--

function Trigger_Agent_Anti_Character_Fail_Opportune_impl (context)
		return ( context:ability()=="hinder_character" or context:ability()=="hinder_agent" ) and context:mission_result_opportune_failure()
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Character_Fail_Opportune_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Character_Fail_Opportune", 6, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Anti_Character_Success ]]--

function Trigger_Agent_Anti_Character_Success_impl (context)
		return ( context:ability()=="hinder_character" or context:ability()=="hinder_agent" ) and context:mission_result_success()
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Character_Success_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Character_Success", 10, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Anti_Character_Success_Critical ]]--

function Trigger_Agent_Anti_Character_Success_Critical_impl (context)
		return ( context:ability()=="hinder_character" or context:ability()=="hinder_agent" ) and context:mission_result_critial_success()
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Character_Success_Critical_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Character_Success_Critical", 16, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Anti_Force_Fail ]]--

function Trigger_Agent_Anti_Force_Fail_impl (context)
		return context:ability()=="hinder_army" and context:mission_result_failure()
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Force_Fail_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Force_Fail", 4, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Anti_Force_Fail_Critical ]]--

function Trigger_Agent_Anti_Force_Fail_Critical_impl (context)
		return context:ability()=="hinder_army" and context:mission_result_critial_failure()
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Force_Fail_Critical_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Force_Fail_Critical", 2, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Anti_Force_Fail_Opportune ]]--

function Trigger_Agent_Anti_Force_Fail_Opportune_impl (context)
		return context:ability()=="hinder_army" and context:mission_result_opportune_failure()
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Force_Fail_Opportune_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Force_Fail_Opportune", 6, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Anti_Force_Success ]]--

function Trigger_Agent_Anti_Force_Success_impl (context)
		return context:ability()=="hinder_army" and context:mission_result_success()
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Force_Success_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Force_Success", 10, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Anti_Force_Success_Critical ]]--

function Trigger_Agent_Anti_Force_Success_Critical_impl (context)
		return context:ability()=="hinder_army" and context:mission_result_critial_success()
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Force_Success_Critical_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Force_Success_Critical", 16, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Anti_Settlement_Fail ]]--

function Trigger_Agent_Anti_Settlement_Fail_impl (context)
		return context:mission_result_failure()
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Settlement_Fail_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Settlement_Fail", 4, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Anti_Settlement_Fail_Critical ]]--

function Trigger_Agent_Anti_Settlement_Fail_Critical_impl (context)
		return context:mission_result_critial_failure()
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Settlement_Fail_Critical_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Settlement_Fail_Critical", 2, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Anti_Settlement_Fail_Opportune ]]--

function Trigger_Agent_Anti_Settlement_Fail_Opportune_impl (context)
		return context:mission_result_opportune_failure()
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Settlement_Fail_Opportune_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Settlement_Fail_Opportune", 6, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Anti_Settlement_Success ]]--

function Trigger_Agent_Anti_Settlement_Success_impl (context)
		return context:mission_result_success()
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Settlement_Success_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Settlement_Success", 10, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Anti_Settlement_Success_Critical ]]--

function Trigger_Agent_Anti_Settlement_Success_Critical_impl (context)
		return context:mission_result_critial_success()
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if Trigger_Agent_Anti_Settlement_Success_Critical_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Anti_Settlement_Success_Critical", 16, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Deployed_Action ]]--

function Trigger_Agent_Deployed_Action_impl (context)
		return context:character():is_deployed()
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if Trigger_Agent_Deployed_Action_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Deployed_Action", 4, context)
		return true
	end
	return false
end

--[[ Trigger_Agent_Friendly_Target_Action ]]--

function Trigger_Agent_Friendly_Target_Action_impl (context)
		return true
end 

events.CharacterPerformsActionAgainstFriendlyTarget[#events.CharacterPerformsActionAgainstFriendlyTarget+1] =
function (context)
	if Trigger_Agent_Friendly_Target_Action_impl(context) then
		effect.add_agent_experience("Trigger_Agent_Friendly_Target_Action", 6, context)
		return true
	end
	return false
end

--[[ Trigger_Force_Attacking_Defeat ]]--

function Trigger_Force_Attacking_Defeat_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():attacker():won_battle() and ( context:character():model():pending_battle():attacker_battle_result()=="close_defeat" or context:character():model():pending_battle():attacker_battle_result()=="decisive_defeat" or context:character():model():pending_battle():attacker_battle_result()=="pyrrhic_victory" )
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_Force_Attacking_Defeat_impl(context) then
		effect.add_military_force_experience("Trigger_Force_Attacking_Defeat", 4, context)
		return true
	end
	return false
end

--[[ Trigger_Force_Attacking_Defeat_Crushing ]]--

function Trigger_Force_Attacking_Defeat_Crushing_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="crushing_defeat"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_Force_Attacking_Defeat_Crushing_impl(context) then
		effect.add_military_force_experience("Trigger_Force_Attacking_Defeat_Crushing", 2, context)
		return true
	end
	return false
end

--[[ Trigger_Force_Attacking_Defeat_Valiant ]]--

function Trigger_Force_Attacking_Defeat_Valiant_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="valiant_defeat"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_Force_Attacking_Defeat_Valiant_impl(context) then
		effect.add_military_force_experience("Trigger_Force_Attacking_Defeat_Valiant", 6, context)
		return true
	end
	return false
end

--[[ Trigger_Force_Attacking_Victory ]]--

function Trigger_Force_Attacking_Victory_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():attacker():won_battle() and ( context:character():model():pending_battle():attacker_battle_result()=="close_victory" or context:character():model():pending_battle():attacker_battle_result()=="decisive_victory" or context:character():model():pending_battle():attacker_battle_result()=="valiant_defeat" )
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_Force_Attacking_Victory_impl(context) then
		effect.add_military_force_experience("Trigger_Force_Attacking_Victory", 10, context)
		return true
	end
	return false
end

--[[ Trigger_Force_Attacking_Victory_Heroic ]]--

function Trigger_Force_Attacking_Victory_Heroic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="heroic_victory"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_Force_Attacking_Victory_Heroic_impl(context) then
		effect.add_military_force_experience("Trigger_Force_Attacking_Victory_Heroic", 14, context)
		return true
	end
	return false
end

--[[ Trigger_Force_Attacking_Victory_Pyrrhic ]]--

function Trigger_Force_Attacking_Victory_Pyrrhic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="pyrrhic_victory"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_Force_Attacking_Victory_Pyrrhic_impl(context) then
		effect.add_military_force_experience("Trigger_Force_Attacking_Victory_Pyrrhic", 6, context)
		return true
	end
	return false
end

--[[ Trigger_Force_Defending_Defeat ]]--

function Trigger_Force_Defending_Defeat_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():defender():won_battle() and ( context:character():model():pending_battle():defender_battle_result()=="close_defeat" or context:character():model():pending_battle():defender_battle_result()=="decisive_defeat" or context:character():model():pending_battle():defender_battle_result()=="pyrrhic_victory" )
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_Force_Defending_Defeat_impl(context) then
		effect.add_military_force_experience("Trigger_Force_Defending_Defeat", 4, context)
		return true
	end
	return false
end

--[[ Trigger_Force_Defending_Defeat_Crushing ]]--

function Trigger_Force_Defending_Defeat_Crushing_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="crushing_defeat"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_Force_Defending_Defeat_Crushing_impl(context) then
		effect.add_military_force_experience("Trigger_Force_Defending_Defeat_Crushing", 2, context)
		return true
	end
	return false
end

--[[ Trigger_Force_Defending_Defeat_Valiant ]]--

function Trigger_Force_Defending_Defeat_Valiant_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="valiant_defeat"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_Force_Defending_Defeat_Valiant_impl(context) then
		effect.add_military_force_experience("Trigger_Force_Defending_Defeat_Valiant", 6, context)
		return true
	end
	return false
end

--[[ Trigger_Force_Defending_Victory ]]--

function Trigger_Force_Defending_Victory_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():defender():won_battle() and ( context:character():model():pending_battle():defender_battle_result()=="close_victory" or context:character():model():pending_battle():defender_battle_result()=="decisive_victory" or context:character():model():pending_battle():defender_battle_result()=="valiant_defeat" )
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_Force_Defending_Victory_impl(context) then
		effect.add_military_force_experience("Trigger_Force_Defending_Victory", 10, context)
		return true
	end
	return false
end

--[[ Trigger_Force_Defending_Victory_Heroic ]]--

function Trigger_Force_Defending_Victory_Heroic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="heroic_victory"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_Force_Defending_Victory_Heroic_impl(context) then
		effect.add_military_force_experience("Trigger_Force_Defending_Victory_Heroic", 14, context)
		return true
	end
	return false
end

--[[ Trigger_Force_Defending_Victory_Pyrrhic ]]--

function Trigger_Force_Defending_Victory_Pyrrhic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="pyrrhic_victory"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_Force_Defending_Victory_Pyrrhic_impl(context) then
		effect.add_military_force_experience("Trigger_Force_Defending_Victory_Pyrrhic", 6, context)
		return true
	end
	return false
end

--[[ Trigger_Force_Settlement_Captured ]]--

function Trigger_Force_Settlement_Captured_impl (context)
		return true
end 

events.GarrisonOccupiedEvent[#events.GarrisonOccupiedEvent+1] =
function (context)
	if Trigger_Force_Settlement_Captured_impl(context) then
		effect.add_military_force_experience("Trigger_Force_Settlement_Captured", 2, context)
		return true
	end
	return false
end

--[[ Trigger_General_Attacking_Defeat ]]--

function Trigger_General_Attacking_Defeat_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():attacker():won_battle() and ( context:character():model():pending_battle():attacker_battle_result()=="close_defeat" or context:character():model():pending_battle():attacker_battle_result()=="decisive_defeat" or context:character():model():pending_battle():attacker_battle_result()=="pyrrhic_victory" )
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_General_Attacking_Defeat_impl(context) then
		effect.add_agent_experience("Trigger_General_Attacking_Defeat", 4, context)
		return true
	end
	return false
end

--[[ Trigger_General_Attacking_Defeat_Crushing ]]--

function Trigger_General_Attacking_Defeat_Crushing_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="crushing_defeat"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_General_Attacking_Defeat_Crushing_impl(context) then
		effect.add_agent_experience("Trigger_General_Attacking_Defeat_Crushing", 2, context)
		return true
	end
	return false
end

--[[ Trigger_General_Attacking_Defeat_Valiant ]]--

function Trigger_General_Attacking_Defeat_Valiant_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="valiant_defeat"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_General_Attacking_Defeat_Valiant_impl(context) then
		effect.add_agent_experience("Trigger_General_Attacking_Defeat_Valiant", 6, context)
		return true
	end
	return false
end

--[[ Trigger_General_Attacking_Victory ]]--

function Trigger_General_Attacking_Victory_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():attacker():won_battle() and ( context:character():model():pending_battle():attacker_battle_result()=="close_victory" or context:character():model():pending_battle():attacker_battle_result()=="decisive_victory" or context:character():model():pending_battle():attacker_battle_result()=="valiant_defeat" )
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_General_Attacking_Victory_impl(context) then
		effect.add_agent_experience("Trigger_General_Attacking_Victory", 10, context)
		return true
	end
	return false
end

--[[ Trigger_General_Attacking_Victory_Heroic ]]--

function Trigger_General_Attacking_Victory_Heroic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="heroic_victory"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_General_Attacking_Victory_Heroic_impl(context) then
		effect.add_agent_experience("Trigger_General_Attacking_Victory_Heroic", 14, context)
		return true
	end
	return false
end

--[[ Trigger_General_Attacking_Victory_Pyrrhic ]]--

function Trigger_General_Attacking_Victory_Pyrrhic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="pyrrhic_victory"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_General_Attacking_Victory_Pyrrhic_impl(context) then
		effect.add_agent_experience("Trigger_General_Attacking_Victory_Pyrrhic", 6, context)
		return true
	end
	return false
end

--[[ Trigger_General_Defending_Defeat ]]--

function Trigger_General_Defending_Defeat_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():defender():won_battle() and ( context:character():model():pending_battle():defender_battle_result()=="close_defeat" or context:character():model():pending_battle():defender_battle_result()=="decisive_defeat" or context:character():model():pending_battle():defender_battle_result()=="pyrrhic_victory" )
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_General_Defending_Defeat_impl(context) then
		effect.add_agent_experience("Trigger_General_Defending_Defeat", 4, context)
		return true
	end
	return false
end

--[[ Trigger_General_Defending_Defeat_Crushing ]]--

function Trigger_General_Defending_Defeat_Crushing_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="crushing_defeat"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_General_Defending_Defeat_Crushing_impl(context) then
		effect.add_agent_experience("Trigger_General_Defending_Defeat_Crushing", 2, context)
		return true
	end
	return false
end

--[[ Trigger_General_Defending_Defeat_Valiant ]]--

function Trigger_General_Defending_Defeat_Valiant_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="valiant_defeat"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_General_Defending_Defeat_Valiant_impl(context) then
		effect.add_agent_experience("Trigger_General_Defending_Defeat_Valiant", 6, context)
		return true
	end
	return false
end

--[[ Trigger_General_Defending_Victory ]]--

function Trigger_General_Defending_Victory_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():defender():won_battle() and ( context:character():model():pending_battle():defender_battle_result()=="close_victory" or context:character():model():pending_battle():defender_battle_result()=="decisive_victory" or context:character():model():pending_battle():defender_battle_result()=="valiant_defeat" )
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_General_Defending_Victory_impl(context) then
		effect.add_agent_experience("Trigger_General_Defending_Victory", 10, context)
		return true
	end
	return false
end

--[[ Trigger_General_Defending_Victory_Heroic ]]--

function Trigger_General_Defending_Victory_Heroic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="heroic_victory"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_General_Defending_Victory_Heroic_impl(context) then
		effect.add_agent_experience("Trigger_General_Defending_Victory_Heroic", 14, context)
		return true
	end
	return false
end

--[[ Trigger_General_Defending_Victory_Pyrrhic ]]--

function Trigger_General_Defending_Victory_Pyrrhic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="pyrrhic_victory"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if Trigger_General_Defending_Victory_Pyrrhic_impl(context) then
		effect.add_agent_experience("Trigger_General_Defending_Victory_Pyrrhic", 6, context)
		return true
	end
	return false
end

--[[ Trigger_General_Settlement_Captured ]]--

function Trigger_General_Settlement_Captured_impl (context)
		return true
end 

events.GarrisonOccupiedEvent[#events.GarrisonOccupiedEvent+1] =
function (context)
	if Trigger_General_Settlement_Captured_impl(context) then
		effect.add_agent_experience("Trigger_General_Settlement_Captured", 2, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_Force_Attacking_Defeat ]]--

function Trigger_Secondary_Force_Attacking_Defeat_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():attacker():won_battle() and ( context:character():model():pending_battle():attacker_battle_result()=="close_defeat" or context:character():model():pending_battle():attacker_battle_result()=="decisive_defeat" or context:character():model():pending_battle():attacker_battle_result()=="pyrrhic_victory" )
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_Force_Attacking_Defeat_impl(context) then
		effect.add_military_force_experience("Trigger_Secondary_Force_Attacking_Defeat", 2, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_Force_Attacking_Defeat_Crushing ]]--

function Trigger_Secondary_Force_Attacking_Defeat_Crushing_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="crushing_defeat"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_Force_Attacking_Defeat_Crushing_impl(context) then
		effect.add_military_force_experience("Trigger_Secondary_Force_Attacking_Defeat_Crushing", 1, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_Force_Attacking_Defeat_Valiant ]]--

function Trigger_Secondary_Force_Attacking_Defeat_Valiant_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="valiant_defeat"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_Force_Attacking_Defeat_Valiant_impl(context) then
		effect.add_military_force_experience("Trigger_Secondary_Force_Attacking_Defeat_Valiant", 3, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_Force_Attacking_Victory ]]--

function Trigger_Secondary_Force_Attacking_Victory_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():attacker():won_battle() and ( context:character():model():pending_battle():attacker_battle_result()=="close_victory" or context:character():model():pending_battle():attacker_battle_result()=="decisive_victory" or context:character():model():pending_battle():attacker_battle_result()=="valiant_defeat" )
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_Force_Attacking_Victory_impl(context) then
		effect.add_military_force_experience("Trigger_Secondary_Force_Attacking_Victory", 5, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_Force_Attacking_Victory_Heroic ]]--

function Trigger_Secondary_Force_Attacking_Victory_Heroic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="heroic_victory"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_Force_Attacking_Victory_Heroic_impl(context) then
		effect.add_military_force_experience("Trigger_Secondary_Force_Attacking_Victory_Heroic", 7, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_Force_Attacking_Victory_Pyrrhic ]]--

function Trigger_Secondary_Force_Attacking_Victory_Pyrrhic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="pyrrhic_victory"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_Force_Attacking_Victory_Pyrrhic_impl(context) then
		effect.add_military_force_experience("Trigger_Secondary_Force_Attacking_Victory_Pyrrhic", 3, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_Force_Defending_Defeat ]]--

function Trigger_Secondary_Force_Defending_Defeat_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():defender():won_battle() and ( context:character():model():pending_battle():defender_battle_result()=="close_defeat" or context:character():model():pending_battle():defender_battle_result()=="decisive_defeat" or context:character():model():pending_battle():defender_battle_result()=="pyrrhic_victory" )
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_Force_Defending_Defeat_impl(context) then
		effect.add_military_force_experience("Trigger_Secondary_Force_Defending_Defeat", 2, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_Force_Defending_Defeat_Crushing ]]--

function Trigger_Secondary_Force_Defending_Defeat_Crushing_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="crushing_defeat"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_Force_Defending_Defeat_Crushing_impl(context) then
		effect.add_military_force_experience("Trigger_Secondary_Force_Defending_Defeat_Crushing", 1, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_Force_Defending_Defeat_Valiant ]]--

function Trigger_Secondary_Force_Defending_Defeat_Valiant_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="valiant_defeat"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_Force_Defending_Defeat_Valiant_impl(context) then
		effect.add_military_force_experience("Trigger_Secondary_Force_Defending_Defeat_Valiant", 3, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_Force_Defending_Victory ]]--

function Trigger_Secondary_Force_Defending_Victory_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():defender():won_battle() and ( context:character():model():pending_battle():defender_battle_result()=="close_victory" or context:character():model():pending_battle():defender_battle_result()=="decisive_victory" or context:character():model():pending_battle():defender_battle_result()=="valiant_defeat" )
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_Force_Defending_Victory_impl(context) then
		effect.add_military_force_experience("Trigger_Secondary_Force_Defending_Victory", 5, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_Force_Defending_Victory_Heroic ]]--

function Trigger_Secondary_Force_Defending_Victory_Heroic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="heroic_victory"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_Force_Defending_Victory_Heroic_impl(context) then
		effect.add_military_force_experience("Trigger_Secondary_Force_Defending_Victory_Heroic", 7, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_Force_Defending_Victory_Pyrrhic ]]--

function Trigger_Secondary_Force_Defending_Victory_Pyrrhic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="pyrrhic_victory"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_Force_Defending_Victory_Pyrrhic_impl(context) then
		effect.add_military_force_experience("Trigger_Secondary_Force_Defending_Victory_Pyrrhic", 3, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_General_Attacking_Defeat ]]--

function Trigger_Secondary_General_Attacking_Defeat_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():attacker():won_battle() and ( context:character():model():pending_battle():attacker_battle_result()=="close_defeat" or context:character():model():pending_battle():attacker_battle_result()=="decisive_defeat" or context:character():model():pending_battle():attacker_battle_result()=="pyrrhic_victory" )
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_General_Attacking_Defeat_impl(context) then
		effect.add_agent_experience("Trigger_Secondary_General_Attacking_Defeat", 2, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_General_Attacking_Defeat_Crushing ]]--

function Trigger_Secondary_General_Attacking_Defeat_Crushing_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="crushing_defeat"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_General_Attacking_Defeat_Crushing_impl(context) then
		effect.add_agent_experience("Trigger_Secondary_General_Attacking_Defeat_Crushing", 1, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_General_Attacking_Defeat_Valiant ]]--

function Trigger_Secondary_General_Attacking_Defeat_Valiant_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="valiant_defeat"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_General_Attacking_Defeat_Valiant_impl(context) then
		effect.add_agent_experience("Trigger_Secondary_General_Attacking_Defeat_Valiant", 3, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_General_Attacking_Victory ]]--

function Trigger_Secondary_General_Attacking_Victory_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():attacker():won_battle() and ( context:character():model():pending_battle():attacker_battle_result()=="close_victory" or context:character():model():pending_battle():attacker_battle_result()=="decisive_victory" or context:character():model():pending_battle():attacker_battle_result()=="valiant_defeat" )
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_General_Attacking_Victory_impl(context) then
		effect.add_agent_experience("Trigger_Secondary_General_Attacking_Victory", 5, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_General_Attacking_Victory_Heroic ]]--

function Trigger_Secondary_General_Attacking_Victory_Heroic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="heroic_victory"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_General_Attacking_Victory_Heroic_impl(context) then
		effect.add_agent_experience("Trigger_Secondary_General_Attacking_Victory_Heroic", 7, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_General_Attacking_Victory_Pyrrhic ]]--

function Trigger_Secondary_General_Attacking_Victory_Pyrrhic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():attacker():won_battle() and context:character():model():pending_battle():attacker_battle_result()=="pyrrhic_victory"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_General_Attacking_Victory_Pyrrhic_impl(context) then
		effect.add_agent_experience("Trigger_Secondary_General_Attacking_Victory_Pyrrhic", 3, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_General_Defending_Defeat ]]--

function Trigger_Secondary_General_Defending_Defeat_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():defender():won_battle() and ( context:character():model():pending_battle():defender_battle_result()=="close_defeat" or context:character():model():pending_battle():defender_battle_result()=="decisive_defeat" or context:character():model():pending_battle():defender_battle_result()=="pyrrhic_victory" )
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_General_Defending_Defeat_impl(context) then
		effect.add_agent_experience("Trigger_Secondary_General_Defending_Defeat", 2, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_General_Defending_Defeat_Crushing ]]--

function Trigger_Secondary_General_Defending_Defeat_Crushing_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="crushing_defeat"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_General_Defending_Defeat_Crushing_impl(context) then
		effect.add_agent_experience("Trigger_Secondary_General_Defending_Defeat_Crushing", 1, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_General_Defending_Defeat_Valiant ]]--

function Trigger_Secondary_General_Defending_Defeat_Valiant_impl (context)
		return not context:character():won_battle() and not context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="valiant_defeat"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_General_Defending_Defeat_Valiant_impl(context) then
		effect.add_agent_experience("Trigger_Secondary_General_Defending_Defeat_Valiant", 3, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_General_Defending_Victory ]]--

function Trigger_Secondary_General_Defending_Victory_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():defender():won_battle() and ( context:character():model():pending_battle():defender_battle_result()=="close_victory" or context:character():model():pending_battle():defender_battle_result()=="decisive_victory" or context:character():model():pending_battle():defender_battle_result()=="valiant_defeat" )
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_General_Defending_Victory_impl(context) then
		effect.add_agent_experience("Trigger_Secondary_General_Defending_Victory", 5, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_General_Defending_Victory_Heroic ]]--

function Trigger_Secondary_General_Defending_Victory_Heroic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="heroic_victory"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_General_Defending_Victory_Heroic_impl(context) then
		effect.add_agent_experience("Trigger_Secondary_General_Defending_Victory_Heroic", 7, context)
		return true
	end
	return false
end

--[[ Trigger_Secondary_General_Defending_Victory_Pyrrhic ]]--

function Trigger_Secondary_General_Defending_Victory_Pyrrhic_impl (context)
		return context:character():won_battle() and context:character():model():pending_battle():defender():won_battle() and context:character():model():pending_battle():defender_battle_result()=="pyrrhic_victory"
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if Trigger_Secondary_General_Defending_Victory_Pyrrhic_impl(context) then
		effect.add_agent_experience("Trigger_Secondary_General_Defending_Victory_Pyrrhic", 3, context)
		return true
	end
	return false
end


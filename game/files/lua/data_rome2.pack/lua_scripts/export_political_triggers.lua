--[[
Automatically generated via export from C:/Users/oleg.zlatarski\DaVE_local\branches/rome2/invasion/rome2/raw_data/db
Edit manually at your own risk
--]]

module(..., package.seeall)

events = require "data.lua_scripts.events"
require "data.lua_scripts.lib_export_triggers"
require "data.lua_scripts.politics"

-- Trigger declarations

--[[ political_trigger_CharacterCharacterTargetAction ]]--

function political_trigger_CharacterCharacterTargetAction_impl (context)
		return true
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if political_trigger_CharacterCharacterTargetAction_impl(context) then
		POLIT.dispatch_event("CharacterCharacterTargetAction", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterCompletedBattle ]]--

function political_trigger_CharacterCompletedBattle_impl (context)
		return true
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if political_trigger_CharacterCompletedBattle_impl(context) then
		POLIT.dispatch_event("CharacterCompletedBattle", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterGarrisonTargetAction ]]--

function political_trigger_CharacterGarrisonTargetAction_impl (context)
		return true
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if political_trigger_CharacterGarrisonTargetAction_impl(context) then
		POLIT.dispatch_event("CharacterGarrisonTargetAction", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterGeneralDiedInBattle ]]--

function political_trigger_CharacterGeneralDiedInBattle_impl (context)
		return true
end 

events.CharacterGeneralDiedInBattle[#events.CharacterGeneralDiedInBattle+1] =
function (context)
	if political_trigger_CharacterGeneralDiedInBattle_impl(context) then
		POLIT.dispatch_event("CharacterGeneralDiedInBattle", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterParticipatedAsSecondaryGeneralInBattle ]]--

function political_trigger_CharacterParticipatedAsSecondaryGeneralInBattle_impl (context)
		return true
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if political_trigger_CharacterParticipatedAsSecondaryGeneralInBattle_impl(context) then
		POLIT.dispatch_event("CharacterParticipatedAsSecondaryGeneralInBattle", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalActionPoliticalMariage ]]--

function political_trigger_CharacterPoliticalActionPoliticalMariage_impl (context)
		return true
end 

events.CharacterPoliticalActionPoliticalMariage[#events.CharacterPoliticalActionPoliticalMariage+1] =
function (context)
	if political_trigger_CharacterPoliticalActionPoliticalMariage_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalActionPoliticalMariage", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalAdoption ]]--

function political_trigger_CharacterPoliticalAdoption_impl (context)
		return true
end 

events.CharacterPoliticalAdoption[#events.CharacterPoliticalAdoption+1] =
function (context)
	if political_trigger_CharacterPoliticalAdoption_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalAdoption", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalAssassination ]]--

function political_trigger_CharacterPoliticalAssassination_impl (context)
		return true
end 

events.CharacterPoliticalAssassination[#events.CharacterPoliticalAssassination+1] =
function (context)
	if political_trigger_CharacterPoliticalAssassination_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalAssassination", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalBribe ]]--

function political_trigger_CharacterPoliticalBribe_impl (context)
		return true
end 

events.CharacterPoliticalBribe[#events.CharacterPoliticalBribe+1] =
function (context)
	if political_trigger_CharacterPoliticalBribe_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalBribe", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalDivorce ]]--

function political_trigger_CharacterPoliticalDivorce_impl (context)
		return true
end 

events.CharacterPoliticalDivorce[#events.CharacterPoliticalDivorce+1] =
function (context)
	if political_trigger_CharacterPoliticalDivorce_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalDivorce", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalEmbezzleFunds ]]--

function political_trigger_CharacterPoliticalEmbezzleFunds_impl (context)
		return true
end 

events.CharacterPoliticalEmbezzleFunds[#events.CharacterPoliticalEmbezzleFunds+1] =
function (context)
	if political_trigger_CharacterPoliticalEmbezzleFunds_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalEmbezzleFunds", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalEntice ]]--

function political_trigger_CharacterPoliticalEntice_impl (context)
		return true
end 

events.CharacterPoliticalEntice[#events.CharacterPoliticalEntice+1] =
function (context)
	if political_trigger_CharacterPoliticalEntice_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalEntice", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalFlirt ]]--

function political_trigger_CharacterPoliticalFlirt_impl (context)
		return true
end 

events.CharacterPoliticalFlirt[#events.CharacterPoliticalFlirt+1] =
function (context)
	if political_trigger_CharacterPoliticalFlirt_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalFlirt", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalGatherSupport ]]--

function political_trigger_CharacterPoliticalGatherSupport_impl (context)
		return true
end 

events.CharacterPoliticalGatherSupport[#events.CharacterPoliticalGatherSupport+1] =
function (context)
	if political_trigger_CharacterPoliticalGatherSupport_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalGatherSupport", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalInsult ]]--

function political_trigger_CharacterPoliticalInsult_impl (context)
		return true
end 

events.CharacterPoliticalInsult[#events.CharacterPoliticalInsult+1] =
function (context)
	if political_trigger_CharacterPoliticalInsult_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalInsult", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalOrganizeGames ]]--

function political_trigger_CharacterPoliticalOrganizeGames_impl (context)
		return true
end 

events.CharacterPoliticalOrganizeGames[#events.CharacterPoliticalOrganizeGames+1] =
function (context)
	if political_trigger_CharacterPoliticalOrganizeGames_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalOrganizeGames", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalPartyProvoke ]]--

function political_trigger_CharacterPoliticalPartyProvoke_impl (context)
		return true
end 

events.CharacterPoliticalPartyProvoke[#events.CharacterPoliticalPartyProvoke+1] =
function (context)
	if political_trigger_CharacterPoliticalPartyProvoke_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalPartyProvoke", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalPartyPurge ]]--

function political_trigger_CharacterPoliticalPartyPurge_impl (context)
		return true
end 

events.CharacterPoliticalPartyPurge[#events.CharacterPoliticalPartyPurge+1] =
function (context)
	if political_trigger_CharacterPoliticalPartyPurge_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalPartyPurge", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalPartySecureLoyalty ]]--

function political_trigger_CharacterPoliticalPartySecureLoyalty_impl (context)
		return true
end 

events.CharacterPoliticalPartySecureLoyalty[#events.CharacterPoliticalPartySecureLoyalty+1] =
function (context)
	if political_trigger_CharacterPoliticalPartySecureLoyalty_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalPartySecureLoyalty", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalPraise ]]--

function political_trigger_CharacterPoliticalPraise_impl (context)
		return true
end 

events.CharacterPoliticalPraise[#events.CharacterPoliticalPraise+1] =
function (context)
	if political_trigger_CharacterPoliticalPraise_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalPraise", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalPromotion ]]--

function political_trigger_CharacterPoliticalPromotion_impl (context)
		return true
end 

events.CharacterPoliticalPromotion[#events.CharacterPoliticalPromotion+1] =
function (context)
	if political_trigger_CharacterPoliticalPromotion_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalPromotion", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalProvoke ]]--

function political_trigger_CharacterPoliticalProvoke_impl (context)
		return true
end 

events.CharacterPoliticalProvoke[#events.CharacterPoliticalProvoke+1] =
function (context)
	if political_trigger_CharacterPoliticalProvoke_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalProvoke", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalRumours ]]--

function political_trigger_CharacterPoliticalRumours_impl (context)
		return true
end 

events.CharacterPoliticalRumours[#events.CharacterPoliticalRumours+1] =
function (context)
	if political_trigger_CharacterPoliticalRumours_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalRumours", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalSecureLoyalty ]]--

function political_trigger_CharacterPoliticalSecureLoyalty_impl (context)
		return true
end 

events.CharacterPoliticalSecureLoyalty[#events.CharacterPoliticalSecureLoyalty+1] =
function (context)
	if political_trigger_CharacterPoliticalSecureLoyalty_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalSecureLoyalty", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalSendDiplomat ]]--

function political_trigger_CharacterPoliticalSendDiplomat_impl (context)
		return true
end 

events.CharacterPoliticalSendDiplomat[#events.CharacterPoliticalSendDiplomat+1] =
function (context)
	if political_trigger_CharacterPoliticalSendDiplomat_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalSendDiplomat", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalSendEmissary ]]--

function political_trigger_CharacterPoliticalSendEmissary_impl (context)
		return true
end 

events.CharacterPoliticalSendEmissary[#events.CharacterPoliticalSendEmissary+1] =
function (context)
	if political_trigger_CharacterPoliticalSendEmissary_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalSendEmissary", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalSendGift ]]--

function political_trigger_CharacterPoliticalSendGift_impl (context)
		return true
end 

events.CharacterPoliticalSendGift[#events.CharacterPoliticalSendGift+1] =
function (context)
	if political_trigger_CharacterPoliticalSendGift_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalSendGift", context)
		return true
	end
	return false
end

--[[ political_trigger_CharacterPoliticalSuicide ]]--

function political_trigger_CharacterPoliticalSuicide_impl (context)
		return true
end 

events.CharacterPoliticalSuicide[#events.CharacterPoliticalSuicide+1] =
function (context)
	if political_trigger_CharacterPoliticalSuicide_impl(context) then
		POLIT.dispatch_event("CharacterPoliticalSuicide", context)
		return true
	end
	return false
end

--[[ political_trigger_FactionBattleDefeat ]]--

function political_trigger_FactionBattleDefeat_impl (context)
		return true
end 

events.FactionBattleDefeat[#events.FactionBattleDefeat+1] =
function (context)
	if political_trigger_FactionBattleDefeat_impl(context) then
		POLIT.dispatch_event("FactionBattleDefeat", context)
		return true
	end
	return false
end

--[[ political_trigger_FactionBattleVictory ]]--

function political_trigger_FactionBattleVictory_impl (context)
		return true
end 

events.FactionBattleVictory[#events.FactionBattleVictory+1] =
function (context)
	if political_trigger_FactionBattleVictory_impl(context) then
		POLIT.dispatch_event("FactionBattleVictory", context)
		return true
	end
	return false
end

--[[ political_trigger_FactionCivilWarEnd ]]--

function political_trigger_FactionCivilWarEnd_impl (context)
		return true
end 

events.FactionCivilWarEnd[#events.FactionCivilWarEnd+1] =
function (context)
	if political_trigger_FactionCivilWarEnd_impl(context) then
		POLIT.dispatch_event("FactionCivilWarEnd", context)
		return true
	end
	return false
end

--[[ political_trigger_FactionPoliticsGovernmentTypeChanged ]]--

function political_trigger_FactionPoliticsGovernmentTypeChanged_impl (context)
		return true
end 

events.FactionPoliticsGovernmentTypeChanged[#events.FactionPoliticsGovernmentTypeChanged+1] =
function (context)
	if political_trigger_FactionPoliticsGovernmentTypeChanged_impl(context) then
		POLIT.dispatch_event("FactionPoliticsGovernmentTypeChanged", context)
		return true
	end
	return false
end

--[[ political_trigger_FactionSecessionEnd ]]--

function political_trigger_FactionSecessionEnd_impl (context)
		return true
end 

events.FactionSecessionEnd[#events.FactionSecessionEnd+1] =
function (context)
	if political_trigger_FactionSecessionEnd_impl(context) then
		POLIT.dispatch_event("FactionSecessionEnd", context)
		return true
	end
	return false
end

--[[ political_trigger_FactionTurnEnd ]]--

function political_trigger_FactionTurnEnd_impl (context)
		return true
end 

events.FactionTurnEnd[#events.FactionTurnEnd+1] =
function (context)
	if political_trigger_FactionTurnEnd_impl(context) then
		POLIT.dispatch_event("FactionTurnEnd", context)
		return true
	end
	return false
end

--[[ political_trigger_GarrisonOccupiedEvent ]]--

function political_trigger_GarrisonOccupiedEvent_impl (context)
		return true
end 

events.GarrisonOccupiedEvent[#events.GarrisonOccupiedEvent+1] =
function (context)
	if political_trigger_GarrisonOccupiedEvent_impl(context) then
		POLIT.dispatch_event("GarrisonOccupiedEvent", context)
		return true
	end
	return false
end

